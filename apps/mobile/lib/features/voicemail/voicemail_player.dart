import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';

import 'voicemail_audio_platform.dart';
import 'wav_encoder.dart';

/// Allowed playback speeds for voicemail messages.
const voicemailSpeeds = [1.0, 1.5, 2.0];

/// Cycles through `1.0 -> 1.5 -> 2.0 -> 1.0`.
double nextVoicemailSpeed(double current) {
  for (var i = 0; i < voicemailSpeeds.length; i++) {
    if ((voicemailSpeeds[i] - current).abs() < 0.05) {
      return voicemailSpeeds[(i + 1) % voicemailSpeeds.length];
    }
  }
  return voicemailSpeeds.first;
}

/// Formats playback speed for display ("1×", "1.5×", "2×").
String formatVoicemailSpeed(double speed) {
  if ((speed - 1.5).abs() < 0.05) return '1.5×';
  if ((speed - 2.0).abs() < 0.05) return '2×';
  return '1×';
}

enum VoicemailPlaybackStatus { idle, loading, playing, paused, completed, error }

/// Immutable snapshot of the voicemail / greeting audio player.
@immutable
class VoicemailPlaybackState {
  const VoicemailPlaybackState({
    this.sourceKey,
    this.status = VoicemailPlaybackStatus.idle,
    this.position = Duration.zero,
    this.duration = Duration.zero,
    this.speed = 1.0,
    this.routes = const [
      VoicemailAudioRoute(
        id: VoicemailAudioRoute.earpieceId,
        name: '',
        kind: VoicemailAudioRouteKind.earpiece,
        active: true,
      ),
      VoicemailAudioRoute(
        id: VoicemailAudioRoute.speakerId,
        name: '',
        kind: VoicemailAudioRouteKind.speaker,
        active: false,
      ),
    ],
    this.proximityNear = false,
    this.errorMessage,
  });

  /// Identifier of the currently loaded message or greeting (e.g. `msg:v1`, `greeting:box-200:unavailable`, `preview`).
  final String? sourceKey;
  final VoicemailPlaybackStatus status;
  final Duration position;
  final Duration duration;
  final double speed;
  final List<VoicemailAudioRoute> routes;
  final bool proximityNear;
  final String? errorMessage;

  bool get isPlaying => status == VoicemailPlaybackStatus.playing;
  bool get isLoading => status == VoicemailPlaybackStatus.loading;

  VoicemailAudioRoute get activeRoute =>
      routes.where((r) => r.active).firstOrNull ??
      const VoicemailAudioRoute(
        id: VoicemailAudioRoute.earpieceId,
        name: '',
        kind: VoicemailAudioRouteKind.earpiece,
        active: true,
      );

  bool get hasBluetooth => routes.any((r) => r.kind == VoicemailAudioRouteKind.bluetooth);

