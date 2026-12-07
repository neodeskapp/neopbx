import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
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
/// Make/Model, device serial number, XMP, IPTC and a JPEG comment.
Uint8List _jpegWithLocationAndDeviceMetadata({int orientation = 1}) {
  // Build a big-endian TIFF structure with:
  //   IFD0: Make, Model, Orientation, GPSInfoIFDPointer (0x8825)
  //   GPS IFD: GPSLatitudeRef='N', GPSLatitude=52°31'12", GPSLongitudeRef='E', GPSLongitude=13°24'18"
  final makeBytes = utf8.encode('Apple\x00'); // 6 bytes
  final modelBytes = utf8.encode('iPhone-SN-998877\x00'); // 17 bytes -> pad to 18

  const ifd0Offset = 8;
  const ifd0Size = 2 + 4 * 12 + 4; // 54 bytes -> ends at 62
  const makeOffset = ifd0Offset + ifd0Size; // 62
  const modelOffset = makeOffset + 6; // 68
  const gpsIfdOffset = modelOffset + 18; // 86
  const gpsIfdSize = 2 + 4 * 12 + 4; // 54 bytes -> ends at 140
  const latValuesOffset = gpsIfdOffset + gpsIfdSize; // 140 (24 bytes)
  const lonValuesOffset = latValuesOffset + 24; // 164 (24 bytes)

  final tiff = BytesBuilder();
  void addU16(int v) => tiff.add([(v >> 8) & 0xFF, v & 0xFF]);
  void addU32(int v) => tiff.add([(v >> 24) & 0xFF, (v >> 16) & 0xFF, (v >> 8) & 0xFF, v & 0xFF]);
  void addEntry(int tag, int type, int count, int valueOrOffset) {
    addU16(tag);
    addU16(type);
    addU32(count);
    addU32(valueOrOffset);
  }

  // TIFF header ("MM", 42, IFD0=8)
  tiff.add(const [0x4D, 0x4D, 0x00, 0x2A]);
  addU32(ifd0Offset);

  // IFD0 (4 entries)
  addU16(4);
  addEntry(0x010F, 2, makeBytes.length, makeOffset); // Make
  addEntry(0x0110, 2, modelBytes.length, modelOffset); // Model / serial
  addEntry(0x0112, 3, 1, (orientation & 0xFFFF) << 16); // Orientation
  addEntry(0x8825, 4, 1, gpsIfdOffset); // GPSInfoIFDPointer
  addU32(0); // next IFD

  tiff
    ..add(makeBytes)
    ..add(modelBytes)
    ..addByte(0); // pad to 18 bytes

  // GPS IFD (4 entries)
  addU16(4);
  addEntry(0x0001, 2, 2, 0x4E000000); // GPSLatitudeRef = "N\0"
  addEntry(0x0002, 5, 3, latValuesOffset); // GPSLatitude (3 RATIONALs)
  addEntry(0x0003, 2, 2, 0x45000000); // GPSLongitudeRef = "E\0"
  addEntry(0x0004, 5, 3, lonValuesOffset); // GPSLongitude (3 RATIONALs)
  addU32(0);

  // 52° 31' 12" N
  for (final pair in [(52, 1), (31, 1), (12, 1)]) {
    addU32(pair.$1);
    addU32(pair.$2);
  }
  // 13° 24' 18" E
  for (final pair in [(13, 1), (24, 1), (18, 1)]) {
    addU32(pair.$1);
    addU32(pair.$2);
  }

  final exifPayload = BytesBuilder()
    ..add(utf8.encode('Exif\x00\x00'))
    ..add(tiff.takeBytes());
  final exifBytes = exifPayload.takeBytes();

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

  return Uint8List.fromList([
    0xFF, 0xD8, // SOI
    ...segment(0xE1, exifBytes), // APP1 EXIF with GPS + device serial
    ...segment(0xE1, xmpBytes), // APP1 XMP with GPS + serial
    ...segment(0xED, iptcBytes), // APP13 IPTC/Photoshop
    ...segment(0xFE, commentBytes), // COM comment
    ..._cleanJpeg.sublist(2), // rest of JPEG through EOI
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

Uint8List _pngWithLocationMetadata() {
  // Insert eXIf, tEXt, iTXt, tIME chunks before IEND (last 12 bytes of _cleanPng).
  final beforeIend = _cleanPng.sublist(0, _cleanPng.length - 12);
  final iend = _cleanPng.sublist(_cleanPng.length - 12);
  return Uint8List.fromList([
    ...beforeIend,
    ..._pngChunk('eXIf', utf8.encode('MM\x00*GPS:52.52,13.405;SN-998877')),
    ..._pngChunk('tEXt', utf8.encode('Comment\x00Office Berlin 52.52N')),
    ..._pngChunk('iTXt', utf8.encode('XML:com.adobe.xmp\x00\x00\x00\x00\x00GPSLatitude=52.52')),
    ..._pngChunk('tIME', const [0x07, 0xEA, 0x0C, 0x07, 0x0A, 0x1E, 0x00]),
    ...iend,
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
    'stripPhotoMetadata removes GPS, EXIF, serial, XMP, IPTC and comments from JPEG while keeping a valid image',
    () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final dirty = _jpegWithLocationAndDeviceMetadata();
      expect(_containsAscii(dirty, 'iPhone-SN-998877'), isTrue);
      expect(_containsAscii(dirty, '52,31.2N'), isTrue);
      expect(_containsBytes(dirty, const [0x88, 0x25]), isTrue); // GPSInfoIFDPointer

      final clean = stripPhotoMetadata(dirty);
      expect(_containsAscii(clean, 'Exif'), isFalse);
      expect(_containsAscii(clean, 'Apple'), isFalse);
      expect(_containsAscii(clean, 'iPhone-SN-998877'), isFalse);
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

  test('stripPhotoMetadata preserves non-default JPEG orientation while dropping GPS and device tags', () {
    final rotated = _jpegWithLocationAndDeviceMetadata(orientation: 6);
    final clean = stripPhotoMetadata(rotated);

    expect(_containsAscii(clean, 'Apple'), isFalse);
    expect(_containsAscii(clean, 'iPhone-SN-998877'), isFalse);
    expect(_containsAscii(clean, '52,31.2N'), isFalse);
    expect(_containsBytes(clean, const [0x88, 0x25]), isFalse); // GPSInfoIFDPointer gone
    // Minimal Orientation=6 EXIF segment (tag 0x0112, type 3, count 1, value 6) kept.
    expect(
      _containsBytes(clean, const [0x01, 0x12, 0x00, 0x03, 0x00, 0x00, 0x00, 0x01, 0x00, 0x06, 0x00, 0x00]),
      isTrue,
    );
  });

  test('stripPhotoMetadata removes eXIf, tEXt, iTXt and tIME from PNG while keeping a valid image', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final dirty = _pngWithLocationMetadata();
    expect(_containsAscii(dirty, '52.52'), isTrue);
    expect(_containsAscii(dirty, 'SN-998877'), isTrue);

    final clean = stripPhotoMetadata(dirty);
    expect(_containsAscii(clean, 'eXIf'), isFalse);
    expect(_containsAscii(clean, 'tEXt'), isFalse);
    expect(_containsAscii(clean, 'iTXt'), isFalse);
    expect(_containsAscii(clean, 'tIME'), isFalse);
    expect(_containsAscii(clean, '52.52'), isFalse);
    expect(_containsAscii(clean, 'SN-998877'), isFalse);

    final codec = await ui.instantiateImageCodec(clean);
    final frame = await codec.getNextFrame();
    expect(frame.image.width, 1);
    expect(frame.image.height, 1);
    frame.image.dispose();
    codec.dispose();
  });

  test('stripPhotoMetadata removes EXIF and XMP from WebP and clears VP8X flags', () {
    Uint8List chunk(String fourcc, List<int> payload) {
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

    final body = BytesBuilder()
      ..add(chunk('VP8X', const [0x0C, 0, 0, 0, 0, 0, 0, 0, 0, 0])) // EXIF + XMP bits set
      ..add(chunk('VP8 ', const [0x00, 0x00, 0x00, 0x00]))
      ..add(chunk('EXIF', utf8.encode('GPS 52.52N 13.405E SN-998877')))
      ..add(chunk('XMP ', utf8.encode('<xmp>Berlin</xmp>')));
    final bodyBytes = body.takeBytes();
    final riffSize = bodyBytes.length + 4;
    final webp = Uint8List.fromList([
      ...ascii.encode('RIFF'),
      riffSize & 0xFF,
      (riffSize >> 8) & 0xFF,
      (riffSize >> 16) & 0xFF,
      (riffSize >> 24) & 0xFF,
      ...ascii.encode('WEBP'),
      ...bodyBytes,
    ]);

    final clean = stripPhotoMetadata(webp);
    expect(_containsAscii(clean, 'EXIF'), isFalse);
    expect(_containsAscii(clean, 'XMP '), isFalse);
    expect(_containsAscii(clean, '52.52N'), isFalse);
    expect(_containsAscii(clean, 'Berlin'), isFalse);
    // VP8X flags byte at offset 12 + 8 = 20 has bits 0x0C cleared.
    expect(clean[20] & 0x0C, 0);
  });

  test('stripPhotoMetadata removes comment and XMP extensions from GIF while keeping frames and loop extension', () {
    final gif = Uint8List.fromList([
      ...ascii.encode('GIF89a'),
      1, 0, 1, 0, 0x80, 0, 0, // 1x1 logical screen with 2-colour global table
      0, 0, 0, 255, 255, 255, // global colour table
      // NETSCAPE2.0 loop extension (must be kept)
      0x21, 0xFF, 11, ...ascii.encode('NETSCAPE2.0'), 3, 1, 0, 0, 0,
      // Comment extension (must be dropped)
      0x21, 0xFE, 12, ...ascii.encode('GPS52.52,13E'), 0,
      // XMP application extension (must be dropped)
      0x21, 0xFF, 11, ...ascii.encode('XMP DataXMP'), 8, ...ascii.encode('SN-99887'), 0,
      // 1x1 image descriptor + LZW data
      0x2C, 0, 0, 0, 0, 1, 0, 1, 0, 0, 2, 2, 0x4C, 0x01, 0,
      // Trailer
      0x3B,
    ]);
    final clean = stripPhotoMetadata(gif);
    expect(_containsAscii(clean, 'NETSCAPE2.0'), isTrue);
    expect(_containsAscii(clean, 'GPS52.52'), isFalse);
    expect(_containsAscii(clean, 'XMP DataXMP'), isFalse);
    expect(_containsAscii(clean, 'SN-99887'), isFalse);
    expect(clean.last, 0x3B);
  });

  test('stripPhotoMetadata rejects unstripped HEIC or unknown photo formats instead of leaking metadata', () {
    final fakeHeic = Uint8List.fromList([
      0x00,
      0x00,
      0x00,
      0x18,
      ...ascii.encode('ftypheic'),
      ...utf8.encode('GPS 52.52N 13.405E'),
    ]);
    expect(() => stripPhotoMetadata(fakeHeic), throwsFormatException);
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
      final dirty = _jpegWithLocationAndDeviceMetadata();
      final photoFile = File('${dir.path}/with_gps.jpg')..writeAsBytesSync(dirty);

      final (address, _) = ServerAddress.parse('http://127.0.0.1:${server.port}', allowPlainHttp: true);
      final cookies = CookieJar();
      final conn = HttpConnectionFactory().connect(address!, cookies);
      final repo = ServerChatRepository(conn);
      addTearDown(() async {
        await repo.dispose();
        conn.close();
      });

      // 1. Photo upload (stripMetadata: true) removes GPS and identifying metadata.
      await repo.uploadFile(
        ChatPickedFile(
          path: photoFile.path,
          name: 'with_gps.jpg',
          mimeType: 'image/jpeg',
          sizeBytes: dirty.length,
          stripMetadata: true,
        ),
      );
      expect(received.length, 1);
      final uploadedPhoto = _extractMultipartFileBytes(received[0].$2, received[0].$1);
      expect(_containsAscii(uploadedPhoto, 'Exif'), isFalse);
      expect(_containsAscii(uploadedPhoto, 'iPhone-SN-998877'), isFalse);
      expect(_containsAscii(uploadedPhoto, '52,31.2N'), isFalse);
      expect(_containsBytes(uploadedPhoto, const [0x88, 0x25]), isFalse);
      expect(_containsAscii(uploadedPhoto, 'office roof'), isFalse);

      // 2. "Choose a file" upload (stripMetadata: false) leaves bytes completely untouched.
      await repo.uploadFile(
        ChatPickedFile(path: photoFile.path, name: 'with_gps.jpg', mimeType: 'image/jpeg', sizeBytes: dirty.length),
      );
      expect(received.length, 2);
      final uploadedFile = _extractMultipartFileBytes(received[1].$2, received[1].$1);
      expect(uploadedFile, equals(dirty));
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
      final dirty = _jpegWithLocationAndDeviceMetadata();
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
}
