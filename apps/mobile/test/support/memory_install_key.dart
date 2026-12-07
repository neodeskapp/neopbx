import 'package:flutter/services.dart';
import 'package:neopbx/core/platform/install_key.dart';

import '../../tool/src/ecdsa_p256.dart';

/// In-memory [InstallKeyStore] backed by real P-256 keys (via pointycastle)
/// for unit and widget tests.
class MemoryInstallKeyStore implements InstallKeyStore {
  MemoryInstallKeyStore({this.deviceLabel = 'NeoPBX on Test Phone', this.lockDir, this.hardwareBacked = false});

  final Map<String, TestP256KeyPair> _keys = {};
  final String deviceLabel;
  final String? lockDir;
  final bool hardwareBacked;
  final List<String> deletedKeyIds = [];
  int signCalls = 0;

  /// Installs a known P-256 key pair under [keyId] (for fixed test vectors).
  void putKey(String keyId, TestP256KeyPair pair) {
    _keys[validateInstallKeyId(keyId)] = pair;
  }

  /// Keys currently stored (for test assertions).
  Set<String> get keyIds => Set.unmodifiable(_keys.keys);

  @override
  Future<InstallPublicKey> ensureKey(String keyId) async {
    final id = validateInstallKeyId(keyId);
    final pair = _keys.putIfAbsent(id, TestP256KeyPair.generate);
    return InstallPublicKey(keyId: id, x: pair.x, y: pair.y, hardwareBacked: hardwareBacked);
  }

  @override
  Future<Uint8List> sign(String keyId, Uint8List message) async {
    final id = validateInstallKeyId(keyId);
    final pair = _keys[id];
    if (pair == null) throw PlatformException(code: 'key_not_found', message: 'install key missing: $id');
    signCalls++;
    return pair.signRaw64(message);
  }

  @override
  Future<void> deleteKey(String keyId) async {
    final id = validateInstallKeyId(keyId);
    deletedKeyIds.add(id);
    _keys.remove(id);
  }

  @override
  Future<bool> hasKey(String keyId) async => _keys.containsKey(validateInstallKeyId(keyId));

  @override
  Future<String> installName() async => sanitizeInstallName(deviceLabel);

  @override
  Future<String?> lockDirectory() async => lockDir;
}
