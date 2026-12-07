import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx_car/neopbx_car.dart';

void main() {
  group('distraction limits and text sanitization', () {
    test('caps favourites, recent calls and voicemails to requested limit', () {
      final snapshot = CarSnapshot(
        favourites: List<CarFavourite>.generate(
          20,
          (i) => CarFavourite(
            id: 'fav-$i',
            name: 'Colleague $i',
            number: '+49 30 23125 ${100 + i}',
            additionalNumbers: List<CarPhoneNumber>.generate(
              5,
              (j) => CarPhoneNumber(
                label: 'Line $j',
                number: '+49 30 23125 ${200 + j}',
              ),
            ),
            phoneSystemId: 'fernhill',
            phoneSystemName: 'Fernhill IT',
          ),
        ),
        recentCalls: List<CarRecentCall>.generate(
          20,
          (i) => CarRecentCall(
            id: 'call-$i',
            name: 'Caller $i',
            number: '030 23125 ${300 + i}',
            time: '09:${(10 + i).toString().padLeft(2, '0')}',
            direction: CarCallDirection.missed,
            phoneSystemId: 'fernhill',
            phoneSystemName: 'Fernhill IT',
          ),
        ),
        voicemails: List<CarVoicemail>.generate(
          20,
          (i) => CarVoicemail(
            id: 'vm-$i',
            name: 'Sender $i',
            number: '+49 30 23125 ${400 + i}',
            time: '10:15',
            duration: '00:42',
            phoneSystemId: 'fernhill',
            phoneSystemName: 'Fernhill IT',
          ),
        ),
      );

      final defaultCapped = sanitizeCarSnapshot(snapshot);
      expect(defaultCapped.favourites.length, 12);
      expect(defaultCapped.recentCalls.length, 12);
      expect(defaultCapped.voicemails.length, 12);
      expect(
        defaultCapped.favourites.first.additionalNumbers.length,
        CarDistractionLimits.maxAdditionalNumbers,
      );

      final hostCapped = sanitizeCarSnapshot(snapshot, maxListItems: 6);
      expect(hostCapped.favourites.length, 6);
      expect(hostCapped.recentCalls.length, 6);
      expect(hostCapped.voicemails.length, 6);

      // Even if a host asks for 50, the hard distraction cap stays at 12.
      final hardCapped = sanitizeCarSnapshot(snapshot, maxListItems: 50);
      expect(hardCapped.favourites.length, 12);
    });

    test('strips newlines and replaces dot separators with commas', () {
      expect(
        sanitizeCarText('Missed · 030 23125 234\nLine two'),
        'Missed, 030 23125 234 Line two',
      );
      expect(
        formatAttributeLine(<String?>['Missed', '030 23125 234', '', null]),
        'Missed, 030 23125 234',
      );
    });

    test('drops invalid records without id or number', () {
      final snapshot = CarSnapshot(
        favourites: const <CarFavourite>[
          CarFavourite(
            id: '',
            name: 'Missing id',
            number: '+49 30 23125 101',
            phoneSystemId: 'fernhill',
            phoneSystemName: 'Fernhill IT',
          ),
          CarFavourite(
            id: 'fav-ok',
            name: 'Lea Brandt',
            number: '202',
            phoneSystemId: 'fernhill',
            phoneSystemName: 'Fernhill IT',
          ),
        ],
      );

      final sanitized = sanitizeCarSnapshot(snapshot);
      expect(sanitized.favourites.map((f) => f.id), <String>['fav-ok']);
    });

    test('strips all private lists when snapshot is locked or signed out', () {
      final base = CarSnapshot(
        favourites: const <CarFavourite>[
          CarFavourite(
            id: 'fav-ok',
            name: 'Lea Brandt',
            number: '202',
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
          ),
        ],
      );

      final locked = sanitizeCarSnapshot(base.copyWith(locked: true));
      expect(locked.locked, isTrue);
      expect(locked.favourites, isEmpty);
      expect(locked.recentCalls, isEmpty);
      expect(locked.voicemails, isEmpty);

      final signedOut = sanitizeCarSnapshot(base.copyWith(signedIn: false));
      expect(signedOut.signedIn, isFalse);
      expect(signedOut.favourites, isEmpty);
      expect(signedOut.recentCalls, isEmpty);
      expect(signedOut.voicemails, isEmpty);
    });
  });
}
