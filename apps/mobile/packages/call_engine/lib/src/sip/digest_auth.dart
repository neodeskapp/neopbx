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

  /// Parses a `Digest ...` challenge header value.
  static DigestChallenge? tryParse(String headerValue) {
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
      if (eq <= 0) {
        break;
      }
      final key = rest.substring(0, eq).trim().toLowerCase();
      rest = rest.substring(eq + 1).trimLeft();

      String value;
      if (rest.startsWith('"')) {
        final buf = StringBuffer();
        var i = 1;
        while (i < rest.length) {
          if (rest[i] == '\\' && i + 1 < rest.length) {
            buf.write(rest[i + 1]);
            i += 2;
            continue;
          }
          if (rest[i] == '"') {
            i++;
            break;
          }
          buf.write(rest[i]);
          i++;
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
    if (realm == null || nonce == null) {
      return null;
    }

    return DigestChallenge(
      realm: realm,
      nonce: nonce,
      qop: params['qop'],
      opaque: params['opaque'],
      algorithm: (params['algorithm'] ?? 'MD5').toUpperCase(),
      stale: params['stale']?.toLowerCase() == 'true',
    );
  }
}

/// Builds RFC 2617 / RFC 7616 SIP Digest `Authorization` header values.
class DigestAuth {
  DigestAuth({Random? random}) : _random = random ?? Random.secure();

  final Random _random;
  int _nc = 0;

  /// Builds the `Digest ...` header value answering [challenge].
  String buildAuthorization({
    required DigestChallenge challenge,
    required String username,
    required String password,
    required String method,
    required String uri,
    String? cnonceOverride,
    String? ncOverride,
  }) {
    final hash = _selectHash(challenge.algorithm);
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
      'username="$username"',
      'realm="${challenge.realm}"',
      'nonce="${challenge.nonce}"',
      'uri="$uri"',
      'response="$response"',
      'algorithm=${challenge.algorithm}',
    ];
    if (selectedQop != null) {
      parts
        ..add('qop=$selectedQop')
        ..add('nc=$ncHex')
        ..add('cnonce="$cnonce"');
    }
    if (challenge.opaque != null) {
      parts.add('opaque="${challenge.opaque}"');
    }
    return 'Digest ${parts.join(', ')}';
  }

  Hash _selectHash(String algorithm) {
    if (algorithm == 'SHA-256' || algorithm == 'SHA256') {
      return sha256;
    }
    return md5;
  }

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
