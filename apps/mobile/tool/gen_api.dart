// Writes lib/core/api/generated/neopbx_api.g.dart from the server's
// openapi.json. flutter run, test, build and drive do it on their own
// (hook/build.dart); run this for `flutter analyze` and the editor after a
// fresh clone or a change of openapi.json:
//
//   dart run tool/gen_api.dart
import 'dart:io';

import 'src/api_gen.dart';
import 'src/paths.dart';

void main() {
  final source = File(openApiPath).readAsStringSync();
  File(apiDartPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(generateApi(source));
  stdout.writeln('wrote $apiDartPath');
}
