import 'dart:typed_data';

/// Removes location and other non-display metadata from photo bytes before upload.
///
/// Supported containers:
/// - JPEG: strips EXIF (GPS, camera make/model/serial, timestamps, MakerNotes,
///   embedded thumbnails), XMP, IPTC/Photoshop, comments, JFIF thumbnails and
///   unknown APP segments while keeping image data, JFIF header, ICC color
///   profiles, Adobe color transform tags and (when non-default) a minimal
///   orientation-only tag.
/// - PNG: strips `eXIf`, `tEXt`, `zTXt`, `iTXt`, `tIME` and unknown ancillary
///   chunks while keeping image, palette, transparency, colour and animation
///   chunks.
/// - WebP: strips `EXIF`, `XMP ` and unknown chunks and clears the EXIF/XMP
///   flags in `VP8X`.
/// - GIF: strips comment extensions and non-animation application extensions
///   (such as XMP) while keeping frames, timing and loop extensions.
///
/// Throws [FormatException] when the bytes are not a recognised photo container
/// or are truncated, so unstripped location metadata is never uploaded silently.
Uint8List stripPhotoMetadata(Uint8List bytes) {
  if (_isJpeg(bytes)) return _stripJpeg(bytes);
  if (_isPng(bytes)) return _stripPng(bytes);
  if (_isWebp(bytes)) return _stripWebp(bytes);
  if (_isGif(bytes)) return _stripGif(bytes);
  throw const FormatException('Unsupported photo format for metadata removal');
}

bool _isJpeg(Uint8List b) => b.length >= 2 && b[0] == 0xFF && b[1] == 0xD8;

bool _isPng(Uint8List b) =>
    b.length >= 8 &&
    b[0] == 0x89 &&
    b[1] == 0x50 &&
    b[2] == 0x4E &&
    b[3] == 0x47 &&
    b[4] == 0x0D &&
    b[5] == 0x0A &&
    b[6] == 0x1A &&
    b[7] == 0x0A;

bool _isWebp(Uint8List b) =>
    b.length >= 12 &&
    b[0] == 0x52 &&
    b[1] == 0x49 &&
    b[2] == 0x46 &&
    b[3] == 0x46 &&
    b[8] == 0x57 &&
    b[9] == 0x45 &&
    b[10] == 0x42 &&
    b[11] == 0x50;

bool _isGif(Uint8List b) =>
    b.length >= 6 &&
    b[0] == 0x47 &&
    b[1] == 0x49 &&
    b[2] == 0x46 &&
    b[3] == 0x38 &&
    (b[4] == 0x37 || b[4] == 0x39) &&
    b[5] == 0x61;

bool _matchesAscii(Uint8List bytes, int start, int end, String text) {
  if (end - start < text.length) return false;
  for (var i = 0; i < text.length; i++) {
    if (bytes[start + i] != text.codeUnitAt(i)) return false;
  }
  return true;
}

bool _matchesBytes(Uint8List bytes, int start, int end, List<int> prefix) {
  if (end - start < prefix.length) return false;
  for (var i = 0; i < prefix.length; i++) {
    if (bytes[start + i] != prefix[i]) return false;
  }
  return true;
}

const _exifHeader = [0x45, 0x78, 0x69, 0x66, 0x00, 0x00]; // "Exif\0\0"
const _jfifHeader = [0x4A, 0x46, 0x49, 0x46, 0x00]; // "JFIF\0"
const _iccHeader = [0x49, 0x43, 0x43, 0x5F, 0x50, 0x52, 0x4F, 0x46, 0x49, 0x4C, 0x45, 0x00]; // "ICC_PROFILE\0"

