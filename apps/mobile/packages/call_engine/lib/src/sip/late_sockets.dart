import 'dart:async';

/// The WebSocket handshakes a call engine left behind: one it stopped
/// waiting for (stuck, or its client was stopped). When such a handshake
/// still opens, the server keeps the device's newest socket and closes the
/// engine's current one as replaced (4000), which is not another app taking
/// the device over (#1295). An engine's clients share one record, so a new
/// client knows what an earlier one left.
class LateSockets {
  LateSockets({this.settleWindow = const Duration(seconds: 5)});

  /// How long a left handshake still counts after it opened or failed: the
  /// server's 4000 for the current socket may arrive just after.
  final Duration settleWindow;

  int _count = 0;

  /// Whether a left handshake is open or settled within [settleWindow].
  bool get any => _count > 0;

  void _left() => _count++;

  void _settled() {
    Timer(settleWindow, () {
      if (_count > 0) _count--;
    });
  }
}

/// One handshake of a SIP client.
class LateSocketAttempt {
  bool _left = false;
  bool _settled = false;

  /// The client no longer waits for this handshake.
  void leave(LateSockets late) {
    if (_left || _settled) return;
    _left = true;
    late._left();
  }

  /// The handshake opened or failed.
  void settle(LateSockets late) {
    if (_settled) return;
    _settled = true;
    if (_left) late._settled();
  }
}
