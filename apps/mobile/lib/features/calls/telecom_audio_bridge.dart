import 'dart:async';

import 'package:call_engine/call_engine.dart' as ce;
import 'package:telecom/telecom.dart' as tc;

/// Bridges [tc.Telecom] audio routes and proximity sensor into [ce.CallEngine]'s
/// [ce.AudioRouteController], while keeping the full native route list (ids and
/// device names) available for the in-call Audio sheet.
class TelecomAudioRouteBridge implements ce.AudioRouteController {
  TelecomAudioRouteBridge(this._telecom) {
    _eventSub = _telecom.events.listen(_onTelecomEvent);
  }

  final tc.Telecom _telecom;
  final StreamController<ce.AudioRoute> _routeChanges = StreamController<ce.AudioRoute>.broadcast();
  final StreamController<List<tc.AudioRoute>> _telecomRoutesController =
      StreamController<List<tc.AudioRoute>>.broadcast();
  StreamSubscription<tc.TelecomEvent>? _eventSub;

  List<tc.AudioRoute> _routes = const <tc.AudioRoute>[];
  tc.AudioRoute? _currentTelecomRoute;
  ce.AudioRoute _current = ce.AudioRoute.earpiece;
  bool _audioActive = false;
  bool _proximityActive = false;
  bool _disposed = false;

  /// Latest native routes reported by `telecom` (with device ids and names).
  List<tc.AudioRoute> get telecomRoutes => _routes;

  /// Latest active native route.
  tc.AudioRoute? get currentTelecomRoute => _currentTelecomRoute;

  /// Emits whenever native routes or the selected route change.
  Stream<List<tc.AudioRoute>> get telecomRoutesChanged => _telecomRoutesController.stream;

  /// Whether call audio is currently active (ringing out, early media or talking).
  bool get audioActive => _audioActive;

  /// Whether the proximity sensor is currently enabled.
  bool get proximityActive => _proximityActive;

  @override
  ce.AudioRoute get currentRoute => _current;

  @override
  Stream<ce.AudioRoute> get routeChanges => _routeChanges.stream;

  Future<void> refreshRoutes() async {
    if (_disposed) return;
    try {
      final fetched = await _telecom.getAudioRoutes();
      final current = fetched.where((r) => r.isCurrent).firstOrNull ?? await _telecom.getCurrentAudioRoute();
      _applyRoutes(fetched, current);
    } on Object {
      // Ignore on unsupported hosts.
    }
  }

  @override
  Future<List<ce.AudioRoute>> availableRoutes() async {
    await refreshRoutes();
    if (_routes.isEmpty) {
      return const <ce.AudioRoute>[ce.AudioRoute.earpiece, ce.AudioRoute.speaker];
    }
    return _routes.map((r) => mapFromTelecom(r.type)).toSet().toList(growable: false);
  }

  @override
  Future<void> setRoute(ce.AudioRoute route) async {
    if (_routes.isEmpty) await refreshRoutes();
    final targetType = mapToTelecom(route);
    final match = _routes.where((r) => r.type == targetType).firstOrNull;
    if (match != null) {
      await setTelecomRouteById(match.id);
      return;
    }
    _current = route;
    if (!_routeChanges.isClosed) _routeChanges.add(route);
    await _syncProximity();
  }

  /// Selects a specific native audio route by its [routeId] (for example a
  /// specific Bluetooth headset or CarPlay / Android Auto route).
  ///
  /// The route shown changes only when the system reports it: on Android,
  /// Telecom switches the route of a call it carries and reports the new one
  /// a moment later, and may refuse. Showing the asked-for route at once
  /// showed a speaker the phone was not using.
  Future<void> setTelecomRouteById(String routeId) async {
    try {
      await _telecom.setAudioRoute(routeId);
    } on Object {
      // Best-effort on unsupported hosts; the refresh below shows the truth.
      await refreshRoutes();
    }
  }

  @override
  Future<void> onCallAudioActivated() async {
    _audioActive = true;
    await refreshRoutes();
    await _syncProximity();
  }

  @override
  Future<void> onCallAudioDeactivated() async {
    _audioActive = false;
    await _syncProximity();
  }

  void _onTelecomEvent(tc.TelecomEvent event) {
    if (event is tc.AudioRoutesChangedEvent) {
      _applyRoutes(event.routes, event.current);
    }
  }

  void _applyRoutes(List<tc.AudioRoute> routes, tc.AudioRoute? current) {
    if (_disposed) return;
    _routes = List<tc.AudioRoute>.unmodifiable(routes);
    _currentTelecomRoute = current ?? routes.where((r) => r.isCurrent).firstOrNull;
    final mapped = _currentTelecomRoute == null ? _current : mapFromTelecom(_currentTelecomRoute!.type);
    final changed = mapped != _current;
    _current = mapped;
    if (!_telecomRoutesController.isClosed) {
      _telecomRoutesController.add(_routes);
    }
    if (changed && !_routeChanges.isClosed) {
      _routeChanges.add(_current);
    }
    unawaited(_syncProximity());
  }

  Future<void> _syncProximity() async {
    final shouldEnable = _audioActive && _current == ce.AudioRoute.earpiece;
    if (shouldEnable == _proximityActive) return;
    _proximityActive = shouldEnable;
    try {
      await _telecom.setProximityEnabled(shouldEnable);
    } on Object {
      // Ignore on unsupported hosts.
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    if (_proximityActive) {
      _proximityActive = false;
      try {
        await _telecom.setProximityEnabled(false);
      } on Object {
        // Ignore on unsupported hosts.
      }
    }
    await _eventSub?.cancel();
    _eventSub = null;
    await _routeChanges.close();
    await _telecomRoutesController.close();
  }

  static ce.AudioRoute mapFromTelecom(tc.TelecomAudioRouteType type) => switch (type) {
    tc.TelecomAudioRouteType.earpiece => ce.AudioRoute.earpiece,
    tc.TelecomAudioRouteType.speaker => ce.AudioRoute.speaker,
    tc.TelecomAudioRouteType.bluetooth => ce.AudioRoute.bluetooth,
    tc.TelecomAudioRouteType.wired => ce.AudioRoute.wired,
    tc.TelecomAudioRouteType.car => ce.AudioRoute.car,
    tc.TelecomAudioRouteType.unknown => ce.AudioRoute.earpiece,
  };

  static tc.TelecomAudioRouteType mapToTelecom(ce.AudioRoute route) => switch (route) {
    ce.AudioRoute.earpiece => tc.TelecomAudioRouteType.earpiece,
    ce.AudioRoute.speaker => tc.TelecomAudioRouteType.speaker,
    ce.AudioRoute.bluetooth => tc.TelecomAudioRouteType.bluetooth,
    ce.AudioRoute.wired => tc.TelecomAudioRouteType.wired,
    ce.AudioRoute.car => tc.TelecomAudioRouteType.car,
  };
}
