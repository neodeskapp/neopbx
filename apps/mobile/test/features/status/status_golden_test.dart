@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/api/generated/neopbx_api.g.dart' hide Provider;
import 'package:neopbx/features/status/status_repository.dart';

import '../../support/harness.dart';

void main() {
  for (final dark in [false, true]) {
    final suffix = dark ? 'dark' : 'light';
    testWidgets('status sheet, $suffix', (tester) async {
      final repo = FakeStatusRepository(
        initial: FakeStatusRepository.defaultSnapshot(
          status: 'dnd',
          message: 'In a workshop',
          names: const StatusNames(custom1: 'Lunch', custom2: 'Home office'),
        ),
      );
      addTearDown(repo.dispose);
      await pumpApp(tester, pixelRatio: 1, dark: dark, statusRepository: repo);
      await tester.tap(find.text('Do not disturb'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/status-sheet-$suffix.png'));
    });
  }
}
