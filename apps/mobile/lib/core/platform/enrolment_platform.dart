import 'dart:async';

import 'package:flutter/services.dart';

/// Platform errors raised while scanning a QR code or picking a setup file.
enum EnrolmentPlatformFailure { cameraDenied, cameraUnavailable, fileReadFailed }

class EnrolmentPlatformException implements Exception {
  const EnrolmentPlatformException(this.failure);

  final EnrolmentPlatformFailure failure;

  @override
  String toString() => 'EnrolmentPlatformException($failure)';
}

/// Platform integration for QR code scanning (asking camera permission only on
/// first use), `.enrolment` file picking, and `neopbx://enrol#...` deep links.
abstract interface class EnrolmentPlatform {
  /// Opens the native QR scanner and returns the scanned text, or null when
  /// cancelled. Throws [EnrolmentPlatformException] if camera permission is
  /// denied or no camera is available.
  Future<String?> scanQrCode();

  /// Opens the system file picker for a `.enrolment` setup file and returns its
  /// UTF-8 contents, or null when cancelled.
  Future<String?> pickSetupFile();

  /// Returns and clears any `neopbx://enrol#...` link that launched the app.
  Future<String?> takeInitialLink();

  /// Emits `neopbx://enrol#...` deep links arriving while the app is running.
  Stream<String> get incomingLinks;
}

/// [EnrolmentPlatform] over `org.neopbx.app/enrolment`.
class PlatformEnrolmentPlatform implements EnrolmentPlatform {
  PlatformEnrolmentPlatform() {
    _channel.setMethodCallHandler(_handleIncoming);
  }

  static const _channel = MethodChannel('org.neopbx.app/enrolment');
  final _links = StreamController<String>.broadcast();

  Future<void> _handleIncoming(MethodCall call) async {
    if (call.method == 'onLink') {
      final raw = call.arguments;
      if (raw is String && raw.isNotEmpty) {
        _links.add(raw);
      }
    }
  }

  @override
  Future<String?> scanQrCode() async {
    try {
      final result = await _channel.invokeMethod<String>('scanQrCode');
      return result == null || result.isEmpty ? null : result;
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'camera_denied':
          throw const EnrolmentPlatformException(EnrolmentPlatformFailure.cameraDenied);
        case 'camera_unavailable':
          throw const EnrolmentPlatformException(EnrolmentPlatformFailure.cameraUnavailable);
        default:
          return null;
      }
    } on MissingPluginException {
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.cameraUnavailable);
    }
  }

  @override
  Future<String?> pickSetupFile() async {
    try {
      final result = await _channel.invokeMethod<String>('pickSetupFile');
      return result == null || result.isEmpty ? null : result;
    } on PlatformException {
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.fileReadFailed);
    } on MissingPluginException {
      throw const EnrolmentPlatformException(EnrolmentPlatformFailure.fileReadFailed);
    }
  }

  @override
  Future<String?> takeInitialLink() async {
    try {
      final result = await _channel.invokeMethod<String>('takeInitialLink');
      return result == null || result.isEmpty ? null : result;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Stream<String> get incomingLinks => _links.stream;

  void dispose() {
    _channel.setMethodCallHandler(null);
    unawaited(_links.close());
  }
}
