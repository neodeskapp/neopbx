import 'dart:async';

import '../models/audio_route.dart';
import 'media_engine.dart';

/// Hook implemented by the app or telecom package to manage system audio routes
/// and OS audio sessions (CallKit on iOS, AudioManager / ConnectionService on Android).
abstract interface class AudioRouteController {
  AudioRoute get currentRoute;

  /// Emits when the system or user switches audio routes (for example Bluetooth connected).
  Stream<AudioRoute> get routeChanges;

  Future<List<AudioRoute>> availableRoutes();

  Future<void> setRoute(AudioRoute route);

  /// Called when a call first needs audio (ringing back, early media or answered).
  ///
  /// Never called while an incoming call is only ringing.
  Future<void> onCallAudioActivated();

  /// Called when the last call that used audio has ended.
  Future<void> onCallAudioDeactivated();
}

/// Default no-op [AudioRouteController] used when no native telecom integration is attached.
class NoopAudioRouteController implements AudioRouteController {
  NoopAudioRouteController({
    AudioRoute initialRoute = AudioRoute.earpiece,
  }) : _current = initialRoute;

  AudioRoute _current;
  final StreamController<AudioRoute> _changes =
      StreamController<AudioRoute>.broadcast();

  @override
  AudioRoute get currentRoute => _current;

  @override
  Stream<AudioRoute> get routeChanges => _changes.stream;

  @override
  Future<List<AudioRoute>> availableRoutes() async =>
      const <AudioRoute>[AudioRoute.earpiece, AudioRoute.speaker];

  @override
  Future<void> setRoute(AudioRoute route) async {
    if (_current == route) {
      return;
    }
    _current = route;
    if (!_changes.isClosed) {
      _changes.add(route);
    }
  }

  @override
  Future<void> onCallAudioActivated() async {}

  @override
  Future<void> onCallAudioDeactivated() async {}

  Future<void> dispose() => _changes.close();
}

/// Hook for toggling an on-device noise suppression stage (for example RNNoise
/// or WebRTC audio processing) from the call engine.
abstract interface class NoiseSuppressionController {
  bool get isEnabled;

  Future<void> setEnabled({required bool enabled});

  /// Optional stage allowing an external processor to wrap or transform [track].
  Future<LocalAudioTrack> applyToTrack(
    LocalAudioTrack track, {
    required bool enabled,
  });
}

/// Default [NoiseSuppressionController] that relies on WebRTC's capture constraint.
class DefaultNoiseSuppressionController implements NoiseSuppressionController {
  DefaultNoiseSuppressionController({bool initialEnabled = true})
      : _enabled = initialEnabled;

  bool _enabled;

  @override
  bool get isEnabled => _enabled;

  @override
  Future<void> setEnabled({required bool enabled}) async {
    _enabled = enabled;
  }

  @override
  Future<LocalAudioTrack> applyToTrack(
    LocalAudioTrack track, {
    required bool enabled,
  }) async {
    _enabled = enabled;
    return track;
  }
}
