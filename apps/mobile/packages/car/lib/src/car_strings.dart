import 'package:flutter/foundation.dart';

/// String keys used by the app's language pipeline when feeding texts from
/// the server's 26 language files into the car screens.
abstract final class CarStringKeys {
  static const String favouritesTab = 'car.tab.favourites';
  static const String recentCallsTab = 'car.tab.recent_calls';
  static const String voicemailTab = 'car.tab.voicemail';
  static const String emptyFavourites = 'car.empty.favourites';
  static const String emptyRecentCalls = 'car.empty.recent_calls';
  static const String emptyVoicemail = 'car.empty.voicemail';
  static const String signInRequiredTitle = 'car.sign_in.title';
  static const String signInRequiredBody = 'car.sign_in.body';
  static const String lockedTitle = 'car.locked.title';
  static const String lockedBody = 'car.locked.body';
  static const String missedLabel = 'car.call.missed';
  static const String incomingLabel = 'car.call.incoming';
  static const String outgoingLabel = 'car.call.outgoing';
  static const String callAction = 'car.action.call';
  static const String playVoicemailAction = 'car.action.play_voicemail';
  static const String newVoicemailLabel = 'car.voicemail.new';
  static const String numbersSection = 'car.contact.numbers';
  static const String voiceCallPrompt = 'car.voice.call_prompt';
}

/// All texts displayed by the CarPlay and Android Auto screens.
///
/// Plain words, sentence case, no exclamation marks or dot separators.
@immutable
class CarStrings {
  const CarStrings({
    required this.favouritesTab,
    required this.recentCallsTab,
    required this.voicemailTab,
    required this.emptyFavourites,
    required this.emptyRecentCalls,
    required this.emptyVoicemail,
    required this.signInRequiredTitle,
    required this.signInRequiredBody,
    this.lockedTitle = 'NeoPBX is locked',
    this.lockedBody = 'Open NeoPBX on your phone when parked to unlock.',
    required this.missedLabel,
    required this.incomingLabel,
    required this.outgoingLabel,
    required this.callAction,
    required this.playVoicemailAction,
    required this.newVoicemailLabel,
    required this.numbersSection,
    required this.voiceCallPrompt,
  });

  /// Builds [CarStrings] from a translation map supplied by the app's
  /// language pipeline, falling back to [fallback] for any missing key.
  factory CarStrings.fromMap(
    Map<String, String> values, {
    CarStrings fallback = CarStringsTable.english,
  }) {
    String pick(String key, String defaultValue) {
      final value = values[key]?.trim();
      return (value != null && value.isNotEmpty) ? value : defaultValue;
    }

    return CarStrings(
      favouritesTab: pick(CarStringKeys.favouritesTab, fallback.favouritesTab),
      recentCallsTab: pick(
        CarStringKeys.recentCallsTab,
        fallback.recentCallsTab,
      ),
      voicemailTab: pick(CarStringKeys.voicemailTab, fallback.voicemailTab),
      emptyFavourites: pick(
        CarStringKeys.emptyFavourites,
        fallback.emptyFavourites,
      ),
      emptyRecentCalls: pick(
        CarStringKeys.emptyRecentCalls,
        fallback.emptyRecentCalls,
      ),
      emptyVoicemail: pick(
        CarStringKeys.emptyVoicemail,
        fallback.emptyVoicemail,
      ),
      signInRequiredTitle: pick(
        CarStringKeys.signInRequiredTitle,
        fallback.signInRequiredTitle,
      ),
      signInRequiredBody: pick(
        CarStringKeys.signInRequiredBody,
        fallback.signInRequiredBody,
      ),
      lockedTitle: pick(CarStringKeys.lockedTitle, fallback.lockedTitle),
      lockedBody: pick(CarStringKeys.lockedBody, fallback.lockedBody),
      missedLabel: pick(CarStringKeys.missedLabel, fallback.missedLabel),
      incomingLabel: pick(CarStringKeys.incomingLabel, fallback.incomingLabel),
      outgoingLabel: pick(CarStringKeys.outgoingLabel, fallback.outgoingLabel),
      callAction: pick(CarStringKeys.callAction, fallback.callAction),
      playVoicemailAction: pick(
        CarStringKeys.playVoicemailAction,
        fallback.playVoicemailAction,
      ),
      newVoicemailLabel: pick(
        CarStringKeys.newVoicemailLabel,
        fallback.newVoicemailLabel,
      ),
      numbersSection: pick(
        CarStringKeys.numbersSection,
        fallback.numbersSection,
      ),
      voiceCallPrompt: pick(
        CarStringKeys.voiceCallPrompt,
        fallback.voiceCallPrompt,
      ),
    );
  }

