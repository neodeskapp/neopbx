import 'dart:convert';
import 'dart:io';

import '../../core/api/api_caller.dart';
import '../../core/api/app_api_caller.dart';
import '../../core/api/http_api_caller.dart' as http show appVersion;
import '../../core/api/http_api_caller.dart' hide appVersion;
import '../../core/api/server_address.dart';
import '../../core/phone_systems/connection.dart';

/// One push registration of this install (docs/push-relay.md, "Phone system API").
class PushRegistration {
  const PushRegistration({
    required this.platform,
    required this.token,
    required this.deviceCredential,
    this.appVersion = http.appVersion,
    this.appId = 'org.neopbx.app',
  });

  /// `android`, `ios_voip` or `ios_alert`.
  final String platform;
  final String token;
  final String deviceCredential;
  final String appVersion;
  final String appId;

  /// `voip` for `ios_voip`, `alert` for the others.
  String get kind => platform == 'ios_voip' ? 'voip' : 'alert';

  Map<String, Object?> toJson() => {
    'platform': platform,
    'kind': kind,
    'token': token,
    'app_version': appVersion,
    'app_id': appId,
    'device_credential': deviceCredential,
  };
}

/// One item a wake is about, read with the device credential.
class PushItem {
  const PushItem({
    required this.handle,
    required this.kind,
    required this.itemId,
    required this.state,
    this.fromName = '',
    this.fromNumber = '',
  });

  factory PushItem.fromJson(Map<String, Object?> json) => PushItem(
    handle: json['handle'] as String? ?? '',
    kind: json['kind'] as String? ?? '',
    itemId: json['item_id'] as String? ?? '',
    state: json['state'] as String? ?? '',
    fromName: json['from_name'] as String? ?? '',
    fromNumber: json['from_number'] as String? ?? '',
  );

  final String handle;

  /// `incoming_call`, `message` or `voicemail`.
  final String kind;

  /// The call id, the conversation id or the voicemail message id.
  final String itemId;

  /// `ringing` or `missed` for a call, `new` for the others.
  final String state;
  final String fromName;
  final String fromNumber;
}

/// The push routes of one phone system.
abstract interface class PushServerApi {
  /// Saves [registration] for this install's calling device and answers the
  /// relay's server id (empty while the relay is off or not registered yet).
  Future<String> register({
    required String deviceId,
    required String sipPassword,
    required PushRegistration registration,
  });

  /// Removes every push registration of this install's calling device.
  Future<void> remove({required String deviceId, required String sipPassword});

  /// The items waiting for this device, or only the one of [handle]. Needs no
  /// session, only the device credential, so it works right after a wake.
  Future<List<PushItem>> pending({required String deviceId, required String deviceCredential, String? handle});
}

/// [PushServerApi] over a signed-in [ServerConnection].
class ServerPushApi implements PushServerApi {
  ServerPushApi(this.connection, {HttpClient? client}) : _client = client ?? secureHttpClient();

  final ServerConnection connection;
  final HttpClient _client;

  ServerAddress get _address => connection.address;

  Future<Object?> _withSipPassword(String method, String path, String sipPassword, {Object? body}) {
    final caller = connection.caller;
    if (caller is! AppApiCaller) {
      throw const ApiException(ApiFailure.refused, code: 'app_session_required');
    }
    return caller.jsonWithHeaders(method, path, body: body, headers: {'X-Neopbx-Sip-Password': sipPassword});
  }

  @override
  Future<String> register({
    required String deviceId,
    required String sipPassword,
    required PushRegistration registration,
  }) async {
    final data = await _withSipPassword(
      'PUT',
      '/api/me/devices/${Uri.encodeComponent(deviceId)}/push',
      sipPassword,
      body: registration.toJson(),
    );
    return data is Map<String, Object?> ? (data['server_id'] as String? ?? '') : '';
  }

  @override
  Future<void> remove({required String deviceId, required String sipPassword}) async {
    await _withSipPassword('DELETE', '/api/me/devices/${Uri.encodeComponent(deviceId)}/push', sipPassword);
  }

  @override
  Future<List<PushItem>> pending({required String deviceId, required String deviceCredential, String? handle}) async {
    final response = await sendHttpRequest(
      client: _client,
      address: _address,
      method: 'GET',
      path: '/api/me/devices/${Uri.encodeComponent(deviceId)}/push/pending',
      query: {'handle': ?handle, 'limit': '20', 'offset': '0'},
      headers: {'Authorization': 'Device $deviceCredential'},
      timeout: const Duration(seconds: 10),
    );
    final error = readEnvelope(response);
    if (error != null) throw error;
    final decoded = response.body.isEmpty ? null : jsonDecode(response.text);
    final data = decoded is Map<String, Object?> ? decoded['data'] : null;
    final items = data is Map<String, Object?> ? data['items'] : null;
    if (items is! List) return const [];
    return [
      for (final item in items)
        if (item is Map<String, Object?>) PushItem.fromJson(item),
    ];
  }
}
