import 'package:meta/meta.dart';

/// Short-lived SIP device credentials issued by the NeoPBX server.
@immutable
class SipCredentials {
  SipCredentials({
    required this.deviceId,
    required this.username,
    required this.password,
    required this.extension,
    required this.displayName,
    required this.domain,
    required this.expiresAt,
    this.socketPath = '/ws/sip',
    Map<String, String> socketHeaders = const <String, String>{},
  }) : socketHeaders = Map<String, String>.unmodifiable(socketHeaders);

  /// Device identifier used as the `?device=` query parameter on `/ws/sip`.
  final String deviceId;

  /// SIP username (`dev-<deviceId>`), used in From and Digest auth.
  final String username;

  /// Short-lived SIP password (expires after 12 hours on the server).
  final String password;

  /// Extension number of the user (for example `201`).
  final String extension;

  /// Display name shown in SIP headers and UI state.
  final String displayName;

  /// SIP domain host for URIs (`sip:<username>@<domain>`).
  final String domain;

  /// WebSocket path on the server, defaults to `/ws/sip`.
  final String socketPath;

  /// UTC timestamp when the password stops working.
  final DateTime expiresAt;

  /// Extra HTTP headers for the WebSocket upgrade (for example `Cookie`).
  final Map<String, String> socketHeaders;

  /// Builds the WebSocket URL for this device against [socketBase].
  Uri buildSocketUri(Uri socketBase) {
    final basePath = socketBase.path.endsWith('/')
        ? socketBase.path.substring(0, socketBase.path.length - 1)
        : socketBase.path;
    final cleanPath = socketPath.startsWith('/') ? socketPath : '/$socketPath';
    return socketBase.replace(
      path: '$basePath$cleanPath',
      queryParameters: <String, String>{
        ...socketBase.queryParameters,
        'device': deviceId,
      },
    );
  }

  /// Address of record for this device (`sip:<username>@<domain>`).
  String get sipUri => 'sip:$username@$domain';

  SipCredentials copyWith({
    String? deviceId,
    String? username,
    String? password,
    String? extension,
    String? displayName,
    String? domain,
    String? socketPath,
    DateTime? expiresAt,
    Map<String, String>? socketHeaders,
  }) {
    return SipCredentials(
      deviceId: deviceId ?? this.deviceId,
      username: username ?? this.username,
      password: password ?? this.password,
      extension: extension ?? this.extension,
      displayName: displayName ?? this.displayName,
      domain: domain ?? this.domain,
      socketPath: socketPath ?? this.socketPath,
      expiresAt: expiresAt ?? this.expiresAt,
      socketHeaders: socketHeaders ?? this.socketHeaders,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! SipCredentials) {
      return false;
    }
    return deviceId == other.deviceId &&
        username == other.username &&
        password == other.password &&
        extension == other.extension &&
        displayName == other.displayName &&
        domain == other.domain &&
        socketPath == other.socketPath &&
        expiresAt == other.expiresAt &&
        _mapEquals(socketHeaders, other.socketHeaders);
  }

  @override
  int get hashCode => Object.hash(
        deviceId,
        username,
        password,
        extension,
        displayName,
        domain,
        socketPath,
        expiresAt,
        Object.hashAllUnordered(
          socketHeaders.entries.map((e) => Object.hash(e.key, e.value)),
        ),
      );

  @override
  String toString() =>
      'SipCredentials(deviceId: $deviceId, username: $username, '
      'extension: $extension, domain: $domain, expiresAt: $expiresAt)';
}

/// Interface implemented by the app to fetch and renew device SIP credentials.
abstract interface class CredentialProvider {
  /// Returns current or freshly issued credentials for this device.
  ///
  /// Implementations throw [CallEngineException] on refused requests
  /// (`signedOut`, `noExtension`, `deviceDisabled`, `network`, `server`).
  Future<SipCredentials> fetchCredentials();
}

/// Function-backed [CredentialProvider] for quick wiring and tests.
class CallbackCredentialProvider implements CredentialProvider {
  const CallbackCredentialProvider(this._fetch);

  final Future<SipCredentials> Function() _fetch;

  @override
  Future<SipCredentials> fetchCredentials() => _fetch();
}

bool _mapEquals(Map<String, String> a, Map<String, String> b) {
  if (a.length != b.length) {
    return false;
  }
  for (final entry in a.entries) {
    if (b[entry.key] != entry.value) {
      return false;
    }
  }
  return true;
}
