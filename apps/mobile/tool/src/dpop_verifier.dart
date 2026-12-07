// RFC 9449 DPoP proof verifier for tests and the local fake server, mirroring
// neopbx-server/console/appsession/proof.go.
import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import 'ecdsa_p256.dart';

/// Verifies ES256 DPoP proofs and tracks replayed `jti` values per thumbprint.
class DpopVerifier {
  DpopVerifier({DateTime Function()? clock, this.window = const Duration(seconds: 60)})
    : _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  final Duration window;
  final _seen = <String>{};

  /// Verifies [jwt] against [method], [target], and [token] (empty for public
  /// routes). Returns the RFC 7638 thumbprint on success, or null if invalid.
  String? verify({
    required String? jwt,
    required String method,
    required String target,
    String token = '',
    bool checkReplay = true,
  }) {
    if (jwt == null || jwt.isEmpty || jwt.length > 2048) return null;
    final parts = jwt.split('.');
    if (parts.length != 3) return null;
    final headB64 = parts[0];
    final bodyB64 = parts[1];
    final sigB64 = parts[2];

    final headBytes = _decodeStrictBase64Url(headB64);
    final bodyBytes = _decodeStrictBase64Url(bodyB64);
    final sigBytes = _decodeStrictBase64Url(sigB64);
    if (headBytes == null || bodyBytes == null || sigBytes == null || sigBytes.length != 64) return null;

    final Object? headJson;
    final Object? bodyJson;
    try {
      headJson = jsonDecode(utf8.decode(headBytes));
      bodyJson = jsonDecode(utf8.decode(bodyBytes));
    } on Object {
      return null;
    }
    if (headJson is! Map<String, Object?> || bodyJson is! Map<String, Object?>) return null;

    if (headJson['typ'] != 'dpop+jwt' || headJson['alg'] != 'ES256') return null;
    final jwk = headJson['jwk'];
    if (jwk is! Map<String, Object?>) return null;
    if (jwk['kty'] != 'EC' || jwk['crv'] != 'P-256' || (jwk['d'] != null && jwk['d'] != '')) return null;
    final xStr = jwk['x'];
    final yStr = jwk['y'];
    if (xStr is! String || yStr is! String) return null;
    final xBytes = _decodeStrictBase64Url(xStr);
    final yBytes = _decodeStrictBase64Url(yStr);
    if (xBytes == null || yBytes == null || xBytes.length != 32 || yBytes.length != 32) return null;

    final signingInput = Uint8List.fromList(utf8.encode('$headB64.$bodyB64'));
    if (!verifyP256Raw64(x: xBytes, y: yBytes, message: signingInput, sig64: sigBytes)) return null;

    final jti = bodyJson['jti'];
    final htm = bodyJson['htm'];
    final htu = bodyJson['htu'];
    final iat = bodyJson['iat'];
    final ath = bodyJson['ath'];
    if (jti is! String || jti.length < 16 || jti.length > 100) return null;
    if (htm != method || htu != target) return null;
    if (iat is! int) return null;

    final nowSec = _clock().toUtc().millisecondsSinceEpoch ~/ 1000;
    final windowSec = window.inSeconds;
    if (iat < nowSec - windowSec || iat > nowSec + windowSec) return null;

    final wantAth = token.isEmpty ? '' : _digest(token);
    final gotAth = ath is String ? ath : '';
    if (ath != null && ath is! String) return null;
    if (!_constantTimeEqual(gotAth, wantAth)) return null;

    final thumbprint = _digest('{"crv":"P-256","kty":"EC","x":"$xStr","y":"$yStr"}');
    if (checkReplay) {
      final replayKey = _digest('$thumbprint:$jti');
      if (!_seen.add(replayKey)) return null;
    }
    return thumbprint;
  }

  void clearReplayCache() => _seen.clear();

  static String _digest(String value) => base64Url.encode(sha256.convert(utf8.encode(value)).bytes).replaceAll('=', '');

  static Uint8List? _decodeStrictBase64Url(String input) {
    if (input.isEmpty || input.contains('=')) return null;
    try {
      final normalized = base64Url.normalize(input);
      final bytes = base64Url.decode(normalized);
      if (base64Url.encode(bytes).replaceAll('=', '') != input) return null;
      return Uint8List.fromList(bytes);
    } on Object {
      return null;
    }
  }

  static bool _constantTimeEqual(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
