import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/voicemail/voicemail_audio_platform.dart';
import 'package:neopbx/features/voicemail/voicemail_player.dart';
import 'package:neopbx/features/voicemail/wav_encoder.dart';

class _RealLoopbackHttpOverrides extends HttpOverrides {}

class _JustAudioChannelFake {
  _JustAudioChannelFake() {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(_audioSessionChannel, (call) async => null);
    messenger.setMockMethodCallHandler(_mainChannel, (call) async {
      switch (call.method) {
        case 'init':
          final args = call.arguments as Map<Object?, Object?>;
          final id = args['id']! as String;
          _bindPlayer(id);
          return null;
        case 'disposePlayer':
          final args = call.arguments as Map<Object?, Object?>;
          final id = args['id']! as String;
          disposedPlayers.add(id);
          _unbindPlayer(id);
          return <String, Object?>{};
        case 'disposeAllPlayers':
          for (final id in [..._activePlayers]) {
            _unbindPlayer(id);
          }
          return <String, Object?>{};
        default:
          return <String, Object?>{};
      }
    });
  }

  static const _mainChannel = MethodChannel('com.ryanheise.just_audio.methods');
  static const _audioSessionChannel = MethodChannel('com.ryanheise.audio_session');

  final List<Uri> loadedUris = [];
  final List<double> speeds = [];
  final List<String> disposedPlayers = [];
  final Set<String> _activePlayers = {};
  final Map<String, MockStreamHandlerEventSink> _eventSinks = {};

  void _bindPlayer(String id) {
    _activePlayers.add(id);
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(MethodChannel('com.ryanheise.just_audio.methods.$id'), (call) async {
      switch (call.method) {
        case 'load':
          final args = call.arguments as Map<Object?, Object?>;
          final source = args['audioSource']! as Map<Object?, Object?>;
          final uriString = _extractUri(source);
          if (uriString != null) {
            loadedUris.add(Uri.parse(uriString));
          }
          _eventSinks[id]?.success(<String, Object?>{
            'processingState': 3, // ProcessingStateMessage.ready
            'updatePosition': 0,
            'bufferedPosition': 2000000,
            'duration': 2000000,
            'updateTime': DateTime.now().millisecondsSinceEpoch,
            'currentIndex': 0,
          });
          return <String, Object?>{'duration': 2000000};
        case 'setSpeed':
          final args = call.arguments as Map<Object?, Object?>;
          speeds.add((args['speed']! as num).toDouble());
          return <String, Object?>{};
        default:
          return <String, Object?>{};
      }
    });
    messenger.setMockStreamHandler(
      EventChannel('com.ryanheise.just_audio.events.$id'),
      MockStreamHandler.inline(
        onListen: (arguments, events) => _eventSinks[id] = events,
        onCancel: (arguments) => _eventSinks.remove(id),
      ),
    );
    messenger.setMockStreamHandler(
      EventChannel('com.ryanheise.just_audio.data.$id'),
      MockStreamHandler.inline(onListen: (arguments, events) {}),
    );
  }

  void completeLatest() {
    final sink = _eventSinks.values.lastOrNull;
    sink?.success(<String, Object?>{
      'processingState': 4, // ProcessingStateMessage.completed
      'updatePosition': 2000000,
      'bufferedPosition': 2000000,
      'duration': 2000000,
      'updateTime': DateTime.now().millisecondsSinceEpoch,
      'currentIndex': 0,
    });
  }

  void _unbindPlayer(String id) {
    _activePlayers.remove(id);
    _eventSinks.remove(id);
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger
      ..setMockMethodCallHandler(MethodChannel('com.ryanheise.just_audio.methods.$id'), null)
      ..setMockStreamHandler(EventChannel('com.ryanheise.just_audio.events.$id'), null)
      ..setMockStreamHandler(EventChannel('com.ryanheise.just_audio.data.$id'), null);
  }

  String? _extractUri(Map<Object?, Object?> source) {
    final direct = source['uri'];
    if (direct is String) return direct;
    final children = source['children'];
    if (children is List<Object?>) {
      for (final child in children) {
        if (child is Map<Object?, Object?>) {
          final found = _extractUri(child);
          if (found != null) return found;
        }
      }
    }
    return null;
  }

