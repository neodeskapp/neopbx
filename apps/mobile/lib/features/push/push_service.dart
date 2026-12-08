import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:telecom/telecom.dart' as tc;

import '../../core/api/api_caller.dart';
import '../../core/storage/stores.dart';
import '../calls/call_service.dart';
import 'push_api.dart';

/// Finds the push routes of a signed-in phone system, null when it is not.
typedef PushApiResolver = Future<PushServerApi?> Function(String systemId);

/// Records a [SecretStore] key as belonging to a phone system, so signing out
/// and removing the system delete it.
typedef SystemSecretKeyRecorder = Future<void> Function(String systemId, String key);

/// Where a message or voicemail wake ends up: a notification, if the
/// person's notification settings allow it.
abstract interface class PushAlertSink {
  Future<void> message({required String systemId, required String conversationId});

  Future<void> voicemail({required String systemId, required String messageId});
}

/// What this install keeps per phone system for push.
class PushSystemState {
  const PushSystemState({required this.deviceId, required this.credential, this.serverId = ''});

  factory PushSystemState.fromJson(Map<String, Object?> json) => PushSystemState(
    deviceId: json['device_id'] as String? ?? '',
    credential: json['credential'] as String? ?? '',
    serverId: json['server_id'] as String? ?? '',
  );

  /// The calling device the registration belongs to.
  final String deviceId;

  /// The device credential: reads pending items without a session.
  final String credential;

  /// The relay's id of the phone system; wakes carry it.
  final String serverId;

  PushSystemState withServerId(String id) => PushSystemState(deviceId: deviceId, credential: credential, serverId: id);

  Map<String, Object?> toJson() => {'device_id': deviceId, 'credential': credential, 'server_id': serverId};
}

/// Push for the phone app (docs/mobile.md, "Push"): registers this install's
/// push tokens with every signed-in phone system, renews them when the
/// platform changes them, and turns wakes into a ringing call or a
/// notification. A wake carries no caller data: the caller, the call's state
/// and the message come from the person's own server.
class PushService {
  PushService({
    required this._telecom,
    required this._calls,
    required this._secrets,
    required this._apiFor,
    required this._recordSecretKey,
    required this._alerts,
    this.ringPoll = const Duration(seconds: 4),
    Random? random,
  }) : _random = random ?? Random.secure();

  final tc.Telecom _telecom;
  final MobileCallService _calls;
  final SecretStore _secrets;
  final PushApiResolver _apiFor;
  final SystemSecretKeyRecorder _recordSecretKey;
  final PushAlertSink _alerts;
  final Random _random;

  /// How often the server is asked whether a call a push rang still rings.
  final Duration ringPoll;

  final StreamController<tc.PushTokens> _tokenChanges = StreamController<tc.PushTokens>.broadcast();
  final Map<String, PushSystemState?> _states = <String, PushSystemState?>{};
  final Set<String> _registered = <String>{};
  final Map<String, Future<void>> _syncs = <String, Future<void>>{};
  final Map<String, String> _handles = <String, String>{};
  final Map<String, Timer> _polls = <String, Timer>{};
  // Handles of wakes handled already: the event and the platform's list of
  // recent wakes can both bring one.
  final Set<String> _seenWakes = <String>{};
  final Completer<void> _systemsKnown = Completer<void>();
  Set<String> _signedIn = const <String>{};
  StreamSubscription<tc.TelecomEvent>? _eventsSub;
  StreamSubscription<AppDevice>? _devicesSub;
  tc.PushTokens? _tokens;
  bool _disposed = false;

  static String stateKey(String systemId) => 'push.$systemId';

  // What happened to a wake, for `adb logcat` in debug builds: kinds,
  // states and error codes only, never a caller, a number or a token.
  static void _trace(String what) {
    if (kDebugMode) debugPrint('NeoPBX push: $what');
  }

  /// The platform's push tokens, null until the platform answered.
  tc.PushTokens? get tokens => _tokens;

  /// Every change of the platform's push tokens.
  Stream<tc.PushTokens> get tokenChanges => _tokenChanges.stream;

  /// Whether [systemId] has this install's push registration and the relay's
  /// id for it, so a wake can reach this phone.
  bool isRegistered(String systemId) =>
      (_states[systemId]?.serverId.isNotEmpty ?? false) && _registered.any((k) => k.startsWith('$systemId|'));

  /// Starts listening for wakes and token changes, and asks the platform for
  /// its tokens.
  Future<void> start() async {
    _eventsSub ??= _telecom.events.listen(_onEvent);
    _devicesSub ??= _calls.appDeviceChanges.listen((device) => unawaited(_sync(device.systemId)));
    // A wake that started the app may have reached the engine before this
    // listened; the platform keeps the recent ones.
    try {
      for (final wake in await _telecom.takeRecentWakes()) {
        _onEvent(wake);
      }
    } on Object {
      // Hosts without the telecom plugin.
    }
    try {
      _setTokens(await _telecom.registerForPush());
    } on Object {
      // Hosts without the telecom plugin.
    }
  }

