final RegExp _dialStrip = RegExp(r'[\s()./-]');
final RegExp _dialValid = RegExp(r'^\+?[0-9*#]{1,32}$');
final RegExp _dtmfValid = RegExp(r'^[0-9*#A-D]+$', caseSensitive: false);

/// Cleans a dialled string into a SIP user target, or returns null if invalid.
///
/// Mirrors `web-ui/src/lib/softphone/sip.ts` (`dialTarget`): whitespace,
/// parentheses, dots, slashes and hyphens are stripped; digits, `*`, `#` and
/// a leading `+` up to 32 characters are accepted.
String? dialTarget(String input) {
  final cleaned = input.replaceAll(_dialStrip, '');
  if (!_dialValid.hasMatch(cleaned)) {
    return null;
  }
  return cleaned;
}

/// Validates and normalizes DTMF tones (`0-9`, `*`, `#`, `A-D`), or returns null.
String? normalizeDtmfTones(String tones) {
  if (!_dtmfValid.hasMatch(tones)) {
    return null;
  }
  return tones.toUpperCase();
}
