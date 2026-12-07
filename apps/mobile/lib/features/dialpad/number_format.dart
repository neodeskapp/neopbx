final _nonDialChars = RegExp(r'[^\d+*#]');
final _hasDigit = RegExp(r'\d');
final _bidiControls = RegExp(r'[\u200B-\u200F\u202A-\u202E\u2060\u2066-\u2069\uFEFF]');
final _leadingServiceCode = RegExp(r'^(?:#31#|\*31#|\*67|\*82)+');
final _trunkPrefix = RegExp(r'^(\+\d{1,3})\s*\(0\)');
final _internationalDoubleZero = RegExp(r'^00(?=[1-9]\d[\d\s\-()/.]*\d)');
final _pastedUriScheme = RegExp(r'^(tel|callto|sip|sips):(?://)?', caseSensitive: false);
final _embeddedPhoneUri = RegExp(r'(?<![\w])(tel|callto|sip|sips):(?://)?[^\s<>)"\x27]+', caseSensitive: false);
final _pastedPostDial = RegExp(r'[,;]|(?<=\d)\s*(?:[pPwWxX]|ext\.?(?:\s|$))');
final _leadingPhoneLabel = RegExp(
  r'^(?:tel(?:ephone|efon)?|phone|call|fax|mob(?:ile)?)\.?\s*:?\s+',
  caseSensitive: false,
);
final _directPhoneChars = RegExp(r'^[\d\s+*#()\-/.]+$');
final _nonPhoneDisplayChars = RegExp(r'[^\d\s+()\-/.]');
final _nonNumberChars = RegExp(r'[^\d+]');
final _plainNumber = RegExp(r'^\+?\d+$');
final _urlPattern = RegExp(r'(?:https?|ftp)://\S+|\bwww\.\S+', caseSensitive: false);
final _emailPattern = RegExp(r'[\w.+-]+@[\w.-]+\.[A-Za-z]{2,}');
final _isoDatePattern = RegExp(r'\b\d{4}-\d{1,2}-\d{1,2}(?:[T\s]\d{1,2}:\d{2}(?::\d{2})?)?\b');
final _dottedOrSlashedDate = RegExp(r'\b(?:\d{1,2}[./]\d{1,2}[./]\d{2,4}|\d{4}[./]\d{1,2}[./]\d{1,2})\b');
final _dashedDate = RegExp(r'^\d{1,2}-\d{1,2}-\d{2,4}$');
final _timePattern = RegExp(r'\b\d{1,2}:\d{2}(?::\d{2})?\b');
final _ipv4Pattern = RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}(?::\d+)?\b');
final _currencyOrPercent = RegExp(
  r'(?:[$€£¥]\s*\d+(?:[.,]\d{1,2})?|\b\d+(?:[.,]\d{1,2})\s*(?:[$€£¥%]|EUR|USD|GBP|CHF)\b)',
  caseSensitive: false,
);
final _decimalNumber = RegExp(r'^\d+[.,]\d{1,2}$');
final _semverLike = RegExp(r'^v?\d{1,3}\.\d{1,3}\.\d{1,3}$', caseSensitive: false);
final _sentenceCandidate = RegExp(
  r'(?<![\w@])(?:(?:#31#|\*31#|\*67|\*82)\s*)?(?:\+\d{1,3}(?:\s*\(0\))?|\(\d{1,5}\)|\d)[\d\s\-()/.]{1,28}\d(?![\w])',
);
const _proseEmergencyNumbers = {'110', '112', '911', '999', '000', '118', '117', '144', '122', '133'};

/// The characters a dial string keeps: digits, a leading plus (or plus right
/// after a service prefix such as `#31#`), star and hash.
String dialDigits(String value) {
  final raw = value.replaceAll(_nonDialChars, '');
  if (!raw.contains('+')) return raw;
  final serviceMatch = _leadingServiceCode.firstMatch(raw);
  if (serviceMatch != null) {
    final prefix = raw.substring(0, serviceMatch.end);
    final rest = raw.substring(serviceMatch.end);
    final restPlus = rest.startsWith('+');
    final restWithoutPlus = rest.replaceAll('+', '');
    return restPlus ? '$prefix+$restWithoutPlus' : '$prefix$restWithoutPlus';
  }
  final leadingPlus = raw.startsWith('+');
  final withoutPlus = raw.replaceAll('+', '');
  return leadingPlus ? '+$withoutPlus' : withoutPlus;
}

