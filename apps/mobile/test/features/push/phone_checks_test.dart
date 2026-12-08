import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/platform/app_permissions.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/push/phone_checks.dart';
import 'package:neopbx/features/push/push_service.dart';
import 'package:telecom/telecom.dart' as tc;

import '../../support/harness.dart';

tc.FakeTelecom _telecom({bool battery = false, bool fullScreen = true}) => tc.FakeTelecom()
  ..setPermissionsStatus(
    tc.TelecomPermissionsStatus(
      notificationsGranted: true,
      fullScreenIntentGranted: fullScreen,
      bluetoothConnectGranted: true,
      batteryOptimizationRestricted: battery,
      phoneAccountEnabled: true,
      pushCompiledIn: true,
    ),
  );

Future<void> _scrollTo(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(find.text(text), 200, scrollable: find.byType(Scrollable).first);
  await tester.pumpAndSettle();
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('Settings'));
  await tester.pumpAndSettle();
  await _scrollTo(tester, 'Calls when the app is closed');
  await tester.tap(find.text('Calls when the app is closed'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Settings says what keeps calls from ringing and opens the page for each (#799)', (tester) async {
    final perms = FakeAppPermissions(microphone: PermissionState.denied, notifications: PermissionState.notDetermined)
      ..doNotDisturbHoldsCalls = true;
    final telecom = _telecom(battery: true, fullScreen: false);
    addTearDown(telecom.dispose);
    await pumpApp(tester, appPermissions: perms, overrides: [telecomProvider.overrideWithValue(telecom)]);
    await _openSettings(tester);

    const sentences = [
      'The microphone is off for NeoPBX. The other side cannot hear you.',
      'Notifications are off for NeoPBX. Calls may not show while the app is closed.',
      'Calls cannot fill the screen while the phone is locked.',
      'Battery saving may keep calls from ringing while NeoPBX is in the background.',
      'Do Not Disturb holds back calls. Let calls from anyone through to hear them ring.',
    ];
    for (final sentence in sentences) {
      await _scrollTo(tester, sentence);
      expect(find.text(sentence), findsOneWidget);
    }
    expect(find.text('Nothing on this phone keeps calls from ringing.'), findsNothing);

    Future<void> fix(String sentence, String button) async {
      await _scrollTo(tester, sentence);
      final row = find.ancestor(of: find.text(sentence), matching: find.byType(Column)).first;
      final action = find.descendant(of: row, matching: find.text(button));
      await tester.ensureVisible(action);
      await tester.tap(action);
      await tester.pumpAndSettle();
    }

    await fix(sentences[0], 'Open phone settings');
    expect(perms.openedSettingsCount, 1, reason: 'a denied microphone is changed in the phone settings');
    await fix(sentences[1], 'Allow notifications');
    expect(perms.requestedNotificationsCount, 1);
    await fix(sentences[2], 'Open phone settings');
    expect(telecom.fullScreenSettingsOpenedCount, 1);
    await fix(sentences[3], 'Open phone settings');
    expect(telecom.batterySettingsOpenedCount, 1);
    await fix(sentences[4], 'Open phone settings');
    expect(perms.openedDoNotDisturbCount, 1);
  });

  testWidgets('Settings says when nothing keeps calls from ringing, and that the last test call rang (#859)', (
    tester,
  ) async {
    final telecom = _telecom();
    addTearDown(telecom.dispose);
    await pumpApp(
      tester,
      overrides: [
        telecomProvider.overrideWithValue(telecom),
        testCallOutcomeProvider.overrideWith((ref) async => TestCallOutcome.rang),
      ],
    );
    await _openSettings(tester);
    await _scrollTo(tester, 'Nothing on this phone keeps calls from ringing.');
    await _scrollTo(tester, 'The test call rang on this phone.');
    expect(find.text('Send a test call to this phone'), findsOneWidget);
  });

  testWidgets('a test call that never came says what to check (#859)', (tester) async {
    final telecom = _telecom();
    addTearDown(telecom.dispose);
    await pumpApp(
      tester,
      overrides: [
        telecomProvider.overrideWithValue(telecom),
        testCallOutcomeProvider.overrideWith((ref) async => TestCallOutcome.lost),
      ],
    );
    await _openSettings(tester);
    await _scrollTo(
      tester,
      'The test call left the phone system but did not reach this phone. Check the points above.',
    );
  });
}
