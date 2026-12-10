// Pictures of the strip's states from the real app on Linux, light and
// dark, for the pull request and the owner (concept C). It runs on the
// desktop calling stack like desktop_calling_test.dart:
//
//   DESKTOP_TEST=integration_test/desktop_strip_shots_test.dart tool/ci_desktop_calling.sh
//
// The harness writes each picture to CALL_ENGINE_SHOT_DIR/<theme>-<state>.png.
// It checks no audio; desktop_calling_test.dart does.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:call_engine/call_engine.dart' as ce;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/app.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/app/router.dart';
import 'package:neopbx/core/platform/desktop_window.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/calls/call_state.dart';
import 'package:neopbx/features/desktop/desktop_link.dart';
import 'package:neopbx/features/desktop/desktop_providers.dart';
import 'package:neopbx/features/desktop/phone_link_sheet.dart';
import 'package:neopbx/features/desktop/strip/strip_state.dart';
import 'package:neopbx/features/settings/settings_providers.dart';

const _serverUrl = String.fromEnvironment('NEOPBX_TEST_URL');
const _password = String.fromEnvironment('NEOPBX_TEST_PASSWORD');
const _controlUrl = String.fromEnvironment('NEOPBX_CONTROL_URL');

class _Control {
  _Control(this._base);

  final Uri _base;
  final HttpClient _http = HttpClient();

