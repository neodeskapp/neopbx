@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/gallery/gallery_screen.dart';

import '../support/golden_frame.dart';

String _slug(String name) => name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');

void main() {
  // The sections of the gallery, each one picture per look.
  final names = [
    'Typed number',
    'Dial pad',
    'Call buttons',
    'Buttons',
    'Call controls',
    'Rows',
    'Presence and avatars',
    'Bars',
    'Sheets and pickers',
    'States',
  ];
  for (var i = 0; i < names.length; i++) {
    for (final look in Look.values) {
      testWidgets('${names[i]}, ${look.name}', (tester) async {
        final frame = await pumpLook(tester, Builder(builder: (context) => gallerySections(context)[i].$2), look: look);
        expect(gallerySections(tester.element(frame))[i].$1, names[i]);
        await expectLater(frame, matchesGoldenFile('goldens/${_slug(names[i])}-${look.name}.png'));
      });
    }
  }

  // Pressed states: held down, as a finger holds them.
  for (final look in [Look.light, Look.dark]) {
    testWidgets('pressed key, Call button and control, ${look.name}', (tester) async {
      final frame = await pumpLook(
        tester,
        Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                DialKey(digit: '5', letters: 'JKL', semanticLabel: '5', onPressed: () {}),
                CallControl(icon: NeoIcons.hold, label: 'Hold', on: false, onPressed: () {}),
              ],
            ),
            const SizedBox(height: NeoSpace.s4),
            CallButton(label: 'Call', onPressed: () {}),
            const SizedBox(height: NeoSpace.s4),
            NeoButton(label: 'Chat', onPressed: () {}),
          ],
        ),
        look: look,
      );
      final gestures = <TestGesture>[];
      for (final f in [
        find.byType(DialKey),
        find.byType(CallControl),
        find.byType(CallButton),
        find.byType(NeoButton),
      ]) {
        gestures.add(await tester.startGesture(tester.getCenter(f)));
      }
      await tester.pump(const Duration(milliseconds: 300));
      await expectLater(frame, matchesGoldenFile('goldens/pressed-${look.name}.png'));
      for (final g in gestures) {
        await g.up();
      }
    });
  }

  testWidgets('the on-state of a control fills it with ink', (tester) async {
    await pumpLook(
      tester,
      CallControl(icon: NeoIcons.mic, label: 'Mute', on: true, onPressed: () {}),
      look: Look.light,
    );
    final box = tester.widget<AnimatedContainer>(
      find.descendant(of: find.byType(CallControl), matching: find.byType(AnimatedContainer)),
    );
    expect((box.decoration! as BoxDecoration).color, neoLight.ink);
  });
}
