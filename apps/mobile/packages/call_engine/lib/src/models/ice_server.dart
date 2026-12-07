import 'package:meta/meta.dart';

/// One STUN or TURN ICE server entry passed into WebRTC peer connections.
@immutable
class IceServer {
  IceServer({
    required List<String> urls,
    this.username,
    this.credential,
  }) : urls = List<String>.unmodifiable(urls);

  final List<String> urls;
  final String? username;
  final String? credential;

  /// Converts this entry into the map format expected by `flutter_webrtc`.
  Map<String, Object?> toRtcMap() {
    return <String, Object?>{
      'urls': urls.length == 1 ? urls.first : urls,
      if (username != null && username!.isNotEmpty) 'username': username,
      if (credential != null && credential!.isNotEmpty)
        'credential': credential,
    };
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other is! IceServer) {
      return false;
    }
    if (urls.length != other.urls.length) {
      return false;
    }
    for (var i = 0; i < urls.length; i++) {
      if (urls[i] != other.urls[i]) {
        return false;
      }
    }
    return username == other.username && credential == other.credential;
  }

  @override
  int get hashCode => Object.hash(Object.hashAll(urls), username, credential);

  @override
  String toString() => 'IceServer(urls: $urls, hasAuth: ${username != null})';
}

/// Optional provider for refreshing ICE servers from the server API.
abstract interface class IceServerProvider {
  Future<List<IceServer>> fetchIceServers();
}

/// Function-backed [IceServerProvider].
class CallbackIceServerProvider implements IceServerProvider {
  const CallbackIceServerProvider(this._fetch);

  final Future<List<IceServer>> Function() _fetch;

  @override
  Future<List<IceServer>> fetchIceServers() => _fetch();
}
