import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';

/// What a field of the log may hold. A value that is not of its kind is
/// written as `"?"`: the log never holds text a call site did not mean to
/// put there.
enum LogField {
  /// A count or a number of bytes, milliseconds, a status code.
  integer,

  /// A measurement with a fraction (packet loss in percent).
  decimal,

  /// On or off.
  flag,

  /// A name the app gave: an enum's name, a state, a codec, a type's name.
  code,

  /// The app's version.
  version,

  /// Places on the screen: `0,0,1920x1080@1.0*`.
  rect,

  /// The system's own name of itself (`Platform.operatingSystemVersion`).
  system,
}

/// The events of the log and the fields each may carry; any other event or
/// field is not written.
const Map<String, Map<String, LogField>> logEvents = {
  'start': {'version': LogField.version, 'os': LogField.code, 'os_version': LogField.system, 'screens': LogField.rect},
  'window': {'frame': LogField.rect, 'placed': LogField.flag},
  'dock': {'on': LogField.flag, 'edge': LogField.code, 'screen': LogField.rect},
  'lifecycle': {'state': LogField.code},
  'phone_systems': {'count': LogField.integer, 'signed_in': LogField.integer},
  'sip_registration': {'system': LogField.integer, 'state': LogField.code, 'error': LogField.code},
  'sip_awake': {'system': LogField.integer},
  'sip_asleep': {'system': LogField.integer},
  'call_state': {
    'call': LogField.code,
    'direction': LogField.code,
    'state': LogField.code,
    'reason': LogField.code,
    'sip': LogField.integer,
  },
  'rtp_stats': {
    'call': LogField.code,
    'codec': LogField.code,
    'rtt_ms': LogField.integer,
    'jitter_ms': LogField.integer,
    'loss_percent': LogField.decimal,
    'packets_received': LogField.integer,
    'bytes_received': LogField.integer,
    'relayed': LogField.flag,
  },
  'audio_route': {'current': LogField.code, 'available': LogField.integer},
  'error': {'type': LogField.code, 'code': LogField.code, 'where': LogField.code},
};

/// The longest a field's value is, in UTF-8 bytes.
const maxLogFieldBytes = 96;

final _code = RegExp(r'^[A-Za-z0-9_.-]{1,64}$');
final _version = RegExp(r'^[0-9A-Za-z.+-]{1,40}$');
final _rect = RegExp(r'^[0-9,x@.* -]{1,400}$');

/// [value] as [kind] allows it, or `"?"`.
Object logValue(LogField kind, Object? value) {
  switch (kind) {
    case LogField.integer:
      return value is int ? value : '?';
    case LogField.decimal:
      return value is num && value.isFinite ? value : '?';
    case LogField.flag:
      return value is bool ? value : '?';
    case LogField.code:
      return value is String && _code.hasMatch(value) ? value : '?';
    case LogField.version:
      return value is String && _version.hasMatch(value) ? value : '?';
    case LogField.rect:
      return value is String && _rect.hasMatch(value) ? _cut(value, 400) : '?';
    case LogField.system:
      if (value is! String) return '?';
      // Letters, digits and a few signs; no line breaks, no quotes.
      final clean = value.replaceAll(RegExp(r'[^\p{L}\p{N} ._()+/#:-]', unicode: true), '_');
      return clean.isEmpty ? '?' : _cut(clean, maxLogFieldBytes);
  }
}

/// [text] cut to at most [bytes] UTF-8 bytes, at a character's end.
String _cut(String text, int bytes) {
  if (utf8.encode(text).length <= bytes) return text;
  final out = StringBuffer();
  var used = 0;
  for (final rune in text.runes) {
    final n = utf8.encode(String.fromCharCode(rune)).length;
    if (used + n > bytes) break;
    used += n;
    out.writeCharCode(rune);
  }
  return out.toString();
}

/// One line of the log: a JSON object with the time, the event and its
/// allowed fields; null for an event the log does not know.
String? logLine(DateTime at, String event, Map<String, Object?> fields) {
  final schema = logEvents[event];
  if (schema == null) return null;
  final record = <String, Object>{'t': at.toUtc().toIso8601String(), 'event': event};
  fields.forEach((name, value) {
    final kind = schema[name];
    if (kind != null && value != null) record[name] = logValue(kind, value);
  });
  return jsonEncode(record);
}

/// The type of an uncaught [error] and a code that says no more than the
/// app's own names; never the error's text, which can hold anything.
Map<String, Object?> errorFields(Object error, {String? where}) {
  final type = error.runtimeType.toString();
  return {
    'type': RegExp(r'^[A-Za-z_][A-Za-z0-9_]{0,63}$').hasMatch(type) ? type : 'Object',
    'code': ?_errorCode(error),
    if (where != null) 'where': where.replaceAll(RegExp('[^A-Za-z0-9_.-]'), '_'),
  };
}

