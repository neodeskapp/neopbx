/// Emergency numbers that must NEVER be placed through NeoPBX.
///
/// Always handed off to the phone's own dialer so the cellular network routes
/// them with caller location and works without VoIP or data connectivity.
class EmergencyNumbers {
  const EmergencyNumbers._();

  /// Numbers treated as emergency regardless of country.
  static const Set<String> universal = {'110', '112', '911'};

  /// Additional country-specific emergency short codes keyed by ISO 3166-1
  /// alpha-2 code (uppercase).
  static const Map<String, Set<String>> byCountry = {
    'AT': {'112', '122', '133', '144', '142'},
    'AU': {'000', '112'},
    'BE': {'100', '101', '112'},
    'BR': {'190', '192', '193', '112', '911'},
    'CA': {'911', '112'},
    'CH': {'112', '117', '118', '144', '1414'},
    'CN': {'110', '119', '120', '112'},
    'CZ': {'112', '150', '155', '158'},
    'DE': {'110', '112'},
    'DK': {'112'},
    'ES': {'112', '091', '092', '080', '061'},
    'FI': {'112'},
    'FR': {'112', '15', '17', '18', '114'},
    'GB': {'999', '112'},
    'HU': {'112', '104', '105', '107'},
    'ID': {'112', '110', '113', '118', '119'},
    'IE': {'999', '112'},
    'IN': {'112', '100', '101', '102', '108'},
    'IT': {'112', '113', '115', '118'},
    'JP': {'110', '118', '119'},
    'KR': {'112', '119'},
    'NL': {'112'},
    'NO': {'110', '112', '113'},
    'NZ': {'111', '112'},
    'PL': {'112', '997', '998', '999'},
    'PT': {'112'},
    'RO': {'112'},
    'SE': {'112'},
    'TH': {'191', '199', '1669'},
    'TR': {'112', '110', '155'},
    'TW': {'110', '119', '112'},
    'UA': {'112', '101', '102', '103', '104'},
    'US': {'911', '112'},
    'VN': {'113', '114', '115'},
  };

  /// Strips spaces, hyphens, dots, slashes and parentheses, keeping digits and
  /// a leading `+` (if present) or `*`/`#`.
  static String normalize(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';
    final buf = StringBuffer();
    for (var i = 0; i < trimmed.length; i++) {
      final ch = trimmed[i];
      if (ch == '+' && buf.isEmpty) {
        buf.write(ch);
      } else if ((ch.codeUnitAt(0) >= 0x30 && ch.codeUnitAt(0) <= 0x39) || ch == '*' || ch == '#') {
        buf.write(ch);
      }
    }
    return buf.toString();
  }

  /// True when [input] matches an emergency number for [countryIso] or any
  /// server-configured [extraNumbers].
  static bool isEmergency(String input, {String? countryIso, Iterable<String> extraNumbers = const <String>[]}) {
    final cleaned = normalize(input);
    if (cleaned.isEmpty || cleaned.startsWith('+')) return false;
    if (universal.contains(cleaned)) return true;
    final iso = countryIso?.trim().toUpperCase();
    if (iso != null && iso.length == 2) {
      final countrySet = byCountry[iso];
      if (countrySet != null && countrySet.contains(cleaned)) return true;
    }
    for (final raw in extraNumbers) {
      final norm = normalize(raw);
      if (norm.isNotEmpty && norm == cleaned) return true;
    }
    return false;
  }
}
