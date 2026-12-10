import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/l10n/l10n.dart';

void main() {
  Locale resolve(List<Locale>? preferred) => resolveAppLocale(preferred, appLocales);

  test('a language the app has is used, with its region where the app has it', () {
    expect(resolve(const [Locale('de', 'AT')]), const Locale('de'));
    expect(resolve(const [Locale('zh', 'TW')]), const Locale('zh', 'TW'));
    expect(resolve(const [Locale('sw'), Locale('fr', 'CH')]), const Locale('fr'));
  });

  test('every language the app has is chosen for itself and for any of its regions', () {
    expect(appLocales, hasLength(26));
    for (final locale in appLocales) {
      expect(resolve([locale]), locale, reason: '$locale');
      expect(resolve([const Locale('sw'), locale]), locale, reason: 'after a language the app lacks: $locale');
      expect(resolve([Locale(locale.languageCode, 'ZZ')]).languageCode, locale.languageCode, reason: '$locale');
    }
  });

  test('no language, or none the app has, is English', () {
    expect(resolve(null), const Locale('en'));
    expect(resolve(const []), const Locale('en'));
    expect(resolve(const [Locale('sw')]), const Locale('en'));
    expect(resolve(const [Locale('und')]), const Locale('en'));
  });
}
