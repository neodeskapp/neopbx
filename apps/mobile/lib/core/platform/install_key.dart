import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

final _validKeyId = RegExp(r'^[A-Za-z0-9._-]{1,128}$');

/// Validates a per-phone-system install key identifier before passing it to
/// the native Keychain or Android Keystore.
String validateInstallKeyId(String keyId) {
  if (!_validKeyId.hasMatch(keyId)) {
    throw ArgumentError.value(keyId, 'keyId', 'install key id must match [A-Za-z0-9._-]{1,128}');
  }
  return keyId;
}

/// Cleans a device label to satisfy the server's `appsession.CleanName` rule:
/// at most 64 Unicode runes, no control characters, and no SIP-unsafe
/// punctuation (`" < > \ ;`). Falls back to `NeoPBX` when empty.
String sanitizeInstallName(String raw) {
  final buffer = StringBuffer();
  for (final rune in raw.runes) {
    if (rune < 0x20 || (rune >= 0x7F && rune <= 0x9F)) continue;
    if (rune == 0x22 || rune == 0x3C || rune == 0x3E || rune == 0x5C || rune == 0x3B) continue;
    buffer.writeCharCode(rune);
  }
  final cleaned = buffer.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  if (cleaned.isEmpty) return 'NeoPBX';
  final runes = cleaned.runes.toList();
  if (runes.length <= 64) return cleaned;
  return String.fromCharCodes(runes.take(64)).trimRight();
}

