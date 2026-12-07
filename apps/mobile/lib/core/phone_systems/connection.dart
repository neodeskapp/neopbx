import 'dart:async';
import 'dart:io';
import 'dart:math';

import '../api/api_caller.dart';
import '../api/cookie_jar.dart';
import '../api/generated/neopbx_api.g.dart';
import '../api/http_api_caller.dart';
import '../api/server_address.dart';
import '../events/live_events.dart';
import '../net/websocket.dart';

/// A reference-counted lease on a [ServerConnection]'s shared [LiveEventSocket].
///
/// Releasing the last active lease stops the socket without closing its streams;
/// [ServerConnection.close] disposes the socket permanently.
class LiveEventLease {
  LiveEventLease._(this.socket, Future<void> Function() onRelease) : _onRelease = onRelease;

  final LiveEventSocket socket;
  final Future<void> Function() _onRelease;
  bool _released = false;

  Future<void> release() async {
    if (_released) return;
    _released = true;
    await _onRelease();
  }
}

/// Everything the app says to one phone system: the API with the session's
/// cookies, and one shared live event socket.
class ServerConnection {
  ServerConnection({
    required this.address,
    required this.cookies,
    required this.caller,
    required this.openLive,
    this.onClose,
    this.onSignedOut,
    this.liveBackoff,
    this.liveReplacedBackoff,
  }) : api = NeoPbxApi(caller);

  final ServerAddress address;
  final CookieJar cookies;
  final ApiCaller caller;
  final NeoPbxApi api;
  final void Function({bool force})? onClose;
  final void Function(ApiException error)? onSignedOut;
  final Duration Function(int attempt)? liveBackoff;
  final Duration Function(int attempt)? liveReplacedBackoff;

  /// Opens `/ws/console-events` with this connection's session.
  final LiveSocketOpener openLive;

  LiveEventSocket? _liveSocket;
  StreamSubscription<LiveConnection>? _liveStateSub;
  int _liveConsumers = 0;
  bool _closed = false;

  /// The shared `/ws/console-events` socket of this connection, created on
  /// demand and disposed in [close]. Never call [LiveEventSocket.dispose] on it
  /// directly; use [acquireLiveEvents] to tie a feature's lifetime to it.
  LiveEventSocket liveEvents() {
    final existing = _liveSocket;
    if (existing != null) return existing;
    final socket = LiveEventSocket(openLive, backoff: liveBackoff, replacedBackoff: liveReplacedBackoff);
    if (!_closed) {
      _liveStateSub = socket.states.listen((conn) {
        if (conn.status == LiveStatus.signedOut) {
          onSignedOut?.call(const ApiException(ApiFailure.refused, status: 401, code: 'session_ended'));
        }
      });
      _liveSocket = socket;
    } else {
      unawaited(socket.dispose());
    }
    return socket;
  }

  /// Starts the shared live event socket on demand and keeps it running while
  /// at least one lease is active.
  LiveEventLease acquireLiveEvents() {
    final socket = liveEvents();
    _liveConsumers++;
    final terminal = socket.state.status == LiveStatus.signedOut || socket.state.status == LiveStatus.refused;
    if (!_closed && !terminal) {
      socket.start();
    }
    return LiveEventLease._(socket, () async {
      _liveConsumers = max(0, _liveConsumers - 1);
      if (_liveConsumers == 0 && !_closed && identical(_liveSocket, socket)) {
        final ended = socket.state.status == LiveStatus.signedOut || socket.state.status == LiveStatus.refused;
        if (!ended) {
          await socket.stop();
        }
      }
    });
  }

  /// Reads a new CSRF token (the session changed).
  Future<void> refreshSession() async {
    final c = caller;
    if (c is HttpApiCaller) {
      c.resetCsrf();
      await c.refreshCsrf();
    }
  }

  /// Closes the connection's HTTP client, disposes the shared live event
  /// socket, and forgets any cached CSRF token.
  void close({bool force = false}) {
    _closed = true;
    _liveConsumers = 0;
    unawaited(_liveStateSub?.cancel());
    _liveStateSub = null;
    final live = _liveSocket;
    _liveSocket = null;
    if (live != null) {
      unawaited(live.dispose());
    }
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
  HttpConnectionFactory({this.language, HttpClient Function()? client, this.liveBackoff, this.liveReplacedBackoff})
    : _client = client ?? secureHttpClient;

  /// The person's language for the server's sentences.
  String? language;
  final HttpClient Function() _client;
  final Duration Function(int attempt)? liveBackoff;
  final Duration Function(int attempt)? liveReplacedBackoff;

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
      onSignedOut: onSignedOut,
      liveBackoff: liveBackoff,
      liveReplacedBackoff: liveReplacedBackoff,
    );
  }
}
