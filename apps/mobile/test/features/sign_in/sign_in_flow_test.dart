import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/app_session.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/sign_in/sign_in_controller.dart';

import '../../../tool/src/fake_server.dart';
import '../../../tool/src/paths.dart';
import '../../support/memory_install_key.dart';

void main() {
  late FakeNeoPbx server;
  late String url;
  late ProviderContainer container;
  late MemorySecretStore secrets;
  late MemoryInstallKeyStore keys;

  setUp(() async {
    HttpOverrides.global = null;
    server = FakeNeoPbx(goldenDir: goldenCasesDir);
    url = (await server.start()).toString();
    secrets = MemorySecretStore();
    keys = MemoryInstallKeyStore();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(allowPlainHttp: true)),
        secretStoreProvider.overrideWithValue(secrets),
        preferencesProvider.overrideWithValue(MemoryPreferencesStore()),
        installKeyStoreProvider.overrideWithValue(keys),
        sessionRefreshLockProvider.overrideWithValue(MemorySessionRefreshLock()),
      ],
    );
    container.listen(signInProvider, (_, _) {});
  });
  tearDown(() async {
    container.dispose();
    await server.close();
  });

  SignInFlow flow() => container.read(signInProvider.notifier);
  SignInState state() => container.read(signInProvider);

  test('discovery runs first without cookies or key creation and exposes only offered methods', () async {
    server.passwordSignIn = false;
    server.passkeySignIn = true;
    server.passkeyPlatforms = const ['desktop']; // non-matching on iOS/Android, matching on Linux test runner
    await flow().checkAddress(url);
    expect(state().step, SignInStep.password);
    expect(state().version, '0.0.0-fake');
    expect(state().passwordEnabled, isFalse);
    expect(state().providers.single.name, 'Fernhill Login');
    expect(server.requests, ['GET /api/app/discovery']);
    expect(server.sawCookieOnAppRequest, isFalse);
    expect(keys.keyIds, isEmpty, reason: 'install key is created on first sign-in use, not discovery');
  });

  test('discovery hides providers when server offers no return URL this app handles', () async {
    server.returnUrls = const ['https://pbx.example.com/app/return'];
    await flow().checkAddress(url);
    expect(state().step, SignInStep.password);
    expect(state().providers, isEmpty);
  });

  test('a NeoPBX server too old for app sessions reports serverTooOld without falling back to cookies', () async {
    server.oldServer = true;
    await flow().checkAddress(url);
    expect(state().step, SignInStep.address);
    expect(state().problem, SignInProblem.serverTooOld);
    expect(server.requests, ['GET /api/app/discovery', 'GET /api/health']);
    expect(server.requests, isNot(contains('GET /api/auth/sign-in-options')));
    expect(server.requests, isNot(contains('POST /api/auth/login')));
    expect(secrets.values, isEmpty);
  });

  test('a server requiring a newer app protocol reports appTooOld', () async {
    server.minimumAppVersion = 2;
    await flow().checkAddress(url);
    expect(state().step, SignInStep.address);
    expect(state().problem, SignInProblem.appTooOld);
  });

  test('an address without a NeoPBX, or none at all, is said so', () async {
    await flow().checkAddress('');
    expect(state().problem, SignInProblem.addressEmpty);
    await flow().checkAddress('http://127.0.0.1:1');
    expect(state().problem, SignInProblem.network);
    await flow().checkAddress('$url/elsewhere');
    expect(state().step, SignInStep.password, reason: 'a path is dropped, the server is the same');
  });

  test('plain http is refused when the build does not allow it', () async {
    final strict = ProviderContainer(
      overrides: [
        secretStoreProvider.overrideWithValue(MemorySecretStore()),
        preferencesProvider.overrideWithValue(MemoryPreferencesStore()),
        installKeyStoreProvider.overrideWithValue(MemoryInstallKeyStore()),
      ],
    );
    addTearDown(strict.dispose);
    strict.listen(signInProvider, (_, _) {});
    await strict.read(signInProvider.notifier).checkAddress(url);
    expect(strict.read(signInProvider).problem, SignInProblem.plainHttp);
    expect(server.requests, isEmpty);
  });

  test('password sign-in uses /api/app/sign-in/password with DPoP and stores token pair without cookies', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_owner', server.password);
    expect(state().step, SignInStep.done);
    expect(server.requests, contains('POST /api/app/sign-in/password'));
    expect(server.requests, isNot(contains('POST /api/auth/login')));
    expect(server.sawCookieOnAppRequest, isFalse);

    final systems = container.read(phoneSystemsProvider).value!;
    final s = systems.active!;
    expect(s.name, 'Fernhill IT head office');
    expect(s.displayName, 'Clara Fernhill');
    expect(s.extension, '200');
    expect(s.signedIn, isTrue);
    expect(s.installKeyId, isNotEmpty);
    expect(await keys.hasKey(s.installKeyId), isTrue);

    final rawSecret = await secrets.read(s.sessionKey);
    expect(rawSecret, isNotNull);
    final creds = AppSessionCredentials.decode(rawSecret);
    expect(creds, isNotNull);
    expect(creds!.keyId, s.installKeyId);
    expect(creds.accessToken, startsWith('at_'));
    expect(creds.refreshToken, startsWith('rt_'));
    expect(rawSecret, isNot(contains('neopbx.sid')));
  });

  test(
    'a wrong password shows the server sentence, stores nothing, and abandoning cleans up the pending key',
    () async {
      await flow().checkAddress(url);
      await flow().signIn('e2e_owner', 'wrong');
      expect(state().problem, SignInProblem.refused);
      expect(state().serverMessage, 'Wrong username or password.');
      expect(secrets.values, isEmpty);
      expect(keys.keyIds, isNotEmpty);

      flow().otherAddress();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(keys.keyIds, isEmpty, reason: 'uncommitted install key is removed when leaving sign-in');
    },
  );

  test('account requiring second-factor enrolment shows mustEnrol and stores nothing', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_must_enrol', server.password);
    expect(state().problem, SignInProblem.mustEnrol);
    expect(secrets.values, isEmpty);
  });

  test('second factor uses /api/app/sign-in/second-factor bound to the same install key', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_second_factor', server.password);
    expect(state().step, SignInStep.secondFactor);
    expect(state().methods, ['totp', 'recovery_code']);

    await flow().submitCode('000000');
    expect(state().step, SignInStep.secondFactor);
    expect(state().problem, SignInProblem.refused);
    expect(state().serverMessage, 'The code is wrong or was used already.');

    flow().useRecovery(true);
    await flow().submitCode(server.recoveryCode);
    expect(state().step, SignInStep.done);
    expect(
      server.requests,
      containsAllInOrder(['POST /api/app/sign-in/password', 'POST /api/app/sign-in/second-factor']),
    );
    expect(server.sawCookieOnAppRequest, isFalse);

    final active = container.read(phoneSystemsProvider).value!.active!;
    expect(active.signedIn, isTrue);
    expect(active.username, 'e2e_second_factor');
    expect(active.displayName, 'Ada Kim');
  });

  test('signing out ends the app session on the server, deletes its key, and signing in again keeps the id', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_owner', server.password);
    final first = container.read(phoneSystemsProvider).value!.active!;
    final firstKeyId = first.installKeyId;
    final firstSessionId = server.activeAppSessionIds.single;

    await container.read(phoneSystemsProvider.notifier).signOut(first.id);
    expect(server.requests, contains('DELETE /api/me/app-sessions/$firstSessionId'));
    expect(server.activeAppSessionIds, isEmpty);
    expect(await keys.hasKey(firstKeyId), isFalse);
    expect(container.read(phoneSystemsProvider).value!.active!.signedIn, isFalse);

    container.invalidate(signInProvider);
    container.listen(signInProvider, (_, _) {});
    await flow().resume(first.id);
    expect(state().username, 'e2e_owner');
    await flow().signIn('e2e_owner', server.password);

    final systems = container.read(phoneSystemsProvider).value!.systems;
    expect(systems, hasLength(1));
    expect(systems.single.id, first.id);
    expect(systems.single.signedIn, isTrue);
    expect(systems.single.installKeyId, isNot(firstKeyId));
    expect(await keys.hasKey(systems.single.installKeyId), isTrue);
  });
}
