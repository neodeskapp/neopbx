// The phone app's push test on an Android emulator against a seeded NeoPBX
// server with Asterisk, the phone farm and the push relay with a fake Google
// service (docs/mobile.md, "Push"; tool/ci_android_push.sh).
//
// On the device this test signs in, gets a push token the way Firebase gives
// one, and waits until the app registered it with the server. The host then
// closes the app and checks, with the app's process gone:
//   - a call to the person reaches the fake Google service as a wake, rings
//     the phone out loud over the lock screen, names the caller from the
//     server, is answered over the lock screen and has two-way audio
//     (/step/push-call)
//   - a chat message reaches the fake Google service as a wake and shows a
//     notification with its text, read from the server (/step/push-message)
//
// The same build is the app the wakes start: once the device part has run, a
// file in the app's folder makes main() start the app itself.
import 'dart:convert';
import 'dart:io';

import 'package:call_engine/call_engine.dart' as ce;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:neopbx/app/app.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/dialpad/dial_screen.dart';
import 'package:neopbx/features/push/push_providers.dart';
import 'package:neopbx/main.dart' as app;

const _serverUrl = String.fromEnvironment('NEOPBX_TEST_URL');
const _password = String.fromEnvironment('NEOPBX_TEST_PASSWORD');
const _controlUrl = String.fromEnvironment('NEOPBX_CONTROL_URL');

/// Written when the device part has run: from then on this build is the app.
const _appMode = '/data/user/0/org.neopbx.app/files/neopbx-push-test-done';

/// A push token as Firebase would give one: only what the relay accepts.
const _testToken = 'neopbx-e2e-emulator-token-0123456789abcdef0123456789abcdef';

Future<void> _post(String path, [Map<String, Object?> body = const {}]) async {
  final http = HttpClient();
  try {
    final req = await http.postUrl(Uri.parse(_controlUrl).resolve(path));
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode(body));
    final resp = await req.close();
    final raw = await utf8.decodeStream(resp);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw StateError('Control API POST $path failed (${resp.statusCode}): $raw');
    }
  } finally {
    http.close(force: true);
  }
}

void main() {
  if (File(_appMode).existsSync()) {
    debugPrint('NeoPBX push test: starting the app');
    app.main();
    return;
  }
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, bool Function() ready, String what, {int seconds = 30}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (!ready()) {
      if (DateTime.now().isAfter(end)) fail('Timed out after ${seconds}s waiting for $what');
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  testWidgets('signs in and registers this phone for push', (tester) async {
    expect(_serverUrl, isNotEmpty, reason: 'NEOPBX_TEST_URL is required');
    expect(_password, isNotEmpty, reason: 'NEOPBX_TEST_PASSWORD is required');
    expect(_controlUrl, isNotEmpty, reason: 'NEOPBX_CONTROL_URL is required');

    // The container main() makes: push and calls run with it.
    // Not disposed at the end: that closes the app's connections while the
    // dial pad may still be loading, and the late error fails the test. The
    // harness ends the app's process next anyway.
    final container = app.createAppContainer();
    await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const NeoPbxApp()));
    await tester.pump(const Duration(milliseconds: 500));

    await waitFor(tester, () => find.byKey(const ValueKey('address')).evaluate().isNotEmpty, 'the sign-in');
    await tester.enterText(find.byKey(const ValueKey('address')), _serverUrl);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Continue'));
    await waitFor(tester, () => find.byKey(const ValueKey('password')).evaluate().isNotEmpty, 'the password');
    await tester.enterText(find.byKey(const ValueKey('username')), 'e2e_owner');
    await tester.enterText(find.byKey(const ValueKey('password')), _password);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.tap(find.text('Sign in'));
    await waitFor(tester, () => find.text('Skip').evaluate().isNotEmpty, 'the first run');
    await tester.tap(find.text('Skip'));
    await waitFor(tester, () => find.byType(DialScreen).evaluate().isNotEmpty, 'the dial pad');

    final calls = container.read(mobileCallServiceProvider);
    final push = container.read(pushServiceProvider);
    final systemId = container.read(activeSystemProvider)!.id;
    await waitFor(
      tester,
      () => calls.registrationStateOf(systemId) == ce.RegistrationState.registered,
      'SIP registration',
      seconds: 35,
    );
    final deviceId = calls.deviceIdOf(systemId)!;

    // Firebase hands the app a token on its first start; here the harness
    // does, through the debug build's test entry.
    await tester.runAsync(() => _post('/step/push-token', {'token': _testToken}));
    await waitFor(tester, () => push.isRegistered(systemId), 'the push registration', seconds: 30);
    expect(push.tokens?.fcmToken, _testToken);
    await tester.runAsync(() => _post('/step/push-ready', {'device_id': deviceId}));

    File(_appMode).createSync(recursive: true);
  });
}