String? _errorCode(Object error) {
  if (error is FileSystemException) return error.osError == null ? null : 'os_${error.osError!.errorCode}';
  if (error is SocketException) return error.osError == null ? null : 'os_${error.osError!.errorCode}';
  if (error is HttpException) return 'http';
  if (error is TimeoutException) return 'timeout';
  if (error is FormatException) return 'format';
  if (error is StateError) return 'state';
  if (error is ArgumentError) return 'argument';
  if (error is RangeError) return 'range';
  if (error is TypeError) return 'type';
  return null;
}

/// The desktop app's log: one JSON object per line in `logs/neopbx.log` in
/// the app's folder (`desktopAppDirectory`), so a report from a person's
/// computer says what happened. It rotates at [maxBytes] and keeps [keep]
/// older files.
///
/// Only the events and fields of [logEvents] go in, each value of its kind
/// ([LogField]): call sites log what happened, never who or what was said.
/// The folder and its files are the account's alone (mode 700 and 600,
/// on Windows an access list with the account only). The files are
/// written on an isolate of their own; at most [maxQueued] lines wait, and
/// a write that fails switches the log off.
class AppLog {
  AppLog(this.directory, {this.maxBytes = 1024 * 1024, this.keep = 3, this.maxQueued = 256, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final String directory;
  final int maxBytes;
  final int keep;
  final int maxQueued;
  final DateTime Function() _clock;

  String get path => '$directory${Platform.pathSeparator}neopbx.log';

  bool _off = false;
  int _queued = 0;
  Future<SendPort?>? _writer;
  ReceivePort? _replies;
  final _flushes = <int, Completer<void>>{};
  int _flushId = 0;

  /// False once a write failed or the folder is not the account's alone.
  bool get on => !_off;

  /// Writes [event] with [fields] as one line, in the order of the calls.
  /// An event or field the log does not know is left out.
  void log(String event, [Map<String, Object?> fields = const {}]) {
    if (_off || _queued >= maxQueued) return;
    final line = logLine(_clock(), event, fields);
    if (line == null) return;
    _queued++;
    unawaited(_send(['line', line]));
  }

  /// Waits until the lines logged so far are written (or dropped).
  Future<void> flush() async {
    if (_off) return;
    final id = ++_flushId;
    final done = _flushes[id] = Completer<void>();
    await _send(['flush', id]);
    if (_off) return;
    await done.future;
  }

  /// Ends the writer.
  Future<void> close() async {
    await flush();
    final port = await _writer;
    port?.send(['close']);
    _replies?.close();
    _switchOff();
  }

  Future<void> _send(List<Object> message) async {
    final port = await (_writer ??= _start());
    if (port == null) return;
    port.send(message);
  }

  Future<SendPort?> _start() async {
    final replies = _replies = ReceivePort();
    final ready = Completer<SendPort?>();
    replies.listen((message) {
      if (message is SendPort) {
        if (!ready.isCompleted) ready.complete(message);
      } else if (message == 'written') {
        _queued--;
      } else if (message == 'failed') {
        _switchOff();
        if (!ready.isCompleted) ready.complete(null);
      } else if (message is int) {
        _flushes.remove(message)?.complete();
      }
    });
    try {
      await Isolate.spawn(
        _writerMain,
        _WriterSetup(
          replies.sendPort,
          directory,
          path,
          maxBytes,
          keep,
          defaultTargetPlatform == TargetPlatform.windows,
        ),
        debugName: 'app log',
      );
    } on Object {
      _switchOff();
      return null;
    }
    return ready.future;
  }

  void _switchOff() {
    _off = true;
    for (final f in _flushes.values) {
      if (!f.isCompleted) f.complete();
    }
    _flushes.clear();
  }
}

class _WriterSetup {
  const _WriterSetup(this.replies, this.directory, this.path, this.maxBytes, this.keep, this.windows);

  final SendPort replies;
  final String directory;
  final String path;
  final int maxBytes;
  final int keep;
  final bool windows;
}

/// The writer isolate: makes the folder the account's alone, then appends
/// the lines it gets. The first failure ends it and says so.
Future<void> _writerMain(_WriterSetup setup) async {
  final inbox = ReceivePort();
  final writer = _Writer(setup);
  if (!await writer.prepare()) {
    setup.replies.send('failed');
    inbox.close();
    return;
  }
  setup.replies.send(inbox.sendPort);
  await for (final message in inbox) {
    final list = message as List<Object?>;
    switch (list.first) {
      case 'line':
        if (!writer.write(list[1]! as String)) {
          setup.replies.send('failed');
          inbox.close();
          return;
        }
        setup.replies.send('written');
      case 'flush':
        setup.replies.send(list[1]);
      case 'close':
        inbox.close();
    }
  }
}

class _Writer {
  _Writer(this.setup);

  final _WriterSetup setup;

  /// Creates the folder, or checks the one there, so that only the account
  /// can read it and the files in it.
  Future<bool> prepare() async {
    try {
      final dir = setup.directory;
      if (FileSystemEntity.typeSync(dir, followLinks: false) == FileSystemEntityType.link) return false;
      Directory(dir).createSync(recursive: true);
      if (FileSystemEntity.typeSync(dir, followLinks: false) != FileSystemEntityType.directory) return false;
      if (setup.windows)
        return await _ownerOnlyWindows(dir, [
          for (var i = 0; i <= setup.keep; i++) i == 0 ? setup.path : '${setup.path}.$i',
        ]);
      if (!await _chmod('700', dir)) return false;
      if (FileStat.statSync(dir).mode & 0x3f != 0) return false;
      for (var i = 0; i <= setup.keep; i++) {
        final file = i == 0 ? setup.path : '${setup.path}.$i';
        final type = FileSystemEntity.typeSync(file, followLinks: false);
        if (type == FileSystemEntityType.notFound) continue;
        if (type != FileSystemEntityType.file) return false;
        if (!await _chmod('600', file) || FileStat.statSync(file).mode & 0x3f != 0) return false;
      }
      return true;
    } on Object {
      return false;
    }
  }

  static Future<bool> _chmod(String mode, String path) async {
    final r = await Process.run('chmod', [mode, path]);
    return r.exitCode == 0;
  }

  /// The folder's access list: the account alone, inherited by its files,
  /// nothing inherited from above.
  static Future<bool> _ownerOnlyWindows(String dir, List<String> files) async {
    final who = await Process.run('whoami', ['/user', '/fo', 'csv', '/nh']);
    final sid = RegExp(r'"(S-1-[0-9-]+)"').firstMatch('${who.stdout}')?.group(1);
    if (who.exitCode != 0 || sid == null) return false;
    final r = await Process.run('icacls', [dir, '/inheritance:r', '/grant:r', '*$sid:(OI)(CI)F']);
    if (r.exitCode != 0) return false;
    // Files from before take the folder's list again.
    for (final f in files) {
      final type = FileSystemEntity.typeSync(f, followLinks: false);
      if (type == FileSystemEntityType.notFound) continue;
      if (type != FileSystemEntityType.file) return false;
      if ((await Process.run('icacls', [f, '/reset'])).exitCode != 0) return false;
    }
    final check = await Process.run('icacls', [dir]);
    // Nobody else in the list: one entry, the account's.
    final entries = '${check.stdout}'.split('\n').where((l) => l.contains(':(')).length;
    return check.exitCode == 0 && entries == 1;
  }

  bool write(String line) {
    try {
      final bytes = utf8.encode('$line\n');
      final file = File(setup.path);
      final type = FileSystemEntity.typeSync(setup.path, followLinks: false);
      if (type != FileSystemEntityType.notFound && type != FileSystemEntityType.file) return false;
      if (type == FileSystemEntityType.file && file.lengthSync() + bytes.length > setup.maxBytes) _rotate();
      if (!file.existsSync()) {
        file.createSync(exclusive: true);
        if (!setup.windows && Process.runSync('chmod', ['600', setup.path]).exitCode != 0) return false;
      }
      file.writeAsBytesSync(bytes, mode: FileMode.append, flush: true);
      return true;
    } on Object {
      return false;
    }
  }

  void _rotate() {
    final path = setup.path;
    final over = File('$path.${setup.keep}');
    if (over.existsSync()) over.deleteSync();
    for (var i = setup.keep - 1; i >= 1; i--) {
      final older = File('$path.$i');
      if (older.existsSync()) older.renameSync('$path.${i + 1}');
    }
    File(path).renameSync('$path.1');
  }
}

/// The app's log, null on a phone or where the system names no app folder.
AppLog? appLog;

/// Starts [appLog] and writes the uncaught errors into it by their type
/// and code, keeping what handled them before.
void startAppLog(String? directory) {
  if (directory == null) return;
  final log = appLog = AppLog('$directory${Platform.pathSeparator}logs');
  final flutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    log.log('error', errorFields(details.exception, where: details.library));
    flutterError?.call(details);
  };
  final platformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    log.log('error', errorFields(error));
    return platformError?.call(error, stack) ?? false;
  };
}
