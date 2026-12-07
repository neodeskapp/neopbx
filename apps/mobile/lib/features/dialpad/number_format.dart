final _nonDialChars = RegExp(r'[^\d+*#]');
final _hasDigit = RegExp(r'\d');
final _trunkPrefix = RegExp(r'^(\+\d{1,3})\s*\(0\)');
final _nonPhoneDisplayChars = RegExp(r'[^\d\s+()\-/.]');
final _nonNumberChars = RegExp(r'[^\d+]');
final _plainNumber = RegExp(r'^\+?\d+$');

/// The characters a dial string keeps: digits, plus, star and hash.
String dialDigits(String value) => value.replaceAll(_nonDialChars, '');

/// A pasted or shared number as the dial pad takes it: "+49 (0)30 231 25-000"
/// becomes "+493023125000". Letters stay when there are no digits, so a
/// pasted name still searches.
String normalizePastedNumber(String value) {
  final text = value.trim();
  if (!_hasDigit.hasMatch(text)) return text;
  // The national trunk prefix in brackets after a country code is not dialled.
  final withoutTrunk = text.replaceFirstMapped(_trunkPrefix, (m) => m[1]!);
  return dialDigits(withoutTrunk.startsWith('00') ? '+${withoutTrunk.substring(2)}' : withoutTrunk);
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
