import 'dart:convert';
import 'dart:io';

import 'package:call_engine/call_engine.dart';

/// Minimal NeoPBX HTTP session client that implements [CredentialProvider].
///
/// Signs in via `POST /api/auth/login`, carries the session cookie and CSRF
/// token, and fetches short-lived SIP credentials from
/// `POST /api/webcaller/credentials`.
class NeopbxSessionClient implements CredentialProvider {
  NeopbxSessionClient({
    required this.serverUrl,
    required this.username,
    required this.password,
    this.clientKind = '',
    this.clientId = '',
    this.clientName = '',
  });

  final Uri serverUrl;
  final String username;
  final String password;
  final String clientKind;
  final String clientId;
  final String clientName;

  final HttpClient _http = HttpClient();
  final Map<String, String> _cookies = <String, String>{};
  String _csrfToken = '';
  bool _signedIn = false;

  /// Derives the WebSocket base URI (`ws://` or `wss://`) from [serverUrl].
  Uri get socketBase => serverUrl.replace(
        scheme: serverUrl.scheme == 'https' ? 'wss' : 'ws',
      );

  /// Current `Cookie` header value to attach to `/ws/sip` upgrades.
  String get cookieHeader =>
      _cookies.entries.map((e) => '${e.key}=${e.value}').join('; ');

  /// Signs in and populates the session cookie and CSRF token.
  Future<void> signIn() async {
    await _refreshAuthState();
    final resp = await _postJson(
      '/api/auth/login',
      <String, Object?>{
        'username': username,
        'password': password,
      },
    );
    if (resp.statusCode != HttpStatus.ok) {
      throw CallEngineException(
        resp.statusCode == HttpStatus.unauthorized ||
                resp.statusCode == HttpStatus.forbidden
            ? CallEngineErrorCode.signedOut
            : CallEngineErrorCode.server,
        'Login failed (${resp.statusCode}): ${resp.rawBody}',
      );
    }
    _signedIn = true;
    await _refreshAuthState();
  }

  @override
  Future<SipCredentials> fetchCredentials() async {
    if (!_signedIn) {
      await signIn();
    }
    final credBody = <String, Object?>{
      if (clientKind.isNotEmpty) 'client_kind': clientKind,
      if (clientId.isNotEmpty) 'client_id': clientId,
      if (clientName.isNotEmpty) 'client_name': clientName,
    };
    var resp = await _postJson('/api/webcaller/credentials', credBody);
    if (resp.statusCode == HttpStatus.unauthorized) {
      _signedIn = false;
      await signIn();
      resp = await _postJson('/api/webcaller/credentials', credBody);
    }
    if (resp.statusCode != HttpStatus.ok) {
      throw _mapCredentialError(resp);
    }
    final root = jsonDecode(resp.rawBody) as Map<String, Object?>;
    final data = (root['data'] as Map<String, Object?>?) ?? root;

    final deviceId = (data['device_id'] as String?) ?? '';
    final sipUser = (data['username'] as String?) ?? '';
    final sipPassword = (data['password'] as String?) ?? '';
    final extension = (data['extension'] as String?) ?? '';
    final displayName = (data['display_name'] as String?) ?? '';
    final domain = (data['domain'] as String?) ?? serverUrl.host;
    final socketPath = (data['socket_path'] as String?) ?? '/ws/sip';
    final expiresRaw = (data['expires_at'] as String?) ?? '';
    final expiresAt = DateTime.tryParse(expiresRaw)?.toUtc() ??
        DateTime.now().toUtc().add(const Duration(hours: 12));

    return SipCredentials(
      deviceId: deviceId,
      username: sipUser,
      password: sipPassword,
      extension: extension,
      displayName: displayName,
      domain: domain,
      socketPath: socketPath,
      expiresAt: expiresAt,
      socketHeaders: <String, String>{
        if (_cookies.isNotEmpty) 'Cookie': cookieHeader,
      },
    );
  }

  Future<void> _refreshAuthState() async {
    final req = await _http.getUrl(serverUrl.resolve('/api/auth/state'));
    if (_cookies.isNotEmpty) {
      req.headers.set(HttpHeaders.cookieHeader, cookieHeader);
    }
    final resp = await req.close();
    final body = await utf8.decodeStream(resp);
    _storeCookies(resp.cookies);
    if (resp.statusCode != HttpStatus.ok) {
      throw CallEngineException(
        CallEngineErrorCode.server,
        'GET /api/auth/state failed (${resp.statusCode}): $body',
      );
    }
    final root = jsonDecode(body) as Map<String, Object?>;
    final data = (root['data'] as Map<String, Object?>?) ?? root;
    final token = data['csrf_token'] as String?;
    if (token != null && token.isNotEmpty) {
      _csrfToken = token;
    }
  }

  Future<({int statusCode, String rawBody})> _postJson(
    String path,
    Map<String, Object?> payload,
  ) async {
    final req = await _http.postUrl(serverUrl.resolve(path));
    req.headers.contentType = ContentType.json;
    if (_cookies.isNotEmpty) {
      req.headers.set(HttpHeaders.cookieHeader, cookieHeader);
    }
    if (_csrfToken.isNotEmpty) {
      req.headers.set('X-CSRF-Token', _csrfToken);
    }
    req.write(jsonEncode(payload));
    final resp = await req.close();
    final body = await utf8.decodeStream(resp);
    _storeCookies(resp.cookies);
    return (statusCode: resp.statusCode, rawBody: body);
  }

  void _storeCookies(List<Cookie> cookies) {
    for (final c in cookies) {
      if (c.value.isEmpty) {
        _cookies.remove(c.name);
      } else {
        _cookies[c.name] = c.value;
      }
    }
  }

  CallEngineException _mapCredentialError(
    ({int statusCode, String rawBody}) resp,
  ) {
    try {
      final decoded = jsonDecode(resp.rawBody) as Map<String, Object?>;
      final code = decoded['code'] as String?;
      if (code == 'no_extension') {
        return const CallEngineException(
          CallEngineErrorCode.noExtension,
          'Account has no extension',
        );
      }
      if (code == 'device_disabled') {
        return const CallEngineException(
          CallEngineErrorCode.deviceDisabled,
          'Device is disabled',
        );
      }
    } catch (_) {
      // Fall through to status code mapping.
    }
    if (resp.statusCode == HttpStatus.unauthorized ||
        resp.statusCode == HttpStatus.forbidden) {
      return CallEngineException(
        CallEngineErrorCode.signedOut,
        'Credentials refused (${resp.statusCode})',
      );
    }
    return CallEngineException(
      CallEngineErrorCode.server,
      'Credentials failed (${resp.statusCode}): ${resp.rawBody}',
    );
  }

  void close() {
    _http.close(force: true);
  }
}
