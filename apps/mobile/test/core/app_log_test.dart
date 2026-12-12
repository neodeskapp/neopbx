import 'dart:convert';
import 'dart:io';

import 'package:call_engine/call_engine.dart' as ce;
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/logging/app_log.dart';
import 'package:neopbx/core/platform/desktop_platform.dart';
import 'package:neopbx/features/calls/call_diagnostics.dart';

/// Everything here goes through the file the log writes.

// Made here, so the secret scanner does not take the fixtures for keys.
final _token = base64Url.encode(utf8.encode('this-is-a-long-refresh-token-value')).replaceAll('=', '');
const _jwt = 'eyJhbGciOiJFUzI1NiJ9.eyJzdWIiOiIxMjMifQ.c2lnbmF0dXJlLXN0dWZm';

/// What must never be in the log: a caller's name and number, an
/// extension, a password, a short SIP secret, a host, a mail, tokens.
final _secrets = [
  'Greta Hansen',
  'Hansen',
  '+49 30 23125 417',
  '23125',
  'ext 2042',
  '2042',
  'hunter2',
  'sip:202@pbx.fernhill-it.de',
  'fernhill',
  'greta@fernhill-it.de',
  _token,
  _jwt,
];

final _secretText =
    'Greta Hansen (+49 30 23125 417, ext 2042) password=hunter2 sip:202@pbx.fernhill-it.de '
    'greta@fernhill-it.de Bearer $_jwt refresh=$_token';

