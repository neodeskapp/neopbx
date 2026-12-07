import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/dialpad/number_format.dart';

void main() {
  test('numbers are written in groups with one space', () {
    expect(formatNumber('+493023125417'), '+49 30 23125 417');
    expect(formatNumber('03023125417'), '030 23125 417');
    expect(formatNumber('+49 (0)30 23125-417'), '+49 30 23125 417');
    expect(formatNumber('030/23125-417'), '030 23125 417');
    expect(formatNumber('+49221123'), '+49 221 123');
    expect(formatNumber('202'), '202');
    expect(formatNumber('+4930'), '+49 30');
    expect(formatNumber('12345678'), '123 456 78');
  });

  test('anything that is not a number stays as it is', () {
    expect(formatNumber('Lea'), 'Lea');
    expect(formatNumber('*20*202'), '*20*202');
    expect(formatNumber('+'), '+');
  });

  test('a pasted number loses its decoration, URI parameters, pause suffixes and trunk prefix', () {
    expect(normalizePastedNumber('+49 (0)30 231 25-000'), '+493023125000');
    expect(normalizePastedNumber('0049 30 23125 417'), '+493023125417');
    expect(normalizePastedNumber('tel 030/23125-417'), '03023125417');
    expect(normalizePastedNumber('tel:112;phone-context=+49'), '112');
    expect(normalizePastedNumber('tel:%2B49%20112'), '+49112');
    expect(normalizePastedNumber('sip:112@pbx.fernhill.example'), '112');
    expect(normalizePastedNumber('112,9'), '112');
    expect(normalizePastedNumber('112;9'), '112');
    expect(normalizePastedNumber('112p9'), '112');
    expect(normalizePastedNumber('112w9'), '112');
    expect(normalizePastedNumber('#31#+49 112'), '#31#+49112');
    expect(normalizePastedNumber('\u202A+49 112\u202C'), '+49112');
    expect(normalizePastedNumber('Lea Brandt'), 'Lea Brandt');
  });

  test('the same number written two ways', () {
    expect(sameNumber('+49 30 23125 417', '030 23125 417'), isTrue);
    expect(sameNumber('0049 30 23125 417', '+49 (0)30 23125-417'), isTrue);
    expect(sameNumber('+49 30 23125 417', '030 23125 418'), isFalse);
  });
}
