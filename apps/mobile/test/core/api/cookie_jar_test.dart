import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/cookie_jar.dart';

void main() {
  test('takes the session and CSRF cookies and sends them back', () {
    final jar = CookieJar();
    final changed = jar.takeSetCookies([
      'neopbx.sid=${'a' * 64}; Path=/; HttpOnly; Secure; SameSite=Lax',
      'neopbx_csrf=t.mac; Path=/; HttpOnly',
    ]);
    expect(changed, isTrue);
    expect(jar.hasSession, isTrue);
    expect(jar.header, 'neopbx.sid=${'a' * 64}; neopbx_csrf=t.mac');
  });

  test('a cookie that expired or has Max-Age 0 is removed', () {
    final jar = CookieJar({'neopbx.sid': 's', 'neopbx_csrf': 'c'});
    expect(jar.takeSetCookies(['neopbx.sid=; Path=/; Max-Age=0']), isTrue);
    expect(jar.hasSession, isFalse);
    jar.takeSetCookies(['neopbx_csrf=c; Expires=Thu, 01 Jan 1970 00:00:00 GMT'], now: DateTime.utc(2026, 12, 7));
    expect(jar.header, isNull);
  });

  test('a change of another cookie does not count as a session change', () {
    final jar = CookieJar({'neopbx.sid': 's'});
    expect(jar.takeSetCookies(['neopbx_csrf=x']), isFalse);
  });

  test('encodes and decodes for the secret store', () {
    final jar = CookieJar({'neopbx.sid': 's'});
    expect(CookieJar.decode(jar.encode())['neopbx.sid'], 's');
    expect(CookieJar.decode('not json').hasSession, isFalse);
  });

  test('refuses invalid cookie names, control characters, oversized values and cookie flooding', () {
    final jar = CookieJar();
    jar.takeSetCookies([
      'bad name=1; Path=/',
      'bad\tname=1; Path=/',
      'ok_ctrl=val\x00ue; Path=/',
      'too_big=${'x' * 5000}; Path=/',
      'neopbx.sid=good-session; Path=/; HttpOnly',
      for (var i = 0; i < 30; i++) 'extra_$i=v$i; Path=/',
    ]);
    expect(jar['bad name'], isNull);
    expect(jar['bad\tname'], isNull);
    expect(jar['ok_ctrl'], isNull);
    expect(jar['too_big'], isNull);
    expect(jar['neopbx.sid'], 'good-session');
    expect(jar.header!.split('; ').length, lessThanOrEqualTo(16));
  });
}
