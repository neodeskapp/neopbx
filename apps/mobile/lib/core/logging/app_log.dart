import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;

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

  /// A name the app gave: an enum's name, a state, a type's name.
  code,

  /// The app's version.
  version,

  /// Places on the screen: `0,0,1920x1080@1.0*`.
  rect,

  /// The audio codec, one of [logCodecs]; any other is written as `other`.
  codec,
}

/// The codecs the log names; any other is `other`.
const logCodecs = {'opus', 'g722', 'pcma', 'pcmu'};

/// The events of the log and the fields each may carry; any other event or
/// field is not written.
const Map<String, Map<String, LogField>> logEvents = {
  'start': {
    'version': LogField.version,
    'os': LogField.code,
    'os_major': LogField.integer,
    'os_minor': LogField.integer,
    'os_build': LogField.integer,
    'screens': LogField.rect,
  },
  'window': {'frame': LogField.rect, 'placed': LogField.flag, 'docked': LogField.flag},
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
    'codec': LogField.codec,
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

/// The longest a line is, in UTF-8 bytes with its line break; a longer
/// one is not written.
const maxLogLineBytes = 1024;

final _code = RegExp(r'^[A-Za-z0-9_.-]{1,64}$');
final _version = RegExp(r'^[0-9A-Za-z.+-]{1,40}$');
final _rect = RegExp(r'^[0-9,x@.* -]{1,400}$');

/// [value] as [kind] allows it, or `"?"`.
Object logValue(LogField kind, Object? value) => switch (kind) {
  LogField.integer => value is int ? value : '?',
  LogField.decimal => value is num && value.isFinite ? value : '?',
  LogField.flag => value is bool ? value : '?',
  LogField.code => value is String && _code.hasMatch(value) ? value : '?',
  LogField.version => value is String && _version.hasMatch(value) ? value : '?',
  LogField.rect => value is String && _rect.hasMatch(value) ? value : '?',
  LogField.codec => value is String && logCodecs.contains(value.toLowerCase()) ? value.toLowerCase() : 'other',
};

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

/// The numbers of the system's version and nothing else of it (a kernel's
/// release can carry a site's name): major, minor, and the build where
/// Windows and macOS say one.
Map<String, int> osVersionFields(String version) {
  final m = RegExp(r'(\d{1,6})\.(\d{1,6})').firstMatch(version);
  final build = RegExp(r'Build (\d{1,9})\b').firstMatch(version) ?? RegExp(r'\d+\.\d+\.(\d{1,9})').firstMatch(version);
  return {
    if (m != null) 'os_major': int.parse(m[1]!),
    if (m != null) 'os_minor': int.parse(m[2]!),
    if (build != null) 'os_build': int.parse(build[1]!),
  };
}

/// The libraries of Flutter's error reports the log names in `where`;
/// any other is left out.
const _errorPlaces = {
  'widgets library': 'widgets',
  'rendering library': 'rendering',
  'services library': 'services',
  'gesture': 'gestures',
  'gestures library': 'gestures',
  'painting library': 'painting',
  'image resource service': 'image',
  'scheduler library': 'scheduler',
  'animation library': 'animation',
  'foundation library': 'foundation',
};

/// An uncaught [error] as the log writes it: one of a fixed set of type
/// names and codes, `unknown` for anything else. Never the error's text,
/// its own idea of its type, or its stack.
Map<String, Object?> errorFields(Object error, {String? where}) {
  final (String type, String? code) = switch (error) {
    FileSystemException(:final osError) => ('FileSystemException', osError == null ? null : 'os_${osError.errorCode}'),
    SocketException(:final osError) => ('SocketException', osError == null ? null : 'os_${osError.errorCode}'),
    HttpException() => ('HttpException', 'http'),
    TimeoutException() => ('TimeoutException', 'timeout'),
    FormatException() => ('FormatException', 'format'),
    PlatformException() => ('PlatformException', null),
    StateError() => ('StateError', 'state'),
    // A RangeError is an ArgumentError too: asked first.
    RangeError() => ('RangeError', 'range'),
    ArgumentError() => ('ArgumentError', 'argument'),
    TypeError() => ('TypeError', 'type'),
    AssertionError() => ('AssertionError', 'assertion'),
    UnsupportedError() => ('UnsupportedError', 'unsupported'),
    OutOfMemoryError() => ('OutOfMemoryError', 'memory'),
    StackOverflowError() => ('StackOverflowError', 'stack'),
    Exception() => ('Exception', null),
    Error() => ('Error', null),
    _ => ('unknown', null),
  };
  return {'type': type, 'code': ?code, 'where': ?_errorPlaces[where]};
}

/// The desktop app's log: one JSON object per line in `logs/neopbx.log` in
/// the app's folder (`desktopAppDirectory`), so a report from a person's
/// computer says what happened. It rotates at [maxBytes] and keeps [keep]
/// older files.
///
/// Only the events and fields of [logEvents] go in, each value of its kind
/// ([LogField]): call sites log what happened, never who or what was said.
/// The folder and its files are the account's alone (mode 700 and 600 with
/// no access list, on Windows an access list with the account only). The
/// files are written on an isolate of their own; at most [maxQueued] lines
/// wait, and a write that fails switches the log off.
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

  /// Why the log is off: a code such as `folder_mode`, `acl_owner` or
  /// `write`; null while it is on.
  String? problem;

  /// Writes [event] with [fields] as one line, in the order of the calls.
  /// An event or field the log does not know is left out, and so is a line
  /// longer than [maxLogLineBytes] or than a file may be.
  void log(String event, [Map<String, Object?> fields = const {}]) {
    if (_off || _queued >= maxQueued) return;
    final line = logLine(_clock(), event, fields);
    if (line == null) return;
    final bytes = utf8.encode(line).length + 1;
    if (bytes > maxLogLineBytes || bytes > maxBytes) return;
    _queued++;
    unawaited(_send(['line', line]));
  }

  /// Waits until the lines logged so far are written or dropped, at most
  /// [limit].
  Future<void> flush({Duration limit = const Duration(seconds: 10)}) async {
    // Nothing was ever sent: no writer to start for it.
    if (_off || _writer == null) return;
    final id = ++_flushId;
    final done = _flushes[id] = Completer<void>();
    try {
      await _send(['flush', id]).timeout(limit);
      if (_off) return;
      await done.future.timeout(limit);
    } on TimeoutException {
      _flushes.remove(id);
    }
  }

  /// Writes what waits, for at most [limit], and ends the writer: for a
  /// quit the app controls.
  Future<void> close({Duration limit = const Duration(milliseconds: 500)}) async {
    await flush(limit: limit);
    final writer = _writer;
    if (writer != null) {
      try {
        (await writer.timeout(limit))?.send(['close']);
      } on TimeoutException {
        // Never started: nothing to end.
      }
    }
    _replies?.close();
    _switchOff();
  }

  Future<void> _send(List<Object> message) async {
    final port = await (_writer ??= _start());
    if (port == null || _off) return;
    port.send(message);
  }

  Future<SendPort?> _start() async {
    final replies = _replies = ReceivePort();
    final ready = Completer<SendPort?>();
    void failed(String why) {
      problem ??= why;
      // The writer is gone: without the switch off, the next line would
      // start another.
      _writer = null;
      replies.close();
      _switchOff();
      if (!ready.isCompleted) ready.complete(null);
    }

    replies.listen((message) {
      if (message is SendPort) {
        if (!ready.isCompleted) ready.complete(message);
      } else if (message == 'written') {
        _queued--;
      } else if (message is String && message.startsWith('failed:')) {
        failed(message.substring(7));
      } else if (message is int) {
        _flushes.remove(message)?.complete();
      } else if (message == null || message is List) {
        // The isolate ended or broke without saying why.
        if (!_off) failed('writer_ended');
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
          windows: defaultTargetPlatform == TargetPlatform.windows,
          mac: defaultTargetPlatform == TargetPlatform.macOS,
        ),
        debugName: 'app log',
        onExit: replies.sendPort,
        onError: replies.sendPort,
      );
    } on Object {
      failed('writer_not_started');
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
  const _WriterSetup(
    this.replies,
    this.directory,
    this.path,
    this.maxBytes,
    this.keep, {
    required this.windows,
    required this.mac,
  });

  final SendPort replies;
  final String directory;
  final String path;
  final int maxBytes;
  final int keep;
  final bool windows;
  final bool mac;
}

/// The writer isolate: makes the folder the account's alone, then appends
/// the lines it gets. The first failure ends it and says so.
Future<void> _writerMain(_WriterSetup setup) async {
  final inbox = ReceivePort();
  final writer = _Writer(setup);
  final problem = await writer.prepare();
  if (problem != null) {
    setup.replies.send('failed:$problem');
    inbox.close();
    return;
  }
  setup.replies.send(inbox.sendPort);
  await for (final message in inbox) {
    final list = message as List<Object?>;
    switch (list.first) {
      case 'line':
        if (!writer.write(list[1]! as String)) {
          setup.replies.send('failed:write');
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

  List<String> get _files => [for (var i = 0; i <= setup.keep; i++) i == 0 ? setup.path : '${setup.path}.$i'];

  /// Creates the folder, or checks the one there, so that only the account
  /// can read it and the files in it; the code of why not, else null.
  Future<String?> prepare() async {
    try {
      final dir = setup.directory;
      if (FileSystemEntity.typeSync(dir, followLinks: false) == FileSystemEntityType.link) return 'folder_link';
      Directory(dir).createSync(recursive: true);
      if (FileSystemEntity.typeSync(dir, followLinks: false) != FileSystemEntityType.directory) {
        return 'folder_not_made';
      }
      for (final file in _files) {
        final type = FileSystemEntity.typeSync(file, followLinks: false);
        if (type != FileSystemEntityType.notFound && type != FileSystemEntityType.file) return 'file_not_plain';
      }
      final problem = setup.windows ? await _ownerOnlyWindows(dir) : _ownerOnlyPosix(dir);
      if (problem != null) return problem;
      _dropUnfinishedLine();
      return null;
    } on Object {
      return 'folder_error';
    }
  }

  /// Mode 700 for the folder and 600 for the files, with no access list on
  /// macOS (`chmod -N`), checked after.
  String? _ownerOnlyPosix(String dir) {
    if (!_private(dir, '700')) return 'folder_mode';
    for (final file in _files) {
      if (FileSystemEntity.typeSync(file, followLinks: false) == FileSystemEntityType.notFound) continue;
      if (!_private(file, '600')) return 'file_mode';
    }
    return null;
  }

  bool _private(String path, String mode) {
    if (setup.mac && Process.runSync('chmod', ['-N', path]).exitCode != 0) return false;
    if (Process.runSync('chmod', [mode, path]).exitCode != 0) return false;
    return FileStat.statSync(path).mode & 0x3f == 0;
  }

  /// The access lists on Windows. The folder first: protected (nothing
  /// inherited), owned by the account, and the account's full control its
  /// only entry, by SID and rights. Then each file from before takes the
  /// folder's list again and is checked the same way. It answers `OK` or a
  /// code.
  static const _windowsScript = r'''
$ErrorActionPreference = 'Stop'
$dir = $env:NEOPBX_LOG_DIR
$me = [System.Security.Principal.WindowsIdentity]::GetCurrent().User
$sid = [System.Security.Principal.SecurityIdentifier]
$full = [System.Security.AccessControl.FileSystemRights]::FullControl
function Only-Me($path, $protected) {
  $acl = Get-Acl -LiteralPath $path
  if ($acl.AreAccessRulesProtected -ne $protected) { return 'acl_inherited' }
  if ($acl.GetOwner($sid).Value -ne $me.Value) { return 'acl_owner' }
  $rules = @($acl.GetAccessRules($true, $true, $sid))
  if ($rules.Count -ne 1) { return 'acl_others' }
  $r = $rules[0]
  if ($r.IdentityReference.Value -ne $me.Value -or $r.AccessControlType -ne 'Allow' -or ($r.FileSystemRights -band $full) -ne $full) { return 'acl_others' }
  return $null
}
$item = Get-Item -LiteralPath $dir -Force
if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { 'folder_link'; exit 0 }
$owner = $item.GetAccessControl('Owner')
if ($owner.GetOwner($sid).Value -ne $me.Value) { $owner.SetOwner($me); $item.SetAccessControl($owner) }
$acl = $item.GetAccessControl('Access')
$acl.SetAccessRuleProtection($true, $false)
foreach ($rule in @($acl.GetAccessRules($true, $false, $sid))) { [void]$acl.RemoveAccessRuleAll($rule) }
$inherit = [System.Security.AccessControl.InheritanceFlags]'ContainerInherit, ObjectInherit'
$acl.AddAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule($me, $full, $inherit, 'None', 'Allow')))
$item.SetAccessControl($acl)
$bad = Only-Me $dir $true
if ($bad) { $bad; exit 0 }
foreach ($file in @(Get-ChildItem -LiteralPath $dir -Force -File)) {
  if ($file.Attributes -band [System.IO.FileAttributes]::ReparsePoint) { 'file_not_plain'; exit 0 }
  $fo = $file.GetAccessControl('Owner')
  if ($fo.GetOwner($sid).Value -ne $me.Value) { $fo.SetOwner($me); $file.SetAccessControl($fo) }
  $fa = $file.GetAccessControl('Access')
  foreach ($rule in @($fa.GetAccessRules($true, $false, $sid))) { [void]$fa.RemoveAccessRuleAll($rule) }
  $fa.SetAccessRuleProtection($false, $false)
  $file.SetAccessControl($fa)
  $bad = Only-Me $file.FullName $false
  if ($bad) { $bad; exit 0 }
}
'OK'
''';

  static Future<String?> _ownerOnlyWindows(String dir) async {
    final r = await Process.run(
      'powershell',
      ['-NoProfile', '-NonInteractive', '-Command', _windowsScript],
      environment: {'NEOPBX_LOG_DIR': dir},
    );
    final out = '${r.stdout}'.trim();
    if (r.exitCode != 0) return 'acl_error';
    if (out == 'OK') return null;
    return RegExp(r'^[a-z_]{1,32}$').hasMatch(out) ? out : 'acl_error';
  }

  /// A line the last run could not finish (a full disk) goes, so the next
  /// one starts on a line of its own.
  void _dropUnfinishedLine() {
    final file = File(setup.path);
    if (!file.existsSync()) return;
    final raf = file.openSync(mode: FileMode.append);
    try {
      final length = raf.lengthSync();
      if (length == 0) return;
      final from = length > 4096 ? length - 4096 : 0;
      raf.setPositionSync(from);
      final tail = raf.readSync(length - from);
      if (tail.last == 0x0a) return;
      final lastBreak = tail.lastIndexOf(0x0a);
      raf.truncateSync(lastBreak < 0 ? (from == 0 ? 0 : from) : from + lastBreak + 1);
    } finally {
      raf.closeSync();
    }
  }

  bool write(String line) {
    try {
      final bytes = utf8.encode('$line\n');
      if (bytes.length > setup.maxBytes) return true;
      final file = File(setup.path);
      final type = FileSystemEntity.typeSync(setup.path, followLinks: false);
      if (type != FileSystemEntityType.notFound && type != FileSystemEntityType.file) return false;
      if (type == FileSystemEntityType.file && file.lengthSync() + bytes.length > setup.maxBytes) _rotate();
      if (!file.existsSync()) {
        file.createSync(exclusive: true);
        // Before anything is in it: the account's alone.
        if (!setup.windows && !_private(setup.path, '600')) return false;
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
/// and code, keeping what handled them before, also when logging fails.
void startAppLog(String? directory) {
  if (directory == null) return;
  final log = appLog = AppLog('$directory${Platform.pathSeparator}logs');
  final flutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    try {
      log.log('error', errorFields(details.exception, where: details.library));
    } on Object {
      // The handler from before runs all the same.
    }
    flutterError?.call(details);
  };
  final platformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    try {
      log.log('error', errorFields(error));
    } on Object {
      // The handler from before runs all the same.
    }
    return platformError?.call(error, stack) ?? false;
  };
}
