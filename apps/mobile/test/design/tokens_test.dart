import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/design/theme.dart';

import '../../tool/src/paths.dart';
import '../../tool/src/tokens_gen.dart';
import '../support/files.dart';

void main() {
  test('tokens.g.dart is what tool/gen_tokens.dart makes from tokens.json', () {
    final made = generateTokens(readText(tokensJsonPath));
    expect(
      readText(tokensDartPath),
      made,
      reason: 'design/quiet/tokens.json changed: run `dart run tool/gen_tokens.dart` in apps/mobile',
    );
  });

  test('the generated values are the ones in tokens.json', () {
    expect(neoLight.ink, const Color(0xFF1B1E1F));
    expect(neoDark.lime, const Color(0xFFA3E635));
    expect(neoLight.scrim, const Color(0x47141A17));
    expect(NeoType.size6, 44);
    expect(NeoSize.key, 72);
    expect(NeoMotion.sheet, const Duration(milliseconds: 160));
  });

  test('a changed token makes different Dart', () {
    final json = readText(tokensJsonPath);
    expect(generateTokens(json.replaceFirst('"#1b1e1f"', '"#000000"')), isNot(generateTokens(json)));
  });
}
