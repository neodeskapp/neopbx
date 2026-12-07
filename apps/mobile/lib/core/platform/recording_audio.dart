import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Where a recording plays on the phone.
enum AudioOutputRoute { earpiece, speaker }

/// Current state of the recording audio player.
@immutable
class RecordingPlaybackState {
  const RecordingPlaybackState({
    this.recordingId,
    this.isPlaying = false,
    this.loading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.route = AudioOutputRoute.earpiece,
    this.error,
  });

  final String? recordingId;
  final bool isPlaying;
  final bool loading;
  final Duration position;
  final Duration duration;
  final AudioOutputRoute route;
  final String? error;

  RecordingPlaybackState copyWith({
    String? recordingId,
    bool clearRecording = false,
    bool? isPlaying,
    bool? loading,
    Duration? position,
    Duration? duration,
    AudioOutputRoute? route,
    String? error,
    bool clearError = false,
  }) => RecordingPlaybackState(
    recordingId: clearRecording ? null : (recordingId ?? this.recordingId),
    isPlaying: isPlaying ?? this.isPlaying,
    loading: loading ?? this.loading,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    route: route ?? this.route,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Plays a call recording's WAV bytes through the earpiece or speaker with
/// scrubbing.
abstract interface class RecordingAudioPlayer {
  RecordingPlaybackState get state;
  Stream<RecordingPlaybackState> get states;

  Future<void> load(String recordingId, Uint8List bytes, {Duration? knownDuration});
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> setRoute(AudioOutputRoute route);
  Future<void> stop();
  void dispose();
}

/// [RecordingAudioPlayer] over the app's platform channel
/// `org.neopbx.app/recording_audio` (ios/Runner/AppDelegate.swift,
/// android/.../RecordingAudio.kt).
class PlatformRecordingAudioPlayer implements RecordingAudioPlayer {
  PlatformRecordingAudioPlayer({MethodChannel? channel, this.pollInterval = const Duration(milliseconds: 200)})
    : _channel = channel ?? defaultChannel;

  static const defaultChannel = MethodChannel('org.neopbx.app/recording_audio');

  final MethodChannel _channel;
  final Duration pollInterval;
  final _states = StreamController<RecordingPlaybackState>.broadcast();
  RecordingPlaybackState _state = const RecordingPlaybackState();
  Timer? _poller;
  bool _disposed = false;

  @override
  RecordingPlaybackState get state => _state;

  @override
  Stream<RecordingPlaybackState> get states => _states.stream;

  void _emit(RecordingPlaybackState next) {
    _state = next;
    if (!_disposed && !_states.isClosed) _states.add(next);
  }

  void _startPolling() {
    _poller?.cancel();
    _poller = Timer.periodic(pollInterval, (_) => unawaited(_pollPosition()));
  }

  void _stopPolling() {
    _poller?.cancel();
    _poller = null;
  }

  Future<void> _pollPosition() async {
    if (_disposed || !_state.isPlaying) return;
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>('position');
      if (raw == null || _disposed) return;
      final posMs = (raw['positionMs'] as num?)?.toInt() ?? _state.position.inMilliseconds;
      final durMs = (raw['durationMs'] as num?)?.toInt() ?? _state.duration.inMilliseconds;
      final playing = raw['playing'] as bool? ?? _state.isPlaying;
      final duration = durMs > 0 ? Duration(milliseconds: durMs) : _state.duration;
      final clampedMs = duration.inMilliseconds > 0 ? posMs.clamp(0, duration.inMilliseconds) : posMs;
      if (!playing) {
        _stopPolling();
        _emit(
          _state.copyWith(
            isPlaying: false,
            position: clampedMs >= duration.inMilliseconds && duration > Duration.zero
                ? Duration.zero
                : Duration(milliseconds: clampedMs),
            duration: duration,
          ),
        );
      } else {
        _emit(
          _state.copyWith(
            position: Duration(milliseconds: clampedMs),
            duration: duration,
          ),
        );
      }
    } on Object {
      // Next tick retries; stop if disposed.
    }
  }

  @override
  Future<void> load(String recordingId, Uint8List bytes, {Duration? knownDuration}) async {
    _stopPolling();
    _emit(
      _state.copyWith(
        recordingId: recordingId,
        isPlaying: false,
        loading: true,
        position: Duration.zero,
        duration: knownDuration ?? Duration.zero,
        clearError: true,
      ),
    );
    try {
      final raw = await _channel.invokeMethod<Map<Object?, Object?>>('load', {
        'id': recordingId,
        'bytes': bytes,
        'speaker': _state.route == AudioOutputRoute.speaker,
      });
      final durMs = (raw?['durationMs'] as num?)?.toInt() ?? knownDuration?.inMilliseconds ?? 0;
      _emit(
        _state.copyWith(
          recordingId: recordingId,
          loading: false,
          isPlaying: false,
          position: Duration.zero,
          duration: Duration(milliseconds: durMs),
          clearError: true,
        ),
      );
    } on PlatformException catch (e) {
      _emit(_state.copyWith(loading: false, isPlaying: false, error: e.message ?? e.code));
    } on MissingPluginException {
      _emit(_state.copyWith(loading: false, isPlaying: false, error: 'audio_unavailable'));
    }
  }

  @override
  Future<void> play() async {
    if (_state.recordingId == null) return;
    try {
      await _channel.invokeMethod<void>('play');
      _emit(_state.copyWith(isPlaying: true, clearError: true));
      _startPolling();
    } on PlatformException catch (e) {
      _emit(_state.copyWith(isPlaying: false, error: e.message ?? e.code));
    } on MissingPluginException {
      _emit(_state.copyWith(isPlaying: false, error: 'audio_unavailable'));
    }
  }

  @override
  Future<void> pause() async {
    _stopPolling();
    try {
      await _channel.invokeMethod<void>('pause');
    } on Object {
      // Keep local state paused.
    }
    _emit(_state.copyWith(isPlaying: false));
  }

  @override
  Future<void> seek(Duration position) async {
    final maxMs = _state.duration.inMilliseconds;
    final clampedMs = maxMs > 0 ? position.inMilliseconds.clamp(0, maxMs) : position.inMilliseconds.clamp(0, 1 << 30);
    final clamped = Duration(milliseconds: clampedMs);
    _emit(_state.copyWith(position: clamped));
    try {
      await _channel.invokeMethod<void>('seek', {'positionMs': clampedMs});
    } on Object {
      // Ignore if platform cannot seek yet.
    }
  }

  @override
  Future<void> setRoute(AudioOutputRoute route) async {
    _emit(_state.copyWith(route: route));
    try {
      await _channel.invokeMethod<void>('setRoute', {'speaker': route == AudioOutputRoute.speaker});
    } on Object {
      // Route applies on next load too.
    }
  }

  @override
  Future<void> stop() async {
    _stopPolling();
    try {
      await _channel.invokeMethod<void>('stop');
    } on Object {
      // Ignore platform stop errors on teardown.
    }
    _emit(RecordingPlaybackState(route: _state.route));
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _stopPolling();
    unawaited(_channel.invokeMethod<void>('stop').catchError((Object _) {}));
    unawaited(_states.close());
  }
}

/// In-memory [RecordingAudioPlayer] for tests and the gallery.
class FakeRecordingAudioPlayer implements RecordingAudioPlayer {
  FakeRecordingAudioPlayer({AudioOutputRoute initialRoute = AudioOutputRoute.earpiece})
    : _state = RecordingPlaybackState(route: initialRoute);

