import 'package:material_ui/material_ui.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// The texts of the app in the person's language: `context.l10n.dialPlaceholder`.
extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// The languages of the app: the server's 26, from the product's language
/// files (tool/l10n.dart).
const appLocales = AppLocalizations.supportedLocales;

/// The language's own name, from the product's language files' `meta`.
const localeNames = <String, String>{
  'ar': 'العربية',
  'cs': 'Čeština',
  'da': 'Dansk',
  'de': 'Deutsch',
  'en': 'English',
  'es': 'Español',
  'fi': 'Suomi',
  'fr': 'Français',
  'hi': 'हिन्दी',
  'hu': 'Magyar',
  'id': 'Bahasa Indonesia',
  'it': 'Italiano',
  'ja': '日本語',
  'ko': '한국어',
  'nb': 'Norsk',
  'nl': 'Nederlands',
  'pl': 'Polski',
  'pt': 'Português',
  'ro': 'Română',
  'sv': 'Svenska',
  'th': 'ไทย',
  'tr': 'Türkçe',
  'uk': 'Українська',
  'vi': 'Tiếng Việt',
  'zh': '中文',
  'zh_TW': '繁體中文',
};

/// The app's language for the system's [preferred] list: the first one the
/// app has, else English. Flutter on its own takes the first language it
/// knows, Arabic, when none matches (a phone in Swahili, a computer whose
/// session sets no language).
Locale resolveAppLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  final english = supported.firstWhere((l) => l.languageCode == 'en', orElse: () => supported.first);
  final languages = {for (final l in supported) l.languageCode};
  if (preferred == null || !preferred.any((l) => languages.contains(l.languageCode))) return english;
  return basicLocaleListResolution(preferred, supported);
}

/// "zh_TW" for zh-TW, the language code otherwise.
String localeTag(Locale locale) => locale.countryCode == null || locale.countryCode!.isEmpty
    ? locale.languageCode
    : '${locale.languageCode}_${locale.countryCode}';
