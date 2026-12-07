@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/features/recent/recent_providers.dart';
import 'package:neopbx/features/recent/recent_repository.dart';

import '../../support/harness.dart';

void main() {
  final fixedNow = DateTime(2026, 12, 7, 10, 0);
  final looks = {'light': (false, 1.0), 'dark': (true, 1.0), 'large': (false, 2.0)};

  for (final e in looks.entries) {
    testWidgets('recent calls list, ${e.key}', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: e.value.$1,
        textScale: e.value.$2,
        overrides: [
          recentRepositoryProvider.overrideWithValue(FakeRecentRepository.sample(now: fixedNow)),
          recentNowProvider.overrideWithValue(() => fixedNow),
        ],
      );
      await tester.tap(find.text('Recent (2)'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/recent-list-${e.key}.png'));
    });

    testWidgets('recent call detail, ${e.key}', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: e.value.$1,
        textScale: e.value.$2,
        overrides: [
          recentRepositoryProvider.overrideWithValue(FakeRecentRepository.sample(now: fixedNow)),
          recentNowProvider.overrideWithValue(() => fixedNow),
        ],
      );
      await tester.tap(find.text('Recent (2)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nordlicht Bäckerei'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/recent-detail-${e.key}.png'));
    });
  }

  for (final dark in [false, true]) {
    testWidgets('recent tablet split view, ${dark ? 'dark' : 'light'}', (tester) async {
      await pumpApp(
        tester,
        size: const Size(1180, 820),
        pixelRatio: 1,
        dark: dark,
        overrides: [
          recentRepositoryProvider.overrideWithValue(FakeRecentRepository.sample(now: fixedNow)),
          recentNowProvider.overrideWithValue(() => fixedNow),
        ],
      );
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/recent-tablet-${dark ? 'dark' : 'light'}.png'),
      );
    });
  }
}
