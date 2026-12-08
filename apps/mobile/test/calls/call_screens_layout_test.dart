import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/calls/call_samples.dart';
import 'package:neopbx/features/calls/call_screens.dart';
import 'package:neopbx/features/calls/call_sheets.dart';
import 'package:neopbx/features/calls/call_state.dart';

import '../support/golden_frame.dart';
import '../support/harness.dart';

class _FixedCallSource implements CallStateSource {
  const _FixedCallSource(this.current);

  @override
  final CallViewState current;

  @override
  Stream<CallViewState?> get changes => const Stream.empty();

  @override
  CallActions get actions => CallActions.none;

  @override
  bool get microphoneAllowed => true;
}

const _outgoingCall = CallViewState(
  party: CallParty(name: 'Nordlicht Bäckerei', number: '+49 30 23125 417'),
  phase: CallPhase.outgoing,
  outgoing: true,
  ringingOut: true,
  audioRoutes: ['Phone', 'Speaker'],
  audioRoute: 'Phone',
);

void main() {
  testWidgets('all call screens fit every phone, landscape, tablet, 200 % text and RTL without overflow', (
    tester,
  ) async {
    final states = <String, CallViewState>{
      'incoming': CallSamples.incoming,
      'outgoing': _outgoingCall,
      'active': CallSamples.active,
      'muted': CallSamples.muted,
      'on-hold': CallSamples.onHold,
      'two-calls': CallSamples.twoCalls,
      'second-rings': CallSamples.secondRings,
      'reconnecting': CallSamples.reconnecting,
    };
    const cases = <(String, double, double, Look, Locale)>[
      ('320x452 shell', 320, 452, Look.light, Locale('en')),
      ('320x452 shell-large', 320, 452, Look.large, Locale('en')),
      ('320x568 small', 320, 568, Look.light, Locale('en')),
      ('320x568 large-text', 320, 568, Look.large, Locale('en')),
      ('320x568 rtl', 320, 568, Look.light, Locale('ar')),
      ('390x844 standard', 390, 844, Look.dark, Locale('en')),
      ('430x932 large', 430, 932, Look.light, Locale('en')),
      ('430x932 rtl', 430, 932, Look.light, Locale('ar')),
      ('568x208 shell-landscape-large', 568, 208, Look.large, Locale('en')),
      ('568x320 small-landscape', 568, 320, Look.light, Locale('en')),
      ('667x375 landscape', 667, 375, Look.dark, Locale('en')),
      ('640x712 tablet-column', 640, 712, Look.light, Locale('en')),
    ];

    for (final (label, w, h, look, locale) in cases) {
      for (final entry in states.entries) {
        await pumpLook(
          tester,
          CallView(state: entry.value, actions: CallActions.none),
          look: look,
          width: w,
          height: h,
          locale: locale,
          padding: EdgeInsets.zero,
        );
        expect(tester.takeException(), isNull, reason: '${entry.key} overflowed on $label');

        // Hang up, Answer and Decline stay inside the viewport without scrolling at every size and text scale.
        if (entry.value.phase == CallPhase.incoming) {
          final declineRect = tester.getRect(find.byType(RoundCallAction).first);
          final answerRect = tester.getRect(find.byType(RoundCallAction).last);
          expect(declineRect.bottom, lessThanOrEqualTo(h + 0.5), reason: 'Decline pushed off-screen on $label');
          expect(answerRect.bottom, lessThanOrEqualTo(h + 0.5), reason: 'Answer pushed off-screen on $label');
        } else {
          final hangRect = tester.getRect(find.byType(HangUpButton));
          expect(
            hangRect.bottom,
            lessThanOrEqualTo(h + 0.5),
            reason: 'Hang up pushed off-screen on $label (${entry.key})',
          );
        }
      }
    }
  });

  testWidgets('call controls, typography and buttons scale up from smallest to largest phone and balance space', (
    tester,
  ) async {
    Future<({double controlSize, double nameSize, double timerSize, double hangHeight, double gapBeforeHangUp})>
    measureActive(double w, double h) async {
      await pumpLook(
        tester,
        CallView(state: CallSamples.active, actions: CallActions.none),
        look: Look.light,
        width: w,
        height: h,
        padding: EdgeInsets.zero,
      );
      final control = tester.widget<CallControl>(find.byType(CallControl).first);
      final name = tester.widget<Text>(find.text('Nordlicht Bäckerei'));
      final timer = tester.widget<Text>(find.text('01:38'));
      final hangRect = tester.getRect(find.byType(HangUpButton));
      final moveRect = tester.getRect(find.text('Move this call'));

      // Verify all 4 controls in the first row do not overlap horizontally.
      final rects = [for (var i = 0; i < 4; i++) tester.getRect(find.byType(CallControl).at(i))];
      for (var i = 0; i < 3; i++) {
        expect(rects[i].right, lessThanOrEqualTo(rects[i + 1].left + 0.5), reason: 'controls overlapped at ${w}x$h');
      }

      return (
        controlSize: control.size,
        nameSize: name.style!.fontSize!,
        timerSize: timer.style!.fontSize!,
        hangHeight: hangRect.height,
        gapBeforeHangUp: hangRect.top - moveRect.bottom,
      );
    }

    final small = await measureActive(320, 568);
    final large = await measureActive(430, 932);

    expect(small.controlSize, greaterThanOrEqualTo(48));
    expect(large.controlSize, greaterThan(small.controlSize + 15));
    expect(large.controlSize, lessThanOrEqualTo(76));
    expect(large.nameSize, greaterThan(small.nameSize + 4));
    expect(large.timerSize, greaterThan(small.timerSize + 4));
    expect(large.hangHeight, greaterThan(small.hangHeight));
    // Vertical breathing space is distributed across sections rather than leaving a giant void above Hang up.
    expect(large.gapBeforeHangUp, lessThan(180));
  });

  testWidgets('incoming call avatar and Answer/Decline actions scale up from smallest to largest phone', (
    tester,
  ) async {
    Future<({double avatarWidth, double actionSize})> measureIncoming(double w, double h) async {
      await pumpLook(
        tester,
        CallView(state: CallSamples.incoming, actions: CallActions.none),
        look: Look.light,
        width: w,
        height: h,
        padding: EdgeInsets.zero,
      );
      final avatar = tester.getSize(find.byType(Avatar)).width;
      final action = tester.widget<RoundCallAction>(find.byType(RoundCallAction).first).size;
      return (avatarWidth: avatar, actionSize: action);
    }

    final small = await measureIncoming(320, 568);
    final large = await measureIncoming(430, 932);

    expect(large.avatarWidth, greaterThan(small.avatarWidth + 15));
    expect(large.actionSize, greaterThan(small.actionSize + 10));
  });

  testWidgets('Hang up stays at the same rect during reconnecting on small, large and landscape screens', (
    tester,
  ) async {
    for (final (w, h) in const [(320.0, 568.0), (430.0, 932.0), (667.0, 375.0)]) {
      await pumpLook(
        tester,
        CallView(state: CallSamples.active, actions: CallActions.none),
        look: Look.light,
        width: w,
        height: h,
        padding: EdgeInsets.zero,
      );
      final before = tester.getRect(find.byType(HangUpButton));
      await pumpLook(
        tester,
        CallView(state: CallSamples.reconnecting, actions: CallActions.none),
        look: Look.light,
        width: w,
        height: h,
        padding: EdgeInsets.zero,
      );
      expect(tester.getRect(find.byType(HangUpButton)), before, reason: 'Hang up moved on ${w}x$h');
    }
  });

  testWidgets('in-call KeypadSheet scales keys with screen size and keeps letters visible without overflow', (
    tester,
  ) async {
    Future<double> measureKeypad(double w, double h, {Look look = Look.light}) async {
      await pumpLook(
        tester,
        Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: h * 0.86),
            child: const KeypadSheet(actions: CallActions.none),
          ),
        ),
        look: look,
        width: w,
        height: h,
        padding: EdgeInsets.zero,
      );
      expect(tester.takeException(), isNull, reason: 'KeypadSheet overflowed at ${w}x$h');
      expect(find.text('ABC'), findsOneWidget);
      expect(find.text('WXYZ'), findsOneWidget);
      return tester.widget<DialKey>(find.byType(DialKey).first).size;
    }

    final smallKey = await measureKeypad(320, 568);
    final largeKey = await measureKeypad(430, 932);
    await measureKeypad(667, 375);
    await measureKeypad(320, 568, look: Look.large);

    expect(smallKey, greaterThanOrEqualTo(44));
    expect(largeKey, greaterThan(smallKey + 10));
    expect(largeKey, lessThanOrEqualTo(DialPadLayout.maxKey));
  });

  testWidgets('Hang up, Answer and Decline never sit under system bars on phone or tablet', (tester) async {
    const topInset = 24.0;
    const bottomInset = 34.0;
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);

    for (final size in const [Size(320, 568), Size(1024, 768)]) {
      for (final sample in [CallSamples.active, CallSamples.incoming]) {
        tester.view
          ..padding = const FakeViewPadding(top: topInset, bottom: bottomInset)
          ..viewPadding = const FakeViewPadding(top: topInset, bottom: bottomInset);
        await pumpApp(
          tester,
          size: size,
          pixelRatio: 1,
          overrides: [callStateSourceProvider.overrideWithValue(_FixedCallSource(sample))],
        );
        expect(tester.takeException(), isNull);
        final safeBottom = size.height - bottomInset + 0.5;
        if (sample.phase == CallPhase.incoming) {
          final decline = tester.getRect(find.byType(RoundCallAction).first);
          final answer = tester.getRect(find.byType(RoundCallAction).last);
          expect(decline.top, greaterThanOrEqualTo(topInset));
          expect(decline.bottom, lessThanOrEqualTo(safeBottom), reason: 'Decline under system bar at $size');
          expect(answer.bottom, lessThanOrEqualTo(safeBottom), reason: 'Answer under system bar at $size');
        } else {
          final hang = tester.getRect(find.byType(HangUpButton));
          expect(hang.top, greaterThanOrEqualTo(topInset));
          expect(hang.bottom, lessThanOrEqualTo(safeBottom), reason: 'Hang up under system bar at $size');
        }
      }
    }
  });
}
