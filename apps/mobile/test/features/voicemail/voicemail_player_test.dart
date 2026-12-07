import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/features/voicemail/voicemail_audio_platform.dart';
import 'package:neopbx/features/voicemail/voicemail_player.dart';
import 'package:neopbx/features/voicemail/wav_encoder.dart';

void main() {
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
