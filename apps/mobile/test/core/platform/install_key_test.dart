import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/platform/install_key.dart';

import '../../../tool/src/ecdsa_p256.dart';
import '../../support/memory_install_key.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ecdsaDerToRaw64', () {
    test('converts standard, sign-padded 33-byte and short <32-byte DER integers', () {
      // r has high bit set (requires 0x00 DER prefix); s has leading zeros (< 32 bytes in DER).
      final r = Uint8List(32)
        ..[0] = 0x80
        ..[31] = 0x42;
      final s = Uint8List(32)
        ..[0] = 0x00
        ..[1] = 0x00
        ..[2] = 0x12
        ..[31] = 0x99;
      final expected = Uint8List(64)
        ..setRange(0, 32, r)
        ..setRange(32, 64, s);

      final der = raw64ToDer(expected);
      expect(der[0], 0x30);
      expect(ecdsaDerToRaw64(der), expected);
    });

    test('rejects malformed, negative, zero, truncated and trailing-byte DER', () {
      final valid = raw64ToDer(Uint8List.fromList(List<int>.filled(64, 1)));
      expect(ecdsaDerToRaw64(valid), hasLength(64));

      // Bad tag.
      expect(() => ecdsaDerToRaw64(Uint8List.fromList([0x31, ...valid.sublist(1)])), throwsFormatException);
      // Trailing byte.
      expect(() => ecdsaDerToRaw64(Uint8List.fromList([...valid, 0x00])), throwsFormatException);
      // Negative r integer (MSB set without leading 0x00).
      final negativeR = Uint8List.fromList([0x30, 0x06, 0x02, 0x01, 0x80, 0x02, 0x01, 0x01]);
      expect(() => ecdsaDerToRaw64(negativeR), throwsFormatException);
      // Zero integer.
      final zeroR = Uint8List.fromList([0x30, 0x06, 0x02, 0x01, 0x00, 0x02, 0x01, 0x01]);
      expect(() => ecdsaDerToRaw64(zeroR), throwsFormatException);
      // Non-canonical leading zero.
      final nonCanonical = Uint8List.fromList([0x30, 0x07, 0x02, 0x02, 0x00, 0x01, 0x02, 0x01, 0x01]);
      expect(() => ecdsaDerToRaw64(nonCanonical), throwsFormatException);
    });
  });

  group('sanitizeInstallName and validateInstallKeyId', () {
    test('strips SIP-unsafe punctuation and control characters and caps at 64 runes', () {
      expect(sanitizeInstallName('NeoPBX on Pixel 9'), 'NeoPBX on Pixel 9');
      expect(sanitizeInstallName('Bad "Phone" <1>;\\ \n\t'), 'Bad Phone 1');
      expect(sanitizeInstallName('   ";<>\\   '), 'NeoPBX');
      expect(sanitizeInstallName('a' * 80).runes.length, 64);
    });

    test('rejects invalid install key ids', () {
      expect(validateInstallKeyId('sys_1-abc.2'), 'sys_1-abc.2');
      expect(() => validateInstallKeyId(''), throwsArgumentError);
      expect(() => validateInstallKeyId('../escape'), throwsArgumentError);
      expect(() => validateInstallKeyId('has space'), throwsArgumentError);
    });
  });

  group('PlatformInstallKeyStore channel contract', () {
    test('creates, signs (converting DER to raw 64 bytes), checks and deletes keys', () async {
      const channel = MethodChannel('org.neopbx.app/install_key_test');
      final keys = <String, TestP256KeyPair>{};
      final calls = <String>[];

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call.method);
        final args = call.arguments as Map<Object?, Object?>?;
        switch (call.method) {
          case 'ensureKey':
            final id = args!['keyId']! as String;
            final pair = keys.putIfAbsent(id, TestP256KeyPair.generate);
            return <String, Object?>{'keyId': id, 'x': pair.x, 'y': pair.y, 'hardwareBacked': true};
          case 'sign':
            final id = args!['keyId']! as String;
            final message = args['message']! as Uint8List;
            return keys[id]!.signDer(message);
          case 'hasKey':
            return keys.containsKey(args!['keyId']);
          case 'deleteKey':
            keys.remove(args!['keyId']);
            return null;
          case 'installName':
            return 'NeoPBX on "Pixel 9";';
          case 'lockDirectory':
            return '/tmp/neopbx-locks';
          default:
            return null;
        }
      });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null),
      );

      final store = PlatformInstallKeyStore(channel);
      expect(await store.hasKey('sys-1'), isFalse);

      final pub1 = await store.ensureKey('sys-1');
      final pub2 = await store.ensureKey('sys-1');
      expect(pub1, pub2);
      expect(pub1.hardwareBacked, isTrue);
      expect(await store.hasKey('sys-1'), isTrue);
      expect(pub1.toJwk().containsKey('d'), isFalse);

      final msg = Uint8List.fromList(utf8.encode('dpop-signing-input'));
      final sig = await store.sign('sys-1', msg);
      expect(sig.length, 64);
      expect(verifyP256Raw64(x: pub1.x, y: pub1.y, message: msg, sig64: sig), isTrue);

      expect(await store.installName(), 'NeoPBX on Pixel 9');
      expect(await store.lockDirectory(), '/tmp/neopbx-locks');

      await store.deleteKey('sys-1');
      expect(await store.hasKey('sys-1'), isFalse);
      expect(calls, [
        'hasKey',
        'ensureKey',
        'ensureKey',
        'hasKey',
        'sign',
        'installName',
        'lockDirectory',
        'deleteKey',
        'hasKey',
      ]);
    });
  });

  test('MemoryInstallKeyStore isolates keys per phone system and removes on delete', () async {
    final store = MemoryInstallKeyStore();
    final k1 = await store.ensureKey('sys-1');
    final k2 = await store.ensureKey('sys-2');
    expect(k1.thumbprint, isNot(k2.thumbprint));
    await store.deleteKey('sys-1');
    expect(await store.hasKey('sys-1'), isFalse);
    expect(await store.hasKey('sys-2'), isTrue);
  });
}
