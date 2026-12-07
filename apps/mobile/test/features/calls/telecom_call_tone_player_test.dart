import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/calls/call_tones.dart';
import 'package:telecom/telecom.dart' as tc;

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
