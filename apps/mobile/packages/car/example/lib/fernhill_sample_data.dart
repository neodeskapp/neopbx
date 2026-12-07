import 'package:neopbx_car/neopbx_car.dart';

/// Sample data for the invented company Fernhill IT.
///
/// All outside numbers stay inside the Bundesnetzagentur reserved Berlin range
/// `+49 30 23125 000` to `+49 30 23125 999`.
CarSnapshot buildFernhillSampleSnapshot({
  required String languageCode,
  required bool signedIn,
  bool locked = false,
  bool includeSecondSystem = false,
}) {
  final isGerman = CarStringsTable.normalizeLanguageCode(languageCode) == 'de';
  final mobileLabel = isGerman ? 'Mobil' : 'Mobile';
  final extensionLabel = isGerman ? 'Durchwahl' : 'Extension';
  final yesterday = isGerman ? 'Gestern' : 'Yesterday';

  final favourites = <CarFavourite>[
    CarFavourite(
      id: 'fernhill-lea',
      name: 'Lea Brandt',
      number: '+49 30 23125 202',
      additionalNumbers: <CarPhoneNumber>[
        CarPhoneNumber(label: extensionLabel, number: '202'),
        CarPhoneNumber(label: mobileLabel, number: '+49 30 23125 502'),
      ],
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
    ),
    CarFavourite(
      id: 'fernhill-ben',
      name: 'Ben Schulz',
      number: '+49 30 23125 203',
      additionalNumbers: <CarPhoneNumber>[
        CarPhoneNumber(label: mobileLabel, number: '+49 30 23125 503'),
      ],
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
      subtitle: 'Support',
    ),
    const CarFavourite(
      id: 'fernhill-klara',
      name: 'Klara Hoffmann',
      number: '+49 30 23125 204',
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
    ),
    const CarFavourite(
      id: 'fernhill-jonas',
      name: 'Jonas Weber',
      number: '205',
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
    ),
    if (includeSecondSystem)
      const CarFavourite(
        id: 'fernhill-mira',
        name: 'Mira Lindner',
        number: '+49 30 23125 206',
        phoneSystemId: 'fernhill-branch',
        phoneSystemName: 'Fernhill IT Nord',
      ),
  ];

  final recentCalls = <CarRecentCall>[
    const CarRecentCall(
      id: 'fernhill-rc-1',
      name: 'Jonas Weber',
      number: '030 23125 234',
      time: '09:42',
      direction: CarCallDirection.missed,
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
      contactId: 'fernhill-jonas',
    ),
    const CarRecentCall(
      id: 'fernhill-rc-2',
      name: 'Lea Brandt',
      number: '+49 30 23125 202',
      time: '09:10',
      duration: '03:18',
      direction: CarCallDirection.outgoing,
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
      contactId: 'fernhill-lea',
    ),
    const CarRecentCall(
      id: 'fernhill-rc-3',
      name: 'Klara Hoffmann',
      number: '+49 30 23125 417',
      time: '08:30',
      duration: '01:45',
      direction: CarCallDirection.incoming,
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
      contactId: 'fernhill-klara',
    ),
  ];

  final voicemails = <CarVoicemail>[
    const CarVoicemail(
      id: 'fernhill-vm-1',
      name: 'Klara Hoffmann',
      number: '+49 30 23125 417',
      time: '08:15',
      duration: '00:48',
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
      heard: false,
    ),
    CarVoicemail(
      id: 'fernhill-vm-2',
      name: 'Ben Schulz',
      number: '+49 30 23125 203',
      time: yesterday,
      duration: '01:12',
      phoneSystemId: 'fernhill-hq',
      phoneSystemName: 'Fernhill IT',
      heard: true,
    ),
  ];

  return CarSnapshot(
    favourites: favourites,
    recentCalls: recentCalls,
    voicemails: voicemails,
    languageCode: languageCode,
    signedIn: signedIn,
    locked: locked,
  );
}
