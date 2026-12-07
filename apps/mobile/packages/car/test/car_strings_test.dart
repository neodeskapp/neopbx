import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx_car/neopbx_car.dart';

void main() {
  group('CarStringsTable', () {
    test('lists all 26 NeoPBX product languages', () {
      expect(CarStringsTable.supportedLanguages.length, 26);
      expect(
        CarStringsTable.supportedLanguages.toSet().length,
        26,
        reason: 'every language code must be unique',
      );
      expect(
        CarStringsTable.supportedLanguages,
        containsAll(<String>['de', 'en', 'nb', 'zh', 'zh-TW', 'ar', 'uk']),
      );
    });

    test('resolves English and German inline and falls back for others', () {
      expect(CarStringsTable.hasInlineTranslation('en'), isTrue);
      expect(CarStringsTable.hasInlineTranslation('de'), isTrue);
      expect(CarStringsTable.hasInlineTranslation('fr'), isFalse);

      final de = CarStringsTable.resolve('de');
      expect(de.favouritesTab, 'Favoriten');
      expect(de.recentCallsTab, 'Anrufliste');
      expect(de.voicemailTab, 'Voicemail');
      expect(de.signInRequiredBody, contains('deinem'));
      expect(de.lockedBody, contains('deinem'));

      final fr = CarStringsTable.resolve('fr');
      expect(fr, equals(CarStringsTable.english));
    });

    test('normalizes regional tags to product codes', () {
      expect(CarStringsTable.normalizeLanguageCode('de_DE'), 'de');
      expect(CarStringsTable.normalizeLanguageCode('de-AT'), 'de');
      expect(CarStringsTable.normalizeLanguageCode('zh-Hant-TW'), 'zh-TW');
      expect(CarStringsTable.normalizeLanguageCode('zh_CN'), 'zh');
      expect(CarStringsTable.normalizeLanguageCode('no-NO'), 'nb');
      expect(CarStringsTable.normalizeLanguageCode(''), 'en');
      expect(CarStringsTable.normalizeLanguageCode('xx-ZZ'), 'en');
    });

    test('CarStrings.fromMap overrides supplied keys and keeps fallback', () {
      final fr = CarStrings.fromMap(<String, String>{
        CarStringKeys.favouritesTab: 'Favoris',
        CarStringKeys.recentCallsTab: 'Appels récents',
        CarStringKeys.voicemailTab: 'Messagerie vocale',
        CarStringKeys.callAction: 'Appeler',
      });

      expect(fr.favouritesTab, 'Favoris');
      expect(fr.recentCallsTab, 'Appels récents');
      expect(fr.voicemailTab, 'Messagerie vocale');
      expect(fr.callAction, 'Appeler');
      expect(fr.emptyFavourites, CarStringsTable.english.emptyFavourites);
      expect(fr.toMap()[CarStringKeys.favouritesTab], 'Favoris');
    });

    test('inline strings obey plain wording rules', () {
      for (final strings in <CarStrings>[
        CarStringsTable.english,
        CarStringsTable.german,
      ]) {
        for (final entry in strings.toMap().entries) {
          expect(entry.value, isNotEmpty, reason: entry.key);
          expect(
            entry.value.contains('!'),
            isFalse,
            reason: 'no exclamation marks in ${entry.key}',
          );
          expect(
            entry.value.contains('·'),
            isFalse,
            reason: 'no dot separators in ${entry.key}',
          );
          expect(
            entry.value.contains('—'),
            isFalse,
            reason: 'no em dashes in ${entry.key}',
          );
        }
      }
    });
  });
}
