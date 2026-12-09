import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx_car/neopbx_car.dart';

void main() {
  test('every command survives the trip through its action id', () {
    const all = <CarCommand>[
      CallNumber('+49 30 23125 417', name: 'Lea | Brandt'),
      PlayVoicemail('v1'),
      StopVoicemail(),
      MarkVoicemail('v1', heard: true),
      MarkVoicemail('v1', heard: false),
      DeleteVoicemail('v/1'),
      SetStatus('custom1'),
      SetQueue('q1', loggedIn: true),
      JoinRoom('r1'),
      JoinMeeting('m1'),
      SwitchSystem('sys-2'),
      AnswerCall(),
      DeclineCall(),
      HangUp(),
      SetMuted(muted: true),
      SetHeld(held: false),
      SwapCalls(),
      TransferCall('202'),
      AddToCall('+49 30 23125 640'),
    ];
    for (final c in all) {
      expect(CarCommand.parse(c.id), c, reason: c.id);
    }
    expect(const CallNumber('202', name: 'Lea | Brandt').id, 'call|202|Lea%20%7C%20Brandt');
  });

  test('unknown verbs and missing arguments give nothing', () {
    expect(CarCommand.parse('format|disk'), isNull);
    expect(CarCommand.parse('call|'), isNull);
    expect(CarCommand.parse('vm.play'), isNull);
    expect(CarCommand.parse('room|'), isNull);
    expect(CarCommand.parse(''), isNull);
  });
}
