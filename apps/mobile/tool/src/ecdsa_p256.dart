// Real P-256 ECDSA (ES256) signing and verification via pointycastle for
// tests and the local fake server. Production builds sign exclusively inside
// the Android Keystore and iOS Keychain / Secure Enclave.
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

final _p256 = ECCurve_secp256r1();

/// A P-256 key pair held in memory for tests.
class TestP256KeyPair {
  TestP256KeyPair._(this.privateKey, this.publicKey, this.x, this.y);

  /// Generates a fresh random P-256 key pair using [Random.secure].
  factory TestP256KeyPair.generate([Random? random]) {
    final r = random ?? Random.secure();
    final seed = Uint8List.fromList(List<int>.generate(32, (_) => r.nextInt(256)));
    final secureRandom = FortunaRandom()..seed(KeyParameter(seed));
    final gen = ECKeyGenerator()..init(ParametersWithRandom(ECKeyGeneratorParameters(_p256), secureRandom));
    final pair = gen.generateKeyPair();
    final priv = pair.privateKey;
    final pub = pair.publicKey;
    return TestP256KeyPair._(
      priv,
      pub,
      bigIntToFixed32(pub.Q!.x!.toBigInteger()!),
      bigIntToFixed32(pub.Q!.y!.toBigInteger()!),
    );
  }

  /// Constructs a key pair from a 32-byte big-endian private scalar [d].
  factory TestP256KeyPair.fromPrivateScalar(Uint8List d) {
    if (d.length != 32) throw ArgumentError('P-256 private scalar must be 32 bytes');
    final scalar = bytesToBigInt(d);
    if (scalar <= BigInt.zero || scalar >= _p256.n) {
      throw ArgumentError('P-256 private scalar out of range');
    }
    final q = _p256.G * scalar;
    final priv = ECPrivateKey(scalar, _p256);
    final pub = ECPublicKey(q, _p256);
    return TestP256KeyPair._(priv, pub, bigIntToFixed32(q!.x!.toBigInteger()!), bigIntToFixed32(q.y!.toBigInteger()!));
  }

  final ECPrivateKey privateKey;
  final ECPublicKey publicKey;
  final Uint8List x;
  final Uint8List y;

  /// Signs [message] with deterministic RFC 6979 SHA-256 + ECDSA P-256 and
  /// returns the 64-byte raw `r || s` signature.
  Uint8List signRaw64(Uint8List message) {
    final signer = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
      ..init(true, PrivateKeyParameter<ECPrivateKey>(privateKey));
    final sig = signer.generateSignature(message) as ECSignature;
    final out = Uint8List(64)
      ..setRange(0, 32, bigIntToFixed32(sig.r))
      ..setRange(32, 64, bigIntToFixed32(sig.s));
    return out;
  }

  /// Signs [message] and returns ASN.1 DER bytes (matching Android/iOS native output).
  Uint8List signDer(Uint8List message) {
    final raw = signRaw64(message);
    return raw64ToDer(raw);
  }
}

/// Verifies a 64-byte raw `r || s` ES256 signature against P-256 coordinates
/// [x] and [y] (each 32 bytes unsigned big-endian).
bool verifyP256Raw64({
  required Uint8List x,
  required Uint8List y,
  required Uint8List message,
  required Uint8List sig64,
}) {
  if (x.length != 32 || y.length != 32 || sig64.length != 64) return false;
  try {
    final q = _p256.curve.createPoint(bytesToBigInt(x), bytesToBigInt(y));
    if (q.isInfinity) return false;
    // Validate point lies on P-256 (y^2 == x^3 + ax + b mod p).
    final onCurve = _p256.curve.decodePoint([0x04, ...x, ...y]);
    if (onCurve == null || onCurve.isInfinity) return false;
    final pub = ECPublicKey(onCurve, _p256);
    final r = bytesToBigInt(sig64.sublist(0, 32));
    final s = bytesToBigInt(sig64.sublist(32, 64));
    if (r <= BigInt.zero || r >= _p256.n || s <= BigInt.zero || s >= _p256.n) return false;
    final verifier = ECDSASigner(SHA256Digest())..init(false, PublicKeyParameter<ECPublicKey>(pub));
    return verifier.verifySignature(message, ECSignature(r, s));
  } on Object {
    return false;
  }
}

/// Encodes a 64-byte raw `r || s` signature into canonical ASN.1 DER.
Uint8List raw64ToDer(Uint8List raw64) {
  if (raw64.length != 64) throw ArgumentError('raw ECDSA signature must be 64 bytes');
  List<int> encodeInt(Uint8List slice) {
    var start = 0;
    while (start < slice.length - 1 && slice[start] == 0) {
      start++;
    }
    final trimmed = slice.sublist(start);
    final needsPad = (trimmed[0] & 0x80) != 0;
    return [0x02, trimmed.length + (needsPad ? 1 : 0), if (needsPad) 0x00, ...trimmed];
  }

  final rDer = encodeInt(raw64.sublist(0, 32));
  final sDer = encodeInt(raw64.sublist(32, 64));
  return Uint8List.fromList([0x30, rDer.length + sDer.length, ...rDer, ...sDer]);
}

Uint8List bigIntToFixed32(BigInt value) {
  if (value.isNegative) throw ArgumentError('negative BigInt');
  final hex = value.toRadixString(16).padLeft(64, '0');
  if (hex.length > 64) throw ArgumentError('BigInt exceeds 32 bytes');
  final out = Uint8List(32);
  for (var i = 0; i < 32; i++) {
    out[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
  }
  return out;
}

BigInt bytesToBigInt(Uint8List bytes) {
  var result = BigInt.zero;
  for (final b in bytes) {
    result = (result << 8) | BigInt.from(b);
  }
  return result;
}
