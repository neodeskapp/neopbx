import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// The TOTP code (RFC 6238, SHA-1, 6 digits, 30 s) of a base32 secret.
String totp(String secret, DateTime at) {
  const alphabet = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';
  final clean = secret.toUpperCase().replaceAll(RegExp('[^A-Z2-7]'), '');
  var bits = 0;
  var value = 0;
  final key = <int>[];
  for (final c in clean.split('')) {
    value = (value << 5) | alphabet.indexOf(c);
    bits += 5;
    if (bits >= 8) {
      key.add((value >> (bits - 8)) & 0xff);
      bits -= 8;
    }
  }
  final counter = at.millisecondsSinceEpoch ~/ 1000 ~/ 30;
  final message = ByteData(8)..setUint64(0, counter);
  final hash = Hmac(sha1, key).convert(message.buffer.asUint8List()).bytes;
  final offset = hash.last & 0x0f;
  final code = ((hash[offset] & 0x7f) << 24) | (hash[offset + 1] << 16) | (hash[offset + 2] << 8) | hash[offset + 3];
  return (code % 1000000).toString().padLeft(6, '0');
}
