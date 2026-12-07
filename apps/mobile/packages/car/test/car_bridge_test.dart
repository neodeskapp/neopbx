import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx_car/neopbx_car.dart';
import 'package:neopbx_car/src/messages.g.dart';

class _RecordingHostApi extends CarHostApi {
  _RecordingHostApi();

  final List<WireCarSnapshot> snapshots = <WireCarSnapshot>[];
  final List<WireCarStrings> stringUpdates = <WireCarStrings>[];
  final List<List<WireFavourite>> donations = <List<WireFavourite>>[];

  WireDrivingState drivingState = WireDrivingState(
    connected: false,
    platform: WireCarPlatform.none,
    driving: false,
    phoneLocked: false,
    maxListItems: 12,
  );

  WireCarCapabilities capabilities = WireCarCapabilities(
    platform: WireCarPlatform.carPlay,
    carUiEnabled: false,
    keypadAllowed: false,
    voiceCallingSupported: true,
    maxListItems: 12,
    maxTabs: 3,
  );

  List<WireCallRequest> pendingCalls = <WireCallRequest>[];
  List<WireVoicemailRequest> pendingVoicemails = <WireVoicemailRequest>[];

  @override
  Future<void> updateSnapshot(WireCarSnapshot snapshot) async {
    snapshots.add(snapshot);
  }

  @override
  Future<void> updateStrings(WireCarStrings strings) async {
    stringUpdates.add(strings);
  }

  @override
  Future<void> donateContacts(List<WireFavourite> contacts) async {
    donations.add(List<WireFavourite>.from(contacts));
  }

  @override
  Future<WireCarCapabilities> getCapabilities() async => capabilities;

  @override
  Future<WireDrivingState> getDrivingState() async => drivingState;

  @override
  Future<List<WireCallRequest>> takePendingCallRequests() async {
    final copy = List<WireCallRequest>.from(pendingCalls);
    pendingCalls.clear();
    return copy;
  }

  @override
  Future<List<WireVoicemailRequest>> takePendingVoicemailRequests() async {
    final copy = List<WireVoicemailRequest>.from(pendingVoicemails);
    pendingVoicemails.clear();
    return copy;
  }
}

CarSnapshot _sampleSnapshot({
  String languageCode = 'en',
  bool signedIn = true,
  bool locked = false,
}) {
  return CarSnapshot(
    languageCode: languageCode,
    signedIn: signedIn,
    locked: locked,
    favourites: const <CarFavourite>[
      CarFavourite(
        id: 'lea',
        name: 'Lea Brandt',
        number: '+49 30 23125 202',
        additionalNumbers: <CarPhoneNumber>[
          CarPhoneNumber(label: 'Extension', number: '202'),
          CarPhoneNumber(label: 'Mobile', number: '+49 30 23125 502'),
        ],
        phoneSystemId: 'fernhill',
        phoneSystemName: 'Fernhill IT',
      ),
    ],
    recentCalls: const <CarRecentCall>[
      CarRecentCall(
        id: 'rc-1',
        name: 'Jonas Weber',
        number: '030 23125 234',
        time: '09:42',
        direction: CarCallDirection.missed,
        phoneSystemId: 'fernhill',
        phoneSystemName: 'Fernhill IT',
      ),
    ],
    voicemails: const <CarVoicemail>[
      CarVoicemail(
        id: 'vm-1',
        name: 'Klara Hoffmann',
        number: '+49 30 23125 417',
        time: '08:15',
        duration: '00:48',
        phoneSystemId: 'fernhill',
        phoneSystemName: 'Fernhill IT',
        heard: false,
      ),
    ],
  );
}

