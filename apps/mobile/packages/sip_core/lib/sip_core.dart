/// The native SIP engine of the NeoPBX apps (native/, baresip and libre),
/// reached through FFI.
///
/// The engine runs on its own thread. [SipCore.command] queues a command
/// line (see native/src/sipcore.c); every event comes back as a decoded
/// JSON object on [SipCore.events], in order. The engine tells Dart about a
/// new event by its number through a [NativeCallable.listener], and Dart
/// copies the event out with `sipcore_event`, so no native string crosses
/// threads.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef _StartC = Int32 Function(Pointer<Utf8>, Pointer<Void>, Pointer<Void>);
typedef _StartDart = int Function(Pointer<Utf8>, Pointer<Void>, Pointer<Void>);
typedef _CommandC = Int32 Function(Pointer<Utf8>);
typedef _CommandDart = int Function(Pointer<Utf8>);
typedef _StopC = Void Function();
typedef _StopDart = void Function();
typedef _VersionC = Pointer<Utf8> Function();
typedef _NotifyC = Void Function(Int32);
typedef _SetNotifyC = Void Function(Pointer<NativeFunction<_NotifyC>>);
typedef _SetNotifyDart = void Function(Pointer<NativeFunction<_NotifyC>>);
typedef _EventC = Int32 Function(Uint32, Pointer<Utf8>, Size);
typedef _EventDart = int Function(int, Pointer<Utf8>, int);

/// A command the engine refused to queue.
class SipCoreException implements Exception {
  SipCoreException(this.message);

  final String message;

  @override
  String toString() => 'SipCoreException: $message';
}

/// One engine per process.
class SipCore {
  SipCore._(this._lib)
    : _start = _lib.lookupFunction<_StartC, _StartDart>('sipcore_start'),
      _command = _lib.lookupFunction<_CommandC, _CommandDart>('sipcore_command'),
      _stop = _lib.lookupFunction<_StopC, _StopDart>('sipcore_stop'),
      _setNotify = _lib.lookupFunction<_SetNotifyC, _SetNotifyDart>('sipcore_set_notify'),
      _event = _lib.lookupFunction<_EventC, _EventDart>('sipcore_event');

  /// Loads the engine's library: [path], or the system's name for it next
  /// to the program (libsipcore.so, libsipcore.dylib, sipcore.dll).
  factory SipCore.open([String? path]) {
    final name =
        path ??
        (Platform.isWindows
            ? 'sipcore.dll'
            : Platform.isMacOS || Platform.isIOS
            ? 'libsipcore.dylib'
            : 'libsipcore.so');
    return SipCore._(DynamicLibrary.open(name));
  }

  final DynamicLibrary _lib;
  final _StartDart _start;
  final _CommandDart _command;
  final _StopDart _stop;
  final _SetNotifyDart _setNotify;
  final _EventDart _event;
  final _events = StreamController<Map<String, Object?>>.broadcast();
  NativeCallable<_NotifyC>? _notify;
  int _next = 0;

  /// Every event of the engine, in order.
  Stream<Map<String, Object?>> get events => _events.stream;

  /// The versions of the facade, baresip and libre.
  String get version => _lib.lookupFunction<_VersionC, _VersionC>('sipcore_version')().toDartString();

  /// Starts the engine with a baresip configuration (null for the
  /// defaults).
  void start({String? config}) {
    final cfg = config == null ? nullptr : config.toNativeUtf8();
    try {
      final err = _start(cfg.cast(), nullptr, nullptr);
      if (err != 0) {
        throw SipCoreException('start failed with error $err');
      }
    } finally {
      if (cfg != nullptr) malloc.free(cfg);
    }
    final notify = NativeCallable<_NotifyC>.listener(_read);
    _notify = notify;
    _setNotify(notify.nativeFunction);
    _read(-1);
  }

  /// Queues one command line.
  void command(String line) {
    final p = line.toNativeUtf8();
    try {
      final err = _command(p);
      if (err != 0) {
        throw SipCoreException('command not queued ($err): $line');
      }
    } finally {
      malloc.free(p);
    }
  }

  /// Hangs up, unregisters and stops the engine thread.
  Future<void> stop() async {
    _stop();
    _read(-1);
    _setNotify(nullptr);
    _notify?.close();
    _notify = null;
    await _events.close();
  }

  // Copies every event up to the newest one out of the engine.
  void _read(int index) {
    const size = 65536;
    final buf = malloc<Uint8>(size).cast<Utf8>();
    try {
      for (;;) {
        final n = _event(_next, buf, size);
        if (n < 0) break;
        _next++;
        if (n >= size) continue;
        final json = jsonDecode(buf.toDartString(length: n));
        if (json is Map<String, Object?>) _events.add(json);
      }
    } finally {
      malloc.free(buf);
    }
  }
}
