import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx_car/neopbx_car.dart';
import 'package:neopbx_car_example/main.dart';

void main() {
  testWidgets('the example hands Fernhill IT to the car and lists what the car taps', (tester) async {
    final fake = FakeCarBridge();
    addTearDown(fake.dispose);
    await tester.pumpWidget(NeoPbxCarExampleApp(bridge: fake));
    await tester.pump();

    expect(fake.started, isTrue);
    expect(fake.model!.screen(CarScreenIds.favourites)!.items.first.title, 'Weekly team call');
    expect(find.text('Nothing tapped yet'), findsOneWidget);

    expect(fake.tap(CarScreenIds.favourites, 'f:201'), isTrue);
    await tester.pump();
    await tester.pump();
    expect(find.text('call|201|Jonas%20Weber'), findsOneWidget);
  });
}
