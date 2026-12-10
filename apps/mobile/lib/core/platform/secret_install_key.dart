import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

import '../storage/stores.dart';
import 'desktop_platform.dart';
import 'install_key.dart';

/// [InstallKeyStore] for Linux, which has no key store every computer has:
/// the P-256 key is made in the app and its private part kept in the
/// system's secret service (GNOME Keyring, KWallet) through [SecretStore],
/// readable only by the person's own session. Windows and macOS keep the key
/// in the system (`org.neopbx.app/install_key` in the runners).
class SecretInstallKeyStore implements InstallKeyStore {
  SecretInstallKeyStore(this._secrets, {Random? random, String Function()? hostName, String? lockDirectory})
    : _random = random ?? Random.secure(),
      _readHostName = hostName,
      _lockBase = lockDirectory;

  final SecretStore _secrets;
  final Random _random;
  final String Function()? _readHostName;
  final String? _lockBase;

  static final _curve = ECCurve_secp256r1();

  /// The secret's name for [keyId].
  static String secretName(String keyId) => 'install_key.${validateInstallKeyId(keyId)}';

  Future<ECPrivateKey?> _read(String keyId) async {
    final raw = await _secrets.read(secretName(keyId));
    if (raw == null || raw.isEmpty) return null;
    final d = _toBigInt(base64Url.decode(base64Url.normalize(raw)));
    if (d <= BigInt.zero || d >= _curve.n) {
      throw const FormatException('stored install key is out of range');
    }
    return ECPrivateKey(d, _curve);
  }

  @override
  Future<InstallPublicKey> ensureKey(String keyId) async {
    final id = validateInstallKeyId(keyId);
    var key = await _read(id);
    if (key == null) {
      final seed = Uint8List.fromList(List<int>.generate(32, (_) => _random.nextInt(256)));
      final generator = ECKeyGenerator()
        ..init(ParametersWithRandom(ECKeyGeneratorParameters(_curve), FortunaRandom()..seed(KeyParameter(seed))));
      key = generator.generateKeyPair().privateKey;
      await _secrets.write(secretName(id), base64UrlNoPad(_fixed32(key.d!)));
    }
    final q = (_curve.G * key.d!)!;
    return InstallPublicKey(keyId: id, x: _fixed32(q.x!.toBigInteger()!), y: _fixed32(q.y!.toBigInteger()!));
  }

  @override
  Future<Uint8List> sign(String keyId, Uint8List message) async {
    final key = await _read(validateInstallKeyId(keyId));
    if (key == null) throw StateError('install key missing: $keyId');
    // Deterministic k (RFC 6979): no random number goes into a signature.
    final signer = ECDSASigner(SHA256Digest(), HMac(SHA256Digest(), 64))
      ..init(true, PrivateKeyParameter<ECPrivateKey>(key));
    final sig = signer.generateSignature(message) as ECSignature;
    return Uint8List(64)
      ..setRange(0, 32, _fixed32(sig.r))
      ..setRange(32, 64, _fixed32(sig.s));
  }

  @override
  Future<void> deleteKey(String keyId) => _secrets.delete(secretName(keyId));

  @override
  Future<bool> hasKey(String keyId) async => (await _read(validateInstallKeyId(keyId))) != null;

  @override
  Future<String> installName() async {
    final host = desktopHostName(_readHostName);
    return sanitizeInstallName(host.isEmpty ? 'NeoPBX' : 'NeoPBX on $host');
  }

  @override
  Future<String?> lockDirectory() async {
    final base = _lockBase ?? desktopAppDirectory();
    if (base == null) return null;
    try {
      final dir = Directory('$base${Platform.pathSeparator}locks');
      await dir.create(recursive: true);
      return dir.path;
    } on FileSystemException {
      return null;
    }
  }

  static BigInt _toBigInt(List<int> bytes) {
    var result = BigInt.zero;
    for (final b in bytes) {
      result = (result << 8) | BigInt.from(b);
    }
    return result;
  }

  static Uint8List _fixed32(BigInt value) {
    final out = Uint8List(32);
    var v = value;
    for (var i = 31; i >= 0; i--) {
      out[i] = (v & BigInt.from(0xff)).toInt();
      v = v >> 8;
    }
    if (v != BigInt.zero) throw ArgumentError('value exceeds 32 bytes');
    return out;
  }
}
