import 'dart:async';
import 'dart:io';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';

/// Output route kind for voicemail playback.
enum VoicemailAudioRouteKind { earpiece, speaker, bluetooth, wired }

/// An available audio output route.
@immutable
class VoicemailAudioRoute {
  const VoicemailAudioRoute({required this.id, required this.name, required this.kind, required this.active});

  static const earpieceId = 'earpiece';
  static const speakerId = 'speaker';

  final String id;

  /// Human-readable device name (e.g. a Bluetooth headset's name), or empty to
  /// use the localized default name for [kind].
  final String name;
  final VoicemailAudioRouteKind kind;
  final bool active;

  VoicemailAudioRoute copyWith({bool? active}) =>
      VoicemailAudioRoute(id: id, name: name, kind: kind, active: active ?? this.active);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is VoicemailAudioRoute &&
          other.id == id &&
          other.name == name &&
          other.kind == kind &&
          other.active == active;

  @override
  int get hashCode => Object.hash(id, name, kind, active);
}

/// Platform seam for voicemail audio output routing and phone-call proximity
/// sensor behaviour.
///
/// The telecom package (`apps/mobile/packages/telecom`) implements audio
/// routing and proximity monitoring natively (`getAudioRoutes`,
/// `setAudioRoute`, `setProximityEnabled`, `ProximityChangedEvent`). Once
/// wired into the app, override `voicemailAudioPlatformProvider` with an
/// adapter over `Telecom`. Until then, [AudioSessionVoicemailPlatform] handles
/// OS audio routing and tests use [FakeVoicemailAudioPlatform].
abstract interface class VoicemailAudioPlatform {
  /// Currently available output routes; the active one has `active == true`.
  Future<List<VoicemailAudioRoute>> audioRoutes();

  /// Emits whenever connected devices or the active output route change.
  Stream<List<VoicemailAudioRoute>> get audioRoutesChanged;

  /// Switches playback output to the route with [routeId].
  Future<void> setAudioRoute(String routeId);

  /// Enables or disables the phone-call proximity sensor (dims the screen and
  /// ignores touches while held to the ear during earpiece playback).
  Future<void> setProximityEnabled(bool enabled);

  /// Emits true while the phone is held near the ear, false when moved away.
  Stream<bool> get proximityNearChanged;

  /// Keeps audio playback alive while the screen turns off.
  Future<void> setPlaybackKeepAlive(bool active);

  Future<void> dispose();
}

/// Real-device implementation built on `audio_session` for earpiece, speaker,
/// and Bluetooth routing and background playback session activation.
///
/// Native proximity monitoring (`UIDevice.isProximityMonitoringEnabled` /
/// `PROXIMITY_SCREEN_OFF_WAKE_LOCK`) is provided once the telecom package is
/// connected via `voicemailAudioPlatformProvider`.
class AudioSessionVoicemailPlatform implements VoicemailAudioPlatform {
  AudioSessionVoicemailPlatform();

  final _routesController = StreamController<List<VoicemailAudioRoute>>.broadcast();
  final _proximityController = StreamController<bool>.broadcast();
  StreamSubscription<Set<AudioDevice>>? _deviceSubscription;

  String _selectedId = VoicemailAudioRoute.earpieceId;
  bool _proximityEnabled = false;
  bool _keepAlive = false;
  bool _initialized = false;
  List<VoicemailAudioRoute> _routes = const [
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
  ];