  final String favouritesTab;
  final String recentCallsTab;
  final String voicemailTab;
  final String emptyFavourites;
  final String emptyRecentCalls;
  final String emptyVoicemail;
  final String signInRequiredTitle;
  final String signInRequiredBody;
  final String lockedTitle;
  final String lockedBody;
  final String missedLabel;
  final String incomingLabel;
  final String outgoingLabel;
  final String callAction;
  final String playVoicemailAction;
  final String newVoicemailLabel;
  final String numbersSection;
  final String voiceCallPrompt;

  Map<String, String> toMap() => <String, String>{
    CarStringKeys.favouritesTab: favouritesTab,
    CarStringKeys.recentCallsTab: recentCallsTab,
    CarStringKeys.voicemailTab: voicemailTab,
    CarStringKeys.emptyFavourites: emptyFavourites,
    CarStringKeys.emptyRecentCalls: emptyRecentCalls,
    CarStringKeys.emptyVoicemail: emptyVoicemail,
    CarStringKeys.signInRequiredTitle: signInRequiredTitle,
    CarStringKeys.signInRequiredBody: signInRequiredBody,
    CarStringKeys.lockedTitle: lockedTitle,
    CarStringKeys.lockedBody: lockedBody,
    CarStringKeys.missedLabel: missedLabel,
    CarStringKeys.incomingLabel: incomingLabel,
    CarStringKeys.outgoingLabel: outgoingLabel,
    CarStringKeys.callAction: callAction,
    CarStringKeys.playVoicemailAction: playVoicemailAction,
    CarStringKeys.newVoicemailLabel: newVoicemailLabel,
    CarStringKeys.numbersSection: numbersSection,
    CarStringKeys.voiceCallPrompt: voiceCallPrompt,
  };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarStrings &&
            other.favouritesTab == favouritesTab &&
            other.recentCallsTab == recentCallsTab &&
            other.voicemailTab == voicemailTab &&
            other.emptyFavourites == emptyFavourites &&
            other.emptyRecentCalls == emptyRecentCalls &&
            other.emptyVoicemail == emptyVoicemail &&
            other.signInRequiredTitle == signInRequiredTitle &&
            other.signInRequiredBody == signInRequiredBody &&
            other.lockedTitle == lockedTitle &&
            other.lockedBody == lockedBody &&
            other.missedLabel == missedLabel &&
            other.incomingLabel == incomingLabel &&
            other.outgoingLabel == outgoingLabel &&
            other.callAction == callAction &&
            other.playVoicemailAction == playVoicemailAction &&
            other.newVoicemailLabel == newVoicemailLabel &&
            other.numbersSection == numbersSection &&
            other.voiceCallPrompt == voiceCallPrompt);
  }

  @override
  int get hashCode => Object.hash(
    favouritesTab,
    recentCallsTab,
    voicemailTab,
    emptyFavourites,
    emptyRecentCalls,
    emptyVoicemail,
    signInRequiredTitle,
    signInRequiredBody,
    lockedTitle,
    lockedBody,
    missedLabel,
    incomingLabel,
    outgoingLabel,
    callAction,
    playVoicemailAction,
    newVoicemailLabel,
    numbersSection,
    voiceCallPrompt,
  );
}

/// Built-in fallback table for all 26 NeoPBX product languages.
///
/// English and German are included here. The other 24 languages keep explicit
/// slots in [_table] and fall back to English until the main app passes their
/// strings from `neopbx-server/console/static/files/lang/*.json` through
/// [CarStrings.fromMap].
abstract final class CarStringsTable {
  /// The 26 language codes shipped by NeoPBX.
  static const List<String> supportedLanguages = <String>[
    'ar',
    'cs',
    'da',
    'de',
    'en',
    'es',
    'fi',
    'fr',
    'hi',
    'hu',
    'id',
    'it',
    'ja',
    'ko',
    'nb',
    'nl',
    'pl',
    'pt',
    'ro',
    'sv',
    'th',
    'tr',
    'uk',
    'vi',
    'zh',
    'zh-TW',
  ];

