import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/dpop.dart';
import 'package:neopbx/core/api/server_address.dart';

import '../../../tool/src/dpop_verifier.dart';
import '../../../tool/src/ecdsa_p256.dart';
import '../../../tool/src/paths.dart';
import '../../support/memory_install_key.dart';

Uint8List _hexToBytes(String hex) {
  final out = Uint8List(hex.length ~/ 2);
  for (var i = 0; i < out.length; i++) {
    out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

void main() {
  final vectorFile = File(dpopVectorsPath);
  final vectors = jsonDecode(vectorFile.readAsStringSync()) as Map<String, Object?>;
  final keySpec = vectors['key']! as Map<String, Object?>;
  final fixedClock = DateTime.fromMillisecondsSinceEpoch((vectors['clock_unix']! as int) * 1000, isUtc: true);
  final fixedPair = TestP256KeyPair.fromPrivateScalar(_hexToBytes(keySpec['scalar_hex']! as String));

  test('Dart DpopProofBuilder matches the server test vectors and thumbprint', () async {
    final keyStore = MemoryInstallKeyStore()..putKey('vector-key', fixedPair);
    final builder = DpopProofBuilder(keyStore: keyStore, keyId: 'vector-key', clock: () => fixedClock);

    final pub = await builder.publicKey();
    expect(pub.xBase64Url, keySpec['x']);
    expect(pub.yBase64Url, keySpec['y']);
    expect(pub.thumbprint, keySpec['thumbprint']);

    final verifier = DpopVerifier(clock: () => fixedClock);
    final cases = (vectors['vectors']! as List<Object?>).cast<Map<String, Object?>>();
    expect(cases, isNotEmpty);

    for (final v in cases) {
      final address = ServerAddress.parse(v['address']! as String, allowPlainHttp: true).$1!;
      final method = v['method']! as String;
      final path = v['path']! as String;
      final target = v['target']! as String;
      final token = v['token']! as String;
      final jti = v['jti']! as String;
      final goProof = (v['proof_parts']! as List<Object?>).cast<String>().join('.');
      final wantAth = v['ath']! as String;

      expect(canonicalDpopTarget(address, path), target, reason: v['name']! as String);
      if (token.isNotEmpty) {
        expect(dpopTokenDigest(token), wantAth);
      }

      // Server-generated proof passes Dart verifier.
      final goThumbprint = verifier.verify(jwt: goProof, method: method, target: target, token: token);
      expect(goThumbprint, keySpec['thumbprint'], reason: 'Go proof: ${v['name']}');

      // Dart-generated proof matches committed client_proof_parts (verified by Go appsession.Store.Prove).
      final dartJti = '$jti-dart';
      final dartProof = await builder.build(
        method: method,
        address: address,
        path: path,
        token: token.isEmpty ? null : token,
        jti: dartJti,
      );
      expect(dartProof.length, lessThanOrEqualTo(2048));
      if (Platform.environment['UPDATE_CLIENT_DPOP_VECTORS'] == '1') {
        v['client_proof_parts'] = dartProof.split('.');
      } else {
        final committedClientProof = (v['client_proof_parts']! as List<Object?>).cast<String>().join('.');
        expect(
          committedClientProof,
          dartProof,
          reason: 'deterministic client_proof_parts must match committed vector verified by Go',
        );
      }
      final dartThumbprint = verifier.verify(jwt: dartProof, method: method, target: target, token: token);
      expect(dartThumbprint, keySpec['thumbprint'], reason: 'Dart proof: ${v['name']}');

      // Inspect exact header and claims.
      final parts = dartProof.split('.');
      final header = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[0])))) as Map<String, Object?>;
      final claims = jsonDecode(utf8.decode(base64Url.decode(base64Url.normalize(parts[1])))) as Map<String, Object?>;
      expect(header['typ'], 'dpop+jwt');
      expect(header['alg'], 'ES256');
      final jwk = header['jwk']! as Map<String, Object?>;
      expect(jwk, {'kty': 'EC', 'crv': 'P-256', 'x': keySpec['x'], 'y': keySpec['y']});
      expect(jwk.containsKey('d'), isFalse);
      expect(claims['jti'], dartJti);
      expect(claims['htm'], method);
      expect(claims['htu'], target);
      expect(claims['iat'], vectors['clock_unix']);
      if (token.isEmpty) {
        expect(claims.containsKey('ath'), isFalse);
      } else {
        expect(claims['ath'], wantAth);
      }
    }
    if (Platform.environment['UPDATE_CLIENT_DPOP_VECTORS'] == '1') {
      vectorFile.writeAsStringSync('${const JsonEncoder.withIndent('  ').convert(vectors)}\n');
    }
  });

  test('canonicalDpopTarget matches server appsession.Target for IPv6, case and default ports', () {
    final targets = (vectors['targets']! as List<Object?>).cast<Map<String, Object?>>();
    for (final t in targets) {
      final rawUrl = '${t['scheme']}://${t['host']}';
      final address = ServerAddress.parse(rawUrl, allowPlainHttp: true).$1!;
      expect(canonicalDpopTarget(address, t['path']! as String), t['target']);
    }
  });

  test('verifier rejects wrong method, wrong target, wrong token, clock skew, replay and tampered signature', () async {
    final keyStore = MemoryInstallKeyStore()..putKey('k', fixedPair);
    final builder = DpopProofBuilder(keyStore: keyStore, keyId: 'k', clock: () => fixedClock);
    final address = ServerAddress.parse('https://pbx.example').$1!;
    const target = 'https://pbx.example/api/me';
    const token = 'npa_token_value';

    final proof = await builder.build(method: 'GET', address: address, path: '/api/me?x=1', token: token);
    final verifier = DpopVerifier(clock: () => fixedClock);

    expect(verifier.verify(jwt: proof, method: 'POST', target: target, token: token), isNull);
    expect(verifier.verify(jwt: proof, method: 'GET', target: 'https://other.example/api/me', token: token), isNull);
    expect(verifier.verify(jwt: proof, method: 'GET', target: target, token: 'other_token'), isNull);
    expect(verifier.verify(jwt: proof, method: 'GET', target: target), isNull);

    final skewedPast = DpopVerifier(clock: () => fixedClock.add(const Duration(seconds: 61)));
    expect(skewedPast.verify(jwt: proof, method: 'GET', target: target, token: token), isNull);
    final skewedFuture = DpopVerifier(clock: () => fixedClock.subtract(const Duration(seconds: 61)));
    expect(skewedFuture.verify(jwt: proof, method: 'GET', target: target, token: token), isNull);

    // Tampered signature byte.
    final parts = proof.split('.');
    final tamperedSig = '${parts[2].substring(0, parts[2].length - 1)}${parts[2].endsWith('A') ? 'B' : 'A'}';
    expect(
      verifier.verify(jwt: '${parts[0]}.${parts[1]}.$tamperedSig', method: 'GET', target: target, token: token),
      isNull,
    );

    // First valid verification succeeds; replay fails.
    expect(verifier.verify(jwt: proof, method: 'GET', target: target, token: token), keySpec['thumbprint']);
    expect(verifier.verify(jwt: proof, method: 'GET', target: target, token: token), isNull);
  });
}