  bool get proximityEnabled => _proximityEnabled;
  bool get keepAlive => _keepAlive;

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    _initialized = true;
    try {
      final session = await AudioSession.instance;
      final devices = await session.getDevices();
      _rebuildRoutes(devices);
      _deviceSubscription = session.devicesStream.listen(_rebuildRoutes);
    } on Object {
      // Desktop / unsupported test hosts keep the default earpiece + speaker pair.
    }
  }

  void _rebuildRoutes(Set<AudioDevice> devices) {
    final extras = <VoicemailAudioRoute>[];
    final seenNames = <String>{};
    for (final device in devices) {
      if (!device.isOutput) continue;
      final kind = switch (device.type) {
        // ignore: experimental_member_use
        AudioDeviceType.bluetoothSco || AudioDeviceType.bluetoothA2dp => VoicemailAudioRouteKind.bluetooth,
        // ignore: experimental_member_use
        AudioDeviceType.wiredHeadset || AudioDeviceType.wiredHeadphones => VoicemailAudioRouteKind.wired,
        _ => null,
      };
      if (kind == null) continue;
      final routeId = '${kind.name}:${device.id}';
      final dedupeKey = '${kind.name}:${device.name}';
      if (!seenNames.add(dedupeKey)) continue;
      extras.add(VoicemailAudioRoute(id: routeId, name: device.name, kind: kind, active: false));
    }
    final all = <VoicemailAudioRoute>[
      const VoicemailAudioRoute(
        id: VoicemailAudioRoute.earpieceId,
        name: '',
        kind: VoicemailAudioRouteKind.earpiece,
        active: false,
      ),
      const VoicemailAudioRoute(
        id: VoicemailAudioRoute.speakerId,
        name: '',
        kind: VoicemailAudioRouteKind.speaker,
        active: false,
      ),
      ...extras,
    ];
    if (!all.any((r) => r.id == _selectedId)) {
      _selectedId = VoicemailAudioRoute.earpieceId;
    }
    _routes = [for (final r in all) r.copyWith(active: r.id == _selectedId)];
    if (!_routesController.isClosed) _routesController.add(_routes);
  }

  @override
  Future<List<VoicemailAudioRoute>> audioRoutes() async {
    await _ensureInitialized();
    return _routes;
  }

  @override
  Stream<List<VoicemailAudioRoute>> get audioRoutesChanged => _routesController.stream;

  @override
  Future<void> setAudioRoute(String routeId) async {
    await _ensureInitialized();
    final target = _routes.where((r) => r.id == routeId).firstOrNull;
    if (target == null) return;
    _selectedId = target.id;
    _routes = [for (final r in _routes) r.copyWith(active: r.id == _selectedId)];
    if (!_routesController.isClosed) _routesController.add(_routes);
    await _applyOsAudioRoute(target.kind);
  }

  Future<void> _applyOsAudioRoute(VoicemailAudioRouteKind kind) async {
    try {
      final session = await AudioSession.instance;
      if (kind == VoicemailAudioRouteKind.speaker) {
        await session.configure(
          const AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
            avAudioSessionCategoryOptions: AVAudioSessionCategoryOptions(0x08 | 0x04 | 0x20),
            avAudioSessionMode: AVAudioSessionMode.spokenAudio,
            androidAudioAttributes: AndroidAudioAttributes(
              contentType: AndroidAudioContentType.speech,
              usage: AndroidAudioUsage.media,
            ),
            androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransient,
            androidWillPauseWhenDucked: true,
          ),
        );
        if (Platform.isIOS) {
          await AVAudioSession().overrideOutputAudioPort(AVAudioSessionPortOverride.speaker);
        } else if (Platform.isAndroid) {
          final manager = AndroidAudioManager();
          await manager.setMode(AndroidAudioHardwareMode.normal);
          await manager.setSpeakerphoneOn(true);
        }
      } else {
        // Earpiece, Bluetooth, or wired headset: voice communication routing
        // defaults to the earpiece on phones and lets Bluetooth/wired audio
        // take over when chosen.
        final options = kind == VoicemailAudioRouteKind.bluetooth
            ? const AVAudioSessionCategoryOptions(0x04 | 0x20)
            : const AVAudioSessionCategoryOptions(0x04);
        await session.configure(
          AudioSessionConfiguration(
            avAudioSessionCategory: AVAudioSessionCategory.playAndRecord,
            avAudioSessionCategoryOptions: options,
            avAudioSessionMode: AVAudioSessionMode.voiceChat,
            androidAudioAttributes: const AndroidAudioAttributes(
              contentType: AndroidAudioContentType.speech,
              usage: AndroidAudioUsage.voiceCommunication,
            ),
            androidAudioFocusGainType: AndroidAudioFocusGainType.gainTransient,
            androidWillPauseWhenDucked: true,
          ),
        );
        if (Platform.isIOS) {
          await AVAudioSession().overrideOutputAudioPort(AVAudioSessionPortOverride.none);
        } else if (Platform.isAndroid) {
          final manager = AndroidAudioManager();
          await manager.setMode(AndroidAudioHardwareMode.inCommunication);
          await manager.setSpeakerphoneOn(false);
        }
      }
    } on Object {
      // Non-mobile platforms (Linux/Windows/tests) have no audio_session plugin.
    }
  }

  @override
  Future<void> setProximityEnabled(bool enabled) async {
    _proximityEnabled = enabled;
    if (!enabled && !_proximityController.isClosed) {
      _proximityController.add(false);
    }
  }

  @override
  Stream<bool> get proximityNearChanged => _proximityController.stream;

  @override
  Future<void> setPlaybackKeepAlive(bool active) async {
    _keepAlive = active;
    try {
      final session = await AudioSession.instance;
      if (active) {
        final current = _routes.where((r) => r.active).firstOrNull;
        await _applyOsAudioRoute(current?.kind ?? VoicemailAudioRouteKind.earpiece);
      } else {
        await _resetAndroidCommunicationMode();
      }
      await session.setActive(active);
    } on Object {
      // Non-mobile hosts ignore audio session activation.
    }
  }

  Future<void> _resetAndroidCommunicationMode() async {
    if (!Platform.isAndroid) return;
    final manager = AndroidAudioManager();
    await manager.setSpeakerphoneOn(false);
    await manager.setMode(AndroidAudioHardwareMode.normal);
  }

  @override
  Future<void> dispose() async {
    try {
      await _resetAndroidCommunicationMode();
    } on Object {
      // Non-mobile hosts ignore Android audio manager cleanup.
    }
    await _deviceSubscription?.cancel();
    _deviceSubscription = null;
    await _routesController.close();
    await _proximityController.close();
  }
}

