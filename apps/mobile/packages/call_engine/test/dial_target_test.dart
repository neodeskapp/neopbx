import 'dart:convert';
import 'dart:io';

import 'package:call_engine/src/engine/dial_target.dart';
import 'package:flutter_test/flutter_test.dart';

/// The server's number plans: the server decides by them which dialled
/// strings are emergency calls.
const _plansDir = '../../../../neopbx-server/numbering/countries';

/// Every form of an emergency number the server takes for one (Go
/// `numbering.Plan.EmergencyForms`), built from a plan the same way.
Set<String> _serverForms(Map<String, Object?> plan) {
  final cc = plan['country_code']! as String;
  final intl = plan['international_prefix']! as String;
  final nat = plan['national_prefix']! as String;
  final emergency = plan['emergency']! as Map<String, Object?>;
  final numbers = (emergency['numbers']! as List).cast<String>();
  final dialled = ((emergency['dialled_prefixes'] as List?) ?? const [])
      .cast<String>();
  final anonymous = ((plan['anonymous_prefixes'] as List?) ?? const [])
      .cast<String>();
  final base = <String>{};
  for (final n in numbers) {
    base
      ..add('+$n')
      ..add('$intl$n');
    for (final f in [n, if (nat.isNotEmpty) '$nat$n']) {
      base.add('+$cc$f');
      for (final g in [f, '$intl$cc$f']) {
        base.add(g);
        for (final pre in dialled) {
          base.add('$pre$g');
        }
      }
    }
  }
  return {
    ...base,
    for (final pre in ['#31#', '*31#', ...anonymous])
      for (final f in base) '$pre$f',
  };
}

void main() {
  final plans = [
    for (final f in Directory(
      _plansDir,
    ).listSync().whereType<File>().where((f) => f.path.endsWith('.json')))
      jsonDecode(f.readAsStringSync()) as Map<String, Object?>,
  ];

  test('the plus prefixes are those of the plans', () {
    expect(plans, isNotEmpty);
    expect(plusPrefixes.toSet(), {
      '#31#',
      '*31#',
      for (final p in plans)
        ...((p['anonymous_prefixes'] as List?) ?? const []).cast<String>(),
    });
  });

  // An emergency call is never refused (P84): every form the server takes
  // must be dialable, also written with spaces ("3651 +33 17").
  for (final plan in plans) {
    test(
      '${plan['country']}: every emergency form the server takes is dialable (#1325)',
      () {
        final refused = <String>[
          for (final form in _serverForms(plan)) ...[
            if (dialTarget(form) != form) form,
            if (dialTarget(form.split('').join(' ')) != form)
              form.split('').join(' '),
          ],
        ];
        expect(refused, isEmpty);
      },
    );
  }

  test('a plus elsewhere is refused', () {
    for (final s in [
      '+',
      '12+34',
      '3652+3317',
      '++4930',
      '+49+30',
      '#31#++49112',
    ]) {
      expect(dialTarget(s), isNull, reason: s);
    }
    expect(dialTarget('3651 +33 17'), '3651+3317');
    expect(dialTarget('#31# +49 112'), '#31#+49112');
  });
}