Uint8List _stripJpeg(Uint8List bytes) {
  final out = BytesBuilder(copy: false)..add(const [0xFF, 0xD8]);
  var pos = 2;
  var sawSof = false;
  var sawSos = false;
  var sawEoi = false;
  var emittedOrientation = false;

  while (pos < bytes.length) {
    if (bytes[pos] != 0xFF) {
      throw const FormatException('Invalid JPEG marker');
    }
    while (pos < bytes.length && bytes[pos] == 0xFF) {
      pos++;
    }
    if (pos >= bytes.length) {
      throw const FormatException('Truncated JPEG marker');
    }
    final marker = bytes[pos++];
    if (marker == 0x00) {
      throw const FormatException('Unexpected stuffed byte outside JPEG scan');
    }

    if (marker == 0xD9) {
      out.add(const [0xFF, 0xD9]);
      sawEoi = true;
      break;
    }

    if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7) || marker == 0xD8) {
      out
        ..addByte(0xFF)
        ..addByte(marker);
      continue;
    }

    if (pos + 2 > bytes.length) {
      throw const FormatException('Truncated JPEG segment length');
    }
    final length = (bytes[pos] << 8) | bytes[pos + 1];
    if (length < 2 || pos + length > bytes.length) {
      throw const FormatException('Invalid JPEG segment length');
    }
    final payloadStart = pos + 2;
    final payloadEnd = pos + length;
    pos = payloadEnd;

    if (marker == 0xDA) {
      // Start of Scan: copy segment header and entropy-coded scan until next marker.
      sawSos = true;
      out
        ..addByte(0xFF)
        ..addByte(0xDA)
        ..add(Uint8List.sublistView(bytes, payloadStart - 2, payloadEnd));

      final scanStart = pos;
      while (pos < bytes.length) {
        if (bytes[pos] != 0xFF) {
          pos++;
          continue;
        }
        var ffEnd = pos + 1;
        while (ffEnd < bytes.length && bytes[ffEnd] == 0xFF) {
          ffEnd++;
        }
        if (ffEnd >= bytes.length) {
          pos = bytes.length;
          break;
        }
        final next = bytes[ffEnd];
        if (next == 0x00 || (next >= 0xD0 && next <= 0xD7)) {
          pos = ffEnd + 1;
          continue;
        }
        break;
      }
      out.add(Uint8List.sublistView(bytes, scanStart, pos));
      continue;
    }

    if (marker == 0xE1) {
      // APP1: drop EXIF/GPS/XMP, preserving only non-default Orientation if present.
      if (!emittedOrientation && _matchesBytes(bytes, payloadStart, payloadEnd, _exifHeader)) {
        final orientation = _readExifOrientation(bytes, payloadStart + 6, payloadEnd);
        if (orientation != null) {
          emittedOrientation = true;
          out.add(_buildOrientationOnlyExif(orientation));
        }
      }
      continue;
    }

    if (marker == 0xE0) {
      // APP0: keep clean 14-byte JFIF header without embedded thumbnails.
      if (_matchesBytes(bytes, payloadStart, payloadEnd, _jfifHeader) && payloadEnd - payloadStart >= 14) {
        final jfif = Uint8List(18)
          ..[0] = 0xFF
          ..[1] = 0xE0
          ..[2] = 0x00
          ..[3] = 0x10;
        jfif.setRange(4, 16, bytes, payloadStart);
        jfif[16] = 0; // xThumbnail = 0
        jfif[17] = 0; // yThumbnail = 0
        out.add(jfif);
      }
      continue;
    }

    if (marker == 0xE2) {
      // APP2: keep display ICC color profile only.
      if (_matchesBytes(bytes, payloadStart, payloadEnd, _iccHeader)) {
        out
          ..addByte(0xFF)
          ..addByte(0xE2)
          ..add(Uint8List.sublistView(bytes, payloadStart - 2, payloadEnd));
      }
      continue;
    }

    if (marker == 0xEE) {
      // APP14: keep Adobe colour transform marker only.
      if (_matchesAscii(bytes, payloadStart, payloadEnd, 'Adobe') && payloadEnd - payloadStart >= 12) {
        out
          ..addByte(0xFF)
          ..addByte(0xEE)
          ..add(Uint8List.sublistView(bytes, payloadStart - 2, payloadEnd));
      }
      continue;
    }

    // Drop all other APP3..APP13, APP15 and COM (0xFE) metadata/comment segments.
    if ((marker >= 0xE3 && marker <= 0xEF) || marker == 0xFE) {
      continue;
    }

    // Keep coding/table/frame segments (SOFn, DHT, DQT, DRI, DAC, DNL, etc.).
    if (marker >= 0xC0 && marker <= 0xCF && marker != 0xC4 && marker != 0xC8 && marker != 0xCC) {
      sawSof = true;
    }
    out
      ..addByte(0xFF)
      ..addByte(marker)
      ..add(Uint8List.sublistView(bytes, payloadStart - 2, payloadEnd));
  }

  if (!sawSof || !sawSos || !sawEoi) {
    throw const FormatException('Incomplete JPEG image');
  }
  return out.takeBytes();
}

