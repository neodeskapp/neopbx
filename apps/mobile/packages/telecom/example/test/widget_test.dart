import 'package:flutter_test/flutter_test.dart';
import 'package:telecom/telecom.dart';
import 'package:telecom_example/main.dart';

void main() {
  testWidgets('example app triggers incoming call, route change and simulated push', (
    WidgetTester tester,
  ) async {
    final fake = FakeTelecom();
    addTearDown(fake.dispose);

    await tester.pumpWidget(TelecomExampleApp(telecom: fake));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Incoming call'));
    await tester.pumpAndSettle();
    expect(fake.activeCalls.length, 1);

    await tester.tap(find.text('Hold'));
    await tester.pumpAndSettle();
    expect(find.text('Resume'), findsOneWidget);
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(find.text('Hold'), findsOneWidget);

    await tester.tap(find.text('Outgoing call'));
    await tester.pumpAndSettle();
    expect(fake.activeCalls.length, 2);

    await tester.tap(find.text('Swap two calls'));
    await tester.pumpAndSettle();
    expect(
      fake.emittedEvents.whereType<CallsSwappedEvent>().length,
      1,
    );

    final pushButton = find.text('Push incoming wake');
    await tester.ensureVisible(pushButton);
    await tester.pumpAndSettle();
    await tester.tap(pushButton);
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
    expect(
      fake.emittedEvents.whereType<PushWakeReceivedEvent>().length,
      1,
    );

    final speakerChip = find.text('Speaker (speaker)');
    await tester.scrollUntilVisible(speakerChip, 200);
    await tester.pumpAndSettle();
    await tester.tap(speakerChip);
    await tester.pumpAndSettle();
    expect((await fake.getCurrentAudioRoute())?.id, 'speaker');
  });
}