  void dispose() {
    for (final id in [..._activePlayers]) {
      _unbindPlayer(id);
    }
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(_mainChannel, null)
      ..setMockMethodCallHandler(_audioSessionChannel, null);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('JustAudioVoicemailPlayer serves WAV from RAM, wipes bytes, and closes loopback server on stop', () async {
    final channelFake = _JustAudioChannelFake();
    final platform = FakeVoicemailAudioPlatform();
    final player = JustAudioVoicemailPlayer(platform);
    addTearDown(() async {
      await player.dispose();
      await platform.dispose();
      channelFake.dispose();
    });

    final pcm = Uint8List.fromList(List<int>.generate(4000, (i) => (i % 251) + 1));
    final wav = encodePcm16Wav(pcm);
    await player.loadBytes('msg:v1', wav);

    final backing = player.debugSourceBytes;
    expect(backing, isNotNull);
    expect(backing!.any((b) => b != 0), isTrue);
    expect(channelFake.loadedUris, hasLength(1));

    // Fetch WAV header directly from just_audio's loopback HTTP proxy to prove in-memory range serving.
    final loopbackUri = channelFake.loadedUris.single;
    await HttpOverrides.runWithHttpOverrides(() async {
      final client = HttpClient()..connectionTimeout = const Duration(milliseconds: 500);
      try {
        final req = await client.getUrl(loopbackUri);
        req.persistentConnection = false;
        req.headers.set(HttpHeaders.rangeHeader, 'bytes=0-11');
        final resp = await req.close();
        final headerBytes = await resp.fold<List<int>>(<int>[], (acc, chunk) => acc..addAll(chunk));
        expect(resp.statusCode, HttpStatus.partialContent);
        expect(ascii.decode(headerBytes.sublist(0, 4)), 'RIFF');
        expect(ascii.decode(headerBytes.sublist(8, 12)), 'WAVE');

        // Stopping wipes the backing buffer in place and disposes AudioPlayer, closing the 127.0.0.1 listener.
        await player.stop();
        expect(backing.every((b) => b == 0), isTrue);
        expect(player.debugSourceBytes, isNull);
        expect(player.current.sourceKey, isNull);
        expect(channelFake.disposedPlayers, hasLength(1));
        await expectLater(client.getUrl(loopbackUri), throwsA(isA<SocketException>()));
      } finally {
        client.close(force: true);
      }
    }, _RealLoopbackHttpOverrides());

    // Disposing also zeroes any loaded buffer in place.
    await player.loadBytes('msg:v2', wav);
    final backing2 = player.debugSourceBytes!;
    expect(backing2.any((b) => b != 0), isTrue);
    await player.dispose();
    expect(backing2.every((b) => b == 0), isTrue);
  });

  test('JustAudioVoicemailPlayer manages earpiece proximity, speed, Bluetooth fallback, and completion', () async {
    final channelFake = _JustAudioChannelFake();
    final platform = FakeVoicemailAudioPlatform();
    final player = JustAudioVoicemailPlayer(platform);
    addTearDown(() async {
      await player.dispose();
      await platform.dispose();
      channelFake.dispose();
    });
    await Future<void>.delayed(Duration.zero);

    expect(player.current.activeRoute.kind, VoicemailAudioRouteKind.earpiece);
    final wav = encodePcm16Wav(Uint8List(16000));
    await player.loadBytes('msg:v1', wav);
    expect(platform.proximityEnabled, isFalse);

    await player.play();
    expect(player.current.isPlaying, isTrue);
    expect(platform.proximityEnabled, isTrue);
    expect(platform.keepAliveActive, isTrue);

    await player.setSpeed(1.5);
    expect(player.current.speed, 1.5);
    expect(channelFake.speeds.last, 1.5);

    await player.setAudioRoute(VoicemailAudioRoute.speakerId);
    expect(player.current.activeRoute.kind, VoicemailAudioRouteKind.speaker);
    expect(platform.proximityEnabled, isFalse);
    expect(platform.keepAliveActive, isTrue);

    platform.setBluetoothConnected(true, name: 'Jabra Evolve2');
    await Future<void>.delayed(Duration.zero);
    final bt = player.current.routes.firstWhere((r) => r.kind == VoicemailAudioRouteKind.bluetooth);
    await player.setAudioRoute(bt.id);
    expect(platform.proximityEnabled, isFalse);

    platform.setBluetoothConnected(false);
    await Future<void>.delayed(Duration.zero);
    expect(player.current.activeRoute.kind, VoicemailAudioRouteKind.earpiece);
    expect(platform.proximityEnabled, isTrue);

    channelFake.completeLatest();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(player.current.status, VoicemailPlaybackStatus.completed);
    expect(platform.proximityEnabled, isFalse);
    expect(platform.keepAliveActive, isFalse);
  });
  test('defaults to earpiece and cycles speeds 1x, 1.5x, 2x', () async {
    final platform = FakeVoicemailAudioPlatform();
    final player = FakeVoicemailAudioPlayer(platform);
    addTearDown(() async {
      await player.dispose();
      await platform.dispose();
    });
    await Future<void>.delayed(Duration.zero);

    expect(player.current.activeRoute.kind, VoicemailAudioRouteKind.earpiece);
    expect(player.current.speed, 1.0);
    expect(formatVoicemailSpeed(1.0), '1×');

    await player.setSpeed(nextVoicemailSpeed(player.current.speed));
    expect(player.current.speed, 1.5);
    expect(formatVoicemailSpeed(player.current.speed), '1.5×');

    await player.setSpeed(nextVoicemailSpeed(player.current.speed));
    expect(player.current.speed, 2.0);
    expect(formatVoicemailSpeed(player.current.speed), '2×');

    await player.setSpeed(nextVoicemailSpeed(player.current.speed));
    expect(player.current.speed, 1.0);
  });

  test('enables proximity and keep-alive only while playing on earpiece', () async {
    final platform = FakeVoicemailAudioPlatform();
    final player = FakeVoicemailAudioPlayer(platform);
    addTearDown(() async {
      await player.dispose();
      await platform.dispose();
    });
    await Future<void>.delayed(Duration.zero);

    final wav = encodePcm16Wav(Uint8List(32000));
    await player.loadBytes('msg:v1', wav, fallbackDuration: const Duration(seconds: 24));
    expect(platform.proximityEnabled, isFalse);
    expect(platform.keepAliveActive, isFalse);

    await player.play();
    expect(platform.proximityEnabled, isTrue);
    expect(platform.keepAliveActive, isTrue);

    // Switching to speaker disables proximity while keeping background playback alive.
    await player.setAudioRoute(VoicemailAudioRoute.speakerId);
    expect(player.current.activeRoute.kind, VoicemailAudioRouteKind.speaker);
    expect(platform.proximityEnabled, isFalse);
    expect(platform.keepAliveActive, isTrue);

    // Switching back to earpiece re-enables proximity.
    await player.setAudioRoute(VoicemailAudioRoute.earpieceId);
    expect(platform.proximityEnabled, isTrue);

    // Holding near the ear updates state; pausing turns off proximity and keep-alive.
    platform.setProximityNear(true);
    await Future<void>.delayed(Duration.zero);
    expect(player.current.proximityNear, isTrue);

    await player.pause();
    expect(platform.proximityEnabled, isFalse);
    expect(platform.keepAliveActive, isFalse);

    // Completing playback also releases proximity and keep-alive.
    await player.play();
    expect(platform.proximityEnabled, isTrue);
    await player.completePlayback();
    expect(platform.proximityEnabled, isFalse);
    expect(platform.keepAliveActive, isFalse);
  });

  test('routes to Bluetooth when connected and falls back to earpiece on disconnect', () async {
    final platform = FakeVoicemailAudioPlatform();
    final player = FakeVoicemailAudioPlayer(platform);
    addTearDown(() async {
      await player.dispose();
      await platform.dispose();
    });
    await Future<void>.delayed(Duration.zero);

    expect(player.current.hasBluetooth, isFalse);
    platform.setBluetoothConnected(true, name: 'Jabra Evolve2');
    await Future<void>.delayed(Duration.zero);
    expect(player.current.hasBluetooth, isTrue);

    final bt = player.current.routes.firstWhere((r) => r.kind == VoicemailAudioRouteKind.bluetooth);
    expect(bt.name, 'Jabra Evolve2');

    await player.loadBytes('msg:v1', encodePcm16Wav(Uint8List(16000)));
    await player.play();
    expect(platform.proximityEnabled, isTrue);

    await player.setAudioRoute(bt.id);
    expect(player.current.activeRoute.kind, VoicemailAudioRouteKind.bluetooth);
    expect(platform.proximityEnabled, isFalse);

    // Disconnecting Bluetooth falls back to earpiece and re-enables proximity while playing.
    platform.setBluetoothConnected(false);
    await Future<void>.delayed(Duration.zero);
    expect(player.current.hasBluetooth, isFalse);
    expect(player.current.activeRoute.kind, VoicemailAudioRouteKind.earpiece);
    expect(platform.proximityEnabled, isTrue);
  });

  test('wipes private voicemail audio from RAM on stop and dispose', () async {
    final platform = FakeVoicemailAudioPlatform();
    final player = FakeVoicemailAudioPlayer(platform);
    addTearDown(() async {
      await platform.dispose();
    });

    final wav = encodePcm16Wav(Uint8List(32000));
    await player.loadBytes('msg:v1', wav);
    expect(player.hasBytesInMemory, isTrue);

    await player.stop();
    expect(player.hasBytesInMemory, isFalse);
    expect(player.current.sourceKey, isNull);

    await player.loadBytes('msg:v2', wav);
    expect(player.hasBytesInMemory, isTrue);

    await player.dispose();
    expect(player.hasBytesInMemory, isFalse);
  });
}
