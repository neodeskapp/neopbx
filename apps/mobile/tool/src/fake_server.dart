// A fake NeoPBX server for the app's tests and for running the app without
// a real server. It answers the routes the app uses with the answers the
// real server gave in its contract tests
// (neopbx-server/console/contract/testdata/golden/cases), and keeps just
// enough state for sign-in: sessions, the CSRF token, second-factor
// challenges, and the live event socket.
//
// It is plain Dart (dart:io), so it runs in `flutter test` and alone:
//   dart run tool/fake_server.dart --port 3399
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'fake_chat.dart';

/// An account of the sample company Fernhill IT, as the test stack seeds it.
class FakeAccount {
  const FakeAccount(this.username, this.displayName, this.role, {this.secondFactor = false});

  final String username;
  final String displayName;

  /// The role whose recorded answers it gets: owner, user, receptionist, ...
  final String role;

  /// Signs in with a TOTP code after the password.
  final bool secondFactor;
}

class FakeNeoPbx {
  FakeNeoPbx({
    required this.goldenDir,
    this.password = 'fernhill-test-password',
    this.totpCode = '123456',
    this.recoveryCode = 'fern-hill-code',
    this.appSignIn = false,
    this.version = '0.0.0-fake',
  });

  /// The folder of the contract goldens' cases.
  final String goldenDir;

  /// The one password every account has.
  final String password;

  /// The TOTP code and the recovery code the second-factor account takes.
  final String totpCode;
  final String recoveryCode;

  /// Offers the sign-in through an identity provider for apps
  /// (`app_sign_in`, the start redirect and `/api/auth/app/exchange`).
  bool appSignIn;
  final String version;

  static const accounts = [
    FakeAccount('e2e_owner', 'Clara Fernhill', 'owner'),
    FakeAccount('e2e_system_admin', 'Jonas Weber', 'system_admin'),
    FakeAccount('e2e_manager', 'Mira Novak', 'manager'),
    FakeAccount('e2e_receptionist', 'Lea Brandt', 'receptionist'),
    FakeAccount('e2e_user', 'Ben Schulz', 'user'),
    FakeAccount('e2e_second_factor', 'Ada Kim', 'user', secondFactor: true),
  ];

  late HttpServer _server;
  final _random = Random.secure();
  final _sessions = <String, FakeAccount>{};
  final _challenges = <String, FakeAccount>{};
  final _appCodes = <String, String>{};
  final _sockets = <WebSocket>[];
  final _cases = <String, Map<String, Object?>>{};
  late final chat = FakeChatHandler(push: push);

  /// "METHOD /path" of every request, in order.
  final requests = <String>[];

  late Uri address;

  Future<Uri> start({int port = 0, InternetAddress? host}) async {
    _server = await HttpServer.bind(host ?? InternetAddress.loopbackIPv4, port);
    address = Uri(scheme: 'http', host: _server.address.address, port: _server.port);
    _server.listen((r) => unawaited(_handle(r)));
    return address;
  }

  Future<void> close() async {
    for (final s in List.of(_sockets)) {
      await s.close();
    }
    _sockets.clear();
    await _server.close(force: true);
  }

  /// Sends a live event message to every open socket.
  void push(Map<String, Object?> message) {
    for (final s in _sockets) {
      s.add(jsonEncode(message));
    }
  }

  /// Ends every session; open sockets close with 1008 "session ended".
  Future<void> endSessions() async {
    _sessions.clear();
    for (final s in List.of(_sockets)) {
      await s.close(1008, 'session ended');
    }
    _sockets.clear();
  }

