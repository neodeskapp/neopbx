@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/api/app_session.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/sign_in/enrolment_uri.dart';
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

  testWidgets('a server too old for app sessions shows one sentence explaining it needs an update', (tester) async {
    await pumpApp(
      tester,
      systems: [],
      overrides: [signInProvider.overrideWith(() => _Preset(const SignInState(problem: SignInProblem.serverTooOld)))],
    );
    expect(find.textContaining('too old for the app'), findsOneWidget);
  });

  testWidgets('hides password fields when discovery disables password sign-in', (tester) async {
    await pumpApp(
      tester,
      systems: [],
      overrides: [
        signInProvider.overrideWith(
          () => _Preset(
            SignInState(
              step: SignInStep.password,
              address: _address,
              version: '0.0.92',
              passwordEnabled: false,
              providers: const [SignInProvider('1', 'Fernhill Login')],
            ),
          ),
        ),
      ],
    );
    expect(find.byKey(const ValueKey('username')), findsNothing);
    expect(find.byKey(const ValueKey('password')), findsNothing);
    expect(find.text('Sign in with Fernhill Login'), findsOneWidget);
  });

  testWidgets('a phone system signed out after refused refresh shows why in the shell', (tester) async {
    await pumpApp(
      tester,
      systems: [fernhill(signedIn: false).copyWith(signedOutReason: AppSignOutReason.refreshRefused)],
    );
    expect(find.text('Your session ended on the server, so you need to sign in again.'), findsOneWidget);
    expect(find.text('Sign in again'), findsOneWidget);
  });

  testWidgets('shows passkey button only when discovery enables passkeys for this platform', (tester) async {
    await pumpApp(
      tester,
      systems: [],
      overrides: [
        signInProvider.overrideWith(
          () => _Preset(
            SignInState(step: SignInStep.password, address: _address, version: '0.0.92', passkeyEnabled: true),
          ),
        ),
      ],
    );
    expect(find.text('Sign in with a passkey'), findsOneWidget);
  });

  testWidgets('enrolment confirmation shows server and account before sending and never shows secret', (tester) async {
    const secret = 'never_show_this_enrolment_secret_12345';
    final enrol = EnrolmentLink(server: _address, secret: secret, account: 'Clara Fernhill');
    await pumpApp(
      tester,
      systems: [],
      overrides: [
        signInProvider.overrideWith(
          () => _Preset(
            SignInState(
              step: SignInStep.enrolConfirm,
              address: _address,
              pendingEnrolment: enrol,
              existingEnrolAccount: 'Ada Kim',
            ),
          ),
        ),
      ],
    );
    expect(find.text('Confirm setup'), findsOneWidget);
    expect(find.text('Phone system: pbx.fernhill.example'), findsOneWidget);
    expect(find.text('Account: Clara Fernhill'), findsOneWidget);
    expect(find.textContaining('Ada Kim'), findsOneWidget);
    expect(find.textContaining(secret), findsNothing);
    expect(find.text('Sign in to this phone system'), findsOneWidget);
  });

  testWidgets('expired setup code shows a plain sentence and buttons to try again', (tester) async {
    await pumpApp(
      tester,
      systems: [],
      overrides: [signInProvider.overrideWith(() => _Preset(const SignInState(problem: SignInProblem.enrolExpired)))],
    );
    expect(find.textContaining('expired or was already used'), findsOneWidget);
    expect(find.text('Scan QR code'), findsOneWidget);
    expect(find.text('Import setup file'), findsOneWidget);
  });

  testWidgets('incoming neopbx://enrol deep link navigates to confirmation without sending anything', (tester) async {
    const secret = 'deep_link_secret_value_1234567890';
    final enrolment = FakeEnrolmentPlatform(
      initialLink: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.fernhill.example&secret=$secret',
    );
    addTearDown(enrolment.dispose);
    await pumpApp(tester, systems: [], enrolmentPlatform: enrolment);
    expect(find.text('Confirm setup'), findsOneWidget);
    expect(find.text('Phone system: pbx.fernhill.example'), findsOneWidget);
    expect(find.textContaining(secret), findsNothing);
  });

  testWidgets('enrolConfirm renders cleanly while busy after pendingEnrolment secret is cleared', (tester) async {
    await pumpApp(
      tester,
      systems: [],
      overrides: [
        signInProvider.overrideWith(
          () => _Preset(SignInState(step: SignInStep.enrolConfirm, address: fernhill().address, busy: true)),
        ),
      ],
    );
    expect(tester.takeException(), isNull);
    expect(find.text('Confirm setup'), findsOneWidget);
    expect(find.text('Phone system: pbx.fernhill.example'), findsOneWidget);
  });

  testWidgets('Scan QR code is the first primary way in on the start screen and opens the scanner', (tester) async {
    final enrolment = FakeEnrolmentPlatform(
      qrResult: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.fernhill.example&secret=qr_start_secret_1234567890',
    );
    addTearDown(enrolment.dispose);
    await pumpApp(tester, systems: [], enrolmentPlatform: enrolment);

    final qrButton = tester.widget<NeoButton>(find.widgetWithText(NeoButton, 'Scan QR code'));
    final continueButton = tester.widget<NeoButton>(find.widgetWithText(NeoButton, 'Continue'));
    expect(qrButton.kind, NeoButtonKind.primary);
    expect(continueButton.kind, NeoButtonKind.outline);

    final qrRect = tester.getRect(find.widgetWithText(NeoButton, 'Scan QR code'));
    final addressRect = tester.getRect(find.byKey(const ValueKey('address')));
    expect(qrRect.bottom, lessThan(addressRect.top), reason: 'Scan QR code comes before typing the address');

    await tester.tap(find.widgetWithText(NeoButton, 'Scan QR code'));
    await tester.pumpAndSettle();
    expect(enrolment.scanCalls, 1);
    expect(find.text('Confirm setup'), findsOneWidget);
    expect(find.text('Phone system: pbx.fernhill.example'), findsOneWidget);
  });

  testWidgets('Scan QR code is also the first primary way in inside Add a phone system', (tester) async {
    final enrolment = FakeEnrolmentPlatform(
      qrResult: 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.fernhill.example&secret=qr_add_secret_1234567890',
    );
    addTearDown(enrolment.dispose);
    await pumpApp(tester, enrolmentPlatform: enrolment);

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add a phone system'));
    await tester.pumpAndSettle();

    final qrButton = tester.widget<NeoButton>(find.widgetWithText(NeoButton, 'Scan QR code'));
    final continueButton = tester.widget<NeoButton>(find.widgetWithText(NeoButton, 'Continue'));
    expect(qrButton.kind, NeoButtonKind.primary);
    expect(continueButton.kind, NeoButtonKind.outline);
    expect(
      tester.getRect(find.widgetWithText(NeoButton, 'Scan QR code')).bottom,
      lessThan(tester.getRect(find.byKey(const ValueKey('address'))).top),
    );

    await tester.tap(find.widgetWithText(NeoButton, 'Scan QR code'));
    await tester.pumpAndSettle();
    expect(enrolment.scanCalls, 1);
    expect(find.text('Confirm setup'), findsOneWidget);
  });
}
