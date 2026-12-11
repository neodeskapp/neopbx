import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/calls/emergency_numbers.dart';

/// The server's number plans: the server decides by them which dialled
/// strings are emergency calls.
const _plansDir = '../../neopbx-server/numbering/countries';

/// Every form of an emergency number the server takes for one (Go
/// `numbering.Plan.EmergencyForms`), built from a plan the same way.
Map<String, String> _serverForms(Map<String, Object?> plan) {
  final cc = plan['country_code']! as String;
  final intl = plan['international_prefix']! as String;
  final nat = plan['national_prefix']! as String;
  final emergency = plan['emergency']! as Map<String, Object?>;
  final numbers = (emergency['numbers']! as List).cast<String>();
  final dialled = ((emergency['dialled_prefixes'] as List?) ?? const []).cast<String>();
  final anonymous = ((plan['anonymous_prefixes'] as List?) ?? const []).cast<String>();
  final base = <String, String>{};
  for (final n in numbers) {
    base['+$n'] = n;
    base['$intl$n'] = n;
    for (final f in [n, if (nat.isNotEmpty) '$nat$n']) {
      base['+$cc$f'] = n;
      for (final g in [f, '$intl$cc$f']) {
        base[g] = n;
        for (final pre in dialled) {
          base['$pre$g'] = n;
        }
      }
    }
  }
  for (final n in numbers) {
    base[n] = n;
  }
  final out = Map.of(base);
  for (final pre in ['#31#', '*31#', ...anonymous]) {
    base.forEach((f, n) => out.putIfAbsent('$pre$f', () => n));
  }
  return out;
}

void main() {
  final plans = {
    for (final f in Directory(_plansDir).listSync().whereType<File>().where((f) => f.path.endsWith('.json')))
      (jsonDecode(f.readAsStringSync()) as Map<String, Object?>)['country']! as String:
          jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
  };

  test('the app knows every country a server can be in', () {
    expect(plans.keys.toSet(), EmergencyNumbers.serverCountries);
  });

  for (final MapEntry(key: iso, value: plan) in plans.entries) {
    test('$iso: the app takes every form the server takes for an emergency call', () {
      final numbers = ((plan['emergency']! as Map)['numbers']! as List).cast<String>().toSet();
      expect(EmergencyNumbers.byCountry[iso], numbers, reason: 'emergency_numbers.dart differs from $iso.json');
      final anonymous = ((plan['anonymous_prefixes'] as List?) ?? const []).cast<String>().toSet()
        ..removeAll(['#31#', '*31#']);
      expect(
        (EmergencyNumbers.anonymousPrefixes[iso] ?? const []).toSet(),
        anonymous,
        reason: 'anonymous prefixes in emergency_numbers.dart differ from $iso.json',
      );
      final missed = <String>[];
      for (final MapEntry(key: form, value: n) in _serverForms(plan).entries) {
        // A phone in that country.
        if (EmergencyNumbers.match(form, countryIso: iso) != n) missed.add('$form on a phone in $iso');
        // A computer knows no country; a person without route.view does
        // not get the server's list (403): every country's numbers count
        // (P90).
        if (EmergencyNumbers.match(form, countries: EmergencyNumbers.serverCountries) != n) {
          missed.add('$form on a computer');
        }
      }
      expect(missed, isEmpty);
    });
  }
}
