// Signs in to a real NeoPBX of the test stack (docs/test-stack.md) on an
// emulator or simulator, with a password and with a second factor, and
// takes the screenshots of the pull request. CI starts the server and runs:
//
//   flutter drive --driver=test_driver/integration_test.dart \
//     --target=integration_test/sign_in_test.dart \
//     --dart-define=NEOPBX_ALLOW_HTTP=true \
//     --dart-define=NEOPBX_TEST_URL=http://10.0.2.2:<port> \
//     --dart-define=NEOPBX_TEST_PASSWORD=<the seed's e2e_password> \
//     --dart-define=NEOPBX_TEST_TOTP_SECRET=<the seed's second_factor_totp_secret>
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/app.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/dialpad/dial_screen.dart';

import '../test/support/totp.dart';

const url = String.fromEnvironment('NEOPBX_TEST_URL');
const password = String.fromEnvironment('NEOPBX_TEST_PASSWORD');
const totpSecret = String.fromEnvironment('NEOPBX_TEST_TOTP_SECRET');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  var surfaceConverted = false;
  Future<void> shot(WidgetTester tester, String name) async {
    // Android draws into a texture until this runs; once is enough.
    if (defaultTargetPlatform == TargetPlatform.android && !surfaceConverted) {
      await binding.convertFlutterSurfaceToImage();
      surfaceConverted = true;
    }
    await tester.pumpAndSettle();
    await binding.takeScreenshot(name);
  }

  Future<void> waitFor(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 30)}) async {
    final end = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) fail('waited ${timeout.inSeconds} s for $finder');
      await tester.pump(const Duration(milliseconds: 200));
    }
    await tester.pumpAndSettle();
  }

  Future<void> signIn(WidgetTester tester, String username, {String? shotPrefix}) async {
    await waitFor(tester, find.byKey(const ValueKey('address')));
    await tester.enterText(find.byKey(const ValueKey('address')), url);
    if (shotPrefix != null) await shot(tester, '$shotPrefix-address');
    await tester.tap(find.text('Continue'));
    await waitFor(tester, find.byKey(const ValueKey('password')));
    await tester.enterText(find.byKey(const ValueKey('username')), username);
    await tester.enterText(find.byKey(const ValueKey('password')), password);
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    if (shotPrefix != null) await shot(tester, '$shotPrefix-password');
    await tester.tap(find.text('Sign in'));
  }

  testWidgets('sign in with a password and a second factor, switch, sign out', (tester) async {
    expect(url, isNotEmpty, reason: 'NEOPBX_TEST_URL names the test server');
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          secretStoreProvider.overrideWithValue(PlatformSecretStore()),
          preferencesProvider.overrideWithValue(PlatformPreferencesStore()),
        ],
        child: const NeoPbxApp(),
      ),
    );
    await tester.pumpAndSettle();

    // A password: the owner of the sample company, extension 200.
    await signIn(tester, 'e2e_owner', shotPrefix: 'sign-in-light');
    await waitFor(tester, find.text('Skip'));
    await shot(tester, 'first-run-light');
    await tester.tap(find.text('Skip'));
    await waitFor(tester, find.byType(DialScreen));
    await waitFor(tester, find.text('Extension 200'));
    expect(find.textContaining('Fernhill IT'), findsWidgets);
    await shot(tester, 'dial-pad-light');
    for (final d in ['2', '0']) {
      await tester.tap(find.bySemanticsLabel(d));
    }
    await tester.pumpAndSettle();
    await shot(tester, 'dial-pad-typing-light');

    // The gallery, then the dark theme.
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Component gallery'), 300);
    await tester.ensureVisible(find.text('Component gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Component gallery'));
    await tester.pumpAndSettle();
    await shot(tester, 'gallery-light');
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Dark'), -300);
    await tester.ensureVisible(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Component gallery'), 300);
    await tester.ensureVisible(find.text('Component gallery'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Component gallery'));
    await tester.pumpAndSettle();
    await shot(tester, 'gallery-dark');
    await tester.tap(find.bySemanticsLabel('Back'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Add a phone system'), -300);
    await tester.ensureVisible(find.text('Add a phone system'));
    await tester.pumpAndSettle();

    // A second factor: the same server with the account that has one.
    await tester.tap(find.text('Add a phone system'));
    await signIn(tester, 'e2e_second_factor', shotPrefix: 'sign-in-dark');
    await waitFor(tester, find.byKey(const ValueKey('code')));
    await shot(tester, 'sign-in-dark-code');
    await tester.enterText(find.byKey(const ValueKey('code')), totp(totpSecret, DateTime.now()));
    await tester.tap(find.text('Sign in'));
    await waitFor(tester, find.byType(DialScreen));
    await shot(tester, 'dial-pad-dark');

    // Signing in again to the same address replaces its account.
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Ada Kim'), findsWidgets);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in again'), findsOneWidget);
    expect(find.textContaining('Signed out'), findsWidgets);
  });
}
