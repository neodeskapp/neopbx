// Writes lib/l10n/arb/app_<locale>.arb from the product's language files
// and l10n/keys.json. Run `flutter gen-l10n` after it (docs/mobile.md).
//
//   dart run tool/l10n.dart
import 'dart:io';

import 'src/l10n_gen.dart';
import 'src/paths.dart';

void main() {
  final languages = {
    for (final f in Directory(productLangDir).listSync().whereType<File>().where((f) => f.path.endsWith('.json')))
      f.uri.pathSegments.last.replaceAll('.json', ''): f.readAsStringSync(),
  };
  final Map<String, String> arbs;
  try {
    arbs = generateArbs(File(appKeysPath).readAsStringSync(), languages);
  } on L10nException catch (e) {
    stderr.writeln(e.message);
    exitCode = 1;
    return;
  }
  final dir = Directory(arbDir)..createSync(recursive: true);
  for (final old in dir.listSync().whereType<File>().where((f) => f.path.endsWith('.arb'))) {
    if (!arbs.containsKey(old.uri.pathSegments.last)) old.deleteSync();
  }
  for (final e in arbs.entries) {
    File('${dir.path}/${e.key}').writeAsStringSync(e.value);
  }
  stdout.writeln('wrote ${arbs.length} ARB files to $arbDir');
}
