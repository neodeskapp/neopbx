import 'dart:convert';
import 'dart:io';

import 'package:call_engine/call_engine.dart' as ce;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/logging/app_log.dart';
import 'package:neopbx/core/platform/desktop_platform.dart';
import 'package:neopbx/features/calls/call_diagnostics.dart';

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('neopbx-log'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('a secret, a number, a name or a mail given to the log never reaches the file', () async {
    final log = AppLog(dir.path);
    const jwt = 'eyJhbGciOiJFUzI1NiJ9.eyJzdWIiOiIxMjMifQ.c2lnbmF0dXJlLXN0dWZm';
    // Made here, so the secret scanner does not take the fixture for a key.
    final token = base64Url.encode(utf8.encode('this-is-a-long-refresh-token-value')).replaceAll('=', '');
    await log.log('signed in', {
      'refresh_token': token,
      'password': 'fernhill-test-password',
      'sip_secret': 's3cr3t-sip',
      'caller_number': '+49 30 23125 417',
      'display_name': 'Jonas Weber',
      'what': 'Bearer $jwt for jonas@example.com, call 030 23125417',
      'version': '0.1.0-preview.4624e14',
      'screen': '2560x1440@1.25',
    });
    final text = File(log.path).readAsStringSync();
    for (final secret in [token, jwt, 'fernhill-test-password', 's3cr3t-sip', '23125', 'Jonas', 'jonas@example.com']) {
      expect(text, isNot(contains(secret)), reason: 'the log holds $secret');
    }
    // What helps a report stays.
    expect(text, contains('signed in'));
    expect(text, contains('version=0.1.0-preview.4624e14'));
    expect(text, contains('screen=2560x1440@1.25'));
  });

  test('the file rotates at its size and keeps the older ones it is told to', () async {
    final log = AppLog(dir.path, maxBytes: 200, keep: 2);
    for (var i = 0; i < 40; i++) {
      await log.log('event $i');
    }
    expect(File(log.path).existsSync(), isTrue);
    expect(File('${log.path}.1').existsSync(), isTrue);
    expect(File('${log.path}.2').existsSync(), isTrue);
    expect(File('${log.path}.3').existsSync(), isFalse);
    expect(File(log.path).lengthSync(), lessThanOrEqualTo(200));
    expect(File(log.path).readAsStringSync(), contains('event 39'));
  });

  test('Open log folder hands the folder to the system\'s file manager', () async {
    final ran = <String>[];
    Future<({int exitCode, String stdout})> run(String program, List<String> args) async {
      ran.add('$program ${args.join(' ')}');
      return (exitCode: 0, stdout: '');
    }

    for (final p in [TargetPlatform.windows, TargetPlatform.macOS, TargetPlatform.linux]) {
      expect(await openFolder('/logs', run: run, platform: p), isTrue);
    }
    expect(ran, ['explorer.exe /logs', 'open /logs', 'xdg-open /logs']);
  });

  test('the SIP registration and the calls\' states reach the log on a computer', () async {
    final log = appLog = AppLog(dir.path);
    addTearDown(() => appLog = null);
    CallDiagnosticsLog()
      ..registration(1, ce.RegistrationState.registered, null)
      ..record('sip_asleep', 'system=1');
    await log.log('flushed');
    final text = File(log.path).readAsStringSync();
    expect(text, contains('sip_registration system=1 state=registered'));
    expect(text, contains('sip_asleep system=1'));
  });
}