/// A pasted or shared number as the dial pad takes it: "+49 (0)30 231 25-000"
/// becomes "+493023125000". URI wrappers (`tel:`, `sip:`) and post-dial pause
/// or parameter suffixes are stripped first so a pasted link never merges
/// parameters or pause digits into the called number. Letters stay when there
/// are no digits, so a pasted name still searches.
String normalizePastedNumber(String value) {
  var text = value.replaceAll(_bidiControls, '').trim();
  final schemeMatch = _pastedUriScheme.firstMatch(text);
  if (schemeMatch != null) {
    final scheme = schemeMatch.group(1)!.toLowerCase();
    text = text.substring(schemeMatch.end);
    final queryIdx = text.indexOf('?');
    if (queryIdx >= 0) text = text.substring(0, queryIdx);
    final semiIdx = text.indexOf(';');
    if (semiIdx >= 0) text = text.substring(0, semiIdx);
    if (scheme == 'sip' || scheme == 'sips') {
      final atIdx = text.indexOf('@');
      if (atIdx >= 0) text = text.substring(0, atIdx);
    }
    if (text.contains('%')) {
      try {
        text = Uri.decodeComponent(text);
      } on ArgumentError {
        // Keep undecoded text when percent escapes are malformed.
      }
    }
    text = text.replaceAll(_bidiControls, '').trim();
  }
  if (!_hasDigit.hasMatch(text)) return text;
  final pauseMatch = _pastedPostDial.firstMatch(text);
  if (pauseMatch != null) {
    text = text.substring(0, pauseMatch.start).trim();
  }
  // The national trunk prefix in brackets after a country code is not dialled.
  return _cleanDialChunk(text);
}

/// Cleans a phone-number-like chunk: strips leading service code temporarily,
/// converts international `00` to `+` (without altering `000`), removes `(0)`
/// after a country code, and returns dialable characters.
String _cleanDialChunk(String text) {
  var body = text.trim();
  var servicePrefix = '';
  final serviceMatch = _leadingServiceCode.firstMatch(body);
  if (serviceMatch != null) {
    servicePrefix = body.substring(0, serviceMatch.end);
    body = body.substring(serviceMatch.end).trimLeft();
  }
  if (_internationalDoubleZero.hasMatch(body)) {
    body = '+${body.substring(2)}';
  }
  body = body.replaceFirstMapped(_trunkPrefix, (m) => m[1]!);
  return dialDigits('$servicePrefix$body');
}

String? _unwrapPhoneUri(String uriText) {
  final schemeMatch = _pastedUriScheme.firstMatch(uriText);
  if (schemeMatch == null) return null;
  final scheme = schemeMatch.group(1)!.toLowerCase();
  var body = uriText.substring(schemeMatch.end);
  final queryIdx = body.indexOf('?');
  if (queryIdx >= 0) body = body.substring(0, queryIdx);
  final semiIdx = body.indexOf(';');
  if (semiIdx >= 0) body = body.substring(0, semiIdx);
  if (scheme == 'sip' || scheme == 'sips') {
    final atIdx = body.indexOf('@');
    if (atIdx >= 0) body = body.substring(0, atIdx);
  }
  if (body.contains('%')) {
    try {
      body = Uri.decodeComponent(body);
    } on ArgumentError {
      // Keep undecoded text when percent escapes are malformed.
    }
  }
  body = body.replaceAll(_bidiControls, '').trim();
  return body.isEmpty ? null : body;
}

bool _looksLikeNonPhoneToken(String token) {
  final t = token.trim();
  if (t.isEmpty) return true;
  if (_isoDatePattern.stringMatch(t) == t) return true;
  if (_dottedOrSlashedDate.stringMatch(t) == t) return true;
  if (_dashedDate.hasMatch(t)) return true;
  if (_timePattern.stringMatch(t) == t) return true;
  if (_ipv4Pattern.stringMatch(t) == t) return true;
  if (_decimalNumber.hasMatch(t)) return true;
  if (_semverLike.hasMatch(t)) {
    final digits = t.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 6) return true;
  }
  return false;
}