/// Controllable fake for tests and until `packages/telecom` is wired in.
class FakeVoicemailAudioPlatform implements VoicemailAudioPlatform {
  FakeVoicemailAudioPlatform({String? bluetoothName}) {
    _routes = [
      const VoicemailAudioRoute(
        id: VoicemailAudioRoute.earpieceId,
        name: '',
        kind: VoicemailAudioRouteKind.earpiece,
        active: true,
      ),
      const VoicemailAudioRoute(
        id: VoicemailAudioRoute.speakerId,
        name: '',
        kind: VoicemailAudioRouteKind.speaker,
        active: false,
      ),
      if (bluetoothName != null)
        VoicemailAudioRoute(
          id: 'bluetooth:headset-1',
          name: bluetoothName,
          kind: VoicemailAudioRouteKind.bluetooth,
          active: false,
        ),
    ];
  }

  final _routesController = StreamController<List<VoicemailAudioRoute>>.broadcast();
  final _proximityController = StreamController<bool>.broadcast();
  late List<VoicemailAudioRoute> _routes;

  bool proximityEnabled = false;
  bool keepAliveActive = false;
  bool proximityNear = false;
  final List<String> routeHistory = [];
  final List<bool> proximityHistory = [];

  VoicemailAudioRoute get activeRoute => _routes.firstWhere((r) => r.active, orElse: () => _routes.first);

  @override
  Future<List<VoicemailAudioRoute>> audioRoutes() async => List.unmodifiable(_routes);

  @override
  Stream<List<VoicemailAudioRoute>> get audioRoutesChanged => _routesController.stream;

  @override
  Future<void> setAudioRoute(String routeId) async {
    if (!_routes.any((r) => r.id == routeId)) return;
    routeHistory.add(routeId);
    _routes = [for (final r in _routes) r.copyWith(active: r.id == routeId)];
    if (!_routesController.isClosed) _routesController.add(List.unmodifiable(_routes));
  }

  /// Simulates connecting or disconnecting a Bluetooth headset.
  void setBluetoothConnected(bool connected, {String name = 'Office headset'}) {
    final withoutBt = _routes.where((r) => r.kind != VoicemailAudioRouteKind.bluetooth).toList();
    if (connected) {
      withoutBt.add(
        VoicemailAudioRoute(
          id: 'bluetooth:headset-1',
          name: name,
          kind: VoicemailAudioRouteKind.bluetooth,
          active: false,
        ),
      );
    }
    if (!withoutBt.any((r) => r.active)) {
      withoutBt[0] = withoutBt[0].copyWith(active: true);
    }
    _routes = withoutBt;
    if (!_routesController.isClosed) _routesController.add(List.unmodifiable(_routes));
  }

  /// Simulates moving the phone near to or away from the ear.
  void setProximityNear(bool near) {
    proximityNear = near;
    if (!_proximityController.isClosed) _proximityController.add(near);
  }

  @override
  Future<void> setProximityEnabled(bool enabled) async {
    proximityEnabled = enabled;
    proximityHistory.add(enabled);
    if (!enabled && proximityNear) {
      proximityNear = false;
      if (!_proximityController.isClosed) _proximityController.add(false);
    }
  }

  @override
  Stream<bool> get proximityNearChanged => _proximityController.stream;

  @override
  Future<void> setPlaybackKeepAlive(bool active) async {
    keepAliveActive = active;
  }

  @override
  Future<void> dispose() async {
    await _routesController.close();
    await _proximityController.close();
  }
}
