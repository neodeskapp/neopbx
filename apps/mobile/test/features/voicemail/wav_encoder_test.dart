import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/events/live_events.dart';
import 'package:neopbx/features/voicemail/voicemail_models.dart';
import 'package:neopbx/features/voicemail/voicemail_repository.dart';
import 'package:neopbx/features/voicemail/wav_encoder.dart';

void main() {
  group('WAV encoder and metering', () {
    test('encodes a valid 16 kHz mono 16-bit RIFF WAVE header and round-trips duration', () {
      // 1.5 seconds of 16 kHz mono 16-bit PCM = 48000 bytes.
      final pcm = Uint8List(48000);
      for (var i = 0; i < pcm.length; i++) {
        pcm[i] = i & 0xff;
      }
      final wav = encodePcm16Wav(pcm, sampleRate: 16000, channels: 1);
      expect(wav.length, 44 + pcm.length);
      expect(ascii.decode(wav.sublist(0, 4)), 'RIFF');
      expect(ascii.decode(wav.sublist(8, 12)), 'WAVE');
      expect(ascii.decode(wav.sublist(12, 16)), 'fmt ');
      expect(ascii.decode(wav.sublist(36, 40)), 'data');

      final header = ByteData.sublistView(wav, 0, 44);
      expect(header.getUint32(4, Endian.little), 36 + pcm.length);
      expect(header.getUint16(20, Endian.little), 1); // PCM
      expect(header.getUint16(22, Endian.little), 1); // mono
      expect(header.getUint32(24, Endian.little), 16000); // sample rate
      expect(header.getUint32(28, Endian.little), 32000); // byte rate
      expect(header.getUint16(32, Endian.little), 2); // block align
      expect(header.getUint16(34, Endian.little), 16); // bits per sample
      expect(header.getUint32(40, Endian.little), pcm.length);
      expect(wav.sublist(44), pcm);

      expect(wavDuration(wav), const Duration(milliseconds: 1500));
    });

    test('wavDuration returns zero for malformed or truncated bytes', () {
      expect(wavDuration(Uint8List(0)), Duration.zero);
      expect(wavDuration(Uint8List(20)), Duration.zero);
      expect(
        wavDuration(Uint8List.fromList(ascii.encode('NOT_A_WAV_HEADER_PADDING_BYTES_01234567890123'))),
        Duration.zero,
      );
    });

    test('pcm16Level reports silence as 0 and scales loud audio between 0 and 1', () {
      expect(pcm16Level(Uint8List(0)), 0.0);
      expect(pcm16Level(Uint8List(320)), 0.0);

      final quiet = Uint8List(320);
      final quietView = ByteData.sublistView(quiet);
      for (var i = 0; i < 160; i++) {
        quietView.setInt16(i * 2, (math.sin(i * 0.2) * 2000).round(), Endian.little);
      }
      final loud = Uint8List(320);
      final loudView = ByteData.sublistView(loud);
      for (var i = 0; i < 160; i++) {
        loudView.setInt16(i * 2, (math.sin(i * 0.2) * 28000).round(), Endian.little);
      }
      final qLevel = pcm16Level(quiet);
      final lLevel = pcm16Level(loud);
      expect(qLevel, greaterThan(0.05));
      expect(lLevel, greaterThan(qLevel));
      expect(lLevel, lessThanOrEqualTo(1.0));
    });

    test('buildMultipartFileBody produces a valid multipart payload with exact binary bytes', () {
      final payload = Uint8List.fromList([0x52, 0x49, 0x46, 0x46, 0x00, 0xff]);
      final body = buildMultipartFileBody(
        fieldName: 'file',
        filename: 'greeting.wav',
        contentType: 'audio/wav',
        bytes: payload,
        boundary: 'test-boundary',
      );
      expect(body.contentType, 'multipart/form-data; boundary=test-boundary');
      final text = latin1.decode(body.bytes);
      expect(text, startsWith('--test-boundary\r\n'));
      expect(text, contains('Content-Disposition: form-data; name="file"; filename="greeting.wav"\r\n'));
      expect(text, contains('Content-Type: audio/wav\r\n\r\n'));
      expect(text, endsWith('\r\n--test-boundary--\r\n'));
      expect(body.bytes, containsAllInOrder(payload));
    });
  });

  group('Voicemail formatting and validation', () {
    test('formats outside numbers and extensions per Quiet README', () {
      expect(formatCallerNumber('+493023125417'), '+49 30 23125 417');
      expect(formatCallerNumber('03023125234'), '030 23125 234');
      expect(formatCallerNumber('202'), '202');
      expect(formatCallerNumber(''), '');
    });

    test('formats durations as mm:ss with leading zeros', () {
      expect(formatVoicemailDuration(Duration.zero), '00:00');
      expect(formatVoicemailDuration(const Duration(seconds: 24)), '00:24');
      expect(formatVoicemailDuration(const Duration(minutes: 3, seconds: 18)), '03:18');
      expect(formatVoicemailDuration(const Duration(seconds: -5)), '00:00');
    });

    test('formats timestamps with Today, Yesterday, or date and no dot separator', () {
      final now = DateTime(2026, 12, 7, 11, 0);
      final todayMsg = DateTime(2026, 12, 7, 9, 19);
      final yesterdayMsg = DateTime(2026, 12, 6, 16, 27);
      final olderMsg = DateTime(2026, 12, 2, 13, 32);

      final todayText = formatVoicemailWhen(
        todayMsg,
        now: now,
        todayLabel: 'Today',
        yesterdayLabel: 'Yesterday',
        locale: 'en',
      );
      final yesterdayText = formatVoicemailWhen(
        yesterdayMsg,
        now: now,
        todayLabel: 'Today',
        yesterdayLabel: 'Yesterday',
        locale: 'en',
      );
      final olderText = formatVoicemailWhen(
        olderMsg,
        now: now,
        todayLabel: 'Today',
        yesterdayLabel: 'Yesterday',
        locale: 'en',
      );

      expect(todayText, 'Today, 09:19');
      expect(yesterdayText, 'Yesterday, 16:27');
      expect(olderText, contains('13:32'));
      expect(todayText, isNot(contains('·')));
      expect(yesterdayText, isNot(contains('·')));
      expect(olderText, isNot(contains('·')));
    });

    test('validates PIN shape as 4 to 12 digits only', () {
      expect(isValidPinShape('4829'), isTrue);
      expect(isValidPinShape('123456789012'), isTrue);
      expect(isValidPinShape('123'), isFalse);
      expect(isValidPinShape('1234567890123'), isFalse);
      expect(isValidPinShape('12ab'), isFalse);
      expect(isValidPinShape('12 34'), isFalse);
    });

    test('detects live events that signal voicemail changes', () {
      expect(isVoicemailLiveEvent(const LiveMessage(LiveMessage.resync, null, {})), isTrue);
      expect(isVoicemailLiveEvent(const LiveMessage('voicemail.message_created', null, {})), isTrue);
      expect(
        isVoicemailLiveEvent(
          const LiveMessage('call.ended', null, {
            'call': {'id': 'c1', 'outcome': 'voicemail'},
          }),
        ),
        isTrue,
      );
      expect(
        isVoicemailLiveEvent(
          const LiveMessage('call.ended', null, {
            'call': {'id': 'c2', 'outcome': 'answered'},
          }),
        ),
        isFalse,
      );
      expect(isVoicemailLiveEvent(const LiveMessage('call.ringing', null, {})), isFalse);
    });
  });
}
