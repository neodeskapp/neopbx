import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/platform/browser_sign_in.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/sign_in/sign_in_controller.dart';

import '../../../tool/src/fake_server.dart';
import '../../../tool/src/paths.dart';

/// The system browser, played by following the fake server's redirect.
class _Browser implements BrowserSignIn {
  Uri? opened;
  bool cancel = false;
  Uri? Function(Uri redirect)? tamper;

  @override
  Future<Uri?> authenticate(Uri start) async {
    opened = start;
    if (cancel) return null;
    final client = HttpClient();
    final request = await client.getUrl(start);
    request.followRedirects = false;
    final response = await request.close();
    await response.drain<void>();
    client.close();
    final location = response.headers.value(HttpHeaders.locationHeader);
    if (location == null) return null;
    final uri = Uri.parse(location);
    return tamper == null ? uri : tamper!(uri);
  }
}

void main() {
  late FakeNeoPbx server;
  late String url;
  late ProviderContainer container;
  late MemorySecretStore secrets;
  late _Browser browser;

  setUp(() async {
    HttpOverrides.global = null;
    server = FakeNeoPbx(goldenDir: goldenCasesDir);
    url = (await server.start()).toString();
    secrets = MemorySecretStore();
    browser = _Browser();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(allowPlainHttp: true)),
        secretStoreProvider.overrideWithValue(secrets),
        preferencesProvider.overrideWithValue(MemoryPreferencesStore()),
        browserSignInProvider.overrideWithValue(browser),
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

  test('checks that a NeoPBX answers and offers its providers', () async {
    await flow().checkAddress(url);
    expect(state().step, SignInStep.password);
    expect(state().version, '0.0.0-fake');
    expect(state().providers.single.name, 'Fernhill Login');
    expect(server.requests, containsAllInOrder(['GET /api/health', 'GET /api/auth/sign-in-options']));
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
      ],
    );
    addTearDown(strict.dispose);
    strict.listen(signInProvider, (_, _) {});
    await strict.read(signInProvider.notifier).checkAddress(url);
    expect(strict.read(signInProvider).problem, SignInProblem.plainHttp);
    expect(server.requests, isEmpty);
  });

  test('password sign-in stores the phone system with its session, name and extension', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_owner', server.password);
    expect(state().step, SignInStep.done);
    final systems = container.read(phoneSystemsProvider).value!;
    final s = systems.active!;
    expect(s.name, 'Fernhill IT head office');
    expect(s.displayName, 'Clara Fernhill');
    expect(s.extension, '200');
    expect(s.signedIn, isTrue);
    expect(await secrets.read(s.sessionKey), contains('neopbx.sid'));
  });

  test('a wrong password shows the server sentence and stores nothing', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_owner', 'wrong');
    expect(state().problem, SignInProblem.refused);
    expect(state().serverMessage, 'Wrong username or password.');
    expect(secrets.values, isEmpty);
  });

  test('the second factor takes the app code or a recovery code', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_second_factor', server.password);
    expect(state().step, SignInStep.secondFactor);
    expect(state().methods, ['totp', 'recovery_code']);
    await flow().submitCode('000000');
    expect(state().problem, SignInProblem.refused);
    expect(state().serverMessage, 'The code is wrong or was used already.');
    flow().useRecovery(true);
    await flow().submitCode(server.recoveryCode);
    expect(state().step, SignInStep.done);
    expect(container.read(phoneSystemsProvider).value!.active!.signedIn, isTrue);
  });

  test('an identity provider signs in through the browser with PKCE when the server can', () async {
    server.appSignIn = true;
    await flow().checkAddress(url);
    await flow().provider(state().providers.single);
    expect(state().step, SignInStep.done);
    final start = browser.opened!;
    expect(start.path, '/api/auth/oidc/1/start');
    expect(start.queryParameters['app_redirect_uri'], appRedirectUri);
    expect(start.queryParameters['app_code_challenge_method'], 'S256');
    expect(server.requests, contains('POST /api/auth/app/exchange'));
  });

  test('without the server side it says so; closing the browser changes nothing', () async {
    await flow().checkAddress(url);
    await flow().provider(state().providers.single);
    expect(state().problem, SignInProblem.providerUnsupported);
    expect(browser.opened, isNull, reason: 'the browser does not open for a server that cannot finish');
    server.appSignIn = true;
    browser.cancel = true;
    await flow().provider(state().providers.single);
    expect(state().step, SignInStep.password);
    expect(state().problem, isNull);
  });

  test('a forged OIDC app_state or wrong callback path is refused without exchanging the code', () async {
    server.appSignIn = true;
    await flow().checkAddress(url);

    browser.tamper = (u) => u.replace(queryParameters: {...u.queryParameters, 'app_state': 'forged'});
    await flow().provider(state().providers.single);
    expect(state().problem, SignInProblem.providerFailed);
    expect(server.requests, isNot(contains('POST /api/auth/app/exchange')));
    expect(secrets.values, isEmpty);

    browser.tamper = (u) => u.replace(path: '/elsewhere');
    await flow().provider(state().providers.single);
    expect(state().problem, SignInProblem.providerFailed);
    expect(server.requests, isNot(contains('POST /api/auth/app/exchange')));
    expect(secrets.values, isEmpty);
  });

  test('signing in again keeps the phone system and its id', () async {
    await flow().checkAddress(url);
    await flow().signIn('e2e_owner', server.password);
    final id = container.read(phoneSystemsProvider).value!.active!.id;
    await container.read(phoneSystemsProvider.notifier).signOut(id);
    expect(server.requests.last, 'POST /api/auth/logout');
    expect(container.read(phoneSystemsProvider).value!.active!.signedIn, isFalse);
    container.invalidate(signInProvider);
    container.listen(signInProvider, (_, _) {});
    await flow().resume(id);
    expect(state().username, 'e2e_owner');
    await flow().signIn('e2e_owner', server.password);
    final systems = container.read(phoneSystemsProvider).value!.systems;
    expect(systems, hasLength(1));
    expect(systems.single.id, id);
    expect(systems.single.signedIn, isTrue);
  });
}
