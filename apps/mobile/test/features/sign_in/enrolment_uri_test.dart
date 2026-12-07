import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/sign_in/enrolment_uri.dart';

void main() {
  const secret = 's3cr3t_token_value_1234567890';
  const validHttps = 'neopbx://enrol#v=1&server=https%3A%2F%2Fpbx.fernhill.example&secret=$secret';

  test('parses valid enrolment URI with optional account and hides secret in toString', () {
    final (link, problem) = parseEnrolmentUri('$validHttps&account=clara%40fernhill.example');
    expect(problem, isNull);
    expect(link, isNotNull);
    expect(link!.server.origin, 'https://pbx.fernhill.example');
    expect(link.secret, secret);
    expect(link.account, 'clara@fernhill.example');
    expect(link.toString(), isNot(contains(secret)));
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
    expect(jsonFields!.account, 'Ada Kim');

    expect(parseEnrolmentFile('not a setup file').$2, EnrolmentParseProblem.invalidFormat);
  });
}
