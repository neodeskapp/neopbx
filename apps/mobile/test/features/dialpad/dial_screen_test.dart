import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/dialpad/dial_contacts.dart';
import 'package:neopbx/features/dialpad/dial_controller.dart';

import '../../support/harness.dart';

class _Calls implements CallStarter {
  final placed = <String>[];

  @override
  Future<void> call(String target) async => placed.add(target);
}

Finder _key(String label) => find.bySemanticsLabel(label);

void main() {
  testWidgets('the keys type a number that is shown in groups', (tester) async {
    await pumpApp(tester);
    for (final d in '03023125417'.split('')) {
      await tester.tap(_key(d));
    }
    await tester.pumpAndSettle();
    expect(find.text('030 23125 41'), findsOneWidget, reason: 'all but the newest digit');
    expect(find.text('7'), findsWidgets);
    expect(find.bySemanticsLabel('030 23125 417'), findsOneWidget);
  });

  testWidgets('the typed number steps down from 44 to 32 to 24 px', (tester) async {
    final container = await pumpApp(tester);
    double size() => tester
        .widget<Text>(find.descendant(of: find.byType(TypedNumber), matching: find.byType(Text)).first)
        .style!
        .fontSize!;
    container.read(dialProvider.notifier).paste('202');
    await tester.pumpAndSettle();
    expect(size(), NeoType.size6);
    container.read(dialProvider.notifier).paste('+493023125417');
    await tester.pumpAndSettle();
    expect(size(), NeoType.size5);
    container.read(dialProvider.notifier).paste('+4930231254170049302312541');
    await tester.pumpAndSettle();
    expect(size(), NeoType.size4);
    expect(tester.takeException(), isNull);
  });

  testWidgets('holding 0 types a plus only at the start, erase deletes, holding erase clears', (tester) async {
    final container = await pumpApp(tester);
    await tester.longPress(_key('0'));
    await tester.tap(_key('3'));
    await tester.longPress(_key('0'));
    await tester.pumpAndSettle();
    expect(container.read(dialProvider).typed, '+30', reason: 'after the start, holding 0 types a 0');
    await tester.tap(_key('Delete the last character'));
    expect(container.read(dialProvider).typed, '+3');
    await tester.tap(_key('5'));
    await tester.longPress(_key('Delete the last character'));
    expect(container.read(dialProvider).typed, '');
  });

  testWidgets('matches show while typing and the Call button calls the best one', (tester) async {
    final calls = _Calls();
    final container = await pumpApp(tester, overrides: [callStarterProvider.overrideWithValue(calls)]);
    await tester.tap(_key('2'));
    await tester.tap(_key('0'));
    await tester.tap(_key('2'));
    await tester.pumpAndSettle();
    expect(find.text('Lea Brandt'), findsOneWidget);
    expect(find.bySemanticsLabel('Call Lea Brandt'), findsWidgets);
    await tester.tap(find.byType(CallButton));
    await tester.pumpAndSettle();
    expect(calls.placed, ['202']);
    container.read(dialProvider.notifier).paste('0301234');
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CallButton));
    await tester.pumpAndSettle();
    expect(calls.placed.last, '0301234');
  });

  testWidgets('with nothing typed Call fills in the last number', (tester) async {
    final calls = _Calls();
    final container = await pumpApp(tester, overrides: [callStarterProvider.overrideWithValue(calls)]);
    expect(find.bySemanticsLabel('Call, fills in Lea Brandt'), findsOneWidget);
    await tester.tap(find.byType(CallButton));
    await tester.pumpAndSettle();
    expect(container.read(dialProvider).typed, '202');
    expect(calls.placed, isEmpty);
  });

  testWidgets('a typed name without a match cannot be called', (tester) async {
    final container = await pumpApp(
      tester,
      overrides: [dialContactsProvider.overrideWithValue(const FakeDialContacts(empty: true))],
    );
    container.read(dialProvider.notifier).type('Zed');
    await tester.pumpAndSettle();
    final button = tester.widget<CallButton>(find.byType(CallButton));
    expect(button.onPressed, isNull);
  });

  testWidgets('the dial pad meets the tap target and label guidelines', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester);
    // The design's smallest target is 44 px (NeoSize.touch), as Apple asks.
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    // Contrast is checked on the colour pairs (test/design/contrast_test.dart):
    // the guideline samples anti-aliased pixels and misreads 12 px text.
    handle.dispose();
  });

  testWidgets('the dial pad fits a small phone, a phone on its side and 200 % text', (tester) async {
    for (final (size, scale) in [
      (const Size(320, 568), 1.0),
      (const Size(844, 390), 1.0),
      (const Size(390, 844), 2.0),
      // Portrait phone while the soft keyboard is still closing after sign-in.
      (const Size(392, 460), 1.0),
    ]) {
      await pumpApp(tester, size: size, textScale: scale);
      expect(tester.takeException(), isNull, reason: '$size at $scale');
      expect(find.bySemanticsLabel('5'), findsOneWidget);
    }
  });
}
