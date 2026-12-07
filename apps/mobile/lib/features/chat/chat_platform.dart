import 'dart:io';

import 'package:flutter/services.dart';

import 'chat_models.dart';

/// Platform capabilities chat needs: opening links in the system browser,
/// picking files and photos, taking a photo, opening or saving received files
/// and locating the app's private cache folder.
///
/// Production code uses [PlatformChatPlatform] over
/// `org.neopbx.app/chat_platform`; tests override `chatPlatformProvider` with
/// [FakeChatPlatform].
abstract interface class ChatPlatform {
  /// Opens [url] in the system browser (or mail client for `mailto:`).
  Future<bool> openUrl(Uri url);

  /// Lets the person choose one or more files from the phone.
  Future<List<ChatPickedFile>> pickFiles({List<String> allowedExtensions = const []});

  /// Lets the person choose one photo from the phone.
  Future<ChatPickedFile?> pickPhoto();

  /// Takes a photo with the phone's camera; throws [PlatformException] with
  /// code `camera_unavailable` when no camera exists.
  Future<ChatPickedFile?> takePhoto();

  /// Opens a downloaded file through the system viewer / share sheet.
  Future<bool> openFile(String localPath, {required String mimeType, required String fileName});

  /// Saves a downloaded file through the system (document creator on Android,
  /// share/Files sheet on iOS).
  Future<bool> saveFile(String localPath, {required String mimeType, required String fileName});

  /// Returns the private directory where per-system chat caches live.
  Future<Directory?> cacheRoot();
}

/// [ChatPlatform] backed by the native channel `org.neopbx.app/chat_platform`
/// (`ios/Runner/AppDelegate.swift`, `android/.../ChatPlatform.kt`).
class PlatformChatPlatform implements ChatPlatform {
  const PlatformChatPlatform();

  static const channel = MethodChannel('org.neopbx.app/chat_platform');

  @override
  Future<bool> openUrl(Uri url) async {
    try {
      final ok = await channel.invokeMethod<bool>('openUrl', {'url': url.toString()});
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<List<ChatPickedFile>> pickFiles({List<String> allowedExtensions = const []}) async {
    try {
      final raw = await channel.invokeListMethod<Object?>('pickFiles', {'extensions': allowedExtensions});
      if (raw == null) return const [];
      return [
        for (final entry in raw)
          if (entry is Map) _parseFile(entry),
      ];
    } on MissingPluginException {
      return const [];
    }
  }

  @override
  Future<ChatPickedFile?> pickPhoto() async {
    try {
      final raw = await channel.invokeMapMethod<Object?, Object?>('pickPhoto');
      return raw == null ? null : _parseFile(raw);
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Future<ChatPickedFile?> takePhoto() async {
    try {
      final raw = await channel.invokeMapMethod<Object?, Object?>('takePhoto');
      return raw == null ? null : _parseFile(raw);
    } on MissingPluginException {
      throw PlatformException(code: 'camera_unavailable');
    }
  }

  @override
  Future<bool> openFile(String localPath, {required String mimeType, required String fileName}) async {
    try {
      final ok = await channel.invokeMethod<bool>('openFile', {
        'path': localPath,
        'mimeType': mimeType,
        'fileName': fileName,
      });
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> saveFile(String localPath, {required String mimeType, required String fileName}) async {
    try {
      final ok = await channel.invokeMethod<bool>('saveFile', {
        'path': localPath,
        'mimeType': mimeType,
        'fileName': fileName,
      });
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<Directory?> cacheRoot() async {
    try {
      final path = await channel.invokeMethod<String>('cacheDir');
      if (path == null || path.isEmpty) return null;
      return Directory(path);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  static ChatPickedFile _parseFile(Map<Object?, Object?> map) => ChatPickedFile(
    path: map['path'] as String? ?? '',
    name: map['name'] as String? ?? 'file',
    mimeType: map['mimeType'] as String? ?? 'application/octet-stream',
    sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
  );
}

/// Configurable fake [ChatPlatform] for widget and unit tests.
class FakeChatPlatform implements ChatPlatform {
  FakeChatPlatform({
    this.nextPickedFiles = const [],
    this.nextPhoto,
    this.nextCameraPhoto,
    this.cameraUnavailable = false,
    this.openUrlResult = true,
    this.openFileResult = true,
    this.saveFileResult = true,
    this.directory,
  });

  List<ChatPickedFile> nextPickedFiles;
  ChatPickedFile? nextPhoto;
  ChatPickedFile? nextCameraPhoto;
  bool cameraUnavailable;
  bool openUrlResult;
  bool openFileResult;
  bool saveFileResult;
  Directory? directory;

  final openedUrls = <Uri>[];
  final openedFiles = <(String, String, String)>[];
  final savedFiles = <(String, String, String)>[];

  @override
  Future<bool> openUrl(Uri url) async {
    openedUrls.add(url);
    return openUrlResult;
  }

  @override
  Future<List<ChatPickedFile>> pickFiles({List<String> allowedExtensions = const []}) async => nextPickedFiles;

  @override
  Future<ChatPickedFile?> pickPhoto() async => nextPhoto;

  @override
  Future<ChatPickedFile?> takePhoto() async {
    if (cameraUnavailable) {
      throw PlatformException(code: 'camera_unavailable');
    }
    return nextCameraPhoto;
  }

  @override
  Future<bool> openFile(String localPath, {required String mimeType, required String fileName}) async {
    openedFiles.add((localPath, mimeType, fileName));
    return openFileResult;
  }

  @override
  Future<bool> saveFile(String localPath, {required String mimeType, required String fileName}) async {
    savedFiles.add((localPath, mimeType, fileName));
    return saveFileResult;
  }

  @override
  Future<Directory?> cacheRoot() async => directory;
}
