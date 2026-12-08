import 'package:call_engine/call_engine.dart' as ce;
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/calls/telecom_audio_bridge.dart';
import 'package:telecom/telecom.dart' as tc;

/// A telecom that, like Android Telecom for a call it carries, takes a route
/// request and reports the switch later (or never, when it refuses).
class _DeferringTelecom extends tc.FakeTelecom {
  _DeferringTelecom() : super(initialRoutes: _routes(current: 'earpiece'));

  final List<String> requested = <String>[];

  @override
  Future<void> setAudioRoute(String routeId) async {
    requested.add(routeId);
  }

  void reportSwitch(String id) => simulateAudioRoutes(_routes(current: id));

  static List<tc.AudioRoute> _routes({required String current}) => [
    tc.AudioRoute(
      id: 'earpiece',
      name: 'Earpiece',
      type: tc.TelecomAudioRouteType.earpiece,
      isCurrent: current == 'earpiece',
    ),
    tc.AudioRoute(
      id: 'speaker',
      name: 'Speaker',
      type: tc.TelecomAudioRouteType.speaker,
      isCurrent: current == 'speaker',
    ),
  ];
}

void main() {
  test('shows the route the system reports, not the one it was asked for', () async {
    final telecom = _DeferringTelecom();
    final bridge = TelecomAudioRouteBridge(telecom);
    addTearDown(bridge.dispose);
    final changes = <ce.AudioRoute>[];
    final sub = bridge.routeChanges.listen(changes.add);
    addTearDown(sub.cancel);

    await bridge.refreshRoutes();
    expect(bridge.currentRoute, ce.AudioRoute.earpiece);

    await bridge.setRoute(ce.AudioRoute.speaker);
    await pumpEventQueue();
    expect(telecom.requested, ['speaker']);
    expect(bridge.currentTelecomRoute?.id, 'earpiece', reason: 'Telecom has not switched yet');
    expect(bridge.currentRoute, ce.AudioRoute.earpiece);
    expect(changes, isEmpty);

    telecom.reportSwitch('speaker');
    await pumpEventQueue();
    expect(bridge.currentTelecomRoute?.id, 'speaker');
    expect(bridge.currentRoute, ce.AudioRoute.speaker);
    expect(changes, [ce.AudioRoute.speaker]);
  });

  test('a route changed from the system call screen shows in the app', () async {
    final telecom = _DeferringTelecom();
    final bridge = TelecomAudioRouteBridge(telecom);
    addTearDown(bridge.dispose);
    await bridge.refreshRoutes();

    telecom.reportSwitch('speaker');
    await pumpEventQueue();
    expect(bridge.currentRoute, ce.AudioRoute.speaker);
    expect(bridge.telecomRoutes.where((r) => r.isCurrent).single.id, 'speaker');
  });
}