  /// The phone systems that are signed in now. A system that left the list
  /// is forgotten here; its stored state goes with its sign-in.
  void syncSystems(Iterable<String> signedIn) {
    if (_disposed) return;
    _signedIn = Set.unmodifiable(signedIn);
    for (final id in _states.keys.toList(growable: false)) {
      if (!_signedIn.contains(id)) {
        _states.remove(id);
        _registered.removeWhere((k) => k.startsWith('$id|'));
        _polls.remove(id)?.cancel();
      }
    }
    if (!_systemsKnown.isCompleted) _systemsKnown.complete();
    for (final id in _signedIn) {
      unawaited(_sync(id));
    }
  }

  void _setTokens(tc.PushTokens tokens) {
    if (_tokens == tokens) return;
    _tokens = tokens;
    if (!_tokenChanges.isClosed) _tokenChanges.add(tokens);
    for (final id in _signedIn) {
      unawaited(_sync(id));
    }
  }

  List<PushRegistration> _registrations(String credential) {
    final t = _tokens;
    if (t == null) return const [];
    return [
      if (t.fcmToken case final token? when token.isNotEmpty)
        PushRegistration(platform: 'android', token: token, deviceCredential: credential),
      if (t.voipToken case final token? when token.isNotEmpty)
        PushRegistration(platform: 'ios_voip', token: token, deviceCredential: credential),
      if (t.alertToken case final token? when token.isNotEmpty)
        PushRegistration(platform: 'ios_alert', token: token, deviceCredential: credential),
    ];
  }

  Future<void> _sync(String systemId) {
    final previous = _syncs[systemId] ?? Future<void>.value();
    final next = previous.then((_) => _syncNow(systemId)).catchError((Object _) {});
    _syncs[systemId] = next;
    return next;
  }

  Future<void> _syncNow(String systemId) async {
    if (_disposed || !_signedIn.contains(systemId)) return;
    final device = _calls.appDeviceOf(systemId);
    if (device == null || _tokens == null) return;
    var state = await _state(systemId);
    if (state == null || state.deviceId != device.deviceId || state.credential.isEmpty) {
      // A new sign-in or a new calling device: a new credential, and the
      // server forgets the old registration's items.
      state = PushSystemState(deviceId: device.deviceId, credential: newDeviceCredential(_random));
      await _saveState(systemId, state);
      _registered.removeWhere((k) => k.startsWith('$systemId|'));
    }
    final registrations = _registrations(state.credential);
    if (registrations.isEmpty) return;
    final api = await _apiFor(systemId);
    if (api == null) return;
    for (final registration in registrations) {
      final key = '$systemId|${device.deviceId}|${registration.platform}|${registration.token}';
      if (_registered.contains(key)) continue;
      try {
        final serverId = await api.register(
          deviceId: device.deviceId,
          sipPassword: device.sipPassword,
          registration: registration,
        );
        _registered.add(key);
        _trace('registered ${registration.platform}, relay id ${serverId.isNotEmpty}');
        if (serverId.isNotEmpty && serverId != state!.serverId) {
          state = state.withServerId(serverId);
          await _saveState(systemId, state);
        }
        // A push can reach this phone now: an app without a screen may
        // unregister (#868).
        _calls.checkIdle();
      } on ApiException catch (e) {
        _trace('registration ${registration.platform}: ${e.failure.name} ${e.status} ${e.code}');
        // Tried again with the next credentials or token.
      }
    }
  }

