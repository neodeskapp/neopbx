@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/features/sign_in/sign_in_controller.dart';

import '../../support/harness.dart';

/// A sign-in that stands still at [preset] and records what it is asked.
class _Preset extends SignInFlow {
  _Preset(this.preset);

  final SignInState preset;
  final asked = <String>[];

  @override
  SignInState build() => preset;

  @override
  Future<void> checkAddress(String text) async => asked.add('address $text');

  @override
  Future<void> signIn(String username, String password) async => asked.add('password $username');

  @override
  Future<void> submitCode(String code) async => asked.add('code $code');
}

final _address = ServerAddress.parse('pbx.fernhill.example').$1!;

void main() {
  final states = {
    'address': const SignInState(),
    'address-problem': const SignInState(problem: SignInProblem.notNeoPbx),
    'password': SignInState(
      step: SignInStep.password,
      address: _address,
      version: '0.0.92',
      providers: const [SignInProvider('1', 'Fernhill Login')],
      username: 'e2e_owner',
    ),
    'password-refused': SignInState(
      step: SignInStep.password,
      address: _address,
      version: '0.0.92',
      problem: SignInProblem.refused,
      serverMessage: 'Wrong username or password.',
    ),
    'code': SignInState(step: SignInStep.secondFactor, address: _address, methods: const ['totp', 'recovery_code']),
  };
  for (final e in states.entries) {
    for (final dark in [false, true]) {
      testWidgets('sign-in ${e.key}, ${dark ? 'dark' : 'light'}', (tester) async {
        await pumpApp(
          tester,
          systems: [],
          pixelRatio: 1,
          dark: dark,
          overrides: [signInProvider.overrideWith(() => _Preset(e.value))],
        );
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/sign-in-${e.key}-${dark ? 'dark' : 'light'}.png'),
        );
      });
    }
  }

  testWidgets('the screen sends what is typed and says what went wrong', (tester) async {
    final flow = _Preset(states['password-refused']!);
    await pumpApp(tester, systems: [], overrides: [signInProvider.overrideWith(() => flow)]);
    expect(find.text('Wrong username or password.'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('username')), 'e2e_owner');
    await tester.enterText(find.byKey(const ValueKey('password')), 'secret');
    await tester.tap(find.text('Sign in'));
    expect(flow.asked, ['password e2e_owner']);
  });

  testWidgets('the sign-in fits 200 % text', (tester) async {
    await pumpApp(
      tester,
      systems: [],
      textScale: 2,
      overrides: [signInProvider.overrideWith(() => _Preset(states['password']!))],
    );
    expect(tester.takeException(), isNull);
  });
}
