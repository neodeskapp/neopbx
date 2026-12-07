import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx_car/neopbx_car.dart';
import 'package:neopbx_car_example/main.dart';

void main() {
  testWidgets('example app syncs Fernhill IT data and displays incoming car actions', (
    WidgetTester tester,
  ) async {
    final fake = FakeCarBridge();
    addTearDown(fake.dispose);

    await tester.pumpWidget(NeoPbxCarExampleApp(bridge: fake));
    await tester.pumpAndSettle();

    expect(fake.latestSnapshot?.favourites.first.name, 'Lea Brandt');
    expect(fake.latestSnapshot?.favourites.first.number, '+49 30 23125 202');
    expect(find.text('No requests yet'), findsOneWidget);

    fake.simulateCallRequest(
      const CarCallRequest(
        number: '+49 30 23125 202',
        personName: 'Lea Brandt',
        phoneSystemId: 'fernhill-hq',
        origin: CarCallOrigin.carPlay,
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Call +49 30 23125 202 on fernhill-hq (carPlay)'),
      findsOneWidget,
    );

    // Toggle language to German and verify CarBridge receives German strings.
    await tester.tap(find.text('Language: en'));
    await tester.pumpAndSettle();
    expect(fake.latestStrings, CarStringsTable.german);
  });
}
