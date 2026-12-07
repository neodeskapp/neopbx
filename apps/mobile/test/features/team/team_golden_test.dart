@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/features/team/team_providers.dart';
import 'package:neopbx/features/team/team_repository.dart';

import '../../support/harness.dart';

void main() {
  final looks = {'light': (false, 1.0), 'dark': (true, 1.0), 'large': (false, 2.0)};

  for (final e in looks.entries) {
    testWidgets('team list and queues, ${e.key}', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: e.value.$1,
        textScale: e.value.$2,
        overrides: [teamRepositoryProvider.overrideWithValue(FakeTeamRepository.sample())],
      );
      await tester.tap(find.text('Team'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/team-list-${e.key}.png'));
    });

    testWidgets('person sheet, ${e.key}', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: e.value.$1,
        textScale: e.value.$2,
        overrides: [teamRepositoryProvider.overrideWithValue(FakeTeamRepository.sample(withQueues: false))],
      );
      await tester.tap(find.text('Team'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jonas Weber'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/team-person-sheet-${e.key}.png'));
    });
  }

  for (final dark in [false, true]) {
    testWidgets('team tablet split view, ${dark ? 'dark' : 'light'}', (tester) async {
      await pumpApp(
        tester,
        size: const Size(1180, 820),
        pixelRatio: 1,
        dark: dark,
        overrides: [teamRepositoryProvider.overrideWithValue(FakeTeamRepository.sample())],
      );
      await tester.tap(find.text('Team'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/team-tablet-${dark ? 'dark' : 'light'}.png'),
      );
    });
  }
}
