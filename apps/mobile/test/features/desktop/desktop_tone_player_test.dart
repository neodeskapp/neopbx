import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/calls/call_tones.dart';
import 'package:neopbx/features/desktop/desktop_tone_player.dart';
import 'package:neopbx/features/settings/call_audio_service.dart';

class _Recorder implements SoundPlayer {
  final played = <(String, bool)>[];
  int stops = 0;

  @override
  Future<void> play(String path, {required bool loop}) async => played.add((path, loop));

  @override
  Future<void> stop() async => stops++;
}

/// A program that ends when told, as paplay ends after its file.
class _FakeProcess implements Process {
  final _exit = Completer<int>();
  bool killed = false;

  void finish() {
    if (!_exit.isCompleted) _exit.complete(0);
  }

  @override
  Future<int> get exitCode => _exit.future;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    killed = true;
    finish();
    return true;
  }

  @override
  Stream<List<int>> get stdout => const Stream.empty();

  @override
  Stream<List<int>> get stderr => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Waits until [done] holds, at most two seconds: the machine may be busy.
Future<void> _until(bool Function() done) async {
  final end = DateTime.now().add(const Duration(seconds: 2));
  while (!done() && DateTime.now().isBefore(end)) {
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}

void main() {
  late Directory dir;
  setUp(() async => dir = await Directory.systemTemp.createTemp('neopbx-tones-test'));
  tearDown(() async {
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  test('plays the phone app\'s tones as WAV files, looping ringing and ring-back', () async {
    final sound = _Recorder();
    final tones = DesktopTonePlayer(sound, folder: () async => dir);
    await tones.playRingback();
    expect(sound.played.single.$2, isTrue);
    final wav = File(sound.played.single.$1);
    expect(wav.existsSync(), isTrue);
    expect(String.fromCharCodes(wav.readAsBytesSync().take(4)), 'RIFF');

    // Stopping another tone leaves ring-back alone.
    await tones.stopRingtone();
    expect(sound.stops, 0);
    await tones.stopRingback();
    expect(sound.stops, 1);

    await tones.playRingtone(RingToneChoice.classic);
    expect(sound.played.last.$1, endsWith('ring_classic.wav'));
    expect(sound.played.last.$2, isTrue);
    await tones.playTestTone();
    expect(sound.played.last.$2, isFalse);

    await tones.dispose();
    expect(dir.existsSync(), isFalse, reason: 'the tone files go with the player');
  });

  test('the call-waiting tone loops quietly: 425 Hz twice 0.2 s, then 5 s of quiet (#1289)', () async {
    final sound = _Recorder();
    final tones = DesktopTonePlayer(sound, folder: () async => dir);
    await tones.playCallWaiting();
    expect(sound.played.single.$1, endsWith('call_waiting.wav'));
    expect(sound.played.single.$2, isTrue, reason: 'repeated while the second call rings');
    await tones.stopRingtone();
    expect(sound.stops, 0, reason: 'stopping another tone leaves it alone');
    await tones.stopCallWaiting();
    expect(sound.stops, 1);

    final wav = CallToneGenerator.callWaitingWav();
    final samples = ByteData.sublistView(wav, 44);
    double peak(double from, double to) {
      var p = 0;
      for (
        var i = (from * CallToneGenerator.sampleRate).round();
        i < (to * CallToneGenerator.sampleRate).round();
        i++
      ) {
        p = math.max(p, samples.getInt16(i * 2, Endian.little).abs());
      }
      return p / 32768;
    }

    expect(samples.lengthInBytes ~/ 2, 5600 * CallToneGenerator.sampleRate ~/ 1000);
    expect(peak(0.05, 0.15), inInclusiveRange(0.05, 0.15), reason: 'first beep, quiet under the call');
    expect(peak(0.22, 0.38), 0, reason: 'the gap');
    expect(peak(0.45, 0.55), greaterThan(0.05), reason: 'second beep');
    expect(peak(0.65, 5.6), 0, reason: 'then quiet');
    await tones.dispose();
  });

  test('a stop while the tone file is still being written keeps the ringer silent', () async {
    final sound = _Recorder();
    final folder = Completer<Directory>();
    final tones = DesktopTonePlayer(sound, folder: () => folder.future);
    // The call rings, and its caller gives up before the first ring's file
    // is on disk.
    final ringing = tones.playRingtone(RingToneChoice.classic);
    await tones.stopRingtone();
    folder.complete(dir);
    await ringing;
    expect(sound.played, isEmpty, reason: 'no ringer left playing after the call went');
    expect(tones.playing, isNull);
  });

  test('Linux: the first player there is, again and again while it loops, until stopped', () async {
    final started = <String>[];
    final processes = <_FakeProcess>[];
    final player = LinuxSoundPlayer(
      start: (exe, args) async {
        started.add(exe);
        if (exe == 'paplay') throw const ProcessException('paplay', [], 'not found');
        final p = _FakeProcess();
        processes.add(p);
        return p;
      },
    );
    await player.play('/tmp/ring.wav', loop: true);
    await _until(() => started.length >= 2);
    expect(started, ['paplay', 'pw-play']);
    processes.single.finish();
    await _until(() => started.length >= 3);
    expect(started.last, 'pw-play', reason: 'it plays again, with the player it found');
    expect(processes, hasLength(2));

    await player.stop();
    expect(processes.last.killed, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(processes, hasLength(2), reason: 'stopped means no next round');
  });
}
