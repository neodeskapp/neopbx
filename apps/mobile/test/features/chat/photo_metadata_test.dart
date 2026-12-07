import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/api/cookie_jar.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/connection.dart';
import 'package:neopbx/features/chat/chat_models.dart';
import 'package:neopbx/features/chat/chat_platform.dart';
import 'package:neopbx/features/chat/chat_repository.dart';
import 'package:neopbx/features/chat/photo_metadata.dart';

import '../../support/harness.dart';

/// Minimal valid 1x1 baseline JPEG without any EXIF/XMP/IPTC/COM metadata.
final _cleanJpeg = Uint8List.fromList([
  0xFF, 0xD8, // SOI
  0xFF, 0xE0, 0x00, 0x10, 0x4A, 0x46, 0x49, 0x46, 0x00, 0x01, 0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, // JFIF
  0xFF, 0xDB, 0x00, 0x43, 0x00, // DQT
  ...List<int>.filled(64, 0x08),
  0xFF, 0xC0, 0x00, 0x0B, 0x08, 0x00, 0x01, 0x00, 0x01, 0x01, 0x01, 0x11, 0x00, // SOF0 1x1
  0xFF, 0xC4, 0x00, 0x14, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x00, 0x00, // DHT DC
  0xFF, 0xC4, 0x00, 0x14, 0x10, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
  0x00, 0x00, 0x00, // DHT AC
  0xFF, 0xDA, 0x00, 0x08, 0x01, 0x01, 0x00, 0x00, 0x3F, 0x00, // SOS
  0x3F, // entropy scan
  0xFF, 0xD9, // EOI
]);

/// Minimal valid 1x1 RGB PNG.
final _cleanPng = Uint8List.fromList([
  137, 80, 78, 71, 13, 10, 26, 10, // signature
  0, 0, 0, 13, 73, 72, 68, 82, 0, 0, 0, 1, 0, 0, 0, 1, 8, 2, 0, 0, 0, 144, 119, 83, 222, // IHDR
  0, 0, 0, 12, 73, 68, 65, 84, 120, 156, 99, 48, 78, 155, 9, 0, 2, 2, 1, 51, 86, 135, 226, 84, // IDAT
  0, 0, 0, 0, 73, 69, 78, 68, 174, 66, 96, 130, // IEND
]);

