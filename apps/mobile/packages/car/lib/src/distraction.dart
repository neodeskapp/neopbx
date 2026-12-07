import 'car_strings.dart';
import 'models.dart';

/// Shared driver-distraction bounds applied before sending lists to CarPlay
/// and Android Auto.
///
/// Each native host also enforces its own runtime maximum
/// (`CPListTemplate.maximumItemCount` on CarPlay and
/// `ConstraintManager.getContentLimit(CONTENT_LIMIT_TYPE_LIST)` on Android
/// Auto).
abstract final class CarDistractionLimits {
  /// Maximum rows per tab in the default driving cap.
  static const int defaultMaxListItems = 12;

  /// Hard upper bound even if a host reports a larger value.
  static const int hardMaxListItems = 12;

  /// Minimum rows allowed even on very small head units.
  static const int minListItems = 1;

  /// Maximum additional numbers per contact (primary + 3 = 4 actions max,
  /// matching CarPlay CPContactTemplate's 4-action limit).
  static const int maxAdditionalNumbers = 3;

  /// Number of top-level tabs: Favourites, Recent calls, Voicemail.
  static const int tabCount = 3;

  /// Maximum template stack depth / task steps allowed by CarPlay and
  /// Android Auto.
  static const int maxTemplateDepth = 5;

  /// Maximum single-line length for titles and subtitles shown while driving.
  static const int maxTextLength = 80;

  /// Maximum contacts donated to Siri / Android Shortcuts at once.
  static const int maxDonatedContacts = 50;

  static int clampListLimit(int requested) {
    if (requested < minListItems) {
      return minListItems;
    }
    if (requested > hardMaxListItems) {
      return hardMaxListItems;
    }
    return requested;
  }
}

final RegExp _controlChars = RegExp(r'[\r\n\t\x00-\x1F\x7F]+');
final RegExp _dotSeparators = RegExp(r'\s*[·•]\s*');
final RegExp _multiSpace = RegExp(r' {2,}');

/// Normalizes a string for in-car display: single line, no control characters,
/// no dot separators between attributes, and bounded length.
String sanitizeCarText(
  String input, {
  int maxLength = CarDistractionLimits.maxTextLength,
}) {
  var value = input.replaceAll(_controlChars, ' ');
  value = value.replaceAll(_dotSeparators, ', ');
  value = value.replaceAll(_multiSpace, ' ').trim();
  if (value.length <= maxLength) {
    return value;
  }
  if (maxLength <= 1) {
    return value.substring(0, maxLength);
  }
  return '${value.substring(0, maxLength - 1).trimRight()}…';
}

/// Joins attribute parts with `, ` instead of middle dots.
String formatAttributeLine(
  Iterable<String?> parts, {
  int maxLength = CarDistractionLimits.maxTextLength,
}) {
  final cleaned = <String>[];
  for (final part in parts) {
    if (part == null) {
      continue;
    }
    final text = sanitizeCarText(part, maxLength: maxLength);
    if (text.isNotEmpty) {
      cleaned.add(text);
    }
  }
  return sanitizeCarText(cleaned.join(', '), maxLength: maxLength);
}

List<CarPhoneNumber> sanitizeAdditionalNumbers(List<CarPhoneNumber> numbers) {
  final result = <CarPhoneNumber>[];
  for (final entry in numbers) {
    if (result.length >= CarDistractionLimits.maxAdditionalNumbers) {
      break;
    }
    final number = sanitizeCarText(entry.number, maxLength: 32);
    if (number.isEmpty) {
      continue;
    }
    final label = sanitizeCarText(entry.label, maxLength: 24);
    result.add(CarPhoneNumber(label: label, number: number));
  }
  return List<CarPhoneNumber>.unmodifiable(result);
}

/// Sanitizes donated contacts for Siri and Android Shortcuts.
List<CarFavourite> sanitizeDonatedContacts(List<CarFavourite> contacts) {
  final sanitized = contacts
      .take(CarDistractionLimits.maxDonatedContacts)
      .map(
        (item) => CarFavourite(
          id: sanitizeCarText(item.id, maxLength: 64),
          name: sanitizeCarText(item.name),
          number: sanitizeCarText(item.number, maxLength: 32),
          additionalNumbers: sanitizeAdditionalNumbers(item.additionalNumbers),
          phoneSystemId: sanitizeCarText(item.phoneSystemId, maxLength: 64),
          phoneSystemName: sanitizeCarText(
            item.phoneSystemName,
            maxLength: 48,
          ),
          subtitle: item.subtitle == null
              ? null
              : sanitizeCarText(item.subtitle!),
        ),
      )
      .where(
        (item) =>
            item.id.isNotEmpty &&
            item.name.isNotEmpty &&
            item.number.isNotEmpty,
      )
      .toList(growable: false);
  return List<CarFavourite>.unmodifiable(sanitized);
}