int? _readExifOrientation(Uint8List bytes, int tiffStart, int end) {
  if (tiffStart + 8 > end) return null;
  final b0 = bytes[tiffStart];
  final b1 = bytes[tiffStart + 1];
  final bool little;
  if (b0 == 0x49 && b1 == 0x49) {
    little = true;
  } else if (b0 == 0x4D && b1 == 0x4D) {
    little = false;
  } else {
    return null;
  }

  int u16(int offset) =>
      little ? (bytes[offset] | (bytes[offset + 1] << 8)) : ((bytes[offset] << 8) | bytes[offset + 1]);
  int u32(int offset) => little
      ? (bytes[offset] | (bytes[offset + 1] << 8) | (bytes[offset + 2] << 16) | (bytes[offset + 3] << 24))
      : ((bytes[offset] << 24) | (bytes[offset + 1] << 16) | (bytes[offset + 2] << 8) | bytes[offset + 3]);

  if (u16(tiffStart + 2) != 42) return null;
  final ifd0Offset = u32(tiffStart + 4);
  final ifd0 = tiffStart + ifd0Offset;
  if (ifd0 < tiffStart || ifd0 + 2 > end) return null;
  final entryCount = u16(ifd0);
  for (var i = 0; i < entryCount; i++) {
    final entry = ifd0 + 2 + i * 12;
    if (entry + 12 > end) break;
    final tag = u16(entry);
    final type = u16(entry + 2);
    final count = u32(entry + 4);
    if (tag == 0x0112 && type == 3 && count == 1) {
      final value = u16(entry + 8);
      return (value >= 2 && value <= 8) ? value : null;
    }
  }
  return null;
}

Uint8List _buildOrientationOnlyExif(int orientation) => Uint8List.fromList([
  0xFF, 0xE1, // APP1
  0x00, 0x22, // Length = 34 (2 + 6 + 8 + 18)
  0x45, 0x78, 0x69, 0x66, 0x00, 0x00, // "Exif\0\0"
  0x4D, 0x4D, // Big-endian TIFF ("MM")
  0x00, 0x2A, // Magic 42
  0x00, 0x00, 0x00, 0x08, // IFD0 offset = 8
  0x00, 0x01, // 1 IFD0 entry
  0x01, 0x12, // Tag 0x0112 (Orientation)
  0x00, 0x03, // Type SHORT
  0x00, 0x00, 0x00, 0x01, // Count 1
  0x00, orientation & 0xFF, 0x00, 0x00, // SHORT value
  0x00, 0x00, 0x00, 0x00, // Next IFD = 0
]);

const _pngDisplayChunks = <String>{
  'IHDR',
  'PLTE',
  'IDAT',
  'IEND',
  'tRNS',
  'cHRM',
  'gAMA',
  'iCCP',
  'sBIT',
  'sRGB',
  'cICP',
  'mDCV',
  'cLLI',
  'bKGD',
  'pHYs',
  'acTL',
  'fcTL',
  'fdAT',
};

