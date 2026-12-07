import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/platform/recording_audio.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('org.neopbx.app/recording_audio_test');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('PlatformRecordingAudioPlayer loads, plays, seeks, switches route and stops over its channel', () async {
    final calls = <MethodCall>[];
    var playing = false;
    var posMs = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      switch (call.method) {
        case 'load':
          posMs = 0;
          playing = false;
          return {'durationMs': 12000};
        case 'play':
          playing = true;
          return null;
        case 'pause':
          playing = false;
          return null;
        case 'seek':
          posMs = ((call.arguments as Map<Object?, Object?>)['positionMs']! as num).toInt();
          return null;
        case 'setRoute':
          return null;
        case 'position':
          return {'positionMs': posMs, 'durationMs': 12000, 'playing': playing};
        case 'stop':
          playing = false;
          posMs = 0;
          return null;
      }
      return null;
    });

    final player = PlatformRecordingAudioPlayer(channel: channel, pollInterval: const Duration(hours: 1));
    addTearDown(player.dispose);

    await player.load('rec-1', Uint8List.fromList([1, 2, 3, 4]));
    expect(player.state.recordingId, 'rec-1');
    expect(player.state.duration, const Duration(seconds: 12));
    expect(player.state.route, AudioOutputRoute.earpiece);

    await player.setRoute(AudioOutputRoute.speaker);
    expect(player.state.route, AudioOutputRoute.speaker);
    expect(calls.last.method, 'setRoute');
    expect(calls.last.arguments, {'speaker': true});

    await player.play();
    expect(player.state.isPlaying, isTrue);

    await player.seek(const Duration(seconds: 5));
    expect(player.state.position, const Duration(seconds: 5));

    await player.pause();
    expect(player.state.isPlaying, isFalse);

    await player.stop();
    expect(player.state.recordingId, isNull);
  });

  test('PlatformRecordingAudioPlayer reports a load error cleanly', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async => throw PlatformException(code: 'load_failed', message: 'bad wav'),
    );
    final player = PlatformRecordingAudioPlayer(channel: channel);
    addTearDown(player.dispose);
    await player.load('rec-bad', Uint8List.fromList([0]));
    expect(player.state.error, 'bad wav');
    expect(player.state.isPlaying, isFalse);
  });
}