/// Builds a JPEG carrying EXIF GPS coordinates (Berlin 52.52N 13.405E), camera
/// Make/Model, Exif SubIFD with MakerNote and BodySerialNumber, IFD1 thumbnail,
/// JFIF RGB thumbnail, XMP, IPTC and a JPEG comment.
Uint8List _jpegWithLocationMakerNoteAndThumbnails({int orientation = 1}) {
  final makeBytes = utf8.encode('Apple\x00'); // 6 bytes
  final modelBytes = utf8.encode('iPhone-SN-998877\x00\x00'); // 18 bytes
  final makerNoteBytes = utf8.encode('Apple iOS\x00MakerNote-GPS-52.5200-Lens-MN7788\x00'); // 44 bytes
  final serialBytes = utf8.encode('BODY-SN-112233\x00\x00'); // 16 bytes
  final thumbSecret = utf8.encode('IFD1-THUMBNAIL-GPS-SECRET!'); // 26 bytes

  const ifd0Offset = 8;
  const ifd0Size = 2 + 5 * 12 + 4; // 66 -> ends at 74
  const makeOffset = ifd0Offset + ifd0Size; // 74..80
  const modelOffset = makeOffset + 6; // 80..98
  const exifIfdOffset = modelOffset + 18; // 98
  const exifIfdSize = 2 + 2 * 12 + 4; // 30 -> ends at 128
  const makerNoteOffset = exifIfdOffset + exifIfdSize; // 128..172
  const serialOffset = makerNoteOffset + 44; // 172..188
  const gpsIfdOffset = serialOffset + 16; // 188
  const gpsIfdSize = 2 + 4 * 12 + 4; // 54 -> ends at 242
  const latValuesOffset = gpsIfdOffset + gpsIfdSize; // 242..266
  const lonValuesOffset = latValuesOffset + 24; // 266..290
  const ifd1Offset = lonValuesOffset + 24; // 290
  const ifd1Size = 2 + 2 * 12 + 4; // 30 -> ends at 320
  const thumbDataOffset = ifd1Offset + ifd1Size; // 320..346

  final tiff = BytesBuilder();
  void addU16(int v) => tiff.add([(v >> 8) & 0xFF, v & 0xFF]);
  void addU32(int v) => tiff.add([(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF]);
  void addEntry(int tag, int type, int count, int valueOrOffset) {
    addU16(tag);
    addU16(type);
    addU32(count);
    addU32(valueOrOffset);
  }

  tiff.add(const [0x4D, 0x4D, 0x00, 0x2A]);
  addU32(ifd0Offset);

  // IFD0 (5 entries) + pointer to IFD1 thumbnail directory
  addU16(5);
  addEntry(0x010F, 2, makeBytes.length, makeOffset); // Make
  addEntry(0x0110, 2, modelBytes.length, modelOffset); // Model
  addEntry(0x0112, 3, 1, (orientation & 0xFFFF) << 16); // Orientation
  addEntry(0x8769, 4, 1, exifIfdOffset); // ExifIFDPointer
  addEntry(0x8825, 4, 1, gpsIfdOffset); // GPSInfoIFDPointer
  addU32(ifd1Offset);

  tiff
    ..add(makeBytes)
    ..add(modelBytes);

  // Exif SubIFD (2 entries: MakerNote 0x927C + BodySerialNumber 0xA431)
  addU16(2);
  addEntry(0x927C, 7, makerNoteBytes.length, makerNoteOffset);
  addEntry(0xA431, 2, serialBytes.length, serialOffset);
  addU32(0);

  tiff
    ..add(makerNoteBytes)
    ..add(serialBytes);

  // GPS IFD (4 entries)
  addU16(4);
  addEntry(0x0001, 2, 2, 0x4E000000);
  addEntry(0x0002, 5, 3, latValuesOffset);
  addEntry(0x0003, 2, 2, 0x45000000);
  addEntry(0x0004, 5, 3, lonValuesOffset);
  addU32(0);

  for (final pair in [(52, 1), (31, 1), (12, 1), (13, 1), (24, 1), (18, 1)]) {
    addU32(pair.$1);
    addU32(pair.$2);
  }

  // IFD1 embedded thumbnail directory
  addU16(2);
  addEntry(0x0201, 4, 1, thumbDataOffset); // JPEGInterchangeFormat
  addEntry(0x0202, 4, 1, thumbSecret.length); // JPEGInterchangeFormatLength
  addU32(0);
  tiff.add(thumbSecret);

  final exifBytes =
      (BytesBuilder()
            ..add(utf8.encode('Exif\x00\x00'))
            ..add(tiff.takeBytes()))
          .takeBytes();

  final jfifWithThumb = <int>[
    0x4A, 0x46, 0x49, 0x46, 0x00, // "JFIF\0"
    0x01, 0x01, 0x00, 0x00, 0x01, 0x00, 0x01,
    0x02, 0x02, // 2x2 uncompressed RGB thumbnail (12 bytes)
    ...ascii.encode('JFIFTHUMBGPS'),
  ];
  final xmpBytes = utf8.encode(
    'http://ns.adobe.com/xap/1.0/\x00'
    '<x:xmpmeta><rdf:RDF exif:GPSLatitude="52,31.2N" aux:SerialNumber="SN-XMP-4455"/></rdf:RDF></x:xmpmeta>',
  );
  final iptcBytes = utf8.encode('Photoshop 3.0\x00City=Berlin');
  final commentBytes = utf8.encode('GPS 52.5200,13.4050 office roof');

  Uint8List segment(int marker, List<int> payload) {
    final len = payload.length + 2;
    return Uint8List.fromList([0xFF, marker, (len >> 8) & 0xFF, len & 0xFF, ...payload]);
  }

  // Skip SOI (2 bytes) and clean JFIF segment (18 bytes) from _cleanJpeg.
  return Uint8List.fromList([
    0xFF,
    0xD8,
    ...segment(0xE0, jfifWithThumb),
    ...segment(0xE1, exifBytes),
    ...segment(0xE1, xmpBytes),
    ...segment(0xED, iptcBytes),
    ...segment(0xFE, commentBytes),
    ..._cleanJpeg.sublist(20),
    ...utf8.encode('TRAILING-SECRET-BYTES'),
  ]);
}

Uint8List _pngChunk(String type, List<int> data) {
  final typeBytes = ascii.encode(type);
  final len = data.length;
  final crc = _crc32([...typeBytes, ...data]);
  return Uint8List.fromList([
    (len >> 24) & 0xFF,
    (len >> 16) & 0xFF,
    (len >> 8) & 0xFF,
    len & 0xFF,
    ...typeBytes,
    ...data,
    (crc >> 24) & 0xFF,
    (crc >> 16) & 0xFF,
    (crc >> 8) & 0xFF,
    crc & 0xFF,
  ]);
}

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final b in bytes) {
    crc ^= b;
    for (var i = 0; i < 8; i++) {
      crc = (crc & 1) != 0 ? (0xEDB88320 ^ (crc >>> 1)) : (crc >>> 1);
    }
  }
  return crc ^ 0xFFFFFFFF;
}

final _ztxtCompressedPayload = zlib.encode(utf8.encode('ZTXT-GPS-52.5200-MakerNote-Canon'));

