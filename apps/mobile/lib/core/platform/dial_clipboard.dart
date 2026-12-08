import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// What [DialClipboard.probe] observed on app resume.
enum ClipboardProbeStatus {
  /// Empty, sensitive, or not a phone number.
  none,

  /// Clipboard generation has not changed since the last probe.
  unchanged,

  /// The OS detected a probable phone number without reading clipboard text
  /// (iOS `UIPasteboard.detectPatterns`).
  probablePhoneNumber,

  /// Short plain text read after inspecting metadata (Android `ClipDescription`).
  text,
}

/// Snapshot returned by [DialClipboard.probe]. Kept strictly in memory.
@immutable
class ClipboardProbe {
  const ClipboardProbe({required this.status, this.token, this.text});

  const ClipboardProbe.none({this.token}) : status = ClipboardProbeStatus.none, text = null;

  const ClipboardProbe.unchanged({this.token}) : status = ClipboardProbeStatus.unchanged, text = null;

  final ClipboardProbeStatus status;

  /// Opaque generation identifier (`changeCount` on iOS, clip `timestamp` on
  /// Android) used only in memory to avoid repeating an offer or re-reading.
  final String? token;

  /// Plain text when already read on Android; null on iOS until the user taps.
  final String? text;
}

/// Platform clipboard access for dial pad paste and resume smart paste.
/// Clipboard contents are never logged, stored to disk, or sent over the network.
abstract interface class DialClipboard {
  /// Probes the clipboard on resume using platform-appropriate privacy APIs.
  Future<ClipboardProbe> probe({String? lastSeenToken});

  /// Reads plain text from the clipboard after an explicit user gesture.
  Future<String?> readText();
}

/// [DialClipboard] backed by `org.neopbx.app/clipboard`, falling back to
/// Flutter's [Clipboard] for explicit [readText] on unsupported hosts.
class PlatformDialClipboard implements DialClipboard {
  const PlatformDialClipboard([MethodChannel? channel]) : _channel = channel ?? defaultChannel;

  static const defaultChannel = MethodChannel('org.neopbx.app/clipboard');

  final MethodChannel _channel;

  @override
  Future<ClipboardProbe> probe({String? lastSeenToken}) async {
    try {
      final raw = await _channel.invokeMapMethod<String, Object?>('probe', <String, Object?>{
        'lastSeenToken': lastSeenToken,
      });
      if (raw == null) return const ClipboardProbe.none();
      final token = raw['token'] as String?;
      return switch (raw['status']) {
        'unchanged' => ClipboardProbe.unchanged(token: token),
        'probable_phone_number' => ClipboardProbe(status: ClipboardProbeStatus.probablePhoneNumber, token: token),
        'text' => ClipboardProbe(status: ClipboardProbeStatus.text, token: token, text: raw['text'] as String?),
        _ => ClipboardProbe.none(token: token),
      };
    } on MissingPluginException {
      return const ClipboardProbe.none();
    } on PlatformException {
      return const ClipboardProbe.none();
    }
  }

  @override
  Future<String?> readText() async {
    try {
      return await _channel.invokeMethod<String>('readText');
    } on MissingPluginException {
      try {
        final data = await Clipboard.getData(Clipboard.kTextPlain);
        return data?.text;
      } on Object {
        return null;
      }
    } on PlatformException {
      return null;
    }
  }
}

/// Controllable [DialClipboard] fake for unit and widget tests.
class FakeDialClipboard implements DialClipboard {
  FakeDialClipboard({
    this.text,
    this.token,
    this.detectOnly = false,
    this.probablePhoneNumber = false,
    this.sensitive = false,
  });

  String? text;
  String? token;

  /// Simulates iOS `detectPatterns`: [probe] never returns [text] and does not
  /// count as a clipboard read; [readText] is called only after a user tap.
  bool detectOnly;
  bool probablePhoneNumber;
  bool sensitive;

  int probeCalls = 0;
  int readTextCalls = 0;
  String? lastProbeTokenArg;

  void setClip(String? newText, {required String newToken, bool? isPhoneNumber, bool isSensitive = false}) {
    text = newText;
    token = newToken;
    sensitive = isSensitive;
    if (isPhoneNumber != null) probablePhoneNumber = isPhoneNumber;
  }

  @override
  Future<ClipboardProbe> probe({String? lastSeenToken}) async {
    probeCalls++;
    lastProbeTokenArg = lastSeenToken;
    if (token != null && token == lastSeenToken) {
      return ClipboardProbe.unchanged(token: token);
    }
    if (sensitive || (text == null && !probablePhoneNumber)) {
      return ClipboardProbe.none(token: token);
    }
    if (detectOnly) {
      return probablePhoneNumber
          ? ClipboardProbe(status: ClipboardProbeStatus.probablePhoneNumber, token: token)
          : ClipboardProbe.none(token: token);
    }
    final current = text;
    if (current == null || current.isEmpty) return ClipboardProbe.none(token: token);
    return ClipboardProbe(status: ClipboardProbeStatus.text, token: token, text: current);
  }

  @override
  Future<String?> readText() async {
    readTextCalls++;
    return text;
  }
}