  Future<PushSystemState?> _state(String systemId) async {
    if (_states.containsKey(systemId)) return _states[systemId];
    PushSystemState? state;
    try {
      final raw = await _secrets.read(stateKey(systemId));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, Object?>) state = PushSystemState.fromJson(decoded);
      }
    } on Object {
      state = null;
    }
    if (_signedIn.contains(systemId)) _states[systemId] = state;
    return state;
  }

  Future<void> _saveState(String systemId, PushSystemState state) async {
    if (!_signedIn.contains(systemId)) return;
    _states[systemId] = state;
    await _secrets.write(stateKey(systemId), jsonEncode(state.toJson()));
    await _recordSecretKey(systemId, stateKey(systemId));
  }

  /// The signed-in phone system a wake is for, by the relay's server id.
  Future<(String, PushSystemState)?> _systemFor(String serverId) async {
    if (serverId.isEmpty) return null;
    await _systemsKnown.future.timeout(const Duration(seconds: 10), onTimeout: () {});
    for (final id in _signedIn) {
      final state = await _state(id);
      if (state != null && state.serverId == serverId) return (id, state);
    }
    return null;
  }

  void _onEvent(tc.TelecomEvent event) {
    if (_disposed) return;
    switch (event) {
      case tc.PushTokensChangedEvent(:final tokens):
        _setTokens(tokens);
      case tc.PushWakeReceivedEvent(:final payload, :final provisionalCallId):
        unawaited(_onWake(payload, provisionalCallId));
      case tc.CallEndedEvent(:final callId):
        _handles.remove(callId);
      default:
        break;
    }
  }

  Future<void> _onWake(tc.PushWakePayload payload, String? provisionalCallId) async {
    if (!_seenWakes.add('${payload.serverId}|${payload.handle}|${payload.kind.name}')) return;
    if (_seenWakes.length > 200) _seenWakes.remove(_seenWakes.first);
    _trace('wake ${payload.kind.name}, ringing ${provisionalCallId != null}, systems ${_signedIn.length}');
    switch (payload.kind) {
      case tc.PushWakeKind.incomingCall:
        if (provisionalCallId == null || payload.alreadyEnded) return;
        await _onCallWake(payload, provisionalCallId);
      case tc.PushWakeKind.callEndedElsewhere:
        // The native side took the call off the screen already.
        if (provisionalCallId != null) _handles.remove(provisionalCallId);
      case tc.PushWakeKind.alert:
        await _onAlertWake(payload);
    }
  }

  Future<void> _onCallWake(tc.PushWakePayload payload, String provisionalCallId) async {
    if (_handles.containsKey(provisionalCallId)) return;
    final target = await _systemFor(payload.serverId);
    if (_disposed) return;
    if (target == null) {
      _trace('wake for no signed-in phone system');
      // Not a phone system signed in on this phone (any more).
      await _calls.dropPushCall(provisionalCallId);
      return;
    }
    final (systemId, _) = target;
    _handles[provisionalCallId] = payload.handle;
    _calls.trackPushCall(systemId: systemId, provisionalTelecomId: provisionalCallId);
    await _resolveCall(systemId, provisionalCallId);
    _ensurePolling(systemId);
  }

  Future<void> _resolveCall(String systemId, String provisionalCallId) async {
    final handle = _handles[provisionalCallId];
    if (handle == null || !_calls.hasPushCall(provisionalCallId)) {
      _handles.remove(provisionalCallId);
      return;
    }
    final state = await _state(systemId);
    final api = await _apiFor(systemId);
    if (state == null || api == null || !_signedIn.contains(systemId)) {
      _trace('call wake without state ${state != null} or connection ${api != null}');
      _handles.remove(provisionalCallId);
      await _calls.dropPushCall(provisionalCallId);
      return;
    }
    List<PushItem> items;
    try {
      items = await api.pending(deviceId: state.deviceId, deviceCredential: state.credential, handle: handle);
    } on ApiException catch (e) {
      _trace('pending items: ${e.failure.name} ${e.status} ${e.code}');
      if (e.failure == ApiFailure.refused && (e.status == 401 || e.status == 404)) {
        // The credential belongs to a sign-in that ended.
        _handles.remove(provisionalCallId);
        await _calls.dropPushCall(provisionalCallId);
      }
      // Otherwise the network failed: the next poll asks again.
      return;
    }
    final item = items.where((i) => i.kind == 'incoming_call' && i.handle == handle).firstOrNull;
    _trace('call item ${item?.state ?? 'gone'}');
    await _calls.resolvePushCall(
      provisionalCallId,
      callId: item?.itemId,
      state: item?.state ?? '',
      fromName: item?.fromName ?? '',
      fromNumber: item?.fromNumber ?? '',
    );
    if (!_calls.hasPushCall(provisionalCallId)) _handles.remove(provisionalCallId);
  }

  void _ensurePolling(String systemId) {
    if (_polls.containsKey(systemId) || _disposed) return;
    _polls[systemId] = Timer.periodic(ringPoll, (_) => unawaited(_poll(systemId)));
  }

  Future<void> _poll(String systemId) async {
    final ringing = _calls.pushCallsOf(systemId).keys.where(_handles.containsKey).toList(growable: false);
    if (ringing.isEmpty) {
      _polls.remove(systemId)?.cancel();
      return;
    }
    for (final provisional in ringing) {
      await _resolveCall(systemId, provisional);
    }
  }

  Future<void> _onAlertWake(tc.PushWakePayload payload) async {
    final target = await _systemFor(payload.serverId);
    if (target == null || _disposed) return;
    final (systemId, state) = target;
    final api = await _apiFor(systemId);
    if (api == null) return;
    List<PushItem> items;
    try {
      items = await api.pending(deviceId: state.deviceId, deviceCredential: state.credential, handle: payload.handle);
    } on ApiException {
      return;
    }
    for (final item in items) {
      if (item.handle != payload.handle) continue;
      switch (item.kind) {
        case 'message':
          await _alerts.message(systemId: systemId, conversationId: item.itemId);
        case 'voicemail':
          await _alerts.voicemail(systemId: systemId, messageId: item.itemId);
      }
    }
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final timer in _polls.values) {
      timer.cancel();
    }
    _polls.clear();
    await _eventsSub?.cancel();
    await _devicesSub?.cancel();
    await _tokenChanges.close();
  }
}

/// A device credential as docs/push-relay.md asks: two independent random
/// 16-byte values, each in unpadded base64url.
String newDeviceCredential(Random random) {
  String part() =>
      base64Url.encode(List<int>.generate(16, (_) => random.nextInt(256), growable: false)).replaceAll('=', '');
  return part() + part();
}
