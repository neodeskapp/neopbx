import 'dart:io';

import '../api/api_caller.dart';
import '../api/cookie_jar.dart';
import '../api/generated/neopbx_api.g.dart';
import '../api/http_api_caller.dart';
import '../api/server_address.dart';
import '../events/live_events.dart';
import '../net/websocket.dart';

/// Everything the app says to one phone system: the API with the session's
/// cookies, and the live event socket.
class ServerConnection {
  ServerConnection({
    required this.address,
    required this.cookies,
    required this.caller,
    required this.openLive,
    this.onClose,
  }) : api = NeoPbxApi(caller);

  final ServerAddress address;
  final CookieJar cookies;
  final ApiCaller caller;
  final NeoPbxApi api;
  final void Function({bool force})? onClose;

  /// Opens `/ws/console-events` with this connection's session.
  final LiveSocketOpener openLive;

  /// A live event socket of this connection; the caller starts and stops it.
  LiveEventSocket liveEvents() => LiveEventSocket(openLive);

  /// Reads a new CSRF token (the session changed).
  Future<void> refreshSession() async {
    final c = caller;
    if (c is HttpApiCaller) {
      c.resetCsrf();
      await c.refreshCsrf();
    }
  }

  /// Closes the connection's HTTP client and forgets any cached CSRF token.
  void close({bool force = false}) {
    final c = caller;
    if (c is HttpApiCaller) c.resetCsrf();
    onClose?.call(force: force);
  }
}

/// Makes [ServerConnection]s. The app uses [HttpConnectionFactory]; tests
/// give their own, such as one aimed at the fake server.
abstract interface class ConnectionFactory {
  ServerConnection connect(
    ServerAddress address,
    CookieJar cookies, {
    void Function()? onCookiesChanged,
    void Function(ApiException error)? onSignedOut,
  });
}

/// [ConnectionFactory] over HTTPS (or plain http to the test stack in a
/// development build).
class HttpConnectionFactory implements ConnectionFactory {
  HttpConnectionFactory({this.language, HttpClient Function()? client}) : _client = client ?? secureHttpClient;

  /// The person's language for the server's sentences.
  String? language;
  final HttpClient Function() _client;

  @override
  ServerConnection connect(
    ServerAddress address,
    CookieJar cookies, {
    void Function()? onCookiesChanged,
    void Function(ApiException error)? onSignedOut,
  }) {
    final http = _client();
    return ServerConnection(
      address: address,
      cookies: cookies,
      caller: HttpApiCaller(
        address: address,
        cookies: cookies,
        client: http,
        language: language,
        onCookiesChanged: onCookiesChanged,
        onSignedOut: onSignedOut,
      ),
      openLive: () => openServerSocket(address, '/ws/console-events', cookies: cookies, client: http),
      onClose: http.close,
    );
  }
}
