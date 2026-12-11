import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/platform/desktop_platform.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/desktop/desktop_integration.dart';
import 'package:neopbx/features/desktop/desktop_providers.dart';
import 'package:neopbx/features/desktop/policy.dart';
import 'package:neopbx/features/desktop/shortcuts/global_shortcuts.dart';
import 'package:neopbx/features/desktop/shortcuts/hotkey.dart';

import '../../support/harness.dart';

void main() {
  group('DesktopPolicy.parse', () {
    test('every key', () {
      final p = DesktopPolicy.parse('''
        {"server": "https://pbx.example.com", "start_at_sign_in": true, "open_phone_links": false,
         "shortcuts": {"show": "Ctrl+Alt+N", "call_selection": "", "answer": "ctrl+shift+e"}}''');
      expect(p.server, 'https://pbx.example.com');
      expect(p.startAtSignIn, isTrue);
      expect(p.openPhoneLinks, isFalse);
      expect(p.shortcuts, {
        ShortcutAction.show: const Hotkey(ctrl: true, alt: true, key: 'N'),
        ShortcutAction.callSelection: null,
        ShortcutAction.answer: const Hotkey(ctrl: true, shift: true, key: 'E'),
      });
      expect(p.problems, isEmpty);
      expect(p.locksSomething, isTrue);
    });

    test('what it does not understand it leaves out and names', () {
      final p = DesktopPolicy.parse('''
        {"server": "http://pbx.example.com", "start_at_sign_in": "yes", "colour": "blue",
         "shortcuts": {"show": "D", "mute": "Ctrl+M"}}''');
      expect(p.server, isNull, reason: 'only https');
      expect(p.startAtSignIn, isNull);
      expect(p.shortcuts, isEmpty);
      expect(p.problems, hasLength(5));
      expect(p.locksSomething, isFalse);
      expect(DesktopPolicy.parse('not json').problems.single, startsWith('not JSON'));
      expect(DesktopPolicy.parse('pbx.example.com').problems, isNotEmpty);
      expect(DesktopPolicy.parse('{"server": "pbx.example.com"}').server, 'pbx.example.com');
    });

    test('the file is machine-wide', () {
      expect(policyFilePath(TargetPlatform.linux, const {}), '/etc/neopbx/policy.json');
      expect(
        policyFilePath(TargetPlatform.windows, const {'ProgramData': r'D:\ProgramData'}),
        r'D:\ProgramData\NeoPBX\policy.json',
      );
      expect(policyFilePath(TargetPlatform.macOS, const {}), '/Library/Application Support/NeoPBX/policy.json');
      expect(policyFilePath(TargetPlatform.android, const {}), isNull);
    });
  });

  group('applied', () {
    late Directory home;
    late MemoryPreferencesStore prefs;

    setUp(() async {
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      home = await Directory.systemTemp.createTemp('neopbx-policy');
      prefs = MemoryPreferencesStore();
    });
    tearDown(() async {
      debugDefaultTargetPlatformOverride = null;
      await home.delete(recursive: true);
    });

    ProviderContainer start(String? policy) {
      final c = ProviderContainer(
        overrides: [
          preferencesProvider.overrideWithValue(prefs),
          secretStoreProvider.overrideWithValue(MemorySecretStore()),
          policyReaderProvider.overrideWithValue(() async => policy),
          desktopIntegrationProvider.overrideWithValue(
            DesktopIntegration(
              platform: TargetPlatform.linux,
              environment: {'HOME': home.path},
              executable: '/opt/NeoPBX/neopbx',
              run: (_, _) async => (exitCode: 0, stdout: ''),
            ),
          ),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('start at sign-in and phone links as fixed; the person cannot change them', () async {
      final c = start('{"start_at_sign_in": true, "open_phone_links": false}');
      final s = await c.read(desktopSettingsProvider.future);
      expect(s.startAtSignIn, isTrue);
      expect(
        File('${home.path}/.config/autostart/org.neopbx.app.desktop').existsSync(),
        isTrue,
        reason: 'the system follows',
      );
      expect(s.openPhoneLinks, isFalse);

      await c.read(desktopSettingsProvider.notifier).setStartAtSignIn(false);
      await c.read(desktopSettingsProvider.notifier).setOpenPhoneLinks(true);
      final after = await c.read(desktopSettingsProvider.future);
      expect(after.startAtSignIn, isTrue);
      expect(after.openPhoneLinks, isFalse);
      expect(File('${home.path}/.config/autostart/org.neopbx.app.desktop').existsSync(), isTrue);
    });

    test('without a file the person decides', () async {
      final c = start(null);
      await c.read(desktopSettingsProvider.notifier).setStartAtSignIn(true);
      expect((await c.read(desktopSettingsProvider.future)).startAtSignIn, isTrue);
      await c.read(desktopSettingsProvider.notifier).setStartAtSignIn(false);
      expect((await c.read(desktopSettingsProvider.future)).startAtSignIn, isFalse);
    });

    test('shortcuts as fixed; keys they take leave the person\'s action', () async {
      final c = start('{"shortcuts": {"answer": "Ctrl+Shift+E", "call_selection": ""}}');
      final keys = await c.read(hotkeySettingsProvider.future);
      expect(keys[ShortcutAction.answer], defaultHotkeys[ShortcutAction.hangUp]);
      expect(keys.containsKey(ShortcutAction.callSelection), isFalse);
      expect(keys.containsKey(ShortcutAction.hangUp), isFalse, reason: 'its keys went to Answer');
      expect(keys[ShortcutAction.show], defaultHotkeys[ShortcutAction.show]);

      final settings = c.read(hotkeySettingsProvider.notifier);
      await settings.set(ShortcutAction.answer, const Hotkey(ctrl: true, alt: true, key: 'A'));
      await settings.set(ShortcutAction.hangUp, defaultHotkeys[ShortcutAction.hangUp]);
      await settings.set(ShortcutAction.show, const Hotkey(ctrl: true, alt: true, key: 'S'));
      final after = await c.read(hotkeySettingsProvider.future);
      expect(after[ShortcutAction.answer], defaultHotkeys[ShortcutAction.hangUp]);
      expect(after.containsKey(ShortcutAction.hangUp), isFalse);
      expect(
        after[ShortcutAction.show],
        const Hotkey(ctrl: true, alt: true, key: 'S'),
        reason: 'not fixed: the person decides',
      );
    });

    test('the preset server: the file\'s, else --server=', () async {
      final c = start('{"server": "https://pbx.example.com"}');
      expect(await c.read(presetServerProvider.future), 'https://pbx.example.com');
      final none = start(null);
      expect(await none.read(presetServerProvider.future), isNull);
    });
  });

  testWidgets('on the first start the sign-in takes the administrator\'s server without asking', (tester) async {
    await pumpApp(
      tester,
      systems: const [],
      size: const Size(416, 760),
      overrides: [policyReaderProvider.overrideWithValue(() async => '{"server": "pbx.example.com"}')],
    );
    await tester.pump(const Duration(milliseconds: 500));
    final field = tester.widget<EditableText>(
      find.descendant(of: find.byKey(const ValueKey('address')), matching: find.byType(EditableText)),
    );
    expect(field.controller.text, 'pbx.example.com');
  }, variant: const TargetPlatformVariant({TargetPlatform.linux}));

  group('only a file an administrator put there is read', () {
    ProgramRunner answering(String stdout, {int exitCode = 0, List<String>? ran}) => (program, args) async {
      ran?.add('$program ${args.join(' ')}');
      return (exitCode: exitCode, stdout: stdout);
    };

    test('Windows: owned by Administrators, SYSTEM or TrustedInstaller', () async {
      final ran = <String>[];
      for (final sid in ['S-1-5-32-544', 'S-1-5-18']) {
        expect(
          await policyFileTrusted(
            r'C:\ProgramData\NeoPBX\policy.json',
            platform: TargetPlatform.windows,
            run: answering('$sid\r\n', ran: ran),
          ),
          isTrue,
        );
      }
      expect(ran.first, contains('GetOwner([System.Security.Principal.SecurityIdentifier])'));
      // A person's own account (any S-1-5-21-...) made the file: not read.
      expect(
        await policyFileTrusted(
          r'C:\ProgramData\NeoPBX\policy.json',
          platform: TargetPlatform.windows,
          run: answering('S-1-5-21-1-2-3-1001'),
        ),
        isFalse,
      );
      expect(
        await policyFileTrusted(r'C:\x', platform: TargetPlatform.windows, run: answering('', exitCode: 1)),
        isFalse,
      );
    });

    test('Linux and macOS: root owns it and only root may write it', () async {
      FileStat Function(String) mode(int bits) =>
          (_) => _Stat(bits);
      for (final p in [TargetPlatform.linux, TargetPlatform.macOS]) {
        expect(
          await policyFileTrusted('/etc/neopbx/policy.json', platform: p, run: answering('0\n'), stat: mode(0x1A4)),
          isTrue,
        );
        expect(
          await policyFileTrusted('/etc/neopbx/policy.json', platform: p, run: answering('1000\n'), stat: mode(0x1A4)),
          isFalse,
        );
        // rw-rw-r--: the group may write it.
        expect(
          await policyFileTrusted('/etc/neopbx/policy.json', platform: p, run: answering('0\n'), stat: mode(0x1B4)),
          isFalse,
        );
        // rw-rw-rw-
        expect(
          await policyFileTrusted('/etc/neopbx/policy.json', platform: p, run: answering('0\n'), stat: mode(0x1B6)),
          isFalse,
        );
      }
    });
  });
}

class _Stat implements FileStat {
  _Stat(this.mode);

  @override
  final int mode;

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}