Uint8List _stripPng(Uint8List bytes) {
  final out = BytesBuilder(copy: false)..add(Uint8List.sublistView(bytes, 0, 8));
  var pos = 8;
  var sawIhdr = false;
  var sawImageData = false;
  var sawIend = false;

  while (pos < bytes.length) {
    if (pos + 12 > bytes.length) {
      throw const FormatException('Truncated PNG chunk');
    }
    final length = (bytes[pos] << 24) | (bytes[pos + 1] << 16) | (bytes[pos + 2] << 8) | bytes[pos + 3];
    if (length < 0 || pos + 12 + length > bytes.length) {
      throw const FormatException('Invalid PNG chunk length');
    }
    final type = String.fromCharCodes(bytes, pos + 4, pos + 8);
    final chunkEnd = pos + 12 + length;

    if (!sawIhdr) {
      if (type != 'IHDR' || length != 13) {
        throw const FormatException('Missing PNG IHDR header');
      }
      sawIhdr = true;
    }
    if (type == 'IDAT' || type == 'fdAT') {
      sawImageData = true;
    }
    if (_pngDisplayChunks.contains(type)) {
      out.add(Uint8List.sublistView(bytes, pos, chunkEnd));
    }
    pos = chunkEnd;
    if (type == 'IEND') {
      sawIend = true;
      break;
    }
  }

  if (!sawIhdr || !sawImageData || !sawIend) {
    throw const FormatException('Incomplete PNG image');
  }
  return out.takeBytes();
}

const _webpDisplayChunks = <String>{'VP8 ', 'VP8L', 'VP8X', 'ICCP', 'ALPH', 'ANIM', 'ANMF'};

Uint8List _stripWebp(Uint8List bytes) {
  final declaredRiffSize = bytes[4] | (bytes[5] << 8) | (bytes[6] << 16) | (bytes[7] << 24);
  if (declaredRiffSize < 4 || 8 + declaredRiffSize > bytes.length) {
    throw const FormatException('Invalid WebP RIFF size');
  }
  final riffEnd = 8 + declaredRiffSize;
  final chunks = BytesBuilder(copy: false);
  var pos = 12;
  var sawImage = false;

  while (pos < riffEnd) {
    if (pos + 8 > riffEnd) {
      throw const FormatException('Truncated WebP chunk');
    }
    final fourcc = String.fromCharCodes(bytes, pos, pos + 4);
    final size = bytes[pos + 4] | (bytes[pos + 5] << 8) | (bytes[pos + 6] << 16) | (bytes[pos + 7] << 24);
    if (size < 0 || pos + 8 + size > riffEnd) {
      throw const FormatException('Invalid WebP chunk size');
    }
    final payloadStart = pos + 8;
    final payloadEnd = payloadStart + size;
    final paddedEnd = payloadEnd + (size & 1);
    pos = paddedEnd <= riffEnd ? paddedEnd : payloadEnd;

    if (!_webpDisplayChunks.contains(fourcc)) {
      continue;
    }
    if (fourcc == 'VP8 ' || fourcc == 'VP8L' || fourcc == 'ANMF') {
      sawImage = true;
    }

    if (fourcc == 'VP8X' && size >= 10) {
      final copy = Uint8List.fromList(Uint8List.sublistView(bytes, payloadStart - 8, payloadEnd));
      // Clear EXIF (bit 3 = 0x08) and XMP (bit 2 = 0x04) metadata presence flags.
      copy[8] = copy[8] & ~0x0C;
      chunks.add(copy);
    } else {
      chunks.add(Uint8List.sublistView(bytes, payloadStart - 8, payloadEnd));
    }
    if ((size & 1) == 1) {
      chunks.addByte(0);
    }
  }

  if (!sawImage) {
    throw const FormatException('Incomplete WebP image');
  }

  final body = chunks.takeBytes();
  final riffSize = body.length + 4;
  final out = BytesBuilder(copy: false)
    ..add(const [0x52, 0x49, 0x46, 0x46])
    ..add([riffSize & 0xFF, (riffSize >> 8) & 0xFF, (riffSize >> 16) & 0xFF, (riffSize >> 24) & 0xFF])
    ..add(const [0x57, 0x45, 0x42, 0x50])
    ..add(body);
  return out.takeBytes();
}

