import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/api_caller.dart';
import 'package:neopbx/core/api/cookie_jar.dart';
import 'package:neopbx/core/api/http_api_caller.dart';
import 'package:neopbx/core/api/server_address.dart';

/// A tiny server that behaves like NeoPBX's pipeline for CSRF and cookies.
class _Server {
  late HttpServer server;
  final requests = <HttpRequest>[];
  String csrf = 'token-1';
  int refusals = 0;

  Future<ServerAddress> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen(_handle);
    return ServerAddress.parse('http://127.0.0.1:${server.port}', allowPlainHttp: true).$1!;
  }

  void _json(HttpRequest r, int status, Object body, {List<String> cookies = const []}) {
    r.response.statusCode = status;
    r.response.headers.contentType = ContentType.json;
    for (final c in cookies) {
      r.response.headers.add(HttpHeaders.setCookieHeader, c);
    }
    r.response.write(jsonEncode(body));
    unawaited(r.response.close());
  }

  Future<void> _handle(HttpRequest r) async {
    requests.add(r);
    await r.drain<void>();
    final path = r.uri.path;
    if (path == '/api/auth/state') {
      return _json(
        r,
        200,
        {
          'success': true,
          'data': {'csrf_token': csrf, 'signed_in': false},
        },
        cookies: ['neopbx_csrf=$csrf.mac; Path=/; HttpOnly'],
      );
    }
    if (path == '/api/auth/login') {
      if (refusals > 0) {
        refusals--;
        return _json(r, 403, {'success': false, 'error': 'The security token is missing.', 'code': 'csrf_invalid'});
      }
      if (r.headers.value('X-CSRF-Token') != csrf) {
        return _json(r, 403, {'success': false, 'error': 'The security token is missing.', 'code': 'csrf_invalid'});
      }
      return _json(
        r,
        200,
        {
          'success': true,
          'data': {'ok': 1},
        },
        cookies: ['neopbx.sid=${'s' * 64}; Path=/; HttpOnly'],
      );
    }
    if (path == '/api/me') {
      return _json(r, 401, {'success': false, 'error': 'Your session ended.', 'code': 'session_idle'});
    }
    if (path == '/api/locked') {
      r.response.headers.set('Retry-After', '30');
      return _json(r, 429, {'success': false, 'error': 'Too many attempts.', 'code': 'account_locked'});
    }
    if (path == '/api/html') {
      r.response.write('<html></html>');
      return r.response.close();
    }
    if (path == '/api/huge') {
      r.response.headers.contentType = ContentType.json;
      r.response.write('{"success":true,"data":"${'x' * 4096}"}');
      return r.response.close();
    }
    _json(r, 200, {'success': true});
  }
}

