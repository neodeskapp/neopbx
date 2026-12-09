@Tags(['golden'])
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/display_time.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/core/platform/app_permissions.dart';
import 'package:neopbx/core/platform/app_security.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/push/phone_checks.dart';
import 'package:neopbx/features/push/push_service.dart';
import 'package:telecom/telecom.dart' as tc;

import '../../support/harness.dart';

void main() {
  setUp(() => setDisplayTimeConverter(toUtcDisplayTime));
  tearDown(() => setDisplayTimeConverter(toLocalDisplayTime));

  for (final dark in [false, true]) {
    final suffix = dark ? 'dark' : 'light';

    testWidgets('settings phone, $suffix', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: dark);
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings-$suffix.png'));
    });

    testWidgets('settings tablet, $suffix', (tester) async {
      await pumpApp(tester, size: const Size(1180, 820), pixelRatio: 1, dark: dark);
      await tester.tap(find.bySemanticsLabel('Settings'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings-tablet-$suffix.png'));
    });

    testWidgets('forwarding, $suffix', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: dark);
      final ctx = tester.element(find.byType(Scaffold).first);
      unawaited(GoRouter.of(ctx).push('/settings/forwarding'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/forwarding-$suffix.png'));
    });

    testWidgets('sessions and devices, $suffix', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: dark);
      final ctx = tester.element(find.byType(Scaffold).first);
      unawaited(GoRouter.of(ctx).push('/settings/sessions'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sessions-$suffix.png'));
    });

    // The step is there only with several phone systems to choose from.
    testWidgets('first run system step, $suffix', (tester) async {
      await pumpApp(
        tester,
        systems: [
          fernhill(),
          PhoneSystem(
            id: 'kanzlei',
            address: ServerAddress.parse('pbx.kanzlei.example').$1!,
            name: 'Kanzlei Voss & Partner',
            username: 'clara',
            displayName: 'Clara Fernhill',
            extension: '31',
            signedIn: true,
          ),
        ],
        pixelRatio: 1,
        dark: dark,
        extraPrefs: {'first_run_pending': 'true'},
      );
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/first-run-system-$suffix.png'));
    });

    testWidgets('first run audio step, $suffix', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: dark, extraPrefs: {'first_run_pending': 'true'});
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/first-run-audio-$suffix.png'));
    });

    testWidgets('calls when the app is closed, $suffix', (tester) async {
      final telecom = tc.FakeTelecom()
        ..setPermissionsStatus(
          const tc.TelecomPermissionsStatus(
            notificationsGranted: true,
            fullScreenIntentGranted: true,
            bluetoothConnectGranted: true,
            batteryOptimizationRestricted: true,
            phoneAccountEnabled: true,
            pushCompiledIn: true,
          ),
        );
      addTearDown(telecom.dispose);
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: dark,
        appPermissions: FakeAppPermissions()..doNotDisturbHoldsCalls = true,
        overrides: [
          telecomProvider.overrideWithValue(telecom),
          testCallOutcomeProvider.overrideWith((ref) async => TestCallOutcome.rang),
        ],
      );
      final ctx = tester.element(find.byType(Scaffold).first);
      unawaited(GoRouter.of(ctx).push('/settings/calls-closed'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/calls-closed-$suffix.png'));
    });

    testWidgets('first run calls step, $suffix', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: dark, extraPrefs: {'first_run_pending': 'true'});
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();
      }
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/first-run-calls-$suffix.png'));
    });

    testWidgets('app lock screen, $suffix', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: dark,
        biometricAuthenticator: FakeBiometricAuthenticator(nextResult: false),
        extraPrefs: {
          'app_lock_settings': jsonEncode({'enabled': true, 'timeout_seconds': 60}),
        },
      );
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/app-lock-$suffix.png'));
    });

    testWidgets('no microphone permission on dial pad, $suffix', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: dark,
        appPermissions: FakeAppPermissions(microphone: PermissionState.denied),
      );
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/no-microphone-$suffix.png'));
    });
  }

  testWidgets('settings phone, large', (tester) async {
    await pumpApp(tester, pixelRatio: 1, textScale: 2);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings-large.png'));
  });

  testWidgets('forwarding, large', (tester) async {
    await pumpApp(tester, pixelRatio: 1, textScale: 2);
    final ctx = tester.element(find.byType(Scaffold).first);
    unawaited(GoRouter.of(ctx).push('/settings/forwarding'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/forwarding-large.png'));
  });
}
