import 'package:flutter_test/flutter_test.dart';

import '../support/totp.dart';

void main() {
  test('the TOTP of the integration test is RFC 6238 (SHA-1 vectors)', () {
    // "12345678901234567890" in base32; the RFC's codes have 8 digits, these
    // are their last 6.
    const rfcSeed = 'GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ';
    expect(totp(rfcSeed, DateTime.fromMillisecondsSinceEpoch(59 * 1000, isUtc: true)), '287082');
    expect(totp(rfcSeed, DateTime.fromMillisecondsSinceEpoch(1111111109 * 1000, isUtc: true)), '081804');
    expect(totp(rfcSeed, DateTime.fromMillisecondsSinceEpoch(2000000000 * 1000, isUtc: true)), '279037');
  });
}
