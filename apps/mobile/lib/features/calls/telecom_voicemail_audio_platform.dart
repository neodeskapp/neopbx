import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:telecom/telecom.dart' as tc;

import '../voicemail/voicemail_audio_platform.dart';

/// [VoicemailAudioPlatform] backed by [tc.Telecom] audio routes and native
/// proximity monitoring (`UIDevice.isProximityMonitoringEnabled` on iOS and
/// `PROXIMITY_SCREEN_OFF_WAKE_LOCK` on Android) (#716).
class TelecomVoicemailAudioPlatform implements VoicemailAudioPlatform {
  TelecomVoicemailAudioPlatform(this._telecom) {
    _eventSub = _telecom.events.listen(_onEvent);
  }

  final tc.Telecom _telecom;
  final _routesController = StreamController<List<VoicemailAudioRoute>>.broadcast();
  final _proximityController = StreamController<bool>.broadcast();
  StreamSubscription<tc.TelecomEvent>? _eventSub;

  List<VoicemailAudioRoute> _routes = _fallbackRoutes;
  bool _proximityEnabled = false;
  bool _proximityNear = false;
  bool _disposed = false;

  static const _fallbackRoutes = <VoicemailAudioRoute>[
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

  @override
  Future<List<VoicemailAudioRoute>> audioRoutes() async {
    try {
      final fetched = await _telecom.getAudioRoutes();
      if (fetched.isNotEmpty) {
        _routes = _mapRoutes(fetched);
      }
    } on Object {
      // Keep fallback routes on desktop / unsupported test hosts.
    }
    return List<VoicemailAudioRoute>.unmodifiable(_routes);
  }

  @override
  Stream<List<VoicemailAudioRoute>> get audioRoutesChanged => _routesController.stream;

  @override
  Future<void> setAudioRoute(String routeId) async {
    try {
      await _telecom.setAudioRoute(routeId);
    } on Object {
      // Ignore on unsupported hosts.
    }
    final refreshed = await audioRoutes();
    if (!_disposed && !_routesController.isClosed) {
      _routesController.add(refreshed);
    }
  }

  @override
  Future<void> setProximityEnabled(bool enabled) async {
    _proximityEnabled = enabled;
    try {
      await _telecom.setProximityEnabled(enabled);
    } on Object {
      // Ignore on unsupported hosts.
    }
    if (!enabled && _proximityNear) {
      _proximityNear = false;
      if (!_disposed && !_proximityController.isClosed) {
        _proximityController.add(false);
      }
    }
  }

  @override
  Stream<bool> get proximityNearChanged => _proximityController.stream;

  @override
  Future<void> setPlaybackKeepAlive(bool active) async {
    try {
      final session = await AudioSession.instance;
      await session.setActive(active);
    } on Object {
      // Non-mobile hosts ignore audio session activation.
    }
  }

  void _onEvent(tc.TelecomEvent event) {
    if (_disposed) return;
    switch (event) {
      case tc.AudioRoutesChangedEvent(:final routes):
        if (routes.isNotEmpty) {
          _routes = _mapRoutes(routes);
          if (!_routesController.isClosed) {
            _routesController.add(List<VoicemailAudioRoute>.unmodifiable(_routes));
          }
        }
      case tc.ProximityChangedEvent(:final isNear):
        if (!_proximityEnabled && isNear) return;
        if (_proximityNear == isNear) return;
        _proximityNear = isNear;
        if (!_proximityController.isClosed) {
          _proximityController.add(isNear);
        }
      default:
        break;
    }
  }

  static List<VoicemailAudioRoute> _mapRoutes(List<tc.AudioRoute> routes) {
    final mapped = <VoicemailAudioRoute>[];
    for (final r in routes) {
      final kind = switch (r.type) {
        tc.TelecomAudioRouteType.earpiece || tc.TelecomAudioRouteType.unknown => VoicemailAudioRouteKind.earpiece,
        tc.TelecomAudioRouteType.speaker => VoicemailAudioRouteKind.speaker,
        tc.TelecomAudioRouteType.bluetooth || tc.TelecomAudioRouteType.car => VoicemailAudioRouteKind.bluetooth,
        tc.TelecomAudioRouteType.wired => VoicemailAudioRouteKind.wired,
      };
      final showName = kind == VoicemailAudioRouteKind.bluetooth || kind == VoicemailAudioRouteKind.wired ? r.name : '';
      mapped.add(VoicemailAudioRoute(id: r.id, name: showName, kind: kind, active: r.isCurrent));
    }
    if (mapped.isNotEmpty && !mapped.any((r) => r.active)) {
      mapped[0] = mapped[0].copyWith(active: true);
    }
    return mapped;
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_proximityEnabled) {
      _proximityEnabled = false;
      try {
        await _telecom.setProximityEnabled(false);
      } on Object {
        // Ignore cleanup errors.
      }
    }
    await _eventSub?.cancel();
    _eventSub = null;
    await _routesController.close();
    await _proximityController.close();
  }
}
