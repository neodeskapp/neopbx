import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../calls/call_tones.dart';
import '../settings/call_audio_service.dart';

/// Plays a WAV file through the system's own player: no audio engine of
/// the app's (the call's audio is the call engine's).
abstract interface class SoundPlayer {
  /// Plays [path], over and over with [loop], until [stop].
  Future<void> play(String path, {required bool loop});

  Future<void> stop();
}

/// Windows: `PlaySound` in the runner (`windows/runner/desktop_sound.cpp`).
class WindowsSoundPlayer implements SoundPlayer {
  const WindowsSoundPlayer([MethodChannel? channel]) : _channel = channel ?? defaultChannel;

  static const defaultChannel = MethodChannel('org.neopbx.app/desktop_sound');
  final MethodChannel _channel;

  @override
  Future<void> play(String path, {required bool loop}) async {
    try {
      await _channel.invokeMethod<void>('play', {'path': path, 'loop': loop});
    } on MissingPluginException {
      // A host without the runner: silent.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // As above.
    }
  }
}

/// Starts a program.
typedef ProcessStarter = Future<Process> Function(String executable, List<String> arguments);

/// Linux: PulseAudio's or PipeWire's player (`paplay`, `pw-play`), else
/// ALSA's (`aplay`), the first one there is.
class LinuxSoundPlayer implements SoundPlayer {
  LinuxSoundPlayer({ProcessStarter? start, this.players = const ['paplay', 'pw-play', 'aplay']})
    : _start = start ?? Process.start;

  final ProcessStarter _start;
  final List<String> players;
  Process? _process;
  int _generation = 0;
  String? _found;

  Future<Process?> _launch(String path) async {
    final known = _found;
    for (final p in known != null ? [known] : players) {
      try {
        final process = await _start(p, [path]);
        _found = p;
        return process;
      } on ProcessException {
        // Not installed: the next one.
      }
    }
    return null;
  }

  @override
  Future<void> play(String path, {required bool loop}) async {
    await stop();
    final generation = ++_generation;
    Future<void> once() async {
      final process = await _launch(path);
      if (process == null || generation != _generation) {
        process?.kill();
        return;
      }
      _process = process;
      unawaited(process.stdout.drain<void>());
      unawaited(process.stderr.drain<void>());
      await process.exitCode;
      if (loop && generation == _generation) await once();
    }

    unawaited(once());
  }

  @override
  Future<void> stop() async {
    _generation++;
    _process?.kill();
    _process = null;
  }
}

/// [CallTonePlayer] on Windows and Linux: ring-back while the other side
/// rings, the ring tone of Settings for an incoming call, the test tone.
/// The tones are the phone app's (`CallToneGenerator`), written once to the
/// app's temporary folder.
class DesktopTonePlayer implements CallTonePlayer {
  DesktopTonePlayer(this._player, {Future<Directory> Function()? folder})
    : _folder = folder ?? (() => Directory.systemTemp.createTemp('neopbx-tones-'));

  final SoundPlayer _player;
  final Future<Directory> Function() _folder;
  Directory? _dir;
  final Map<String, String> _files = {};
  String? _playing;

  Future<String> _file(String key, Uint8List Function() build) async {
    final known = _files[key];
    if (known != null && File(known).existsSync()) return known;
    final dir = _dir ??= await _folder();
    final file = File('${dir.path}${Platform.pathSeparator}$key.wav');
    await file.writeAsBytes(build(), flush: true);
    return _files[key] = file.path;
  }

  // Counts plays and stops, so a stop that comes while the tone's file is
  // still being written wins over the play it overtook.
  int _generation = 0;

  Future<void> _play(String key, Uint8List Function() build, {required bool loop}) async {
    _playing = key;
    final generation = ++_generation;
    final path = await _file(key, build);
    if (generation != _generation) return;
    await _player.play(path, loop: loop);
  }

  Future<void> _stop(bool Function(String key) which) async {
    final playing = _playing;
    if (playing == null || !which(playing)) return;
    _playing = null;
    _generation++;
    await _player.stop();
  }

  @visibleForTesting
  String? get playing => _playing;

  @override
  Future<void> playRingback() => _play('ringback', CallToneGenerator.ringbackWav, loop: true);

  @override
  Future<void> stopRingback() => _stop((k) => k == 'ringback');

  // The phones' system plays the busy and ended tones; the call engine's
  // audio carries what the phone system sends meanwhile.
  @override
  Future<void> playEndTone(EndTone tone) async {}

  @override
  Future<void> stopEndTone() async {}

  @override
  Future<void> playRingtone(RingToneChoice tone, {bool loop = true}) =>
      _play('ring_${tone.name}', () => CallToneGenerator.ringToneWav(tone), loop: loop);

  @override
  Future<void> stopRingtone() => _stop((k) => k.startsWith('ring_'));

  @override
  Future<void> playCallWaiting() => _play('call_waiting', CallToneGenerator.callWaitingWav, loop: true);

  @override
  Future<void> stopCallWaiting() => _stop((k) => k == 'call_waiting');

  @override
  Future<void> playTestTone() => _play('test_tone', CallToneGenerator.testToneWav, loop: false);

  @override
  Future<void> stopTestTone() => _stop((k) => k == 'test_tone');

  @override
  Future<void> dispose() async {
    _playing = null;
    _generation++;
    await _player.stop();
    try {
      await _dir?.delete(recursive: true);
    } on FileSystemException {
      // Left for the system to clear.
    }
  }
}
