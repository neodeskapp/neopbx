import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/app_session.dart';
import 'package:neopbx/core/phone_systems/connection.dart';
import 'package:neopbx/core/platform/app_security.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/settings/app_lock_guard.dart';
import 'package:neopbx/features/settings/settings_providers.dart';
import 'package:neopbx/features/sign_in/sign_in_controller.dart';

import '../../../tool/src/fake_server.dart';
import '../../../tool/src/paths.dart';
import '../../support/memory_install_key.dart';

AppSessionCredentials _expireAccess(AppSessionCredentials c) => AppSessionCredentials(
  sessionId: c.sessionId,
  keyId: c.keyId,
  accessToken: c.accessToken,
  refreshToken: c.refreshToken,
  accessExpiresAt: DateTime.now().toUtc().subtract(const Duration(minutes: 1)),
  refreshExpiresAt: c.refreshExpiresAt,
);

void main() {
  test('app lock guards refresh token use on cold start and after timeout without wiping session', () async {
    HttpOverrides.global = null;
    var wallClock = DateTime.utc(2026, 12, 7, 15, 0);
    var monoClock = Duration.zero;

    final server = FakeNeoPbx(goldenDir: goldenCasesDir);
    final url = (await server.start()).toString();
    addTearDown(server.close);

    final prefs = MemoryPreferencesStore();
    final secrets = MemorySecretStore();
    final keys = MemoryInstallKeyStore();
    final bio = FakeBiometricAuthenticator(nextResult: false);
    final shield = FakeAppSwitcherShield(elapsedRealtime: 10000);

    ProviderContainer makeContainer() => ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(allowPlainHttp: true)),
        preferencesProvider.overrideWithValue(prefs),
        secretStoreProvider.overrideWithValue(secrets),
        installKeyStoreProvider.overrideWithValue(keys),
        sessionRefreshLockProvider.overrideWithValue(MemorySessionRefreshLock()),
        biometricAuthenticatorProvider.overrideWithValue(bio),
        appSwitcherShieldProvider.overrideWithValue(shield),
        settingsClockProvider.overrideWithValue(() => wallClock),
        monotonicClockProvider.overrideWithValue(() => monoClock),
        connectionFactoryProvider.overrideWithValue(HttpConnectionFactory(client: HttpClient.new)),
      ],
    );

    // 1. Sign in via the real app routes and turn app lock on (60s timeout).
    final first = makeContainer();
    addTearDown(first.dispose);
    first.listen(signInProvider, (_, _) {});
    await first.read(signInProvider.notifier).checkAddress(url);
    await first.read(signInProvider.notifier).signIn('e2e_owner', server.password);
    expect(first.read(signInProvider).step, SignInStep.done);

    await prefs.setString(AppLockSettingsController.key, jsonEncode({'enabled': true, 'timeout_seconds': 60}));

    // Force the stored access token to look expired so the next API call needs
    // to use the refresh token via POST /api/app/refresh.
    final system = first.read(phoneSystemsProvider).value!.active!;
    final stored = AppSessionCredentials.decode(await secrets.read(system.sessionKey))!;
    await secrets.write(system.sessionKey, _expireAccess(stored).encode());

    // 2. Cold launch with app lock enabled: refresh token MUST NOT be used
    // while biometrics/passcode fails.
    final cold = makeContainer();
    addTearDown(cold.dispose);
    server.requests.clear();
    bio.nextResult = false;
    final conn = (await cold.read(connectionProvider(system.id).future))!;
    await expectLater(conn.api.getMyStatus(), throwsA(isA<AppLockRequiredException>()));
    expect(bio.reasons, isNotEmpty, reason: 'refresh prompted biometrics or device passcode');
    expect(
      server.requests.where((r) => r == 'POST /api/app/refresh'),
      isEmpty,
      reason: 'refresh token never leaves the phone while locked',
    );
    expect(
      AppSessionCredentials.decode(await secrets.read(system.sessionKey)),
      isNotNull,
      reason: 'app lock refusal must not wipe stored session',
    );

    // 3. Once unlocked with biometrics/passcode, refresh succeeds cleanly.
    bio.nextResult = true;
    await conn.api.getMyStatus();
    expect(server.requests.where((r) => r == 'POST /api/app/refresh'), hasLength(1));

    // 4. Backgrounding within the 60s timeout does NOT block refresh.
    final rotated1 = AppSessionCredentials.decode(await secrets.read(system.sessionKey))!;
    await secrets.write(system.sessionKey, _expireAccess(rotated1).encode());
    final guard = cold.read(appLockGuardProvider);
    guard.markBackgrounded(wallNow: wallClock, monoNow: monoClock);
    guard.updateBackgroundBootMs(shield.elapsedRealtime);
    wallClock = wallClock.add(const Duration(seconds: 20));
    monoClock = monoClock + const Duration(seconds: 20);
    shield.elapsedRealtime = 10000 + 20000;
    bio.reasons.clear();
    bio.nextResult = false;
    // Force a fresh connection reading the expired access token (simulating
    // proactive expiry within timeout).
    cold.invalidate(connectionProvider(system.id));
    final connWithin = (await cold.read(connectionProvider(system.id).future))!;
    await connWithin.api.getMyStatus();
    expect(bio.reasons, isEmpty, reason: 'within chosen timeout, no re-prompt needed');
    expect(server.requests.where((r) => r == 'POST /api/app/refresh'), hasLength(2));

    // 5. After the 60s timeout elapses, refresh is blocked again until unlocked.
    final rotated2 = AppSessionCredentials.decode(await secrets.read(system.sessionKey))!;
    await secrets.write(system.sessionKey, _expireAccess(rotated2).encode());
    wallClock = wallClock.add(const Duration(seconds: 90));
    monoClock = monoClock + const Duration(seconds: 90);
    shield.elapsedRealtime = 10000 + 110000;
    cold.invalidate(connectionProvider(system.id));
    final connAfter = (await cold.read(connectionProvider(system.id).future))!;
    bio.nextResult = false;
    await expectLater(connAfter.api.getMyStatus(), throwsA(isA<AppLockRequiredException>()));
    expect(server.requests.where((r) => r == 'POST /api/app/refresh'), hasLength(2));
    expect(guard.isLocked, isTrue);

    // 6. Unlocking with biometrics/passcode allows the refresh immediately.
    bio.nextResult = true;
    await connAfter.api.getMyStatus();
    expect(server.requests.where((r) => r == 'POST /api/app/refresh'), hasLength(3));
    expect(guard.isLocked, isFalse);

    // 7. Turning app lock off lets refresh run without prompting.
    await cold.read(appLockSettingsProvider.notifier).setEnabled(false);
    final rotated3 = AppSessionCredentials.decode(await secrets.read(system.sessionKey))!;
    await secrets.write(system.sessionKey, _expireAccess(rotated3).encode());
    cold.invalidate(connectionProvider(system.id));
    final connOff = (await cold.read(connectionProvider(system.id).future))!;
    bio.reasons.clear();
    bio.nextResult = false;
    await connOff.api.getMyStatus();
    expect(bio.reasons, isEmpty);
    expect(server.requests.where((r) => r == 'POST /api/app/refresh'), hasLength(4));
  });
}