void main() {
  late _Server fake;
  late ServerAddress address;
  setUp(() async {
    // flutter_test answers every HTTP request with 400; these tests talk to
    // a real local server.
    HttpOverrides.global = null;
    fake = _Server();
    address = await fake.start();
  });
  tearDown(() => fake.server.close(force: true));

  test('a write fetches the CSRF token first and sends it with the cookie and the origin', () async {
    var stored = 0;
    final jar = CookieJar();
    final caller = HttpApiCaller(address: address, cookies: jar, onCookiesChanged: () => stored++);
    final data = await caller.json('POST', '/api/auth/login', body: {'username': 'u', 'password': 'p'});
    expect(data, {'ok': 1});
    expect(fake.requests.map((r) => r.uri.path), ['/api/auth/state', '/api/auth/login']);
    final login = fake.requests.last;
    expect(login.headers.value('X-CSRF-Token'), 'token-1');
    expect(login.headers.value('Origin'), address.origin);
    expect(login.headers.value(HttpHeaders.cookieHeader), contains('neopbx_csrf=token-1.mac'));
    expect(jar.hasSession, isTrue);
    expect(stored, 1, reason: 'the new session is handed on to be stored');
  });

  test('a refused CSRF token is read again once', () async {
    fake.refusals = 1;
    final caller = HttpApiCaller(address: address, cookies: CookieJar());
    await caller.json('POST', '/api/auth/login', body: {});
    expect(fake.requests.where((r) => r.uri.path == '/api/auth/state'), hasLength(2));
  });

  test('a second refusal is not retried for ever', () async {
    fake.refusals = 5;
    final caller = HttpApiCaller(address: address, cookies: CookieJar());
    await expectLater(
      caller.json('POST', '/api/auth/login', body: {}),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'csrf_invalid')),
    );
  });

  test('an ended session is an ApiException that says so and is reported', () async {
    ApiException? reported;
    final caller = HttpApiCaller(address: address, cookies: CookieJar(), onSignedOut: (e) => reported = e);
    await expectLater(
      caller.json('GET', '/api/me'),
      throwsA(
        isA<ApiException>().having((e) => e.signedOut, 'signedOut', isTrue).having((e) => e.status, 'status', 401),
      ),
    );
    expect(reported?.code, 'session_idle');
  });

  test('Retry-After of a 429 is kept', () async {
    final caller = HttpApiCaller(address: address, cookies: CookieJar());
    await expectLater(
      caller.json('GET', '/api/locked'),
      throwsA(isA<ApiException>().having((e) => e.retryAfter, 'retryAfter', const Duration(seconds: 30))),
    );
  });

  test('an answer that is not the envelope is a bad answer', () async {
    final caller = HttpApiCaller(address: address, cookies: CookieJar());
    await expectLater(
      caller.json('GET', '/api/html'),
      throwsA(isA<ApiException>().having((e) => e.failure, 'failure', ApiFailure.badAnswer)),
    );
  });

  test('a server that does not answer is a network failure', () async {
    await fake.server.close(force: true);
    final caller = HttpApiCaller(address: address, cookies: CookieJar(), timeout: const Duration(seconds: 2));
    await expectLater(
      caller.json('GET', '/api/health'),
      throwsA(isA<ApiException>().having((e) => e.failure, 'failure', ApiFailure.network)),
    );
  });

  test('a certificate the platform does not trust is refused', skip: !_hasOpenssl(), () async {
    // A TLS server with a self-signed certificate made now: the client must
    // not connect. No key is kept in the repository.
    final dir = Directory.systemTemp.createTempSync('neopbx-tls');
    addTearDown(() => dir.deleteSync(recursive: true));
    final made = await Process.run('openssl', [
      'req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-days', '1', '-subj', '/CN=127.0.0.1', //
      '-keyout', '${dir.path}/key.pem', '-out', '${dir.path}/cert.pem',
    ]);
    expect(made.exitCode, 0, reason: 'openssl makes the test certificate: ${made.stderr}');
    final context = SecurityContext()
      ..useCertificateChain('${dir.path}/cert.pem')
      ..usePrivateKey('${dir.path}/key.pem');
    final tls = await HttpServer.bindSecure(InternetAddress.loopbackIPv4, 0, context);
    tls.listen((r) => r.response.close());
    addTearDown(() => tls.close(force: true));
    final caller = HttpApiCaller(
      address: ServerAddress.parse('https://127.0.0.1:${tls.port}').$1!,
      cookies: CookieJar(),
    );
    await expectLater(
      caller.json('GET', '/api/health'),
      throwsA(isA<ApiException>().having((e) => e.failure, 'failure', ApiFailure.certificate)),
    );
  });

  test('an oversized body is refused before buffering it all', () async {
    final caller = HttpApiCaller(address: address, cookies: CookieJar(), maxJsonBytes: 1024);
    await expectLater(
      caller.json('GET', '/api/huge'),
      throwsA(isA<ApiException>().having((e) => e.failure, 'failure', ApiFailure.badAnswer)),
    );
  });

  test('raw writes retry a refused CSRF token once and report an ended session', () async {
    fake.refusals = 1;
    ApiException? reported;
    final caller = HttpApiCaller(address: address, cookies: CookieJar(), onSignedOut: (e) => reported = e);
    final login = await caller.raw('POST', '/api/auth/login', body: ApiBody.json(const {}));
    expect(login.status, 200);
    expect(fake.requests.where((r) => r.uri.path == '/api/auth/state'), hasLength(2));

    final ended = await caller.raw('GET', '/api/me');
    expect(ended.status, 401);
    expect(reported?.code, 'session_idle');
  });
}

bool _hasOpenssl() {
  try {
    return Process.runSync('openssl', ['version']).exitCode == 0;
  } on ProcessException {
    return false;
  }
}