Uint8List _pngWithLocationMetadata() {
  // Insert eXIf, tEXt, zTXt, iTXt, tIME and private prIv chunks before IEND, plus trailing bytes.
  final beforeIend = _cleanPng.sublist(0, _cleanPng.length - 12);
  final iend = _cleanPng.sublist(_cleanPng.length - 12);
  return Uint8List.fromList([
    ...beforeIend,
    ..._pngChunk('eXIf', utf8.encode('MM\x00*GPS:52.52,13.405;SN-998877;MakerNote-PNG')),
    ..._pngChunk('tEXt', utf8.encode('Comment\x00Office Berlin 52.52N')),
    ..._pngChunk('zTXt', [...utf8.encode('Location\x00\x00'), ..._ztxtCompressedPayload]),
    ..._pngChunk('iTXt', utf8.encode('XML:com.adobe.xmp\x00\x00\x00\x00\x00GPSLatitude=52.52')),
    ..._pngChunk('tIME', const [0x07, 0xEA, 0x0C, 0x07, 0x0A, 0x1E, 0x00]),
    ..._pngChunk('prIv', utf8.encode('PRIVATE-PNG-CHUNK-GPS')),
    ...iend,
    ...utf8.encode('PNG-TRAILING-GPS-SECRET'),
  ]);
}

Uint8List _webpChunk(String fourcc, List<int> payload) {
  final size = payload.length;
  return Uint8List.fromList([
    ...ascii.encode(fourcc),
    size & 0xFF,
    (size >> 8) & 0xFF,
    (size >> 16) & 0xFF,
    (size >> 24) & 0xFF,
    ...payload,
    if ((size & 1) == 1) 0,
  ]);
}

Uint8List _webpWithLocationMetadata() {
  final body = BytesBuilder()
    ..add(_webpChunk('VP8X', const [0x0C, 0, 0, 0, 0, 0, 0, 0, 0, 0]))
    ..add(_webpChunk('VP8 ', const [0x00, 0x00, 0x00, 0x00]))
    ..add(_webpChunk('EXIF', utf8.encode('Exif\x00\x00GPS 52.52N 13.405E MakerNote-WEBP SN-998877')))
    ..add(_webpChunk('XMP ', utf8.encode('<x:xmpmeta>Berlin-52.52N-13.405E</x:xmpmeta>')))
    ..add(_webpChunk('META', utf8.encode('UNKNOWN-WEBP-CHUNK-SECRET')));
  final bodyBytes = body.takeBytes();
  final riffSize = bodyBytes.length + 4;
  return Uint8List.fromList([
    ...ascii.encode('RIFF'),
    riffSize & 0xFF,
    (riffSize >> 8) & 0xFF,
    (riffSize >> 16) & 0xFF,
    (riffSize >> 24) & 0xFF,
    ...ascii.encode('WEBP'),
    ...bodyBytes,
    ...utf8.encode('WEBP-TRAILING-SECRET'),
  ]);
}

Uint8List _gifWithCommentsAndAdobeXmp() {
  // Real Adobe XMP Specification Part 3 GIF layout: raw UTF-8 XML followed by the 258-byte magic trailer.
  final adobeXmpPacket = utf8.encode(
    '<?xpacket begin="" id="W5M0MpCehiHzreSzNTczkc9d"?>'
    '<x:xmpmeta><rdf:RDF exif:GPSLatitude="52,31.2N" aux:Lens="MakerNote-GIF"/></rdf:RDF></x:xmpmeta>'
    '<?xpacket end="r"?>',
  );
  final magicTrailer = <int>[0x01, for (var b = 0xFF; b >= 0x00; b--) b, 0x00];
  return Uint8List.fromList([
    ...ascii.encode('GIF89a'),
    1,
    0,
    1,
    0,
    0x80,
    0,
    0,
    0,
    0,
    0,
    255,
    255,
    255,
    0x21,
    0xFF,
    11,
    ...ascii.encode('NETSCAPE2.0'),
    3,
    1,
    0,
    0,
    0,
    0x21,
    0xFE,
    19,
    ...ascii.encode('GIF-COMMENT-52.520N'),
    0,
    0x21,
    0xFF,
    11,
    ...ascii.encode('XMP DataXMP'),
    ...adobeXmpPacket,
    ...magicTrailer,
    0x2C,
    0,
    0,
    0,
    0,
    1,
    0,
    1,
    0,
    0,
    2,
    2,
    0x4C,
    0x01,
    0,
    0x3B,
    ...utf8.encode('GIF-TRAILING-SECRET'),
  ]);
}

bool _containsAscii(Uint8List haystack, String needle) {
  final n = ascii.encode(needle);
  outer:
  for (var i = 0; i <= haystack.length - n.length; i++) {
    for (var j = 0; j < n.length; j++) {
      if (haystack[i + j] != n[j]) continue outer;
    }
    return true;
  }
  return false;
}

bool _containsBytes(Uint8List haystack, List<int> needle) {
  outer:
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) continue outer;
    }
    return true;
  }
  return false;
}

