import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/sign_in/enrolment_uri.dart';

void main() {
  const secret = 's3cr3t_token_value_1234567890';
  const validHttps = 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.fernhill.example&secret=$secret';

  test('parses valid enrolment URI, ignores an account member and hides secret in toString', () {
    final (link, problem) = parseEnrolmentUri('$validHttps&account=clara%40fernhill.example');
    expect(problem, isNull);
    expect(link, isNotNull);
    expect(link!.server.origin, 'https://pbx.fernhill.example');
    expect(link.secret, secret);
    expect(link.toString(), isNot(contains(secret)));
    expect(link.toString(), isNot(contains('clara')));
  });

  test('rejects query parameters, duplicate keys, bad scheme, bad host, bad version and short secrets', () {
    expect(
      parseEnrolmentUri('https://enrol#v=1&server=https://pbx.example&secret=$secret').$2,
      EnrolmentParseProblem.invalidFormat,
    );
    expect(
      parseEnrolmentUri('neopbx://other#v=1&server=https://pbx.example&secret=$secret').$2,
      EnrolmentParseProblem.invalidFormat,
    );
    expect(
      parseEnrolmentUri('neopbx://enrol?v=1&server=https://pbx.example&secret=$secret').$2,
      EnrolmentParseProblem.invalidFormat,
    );
    expect(
      parseEnrolmentUri('neopbx://enrol?foo=bar#v=1&server=https%3A%2F%2Fpbx.fernhill.example&secret=$secret').$2,
      EnrolmentParseProblem.invalidFormat,
    );
    expect(parseEnrolmentUri('$validHttps&secret=second_secret_value_1234').$2, EnrolmentParseProblem.invalidFormat);
    expect(
      parseEnrolmentUri('neopbx://enrol#v=2&server=https%3A%2F%2Fpbx.example&secret=$secret').$2,
      EnrolmentParseProblem.unsupportedVersion,
    );
    expect(
      parseEnrolmentUri('neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=too-short').$2,
      EnrolmentParseProblem.invalidFormat,
    );
    expect(
      parseEnrolmentUri('neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.example&secret=has%20space%20inside12345').$2,
      EnrolmentParseProblem.invalidFormat,
    );
  });

  test('refuses plain http server unless allowPlainHttp is enabled', () {
    const httpLink = 'neopbx://enrol#v=1&server=http%3A%2F%2F127.0.0.1%3A8080&secret=$secret';
    expect(parseEnrolmentUri(httpLink).$2, EnrolmentParseProblem.plainHttp);
    final (allowed, problem) = parseEnrolmentUri(httpLink, allowPlainHttp: true);
    expect(problem, isNull);
    expect(allowed!.server.origin, 'http://127.0.0.1:8080');
  });

  test('parses plain-text and JSON .enrolment setup files', () {
    final (plain, plainErr) = parseEnrolmentFile('$validHttps\n');
    expect(plainErr, isNull);
    expect(plain!.secret, secret);

    final (jsonLink, jsonErr) = parseEnrolmentFile('{"link":"$validHttps"}');
    expect(jsonErr, isNull);
    expect(jsonLink!.server.origin, 'https://pbx.fernhill.example');

    final (jsonFields, fieldsErr) = parseEnrolmentFile(
      '{"v":1,"server":"https://pbx.fernhill.example","secret":"$secret","account":"Ada Kim"}',
    );
    expect(fieldsErr, isNull);
    expect(jsonFields!.secret, secret);
    expect(jsonFields.toString(), isNot(contains('Ada Kim')));

    expect(parseEnrolmentFile('not a setup file').$2, EnrolmentParseProblem.invalidFormat);
  });

  test(
    'rejects missing scheme, non-root paths, internal or metadata addresses, oversized payloads and control chars',
    () {
      // Missing explicit scheme or non-empty path on server origin.
      expect(
        parseEnrolmentUri('neopbx://enrol#v=1&server=pbx.fernhill.example&secret=$secret').$2,
        EnrolmentParseProblem.invalidFormat,
      );
      expect(
        parseEnrolmentUri('neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.fernhill.example%2Fsubpath&secret=$secret').$2,
        EnrolmentParseProblem.invalidFormat,
      );

      // Cloud metadata / link-local, unspecified, multicast and broadcast addresses are always refused.
      for (final badHost in [
        '169.254.169.254',
        '0.0.0.0',
        '255.255.255.255',
        '224.0.0.1',
        '%5Bfe80%3A%3A1%5D',
        '%5B%3A%3A%5D',
      ]) {
        expect(
          parseEnrolmentUri('neopbx://enrol#v=1&server=https%3A%2F%2F$badHost&secret=$secret').$2,
          EnrolmentParseProblem.invalidFormat,
          reason: 'must reject $badHost',
        );
      }

      // Loopback is refused unless allowPlainHttp is enabled for local development/CI.
      for (final loopback in ['127.0.0.1', 'localhost', '%5B%3A%3A1%5D']) {
        expect(
          parseEnrolmentUri('neopbx://enrol#v=1&server=https%3A%2F%2F$loopback&secret=$secret').$2,
          EnrolmentParseProblem.invalidFormat,
          reason: 'must reject loopback $loopback in release mode',
        );
      }

      // Even with allowPlainHttp, plain http to a non-loopback host is refused.
      expect(
        parseEnrolmentUri(
          'neopbx://enrol#v=1&server=http%3A%2F%2Fpbx.fernhill.example&secret=$secret',
          allowPlainHttp: true,
        ).$2,
        EnrolmentParseProblem.plainHttp,
      );

      // Oversized URI (> 4096) and oversized setup file (> 8192) are refused cleanly.
      final hugePad = 'a' * 5000;
      expect(parseEnrolmentUri('$validHttps&account=$hugePad').$2, EnrolmentParseProblem.invalidFormat);
      expect(
        parseEnrolmentFile('{"link":"$validHttps","pad":"${'x' * 9000}"}').$2,
        EnrolmentParseProblem.invalidFormat,
      );

      // An account member with control characters is ignored like any other.
      final (withCtrl, ctrlErr) = parseEnrolmentUri('$validHttps&account=clara%0Aevil');
      expect(ctrlErr, isNull);
      expect(withCtrl!.secret, secret);
    },
  );
}
