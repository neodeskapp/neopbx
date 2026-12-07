import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/platform/browser_sign_in.dart';

void main() {
  test('the challenge is the S256 of the verifier (RFC 7636, appendix B)', () {
    expect(
      Pkce.challengeOf('dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk'),
      'E9Melhoa2OwvFrEMTJguCHaoeK1t8URWbuGJSstw-cM',
    );
  });

  test('a random verifier has 43 URL-safe characters and no padding', () {
    final pkce = Pkce.random(Random(1));
    expect(pkce.verifier, matches(RegExp(r'^[A-Za-z0-9_-]{43}$')));
    expect(pkce.challenge, Pkce.challengeOf(pkce.verifier));
    expect(Pkce.random(Random(2)).verifier, isNot(pkce.verifier));
  });
}
