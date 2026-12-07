/// The characters a dial string keeps: digits, plus, star and hash.
String dialDigits(String value) => value.replaceAll(RegExp(r'[^\d+*#]'), '');

/// A pasted or shared number as the dial pad takes it: "+49 (0)30 231 25-000"
/// becomes "+493023125000". Letters stay when there are no digits, so a
/// pasted name still searches.
String normalizePastedNumber(String value) {
  final text = value.trim();
  if (!RegExp(r'\d').hasMatch(text)) return text;
  // The national trunk prefix in brackets after a country code is not dialled.
  final withoutTrunk = text.replaceFirstMapped(RegExp(r'^(\+\d{1,3})\s*\(0\)'), (m) => m[1]!);
  return dialDigits(withoutTrunk.startsWith('00') ? '+${withoutTrunk.substring(2)}' : withoutTrunk);
}

/// German area codes of two digits after the 0: Berlin, Hamburg, Frankfurt
/// and Munich. Others are written with three.
const _shortAreaCodes = {'30', '40', '69', '89'};

/// A number written for people: "+49 30 23125 417", "030 23125 417", an
/// extension plain ("202"). Groups follow the design's rule: one space
/// between groups. Anything else in groups of three.
String formatNumber(String raw) {
  final digits = raw;
  if (!RegExp(r'^\+?\d+$').hasMatch(digits)) return raw;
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

/// The same number written two ways: "+49 30 23125 417" and "030 23125 417".
bool sameNumber(String a, String b) => _local(a) == _local(b);

String _local(String value) => dialDigits(value).replaceFirst(RegExp(r'^\+49'), '0');
