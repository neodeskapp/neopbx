import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

/// The desktop app's log: one line per event in `logs/neopbx.log` in the
/// app's folder (`desktopAppDirectory`), so a report from a person's
/// computer says what happened. It rotates at [maxBytes] and keeps
/// [keep] older files.
///
/// Nothing that names a person or opens an account goes in: values under
/// keys that sound like a token, password, secret, number, name, address or
/// mail are dropped, and what still looks like a token (long base64 or a
/// JWT), a phone number or a mail address in any text is replaced
/// (`scrubLogText`). Call sites log what happened, not who.
class AppLog {
  AppLog(this.directory, {this.maxBytes = 1024 * 1024, this.keep = 3, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final String directory;
  final int maxBytes;
  final int keep;
  final DateTime Function() _clock;
  Future<void> _writing = Future.value();

  String get path => '$directory${Platform.pathSeparator}neopbx.log';

  /// Writes [event] with [fields], one line, in the order of the calls.
  Future<void> log(String event, [Map<String, Object?> fields = const {}]) {
    final line = '${_clock().toUtc().toIso8601String()} ${scrubLogText(event)}${_fields(fields)}\n';
    return _writing = _writing.then((_) => _write(line)).catchError((Object _) {});
  }

  Future<void> _write(String line) async {
    final dir = Directory(directory);
    if (!dir.existsSync()) dir.createSync(recursive: true);
    final file = File(path);
    if (file.existsSync() && file.lengthSync() + line.length > maxBytes) _rotate();
    await file.writeAsString(line, mode: FileMode.append, flush: true);
  }

  void _rotate() {
    for (var i = keep - 1; i >= 1; i--) {
      final older = File('$path.$i');
      if (older.existsSync()) older.renameSync('$path.${i + 1}');
    }
    final over = File('$path.${keep + 1}');
    if (over.existsSync()) over.deleteSync();
    File(path).renameSync('$path.1');
  }

  static final _secretKey = RegExp(
    r'token|password|passwd|secret|authorization|cookie|session|key|sip|number|phone|name|caller|address|mail|user',
    caseSensitive: false,
  );

  String _fields(Map<String, Object?> fields) {
    if (fields.isEmpty) return '';
    final parts = <String>[];
    fields.forEach((k, v) {
      parts.add(_secretKey.hasMatch(k) ? '$k=<dropped>' : '$k=${scrubLogText('$v')}');
    });
    return ' ${parts.join(' ')}';
  }
}

/// [text] without what looks like a token, a phone number or a mail address.
String scrubLogText(String text) => text
    .replaceAll(RegExp(r'eyJ[A-Za-z0-9_-]+\.[A-Za-z0-9_-]+\.[A-Za-z0-9_-]*'), '<token>')
    .replaceAll(RegExp(r'[A-Za-z0-9+/_=-]{24,}'), '<token>')
    .replaceAll(RegExp(r'[\w.+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}'), '<mail>')
    // Six digits or more, with single spaces, dashes, slashes or brackets
    // between them: a phone number, not a version or a screen size.
    .replaceAll(RegExp(r'(?<![\w.])\+?\d(?:[ \-/()]?\d){5,}(?![\w.])'), '<number>');

/// The app's log, null on a phone or where the system names no app folder.
AppLog? appLog;

/// Starts [appLog] and writes the uncaught errors into it, keeping what
/// handled them before.
void startAppLog(String? directory) {
  if (directory == null) return;
  final log = appLog = AppLog('$directory${Platform.pathSeparator}logs');
  final flutterError = FlutterError.onError;
  FlutterError.onError = (details) {
    unawaited(log.log('error', {'what': details.exceptionAsString(), 'where': details.library}));
    flutterError?.call(details);
  };
  final platformError = PlatformDispatcher.instance.onError;
  PlatformDispatcher.instance.onError = (error, stack) {
    unawaited(log.log('error', {'what': '$error'}));
    return platformError?.call(error, stack) ?? false;
  };
}