Uint8List _stripGif(Uint8List bytes) {
  if (bytes.length < 13) {
    throw const FormatException('Truncated GIF header');
  }
  final out = BytesBuilder(copy: false);
  final packed = bytes[10];
  var pos = 13;
  if ((packed & 0x80) != 0) {
    final gctSize = 3 * (1 << ((packed & 0x07) + 1));
    if (pos + gctSize > bytes.length) {
      throw const FormatException('Truncated GIF global colour table');
    }
    pos += gctSize;
  }
  out.add(Uint8List.sublistView(bytes, 0, pos));

  var sawImage = false;
  var sawTrailer = false;

  int skipSubBlocks(int start) {
    var cursor = start;
    while (cursor < bytes.length) {
      final len = bytes[cursor++];
      if (len == 0) return cursor;
      if (cursor + len > bytes.length) {
        throw const FormatException('Truncated GIF sub-block');
      }
      cursor += len;
    }
    throw const FormatException('Unterminated GIF sub-block');
  }

  while (pos < bytes.length) {
    final introducer = bytes[pos];
    if (introducer == 0x3B) {
      out.addByte(0x3B);
      sawTrailer = true;
      break;
    }
    if (introducer == 0x2C) {
      if (pos + 10 > bytes.length) {
        throw const FormatException('Truncated GIF image descriptor');
      }
      final blockStart = pos;
      final imgPacked = bytes[pos + 9];
      pos += 10;
      if ((imgPacked & 0x80) != 0) {
        final lctSize = 3 * (1 << ((imgPacked & 0x07) + 1));
        if (pos + lctSize > bytes.length) {
          throw const FormatException('Truncated GIF local colour table');
        }
        pos += lctSize;
      }
      if (pos >= bytes.length) {
        throw const FormatException('Truncated GIF LZW code size');
      }
      pos++; // LZW minimum code size
      pos = skipSubBlocks(pos);
      out.add(Uint8List.sublistView(bytes, blockStart, pos));
      sawImage = true;
      continue;
    }
    if (introducer == 0x21) {
      if (pos + 2 > bytes.length) {
        throw const FormatException('Truncated GIF extension');
      }
      final blockStart = pos;
      final label = bytes[pos + 1];
      pos += 2;
      if (label == 0xF9) {
        // Graphic Control Extension (timing / transparency).
        pos = skipSubBlocks(pos);
        out.add(Uint8List.sublistView(bytes, blockStart, pos));
        continue;
      }
      if (label == 0xFF) {
        // Application Extension: keep only animation loop extensions, drop XMP etc.
        var keep = false;
        if (pos < bytes.length && bytes[pos] == 11 && pos + 12 <= bytes.length) {
          final appId = String.fromCharCodes(bytes, pos + 1, pos + 12);
          keep = appId == 'NETSCAPE2.0' || appId == 'ANIMEXTS1.0';
        }
        pos = skipSubBlocks(pos);
        if (keep) {
          out.add(Uint8List.sublistView(bytes, blockStart, pos));
        }
        continue;
      }
      // Drop Comment Extension (0xFE), Plain Text (0x01) and unknown extensions.
      pos = skipSubBlocks(pos);
      continue;
    }
    throw const FormatException('Unexpected GIF block introducer');
  }

  if (!sawImage || !sawTrailer) {
    throw const FormatException('Incomplete GIF image');
  }
  return out.takeBytes();
}
