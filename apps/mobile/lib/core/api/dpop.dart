import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../platform/install_key.dart';
import 'server_address.dart';

/// App sign-in protocol version sent in `X-NeoPBX-App-Version`.
const appSignInProtocolVersion = 1;

/// Returns the canonical RFC 9449 `htu` URL for [address] and [path], matching
/// the server's `appsession.Target`: lowercase scheme (`https` or `http`, also
/// for WebSocket upgrades), lowercase host (preserving IPv6 brackets), default
/// port omitted (`:443` for https, `:80` for http), and query/fragment stripped.
String canonicalDpopTarget(ServerAddress address, String path) {
  final scheme = address.uri.scheme.toLowerCase();
  final rawHost = address.uri.host.toLowerCase();
  final formattedHost = rawHost.contains(':') && !rawHost.startsWith('[') ? '[$rawHost]' : rawHost;
  final hasNonDefaultPort = address.uri.hasPort && address.uri.port != (scheme == 'https' ? 443 : 80);
  final authority = hasNonDefaultPort ? '$formattedHost:${address.uri.port}' : formattedHost;
  final strippedPath = _stripQueryAndFragment(path);
  final normalizedPath = strippedPath.isEmpty ? '' : (strippedPath.startsWith('/') ? strippedPath : '/$strippedPath');
  return '$scheme://$authority$normalizedPath';
}

String _stripQueryAndFragment(String path) {
  var end = path.length;
  final q = path.indexOf('?');
  if (q >= 0 && q < end) end = q;
  final f = path.indexOf('#');
  if (f >= 0 && f < end) end = f;
  return path.substring(0, end);
}

/// Computes the unpadded base64url SHA-256 digest of [token] for the DPoP
/// `ath` claim (RFC 9449 section 4.2).
String dpopTokenDigest(String token) => base64UrlNoPad(sha256.convert(utf8.encode(token)).bytes);

/// Generates a fresh DPoP `jti` with 128 bits of entropy (22 base64url chars,
/// within the server's 16 to 100 character requirement).
String randomDpopJti([Random? random]) {
  final r = random ?? Random.secure();
  final bytes = Uint8List(16);
  for (var i = 0; i < bytes.length; i++) {
    bytes[i] = r.nextInt(256);
  }
  return base64UrlNoPad(bytes);
}

/// Builds RFC 9449 ES256 DPoP proofs signed by one install key in
/// [InstallKeyStore].
class DpopProofBuilder {
  DpopProofBuilder({
    required this.keyStore,
    required this.keyId,
    DateTime Function()? clock,
    Random? random,
    String Function()? jtiGenerator,
  }) : _clock = clock ?? DateTime.now,
       _jtiGenerator = jtiGenerator ?? (() => randomDpopJti(random));

  final InstallKeyStore keyStore;
  final String keyId;
  final DateTime Function() _clock;
  final String Function() _jtiGenerator;
  InstallPublicKey? _cachedPublicKey;

  /// Ensures the install key exists and returns its public part.
  Future<InstallPublicKey> publicKey() async => _cachedPublicKey ??= await keyStore.ensureKey(keyId);

  /// Clears any cached public key reference (for example after key deletion).
  void clearCache() => _cachedPublicKey = null;

  /// Builds a fresh DPoP JWT for [method] and [path] on [address].
  ///
  /// Pass [token] for authenticated API calls, WebSocket upgrades (access
  /// token) and `/api/app/refresh` (refresh token). Omit [token] on public
  /// sign-in routes (`/api/app/sign-in/*`).
  Future<String> build({
    required String method,
    required ServerAddress address,
    required String path,
    String? token,
    DateTime? now,
    String? jti,
  }) async {
    final pub = await publicKey();
    final issued = (now ?? _clock()).toUtc();
    final proofJti = jti ?? _jtiGenerator();
    if (proofJti.length < 16 || proofJti.length > 100) {
      throw ArgumentError.value(proofJti, 'jti', 'jti must be 16 to 100 characters');
    }

    final header = <String, Object?>{'typ': 'dpop+jwt', 'alg': 'ES256', 'jwk': pub.toJwk()};
    final claims = <String, Object?>{
      'jti': proofJti,
      'htm': method.toUpperCase(),
      'htu': canonicalDpopTarget(address, path),
      'iat': issued.millisecondsSinceEpoch ~/ 1000,
      if (token != null && token.isNotEmpty) 'ath': dpopTokenDigest(token),
    };

    final encodedHeader = base64UrlNoPad(utf8.encode(jsonEncode(header)));
    final encodedClaims = base64UrlNoPad(utf8.encode(jsonEncode(claims)));
    final signingInput = '$encodedHeader.$encodedClaims';
    final sig = await keyStore.sign(keyId, Uint8List.fromList(utf8.encode(signingInput)));
    if (sig.length != 64) {
      throw StateError('expected 64-byte ES256 signature, got ${sig.length}');
    }
    return '$signingInput.${base64UrlNoPad(sig)}';
  }
}
