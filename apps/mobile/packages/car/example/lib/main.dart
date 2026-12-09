import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:neopbx_car/neopbx_car.dart';

/// Runs the car screens with the sample company Fernhill IT, for the Desktop
/// Head Unit and the iOS Simulator's CarPlay window. Taps on the car show up
/// in the list on the phone.
void main() => runApp(const NeoPbxCarExampleApp());

/// Fernhill IT as the car sees it. Numbers only from +49 30 23125 000 to 999.
const fernhillState = CarState(
  systems: [CarPhoneSystem(id: 'fernhill', name: 'Fernhill IT', active: true)],
  favourites: [
    CarPerson(id: '201', name: 'Jonas Weber', number: '201', presence: CarPresence.available),
    CarPerson(
      id: '202',
      name: 'Lea Brandt',
      number: '202',
      presence: CarPresence.onCall,
      otherNumbers: [CarNumber(label: 'Mobile', number: '+49 30 23125 417')],
    ),
  ],
  team: [
    CarPerson(id: '203', name: 'Lukas Meyer', number: '203', presence: CarPresence.away),
    CarPerson(id: '201', name: 'Jonas Weber', number: '201', presence: CarPresence.available),
  ],
  contacts: [CarPerson(id: 'pb-7', name: 'Hannah Becker', number: '+49 30 23125 640')],
  recent: [
    CarRecentCall(
      id: 'c2',
      name: '+49 30 23125 017',
      number: '+49 30 23125 017',
      kind: CarCallKind.missed,
      time: '08:55',
      unseen: true,
    ),
    CarRecentCall(id: 'c1', name: 'Jonas Weber', number: '201', kind: CarCallKind.outgoing, time: '09:12'),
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
  ],
  rooms: [CarRoom(id: 'r1', name: 'Weekly team call', number: '850', people: 2)],
  meetings: [CarMeeting(id: 'm1', title: 'Weekly team call', time: '10:00', startsSoon: true)],
  status: CarStatus(
    currentId: 'available',
    options: [
      CarStatusOption(id: 'available', name: 'Available', presence: CarPresence.available),
      CarStatusOption(id: 'away', name: 'Away', presence: CarPresence.away),
      CarStatusOption(id: 'dnd', name: 'Do not disturb', presence: CarPresence.doNotDisturb),
    ],
  ),
  queues: [CarQueue(id: 'q1', name: 'Support', loggedIn: true, waiting: 3)],
);

class NeoPbxCarExampleApp extends StatefulWidget {
  const NeoPbxCarExampleApp({super.key, this.bridge});

  final CarBridge? bridge;

  @override
  State<NeoPbxCarExampleApp> createState() => _NeoPbxCarExampleAppState();
}

class _NeoPbxCarExampleAppState extends State<NeoPbxCarExampleApp> {
  late final CarBridge _bridge = widget.bridge ?? PlatformCarBridge();
  final List<String> _events = <String>[];
  final List<StreamSubscription<Object>> _subs = [];

  @override
  void initState() {
    super.initState();
    _bridge.update(fernhillState);
    _subs
      ..add(_bridge.commands.listen((c) => _log(c.id)))
      ..add(_bridge.callRequests.listen((r) => _log('voice: ${r.personName ?? r.number ?? r.contactId}')));
    unawaited(_bridge.start());
  }

  void _log(String event) => setState(() => _events.insert(0, event));

  @override
  void dispose() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    if (widget.bridge == null) unawaited(_bridge.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'NeoPBX car',
    home: Scaffold(
      appBar: AppBar(title: const Text('NeoPBX car')),
      body: _events.isEmpty
          ? const Center(child: Text('Nothing tapped yet'))
          : ListView(children: [for (final e in _events) ListTile(title: Text(e))]),
    ),
  );
}