  final _states = StreamController<RecordingPlaybackState>.broadcast();
  RecordingPlaybackState _state;
  final loadedIds = <String>[];
  final routeChanges = <AudioOutputRoute>[];
  final seekTargets = <Duration>[];
  bool failOnLoad = false;

  @override
  RecordingPlaybackState get state => _state;

  @override
  Stream<RecordingPlaybackState> get states => _states.stream;

  void _emit(RecordingPlaybackState next) {
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }

  @override
  Future<void> load(String recordingId, Uint8List bytes, {Duration? knownDuration}) async {
    if (failOnLoad) {
      _emit(_state.copyWith(recordingId: recordingId, loading: false, isPlaying: false, error: 'load_failed'));
      return;
    }
    loadedIds.add(recordingId);
    _emit(
      _state.copyWith(
        recordingId: recordingId,
        loading: false,
        isPlaying: false,
        position: Duration.zero,
        duration: knownDuration ?? const Duration(seconds: 198),
        clearError: true,
      ),
    );
  }

  @override
  Future<void> play() async {
    if (_state.recordingId == null) return;
    _emit(_state.copyWith(isPlaying: true, clearError: true));
  }

  @override
  Future<void> pause() async {
    _emit(_state.copyWith(isPlaying: false));
  }

  @override
  Future<void> seek(Duration position) async {
    final maxMs = _state.duration.inMilliseconds;
    final clamped = Duration(milliseconds: maxMs > 0 ? position.inMilliseconds.clamp(0, maxMs) : 0);
    seekTargets.add(clamped);
    _emit(_state.copyWith(position: clamped));
  }

  @override
  Future<void> setRoute(AudioOutputRoute route) async {
    routeChanges.add(route);
    _emit(_state.copyWith(route: route));
  }

  @override
  Future<void> stop() async {
    _emit(RecordingPlaybackState(route: _state.route));
  }

  /// Moves playback forward in tests.
  void advance(Duration delta) {
    final next = _state.position + delta;
    if (_state.duration > Duration.zero && next >= _state.duration) {
      _emit(_state.copyWith(position: Duration.zero, isPlaying: false));
    } else {
      _emit(_state.copyWith(position: next));
    }
  }

  @override
  void dispose() {
    unawaited(_states.close());
  }
}
