// The desktop app on a Windows runner, screen by screen, in English and
// German, with a picture of the whole screen after each step: the window,
// every section, Settings down to About, the dial field, and docking to the
// screen edge folded, open and turned off again. tool/ci_desktop_walkthrough.sh
// runs it at a scaling of the runner's screen; the pictures go to
// NEOPBX_SHOT_DIR as <prefix>-<language>-<step>.png.
//
// Docked, it checks what the owner saw as black areas: the screen's work
// area gives up exactly the window's width, folded and open.
import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:neopbx/app/app.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/desktop/desktop_providers.dart';
import 'package:neopbx/features/desktop/strip/strip_state.dart';
import 'package:neopbx/features/settings/settings_providers.dart';
import 'package:neopbx/features/settings/settings_screen.dart';

const _serverUrl = String.fromEnvironment('NEOPBX_TEST_URL');
const _password = String.fromEnvironment('NEOPBX_TEST_PASSWORD');
const _shotDir = String.fromEnvironment('NEOPBX_SHOT_DIR');
const _shotScript = String.fromEnvironment('NEOPBX_SHOT_SCRIPT');
const _prefix = String.fromEnvironment('NEOPBX_SHOT_PREFIX', defaultValue: 'windows');
// 3: the runner has screens left and right of the main one, as the owner's
// PC: the walkthrough turns docking on in Settings, where the app asks for
// the screen and the edge.
const _screens = int.fromEnvironment('NEOPBX_WALK_SCREENS', defaultValue: 1);

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> waitFor(WidgetTester tester, Finder finder, {Duration timeout = const Duration(seconds: 30)}) async {
    final end = DateTime.now().add(timeout);
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) fail('Timed out after ${timeout.inSeconds}s waiting for $finder');
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> tapWhenReachable(WidgetTester tester, Finder finder) async {
    await waitFor(tester, finder.hitTestable());
    await tester.tap(finder);
  }

  Future<T> pumpWhile<T>(WidgetTester tester, Future<T> future) async {
    var done = false;
    unawaited(future.whenComplete(() => done = true));
    while (!done) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    return future;
  }

  Future<void> settle(WidgetTester tester, [int frames = 15]) async {
    for (var i = 0; i < frames; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await settle(tester);
    if (_shotDir.isEmpty || _shotScript.isEmpty) return;
    final path = '$_shotDir${Platform.pathSeparator}$_prefix-$name.png';
    final r = await pumpWhile(
      tester,
      Process.run('powershell', [
        '-NoProfile',
        '-ExecutionPolicy',
        'Bypass',
        '-File',
        _shotScript,
        '-Action',
        'shot',
        '-Path',
        path,
      ]),
    );
    expect(r.exitCode, 0, reason: 'the picture $name: ${r.stderr}');
    debugPrint('walkthrough: $name');
  }

  const windowChannel = MethodChannel('org.neopbx.app/desktop_window');
  Future<Map<Object?, Object?>?> windowState() async {
    try {
      return await windowChannel.invokeMapMethod<Object?, Object?>('state');
    } on MissingPluginException {
      return null;
    }
  }

  testWidgets('desktop walkthrough: every screen in English and German, docked and as a window', (tester) async {
    expect(_serverUrl, isNotEmpty, reason: 'NEOPBX_TEST_URL is required');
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
    await settle(tester, 5);
    final before = await pumpWhile(tester, windowState());
    await shot(tester, 'start');

    await waitFor(tester, find.byKey(const ValueKey('address')));
    await tester.enterText(find.byKey(const ValueKey('address')), _serverUrl);
    await tapWhenReachable(tester, find.text('Continue'));
    await waitFor(tester, find.byKey(const ValueKey('password')));
    await tester.enterText(find.byKey(const ValueKey('username')), 'e2e_owner');
    await tester.enterText(find.byKey(const ValueKey('password')), _password);
    await settle(tester, 2);
    await tapWhenReachable(tester, find.text('Sign in'));
    await waitFor(tester, find.text('Skip'));
    for (var i = 0; i < 20 && find.text('Skip').evaluate().isNotEmpty; i++) {
      await tester.tap(find.text('Skip'), warnIfMissed: false);
      await settle(tester, 5);
    }
    await waitFor(tester, find.byKey(const ValueKey('strip')));

    final container = ProviderScope.containerOf(tester.element(find.byKey(const ValueKey('strip'))));
    final strip = container.read(stripProvider.notifier);
    final caps = await pumpWhile(tester, container.read(dockCapabilitiesProvider.future));

    if (_screens > 1) {
      await shot(tester, 'en-window');
      strip.show(StripSection.settings);
      await settle(tester);
      final list = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first;
      await tester.scrollUntilVisible(find.byKey(const ValueKey('desktop-dock')), 200, scrollable: list);
      await shot(tester, 'en-settings-dock');
      await tester.tap(find.byKey(const ValueKey('desktop-dock')));
      await waitFor(tester, find.byKey(const ValueKey('desktop-dock-pick')));
      await shot(tester, 'en-dock-pick');
      await tester.tap(find.byKey(const ValueKey('desktop-dock-screen-0')));
      await settle(tester, 3);
      await tester.tap(find.byKey(const ValueKey('desktop-dock-edge-left')));
      await settle(tester, 3);
      await shot(tester, 'en-dock-picked');
      await tester.tap(find.byKey(const ValueKey('desktop-dock-confirm')));
      await settle(tester, 30);
      strip.fold();
      await shot(tester, 'en-docked-left-screen');
      await pumpWhile(tester, container.read(desktopSettingsProvider.notifier).setDock(false));
      await settle(tester, 30);
      await shot(tester, 'en-undocked');
      return;
    }

    // Another program in front (Notepad): the window keeps showing the app,
    // no logo cover and no lock (#1282), a short series a second apart.
    if (defaultTargetPlatform == TargetPlatform.windows) {
      strip.show(StripSection.recent);
      await settle(tester);
      final notepad = await pumpWhile(tester, Process.start('notepad.exe', const []));
      for (var i = 1; i <= 3; i++) {
        await pumpWhile(tester, Future<void>.delayed(const Duration(seconds: 1)));
        debugPrint('walkthrough: lifecycle with Notepad in front: ${WidgetsBinding.instance.lifecycleState}');
        expect(find.byKey(const ValueKey('strip')), findsOneWidget, reason: 'the app still shows');
        await shot(tester, 'en-other-program-in-front-$i');
      }
      notepad.kill();
      await settle(tester);
    }

    for (final language in const ['en', 'de']) {
      await pumpWhile(tester, container.read(localeProvider.notifier).set(Locale(language)));
      await settle(tester);
      for (final section in const [
        StripSection.recent,
        StripSection.team,
        StripSection.contacts,
        StripSection.voicemail,
        StripSection.chat,
        StripSection.settings,
      ]) {
        strip.show(section);
        await shot(tester, '$language-${section.name}');
      }
      // Settings down to About, a screen at a time.
      final list = find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first;
      for (var page = 1; page <= 6; page++) {
        final position = tester.state<ScrollableState>(list).position;
        if (position.pixels >= position.maxScrollExtent) break;
        position.jumpTo((position.pixels + position.viewportDimension * 0.8).clamp(0, position.maxScrollExtent));
        await shot(tester, '$language-settings-$page');
      }
      strip.type('+49 30 23125');
      await shot(tester, '$language-dial');
      strip.fold();
    }

    if (caps.docks) {
      await pumpWhile(tester, container.read(desktopSettingsProvider.notifier).setDock(true));
      await settle(tester, 30);
      await shot(tester, 'de-docked-folded');
      final folded = await pumpWhile(tester, windowState());
      strip.show(StripSection.recent);
      await settle(tester, 30);
      await shot(tester, 'de-docked-open');
      final open = await pumpWhile(tester, windowState());
      debugPrint('walkthrough: before $before, folded $folded, open $open');
      if (defaultTargetPlatform == TargetPlatform.windows) {
        // Folded, the edge the shell keeps is the window's own width: no
        // gap beside the strip where the window behind shows. Open, the
        // column lies over other windows and the edge stays the strip's.
        int given(Map<Object?, Object?> state) =>
            ((before!['workArea']! as List)[2]! as int) - ((state['workArea']! as List)[2]! as int);
        int width(Map<Object?, Object?> state) {
          final w = state['window']! as List;
          return (w[2]! as int) - (w[0]! as int);
        }

        expect(given(folded!), closeTo(width(folded), 2), reason: 'folded: work area $folded, before $before');
        expect(given(open!), closeTo(given(folded), 2), reason: 'open: the edge stays the strip\'s');
        expect(width(open), greaterThan(width(folded)), reason: 'open: the column is beside the strip');
      }
      strip.fold();
      await pumpWhile(tester, container.read(desktopSettingsProvider.notifier).setDock(false));
      await settle(tester, 30);
      await shot(tester, 'de-undocked');
    }
    await pumpWhile(tester, container.read(localeProvider.notifier).set(null));
  });
}
