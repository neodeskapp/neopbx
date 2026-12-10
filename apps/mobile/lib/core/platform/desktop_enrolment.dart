import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart';

import 'enrolment_platform.dart';

/// Opens a file and returns its bytes, or null when the person cancelled.
typedef SetupFileOpener = Future<List<int>?> Function();

/// [EnrolmentPlatform] on a computer: no camera scanner (the setup code is
/// on the same screen; its link or file is the way in), the system's file
/// dialog for a `.enrolment` file.
class DesktopEnrolmentPlatform implements EnrolmentPlatform {
  DesktopEnrolmentPlatform({SetupFileOpener? openFile}) : _openFile = openFile ?? _openWithFileSelector;

  /// A setup file is a few hundred bytes; anything far larger is no setup
  /// file and is not read into memory.
  static const maxSetupFileBytes = 64 * 1024;

  final SetupFileOpener _openFile;
  final _links = StreamController<String>.broadcast();

  static Future<List<int>?> _openWithFileSelector() async {
    final file = await openFile(
      acceptedTypeGroups: const [
        XTypeGroup(label: 'NeoPBX', extensions: ['enrolment'], uniformTypeIdentifiers: ['public.data']),
      ],
    );
    if (file == null) return null;
    if (await file.length() > maxSetupFileBytes) {
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.fileReadFailed);
    }
    return file.readAsBytes();
  }

  @override
  Future<String?> scanQrCode() async =>
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.cameraUnavailable);

  @override
  Future<String?> pickSetupFile() async {
    final List<int>? bytes;
    try {
      bytes = await _openFile();
    } on EnrolmentPlatformException {
      rethrow;
    } on Object {
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.fileReadFailed);
    }
    if (bytes == null) return null;
    if (bytes.length > maxSetupFileBytes) {
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.fileReadFailed);
    }
    try {
      final text = utf8.decode(bytes);
      return text.trim().isEmpty ? null : text;
    } on FormatException {
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.fileReadFailed);
    }
  }

  @override
  Future<String?> takeInitialLink() async => null;

  @override
  Stream<String> get incomingLinks => _links.stream;

  void dispose() => unawaited(_links.close());
}
