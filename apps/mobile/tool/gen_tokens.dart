// Writes lib/design/tokens.g.dart from design/quiet/tokens.json.
//
//   dart run tool/gen_tokens.dart
import 'dart:io';

import 'src/paths.dart';
import 'src/tokens_gen.dart';

void main() {
  final source = File(tokensJsonPath).readAsStringSync();
  File(tokensDartPath).writeAsStringSync(generateTokens(source));
  stdout.writeln('wrote $tokensDartPath');
}