String? _validateDirectChunk(
  String raw, {
  required int minDigits,
  required int maxDigits,
  bool allowShortEmergency = true,
}) {
  var body = raw.replaceAll(_bidiControls, '').trim();
  if (body.isEmpty) return null;
  final unwrapped = _unwrapPhoneUri(body);
  if (unwrapped != null) body = unwrapped;
  body = body.replaceFirst(_leadingPhoneLabel, '').trim();
  final pauseMatch = _pastedPostDial.firstMatch(body);
  if (pauseMatch != null) {
    body = body.substring(0, pauseMatch.start).trim();
  }
  if (body.isEmpty || !_directPhoneChars.hasMatch(body)) return null;
  if (_looksLikeNonPhoneToken(body)) return null;
  final cleaned = _cleanDialChunk(body);
  final digitsOnly = cleaned.replaceAll(RegExp(r'\D'), '');
  if (digitsOnly.isEmpty) return null;
  if (cleaned.startsWith('+') && digitsOnly.length < 3) return null;
  if (digitsOnly.length > maxDigits) return null;
  if (digitsOnly.length >= minDigits) return cleaned;
  if (allowShortEmergency && _proseEmergencyNumbers.contains(digitsOnly)) return cleaned;
  return null;
}

String? _extractFromSentence(String raw, {required bool strictSmartPaste}) {
  // Check for an embedded tel:/callto:/sip: URI first.
  final uriMatch = _embeddedPhoneUri.firstMatch(raw);
  if (uriMatch != null) {
    final fromUri = _validateDirectChunk(uriMatch.group(0)!, minDigits: strictSmartPaste ? 3 : 2, maxDigits: 18);
    if (fromUri != null) return fromUri;
  }

  final scrubbed = raw
      .replaceAll(_urlPattern, ' ')
      .replaceAll(_emailPattern, ' ')
      .replaceAll(_isoDatePattern, ' ')
      .replaceAll(_dottedOrSlashedDate, ' ')
      .replaceAll(_timePattern, ' ')
      .replaceAll(_ipv4Pattern, ' ')
      .replaceAll(_currencyOrPercent, ' ');

  String? best;
  var bestScore = -1;
  for (final m in _sentenceCandidate.allMatches(scrubbed)) {
    final token = m.group(0)!.replaceAll(RegExp(r'[\s\-()/.]+$'), '').trim();
    if (token.isEmpty || _looksLikeNonPhoneToken(token)) continue;
    final cleaned = _cleanDialChunk(token);
    final digitsOnly = cleaned.replaceAll(RegExp(r'\D'), '');
    final len = digitsOnly.length;
    if (len > 16) continue;
    final isEmergency = !strictSmartPaste && _proseEmergencyNumbers.contains(digitsOnly);
    final isEmergencySmart = strictSmartPaste && _proseEmergencyNumbers.contains(digitsOnly) && raw.trim() == token;
    if (len < 6 && !isEmergency && !isEmergencySmart) continue;
    if (cleaned.startsWith('+') && len < 5) continue;
    var score = len;
    if (cleaned.startsWith('+')) score += 20;
    if (cleaned.startsWith('0')) score += 10;
    if (token.contains(RegExp(r'[\s\-()/]'))) score += 5;
    if (score > bestScore) {
      bestScore = score;
      best = cleaned;
    }
  }
  return best;
}

/// Extracts and cleans a phone number pasted explicitly onto the dial pad.
/// Strips decoration (`+49 (0)30 23125-417`), `tel:`/`sip:` wrappers and
/// post-dial suffixes, extracts numbers from surrounding text ("call me on
/// 030 23125 417 tomorrow"), keeps emergency numbers (`112`, `tel:112`) and
/// extensions (`202`), and returns null when the clipboard does not hold a
/// phone number.
String? extractPastedPhoneNumber(String raw) {
  final cleaned = raw.replaceAll(_bidiControls, '').trim();
  if (cleaned.isEmpty || !_hasDigit.hasMatch(cleaned)) return null;
  if (_urlPattern.stringMatch(cleaned) == cleaned || _emailPattern.stringMatch(cleaned) == cleaned) {
    return null;
  }
  final direct = _validateDirectChunk(cleaned, minDigits: 2, maxDigits: 18);
  if (direct != null) return direct;
  // If the entire string is only digits/phone punctuation and failed direct
  // validation (e.g. a date, IPv4 address, decimal, or 24-digit tracking ID),
  // refuse it instead of extracting a fragment.
  if (_directPhoneChars.hasMatch(cleaned) || _looksLikeNonPhoneToken(cleaned)) {
    return null;
  }
  return _extractFromSentence(cleaned, strictSmartPaste: false);
}

