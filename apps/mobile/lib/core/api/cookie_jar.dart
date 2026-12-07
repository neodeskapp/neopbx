import 'dart:convert';

/// The cookies one phone system set: the session cookie `neopbx.sid` and the
/// CSRF cookie `neopbx_csrf`. The app is not a browser, so it keeps them
/// itself, per phone system, and stores the session in the system's secure
/// storage (see SessionStore).
class CookieJar {
  CookieJar([Map<String, String>? values]) : _values = _sanitize(values);

  /// Reads what [encode] wrote; an empty jar for anything else.
  factory CookieJar.decode(String? stored) {
    if (stored == null || stored.isEmpty) return CookieJar();
    try {
      final map = (jsonDecode(stored) as Map<String, Object?>).map((k, v) => MapEntry(k, v! as String));
      return CookieJar(map);
    } on Object {
      return CookieJar();
    }
  }

  /// The session cookie's name.
  static const session = 'neopbx.sid';

  /// The CSRF cookie's name.
  static const csrf = 'neopbx_csrf';

  static const maxCookies = 16;
  static const maxNameLength = 128;
  static const maxValueLength = 4096;
  static final _tokenName = RegExp(r"^[!#$%&'*+\-.^_`|~0-9A-Za-z]+$");
  static final _badValue = RegExp(r'[\x00-\x1F\x7F;]');

  static bool _validName(String name) => name.isNotEmpty && name.length <= maxNameLength && _tokenName.hasMatch(name);

  static bool _validValue(String value) => value.length <= maxValueLength && !_badValue.hasMatch(value);

  static Map<String, String> _sanitize(Map<String, String>? values) {
    final out = <String, String>{};
    if (values == null) return out;
    for (final entry in values.entries) {
      if (!_validName(entry.key) || !_validValue(entry.value) || entry.value.isEmpty) continue;
      if (out.length >= maxCookies && entry.key != session && entry.key != csrf) continue;
      if (out.length >= maxCookies) {
        final evict = out.keys.where((k) => k != session && k != csrf).firstOrNull;
        if (evict != null) out.remove(evict);
      }
      out[entry.key] = entry.value;
    }
    return out;
  }

  final Map<String, String> _values;

  bool get hasSession => (_values[session] ?? '').isNotEmpty;

  String? operator [](String name) => _values[name];

  /// The Cookie header, or null without cookies.
  String? get header => _values.isEmpty ? null : _values.entries.map((e) => '${e.key}=${e.value}').join('; ');

  /// Takes the Set-Cookie headers of an answer. A cookie with Max-Age 0, an
  /// expiry in the past or an empty value is removed. Answers whether the
  /// session cookie changed.
  bool takeSetCookies(Iterable<String> setCookies, {DateTime? now}) {
    final before = _values[session];
    final at = now ?? DateTime.now();
    for (final line in setCookies) {
      final parts = line.split(';');
      final pair = parts.first;
      final eq = pair.indexOf('=');
      if (eq <= 0) continue;
      final name = pair.substring(0, eq).trim();
      if (!_validName(name)) continue;
      var value = pair.substring(eq + 1).trim();
      if (value.length >= 2 && value.startsWith('"') && value.endsWith('"')) {
        value = value.substring(1, value.length - 1);
      }
      var gone = value.isEmpty;
      for (final attr in parts.skip(1)) {
        final a = attr.trim();
        final lower = a.toLowerCase();
        if (lower.startsWith('max-age=')) {
          final age = int.tryParse(a.substring(8).trim());
          if (age != null && age <= 0) gone = true;
        } else if (lower.startsWith('expires=')) {
          final when = _parseHttpDate(a.substring(8).trim());
          if (when != null && !when.isAfter(at)) gone = true;
        }
      }
      if (gone) {
        _values.remove(name);
      } else {
        if (!_validValue(value)) continue;
        if (!_values.containsKey(name) && _values.length >= maxCookies) {
          if (name != session && name != csrf) continue;
          final evict = _values.keys.where((k) => k != session && k != csrf).firstOrNull;
          if (evict != null) _values.remove(evict);
        }
        _values[name] = value;
      }
    }
    return _values[session] != before;
  }

  /// Forgets every cookie (sign-out).
  void clear() => _values.clear();

  /// Forgets one cookie.
  void remove(String name) => _values.remove(name);

  String encode() => jsonEncode(_values);
}

DateTime? _parseHttpDate(String value) {
  // "Thu, 01 Jan 1970 00:00:00 GMT"
  final m = RegExp(r'(\d{1,2})[ -]([A-Za-z]{3})[ -](\d{2,4}) (\d{2}):(\d{2}):(\d{2})').firstMatch(value);
  if (m == null) return null;
  const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  final month = months.indexOf(m[2]!.toLowerCase()) + 1;
  if (month == 0) return null;
  var year = int.parse(m[3]!);
  if (year < 100) year += year < 70 ? 2000 : 1900;
  return DateTime.utc(year, month, int.parse(m[1]!), int.parse(m[4]!), int.parse(m[5]!), int.parse(m[6]!));
}
