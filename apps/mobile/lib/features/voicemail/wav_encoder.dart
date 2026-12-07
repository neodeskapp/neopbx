import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import '../../core/api/api_caller.dart';

/// Standard 16 kHz mono 16-bit PCM WAV sample rate used for recorded greetings.
const greetingSampleRate = 16000;

/// Encodes signed 16-bit little-endian PCM [pcmBytes] as a standard RIFF WAVE
/// file accepted by NeoPBX's `media.Convert` (`neopbx-server/audio/wav.go`).
Uint8List encodePcm16Wav(Uint8List pcmBytes, {int sampleRate = greetingSampleRate, int channels = 1}) {
  // Align to whole 16-bit sample frames.
  final frameBytes = channels * 2;
  final dataSize = pcmBytes.length - (pcmBytes.length % frameBytes);
  final out = Uint8List(44 + dataSize);
  final view = ByteData.sublistView(out);

  // RIFF header.
  out.setRange(0, 4, ascii.encode('RIFF'));
  view.setUint32(4, 36 + dataSize, Endian.little);
  out.setRange(8, 12, ascii.encode('WAVE'));

  // fmt chunk (PCM = 1, 16-bit).
  out.setRange(12, 16, ascii.encode('fmt '));
  view.setUint32(16, 16, Endian.little);
  view.setUint16(20, 1, Endian.little);
  view.setUint16(22, channels, Endian.little);
  view.setUint32(24, sampleRate, Endian.little);
  view.setUint32(28, sampleRate * frameBytes, Endian.little);
  view.setUint16(32, frameBytes, Endian.little);
  view.setUint16(34, 16, Endian.little);

  // data chunk.
  out.setRange(36, 40, ascii.encode('data'));
  view.setUint32(40, dataSize, Endian.little);
  if (dataSize > 0) out.setRange(44, 44 + dataSize, pcmBytes, 0);
  return out;
}

/// Computes a normalized audio level (0.0 to 1.0) from signed 16-bit
/// little-endian PCM bytes, mapped logarithmically across -55 dBFS to 0 dBFS.
double pcm16Level(Uint8List pcmBytes) {
  final sampleCount = pcmBytes.length ~/ 2;
  if (sampleCount == 0) return 0;
  final data = ByteData.sublistView(pcmBytes);
  var sumSquares = 0.0;
  for (var i = 0; i < sampleCount; i++) {
    final sample = data.getInt16(i * 2, Endian.little) / 32768.0;
    sumSquares += sample * sample;
  }
  final rms = math.sqrt(sumSquares / sampleCount);
  if (rms <= 1e-6) return 0;
  final db = 20.0 * math.log(rms) / math.ln10;
  return ((db + 55.0) / 55.0).clamp(0.0, 1.0);
}

/// Computes a normalized audio level (0.0 to 1.0) from a dBFS reading
/// (typically -60..0 dBFS).
double dbfsToLevel(double dbfs) {
  if (!dbfs.isFinite || dbfs <= -55.0) return 0;
  return ((dbfs + 55.0) / 55.0).clamp(0.0, 1.0);
}

/// Reads the playback duration from a standard PCM WAV header, or returns
/// [Duration.zero] if the bytes are not a readable WAV header.
Duration wavDuration(Uint8List wavBytes) {
  if (wavBytes.length < 44) return Duration.zero;
  if (ascii.decode(wavBytes.sublist(0, 4), allowInvalid: true) != 'RIFF' ||
      ascii.decode(wavBytes.sublist(8, 12), allowInvalid: true) != 'WAVE') {
    return Duration.zero;
  }
  final view = ByteData.sublistView(wavBytes);
  final byteRate = view.getUint32(28, Endian.little);
  if (byteRate == 0) return Duration.zero;
  // Walk chunks from byte 12 to locate `data`.
  var pos = 12;
  while (pos + 8 <= wavBytes.length) {
    final id = ascii.decode(wavBytes.sublist(pos, pos + 4), allowInvalid: true);
    final chunkSize = view.getUint32(pos + 4, Endian.little);
    if (id == 'data') {
      final available = math.min(chunkSize, wavBytes.length - (pos + 8));
      final ms = (available * 1000) ~/ byteRate;
      return Duration(milliseconds: ms);
    }
    pos += 8 + chunkSize + (chunkSize.isOdd ? 1 : 0);
  }
  return Duration.zero;
}

/// Builds a `multipart/form-data` [ApiBody] containing a single file field,
/// matching `readUpload` in `neopbx-server/console/routes/voicemail/voicemail.go`.
ApiBody buildMultipartFileBody({
  required String fieldName,
  required String filename,
  required String contentType,
  required Uint8List bytes,
  String? boundary,
}) {
  final token = boundary ?? 'neopbx-vm-${DateTime.now().microsecondsSinceEpoch}';
  final safeField = fieldName.replaceAll('"', '');
  final safeFilename = filename.replaceAll('"', '');
  final builder = BytesBuilder(copy: false)
    ..add(utf8.encode('--$token\r\n'))
    ..add(utf8.encode('Content-Disposition: form-data; name="$safeField"; filename="$safeFilename"\r\n'))
    ..add(utf8.encode('Content-Type: $contentType\r\n\r\n'))
    ..add(bytes)
    ..add(utf8.encode('\r\n--$token--\r\n'));
  return ApiBody(builder.takeBytes(), 'multipart/form-data; boundary=$token');
}