/// Extracts the file part body from a single-part `multipart/form-data` payload.
Uint8List _extractMultipartFileBytes(Uint8List multipart, String contentType) {
  final match = RegExp(r'boundary=([^\s;]+)').firstMatch(contentType);
  expect(match, isNotNull);
  final boundary = match!.group(1)!;
  final headerEnd = ascii.encode('\r\n\r\n');
  var idx = -1;
  for (var i = 0; i <= multipart.length - headerEnd.length; i++) {
    if (multipart[i] == 13 && multipart[i + 1] == 10 && multipart[i + 2] == 13 && multipart[i + 3] == 10) {
      idx = i + 4;
      break;
    }
  }
  expect(idx, greaterThan(0));
  final tail = ascii.encode('\r\n--$boundary--');
  var end = -1;
  outer:
  for (var i = idx; i <= multipart.length - tail.length; i++) {
    for (var j = 0; j < tail.length; j++) {
      if (multipart[i + j] != tail[j]) continue outer;
    }
    end = i;
    break;
  }
  expect(end, greaterThan(idx));
  return Uint8List.sublistView(multipart, idx, end);
}

void main() {
  test(
    'stripPhotoMetadata removes GPS, EXIF, MakerNote, thumbnails, serial, XMP, IPTC and comments from JPEG',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final dirty = _jpegWithLocationMakerNoteAndThumbnails();
      expect(_containsAscii(dirty, 'iPhone-SN-998877'), isTrue);
      expect(_containsAscii(dirty, 'MakerNote-GPS-52.5200-Lens-MN7788'), isTrue);
      expect(_containsAscii(dirty, 'BODY-SN-112233'), isTrue);
      expect(_containsAscii(dirty, 'IFD1-THUMBNAIL-GPS-SECRET!'), isTrue);
      expect(_containsAscii(dirty, 'JFIFTHUMBGPS'), isTrue);
      expect(_containsAscii(dirty, '52,31.2N'), isTrue);
      expect(_containsBytes(dirty, const [0x88, 0x25]), isTrue);
      expect(_containsBytes(dirty, const [0x92, 0x7C]), isTrue);

      final clean = stripPhotoMetadata(dirty);
      expect(_containsAscii(clean, 'Exif'), isFalse);
      expect(_containsAscii(clean, 'Apple'), isFalse);
      expect(_containsAscii(clean, 'iPhone-SN-998877'), isFalse);
      expect(_containsAscii(clean, 'MakerNote'), isFalse);
      expect(_containsAscii(clean, 'MN7788'), isFalse);
      expect(_containsAscii(clean, 'BODY-SN-112233'), isFalse);
      expect(_containsAscii(clean, 'IFD1-THUMBNAIL'), isFalse);
      expect(_containsAscii(clean, 'JFIFTHUMBGPS'), isFalse);
      expect(_containsAscii(clean, '52,31.2N'), isFalse);
      expect(_containsAscii(clean, 'SN-XMP-4455'), isFalse);
      expect(_containsAscii(clean, 'Photoshop'), isFalse);
      expect(_containsAscii(clean, 'office roof'), isFalse);
      expect(_containsAscii(clean, 'TRAILING-SECRET-BYTES'), isFalse);
      expect(_containsBytes(clean, const [0xFF, 0xE1]), isFalse);
      expect(_containsBytes(clean, const [0xFF, 0xED]), isFalse);
      expect(_containsBytes(clean, const [0xFF, 0xFE]), isFalse);

      // Stripped JPEG still decodes as a valid 1x1 image.
      final codec = await ui.instantiateImageCodec(clean);
      final frame = await codec.getNextFrame();
      expect(frame.image.width, 1);
      expect(frame.image.height, 1);
      frame.image.dispose();
      codec.dispose();
    },
  );

  test('stripPhotoMetadata preserves non-default JPEG orientation while dropping GPS, MakerNote and device tags', () {
    final rotated = _jpegWithLocationMakerNoteAndThumbnails(orientation: 6);
    final clean = stripPhotoMetadata(rotated);

    expect(_containsAscii(clean, 'Apple'), isFalse);
    expect(_containsAscii(clean, 'iPhone-SN-998877'), isFalse);
    expect(_containsAscii(clean, 'MakerNote'), isFalse);
    expect(_containsAscii(clean, 'BODY-SN-112233'), isFalse);
    expect(_containsAscii(clean, '52,31.2N'), isFalse);
    expect(_containsBytes(clean, const [0x88, 0x25]), isFalse);
    expect(_containsBytes(clean, const [0x92, 0x7C]), isFalse);
    expect(
      _containsBytes(clean, const [0x01, 0x12, 0x00, 0x03, 0x00, 0x00, 0x00, 0x01, 0x00, 0x06, 0x00, 0x00]),
      isTrue,
    );
  });

  test('stripPhotoMetadata removes eXIf, tEXt, zTXt, iTXt, tIME and private chunks from PNG', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dirty = _pngWithLocationMetadata();
    expect(_containsAscii(dirty, '52.52'), isTrue);
    expect(_containsAscii(dirty, 'SN-998877'), isTrue);
    expect(_containsBytes(dirty, _ztxtCompressedPayload), isTrue);

    final clean = stripPhotoMetadata(dirty);
    expect(_containsAscii(clean, 'eXIf'), isFalse);
    expect(_containsAscii(clean, 'tEXt'), isFalse);
    expect(_containsAscii(clean, 'zTXt'), isFalse);
    expect(_containsAscii(clean, 'iTXt'), isFalse);
    expect(_containsAscii(clean, 'tIME'), isFalse);
    expect(_containsAscii(clean, 'prIv'), isFalse);
    expect(_containsBytes(clean, _ztxtCompressedPayload), isFalse);
    expect(_containsAscii(clean, '52.52'), isFalse);
    expect(_containsAscii(clean, 'SN-998877'), isFalse);
    expect(_containsAscii(clean, 'PNG-TRAILING-GPS-SECRET'), isFalse);

    final codec = await ui.instantiateImageCodec(clean);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 1);
    expect(frame.image.height, 1);
    frame.image.dispose();
    codec.dispose();
  });

  test('stripPhotoMetadata removes EXIF, XMP and unknown chunks from WebP and clears VP8X flags', () {
    final webp = _webpWithLocationMetadata();
    final clean = stripPhotoMetadata(webp);
    expect(_containsAscii(clean, 'EXIF'), isFalse);
    expect(_containsAscii(clean, 'XMP '), isFalse);
    expect(_containsAscii(clean, 'META'), isFalse);
    expect(_containsAscii(clean, '52.52N'), isFalse);
    expect(_containsAscii(clean, 'MakerNote-WEBP'), isFalse);
    expect(_containsAscii(clean, 'Berlin'), isFalse);
    expect(_containsAscii(clean, 'WEBP-TRAILING-SECRET'), isFalse);
    expect(clean[20] & 0x0C, 0);
    final riffSize = clean[4] | (clean[5] << 8) | (clean[6] << 16) | (clean[7] << 24);
    expect(riffSize + 8, clean.length);
  });

  test('stripPhotoMetadata removes comment and real Adobe XMP extensions from GIF while keeping frames and loop', () {
    final gif = _gifWithCommentsAndAdobeXmp();
    final clean = stripPhotoMetadata(gif);
    expect(_containsAscii(clean, 'NETSCAPE2.0'), isTrue);
    expect(_containsAscii(clean, 'GIF-COMMENT-52.520N'), isFalse);
    expect(_containsAscii(clean, 'XMP DataXMP'), isFalse);
    expect(_containsAscii(clean, '52,31.2N'), isFalse);
    expect(_containsAscii(clean, 'MakerNote-GIF'), isFalse);
    expect(_containsAscii(clean, 'GIF-TRAILING-SECRET'), isFalse);
    expect(clean.last, 0x3B);
  });

  test('stripPhotoMetadata rejects unstripped HEIC, truncated and hostile inputs with FormatException', () {
    final fakeHeic = Uint8List.fromList([
      0x00,
      0x00,
      0x00,
      0x18,
      ...ascii.encode('ftypheic'),
      ...utf8.encode('GPS 52.52N 13.405E'),
    ]);

    // Truncated WebP cut cleanly right before its EXIF chunk while declared RIFF size still includes EXIF.
    final fullWebp = _webpWithLocationMetadata();
    final cutWebp = Uint8List.sublistView(fullWebp, 0, 38);

    // PNG with IHDR + eXIf + IEND but zero IDAT image chunks.
    final noIdatPng = Uint8List.fromList([
      ..._cleanPng.sublist(0, 33),
      ..._pngChunk('eXIf', utf8.encode('GPS 52.52N')),
      ..._cleanPng.sublist(_cleanPng.length - 12),
    ]);

    // PNG claiming a 2 GiB chunk payload.
    final hugeChunkPng = Uint8List.fromList([
      ..._cleanPng.sublist(0, 33),
      0x7F,
      0xFF,
      0xFF,
      0xFF,
      ...ascii.encode('tEXt'),
      0,
      0,
      0,
      0,
    ]);

    // JPEG with stuffed 0xFF 0x00 outside SOS scan, and JPEG truncated before EOI.
    final stuffedOutsideScanJpeg = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0x00, 0x00, 0x02, 0xFF, 0xD9]);
    final noEoiJpeg = _jpegWithLocationMakerNoteAndThumbnails().sublist(0, 120);

    // GIF with unterminated comment sub-block and GIF missing 0x3B trailer.
    final truncatedGif = Uint8List.fromList([
      ...ascii.encode('GIF89a'),
      1,
      0,
      1,
      0,
      0,
      0,
      0,
      0x21,
      0xFE,
      50,
      ...ascii.encode('GPS'),
    ]);
    final noTrailerGif = _gifWithCommentsAndAdobeXmp().sublist(0, 60);

    final hostileInputs = <Uint8List>[
      Uint8List(0),
      Uint8List.fromList(const [0xFF]),
      Uint8List.fromList(const [0xFF, 0xD8]),
      Uint8List.fromList(const [0xFF, 0xD8, 0xFF, 0xE1, 0xFF, 0xFF, 0x45, 0x78]),
      fakeHeic,
      cutWebp,
      noIdatPng,
      hugeChunkPng,
      stuffedOutsideScanJpeg,
      noEoiJpeg,
      truncatedGif,
      noTrailerGif,
    ];

    for (final bad in hostileInputs) {
      expect(() => stripPhotoMetadata(bad), throwsFormatException);
    }
  });

  test(
    'ServerChatRepository.uploadFile strips GPS photo bytes when stripMetadata is true and keeps files untouched',
    () async {
      final prevOverrides = HttpOverrides.current;
      HttpOverrides.global = null;
      addTearDown(() => HttpOverrides.global = prevOverrides);

      final received = <(String contentType, Uint8List body)>[];
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));

      server.listen((req) async {
        if (req.uri.path == '/api/auth/state') {
          req.response
            ..statusCode = 200
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode({
                'success': true,
                'data': {'csrf_token': 'tok-1'},
              }),
            );
          await req.response.close();
          return;
        }
        if (req.uri.path == '/api/chat/files' && req.method == 'POST') {
          final builder = BytesBuilder(copy: false);
          await for (final chunk in req) {
            builder.add(chunk);
          }
          received.add((req.headers.value(HttpHeaders.contentTypeHeader) ?? '', builder.takeBytes()));
          req.response
            ..statusCode = 201
            ..headers.contentType = ContentType.json
            ..write(
              jsonEncode({
                'success': true,
                'data': {
                  'id': 'f-${received.length}',
                  'name': 'sample.jpg',
                  'media_type': 'image/jpeg',
                  'size_bytes': 159,
                  'url': '/api/chat/files/f-${received.length}',
                },
              }),
            );
          await req.response.close();
          return;
        }
        req.response.statusCode = 404;
        await req.response.close();
      });

      final dir = await Directory.systemTemp.createTemp('neopbx_photo_meta_');
      addTearDown(() => dir.delete(recursive: true));
      final dirtyJpeg = _jpegWithLocationMakerNoteAndThumbnails();
      final dirtyPng = _pngWithLocationMetadata();
      final dirtyWebp = _webpWithLocationMetadata();
      final dirtyGif = _gifWithCommentsAndAdobeXmp();
      final heicBytes = Uint8List.fromList([
        0x00,
        0x00,
        0x00,
        0x18,
        ...ascii.encode('ftypheic'),
        ...utf8.encode('GPS 52.52N 13.405E'),
      ]);

      final jpegFile = File('${dir.path}/with_gps.jpg')..writeAsBytesSync(dirtyJpeg);
      final pngFile = File('${dir.path}/with_exif.png')..writeAsBytesSync(dirtyPng);
      final webpFile = File('${dir.path}/with_xmp.webp')..writeAsBytesSync(dirtyWebp);
      final gifFile = File('${dir.path}/with_comment.gif')..writeAsBytesSync(dirtyGif);
      final heicFile = File('${dir.path}/unstripped.heic')..writeAsBytesSync(heicBytes);

      final (address, _) = ServerAddress.parse('http://127.0.0.1:${server.port}', allowPlainHttp: true);
      final cookies = CookieJar();
      final conn = HttpConnectionFactory().connect(address!, cookies);
      final repo = ServerChatRepository(conn);
      addTearDown(() async {
        await repo.dispose();
        conn.close();
      });

      // 1. JPEG upload strips GPS, MakerNote, serial, thumbnails, XMP, IPTC and comments.
      await repo.uploadFile(
        ChatPickedFile(
          path: jpegFile.path,
          name: 'with_gps.jpg',
          mimeType: 'image/jpeg',
          sizeBytes: dirtyJpeg.length,
          stripMetadata: true,
        ),
      );
      expect(received.length, 1);
      final uploadedJpeg = _extractMultipartFileBytes(received[0].$2, received[0].$1);
      for (final leak in [
        'Exif',
        'iPhone-SN-998877',
        'MakerNote',
        'MN7788',
        'BODY-SN-112233',
        '52,31.2N',
        'office roof',
        'IFD1-THUMBNAIL',
        'JFIFTHUMBGPS',
      ]) {
        expect(_containsAscii(uploadedJpeg, leak), isFalse, reason: 'JPEG leaked $leak');
      }
      expect(_containsBytes(uploadedJpeg, const [0x88, 0x25]), isFalse);
      expect(_containsBytes(uploadedJpeg, const [0x92, 0x7C]), isFalse);

      // 2. PNG upload strips eXIf, tEXt, zTXt, iTXt, tIME, private chunks and trailing bytes.
      await repo.uploadFile(
        ChatPickedFile(
          path: pngFile.path,
          name: 'with_exif.png',
          mimeType: 'image/png',
          sizeBytes: dirtyPng.length,
          stripMetadata: true,
        ),
      );
      expect(received.length, 2);
      final uploadedPng = _extractMultipartFileBytes(received[1].$2, received[1].$1);
      for (final leak in ['eXIf', 'tEXt', 'zTXt', 'iTXt', 'tIME', 'prIv', '52.52', 'SN-998877', 'MakerNote-PNG']) {
        expect(_containsAscii(uploadedPng, leak), isFalse, reason: 'PNG leaked $leak');
      }
      expect(_containsBytes(uploadedPng, _ztxtCompressedPayload), isFalse);

      // 3. WebP upload strips EXIF, XMP and unknown chunks and clears VP8X metadata flags.
      await repo.uploadFile(
        ChatPickedFile(
          path: webpFile.path,
          name: 'with_xmp.webp',
          mimeType: 'image/webp',
          sizeBytes: dirtyWebp.length,
          stripMetadata: true,
        ),
      );
      expect(received.length, 3);
      final uploadedWebp = _extractMultipartFileBytes(received[2].$2, received[2].$1);
      for (final leak in ['EXIF', 'XMP ', 'META', '52.52N', 'MakerNote-WEBP', 'Berlin']) {
        expect(_containsAscii(uploadedWebp, leak), isFalse, reason: 'WebP leaked $leak');
      }
      expect(uploadedWebp[20] & 0x0C, 0);

      // 4. GIF upload strips comments and Adobe XMP while keeping animation loop extension.
      await repo.uploadFile(
        ChatPickedFile(
          path: gifFile.path,
          name: 'with_comment.gif',
          mimeType: 'image/gif',
          sizeBytes: dirtyGif.length,
          stripMetadata: true,
        ),
      );
      expect(received.length, 4);
      final uploadedGif = _extractMultipartFileBytes(received[3].$2, received[3].$1);
      expect(_containsAscii(uploadedGif, 'NETSCAPE2.0'), isTrue);
      for (final leak in ['GIF-COMMENT-52.520N', 'XMP DataXMP', '52,31.2N', 'MakerNote-GIF', 'GIF-TRAILING-SECRET']) {
        expect(_containsAscii(uploadedGif, leak), isFalse, reason: 'GIF leaked $leak');
      }

      // 5. Unstripped HEIC is refused before a single HTTP upload request reaches the server.
      await expectLater(
        repo.uploadFile(
          ChatPickedFile(
            path: heicFile.path,
            name: 'unstripped.heic',
            mimeType: 'image/heic',
            sizeBytes: heicBytes.length,
            stripMetadata: true,
          ),
        ),
        throwsFormatException,
      );
      expect(received.length, 4);

      // 6. "Choose a file" upload (stripMetadata: false) leaves bytes completely untouched.
      await repo.uploadFile(
        ChatPickedFile(path: jpegFile.path, name: 'with_gps.jpg', mimeType: 'image/jpeg', sizeBytes: dirtyJpeg.length),
      );
      expect(received.length, 5);
      final uploadedFile = _extractMultipartFileBytes(received[4].$2, received[4].$1);
      expect(uploadedFile, equals(dirtyJpeg));
    },
  );

  for (final targetPlatform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('chat photo sources strip GPS metadata while Choose a file stays untouched on ${targetPlatform.name}', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = targetPlatform;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);

      final dir = Directory.systemTemp.createTempSync('neopbx_photo_ui_${targetPlatform.name}_');
      addTearDown(() => dir.deleteSync(recursive: true));
      final dirty = _jpegWithLocationMakerNoteAndThumbnails();
      final galleryPhoto = File('${dir.path}/gallery.jpg')..writeAsBytesSync(dirty);
      final cameraPhoto = File('${dir.path}/camera.jpg')..writeAsBytesSync(dirty);
      final plainFile = File('${dir.path}/original.jpg')..writeAsBytesSync(dirty);

      final platform = FakeChatPlatform(
        nextPhoto: ChatPickedFile(
          path: galleryPhoto.path,
          name: 'gallery.jpg',
          mimeType: 'image/jpeg',
          sizeBytes: dirty.length,
        ),
        nextCameraPhoto: ChatPickedFile(
          path: cameraPhoto.path,
          name: 'camera.jpg',
          mimeType: 'image/jpeg',
          sizeBytes: dirty.length,
        ),
        nextPickedFiles: [
          ChatPickedFile(path: plainFile.path, name: 'original.jpg', mimeType: 'image/jpeg', sizeBytes: dirty.length),
        ],
      );
      final repo = FakeChatRepository.fernhill();
      addTearDown(repo.dispose);

      await pumpApp(tester, chatRepositoryFor: (_) => repo, chatPlatform: platform);

      await tester.tap(find.text('Chat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jonas Weber'));
      await tester.pumpAndSettle();

      // Choose a photo -> uploaded bytes carry no GPS or device metadata.
      await tester.tap(find.bySemanticsLabel('Attach files'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose a photo'));
      await tester.pumpAndSettle();

      // Take a photo -> uploaded bytes carry no GPS or device metadata.
      await tester.tap(find.bySemanticsLabel('Attach files'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Take a photo'));
      await tester.pumpAndSettle();

      // Choose a file -> uploaded bytes stay identical to the original file.
      await tester.tap(find.bySemanticsLabel('Attach files'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Choose a file'));
      await tester.pumpAndSettle();

      await tester.tap(find.bySemanticsLabel('Send'));
      await tester.pumpAndSettle();

      final page = await repo.listMessages('1');
      final sent = page.items.last;
      expect(sent.attachments.map((a) => a.name).toList(), ['gallery.jpg', 'camera.jpg', 'original.jpg']);

      final uploadedGallery = await repo.downloadFile(sent.attachments[0]);
      final uploadedCamera = await repo.downloadFile(sent.attachments[1]);
      final uploadedOriginal = await repo.downloadFile(sent.attachments[2]);

      for (final uploaded in [uploadedGallery, uploadedCamera]) {
        expect(_containsAscii(uploaded, 'Exif'), isFalse);
        expect(_containsAscii(uploaded, 'iPhone-SN-998877'), isFalse);
        expect(_containsAscii(uploaded, '52,31.2N'), isFalse);
        expect(_containsBytes(uploaded, const [0x88, 0x25]), isFalse);
        expect(_containsAscii(uploaded, 'office roof'), isFalse);
        expect(uploaded.take(2), [0xFF, 0xD8]);
      }

      // "Choose a file" kept the exact original bytes including GPS.
      expect(uploadedOriginal, equals(dirty));
    });
  }

  testWidgets('refusing HEIC or unstrippable photo shows a plain localized instruction and never uploads', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('neopbx_heic_refused_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final heicBytes = Uint8List.fromList([
      0x00,
      0x00,
      0x00,
      0x18,
      ...ascii.encode('ftypheic'),
      ...utf8.encode('GPS 52.52N 13.405E'),
    ]);
    final heicFile = File('${dir.path}/IMG_0042.jpg')..writeAsBytesSync(heicBytes);

    final platform = FakeChatPlatform(
      photoUnsupported: true,
      nextPhoto: ChatPickedFile(
        path: heicFile.path,
        name: 'IMG_0042.jpg',
        mimeType: 'image/jpeg',
        sizeBytes: heicBytes.length,
      ),
    );
    final repo = FakeChatRepository.fernhill();
    addTearDown(repo.dispose);

    await pumpApp(tester, chatRepositoryFor: (_) => repo, chatPlatform: platform);
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jonas Weber'));
    await tester.pumpAndSettle();

    // 1. Native picker rejects an unstrippable photo with PlatformException('photo_unsupported').
    await tester.tap(find.bySemanticsLabel('Attach files'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a photo'));
    await tester.pumpAndSettle();

    const expectedNotice =
        'Location data could not be removed from this photo. Save it as JPEG or PNG, or use Choose a file.';
    expect(find.text(expectedNotice), findsOneWidget);

    // Clear the banner and let unstripped HEIC bytes reach Dart's second-pass upload check.
    platform.photoUnsupported = false;
    await tester.tap(find.bySemanticsLabel('Attach files'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose a photo'));
    await tester.pumpAndSettle();

    // Dart refuses to upload the unstripped HEIC bytes, deletes the temp path, and shows the same plain sentence.
    expect(find.text(expectedNotice), findsAtLeastNWidgets(1));
    expect(find.textContaining('FormatException'), findsNothing);
    expect(find.text('Retry'), findsNothing);
    expect(platform.deletedTempPaths, contains(heicFile.path));
  });

  testWidgets('German notice for unstrippable photos addresses the person with du', (tester) async {
    final platform = FakeChatPlatform(photoUnsupported: true);
    final repo = FakeChatRepository.fernhill();
    addTearDown(repo.dispose);

    await pumpApp(tester, locale: const Locale('de'), chatRepositoryFor: (_) => repo, chatPlatform: platform);
    await tester.tap(find.text('Chat'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Jonas Weber'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Dateien anhängen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Foto auswählen'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Standortdaten konnten aus diesem Foto nicht entfernt werden. Speichere es als JPEG oder PNG oder nutze Datei auswählen.',
      ),
      findsOneWidget,
    );
  });
}
