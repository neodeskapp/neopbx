// Turns the product's language files into the app's ARB files.
//
// The product has one set of language files for the console, the web caller
// and the apps (neopbx-server/console/static/files/lang, 26 languages). The
// app takes the keys listed in l10n/keys.json, each under the name it has in
// the app, and writes lib/l10n/arb/app_<locale>.arb; `flutter gen-l10n`
// turns those into AppLocalizations. The app's own texts are under the
// `mobile` namespace of the product's files.
import 'dart:convert';

/// The ARB files for [languages] (code to the text of its JSON file), keyed
/// by file name. Throws [L10nException] when a language lacks a key or a
/// text lacks a placeholder of its English text.
Map<String, String> generateArbs(String keysJson, Map<String, String> languages) {
  final keys = (jsonDecode(keysJson) as Map<String, Object?>).map((name, key) => MapEntry(name, key! as String));
  final names = keys.keys.toList()..sort();
  final flat = {for (final e in languages.entries) e.key: _flatten(jsonDecode(e.value) as Map<String, Object?>)};
  final en = flat['en'];
  if (en == null) throw const L10nException('en.json is missing');
  final problems = <String>[];
  final out = <String, String>{};
  for (final code in (flat.keys.toList()..sort())) {
    final texts = flat[code]!;
    final locale = code.replaceAll('-', '_');
    final arb = <String, Object?>{'@@locale': locale};
    for (final name in names) {
      final key = keys[name]!;
      final text = texts[key];
      if (text == null || text.trim().isEmpty) {
        problems.add('$code.json lacks $key (the app\'s $name)');
        continue;
      }
      final wanted = _placeholders(en[key] ?? '');
      final have = _placeholders(text);
      if (!have.containsAll(wanted) || !wanted.containsAll(have)) {
        problems.add('$code.json: $key has the placeholders $have, English has $wanted');
      }
      arb[name] = text;
      if (code == 'en') {
        arb['@$name'] = {
          'description': 'Product key $key',
          if (wanted.isNotEmpty)
            'placeholders': {
              for (final p in wanted.toList()..sort()) p: {'type': 'String'},
            },
        };
      }
    }
    out['app_$locale.arb'] = '${const JsonEncoder.withIndent('  ').convert(arb)}\n';
  }
  if (problems.isNotEmpty) throw L10nException(problems.join('\n'));
  return out;
}

/// The keys of a language file as "a.b.c" to its text, without `meta`.
Map<String, String> _flatten(Map<String, Object?> tree, [String prefix = '']) {
  final out = <String, String>{};
  for (final e in tree.entries) {
    if (prefix.isEmpty && e.key == 'meta') continue;
    final key = '$prefix${e.key}';
    final v = e.value;
    if (v is String) {
      out[key] = v;
    } else if (v is Map<String, Object?>) {
      out.addAll(_flatten(v, '$key.'));
    }
  }
  return out;
}

Set<String> _placeholders(String text) => RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m[1]!).toSet();

class L10nException implements Exception {
  const L10nException(this.message);

  final String message;

  @override
  String toString() => message;
}