  VoicemailPlaybackState copyWith({
    String? sourceKey,
    bool clearSource = false,
    VoicemailPlaybackStatus? status,
    Duration? position,
    Duration? duration,
    double? speed,
    List<VoicemailAudioRoute>? routes,
    bool? proximityNear,
    String? errorMessage,
    bool clearError = false,
  }) => VoicemailPlaybackState(
    sourceKey: clearSource ? null : (sourceKey ?? this.sourceKey),
    status: status ?? this.status,
    position: position ?? this.position,
    duration: duration ?? this.duration,
    speed: speed ?? this.speed,
    routes: routes ?? this.routes,
    proximityNear: proximityNear ?? this.proximityNear,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

/// Plays voicemail messages and greetings from in-memory bytes without caching
/// unencrypted recordings on disk.
abstract interface class VoicemailAudioPlayer {
  VoicemailPlaybackState get current;
  Stream<VoicemailPlaybackState> get states;

  Future<void> loadBytes(String sourceKey, Uint8List wavBytes, {Duration? fallbackDuration});
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> setAudioRoute(String routeId);
  Future<void> dispose();
}

/// Serves WAV bytes directly from RAM to `just_audio` over its in-process
/// loopback proxy with byte-range seeking and zero disk writes.
@visibleForTesting
// ignore: experimental_member_use
class MemoryWavAudioSource extends StreamAudioSource {
  MemoryWavAudioSource(Uint8List bytes) : _bytes = Uint8List.fromList(bytes);

  Uint8List _bytes;

  /// Direct backing buffer for tests verifying in-place zero-filling on clear.
  @visibleForTesting
  Uint8List get debugBytes => _bytes;

  /// Overwrites and releases the in-memory recording buffer.
  void clear() {
    if (_bytes.isEmpty) return;
    _bytes.fillRange(0, _bytes.length, 0);
    _bytes = Uint8List(0);
  }

  @override
  // ignore: experimental_member_use
  Future<StreamAudioResponse> request([int? start, int? end]) async {
    final total = _bytes.length;
    final from = (start ?? 0).clamp(0, total);
    final to = (end ?? total).clamp(from, total);
    // ignore: experimental_member_use
    return StreamAudioResponse(
      sourceLength: total,
      contentLength: to - from,
      offset: from,
      stream: Stream<List<int>>.value(Uint8List.sublistView(_bytes, from, to)),
      contentType: 'audio/wav',
    );
  }
}

/// Real playback engine built on `just_audio` and [VoicemailAudioPlatform].
///
/// Voicemail audio is kept only in memory while loaded and wiped on stop,
/// source change, or disposal so private messages are never written to flash
/// storage.
class JustAudioVoicemailPlayer implements VoicemailAudioPlayer {
  JustAudioVoicemailPlayer(this._platform) {
    _init();
  }

  final VoicemailAudioPlatform _platform;
  AudioPlayer? _player;
  MemoryWavAudioSource? _source;
  final _states = StreamController<VoicemailPlaybackState>.broadcast();
  VoicemailPlaybackState _state = const VoicemailPlaybackState();
  bool _disposed = false;

  /// Exposes the current in-memory WAV backing buffer for zero-fill tests.
  @visibleForTesting
  Uint8List? get debugSourceBytes => _source?.debugBytes;

  StreamSubscription<List<VoicemailAudioRoute>>? _routesSub;
  StreamSubscription<bool>? _proximitySub;
  StreamSubscription<Duration>? _positionSub;
  StreamSubscription<Duration?>? _durationSub;
  StreamSubscription<PlayerState>? _playerStateSub;
  StreamSubscription<AudioInterruptionEvent>? _interruptionSub;
  StreamSubscription<void>? _noisySub;

  void _init() {
    _routesSub = _platform.audioRoutesChanged.listen((routes) {
      _emit(_state.copyWith(routes: routes));
      unawaited(_syncHardwareState());
    });
    _proximitySub = _platform.proximityNearChanged.listen((near) {
      _emit(_state.copyWith(proximityNear: near));
    });
    unawaited(_loadInitialRoutes());
    unawaited(_listenSessionInterruptions());
  }

  Future<void> _loadInitialRoutes() async {
    final routes = await _platform.audioRoutes();
    if (!_disposed) _emit(_state.copyWith(routes: routes));
  }

  Future<void> _listenSessionInterruptions() async {
    try {
      final session = await AudioSession.instance;
      if (_disposed) return;
      _interruptionSub = session.interruptionEventStream.listen((event) {
        if (event.begin && _state.isPlaying) {
          unawaited(pause());
        }
      });
      _noisySub = session.becomingNoisyEventStream.listen((_) {
        if (_state.isPlaying) {
          unawaited(pause());
        }
      });
    } on Object {
      // Non-mobile hosts have no OS audio session stream.
    }
  }

  AudioPlayer _ensurePlayer() {
    final existing = _player;
    if (existing != null) return existing;
    final player = AudioPlayer(handleAudioSessionActivation: false);
    _player = player;
    _positionSub = player.positionStream.listen((pos) {
      if (_state.sourceKey != null) {
        _emit(_state.copyWith(position: pos));
      }
    });
    _durationSub = player.durationStream.listen((dur) {
      if (dur != null && _state.sourceKey != null) {
        _emit(_state.copyWith(duration: dur));
      }
    });
    _playerStateSub = player.playerStateStream.listen((ps) {
      if (_state.sourceKey == null) return;
      if (ps.processingState == ProcessingState.completed) {
        _emit(_state.copyWith(status: VoicemailPlaybackStatus.completed, position: _state.duration));
        unawaited(_syncHardwareState());
      } else if (ps.processingState == ProcessingState.loading || ps.processingState == ProcessingState.buffering) {
        _emit(_state.copyWith(status: VoicemailPlaybackStatus.loading));
      } else if (ps.playing) {
        _emit(_state.copyWith(status: VoicemailPlaybackStatus.playing));
        unawaited(_syncHardwareState());
      } else if (_state.status != VoicemailPlaybackStatus.completed && _state.status != VoicemailPlaybackStatus.error) {
        _emit(_state.copyWith(status: VoicemailPlaybackStatus.paused));
        unawaited(_syncHardwareState());
      }
    });
    return player;
  }

  void _emit(VoicemailPlaybackState next) {
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }

  Future<void> _syncHardwareState() async {
    final playing = _state.isPlaying;
    final useProximity = playing && _state.activeRoute.kind == VoicemailAudioRouteKind.earpiece;
    await _platform.setProximityEnabled(useProximity);
    await _platform.setPlaybackKeepAlive(playing);
  }

  void _wipeSource() {
    _source?.clear();
    _source = null;
  }

  Future<void> _disposePlayerInstance() async {
    final player = _player;
    _player = null;
    await _positionSub?.cancel();
    _positionSub = null;
    await _durationSub?.cancel();
    _durationSub = null;
    await _playerStateSub?.cancel();
    _playerStateSub = null;
    await player?.dispose();
  }

  @override
  VoicemailPlaybackState get current => _state;

  @override
  Stream<VoicemailPlaybackState> get states => _states.stream;

  @override
  Future<void> loadBytes(String sourceKey, Uint8List wavBytes, {Duration? fallbackDuration}) async {
    final player = _ensurePlayer();
    await player.stop();
    _wipeSource();
    final estimated = fallbackDuration ?? wavDuration(wavBytes);
    _emit(
      _state.copyWith(
        sourceKey: sourceKey,
        status: VoicemailPlaybackStatus.loading,
        position: Duration.zero,
        duration: estimated,
        clearError: true,
      ),
    );
    final source = MemoryWavAudioSource(wavBytes);
    _source = source;
    try {
      final loadedDuration = await player.setAudioSource(source);
      await player.setSpeed(_state.speed);
      _emit(
        _state.copyWith(
          sourceKey: sourceKey,
          status: VoicemailPlaybackStatus.paused,
          position: Duration.zero,
          duration: loadedDuration ?? estimated,
          clearError: true,
        ),
      );
    } on Object catch (e) {
      _wipeSource();
      _emit(_state.copyWith(status: VoicemailPlaybackStatus.error, errorMessage: e.toString()));
      rethrow;
    }
  }

  @override
  Future<void> play() async {
    final player = _player;
    if (player == null || _state.sourceKey == null) return;
    if (_state.status == VoicemailPlaybackStatus.completed) {
      await player.seek(Duration.zero);
    }
    _emit(_state.copyWith(status: VoicemailPlaybackStatus.playing, clearError: true));
    unawaited(player.play());
    await _platform.setAudioRoute(_state.activeRoute.id);
    await _syncHardwareState();
  }

  @override
  Future<void> pause() async {
    await _player?.pause();
    _emit(_state.copyWith(status: VoicemailPlaybackStatus.paused));
    await _syncHardwareState();
  }

  @override
  Future<void> stop() async {
    await _player?.stop();
    _wipeSource();
    await _disposePlayerInstance();
    _emit(
      _state.copyWith(
        clearSource: true,
        status: VoicemailPlaybackStatus.idle,
        position: Duration.zero,
        duration: Duration.zero,
        clearError: true,
      ),
    );
    await _syncHardwareState();
  }

  @override
  Future<void> seek(Duration position) async {
    final clamped = position < Duration.zero
        ? Duration.zero
        : (_state.duration > Duration.zero && position > _state.duration ? _state.duration : position);
    await _player?.seek(clamped);
    _emit(_state.copyWith(position: clamped));
  }

  @override
  Future<void> setSpeed(double speed) async {
    final normalized = voicemailSpeeds.where((s) => (s - speed).abs() < 0.05).firstOrNull ?? 1.0;
    await _player?.setSpeed(normalized);
    _emit(_state.copyWith(speed: normalized));
  }

  @override
  Future<void> setAudioRoute(String routeId) async {
    await _platform.setAudioRoute(routeId);
    final routes = await _platform.audioRoutes();
    _emit(_state.copyWith(routes: routes));
    await _syncHardwareState();
  }

  @override
  Future<void> dispose() async {
    _disposed = true;
    await _platform.setProximityEnabled(false);
    await _platform.setPlaybackKeepAlive(false);
    await _routesSub?.cancel();
    await _proximitySub?.cancel();
    await _interruptionSub?.cancel();
    await _noisySub?.cancel();
    _wipeSource();
    await _disposePlayerInstance();
    await _states.close();
  }
}

/// Controllable in-memory player for unit and widget tests.
class FakeVoicemailAudioPlayer implements VoicemailAudioPlayer {
  FakeVoicemailAudioPlayer(this.platform) {
    _routesSub = platform.audioRoutesChanged.listen((routes) {
      _emit(_state.copyWith(routes: routes));
      unawaited(_syncHardware());
    });
    _proximitySub = platform.proximityNearChanged.listen((near) {
      _emit(_state.copyWith(proximityNear: near));
    });
    unawaited(_loadRoutes());
  }

  final VoicemailAudioPlatform platform;
  final _states = StreamController<VoicemailPlaybackState>.broadcast();
  late final StreamSubscription<List<VoicemailAudioRoute>> _routesSub;
  late final StreamSubscription<bool> _proximitySub;

  VoicemailPlaybackState _state = const VoicemailPlaybackState();
  Uint8List? _loadedBytes;

  /// True while the player currently retains audio bytes in RAM.
  bool get hasBytesInMemory => _loadedBytes != null && _loadedBytes!.isNotEmpty;

  Future<void> _loadRoutes() async {
    final routes = await platform.audioRoutes();
    _emit(_state.copyWith(routes: routes));
  }

  void _emit(VoicemailPlaybackState next) {
    _state = next;
    if (!_states.isClosed) _states.add(next);
  }

  Future<void> _syncHardware() async {
    final playing = _state.isPlaying;
    await platform.setProximityEnabled(playing && _state.activeRoute.kind == VoicemailAudioRouteKind.earpiece);
    await platform.setPlaybackKeepAlive(playing);
  }

  @override
  VoicemailPlaybackState get current => _state;

  @override
  Stream<VoicemailPlaybackState> get states => _states.stream;

  @override
  Future<void> loadBytes(String sourceKey, Uint8List wavBytes, {Duration? fallbackDuration}) async {
    _clearBytes();
    _loadedBytes = Uint8List.fromList(wavBytes);
    final dur = fallbackDuration ?? wavDuration(wavBytes);
    _emit(
      _state.copyWith(
        sourceKey: sourceKey,
        status: VoicemailPlaybackStatus.paused,
        position: Duration.zero,
        duration: dur,
        clearError: true,
      ),
    );
  }

  @override
  Future<void> play() async {
    if (_state.sourceKey == null) return;
    final pos = _state.status == VoicemailPlaybackStatus.completed ? Duration.zero : _state.position;
    _emit(_state.copyWith(status: VoicemailPlaybackStatus.playing, position: pos, clearError: true));
    await _syncHardware();
  }

  @override
  Future<void> pause() async {
    _emit(_state.copyWith(status: VoicemailPlaybackStatus.paused));
    await _syncHardware();
  }

  @override
  Future<void> stop() async {
    _clearBytes();
    _emit(
      _state.copyWith(
        clearSource: true,
        status: VoicemailPlaybackStatus.idle,
        position: Duration.zero,
        duration: Duration.zero,
        clearError: true,
      ),
    );
    await _syncHardware();
  }

  /// Test helper: finishes playback at the end of the clip.
  Future<void> completePlayback() async {
    _emit(_state.copyWith(status: VoicemailPlaybackStatus.completed, position: _state.duration));
    await _syncHardware();
  }

  @override
  Future<void> seek(Duration position) async {
    final clamped = position < Duration.zero
        ? Duration.zero
        : (_state.duration > Duration.zero && position > _state.duration ? _state.duration : position);
    _emit(_state.copyWith(position: clamped));
  }

  @override
  Future<void> setSpeed(double speed) async {
    final normalized = voicemailSpeeds.where((s) => (s - speed).abs() < 0.05).firstOrNull ?? 1.0;
    _emit(_state.copyWith(speed: normalized));
  }

  @override
  Future<void> setAudioRoute(String routeId) async {
    await platform.setAudioRoute(routeId);
    final routes = await platform.audioRoutes();
    _emit(_state.copyWith(routes: routes));
    await _syncHardware();
  }

  void _clearBytes() {
    final b = _loadedBytes;
    if (b != null && b.isNotEmpty) {
      b.fillRange(0, b.length, 0);
    }
    _loadedBytes = null;
  }

  @override
  Future<void> dispose() async {
    _clearBytes();
    await _routesSub.cancel();
    await _proximitySub.cancel();
    await _states.close();
  }
}
