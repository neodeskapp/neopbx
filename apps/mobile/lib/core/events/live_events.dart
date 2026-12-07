import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import '../net/websocket.dart';

/// One message of the live event socket (docs/live-events.md): `type`,
/// `at`, and one member named after what it is about.
class LiveMessage {
  const LiveMessage(this.type, this.at, this.raw);

  /// The frame that says messages were left out: load the state again.
  static const resync = 'resync';

  /// "call.answered", "extension.presence", ..., or [resync].
  final String type;
  final DateTime? at;
  final Map<String, Object?> raw;

  /// The member with the thing the message is about ("call", "extension").
  Map<String, Object?>? member(String name) =>
      raw[name] is Map<String, Object?> ? raw[name]! as Map<String, Object?> : null;

  @override
  String toString() => 'LiveMessage($type)';
}

/// Where the socket is.
enum LiveStatus {
  /// Not started, or stopped.
  stopped,
  connecting,
  open,

  /// Lost; the next try is in [LiveConnection.retryIn].
  waiting,

  /// The session ended (401, or close 1008): sign in again. No more tries.
  signedOut,

  /// Refused for good (403: the allow list or the origin). No more tries.
  refused,
}

/// The socket's state, for the connection line on screen.
class LiveConnection {
  const LiveConnection(this.status, {this.retryIn, this.attempt = 0});

  final LiveStatus status;
  final Duration? retryIn;

  /// Failed tries in a row.
  final int attempt;
}

/// Opens the socket. The real one is [openServerSocket] on
/// `/ws/console-events`; tests open their own.
typedef LiveSocketOpener = Future<WebSocket> Function();

/// The pause before try [attempt] (1, 2, ...): 1, 2, 4, 8, 16, then 30 s,
/// each 20 % shorter or longer at random so phones do not come back at once.
Duration liveBackoff(int attempt, {Random? random}) {
  final base = min(30, pow(2, max(0, attempt - 1)).toInt());
  final jitter = 0.8 + (random ?? Random()).nextDouble() * 0.4;
  return Duration(milliseconds: (base * 1000 * jitter).round());
}

/// The live event socket of one phone system: opens it, splits batches,
/// passes resync on, and reconnects with a growing pause until the session
/// ends or [stop] is called.
class LiveEventSocket {
  LiveEventSocket(this._open, {Duration Function(int attempt)? backoff, this._onSessionRejected})
    : _backoff = backoff ?? liveBackoff;

  final LiveSocketOpener _open;
  final Duration Function(int attempt) _backoff;
  final Future<bool> Function()? _onSessionRejected;
  final _messages = StreamController<LiveMessage>.broadcast();
  final _states = StreamController<LiveConnection>.broadcast();
  WebSocket? _socket;
  StreamSubscription<Object?>? _subscription;
  Timer? _retry;
  bool _running = false;
  int _attempt = 0;
  LiveConnection _state = const LiveConnection(LiveStatus.stopped);

  /// Every message, a batch's one by one in their order.
  Stream<LiveMessage> get messages => _messages.stream;

  /// Every change of [state].
  Stream<LiveConnection> get states => _states.stream;

  LiveConnection get state => _state;

  void _set(LiveConnection state) {
    _state = state;
    if (!_states.isClosed) _states.add(state);
  }

  /// Opens the socket and keeps it open.
  void start() {
    if (_running) return;
    _running = true;
    _attempt = 0;
    unawaited(_connect());
  }

  /// Tries again now, such as when the phone's network came back.
  void reconnectNow() {
    if (!_running || _state.status == LiveStatus.open || _state.status == LiveStatus.connecting) return;
    _retry?.cancel();
    unawaited(_connect());
  }

  Future<void> _connect() async {
    if (!_running) return;
    _set(LiveConnection(LiveStatus.connecting, attempt: _attempt));
    try {
      final socket = await _open();
      if (!_running) {
        await socket.close();
        return;
      }
      _socket = socket;
      _attempt = 0;
      _set(const LiveConnection(LiveStatus.open));
      _subscription = socket.listen(
        _frame,
        onDone: () => _lost(socket.closeCode),
        onError: (Object _) => _lost(null),
        cancelOnError: true,
      );
    } on SocketRefused catch (e) {
      if (e.status == 401) {
        await _handleSessionRejected();
        return;
      }
      if (e.status == 403) return _end(LiveStatus.refused);
      _scheduleRetry();
    } on Object {
      _scheduleRetry();
    }
  }

  Future<void> _handleSessionRejected() async {
    final recover = _onSessionRejected;
    if (recover == null) {
      _end(LiveStatus.signedOut);
      return;
    }
    try {
      final recovered = await recover();
      if (!_running) return;
      if (recovered) {
        _attempt = 0;
        unawaited(_connect());
      } else {
        _end(LiveStatus.signedOut);
      }
    } on Object {
      // Transient failure (network offline or app lock active): keep retrying.
      _scheduleRetry();
    }
  }

  void _frame(Object? data) {
    if (data is! String) return;
    final Object? decoded;
    try {
      decoded = jsonDecode(data);
    } on FormatException {
      return;
    }
    if (decoded is! Map<String, Object?>) return;
    final type = decoded['type'];
    if (type == 'batch' && decoded['events'] is List) {
      for (final event in decoded['events']! as List<Object?>) {
        if (event is Map<String, Object?>) _emit(event);
      }
    } else if (type is String) {
      _emit(decoded);
    }
  }

  void _emit(Map<String, Object?> message) {
    final type = message['type'];
    if (type is! String) return;
    final at = message['at'] is String ? DateTime.tryParse(message['at']! as String) : null;
    if (!_messages.isClosed) _messages.add(LiveMessage(type, at, message));
  }

  void _lost(int? closeCode) {
    _socket = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    if (!_running) return;
    // 1008 "session ended": either the access token expired or the session
    // was revoked. Let app sessions refresh before declaring signed out.
    if (closeCode == 1008) {
      unawaited(_handleSessionRejected());
      return;
    }
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (!_running) return;
    _attempt++;
    final wait = _backoff(_attempt);
    _set(LiveConnection(LiveStatus.waiting, retryIn: wait, attempt: _attempt));
    _retry?.cancel();
    _retry = Timer(wait, () => unawaited(_connect()));
  }

  void _end(LiveStatus status) {
    _running = false;
    _retry?.cancel();
    _set(LiveConnection(status));
  }

  /// Closes the socket and stops trying.
  Future<void> stop() async {
    _running = false;
    _retry?.cancel();
    await _subscription?.cancel();
    _subscription = null;
    await _socket?.close(WebSocketStatus.normalClosure);
    _socket = null;
    _set(const LiveConnection(LiveStatus.stopped));
  }

  /// Stops and closes the streams.
  Future<void> dispose() async {
    await stop();
    await _messages.close();
    await _states.close();
  }
}
