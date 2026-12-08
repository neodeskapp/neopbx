import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/calls/call_tones.dart';
import 'package:telecom/telecom.dart' as tc;

class _DelayedToneTelecom extends tc.FakeTelecom {
  Completer<bool>? playGate;
  int stopCalls = 0;

  @override
  Future<bool> playCallTone(tc.CallTone tone) async {
    final gate = playGate;
    if (gate != null) {
      final ok = await gate.future;
      if (ok) {
        await super.playCallTone(tone);
      }
      return ok;
    }
    return super.playCallTone(tone);
  }

  @override
  Future<void> stopCallTone() async {
    stopCalls++;
    await super.stopCallTone();
  }
}

void main() {
  test("ring-back and end tones play on the call's own stream where the platform has it", () async {
    final telecom = tc.FakeTelecom();
    final fallback = FakeCallTonePlayer();
    final player = TelecomCallTonePlayer(telecom: telecom, fallback: fallback);

    await player.playRingback();
    expect(telecom.playingTone, tc.CallTone.ringback);
    expect(fallback.ringbackPlaying, isFalse, reason: 'not on the media stream');
    await player.stopRingback();
    expect(telecom.playingTone, isNull);

    await player.playEndTone(EndTone.busy);
    expect(telecom.playingTone, tc.CallTone.busy);
    // Stopping ring-back late must not cut the busy tone.
    await player.stopRingback();
    expect(telecom.playingTone, tc.CallTone.busy);
    await player.stopEndTone();
    expect(telecom.playingTone, isNull);
    expect(telecom.playedTones, [tc.CallTone.ringback, tc.CallTone.busy]);
  });

  test(
    'stopping ring-back while playCallTone is still in flight stops native tone immediately on resolution',
    () async {
      final telecom = _DelayedToneTelecom()..playGate = Completer<bool>();
      final fallback = FakeCallTonePlayer();
      final player = TelecomCallTonePlayer(telecom: telecom, fallback: fallback);

      final startFuture = player.playRingback();
      // Call answers or hangs up before the platform channel responds to playCallTone.
      await player.stopRingback();
      expect(telecom.stopCalls, 1);

      telecom.playGate!.complete(true);
      await startFuture;

      expect(telecom.playingTone, isNull, reason: 'late playCallTone completion must be stopped immediately');
      expect(fallback.ringbackPlaying, isFalse);
      expect(telecom.stopCalls, 2);
    },
  );

  test('without a native tone player (iOS) the fallback plays', () async {
    final telecom = tc.FakeTelecom()..nativeTones = false;
    final fallback = FakeCallTonePlayer();
    final player = TelecomCallTonePlayer(telecom: telecom, fallback: fallback);

    await player.playRingback();
    expect(fallback.ringbackPlaying, isTrue);
    await player.stopRingback();
    expect(fallback.ringbackPlaying, isFalse);
    await player.playEndTone(EndTone.ended);
    expect(fallback.endTones, [EndTone.ended]);
  });
}
