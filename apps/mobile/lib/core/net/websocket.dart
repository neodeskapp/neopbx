import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../api/cookie_jar.dart';
import '../api/http_api_caller.dart';
import '../api/server_address.dart';

/// The server refused to open a socket: 401 signed out, 403 not allowed
/// (another origin, the allow list), 404, 503.
class SocketRefused implements Exception {
  const SocketRefused(this.status);

  final int status;

  @override
  String toString() => 'SocketRefused($status)';
}

/// Opens a websocket to [path] on [address] with the session's cookies and
/// the server's own origin, as the server's socket registry expects. The
/// handshake is made by hand so a refusal tells its HTTP status. The SIP
/// socket (`/ws/sip`, [protocols] `sip`) opens the same way.
Future<WebSocket> openServerSocket(
  ServerAddress address,
  String path, {
  required CookieJar cookies,
  Map<String, String>? query,
  List<String> protocols = const [],
  HttpClient? client,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final ownsClient = client == null;
  final http = client ?? secureHttpClient();
  try {
    final uri = address.resolve(path, query);
    final key = base64.encode(List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    final request = await http.openUrl('GET', uri).timeout(timeout);
    request.followRedirects = false;
    request.headers
      ..set(HttpHeaders.connectionHeader, 'Upgrade')
      ..set(HttpHeaders.upgradeHeader, 'websocket')
      ..set('Sec-WebSocket-Version', '13')
      ..set('Sec-WebSocket-Key', key)
      ..set('Origin', address.origin);
    if (protocols.isNotEmpty) request.headers.set('Sec-WebSocket-Protocol', protocols.join(', '));
    final cookie = cookies.header;
    if (cookie != null) request.headers.set(HttpHeaders.cookieHeader, cookie);
    final response = await request.close().timeout(timeout);
    if (response.statusCode != HttpStatus.switchingProtocols) {
      await _discardSocket(response, timeout);
      throw SocketRefused(response.statusCode);
    }
    final accept = response.headers.value('Sec-WebSocket-Accept');
    final expected = base64.encode(sha1.convert(utf8.encode('${key}258EAFA5-E914-47DA-95CA-C5AB0DC85B11')).bytes);
    final protocol = response.headers.value('Sec-WebSocket-Protocol');
    final badProtocol = protocols.isEmpty ? protocol != null : (protocol == null || !protocols.contains(protocol));
    if (accept != expected || badProtocol) {
      await _discardSocket(response, timeout);
      throw const WebSocketException('the server answered the handshake wrongly');
    }
    // The websocket made from it owns the socket; the caller closes that.
    // ignore: close_sinks
    final socket = await response.detachSocket().timeout(timeout);
    if (ownsClient) http.close();
    return WebSocket.fromUpgradedSocket(socket, protocol: protocol, serverSide: false)
      ..pingInterval = const Duration(seconds: 30);
  } on Object {
    if (ownsClient) http.close(force: true);
    rethrow;
  }
}

/// Opens a native app websocket to [path] on [address] authenticated with
/// `Authorization: DPoP <access-token>` and a fresh `DPoP` proof (HTTP/HTTPS
/// `htu` without query), omitting `Origin` and cookies as `docs/app-sign-in.md`
/// requires. Used for `/ws/console-events` and `/ws/sip` (`protocols: ['sip']`).
Future<WebSocket> openAppSocket(
  ServerAddress address,
  String path, {
  required Future<Map<String, String>> Function(String method, String path) authHeaders,
  Map<String, String>? query,
  List<String> protocols = const [],
  HttpClient? client,
  Duration timeout = const Duration(seconds: 15),
}) async {
  final ownsClient = client == null;
  final http = client ?? secureHttpClient();
  try {
    final headers = await authHeaders('GET', path);
    final uri = address.resolve(path, query);
    final key = base64.encode(List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    final request = await http.openUrl('GET', uri).timeout(timeout);
    request.followRedirects = false;
    request.headers
      ..set(HttpHeaders.connectionHeader, 'Upgrade')
      ..set(HttpHeaders.upgradeHeader, 'websocket')
      ..set('Sec-WebSocket-Version', '13')
      ..set('Sec-WebSocket-Key', key);
    if (protocols.isNotEmpty) request.headers.set('Sec-WebSocket-Protocol', protocols.join(', '));
    for (final entry in headers.entries) {
      request.headers.set(entry.key, entry.value);
    }
    final response = await request.close().timeout(timeout);
    if (response.statusCode != HttpStatus.switchingProtocols) {
      await _discardSocket(response, timeout);
      throw SocketRefused(response.statusCode);
    }
    final accept = response.headers.value('Sec-WebSocket-Accept');
    final expected = base64.encode(sha1.convert(utf8.encode('${key}258EAFA5-E914-47DA-95CA-C5AB0DC85B11')).bytes);
    final protocol = response.headers.value('Sec-WebSocket-Protocol');
    final badProtocol = protocols.isEmpty ? protocol != null : (protocol == null || !protocols.contains(protocol));
    if (accept != expected || badProtocol) {
      await _discardSocket(response, timeout);
      throw const WebSocketException('the server answered the handshake wrongly');
    }
    // The websocket made from it owns the socket; the caller closes that.
    // ignore: close_sinks
    final socket = await response.detachSocket().timeout(timeout);
    if (ownsClient) http.close();
    return WebSocket.fromUpgradedSocket(socket, protocol: protocol, serverSide: false)
      ..pingInterval = const Duration(seconds: 30);
  } on Object {
    if (ownsClient) http.close(force: true);
    rethrow;
  }
}

Future<void> _discardSocket(HttpClientResponse response, Duration timeout) async {
  try {
    final socket = await response.detachSocket().timeout(timeout);
    socket.destroy();
  } on Object {
    // Already closed.
  }
}
