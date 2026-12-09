import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/generated/neopbx_api.g.dart' as api;
import 'package:neopbx/features/car/car_wiring.dart';

api.Meeting meeting({String? organiser}) => api.Meeting.fromJson({
  'id': 'm1',
  'department_id': 'd1',
  'organiser': organiser == null ? null : {'id': organiser, 'name': 'Clara Fernhill'},
  'kind': 'scheduled',
  'title': 'Weekly team call',
  'description': '',
  'link': 'abcdefghijklmnopqrstuvwxyz',
  'url': 'https://pbx.example/meet/abcdefghijklmnopqrstuvwxyz',
  'number': '123456789',
  'has_passcode': true,
  'passcode': null,
  'profile': 'standard',
  'lobby': false,
  'locked': false,
  'wait_for_organiser': false,
  'allow_guests': false,
  'rights': {'audio': true, 'video': true, 'screen_share': true, 'chat': true},
  'starts_at': '2026-12-09T09:00:00.000Z',
  'ends_at': '2026-12-09T10:00:00.000Z',
  'time_zone': 'Europe/Berlin',
  'live_since': null,
  'ended_at': null,
  'invitees': <Object>[],
  'created_at': '2026-12-01T09:00:00.000Z',
  'updated_at': '2026-12-01T09:00:00.000Z',
});

void main() {
  test('the car joins a meeting by phone only for its organiser with an extension (#939)', () {
    expect(
      carMeetingJoinable(
        meeting(organiser: '7'),
        accountId: '7',
        extensionNumber: '200',
      ),
      isTrue,
    );
    expect(
      carMeetingJoinable(
        meeting(organiser: '8'),
        accountId: '7',
        extensionNumber: '200',
      ),
      isFalse,
    );
    expect(
      carMeetingJoinable(
        meeting(organiser: '7'),
        accountId: '7',
        extensionNumber: '',
      ),
      isFalse,
    );
    expect(carMeetingJoinable(meeting(), accountId: '', extensionNumber: '200'), isFalse);
    expect(
      carMeetingJoinable(
        meeting(organiser: ''),
        accountId: '',
        extensionNumber: '200',
      ),
      isFalse,
    );
  });
}
