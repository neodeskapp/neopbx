import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/app/router.dart';
import 'package:neopbx/core/platform/desktop_links.dart';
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
      expect(
        p.problems,
        unorderedEquals([
          'server_not_https',
          'unknown_key:shortcuts.mute',
          'shortcut_invalid:show',
          'unknown_key:colour',
          'not_true_or_false:start_at_sign_in',
        ]),
        reason: 'codes, not the file\'s text',
      );
      expect(p.locksSomething, isFalse);
      expect(DesktopPolicy.parse('not json').problems.single, 'not_json');
      expect(DesktopPolicy.parse('{"a b\\n\\"c": 1}').problems.single, 'unknown_key:?');
      expect(DesktopPolicy.parse('pbx.example.com').problems, isNotEmpty);
      expect(DesktopPolicy.parse('{"server": "pbx.example.com"}').server, 'pbx.example.com');
    });

    test('the same keys for two actions go to neither', () {
      final p = DesktopPolicy.parse(
        '{"shortcuts": {"answer": "Ctrl+Shift+A", "hang_up": "ctrl+shift+a", "show": "Ctrl+Alt+N"}}',
      );
      expect(p.shortcuts, {ShortcutAction.show: const Hotkey(ctrl: true, alt: true, key: 'N')});
      expect(p.problems, unorderedEquals(['shortcut_twice:answer', 'shortcut_twice:hang_up']));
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
          policyReaderProvider.overrideWithValue(
            () async => policy == null ? PolicyFile.none : PolicyFile.text(policy),
          ),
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

    test('with the policy gone, start at sign-in is the person\'s own again', () async {
      final entry = File('${home.path}/.config/autostart/org.neopbx.app.desktop');
      final fixed = start('{"start_at_sign_in": true}');
      expect((await fixed.read(desktopSettingsProvider.future)).startAtSignIn, isTrue);
      expect(entry.existsSync(), isTrue, reason: 'the policy turned it on');
      fixed.dispose();

      final gone = start(null);
      expect((await gone.read(desktopSettingsProvider.future)).startAtSignIn, isFalse, reason: 'it was off before');
      expect(entry.existsSync(), isFalse);
      expect(await prefs.getString(autostartBeforePolicyKey), isNull);

      // On before the policy turned it off: on again after.
      await gone.read(desktopSettingsProvider.notifier).setStartAtSignIn(true);
      gone.dispose();
      final off = start('{"start_at_sign_in": false}');
      expect((await off.read(desktopSettingsProvider.future)).startAtSignIn, isFalse);
      expect(entry.existsSync(), isFalse);
      off.dispose();
      final back = start(null);
      expect((await back.read(desktopSettingsProvider.future)).startAtSignIn, isTrue);
      expect(entry.existsSync(), isTrue);
    });

    test('with the policy gone, phone links and shortcuts are the person\'s own again', () async {
      final fixed = start('{"open_phone_links": false, "shortcuts": {"answer": "Ctrl+Shift+E", "show": ""}}');
      expect((await fixed.read(desktopSettingsProvider.future)).openPhoneLinks, isFalse);
      expect(
        (await fixed.read(hotkeySettingsProvider.future))[ShortcutAction.answer],
        defaultHotkeys[ShortcutAction.hangUp],
      );
      fixed.dispose();

      final gone = start(null);
      expect((await gone.read(desktopSettingsProvider.future)).openPhoneLinks, isTrue);
      expect(await gone.read(hotkeySettingsProvider.future), defaultHotkeys);
    });

    test('macOS: phone links off hands the ones this app has to another program', () async {
      final calls = <MethodCall>[];
      const channel = MethodChannel('org.neopbx.app/desktop_links');
      TestWidgetsFlutterBinding.ensureInitialized();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return null;
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
      );
      final mac = DesktopIntegration(
        platform: TargetPlatform.macOS,
        environment: const {},
        executable: '/Applications/NeoPBX.app/Contents/MacOS/NeoPBX',
      );
      await mac.registerLinks(phoneLinks: false);
      await mac.registerLinks(phoneLinks: true);
      expect(calls[0].arguments, {'schemes': appLinkSchemes, 'release': phoneLinkSchemes});
      expect(calls[1].arguments, {
        'schemes': [...appLinkSchemes, ...phoneLinkSchemes],
        'release': const <String>[],
      });
    });
  });

  testWidgets('on the first start the sign-in takes the administrator\'s server without asking', (tester) async {
    await pumpApp(
      tester,
      systems: const [],
      size: const Size(416, 760),
      overrides: [
        policyReaderProvider.overrideWithValue(() async => const PolicyFile.text('{"server": "pbx.example.com"}')),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));
    final field = tester.widget<EditableText>(
      find.descendant(of: find.byKey(const ValueKey('address')), matching: find.byType(EditableText)),
    );
    expect(field.controller.text, 'pbx.example.com');
  }, variant: const TargetPlatformVariant({TargetPlatform.linux}));

  testWidgets('the sign-in says the administrator set the server, before and while it asks for the password', (
    tester,
  ) async {
    await pumpApp(
      tester,
      systems: const [],
      size: const Size(416, 760),
      overrides: [
        policyReaderProvider.overrideWithValue(() async => const PolicyFile.text('{"server": "pbx.fernhill-it.de"}')),
      ],
    );
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Your administrator set this server: pbx.fernhill-it.de'), findsOneWidget);
    await tester.pumpAndSettle();
    if (find.byKey(const ValueKey('password')).evaluate().isNotEmpty) {
      expect(find.byKey(const ValueKey('preset-server')), findsOneWidget, reason: 'beside the password form');
    }
  }, variant: const TargetPlatformVariant({TargetPlatform.linux}));

  testWidgets('Settings say the administrator set the server', (tester) async {
    final container = await pumpApp(
      tester,
      overrides: [
        policyReaderProvider.overrideWithValue(
          () async => const PolicyFile.text('{"server": "https://pbx.fernhill-it.de:8443"}'),
        ),
      ],
    );
    container.read(routerProvider).go('/settings');
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const ValueKey('desktop-preset-server')), 300);
    expect(find.text('Your administrator set this server: pbx.fernhill-it.de:8443'), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.linux));

  for (final (name, policy, sheet) in [
    ('a phone link with phone links off is not taken', '{"open_phone_links": false}', false),
    ('a phone link with phone links on is asked about', '{}', true),
  ]) {
    testWidgets(name, (tester) async {
      final links = StreamController<String>.broadcast();
      addTearDown(links.close);
      await pumpApp(
        tester,
        overrides: [
          policyReaderProvider.overrideWithValue(() async => PolicyFile.text(policy)),
          desktopLinksProvider.overrideWithValue(_Links(links.stream)),
        ],
      );
      await tester.pumpAndSettle();
      links.add('tel:+493023125417');
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('phone-link-sheet')), sheet ? findsOneWidget : findsNothing);
    }, variant: TargetPlatformVariant.only(TargetPlatform.linux));
  }

  group('the file is read only when an administrator put it there and nobody else can change it', () {
    late Directory dir;
    late int uid;

    setUp(() async {
      dir = await Directory.systemTemp.createTemp('neopbx-policy-file');
      await Process.run('chmod', ['755', dir.path]);
      uid = int.parse('${(await Process.run('id', ['-u'])).stdout}'.trim());
    });
    tearDown(() async {
      await Process.run('chmod', ['-R', 'u+w', dir.path]);
      await dir.delete(recursive: true);
    });

    /// `etc/neopbx/policy.json` under the temp folder, folders 755 and the
    /// file 644, as root would leave them.
    Future<String> place(String text, {String fileMode = '644', String folderMode = '755'}) async {
      final folder = Directory('${dir.path}/etc/neopbx')..createSync(recursive: true);
      final file = File('${folder.path}/policy.json')..writeAsStringSync(text);
      await Process.run('chmod', [folderMode, '${dir.path}/etc', folder.path]);
      await Process.run('chmod', [fileMode, file.path]);
      return file.path;
    }

    Future<PolicyFile> read(String path, {int? owner, Future<void> Function()? afterCheck}) => readPolicyFile(
      path,
      platform: TargetPlatform.linux,
      trustedFrom: dir.path,
      trustedUid: owner ?? uid,
      afterCheck: afterCheck,
    );

    test('a file and folders only their owner may write are read', () async {
      final path = await place('{"server": "pbx.example.com"}');
      expect((await read(path)).text, '{"server": "pbx.example.com"}');
      expect(await read('${dir.path}/etc/neopbx/none.json'), same(PolicyFile.none));
    });

    test('another owner, a file or folder the group or others may write: not read', () async {
      final path = await place('{}');
      expect((await read(path, owner: uid + 1)).problem, 'file_owner');
      await place('{}', fileMode: '664');
      expect((await read(path)).problem, 'file_writable');
      await place('{}', fileMode: '646');
      expect((await read(path)).problem, 'file_writable');
      await place('{}', folderMode: '775');
      expect((await read(path)).problem, 'file_writable', reason: 'a folder above it');
    });

    test('a link to a file, or a folder that is a link: not read', () async {
      final real = await place('{"server": "pbx.example.com"}');
      final linked = '${dir.path}/etc/neopbx/linked.json';
      Link(linked).createSync(real);
      expect((await read(linked)).problem, 'file_link');
      Directory('${dir.path}/other').createSync();
      await Process.run('chmod', ['755', '${dir.path}/other']);
      Link('${dir.path}/other/neopbx').createSync('${dir.path}/etc/neopbx');
      expect((await read('${dir.path}/other/neopbx/policy.json')).problem, 'file_link');
    });

    test('a file swapped after the check is not read', () async {
      final path = await place('{"server": "pbx.example.com"}');
      final other = File('${dir.path}/etc/neopbx/other.json')..writeAsStringSync('{"server": "other.example.com"}');
      await Process.run('chmod', ['644', other.path]);
      final r = await read(path, afterCheck: () async => other.renameSync(path));
      expect(r.problem, 'file_changed');
      expect(r.text, isNull);
    });

    test('a file too large is not read', () async {
      final path = await place('{"x": "${'a' * maxPolicyBytes}"}');
      expect((await read(path)).problem, 'file_too_large');
    });

    test('a check that does not end in time: not read', () async {
      final path = await place('{}');
      final r = await readPolicyFile(
        path,
        platform: TargetPlatform.linux,
        trustedFrom: dir.path,
        trustedUid: uid,
        deadline: const Duration(milliseconds: 200),
        run: (_, _) => Completer<({int exitCode, String stdout})>().future,
      );
      expect(r.problem, 'file_timeout');
    });

    test('the app reads the file through the check: one the group may write sets nothing', () async {
      final path = await place('{"start_at_sign_in": true, "server": "pbx.example.com"}', fileMode: '664');
      debugDefaultTargetPlatformOverride = TargetPlatform.linux;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      ProviderContainer at() {
        final c = ProviderContainer(
          overrides: [policyLocationProvider.overrideWithValue((path: path, trustedFrom: dir.path, trustedUid: uid))],
        );
        addTearDown(c.dispose);
        return c;
      }

      final refused = await at().read(desktopPolicyProvider.future);
      expect(refused.server, isNull);
      expect(refused.startAtSignIn, isNull);
      expect(refused.problems, ['file_writable']);

      await Process.run('chmod', ['644', path]);
      final read = await at().read(desktopPolicyProvider.future);
      expect(read.server, 'pbx.example.com');
      expect(read.startAtSignIn, isTrue);
    });

    test('Windows: what the check answers', () async {
      ProgramRunner answering(String out, {int code = 0}) =>
          (_, _) async => (exitCode: code, stdout: out);
      Future<PolicyFile> win(ProgramRunner run) =>
          readPolicyFile(r'C:\ProgramData\NeoPBX\policy.json', platform: TargetPlatform.windows, run: run);
      final ok = base64.encode(utf8.encode('{"server":"pbx.example.com"}'));
      expect(await win(answering('NONE\r\n')), same(PolicyFile.none));
      expect((await win(answering('OK $ok\r\n'))).text, '{"server":"pbx.example.com"}');
      expect((await win(answering('REFUSED file_writable\r\n'))).problem, 'file_writable');
      expect((await win(answering('REFUSED <script>\r\n'))).problem, 'file_unreadable');
      expect((await win(answering('', code: 1))).problem, 'file_unreadable');
      final huge = base64.encode(List.filled(maxPolicyBytes + 1, 32));
      expect((await win(answering('OK $huge'))).problem, 'file_too_large');
    });
  }, skip: Platform.isWindows);
}

class _Links implements DesktopLinks {
  _Links(this.links);

  @override
  final Stream<String> links;

  @override
  Future<List<String>> takeInitialLinks() async => const [];

  @override
  Future<bool> startedHidden() async => false;

  @override
  Future<String?> startServer() async => null;
}