/// Conservative extractor for automatic smart paste on app resume: ignores
/// long clipboard bodies (> 160 chars) and short ambiguous numbers such as
/// years or counts, while recognizing phone numbers, `tel:` links and
/// standalone emergency numbers.
String? extractSmartPastePhoneNumber(String raw) {
  final cleaned = raw.replaceAll(_bidiControls, '').trim();
  if (cleaned.isEmpty || cleaned.length > 160 || !_hasDigit.hasMatch(cleaned)) return null;
  if (_urlPattern.stringMatch(cleaned) == cleaned || _emailPattern.stringMatch(cleaned) == cleaned) {
    return null;
  }
  if (_pastedUriScheme.hasMatch(cleaned)) {
    return _validateDirectChunk(cleaned, minDigits: 3, maxDigits: 16);
  }
  final direct = _validateDirectChunk(cleaned, minDigits: 6, maxDigits: 16);
  if (direct != null) return direct;
  if (_directPhoneChars.hasMatch(cleaned) || _looksLikeNonPhoneToken(cleaned)) {
    return null;
  }
  return _extractFromSentence(cleaned, strictSmartPaste: true);
}

/// German area codes of two digits after the 0: Berlin, Hamburg, Frankfurt
/// and Munich. Others are written with three.
const _shortAreaCodes = {'30', '40', '69', '89'};

/// A number written for people: "+49 30 23125 417", "030 23125 417", an
/// extension plain ("202"). Decorated phone numbers ("+49 (0)30 23125-417")
/// are normalized into the same format. Groups follow the design's rule: one
/// space between groups. Anything else in groups of three.
String formatNumber(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return raw;
  if (_nonPhoneDisplayChars.hasMatch(trimmed) || !_hasDigit.hasMatch(trimmed)) return raw;
  final withoutTrunk = trimmed.replaceFirstMapped(_trunkPrefix, (m) => m[1]!);
  final digits = withoutTrunk.replaceAll(_nonNumberChars, '');
  if (!_plainNumber.hasMatch(digits)) return raw;
  if (!digits.startsWith('+') && digits.length <= 4) return digits;
  if (digits.startsWith('+49') && digits.length > 3) {
    final rest = digits.substring(3);
    return ['+49', ..._national(rest)].join(' ');
  }
  if (digits.startsWith('0') && !digits.startsWith('00') && digits.length > 4) {
    final groups = _national(digits.substring(1));
    return ['0${groups.first}', ...groups.skip(1)].join(' ');
  }
  if (digits.startsWith('+')) {
    final cc = digits.length > 2 ? digits.substring(0, 3) : digits;
    return [cc, ..._threes(digits.substring(cc.length))].join(' ');
  }
  return _threes(digits).join(' ');
}

/// Area code, then a group of five, then the rest.
List<String> _national(String rest) {
  if (rest.isEmpty) return [];
  final areaLength = rest.length >= 2 && _shortAreaCodes.contains(rest.substring(0, 2)) ? 2 : 3;
  final area = rest.substring(0, areaLength.clamp(0, rest.length));
  final after = rest.substring(area.length);
  if (after.isEmpty) return [area];
  final first = after.substring(0, after.length.clamp(0, 5));
  final last = after.substring(first.length);
  return [area, first, if (last.isNotEmpty) last];
}

List<String> _threes(String s) => [for (var i = 0; i < s.length; i += 3) s.substring(i, (i + 3).clamp(0, s.length))];

/// A comparable form of a number: "+49 (0)30 23125-417", "0049 30 23125 417"
/// and "030 23125 417" all become "03023125417".
String canonicalNumber(String value) {
  final withoutTrunk = value.trim().replaceFirstMapped(_trunkPrefix, (m) => m[1]!);
  var digits = dialDigits(withoutTrunk);
  if (digits.startsWith('00') && digits.length > 2) {
    digits = '+${digits.substring(2)}';
  }
  if (digits.startsWith('+49') && digits.length > 3) {
    return '0${digits.substring(3)}';
  }
  return digits;
}

/// The same number written two ways: "+49 30 23125 417" and "030 23125 417".
bool sameNumber(String a, String b) => canonicalNumber(a) == canonicalNumber(b);
