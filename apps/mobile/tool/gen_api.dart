// Writes lib/core/api/generated/neopbx_api.g.dart from the server's
// openapi.json.
//
//   dart run tool/gen_api.dart
import 'dart:io';

import 'src/api_gen.dart';
import 'src/paths.dart';

void main() {
  final source = File(openApiPath).readAsStringSync();
  File(apiDartPath).writeAsStringSync(generateApi(source));
  stdout.writeln('wrote $apiDartPath');
}