/// Sanitizes localized [CarStrings] before sending them to the car host.
CarStrings sanitizeCarStrings(CarStrings strings) {
  return CarStrings(
    favouritesTab: sanitizeCarText(strings.favouritesTab, maxLength: 32),
    recentCallsTab: sanitizeCarText(strings.recentCallsTab, maxLength: 32),
    voicemailTab: sanitizeCarText(strings.voicemailTab, maxLength: 32),
    emptyFavourites: sanitizeCarText(strings.emptyFavourites),
    emptyRecentCalls: sanitizeCarText(strings.emptyRecentCalls),
    emptyVoicemail: sanitizeCarText(strings.emptyVoicemail),
    signInRequiredTitle: sanitizeCarText(strings.signInRequiredTitle),
    signInRequiredBody: sanitizeCarText(
      strings.signInRequiredBody,
      maxLength: 120,
    ),
    lockedTitle: sanitizeCarText(strings.lockedTitle),
    lockedBody: sanitizeCarText(strings.lockedBody, maxLength: 120),
    missedLabel: sanitizeCarText(strings.missedLabel, maxLength: 32),
    incomingLabel: sanitizeCarText(strings.incomingLabel, maxLength: 32),
    outgoingLabel: sanitizeCarText(strings.outgoingLabel, maxLength: 32),
    callAction: sanitizeCarText(strings.callAction, maxLength: 32),
    playVoicemailAction: sanitizeCarText(
      strings.playVoicemailAction,
      maxLength: 32,
    ),
    newVoicemailLabel: sanitizeCarText(
      strings.newVoicemailLabel,
      maxLength: 24,
    ),
    numbersSection: sanitizeCarText(strings.numbersSection, maxLength: 32),
    voiceCallPrompt: sanitizeCarText(strings.voiceCallPrompt),
  );
}

/// Returns a bounded, sanitized copy of [snapshot] safe for CarPlay and
/// Android Auto templates.
///
/// When [snapshot.signedIn] is false or [snapshot.locked] is true, all lists
/// are stripped so private call history, favourites and voicemails never cross
/// the platform channel into native memory.
CarSnapshot sanitizeCarSnapshot(
  CarSnapshot snapshot, {
  int maxListItems = CarDistractionLimits.defaultMaxListItems,
}) {
  final normalizedLang = CarStringsTable.normalizeLanguageCode(
    snapshot.languageCode,
  );
  if (!snapshot.signedIn || snapshot.locked) {
    return CarSnapshot(
      favourites: const <CarFavourite>[],
      recentCalls: const <CarRecentCall>[],
      voicemails: const <CarVoicemail>[],
      languageCode: normalizedLang,
      signedIn: snapshot.signedIn,
      locked: snapshot.locked,
    );
  }

  final limit = CarDistractionLimits.clampListLimit(maxListItems);

  final favourites = snapshot.favourites
      .take(limit)
      .map(
        (item) => CarFavourite(
          id: sanitizeCarText(item.id, maxLength: 64),
          name: sanitizeCarText(item.name),
          number: sanitizeCarText(item.number, maxLength: 32),
          additionalNumbers: sanitizeAdditionalNumbers(item.additionalNumbers),
          phoneSystemId: sanitizeCarText(item.phoneSystemId, maxLength: 64),
          phoneSystemName: sanitizeCarText(item.phoneSystemName, maxLength: 48),
          subtitle: item.subtitle == null
              ? null
              : sanitizeCarText(item.subtitle!),
        ),
      )
      .where((item) => item.id.isNotEmpty && item.number.isNotEmpty)
      .toList(growable: false);

  final recentCalls = snapshot.recentCalls
      .take(limit)
      .map(
        (item) => CarRecentCall(
          id: sanitizeCarText(item.id, maxLength: 64),
          name: sanitizeCarText(item.name),
          number: sanitizeCarText(item.number, maxLength: 32),
          time: sanitizeCarText(item.time, maxLength: 24),
          duration: item.duration == null
              ? null
              : sanitizeCarText(item.duration!, maxLength: 16),
          direction: item.direction,
          phoneSystemId: sanitizeCarText(item.phoneSystemId, maxLength: 64),
          phoneSystemName: sanitizeCarText(item.phoneSystemName, maxLength: 48),
          contactId: item.contactId == null
              ? null
              : sanitizeCarText(item.contactId!, maxLength: 64),
          additionalNumbers: sanitizeAdditionalNumbers(item.additionalNumbers),
        ),
      )
      .where((item) => item.id.isNotEmpty && item.number.isNotEmpty)
      .toList(growable: false);

  final voicemails = snapshot.voicemails
      .take(limit)
      .map(
        (item) => CarVoicemail(
          id: sanitizeCarText(item.id, maxLength: 64),
          name: sanitizeCarText(item.name),
          number: sanitizeCarText(item.number, maxLength: 32),
          time: sanitizeCarText(item.time, maxLength: 24),
          duration: sanitizeCarText(item.duration, maxLength: 16),
          phoneSystemId: sanitizeCarText(item.phoneSystemId, maxLength: 64),
          phoneSystemName: sanitizeCarText(item.phoneSystemName, maxLength: 48),
          heard: item.heard,
        ),
      )
      .where((item) => item.id.isNotEmpty)
      .toList(growable: false);

  return CarSnapshot(
    favourites: List<CarFavourite>.unmodifiable(favourites),
    recentCalls: List<CarRecentCall>.unmodifiable(recentCalls),
    voicemails: List<CarVoicemail>.unmodifiable(voicemails),
    languageCode: normalizedLang,
    signedIn: snapshot.signedIn,
    locked: snapshot.locked,
  );
}