  static const CarStrings english = CarStrings(
    favouritesTab: 'Favourites',
    recentCallsTab: 'Recent calls',
    voicemailTab: 'Voicemail',
    emptyFavourites: 'No favourites',
    emptyRecentCalls: 'No recent calls',
    emptyVoicemail: 'No voicemail',
    signInRequiredTitle: 'Sign in on your phone',
    signInRequiredBody: 'Open NeoPBX on your phone to sign in.',
    lockedTitle: 'NeoPBX is locked',
    lockedBody: 'Open NeoPBX on your phone when parked to unlock.',
    missedLabel: 'Missed',
    incomingLabel: 'Incoming',
    outgoingLabel: 'Outgoing',
    callAction: 'Call',
    playVoicemailAction: 'Play',
    newVoicemailLabel: 'New',
    numbersSection: 'Numbers',
    voiceCallPrompt: 'Call with NeoPBX',
  );

  static const CarStrings german = CarStrings(
    favouritesTab: 'Favoriten',
    recentCallsTab: 'Anrufliste',
    voicemailTab: 'Voicemail',
    emptyFavourites: 'Keine Favoriten',
    emptyRecentCalls: 'Keine Anrufe',
    emptyVoicemail: 'Keine Nachrichten',
    signInRequiredTitle: 'Auf dem Telefon anmelden',
    signInRequiredBody: 'Öffne NeoPBX auf deinem Telefon, um dich anzumelden.',
    lockedTitle: 'NeoPBX ist gesperrt',
    lockedBody: 'Öffne NeoPBX im Stehen auf deinem Telefon, um zu entsperren.',
    missedLabel: 'Verpasst',
    incomingLabel: 'Eingehend',
    outgoingLabel: 'Ausgehend',
    callAction: 'Anrufen',
    playVoicemailAction: 'Anhören',
    newVoicemailLabel: 'Neu',
    numbersSection: 'Nummern',
    voiceCallPrompt: 'Mit NeoPBX anrufen',
  );

  /// Slot per product language. A null value falls back to [english] until the
  /// app's language pipeline supplies the translated map via [CarStrings.fromMap].
  static const Map<String, CarStrings?> _table = <String, CarStrings?>{
    'ar': null,
    'cs': null,
    'da': null,
    'de': german,
    'en': english,
    'es': null,
    'fi': null,
    'fr': null,
    'hi': null,
    'hu': null,
    'id': null,
    'it': null,
    'ja': null,
    'ko': null,
    'nb': null,
    'nl': null,
    'pl': null,
    'pt': null,
    'ro': null,
    'sv': null,
    'th': null,
    'tr': null,
    'uk': null,
    'vi': null,
    'zh': null,
    'zh-TW': null,
  };

  /// Normalizes a BCP-47 tag (such as `de_DE` or `zh-Hant-TW`) to one of
  /// [supportedLanguages], defaulting to `en`.
  static String normalizeLanguageCode(String languageCode) {
    final cleaned = languageCode.trim().replaceAll('_', '-');
    if (cleaned.isEmpty) {
      return 'en';
    }
    final lower = cleaned.toLowerCase();
    if (lower == 'zh-tw' || lower.startsWith('zh-hant') || lower == 'zh-hk') {
      return 'zh-TW';
    }
    if (lower == 'no' || lower.startsWith('no-') || lower.startsWith('nb-')) {
      return 'nb';
    }
    for (final code in supportedLanguages) {
      if (code.toLowerCase() == lower) {
        return code;
      }
    }
    final primary = lower.split('-').first;
    for (final code in supportedLanguages) {
      if (code.toLowerCase() == primary) {
        return code;
      }
    }
    return 'en';
  }

  /// Resolves the built-in [CarStrings] for [languageCode], falling back to
  /// English when the language has no inline entry yet.
  static CarStrings resolve(String languageCode) {
    final normalized = normalizeLanguageCode(languageCode);
    return _table[normalized] ?? english;
  }

  /// Returns true when [languageCode] has an inline translation in [_table].
  static bool hasInlineTranslation(String languageCode) {
    final normalized = normalizeLanguageCode(languageCode);
    return _table[normalized] != null;
  }
}
