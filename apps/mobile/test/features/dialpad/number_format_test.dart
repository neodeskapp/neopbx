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

  test('extractPastedPhoneNumber cleans formatted numbers, URIs, emergency numbers and sentences', () {
    expect(extractPastedPhoneNumber('+49 (0)30 23125-417'), '+493023125417');
    expect(extractPastedPhoneNumber('0049 (0)30 / 23125 417'), '+493023125417');
    expect(extractPastedPhoneNumber('(030) 23125.417'), '03023125417');
    expect(extractPastedPhoneNumber('tel:+49 30 23125 417'), '+493023125417');
    expect(extractPastedPhoneNumber('tel:%2B49%2030%2023125%20417'), '+493023125417');
    expect(extractPastedPhoneNumber('tel:112;phone-context=+49'), '112');
    expect(extractPastedPhoneNumber('sip:112@pbx.fernhill.example'), '112');
    expect(extractPastedPhoneNumber('030 23125 417 ext. 9'), '03023125417');
    expect(extractPastedPhoneNumber('112'), '112');
    expect(extractPastedPhoneNumber('000'), '000');
    expect(extractPastedPhoneNumber('+49 112'), '+49112');
    expect(extractPastedPhoneNumber('#31#112'), '#31#112');
    expect(extractPastedPhoneNumber('202'), '202');
    expect(extractPastedPhoneNumber('\u202A+49 30 23125 417\u202C'), '+493023125417');
    expect(extractPastedPhoneNumber('call me on 030 23125 417 tomorrow'), '03023125417');
    expect(extractPastedPhoneNumber('Reach Greta at +49 (0)30 23125-417.'), '+493023125417');
    expect(extractPastedPhoneNumber('Use tel:+49 30 23125 417 to reach us'), '+493023125417');
    expect(extractPastedPhoneNumber('Emergency: 112.'), '112');
    expect(extractPastedPhoneNumber('After 14:30 on 17.04.2026 call 030 23125 417'), '03023125417');
  });

  test('extractPastedPhoneNumber refuses non-numbers, dates, URLs, emails, IPs and huge IDs', () {
    for (final sample in const [
      '',
      '   ',
      'hello world',
      'https://pbx.fernhill.example/calls/03023125417',
      'greta03023125417@fernhill.example',
      '2026-04-17',
      '17.04.2026',
      '04/17/2026',
      '14:30:00',
      '192.168.1.10',
      '0.0.92',
      '19.99 EUR',
      'Meeting in 2026',
      'See you at 14:30 on 17.04.2026',
      '999988887777666655554444',
    ]) {
      expect(extractPastedPhoneNumber(sample), isNull, reason: 'should refuse "$sample"');
    }
  });

  test('extractSmartPastePhoneNumber is conservative on long bodies and short ambiguous numbers', () {
    expect(extractSmartPastePhoneNumber('030 23125 417'), '03023125417');
    expect(extractSmartPastePhoneNumber('call me on 030 23125 417 tomorrow'), '03023125417');
    expect(extractSmartPastePhoneNumber('tel:+49 30 23125 417'), '+493023125417');
    expect(extractSmartPastePhoneNumber('112'), '112');
    expect(extractSmartPastePhoneNumber('2026'), isNull);
    expect(extractSmartPastePhoneNumber('Order 202'), isNull);
    expect(extractSmartPastePhoneNumber('${'x' * 150} 030 23125 417'), isNull);
  });
}