List<Map<String, Object?>> _records(String path) => [
  for (final line in File(path).readAsLinesSync()) jsonDecode(line) as Map<String, Object?>,
];

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('neopbx-log'));
  tearDown(() {
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  });

  test('the two uncaught-error hooks write the error\'s type, never its text', () async {
    final flutterBefore = FlutterError.onError;
    final platformBefore = PlatformDispatcher.instance.onError;
    final seen = <String>[];
    FlutterError.onError = (d) => seen.add('flutter');
    PlatformDispatcher.instance.onError = (e, s) {
      seen.add('platform');
      return true;
    };
    addTearDown(() {
      FlutterError.onError = flutterBefore;
      PlatformDispatcher.instance.onError = platformBefore;
      appLog = null;
    });

    startAppLog(dir.path);
    final log = appLog!;
    FlutterError.onError!(FlutterErrorDetails(exception: Exception(_secretText), library: 'widgets library'));
    expect(PlatformDispatcher.instance.onError!(StateError(_secretText), StackTrace.current), isTrue);
    PlatformDispatcher.instance.onError!(FormatException(_secretText, '{"name":"Greta Hansen"}'), StackTrace.current);
    await log.flush();

    expect(seen, ['flutter', 'platform', 'platform'], reason: 'what handled them before still does');
    final text = File(log.path).readAsStringSync();
    for (final s in _secrets) {
      expect(text, isNot(contains(s)), reason: 'the log holds "$s"');
    }
    final records = _records(log.path);
    expect([for (final r in records) r['event']], ['error', 'error', 'error']);
    expect(records[0]['type'], '_Exception');
    expect(records[0]['where'], 'widgets_library');
    expect(records[1], containsPair('type', 'StateError'));
    expect(records[1], containsPair('code', 'state'));
    expect(records[2], containsPair('code', 'format'));
    await log.close();
  });

  test('only known events and fields, each value of its kind', () async {
    final log = AppLog(dir.path);
    log.log('signed in', {'refresh_token': _token});
    log.log('dock', {
      'on': true,
      'edge': 'Greta Hansen',
      'screen': '0,0,1920,1080',
      'password': 'hunter2',
      'what': _secretText,
    });
    log.log('call_state', {'call': 'c1', 'state': 'answered', 'sip': '+49 30 23125 417', 'reason': 'ext 2042'});
    log.log('start', {'version': '0.1.0-preview.4624e14', 'os': 'linux', 'os_version': _secretText});
    await log.flush();
    final records = _records(log.path);
    expect([for (final r in records) r['event']], ['dock', 'call_state', 'start'], reason: 'no unknown event');
    expect(records[0], {'t': records[0]['t'], 'event': 'dock', 'on': true, 'edge': '?', 'screen': '0,0,1920,1080'});
    expect(records[1], containsPair('sip', '?'));
    expect(records[1], containsPair('reason', '?'));
    expect(records[2], containsPair('version', '0.1.0-preview.4624e14'));
    // The system's name is free text from the system: kept short and plain.
    expect(utf8.encode(records[2]['os_version']! as String).length, lessThanOrEqualTo(maxLogFieldBytes));
    await log.close();
  });

  test('a value with line breaks stays on its line', () async {
    final log = AppLog(dir.path);
    log.log('start', {'os_version': 'Linux 6.8\n{"event":"error","type":"Forged"}\r\nmore', 'screens': '0,0\n1x1'});
    log.log('lifecycle', {'state': 'resumed\n{"event":"x"}'});
    await log.flush();
    final lines = File(log.path).readAsLinesSync();
    expect(lines, hasLength(2));
    final records = _records(log.path);
    expect(records[0]['os_version'], isNot(contains('\n')));
    expect(records[0]['screens'], '?');
    expect(records[1]['state'], '?');
    await log.close();
  });

  test('no file passes its size in bytes, also with a long Unicode text', () async {
    // A letter of four bytes in UTF-8, two units in Dart's strings.
    final long = '\u{2000B}' * 200;
    // Several limits, so that one falls between a line's units and its bytes.
    for (var max = 400; max <= 640; max += 16) {
      final at = Directory('${dir.path}/$max')..createSync();
      final log = AppLog(at.path, maxBytes: max, keep: 2);
      for (var i = 0; i < 30; i++) {
        log.log('start', {'os_version': long, 'version': '1.0.$i'});
      }
      await log.flush();
      for (final p in [log.path, '${log.path}.1', '${log.path}.2']) {
        expect(File(p).existsSync(), isTrue, reason: p);
        expect(File(p).lengthSync(), lessThanOrEqualTo(max), reason: '$p in bytes');
        for (final r in _records(p)) {
          expect(utf8.encode(r['os_version']! as String).length, lessThanOrEqualTo(maxLogFieldBytes));
        }
      }
      expect(File('${log.path}.3').existsSync(), isFalse, reason: 'two older files kept');
      expect(_records(log.path).last['version'], '1.0.29');
      await log.close();
    }
  });

  test('the folder and the files are the account\'s alone, also when they were there before', () async {
    final logs = Directory('${dir.path}/logs')..createSync();
    final old = File('${logs.path}/neopbx.log')..writeAsStringSync('');
    await Process.run('chmod', ['755', logs.path]);
    await Process.run('chmod', ['644', old.path]);
    final log = AppLog(logs.path);
    log.log('lifecycle', {'state': 'resumed'});
    await log.flush();
    expect(log.on, isTrue);
    expect(FileStat.statSync(logs.path).mode & 0x1ff, 0x1c0, reason: 'rwx------');
    expect(FileStat.statSync(log.path).mode & 0x1ff, 0x180, reason: 'rw-------');
    expect(_records(log.path), hasLength(1));
    await log.close();

    // A new file after rotating is the account's alone too.
    final small = AppLog(logs.path, maxBytes: 120, keep: 1);
    for (var i = 0; i < 5; i++) {
      small.log('lifecycle', {'state': 'resumed'});
    }
    await small.flush();
    expect(FileStat.statSync(small.path).mode & 0x1ff, 0x180);
    expect(FileStat.statSync('${small.path}.1').mode & 0x1ff, 0x180);
    await small.close();
  }, skip: Platform.isWindows);

  test('a folder that is a link elsewhere is not written to', () async {
    final elsewhere = Directory('${dir.path}/elsewhere')..createSync();
    Link('${dir.path}/logs').createSync(elsewhere.path);
    final log = AppLog('${dir.path}/logs');
    log.log('lifecycle', {'state': 'resumed'});
    await log.flush();
    expect(log.on, isFalse);
    expect(elsewhere.listSync(), isEmpty);
  }, skip: Platform.isWindows);

  test('a folder that cannot be written switches the log off quietly, for good', () async {
    // A file where the folder should be.
    final blocked = File('${dir.path}/logs')..writeAsStringSync('');
    final log = AppLog(blocked.path);
    log.log('lifecycle', {'state': 'resumed'});
    await log.flush();
    expect(log.on, isFalse);

    // The way is free again: the log stays off and writes nothing.
    blocked.deleteSync();
    log.log('lifecycle', {'state': 'paused'});
    await log.flush();
    expect(Directory(blocked.path).existsSync(), isFalse);
  });

  test('a write that fails switches the log off', () async {
    final log = AppLog('${dir.path}/logs');
    log.log('lifecycle', {'state': 'resumed'});
    await log.flush();
    expect(log.on, isTrue);
    // The file turns into a folder: the next append fails.
    File(log.path).deleteSync();
    Directory(log.path).createSync();
    log.log('lifecycle', {'state': 'paused'});
    await log.flush();
    expect(log.on, isFalse);
    log.log('lifecycle', {'state': 'resumed'});
    await log.flush();
    expect(Directory(log.path).listSync(), isEmpty);
  });

  test('at most so many lines wait for the writer; the rest are dropped', () async {
    final log = AppLog(dir.path, maxQueued: 5);
    for (var i = 0; i < 200; i++) {
      log.log('sip_awake', {'system': i});
    }
    await log.flush();
    expect(_records(log.path).length, lessThanOrEqualTo(5));
    await log.close();
  });

  test('the SIP registration and the calls\' states reach the file on a computer', () async {
    final log = appLog = AppLog(dir.path);
    addTearDown(() => appLog = null);
    CallDiagnosticsLog()
      ..registration(1, ce.RegistrationState.registered, null)
      ..record('sip_asleep', 'system=1')
      ..callState(
        'k',
        ce.CallSnapshot(
          id: 'c',
          direction: ce.CallDirection.outgoing,
          state: ce.CallState.ended,
          createdAt: DateTime.utc(2026, 12, 12),
          remote: const ce.CallParty(number: '+493023125417', displayName: 'Greta Hansen'),
          endReason: ce.CallEndReason.remoteHangup,
          sipStatusCode: 486,
        ),
      );
    await log.flush();
    final records = _records(log.path);
    expect(records[0], containsPair('event', 'sip_registration'));
    expect(records[0], containsPair('system', 1));
    expect(records[0], containsPair('state', 'registered'));
    expect(records[1], containsPair('event', 'sip_asleep'));
    expect(records[2], containsPair('event', 'call_state'));
    expect(records[2], containsPair('call', 'c1'));
    expect(records[2], containsPair('reason', 'remoteHangup'));
    expect(records[2], containsPair('sip', 486));
    final text = File(log.path).readAsStringSync();
    expect(text, isNot(contains('Hansen')));
    expect(text, isNot(contains('23125')));
    await log.close();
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
}
