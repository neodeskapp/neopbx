import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/l10n/l10n.dart';

import '../../tool/src/l10n_gen.dart';
import '../../tool/src/paths.dart';
import '../support/files.dart';
import '../support/harness.dart';

Map<String, String> _languages() => {
  for (final f in Directory(productLangDir).listSync().whereType<File>().where((f) => f.path.endsWith('.json')))
    f.uri.pathSegments.last.replaceAll('.json', ''): f.readAsStringSync(),
};

void main() {
  final keys = readText(appKeysPath);

  test('the ARB files are what tool/l10n.dart makes from the product language files', () {
    final made = generateArbs(keys, _languages());
    expect(made.keys, hasLength(26));
    for (final e in made.entries) {
      expect(
        readText('$arbDir/${e.key}'),
        e.value,
        reason: '${e.key} is old: run `dart run tool/l10n.dart` and `flutter gen-l10n`',
      );
    }
  });

  test('every key the app uses is in all 26 languages', () {
    final langs = _languages();
    final names = (jsonDecode(keys) as Map<String, Object?>).values.cast<String>();
    for (final e in langs.entries) {
      final tree = jsonDecode(e.value) as Map<String, Object?>;
      for (final key in names) {
        Object? node = tree;
        for (final part in key.split('.')) {
          node = node is Map<String, Object?> ? node[part] : null;
        }
        expect(node, isA<String>(), reason: '${e.key}.json lacks $key');
      }
    }
  });

  test('a language that lacks a key, or a placeholder, fails the pipeline', () {
    final langs = _languages();
    final de = jsonDecode(langs['de']!) as Map<String, Object?>;
    ((de['mobile']! as Map<String, Object?>)['dial']! as Map<String, Object?>).remove('placeholder');
    expect(
      () => generateArbs(keys, {...langs, 'de': jsonEncode(de)}),
      throwsA(
        isA<L10nException>().having((e) => e.message, 'message', contains('de.json lacks mobile.dial.placeholder')),
      ),
    );
    final fr = jsonDecode(langs['fr']!) as Map<String, Object?>;
    ((fr['mobile']! as Map<String, Object?>)['dial']! as Map<String, Object?>)['extension'] = 'Poste';
    expect(
      () => generateArbs(keys, {...langs, 'fr': jsonEncode(fr)}),
      throwsA(isA<L10nException>().having((e) => e.message, 'message', contains('mobile.dial.extension'))),
    );
  });

  test('the app has the 26 languages of the server', () {
    expect(appLocales.map(localeTag).toSet(), hasLength(26));
    expect(appLocales.map(localeTag), containsAll(['ar', 'de', 'zh', 'zh_TW', 'nb']));
  });

  testWidgets('German and Arabic show their own texts, Arabic from right to left', (tester) async {
    await pumpApp(tester, overrides: [], locale: const Locale('de'));
    expect(find.text('Name oder Nummer eingeben'), findsOneWidget);
    await pumpApp(tester, locale: const Locale('ar'));
    expect(find.text('اكتب اسمًا أو رقمًا'), findsOneWidget);
    final context = tester.element(find.text('اكتب اسمًا أو رقمًا'));
    expect(Directionality.of(context), TextDirection.rtl);
    // The keys stay in their order from the left.
    expect(tester.getCenter(find.bySemanticsLabel('1')).dx, lessThan(tester.getCenter(find.bySemanticsLabel('3')).dx));
  });
}