void main() {
  group('PlatformCarBridge', () {
    test('binds source, syncs snapshot and donates contacts', () async {
      final hostApi = _RecordingHostApi();
      final source = MemoryCarDataSource(_sampleSnapshot(languageCode: 'de'));
      final bridge = PlatformCarBridge(
        hostApi: hostApi,
        registerFlutterApi: false,
      );

      await bridge.bind(source);

      expect(hostApi.snapshots.length, 1);
      final pushed = hostApi.snapshots.single;
      expect(pushed.favourites.single.name, 'Lea Brandt');
      expect(pushed.favourites.single.number, '+49 30 23125 202');
      expect(pushed.recentCalls.single.direction, WireCallDirection.missed);
      expect(pushed.voicemails.single.id, 'vm-1');
      expect(pushed.strings.favouritesTab, 'Favoriten');
      expect(pushed.strings.recentCallsTab, 'Anrufliste');

      expect(hostApi.donations.length, 1);
      expect(hostApi.donations.single.single.name, 'Lea Brandt');

      final caps = await bridge.getCapabilities();
      expect(caps.carUiEnabled, isFalse);
      expect(caps.keypadAllowed, isFalse);

      await bridge.dispose();
      await source.dispose();
    });

    test('drains cold-start pending call and voicemail requests on bind', () async {
      final hostApi = _RecordingHostApi()
        ..pendingCalls = <WireCallRequest>[
          WireCallRequest(
            personName: 'Lea Brandt',
            phoneSystemId: 'fernhill',
            origin: WireCarOrigin.siri,
          ),
        ]
        ..pendingVoicemails = <WireVoicemailRequest>[
          WireVoicemailRequest(
            voicemailId: 'vm-1',
            phoneSystemId: 'fernhill',
            origin: WireCarOrigin.carPlay,
          ),
        ];

      final source = MemoryCarDataSource(_sampleSnapshot());
      final bridge = PlatformCarBridge(
        hostApi: hostApi,
        registerFlutterApi: false,
      );

      final receivedCalls = <CarCallRequest>[];
      final receivedVoicemails = <CarVoicemailRequest>[];
      bridge.callRequests.listen(receivedCalls.add);
      bridge.voicemailRequests.listen(receivedVoicemails.add);

      await bridge.bind(source);
      await Future<void>.delayed(Duration.zero);

      expect(receivedCalls.length, 1);
      expect(receivedCalls.single.personName, 'Lea Brandt');
      expect(receivedCalls.single.origin, CarCallOrigin.siri);

      expect(receivedVoicemails.length, 1);
      expect(receivedVoicemails.single.voicemailId, 'vm-1');
      expect(receivedVoicemails.single.origin, CarCallOrigin.carPlay);

      await bridge.dispose();
      await source.dispose();
    });

    test('freezes list updates while driving and flushes when parked', () async {
      final hostApi = _RecordingHostApi();
      final source = MemoryCarDataSource(_sampleSnapshot());
      final bridge = PlatformCarBridge(
        hostApi: hostApi,
        registerFlutterApi: false,
      );

      await bridge.bind(source);
      expect(hostApi.snapshots.length, 1);

      bridge.handleWireDrivingState(
        WireDrivingState(
          connected: true,
          platform: WireCarPlatform.androidAuto,
          driving: true,
          phoneLocked: false,
          maxListItems: 6,
        ),
      );

      // Source changes while moving: list must stay static until parked.
      source.update(
        _sampleSnapshot().copyWith(
          favourites: const <CarFavourite>[
            CarFavourite(
              id: 'mira',
              name: 'Mira Lindner',
              number: '+49 30 23125 205',
              phoneSystemId: 'fernhill',
              phoneSystemName: 'Fernhill IT',
            ),
          ],
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(hostApi.snapshots.length, 1);

      // Car parks: deferred update flushes automatically.
      bridge.handleWireDrivingState(
        WireDrivingState(
          connected: true,
          platform: WireCarPlatform.androidAuto,
          driving: false,
          phoneLocked: false,
          maxListItems: 6,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(hostApi.snapshots.length, 2);
      expect(hostApi.snapshots.last.favourites.single.name, 'Mira Lindner');

      await bridge.dispose();
      await source.dispose();
    });

    test('uses custom stringsResolver from app language pipeline', () async {
      final hostApi = _RecordingHostApi();
      final source = MemoryCarDataSource(_sampleSnapshot(languageCode: 'fr'));
      final bridge = PlatformCarBridge(
        hostApi: hostApi,
        registerFlutterApi: false,
      );

      await bridge.bind(
        source,
        stringsResolver: (code) {
          expect(code, 'fr');
          return CarStrings.fromMap(const <String, String>{
            CarStringKeys.favouritesTab: 'Favoris',
            CarStringKeys.recentCallsTab: 'Appels récents',
            CarStringKeys.voicemailTab: 'Messagerie vocale',
          });
        },
      );

      expect(hostApi.snapshots.single.strings.favouritesTab, 'Favoris');
      await bridge.dispose();
      await source.dispose();
    });

    test('clears donated contacts when signed out', () async {
      final hostApi = _RecordingHostApi();
      final source = MemoryCarDataSource(_sampleSnapshot(signedIn: false));
      final bridge = PlatformCarBridge(
        hostApi: hostApi,
        registerFlutterApi: false,
      );

      await bridge.bind(source);
      expect(hostApi.donations.single, isEmpty);

      await bridge.dispose();
      await source.dispose();
    });

    test('drops malformed empty call requests', () async {
      final hostApi = _RecordingHostApi();
      final source = MemoryCarDataSource(_sampleSnapshot());
      final bridge = PlatformCarBridge(
        hostApi: hostApi,
        registerFlutterApi: false,
      );

      final calls = <CarCallRequest>[];
      bridge.callRequests.listen(calls.add);

      await bridge.bind(source);
      bridge.handleWireCallRequest(
        WireCallRequest(origin: WireCarOrigin.googleAssistant),
      );
      bridge.handleWireCallRequest(
        WireCallRequest(
          number: '+49 30 23125 202',
          phoneSystemId: 'fernhill',
          origin: WireCarOrigin.androidAuto,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(calls.length, 1);
      expect(calls.single.number, '+49 30 23125 202');

      await bridge.dispose();
      await source.dispose();
    });

    test('strips lists and clears donated contacts immediately when locked, even while driving', () async {
      final hostApi = _RecordingHostApi();
      final source = MemoryCarDataSource(_sampleSnapshot());
      final bridge = PlatformCarBridge(
        hostApi: hostApi,
        registerFlutterApi: false,
      );

      await bridge.bind(source);
      expect(hostApi.snapshots.single.favourites, isNotEmpty);
      expect(hostApi.donations.last, isNotEmpty);

      bridge.handleWireDrivingState(
        WireDrivingState(
          connected: true,
          platform: WireCarPlatform.carPlay,
          driving: true,
          phoneLocked: true,
          maxListItems: 6,
        ),
      );
      expect(bridge.currentDrivingState.phoneLocked, isTrue);

      // Locking the app must push an empty, locked snapshot immediately even while driving.
      source.update(_sampleSnapshot(locked: true));
      await Future<void>.delayed(Duration.zero);

      expect(hostApi.snapshots.length, 2);
      final lockedSnapshot = hostApi.snapshots.last;
      expect(lockedSnapshot.locked, isTrue);
      expect(lockedSnapshot.signedIn, isTrue);
      expect(lockedSnapshot.favourites, isEmpty);
      expect(lockedSnapshot.recentCalls, isEmpty);
      expect(lockedSnapshot.voicemails, isEmpty);
      expect(hostApi.donations.last, isEmpty);

      // Unlocking restores the lists and re-donates contacts.
      source.update(_sampleSnapshot(locked: false));
      await Future<void>.delayed(Duration.zero);

      expect(hostApi.snapshots.length, 3);
      expect(hostApi.snapshots.last.locked, isFalse);
      expect(hostApi.snapshots.last.favourites.single.name, 'Lea Brandt');
      expect(hostApi.donations.last.single.name, 'Lea Brandt');

      await bridge.dispose();
      await source.dispose();
    });
  });

  group('FakeCarBridge', () {
    test('records snapshots and delivers simulated car actions', () async {
      final fake = FakeCarBridge();
      final source = MemoryCarDataSource(_sampleSnapshot(languageCode: 'en'));

      final calls = <CarCallRequest>[];
      final voicemails = <CarVoicemailRequest>[];
      fake.callRequests.listen(calls.add);
      fake.voicemailRequests.listen(voicemails.add);

      await fake.bind(source);
      expect(fake.latestSnapshot?.favourites.single.name, 'Lea Brandt');
      expect(fake.latestStrings, CarStringsTable.english);
      expect(fake.donatedContacts.single.id, 'lea');

      fake.simulateCallRequest(
        const CarCallRequest(
          number: '+49 30 23125 202',
          personName: 'Lea Brandt',
          contactId: 'lea',
          phoneSystemId: 'fernhill',
          origin: CarCallOrigin.carPlay,
        ),
      );
      fake.simulateVoicemailRequest(
        const CarVoicemailRequest(
          voicemailId: 'vm-1',
          phoneSystemId: 'fernhill',
          origin: CarCallOrigin.androidAuto,
        ),
      );
      await Future<void>.delayed(Duration.zero);

      expect(calls.single.contactId, 'lea');
      expect(voicemails.single.voicemailId, 'vm-1');

      // Driving freeze works identically in the fake so app tests cover it.
      fake.simulateDrivingState(
        const CarDrivingState(
          connected: true,
          platform: CarPlatform.carPlay,
          driving: true,
          maxListItems: 6,
        ),
      );
      source.update(_sampleSnapshot(languageCode: 'de'));
      await Future<void>.delayed(Duration.zero);
      expect(fake.hasPendingDeferredSync, isTrue);
      expect(fake.syncedSnapshots.length, 1);

      fake.simulateDrivingState(
        const CarDrivingState(
          connected: true,
          platform: CarPlatform.carPlay,
          driving: false,
          maxListItems: 6,
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(fake.hasPendingDeferredSync, isFalse);
      expect(fake.syncedSnapshots.length, 2);
      expect(fake.latestStrings, CarStringsTable.german);

      await fake.dispose();
      await source.dispose();
    });
  });
}
