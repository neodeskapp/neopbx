import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';

/// Parsed SIP Digest authentication challenge (`WWW-Authenticate` or `Proxy-Authenticate`).
@immutable
class DigestChallenge {
  const DigestChallenge({
    required this.realm,
    required this.nonce,
    this.qop,
    this.opaque,
    this.algorithm = 'MD5',
    this.stale = false,
  });

  final String realm;
  final String nonce;
  final String? qop;
  final String? opaque;
  final String algorithm;
  final bool stale;

  /// Canonical RFC 7616 algorithm token (`MD5` or `SHA-256`), or null if unsupported.
  String? get canonicalAlgorithm {
    final upper = algorithm.trim().toUpperCase();
    if (upper == 'MD5') {
      return 'MD5';
    }
    if (upper == 'SHA-256' || upper == 'SHA256') {
      return 'SHA-256';
    }
    return null;
  }

  /// True when this challenge uses a supported hash (`MD5` or `SHA-256`) and a
  /// supported `qop` (absent, or offering `auth`).
  bool get isSupported {
    if (canonicalAlgorithm == null) {
      return false;
    }
    if (qop == null || qop!.trim().isEmpty) {
      return true;
    }
    return qop!
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .contains('auth');
  }

  /// Parses a `Digest ...` challenge header value.
  static DigestChallenge? tryParse(String headerValue) {
    if (headerValue.contains('\x00')) {
      return null;
    }
    final trimmed = headerValue.trim();
    if (!trimmed.toLowerCase().startsWith('digest ')) {
      return null;
    }
    var rest = trimmed.substring('digest '.length).trim();
    final params = <String, String>{};

    while (rest.isNotEmpty) {
      rest = rest.replaceFirst(RegExp(r'^[\s,]+'), '');
      if (rest.isEmpty) {
        break;
      }
      final eq = rest.indexOf('=');
      final commaBeforeEq = rest.indexOf(',');
      if (eq <= 0 || (commaBeforeEq >= 0 && commaBeforeEq < eq)) {
        if (commaBeforeEq >= 0) {
          rest = rest.substring(commaBeforeEq + 1);
          continue;
        }
        break;
      }
      final key = rest.substring(0, eq).trim().toLowerCase();
      rest = rest.substring(eq + 1).trimLeft();

      String value;
      if (rest.startsWith('"')) {
        final buf = StringBuffer();
        var i = 1;
        var closed = false;
        while (i < rest.length) {
          if (rest[i] == '\\' && i + 1 < rest.length) {
            buf.write(rest[i + 1]);
            i += 2;
            continue;
          }
          if (rest[i] == '"') {
            closed = true;
            i++;
            break;
          }
          buf.write(rest[i]);
          i++;
        }
        if (!closed) {
          return null;
        }
        value = buf.toString();
        rest = rest.substring(i);
      } else {
        final comma = rest.indexOf(',');
        if (comma >= 0) {
          value = rest.substring(0, comma).trim();
          rest = rest.substring(comma + 1);
        } else {
          value = rest.trim();
          rest = '';
        }
      }
      params[key] = value;
    }

    final realm = params['realm'];
    final nonce = params['nonce'];
    if (realm == null || nonce == null || nonce.isEmpty) {
      return null;
    }

    return DigestChallenge(
      realm: realm,
      nonce: nonce,
      qop: params['qop'],
      opaque: params['opaque'],
      algorithm: (params['algorithm'] ?? 'MD5').trim().toUpperCase(),
      stale: params['stale']?.toLowerCase() == 'true',
    );
  }
}

/// Builds RFC 2617 / RFC 7616 SIP Digest `Authorization` header values.
class DigestAuth {
  DigestAuth({Random? random}) : _random = random ?? Random.secure();

  final Random _random;
  int _nc = 0;
  String? _lastNonce;

  /// Builds the `Digest ...` header value answering [challenge], or returns
  /// null when [challenge] requests an unsupported algorithm or `qop`.
  String? tryBuildAuthorization({
    required DigestChallenge challenge,
    required String username,
    required String password,
    required String method,
    required String uri,
    String? cnonceOverride,
    String? ncOverride,
  }) {
    final canonicalAlgorithm = challenge.canonicalAlgorithm;
    if (canonicalAlgorithm == null || !challenge.isSupported) {
      return null;
    }
    final hash = canonicalAlgorithm == 'SHA-256' ? sha256 : md5;
    final ha1 = _hexHash(hash, '$username:${challenge.realm}:$password');
    final ha2 = _hexHash(hash, '$method:$uri');

    final selectedQop = _selectQop(challenge.qop);
    String response;
    String? ncHex;
    String? cnonce;

    if (selectedQop != null) {
      if (ncOverride != null) {
        ncHex = ncOverride;
      } else {
        if (_lastNonce != challenge.nonce) {
          _lastNonce = challenge.nonce;
          _nc = 0;
        }
        _nc++;
        ncHex = _nc.toRadixString(16).padLeft(8, '0');
      }
      cnonce = cnonceOverride ?? _randomHex(16);
      response = _hexHash(
        hash,
        '$ha1:${challenge.nonce}:$ncHex:$cnonce:$selectedQop:$ha2',
      );
    } else {
      response = _hexHash(hash, '$ha1:${challenge.nonce}:$ha2');
    }

    final parts = <String>[
      'username="${_escapeQuoted(username)}"',
      'realm="${_escapeQuoted(challenge.realm)}"',
      'nonce="${_escapeQuoted(challenge.nonce)}"',
      'uri="${_escapeQuoted(uri)}"',
      'response="$response"',
      'algorithm=$canonicalAlgorithm',
    ];
    if (selectedQop != null) {
      parts
        ..add('qop=$selectedQop')
        ..add('nc=$ncHex')
        ..add('cnonce="${_escapeQuoted(cnonce!)}"');
    }
    if (challenge.opaque != null) {
      parts.add('opaque="${_escapeQuoted(challenge.opaque!)}"');
    }
    return 'Digest ${parts.join(', ')}';
  }

  /// Builds the `Digest ...` header value answering [challenge].
  ///
  /// Throws [ArgumentError] if [challenge] uses an unsupported algorithm or `qop`.
  String buildAuthorization({
    required DigestChallenge challenge,
    required String username,
    required String password,
    required String method,
    required String uri,
    String? cnonceOverride,
    String? ncOverride,
  }) {
    final built = tryBuildAuthorization(
      challenge: challenge,
      username: username,
      password: password,
      method: method,
      uri: uri,
      cnonceOverride: cnonceOverride,
      ncOverride: ncOverride,
    );
    if (built == null) {
      throw ArgumentError.value(
        challenge.algorithm,
        'challenge',
        'Unsupported Digest algorithm or qop',
      );
    }
    return built;
  }

  static String _escapeQuoted(String value) => value
      .replaceAll('\r', '')
      .replaceAll('\n', '')
      .replaceAll('\x00', '')
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"');

  String _hexHash(Hash hash, String input) =>
      hash.convert(utf8.encode(input)).toString();

  String? _selectQop(String? rawQop) {
    if (rawQop == null || rawQop.trim().isEmpty) {
      return null;
    }
    final options = rawQop
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();
    if (options.contains('auth')) {
      return 'auth';
    }
    return null;
  }

  String _randomHex(int bytes) {
    final buf = StringBuffer();
    for (var i = 0; i < bytes; i++) {
      buf.write(_random.nextInt(256).toRadixString(16).padLeft(2, '0'));
    }
    return buf.toString();
  }
}