  Future<void> post(String path, [Map<String, Object?> body = const {}]) async {
    final req = await _http.postUrl(_base.resolve(path));
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode(body));
    final resp = await req.close();
    final raw = await utf8.decodeStream(resp);
    if (resp.statusCode >= 300) throw StateError('POST $path: ${resp.statusCode} $raw');
  }

  void close() => _http.close(force: true);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('desktop: the strip in every state, light and dark', (tester) async {
    final control = _Control(Uri.parse(_controlUrl));
    addTearDown(control.close);

    Future<void> pumpFor(Duration d) async {
      final end = DateTime.now().add(d);
      while (DateTime.now().isBefore(end)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    Future<T> wait<T>(Future<T> f) async {
      var done = false;
      unawaited(f.whenComplete(() => done = true));
      while (!done) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      return f;
    }

    Future<void> until(bool Function() ok, String label, {int seconds = 30}) async {
      final end = DateTime.now().add(Duration(seconds: seconds));
      while (!ok()) {
        if (DateTime.now().isAfter(end)) fail('timed out: $label');
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    // Jonas (201) has a profile picture, the others show their initials.
    await control.post('/step/seed-picture', {'number': '201'});

    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          secretStoreProvider.overrideWithValue(platformSecretStore()),
          preferencesProvider.overrideWithValue(PlatformPreferencesStore()),
        ],
        child: const NeoPbxApp(),
      ),
    );
    await pumpFor(const Duration(milliseconds: 500));
    await until(() => find.byKey(const ValueKey('address')).evaluate().isNotEmpty, 'sign-in');
    await tester.enterText(find.byKey(const ValueKey('address')), _serverUrl);
    await tester.tap(find.text('Continue'));
    await until(() => find.byKey(const ValueKey('password')).evaluate().isNotEmpty, 'password');
    await tester.enterText(find.byKey(const ValueKey('username')), 'e2e_owner');
    await tester.enterText(find.byKey(const ValueKey('password')), _password);
    await tester.tap(find.text('Sign in'));
    await until(() => find.text('Skip').evaluate().isNotEmpty, 'skip');
    await skipFirstRun(tester);
    await until(() => find.byKey(const ValueKey('strip')).evaluate().isNotEmpty, 'strip');

    final c = ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('strip'))));
    final calls = c.read(mobileCallServiceProvider);
    final systemId = c.read(activeSystemProvider)!.id;
    await until(
      () => calls.registrationStateOf(systemId) == ce.RegistrationState.registered,
      'registration',
      seconds: 35,
    );
    final strip = c.read(stripProvider.notifier);

    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      await wait(c.read(themeModeProvider.notifier).set(theme));
      Future<void> shot(String state) async {
        await pumpFor(const Duration(milliseconds: 1200));
        await control.post('/step/desktop-shot', {'name': '${theme.name}-$state'});
      }

      // Folded at the edge, then the field open with a search.
      strip.fold();
      await shot('idle');
      strip.dial();
      await pumpFor(const Duration(milliseconds: 600));
      strip.type('20');
      await pumpFor(const Duration(milliseconds: 400));
      await shot('dial');
      strip.fold();

      // Phone B calls: it rings in the column, and folded in the strip.
      await control.post('/step/call-from-b', {'target': '200'});
      await until(() => calls.current?.phase == CallPhase.incoming, 'ringing');
      await shot('incoming');
      strip.fold();
      await shot('incoming-folded');

      // Answered; phone C calls during it; both calls; the transfer sheet.
      calls.answer();
      await until(() => calls.current?.phase == CallPhase.active, 'answered');
      await wait(control.post('/step/wait-b-answered'));
      strip.show(StripSection.call);
      await shot('call');
      // The transfer sheet works on one call.
      await tester.tap(find.text('Transfer').first);
      await pumpFor(const Duration(milliseconds: 800));
      await shot('transfer');
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await pumpFor(const Duration(milliseconds: 400));
      strip.fold();
      await shot('call-folded');
      strip.show(StripSection.call);
      await control.post('/step/call-from-c', {'target': '200'});
      await until(() => calls.current?.waiting != null, 'a call waits');
      await shot('waiting');
      calls.holdAndAnswer();
      await until(() => calls.current?.onHoldCall != null && calls.current?.waiting == null, 'two calls');
      await shot('two');
      await control.post('/step/hangup-c');
      await until(() => calls.current?.onHoldCall == null, 'C hung up', seconds: 20);
      calls.hangUp();
      await until(() => calls.current == null, 'ended', seconds: 20);

      // A call declined, then the sections.
      await control.post('/step/call-from-b', {'target': '200'});
      await until(() => calls.current?.phase == CallPhase.incoming, 'ringing again');
      calls.decline();
      await until(() => calls.current == null, 'declined', seconds: 20);
      strip.show(StripSection.recent);
      await shot('missed');
      for (final (section, name) in [
        (StripSection.team, 'team'),
        (StripSection.voicemail, 'voicemail'),
        (StripSection.chat, 'chat'),
        (StripSection.settings, 'settings'),
      ]) {
        strip.show(section);
        await shot(name);
      }

      // Made wider: a list and its detail side by side.
      await wait(c.read(desktopSettingsProvider.notifier).setColumnWidth(700));
      strip.show(StripSection.recent);
      // The chosen call's detail loads beside the list.
      await pumpFor(const Duration(seconds: 3));
      await shot('wide');
      await wait(c.read(desktopSettingsProvider.notifier).setColumnWidth(StripSize.column));

      // Docked on the left edge.
      await wait(c.read(desktopSettingsProvider.notifier).setEdge(DockEdge.left));
      strip.show(StripSection.recent);
      await shot('docked-left');
      await wait(c.read(desktopSettingsProvider.notifier).setEdge(DockEdge.right));

      // A tel: link to an emergency number (#1184).
      strip.show(StripSection.recent);
      final router = c.read(routerProvider);
      unawaited(
        showPhoneLinkSheet(
          router.routerDelegate.navigatorKey.currentContext!,
          const PhoneLink(number: '112', scheme: 'tel'),
        ),
      );
      await until(() => find.byKey(const ValueKey('phone-link-emergency')).evaluate().isNotEmpty, 'link sheet');
      await shot('link-emergency');
      Navigator.of(tester.element(find.byKey(const ValueKey('phone-link-sheet')))).pop();
      // Folded only once the sheet has slid out, as Esc closes it first.
      await until(() => find.byKey(const ValueKey('phone-link-sheet')).evaluate().isEmpty, 'sheet closed');
      await pumpFor(const Duration(milliseconds: 500));
      strip.fold();
    }
  });
}

/// Taps Skip on the first run until it has gone: a tap while the page still
/// slides in does not reach the button (a macOS run timed out on that).
Future<void> skipFirstRun(WidgetTester tester) async {
  for (var i = 0; i < 20 && find.text('Skip').evaluate().isNotEmpty; i++) {
    await tester.tap(find.text('Skip'), warnIfMissed: false);
    for (var j = 0; j < 5; j++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
  expect(find.text('Skip'), findsNothing, reason: 'the first run did not take the tap on Skip');
}