/// Encodes [bytes] as unpadded base64url (RFC 4648 section 5).
String base64UrlNoPad(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');

/// Converts an ASN.1 DER ECDSA P-256 signature (`SEQUENCE { INTEGER r,
/// INTEGER s }`) returned by Android KeyStore or iOS Security into the 64-byte
/// raw `r || s` representation required by JWS ES256 (RFC 7515 / RFC 9449).
Uint8List ecdsaDerToRaw64(Uint8List der) {
  if (der.length < 8 || der[0] != 0x30) {
    throw const FormatException('invalid ECDSA DER signature: missing SEQUENCE');
  }
  var offset = 1;
  final seqLenByte = der[offset++];
  final int seqLen;
  if (seqLenByte < 0x80) {
    seqLen = seqLenByte;
  } else if (seqLenByte == 0x81) {
    if (offset >= der.length) throw const FormatException('truncated DER length');
    seqLen = der[offset++];
    if (seqLen < 0x80) throw const FormatException('non-canonical DER length');
  } else {
    throw const FormatException('unsupported DER sequence length');
  }
  if (offset + seqLen != der.length) {
    throw const FormatException('ECDSA DER sequence length mismatch');
  }

  (Uint8List, int) readInteger(int pos) {
    if (pos + 2 > der.length || der[pos] != 0x02) {
      throw const FormatException('invalid ECDSA DER signature: missing INTEGER');
    }
    final len = der[pos + 1];
    final start = pos + 2;
    final end = start + len;
    if (len == 0 || len >= 0x80 || end > der.length) {
      throw const FormatException('invalid ECDSA DER integer length');
    }
    // Reject negative DER integers (high bit set without leading 0x00) and
    // non-canonical leading zero bytes.
    if ((der[start] & 0x80) != 0) {
      throw const FormatException('negative ECDSA DER integer');
    }
    if (len > 1 && der[start] == 0x00 && (der[start + 1] & 0x80) == 0) {
      throw const FormatException('non-canonical ECDSA DER integer');
    }
    var valueStart = start;
    var valueLen = len;
    if (valueLen == 33 && der[valueStart] == 0x00) {
      valueStart++;
      valueLen--;
    }
    if (valueLen > 32) {
      throw const FormatException('ECDSA DER integer exceeds 32 bytes');
    }
    final out = Uint8List(32);
    out.setRange(32 - valueLen, 32, der, valueStart);
    var nonZero = false;
    for (final b in out) {
      if (b != 0) {
        nonZero = true;
        break;
      }
    }
    if (!nonZero) throw const FormatException('zero ECDSA DER integer');
    return (out, end);
  }

  final (r, afterR) = readInteger(offset);
  final (s, afterS) = readInteger(afterR);
  if (afterS != der.length) {
    throw const FormatException('trailing bytes after ECDSA DER signature');
  }
  final raw = Uint8List(64)
    ..setRange(0, 32, r)
    ..setRange(32, 64, s);
  return raw;
}

/// Public part of one P-256 install key kept in the platform key store.
@immutable
class InstallPublicKey {
  InstallPublicKey({required this.keyId, required Uint8List x, required Uint8List y, this.hardwareBacked = false})
    : x = Uint8List.fromList(x),
      y = Uint8List.fromList(y) {
    validateInstallKeyId(keyId);
    if (this.x.length != 32 || this.y.length != 32) {
      throw ArgumentError('P-256 public key coordinates must each be 32 bytes');
    }
  }

  final String keyId;

  /// 32-byte unsigned big-endian X coordinate on P-256.
  final Uint8List x;

  /// 32-byte unsigned big-endian Y coordinate on P-256.
  final Uint8List y;

  /// True when the OS generated the key in Secure Enclave, StrongBox or TEE.
  final bool hardwareBacked;

  String get xBase64Url => base64UrlNoPad(x);
  String get yBase64Url => base64UrlNoPad(y);

  /// Public P-256 JWK for the DPoP JWT header (never includes `d`).
  Map<String, String> toJwk() => {'kty': 'EC', 'crv': 'P-256', 'x': xBase64Url, 'y': yBase64Url};

  /// RFC 7638 JWK thumbprint (base64url SHA-256 of canonical members).
  String get thumbprint {
    final canonical = '{"crv":"P-256","kty":"EC","x":"$xBase64Url","y":"$yBase64Url"}';
    return base64UrlNoPad(sha256.convert(utf8.encode(canonical)).bytes);
  }

  @override
  bool operator ==(Object other) =>
      other is InstallPublicKey &&
      other.keyId == keyId &&
      other.xBase64Url == xBase64Url &&
      other.yBase64Url == yBase64Url;

  @override
  int get hashCode => Object.hash(keyId, xBase64Url, yBase64Url);

  @override
  String toString() => 'InstallPublicKey(keyId: $keyId, thumbprint: $thumbprint, hardwareBacked: $hardwareBacked)';
}

/// Non-exportable P-256 install keys in the iOS Keychain / Secure Enclave or
/// Android Keystore, one per install and phone system.
abstract interface class InstallKeyStore {
  /// Returns the public key for [keyId], creating a new non-exportable P-256
  /// key on first use.
  Future<InstallPublicKey> ensureKey(String keyId);

  /// Signs [message] with SHA-256 + ECDSA P-256 and returns the 64-byte raw
  /// `r || s` signature.
  Future<Uint8List> sign(String keyId, Uint8List message);

  /// Deletes the key for [keyId] if it exists.
  Future<void> deleteKey(String keyId);

  /// Reports whether a key exists for [keyId].
  Future<bool> hasKey(String keyId);

  /// Returns a cleaned default install label for this device.
  Future<String> installName();

  /// Returns an app-private directory excluded from backups for cross-isolate
  /// refresh lock files, or null if unavailable.
  Future<String?> lockDirectory();
}

/// [InstallKeyStore] backed by the platform channel `org.neopbx.app/install_key`
/// (`InstallKey.kt` on Android, `InstallKeyPlugin` in `AppDelegate.swift` on iOS).
class PlatformInstallKeyStore implements InstallKeyStore {
  const PlatformInstallKeyStore([MethodChannel? channel]) : _channel = channel ?? defaultChannel;

  static const defaultChannel = MethodChannel('org.neopbx.app/install_key');
  final MethodChannel _channel;

  @override
  Future<InstallPublicKey> ensureKey(String keyId) async {
    final id = validateInstallKeyId(keyId);
    final raw = await _channel.invokeMapMethod<String, Object?>('ensureKey', {'keyId': id});
    if (raw == null) {
      throw PlatformException(code: 'key_error', message: 'platform returned no public key');
    }
    final x = raw['x'];
    final y = raw['y'];
    if (x is! Uint8List || y is! Uint8List || x.length != 32 || y.length != 32) {
      throw PlatformException(code: 'key_error', message: 'platform returned invalid P-256 coordinates');
    }
    return InstallPublicKey(keyId: id, x: x, y: y, hardwareBacked: raw['hardwareBacked'] == true);
  }

  @override
  Future<Uint8List> sign(String keyId, Uint8List message) async {
    final id = validateInstallKeyId(keyId);
    final der = await _channel.invokeMethod<Uint8List>('sign', {'keyId': id, 'message': message});
    if (der == null) {
      throw PlatformException(code: 'sign_failed', message: 'platform returned no signature');
    }
    return ecdsaDerToRaw64(der);
  }

  @override
  Future<void> deleteKey(String keyId) async {
    final id = validateInstallKeyId(keyId);
    await _channel.invokeMethod<void>('deleteKey', {'keyId': id});
  }

  @override
  Future<bool> hasKey(String keyId) async {
    final id = validateInstallKeyId(keyId);
    return await _channel.invokeMethod<bool>('hasKey', {'keyId': id}) ?? false;
  }

  @override
  Future<String> installName() async {
    try {
      final raw = await _channel.invokeMethod<String>('installName');
      return sanitizeInstallName(raw ?? '');
    } on MissingPluginException {
      return 'NeoPBX';
    } on PlatformException {
      return 'NeoPBX';
    }
  }

  @override
  Future<String?> lockDirectory() async {
    try {
      final path = await _channel.invokeMethod<String>('lockDirectory');
      return (path == null || path.isEmpty) ? null : path;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}
