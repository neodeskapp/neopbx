@Tags(['golden'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/calls/call_samples.dart';
import 'package:neopbx/features/calls/call_screens.dart';
import 'package:neopbx/features/calls/call_sheets.dart';
import 'package:neopbx/features/calls/call_state.dart';

import '../support/golden_frame.dart';

const _routes = CallViewState(
  party: CallParty(name: 'Nordlicht Bäckerei'),
  phase: CallPhase.active,
  audioRouteItems: [
    CallAudioRouteItem(id: 'earpiece', name: '', kind: CallAudioRouteKind.earpiece, active: false),
    CallAudioRouteItem(id: 'speaker', name: '', kind: CallAudioRouteKind.speaker, active: false),
    CallAudioRouteItem(id: 'bt', name: 'AirPods Pro', kind: CallAudioRouteKind.bluetooth, active: true),
    CallAudioRouteItem(id: 'car', name: '', kind: CallAudioRouteKind.car, active: false),
  ],
);

/// Records what the call screens ask for.
class _Actions implements CallActions {
  final asked = <String>[];

  @override
  void noSuchMethod(Invocation invocation) => asked.add(invocation.memberName.toString().split('"')[1]);
}

/// The three screens every call state is drawn on: the smallest phone, a
/// large phone, and a phone on its side.
const screens = <String, Size>{'small': Size(320, 568), 'large': Size(430, 932), 'landscape': Size(740, 360)};

void main() {
  for (final e in CallSamples.all.entries) {
    for (final screen in screens.entries) {
      for (final look in Look.values) {
        testWidgets('${e.key}, ${screen.key}, ${look.name}', (tester) async {
          final frame = await pumpLook(
            tester,
            CallView(state: e.value, actions: CallActions.none),
            look: look,
            width: screen.value.width,
            height: screen.value.height,
            padding: EdgeInsets.zero,
          );
          await expectLater(frame, matchesGoldenFile('goldens/${e.key}-${screen.key}-${look.name}.png'));
        });
      }
    }
  }

  for (final look in Look.values) {
    testWidgets('no-microphone, ${look.name}', (tester) async {
      final frame = await pumpLook(
        tester,
        const NoMicrophoneScreen(actions: CallActions.none),
        look: look,
        height: 780,
        padding: EdgeInsets.zero,
      );
      await expectLater(frame, matchesGoldenFile('goldens/no-microphone-${look.name}.png'));
    });
  }

  final sheets = <String, Widget Function()>{
    'sheet-transfer': () => ColleagueSheet(
      title: 'Transfer Nordlicht Bäckerei',
      actions: (_) => const [NeoButton(label: 'Send now'), NeoButton(label: 'Ask first', kind: NeoButtonKind.primary)],
    ),
    'sheet-move': () => MoveSheet(state: CallSamples.active, actions: CallActions.none),
    'sheet-keypad': () => KeypadSheet(actions: CallActions.none),
    'sheet-reply': () => ReplySheet(name: 'Nordlicht Bäckerei', actions: CallActions.none),
    'sheet-audio': () => AudioSheet(live: ValueNotifier(_routes), actions: CallActions.none),
  };
  for (final e in sheets.entries) {
    for (final look in [Look.light, Look.dark]) {
      testWidgets('${e.key}, ${look.name}', (tester) async {
        final frame = await pumpLook(tester, e.value(), look: look, padding: EdgeInsets.zero);
        await expectLater(frame, matchesGoldenFile('goldens/${e.key}-${look.name}.png'));
      });
    }
  }

  testWidgets('the screens call the actions: answer, decline, hang up, mute, hold, resume, swap', (tester) async {
    final actions = _Actions();
    await pumpLook(
      tester,
      CallView(state: CallSamples.incoming, actions: actions),
      look: Look.light,
      height: 780,
    );
    await tester.tap(find.text('Answer'));
    await tester.tap(find.text('Decline'));
    await pumpLook(
      tester,
      CallView(state: CallSamples.active, actions: actions),
      look: Look.light,
      height: 780,
    );
    await tester.tap(find.bySemanticsLabel('Mute'));
    await tester.tap(find.bySemanticsLabel('Hold'));
    await tester.tap(find.text('Hang up'));
    await pumpLook(
      tester,
      CallView(state: CallSamples.onHold, actions: actions),
      look: Look.light,
      height: 780,
    );
    await tester.tap(find.text('Resume'));
    await pumpLook(
      tester,
      CallView(state: CallSamples.twoCalls, actions: actions),
      look: Look.light,
      height: 780,
    );
    await tester.tap(find.text('Swap'));
    expect(actions.asked, ['answer', 'decline', 'setMuted', 'setHeld', 'hangUp', 'setHeld', 'swap']);
  });

  testWidgets('while reconnecting the controls are off but Hang up stays where it is', (tester) async {
    final actions = _Actions();
    await pumpLook(
      tester,
      CallView(state: CallSamples.active, actions: actions),
      look: Look.light,
      height: 780,
    );
    final before = tester.getRect(find.byType(HangUpButton));
    await pumpLook(
      tester,
      CallView(state: CallSamples.reconnecting, actions: actions),
      look: Look.light,
      height: 780,
    );
    expect(tester.getRect(find.byType(HangUpButton)), before);
    expect(find.text('Reconnecting, 4 s'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Mute'));
    await tester.tap(find.text('Hang up'));
    expect(actions.asked, ['hangUp']);
  });

  testWidgets('amber shows only for a weak call', (tester) async {
    await pumpLook(
      tester,
      CallView(state: CallSamples.weak, actions: CallActions.none),
      look: Look.light,
      height: 780,
    );
    final note = tester.widget<Text>(find.text('Weak connection: your network is losing audio'));
    expect(note.style!.color, neoLight.amber);
    await pumpLook(
      tester,
      CallView(state: CallSamples.active, actions: CallActions.none),
      look: Look.light,
      height: 780,
    );
    expect(find.text('Weak connection: your network is losing audio'), findsNothing);
  });
}
