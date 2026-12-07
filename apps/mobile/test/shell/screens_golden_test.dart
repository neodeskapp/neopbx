@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/platform/dial_clipboard.dart';
import 'package:neopbx/features/contacts/contacts_providers.dart';
import 'package:neopbx/features/contacts/contacts_repository.dart';
import 'package:neopbx/features/dialpad/dial_controller.dart';

import '../support/harness.dart';

/// Whole screens of the app as a phone and a tablet show them.
void main() {
  final looks = {'light': (false, 1.0), 'dark': (true, 1.0), 'large': (false, 2.0)};
  for (final e in looks.entries) {
    testWidgets('dial pad, ${e.key}', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: e.value.$1, textScale: e.value.$2);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dial-pad-${e.key}.png'));
    });

    testWidgets('dial pad while typing, ${e.key}', (tester) async {
      final container = await pumpApp(tester, pixelRatio: 1, dark: e.value.$1, textScale: e.value.$2);
      container.read(dialProvider.notifier).paste('30');
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dial-pad-typing-${e.key}.png'));
    });

    if (e.key != 'large') {
      testWidgets('dial pad smart paste, ${e.key}', (tester) async {
        await pumpApp(
          tester,
          pixelRatio: 1,
          dark: e.value.$1,
          dialClipboard: FakeDialClipboard(text: '030 23125 417', token: '1'),
        );
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dial-pad-smart-paste-${e.key}.png'));
      });
    }

    testWidgets('no recent calls, ${e.key}', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: e.value.$1, textScale: e.value.$2);
      await tester.tap(find.text('Recent'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/recent-empty-${e.key}.png'));
    });
  }

  for (final (name, size) in [('small-phone', const Size(320, 568)), ('large-phone', const Size(430, 932))]) {
    for (final dark in [false, true]) {
      testWidgets('dial pad $name, ${dark ? 'dark' : 'light'}', (tester) async {
        await pumpApp(tester, size: size, pixelRatio: 1, dark: dark);
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/dial-pad-$name-${dark ? 'dark' : 'light'}.png'),
        );
      });
    }
  }

  for (final (name, size) in [
    ('tablet-landscape', const Size(1180, 820)),
    ('tablet-portrait', const Size(820, 1180)),
  ]) {
    for (final dark in [false, true]) {
      testWidgets('$name, ${dark ? 'dark' : 'light'}', (tester) async {
        await pumpApp(tester, size: size, pixelRatio: 1, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/$name-${dark ? 'dark' : 'light'}.png'));
      });
    }
  }

  testWidgets('dial pad from right to left, Arabic', (tester) async {
    await pumpApp(tester, pixelRatio: 1, locale: const Locale('ar'));
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/dial-pad-ar.png'));
  });

  for (final tab in ['Team', 'Contacts', 'Chat', 'Voicemail']) {
    testWidgets('$tab empty', (tester) async {
      await pumpApp(tester, pixelRatio: 1);
      await tester.tap(find.text(tab));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${tab.toLowerCase()}-empty.png'));
    });
  }

  for (final dark in [false, true]) {
    testWidgets('Contacts phonebook, ${dark ? 'dark' : 'light'}', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: dark,
        overrides: [contactsRepositoryProvider.overrideWithValue(FakeContactsRepository.sample())],
      );
      await tester.tap(find.text('Contacts'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/contacts-phonebook-${dark ? 'dark' : 'light'}.png'),
      );
    });
  }

  testWidgets('settings', (tester) async {
    await pumpApp(tester, pixelRatio: 1);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/settings.png'));
  });
}