  String _token([int bytes = 32]) =>
      List<int>.generate(bytes, (_) => _random.nextInt(256)).map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  Map<String, Object?> _case(String name) => _cases.putIfAbsent(name, () {
    final file = File('$goldenDir/$name.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, Object?>;
  });

  /// The recorded body of [name] for [role], with its placeholders filled.
  (int, Object?) _answer(String name, String role, {Map<String, String> fill = const {}}) {
    final answers = (_case(name)['answers']! as List<Object?>).cast<Map<String, Object?>>();
    final answer = answers.firstWhere(
      (a) => (a['roles']! as List<Object?>).contains(role),
      orElse: () => answers.first,
    );
    final body = (answer['body']! as Map<String, Object?>)['json'];
    return (answer['status']! as int, _fill(body, fill));
  }

  Object? _fill(Object? value, Map<String, String> fill) {
    if (value is Map<String, Object?>) return value.map((k, v) => MapEntry(k, _fill(v, fill)));
    if (value is List<Object?>) return value.map((v) => _fill(v, fill)).toList();
    if (value is String) {
      if (fill.containsKey(value)) return fill[value];
      if (RegExp(r'^<id>$|^\{ext\d+\}$').hasMatch(value)) return '1';
      if (value == '<version>') return version;
      if (value == '<time>') return DateTime.now().toUtc().toIso8601String();
      if (RegExp(r'^<[a-z_]+>$').hasMatch(value)) return 'fake';
    }
    return value;
  }

  void _send(HttpRequest r, int status, Object? body, {List<String> cookies = const []}) {
    r.response.statusCode = status;
    r.response.headers.contentType = ContentType.json;
    r.response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    for (final c in cookies) {
      r.response.headers.add(HttpHeaders.setCookieHeader, c);
    }
    r.response.write(jsonEncode(body));
    unawaited(r.response.close());
  }

  void _fail(HttpRequest r, int status, String code, String error) =>
      _send(r, status, {'success': false, 'error': error, 'code': code});

  String? _cookie(HttpRequest r, String name) {
    for (final c in r.cookies) {
      if (c.name == name) return c.value;
    }
    return null;
  }

  FakeAccount? _who(HttpRequest r) => _sessions[_cookie(r, 'neopbx.sid')];

  /// The CSRF cookie's token, made when missing.
  (String, String?) _csrf(HttpRequest r) {
    final have = _cookie(r, 'neopbx_csrf');
    if (have != null && have.endsWith('.fake')) return (have.substring(0, have.length - 5), null);
    final token = _token();
    return (token, 'neopbx_csrf=$token.fake; Path=/; HttpOnly; SameSite=Lax');
  }

  bool _csrfOk(HttpRequest r) {
    final have = _cookie(r, 'neopbx_csrf');
    return have != null && r.headers.value('X-CSRF-Token') == have.replaceFirst('.fake', '');
  }

  String _startSession(FakeAccount account) {
    final sid = _token();
    _sessions[sid] = account;
    return 'neopbx.sid=$sid; Path=/; HttpOnly; SameSite=Lax; Max-Age=2592000';
  }

  Future<Object?> _jsonBody(HttpRequest r) async {
    final text = await utf8.decoder.bind(r).join();
    if (text.isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  Future<void> _handle(HttpRequest r) async {
    final path = r.uri.path;
    requests.add('${r.method} $path');
    final write = r.method != 'GET' && r.method != 'HEAD';
    if (write && !path.startsWith('/api/auth/app/') && !_csrfOk(r)) {
      await r.drain<void>();
      return _fail(r, 403, 'csrf_invalid', 'The security token is missing or expired. Reload the page and try again.');
    }
    final who = _who(r);
    final role = who?.role ?? 'signed-out';
    switch ((r.method, path)) {
      case ('GET', '/api/health'):
        final (status, body) = _answer('system/health', 'signed-out');
        return _send(r, status, body);
      case ('GET', '/api/auth/state'):
        final (token, cookie) = _csrf(r);
        final (status, body) = _answer('auth/state', role, fill: {'<token>': token});
        final data = (body! as Map<String, Object?>)['data']! as Map<String, Object?>;
        data['signed_in'] = who != null;
        return _send(r, status, body, cookies: [?cookie]);
      case ('GET', '/api/auth/sign-in-options'):
        final (status, body) = _answer('identity/options', 'signed-out', fill: {'<id>': '1'});
        if (appSignIn) ((body! as Map<String, Object?>)['data']! as Map<String, Object?>)['app_sign_in'] = true;
        return _send(r, status, body);
      case ('POST', '/api/auth/login'):
        final body = await _jsonBody(r);
        final username = body is Map<String, Object?> ? body['username'] : null;
        final account = accounts.where((a) => a.username == username).firstOrNull;
        if (account == null || body is! Map<String, Object?> || body['password'] != password) {
          final (status, answer) = _answer('auth/login-wrong-password', 'signed-out');
          return _send(r, status, answer);
        }
        if (account.secondFactor) {
          final challenge = _token(16);
          _challenges[challenge] = account;
          final (status, answer) = _answer(
            'auth/login-second-factor-asked',
            'signed-out',
            fill: {'{secret:challenge}': challenge},
          );
          return _send(r, status, answer);
        }
        return _signedIn(r, account);
      case ('POST', '/api/auth/login/second-factor'):
        final body = await _jsonBody(r);
        final challenge = body is Map<String, Object?> ? body['challenge'] : null;
        final account = _challenges[challenge];
        if (account == null) {
          final (status, answer) = _answer('auth/login-second-factor-unknown', 'signed-out');
          return _send(r, status, answer);
        }
        final code = (body! as Map<String, Object?>)['code'];
        if (code != totpCode && code != recoveryCode) {
          return _fail(r, 401, 'code_invalid', 'The code is wrong or was used already.');
        }
        _challenges.remove(challenge);
        return _signedIn(r, account);
      case ('POST', '/api/auth/logout'):
        await r.drain<void>();
        _sessions.remove(_cookie(r, 'neopbx.sid'));
        final (status, body) = _answer('auth/logout', 'owner');
        return _send(r, status, body, cookies: ['neopbx.sid=; Path=/; Max-Age=0']);
      case ('GET', '/api/console/bootstrap'):
        final (token, cookie) = _csrf(r);
        final (status, body) = _answer('console/bootstrap', role, fill: {'<token>': token});
        return _send(r, status, body, cookies: [?cookie]);
      case ('GET', '/api/webcaller/me'):
        final (status, body) = _answer('webcallerapp/me', role);
        return _send(r, status, body);
      case ('GET', '/api/me/status'):
        final (status, body) = _answer('statuses/mine', role);
        return _send(r, status, body);
      case ('POST', '/api/auth/app/exchange'):
        final body = await _jsonBody(r);
        if (!appSignIn || body is! Map<String, Object?>) return _fail(r, 404, 'not_found', 'Not found.');
        final challenge = _appCodes.remove(body['code']);
        final verifier = body['code_verifier'];
        if (challenge == null || verifier is! String || _s256(verifier) != challenge) {
          return _fail(r, 400, 'code_invalid', 'The code is wrong or was used already.');
        }
        return _send(r, 200, {'success': true}, cookies: [_startSession(accounts.first)]);
      case ('GET', '/ws/console-events'):
        return _socket(r, who);
    }
    final start = RegExp(r'^/api/auth/oidc/([^/]+)/start$').firstMatch(path);
    if (r.method == 'GET' && start != null) {
      final q = r.uri.queryParameters;
      final redirect = q['app_redirect_uri'];
      if (!appSignIn || redirect == null) return _fail(r, 404, 'not_found', 'Not found.');
      final code = _token(16);
      _appCodes[code] = q['app_code_challenge'] ?? '';
      r.response
        ..statusCode = HttpStatus.found
        ..headers.set(
          HttpHeaders.locationHeader,
          Uri.parse(redirect).replace(queryParameters: {'app_state': q['app_state'] ?? '', 'code': code}).toString(),
        );
      return r.response.close();
    }
    if (await chat.handle(
      r,
      signedIn: who != null,
      username: who?.username ?? '',
      displayName: who?.displayName ?? '',
      send: _send,
      fail: _fail,
      jsonBody: _jsonBody,
    )) {
      return;
    }
    await r.drain<void>();
    _fail(r, 404, 'not_found', 'Not found.');
  }

  static String _s256(String verifier) =>
      base64Url.encode(sha256.convert(ascii.encode(verifier)).bytes).replaceAll('=', '');

  void _signedIn(HttpRequest r, FakeAccount account) {
    final (status, body) = _answer('auth/login-second-factor', 'signed-out');
    final data = (body! as Map<String, Object?>)['data']! as Map<String, Object?>;
    data['user'] = {'id': '1', 'username': account.username, 'display_name': account.displayName};
    _send(r, status, body, cookies: [_startSession(account), 'neopbx_csrf=; Path=/; Max-Age=0']);
  }

  Future<void> _socket(HttpRequest r, FakeAccount? who) async {
    if (who == null) {
      r.response.statusCode = 401;
      return r.response.close();
    }
    if (r.headers.value('Origin') != address.toString()) {
      r.response.statusCode = 403;
      return r.response.close();
    }
    final socket = await WebSocketTransformer.upgrade(r);
    _sockets.add(socket);
    socket.listen((_) {}, onDone: () => _sockets.remove(socket));
  }
}
