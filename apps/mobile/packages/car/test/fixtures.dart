import 'package:neopbx_car/neopbx_car.dart';

/// The sample company Fernhill IT as the car sees it. Numbers only from
/// +49 30 23125 000 to 999.
const fernhill = CarPhoneSystem(id: 'sys-1', name: 'Fernhill IT', active: true);

const jonas = CarPerson(
  id: '201',
  name: 'Jonas Weber',
  number: '201',
  presence: CarPresence.available,
  detail: 'Support',
);
const lea = CarPerson(
  id: '202',
  name: 'Lea Brandt',
  number: '202',
  presence: CarPresence.onCall,
  otherNumbers: [CarNumber(label: 'Mobile', number: '+49 30 23125 417')],
);
const lukas = CarPerson(id: '203', name: 'Lukas Meyer', number: '203', presence: CarPresence.away);
const hannah = CarPerson(id: 'pb-7', name: 'Hannah Becker', number: '+49 30 23125 640');

const sampleState = CarState(
  systems: [fernhill],
  favourites: [jonas, lea],
  team: [lukas, lea, jonas],
  contacts: [hannah],
  recent: [
    CarRecentCall(id: 'c1', name: 'Jonas Weber', number: '201', kind: CarCallKind.outgoing, time: '09:12'),
    CarRecentCall(
      id: 'c2',
      name: '+49 30 23125 017',
      number: '+49 30 23125 017',
      kind: CarCallKind.missed,
      time: '08:55',
      unseen: true,
    ),
    CarRecentCall(id: 'c3', name: 'Unknown', number: '', kind: CarCallKind.incoming, time: 'Yesterday'),
  ],
  voicemails: [
    CarVoicemail(
      id: 'v1',
      caller: 'Lena Brandt',
      number: '+49 30 23125 017',
      time: '09:42',
      length: '00:14',
      heard: false,
    ),
    CarVoicemail(id: 'v2', caller: 'Reception', number: '202', time: '06:40', length: '00:06', heard: true),
  ],
  rooms: [
    CarRoom(id: 'r1', name: 'Weekly team call', number: '850', people: 2),
    CarRoom(id: 'r2', name: 'Customer workshop', number: '852', people: 0, canJoin: false),
  ],
  channels: [CarRoom(id: 'd1', name: 'Telefonkonferenz', number: '850', people: 1)],
  meetings: [
    CarMeeting(id: 'm1', title: 'Weekly team call', time: '10:00', startsSoon: true),
    CarMeeting(id: 'm2', title: 'Board review', time: '15:00', canJoin: false),
  ],
  status: CarStatus(
    currentId: 'available',
    options: [
      CarStatusOption(id: 'available', name: 'Available', presence: CarPresence.available),
      CarStatusOption(id: 'away', name: 'Away', presence: CarPresence.away),
      CarStatusOption(id: 'dnd', name: 'Do not disturb', presence: CarPresence.doNotDisturb),
    ],
  ),
  queues: [
    CarQueue(id: 'q1', name: 'Support', loggedIn: true, waiting: 3),
    CarQueue(id: 'q2', name: 'Sales', loggedIn: false),
  ],
);

CarModel build(CarState state, {int limit = 12, CarStrings? strings}) =>
    sanitizeCarModel(buildCarModel(state, strings ?? CarStrings.english, maxListItems: limit), maxListItems: limit);

CarState withState(
  CarState s, {
  bool? locked,
  bool? signedIn,
  CarNotice? notice,
  CarCall? call,
  List<CarPhoneSystem>? systems,
  List<CarPerson>? favourites,
  List<CarMeeting>? meetings,
  String? playing,
  String? languageCode,
}) => CarState(
  signedIn: signedIn ?? s.signedIn,
  locked: locked ?? s.locked,
  notice: notice ?? s.notice,
  languageCode: languageCode ?? s.languageCode,
  systems: systems ?? s.systems,
  favourites: favourites ?? s.favourites,
  team: s.team,
  contacts: s.contacts,
  recent: s.recent,
  voicemails: s.voicemails,
  playingVoicemailId: playing ?? s.playingVoicemailId,
  rooms: s.rooms,
  channels: s.channels,
  meetings: meetings ?? s.meetings,
  status: s.status,
  queues: s.queues,
  call: call ?? s.call,
);
