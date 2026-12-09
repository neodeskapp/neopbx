@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/features/recent/recent_providers.dart';
import 'package:neopbx/features/recent/recent_repository.dart';

import '../support/harness.dart';

/// Every tab and Settings on the smallest phone, a large phone and a tablet,
/// each in light, dark and at the largest text: the pages must fit them all
/// without a box, a card or an overflow.
void main() {
  final fixedNow = DateTime(2026, 12, 7, 10, 0);
  const screens = {'small': Size(320, 568), 'large': Size(430, 932), 'tablet': Size(1024, 768)};
  const looks = {'light': (false, 1.0), 'dark': (true, 1.0), 'large': (false, 2.0)};
  const pages = ['Team', 'Contacts', 'Dial pad', 'Recent', 'Chat', 'Voicemail', 'Settings'];

  for (final page in pages) {
    for (final screen in screens.entries) {
      for (final look in looks.entries) {
        final name = '${page.toLowerCase().replaceAll(' ', '-')}-${screen.key}-${look.key}';
        testWidgets(name, (tester) async {
          await pumpApp(
            tester,
            size: screen.value,
            pixelRatio: 1,
            dark: look.value.$1,
            textScale: look.value.$2,
            overrides: [
              recentRepositoryProvider.overrideWithValue(FakeRecentRepository.sample(now: fixedNow)),
              recentNowProvider.overrideWithValue(() => fixedNow),
            ],
          );
          if (page == 'Dial pad' && screen.key == 'tablet') {
            // The tablet shows the dial pad beside the lists all the time.
          } else if (page == 'Settings') {
            await tester.tap(find.bySemanticsLabel('Settings').first);
          } else {
            await tester.tap(find.bySemanticsLabel(RegExp('^$page')).last);
          }
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$page overflowed on ${screen.key}, ${look.key}');
          await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/pages/$name.png'));
        });
      }
    }
  }
}
