import 'dart:async';

import 'package:call_engine/call_engine.dart';
import 'package:sip_core/sip_core.dart';

/// One SIP account on the native engine, and what it needs from the app.
class NativeCallEngineConfig {
  NativeCallEngineConfig({
    required this.accountId,
    required this.account,
    SipCore? core,
    this.engineConfig = const SipEngineConfig(),
    AudioRouteController? audioRouteController,
    this.connectivityMonitor = const StaticConnectivityMonitor(),
    this.echoCancellation = true,
    this.noiseSuppression = true,
    this.endedCallRetention = const Duration(seconds: 5),
    DateTime Function()? clock,
  }) : core = core ?? SipCore.instance,
       audioRouteController = audioRouteController ?? NoopAudioRouteController(),
       clock = clock ?? _utcNow;

  /// The account's name in the engine; unique among the accounts of [core].
  final String accountId;

  /// Address, password, transport, media encryption and the rest.
  final SipAccountConfig account;

  /// The native engine. Every account of the app shares one.
  final SipCore core;

  /// How the engine starts when this is its first account.
  final SipEngineConfig engineConfig;

  /// Earpiece, speaker, Bluetooth and the system's audio session.
  final AudioRouteController audioRouteController;

  /// Network changes; the account registers again when the network is back.
  final ConnectivityMonitor connectivityMonitor;

  /// Echo cancellation on the desktops (the phones' systems do their own).
  final bool echoCancellation;

  /// Noise suppression at the start.
  final bool noiseSuppression;

  /// How long an ended call stays in the state for the call screen.
  final Duration endedCallRetention;

  final DateTime Function() clock;

  static DateTime _utcNow() => DateTime.now().toUtc();
}

/// The [CallEngine] for one plain SIP account on the native engine
/// (package `sip_core`: baresip with the system's audio drivers).
///
/// Several of them share one [SipCore]: each adds its account when it
/// starts and takes it out when it stops, and the engine stops with the last.
class NativeCallEngine implements CallEngine {
  NativeCallEngine(this._config)
    : _noiseSuppression = _config.noiseSuppression,
      _audioRoute = _config.audioRouteController.currentRoute {
    _state = _buildState();
  }

  final NativeCallEngineConfig _config;

  static final Map<SipCore, int> _accounts = <SipCore, int>{};

  final StreamController<CallEngineState> _stateController = StreamController<CallEngineState>.broadcast();
  final Map<String, _Call> _calls = <String, _Call>{};
  final List<String> _order = <String>[];

  late CallEngineState _state;
  RegistrationState _registration = RegistrationState.off;
  CallEngineErrorCode? _error;
  String? _activeCallId;
  bool _muted = false;
  bool _noiseSuppression;
  AudioRoute _audioRoute;
  bool _audioActive = false;
  bool _started = false;
  bool _disposed = false;

  StreamSubscription<SipEvent>? _eventSub;
  StreamSubscription<NetworkStatus>? _networkSub;
  StreamSubscription<AudioRoute>? _routeSub;
  NetworkStatus? _lastNetwork;

  SipCore get _core => _config.core;
  String get _id => _config.accountId;

  @override
  CallEngineState get state => _state;

  @override
  Stream<CallEngineState> get states => _stateController.stream;

  @override
  Stream<CallEngineState> watchState() async* {
    yield _state;
    yield* _stateController.stream;
  }

  /// The account's STUN or TURN server is part of its [SipAccountConfig];
  /// NeoPBX's WebRTC servers do not apply to it.
  @override
  void setIceServers(List<IceServer> servers) {}

  @override
  Future<void> start() async {
    _ensureNotDisposed();
    if (_started) return;
    _started = true;
    _error = null;
    _eventSub = _core.events.listen(_onEvent);
    if (!_core.running) {
      _core.start(_config.engineConfig);
    }
    _core.audioProcessing(echoCancel: _config.echoCancellation, noiseSuppress: _noiseSuppression);
    try {
      _core.addAccount(_id, _config.account);
    } on SipCoreException {
      _started = false;
      await _eventSub?.cancel();
      _eventSub = null;
      _stopCoreIfUnused();
      _registration = RegistrationState.failed;
      _error = CallEngineErrorCode.registrationRefused;
      _emit();
      rethrow;
    }
    _accounts[_core] = (_accounts[_core] ?? 0) + 1;
    _lastNetwork = _config.connectivityMonitor.current;
    _networkSub = _config.connectivityMonitor.changes.listen(_onNetwork);
    _routeSub = _config.audioRouteController.routeChanges.listen((route) {
      if (route == _audioRoute) return;
      _audioRoute = route;
      _emit();
    });
    // Without a registrar the account takes calls at once.
    _registration = _config.account.registerSeconds == 0 ? RegistrationState.registered : RegistrationState.registering;
    _emit();
  }

  @override
  Future<void> stop() async {
    if (!_started) return;
    _started = false;
    await _networkSub?.cancel();
    _networkSub = null;
    await _routeSub?.cancel();
    _routeSub = null;
    final now = _config.clock();
    for (final call in _calls.values) {
      if (call.ended) continue;
      call
        ..state = CallState.ended
        ..endReason = CallEndReason.localHangup
        ..endedAt = now;
    }
    try {
      _core.removeAccount(_id);
    } on SipCoreException {
      // Gone already.
    }
    await _eventSub?.cancel();
    _eventSub = null;
    _accounts[_core] = (_accounts[_core] ?? 1) - 1;
    _stopCoreIfUnused();
    _registration = RegistrationState.off;
    _error = null;
    _activeCallId = null;
    await _syncAudio();
    _emit();
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    await stop();
    _disposed = true;
    for (final call in _calls.values) {
      call.retention?.cancel();
    }
    _calls.clear();
    _order.clear();
    await _stateController.close();
  }

  // ---- Calls ---------------------------------------------------------------

  @override
  Future<String> dial(String input, {bool microphoneOptional = false}) async {
    _ensureNotDisposed();
    final uri = _uriFor(input);
    if (uri == null) {
      throw ArgumentError.value(input, 'input', 'Not a dialable number');
    }
    if (!_started || _registration != RegistrationState.registered) {
      throw const CallEngineException(CallEngineErrorCode.network, 'Call engine is not registered');
    }
    await _holdOthers(null);
    final String handle;
    try {
      handle = _core.dial(_id, uri);
    } on SipCoreException catch (e) {
      throw CallEngineException(CallEngineErrorCode.network, e.toString());
    }
    final call = _calls[handle] ?? _add(handle, CallDirection.outgoing, uri, '');
    call.state = CallState.dialing;
    _activeCallId = handle;
    if (_muted) _quietly(() => _core.mute(handle));
    await _syncAudio();
    _emit();
    return handle;
  }

  @override
  Future<void> answer(String callId) async {
    _ensureNotDisposed();
    final call = _live(callId);
    if (call.state != CallState.ringingIn) return;
    await _holdOthers(callId);
    _core.answer(callId);
    call.state = CallState.connecting;
    _activeCallId = callId;
    if (_muted) _quietly(() => _core.mute(callId));
    await _syncAudio();
    _emit();
  }

  @override
  Future<void> decline(String callId, {int statusCode = 603, String reasonPhrase = 'Decline'}) async {
    _ensureNotDisposed();
    final call = _live(callId);
    if (call.state != CallState.ringingIn) return;
    _quietly(() => _core.hangup(callId, status: statusCode));
    _end(call, statusCode == 486 ? CallEndReason.busy : CallEndReason.declined, statusCode);
  }

  @override
  Future<void> hangup(String callId) async {
    _ensureNotDisposed();
    final call = _live(callId);
    _quietly(() => _core.hangup(callId));
    _end(call, CallEndReason.localHangup, null);
  }

  @override
  Future<void> hold(String callId) async {
    _ensureNotDisposed();
    final call = _live(callId);
    if (call.localHold || !call.established) return;
    _core.hold(callId);
    call.localHold = true;
    call.state = CallState.heldByMe;
    if (_activeCallId == callId) _activeCallId = null;
    _emit();
  }

  @override
  Future<void> resume(String callId) async {
    _ensureNotDisposed();
    final call = _live(callId);
    await _holdOthers(callId);
    if (call.localHold) {
      _core.hold(callId, on: false);
      call.localHold = false;
      call.state = call.remoteHold ? CallState.heldByRemote : CallState.answered;
    }
    _activeCallId = callId;
    _emit();
  }

  @override
  Future<void> switchTo(String callId) => resume(callId);

  @override
  Future<void> swap() async {
    _ensureNotDisposed();
    for (final id in _order) {
      final call = _calls[id]!;
      if (id != _activeCallId && !call.ended && call.localHold) {
        await resume(id);
        return;
      }
    }
  }

  @override
  Future<void> sendDtmf(String callId, String tones) async {
    _ensureNotDisposed();
    final keys = normalizeDtmfTones(tones);
    if (keys == null) {
      throw ArgumentError.value(tones, 'tones', 'Only 0-9, *, # and A-D');
    }
    _live(callId);
    _core.dtmf(callId, keys);
  }

  @override
  Future<void> blindTransfer(String callId, String target) async {
    _ensureNotDisposed();
    final uri = _uriFor(target);
    if (uri == null) {
      throw ArgumentError.value(target, 'target', 'Not a dialable number');
    }
    final call = _live(callId);
    _core.transfer(callId, uri);
    call.transferring = true;
    _emit();
  }

  @override
  Future<void> attendedTransfer(String callId, String consultCallId) async {
    _ensureNotDisposed();
    final call = _live(callId);
    final consult = _live(consultCallId);
    if (!consult.established) {
      throw StateError('Consultation call is not established yet');
    }
    _core.attendedTransfer(callId, consultCallId);
    call.transferring = true;
    _emit();
  }

  /// Both calls in the engine's own mix: this device hears and joins the two.
  @override
  Future<void> mergeCalls(String firstCallId, String secondCallId) async {
    _ensureNotDisposed();
    final calls = [_live(firstCallId), _live(secondCallId)];
    for (final call in calls) {
      if (!call.established) {
        throw StateError('Both calls must be answered to merge them');
      }
    }
    for (final call in calls) {
      if (call.localHold) {
        _core.hold(call.id, on: false);
        call.localHold = false;
        call.state = call.remoteHold ? CallState.heldByRemote : CallState.answered;
      }
      call.merged = true;
    }
    _core.conference();
    _activeCallId = firstCallId;
    _emit();
  }

  @override
  Future<void> setMuted({required bool muted}) async {
    _ensureNotDisposed();
    _muted = muted;
    for (final call in _calls.values) {
      if (!call.ended) _quietly(() => _core.mute(call.id, on: muted));
    }
    _emit();
  }

  @override
  Future<void> setAudioRoute(AudioRoute route) => _config.audioRouteController.setRoute(route);

  @override
  Future<void> setNoiseSuppression({required bool enabled}) async {
    _ensureNotDisposed();
    _noiseSuppression = enabled;
    if (_core.running) {
      _core.audioProcessing(echoCancel: _config.echoCancellation, noiseSuppress: enabled);
    }
    _emit();
  }

  @override
  Future<void> reconnectNow() async {
    if (_disposed || !_started || _config.account.registerSeconds == 0) return;
    _quietly(() => _core.register(_id));
  }

  /// The native engine opens the microphone with the call; there is nothing
  /// to retry.
  @override
  Future<bool> retryMicrophone(String callId) async {
    final call = _calls[callId];
    return call != null && !call.ended && !call.microphoneMissing;
  }

  // ---- Events --------------------------------------------------------------

  void _onEvent(SipEvent e) {
    if (e.account != _id || _disposed) return;
    switch (e.type) {
      case SipEventType.registering:
        if (_registration != RegistrationState.registered) {
          _registration = RegistrationState.registering;
        }
      case SipEventType.registered:
        _registration = RegistrationState.registered;
        _error = null;
      case SipEventType.registerFailed:
        // Wrong password or a refused account; anything else is the network
        // and the engine tries again by itself.
        final refused = e.status == 401 || e.status == 403 || e.status == 404 || e.status == 407;
        _registration = refused ? RegistrationState.failed : RegistrationState.reconnecting;
        _error = refused ? CallEngineErrorCode.registrationRefused : CallEngineErrorCode.network;
      case SipEventType.unregistered:
        if (!_started) _registration = RegistrationState.off;
      case SipEventType.callIncoming:
        _add(e.call, CallDirection.incoming, e.peerUri, e.peerName).state = CallState.ringingIn;
        unawaited(_syncAudio());
      case SipEventType.callOutgoing:
        _calls[e.call] ??= _add(e.call, CallDirection.outgoing, e.peerUri, e.peerName);
      case SipEventType.callRinging:
        _whenLive(e, (c) => c.state = CallState.ringingOut);
      case SipEventType.callEarlyMedia:
        _whenLive(e, (c) => c.state = CallState.earlyMedia);
      case SipEventType.callAnswered:
        _whenLive(e, (c) {
          if (c.state != CallState.ringingIn) c.state = CallState.connecting;
        });
      case SipEventType.callEstablished:
        _whenLive(e, (c) {
          c.answeredAt ??= _config.clock();
          c.state = c.localHold
              ? CallState.heldByMe
              : c.remoteHold
              ? CallState.heldByRemote
              : CallState.answered;
          if (!c.localHold) _activeCallId = c.id;
          if (e.peerName.isNotEmpty) c.remote = c.remote.copyWith(displayName: e.peerName);
        });
      case SipEventType.callHeldRemote:
        _whenLive(e, (c) {
          c.remoteHold = true;
          if (!c.localHold) c.state = CallState.heldByRemote;
        });
      case SipEventType.callResumedRemote:
        _whenLive(e, (c) {
          c.remoteHold = false;
          if (!c.localHold && c.established) c.state = CallState.answered;
        });
      case SipEventType.callTransferring:
        _whenLive(e, (c) => c.transferring = true);
      case SipEventType.callTransferFailed:
        _whenLive(e, (c) => c.transferring = false);
      case SipEventType.audioError:
        if (e.call.isEmpty) {
          for (final c in _calls.values) {
            if (!c.ended) c.microphoneMissing = true;
          }
        } else {
          _whenLive(e, (c) => c.microphoneMissing = true);
        }
      case SipEventType.callClosed:
        final call = _calls[e.call];
        if (call != null && !call.ended) {
          _end(call, _closeReason(call, e.status), e.status == 0 ? null : e.status, phrase: e.text);
        }
        return;
      default:
        return;
    }
    _emit();
  }

  CallEndReason _closeReason(_Call call, int status) {
    if (call.transferring) return CallEndReason.transferred;
    final answered = call.answeredAt != null;
    if (!answered && status >= 300) {
      return switch (status) {
        486 || 600 => CallEndReason.busy,
        603 => CallEndReason.declined,
        404 || 484 || 604 => CallEndReason.notFound,
        408 || 480 => CallEndReason.noAnswer,
        487 when call.direction == CallDirection.incoming => CallEndReason.remoteHangup,
        _ => status >= 500 ? CallEndReason.unavailable : CallEndReason.failed,
      };
    }
    return CallEndReason.remoteHangup;
  }

  void _onNetwork(NetworkStatus status) {
    final before = _lastNetwork;
    _lastNetwork = status;
    // Register again on a new network, so the registrar knows the new address.
    if (before != null && before.type != status.type && status.type != NetworkType.none) {
      unawaited(reconnectNow());
    }
  }

  // ---- Helpers -------------------------------------------------------------

  _Call _add(String id, CallDirection direction, String uri, String name) {
    final call = _Call(
      id: id,
      direction: direction,
      remote: CallParty(number: _numberOf(uri), displayName: name),
      createdAt: _config.clock(),
    );
    _calls[id] = call;
    _order.add(id);
    return call;
  }

  void _whenLive(SipEvent e, void Function(_Call) update) {
    final call = _calls[e.call];
    if (call != null && !call.ended) update(call);
  }

  void _end(_Call call, CallEndReason reason, int? status, {String? phrase}) {
    call
      ..state = CallState.ended
      ..endReason = reason
      ..sipStatusCode = status
      ..sipReasonPhrase = (phrase == null || phrase.isEmpty) ? null : phrase
      ..endedAt = _config.clock();
    if (_activeCallId == call.id) _activeCallId = null;
    final merged = _calls.values.where((c) => c.merged && !c.ended).toList();
    if (merged.length < 2) {
      for (final c in merged) {
        c.merged = false;
      }
      if (call.merged) _quietly(() => _core.conference(on: false));
    }
    call.retention?.cancel();
    call.retention = Timer(_config.endedCallRetention, () {
      _calls.remove(call.id);
      _order.remove(call.id);
      _emit();
    });
    unawaited(_syncAudio());
    _emit();
  }

  Future<void> _holdOthers(String? exceptId) async {
    for (final call in _calls.values) {
      if (call.id == exceptId || call.ended || call.merged) continue;
      if (call.established && !call.localHold) {
        _quietly(() => _core.hold(call.id));
        call.localHold = true;
        call.state = CallState.heldByMe;
      }
    }
  }

  Future<void> _syncAudio() async {
    final live = _calls.values.any((c) => !c.ended);
    if (live == _audioActive) return;
    _audioActive = live;
    if (live) {
      await _config.audioRouteController.onCallAudioActivated();
    } else {
      await _config.audioRouteController.onCallAudioDeactivated();
    }
  }

  /// A number on the account's own server, or a SIP address as it is.
  String? _uriFor(String input) {
    final trimmed = input.trim();
    if (trimmed.startsWith('sip:') || trimmed.startsWith('sips:')) {
      return trimmed.contains('@') ? trimmed : null;
    }
    final number = dialTarget(trimmed);
    if (number == null) return null;
    final aor = _config.account.aor;
    final at = aor.indexOf('@');
    if (at < 0) return null;
    var host = aor.substring(at + 1);
    for (final stop in const [';', '>', '?']) {
      final i = host.indexOf(stop);
      if (i >= 0) host = host.substring(0, i);
    }
    final scheme = aor.startsWith('sips:') ? 'sips' : 'sip';
    return '$scheme:$number@$host';
  }

  _Call _live(String callId) {
    final call = _calls[callId];
    if (call == null || call.ended) {
      throw StateError('No live call $callId');
    }
    return call;
  }

  void _quietly(void Function() fn) {
    try {
      fn();
    } on SipCoreException {
      // The call ended in the engine already; its closed event follows.
    }
  }

  void _stopCoreIfUnused() {
    if ((_accounts[_core] ?? 0) > 0) return;
    _accounts.remove(_core);
    if (_core.running) _core.stop();
  }

  void _ensureNotDisposed() {
    if (_disposed) throw StateError('NativeCallEngine has been disposed');
  }

  CallEngineState _buildState() => CallEngineState(
    registration: _registration,
    error: _error,
    extension: _numberOf(_config.account.aor),
    displayName: _config.account.displayName,
    muted: _muted,
    noiseSuppressionEnabled: _noiseSuppression,
    audioRoute: _audioRoute,
    calls: [for (final id in _order) _calls[id]!.snapshot()],
    activeCallId: _activeCallId,
  );

  void _emit() {
    if (_disposed || _stateController.isClosed) return;
    final next = _buildState();
    if (next == _state) return;
    _state = next;
    _stateController.add(next);
  }
}

/// The user part of a SIP address (`"Anna" <sip:201@pbx;transport=tls>` is
/// 201), or the address itself when it has none.
String _numberOf(String uri) {
  var s = uri.trim();
  final lt = s.indexOf('<');
  if (lt >= 0) {
    final gt = s.indexOf('>', lt);
    s = s.substring(lt + 1, gt < 0 ? s.length : gt);
  }
  final colon = s.indexOf(':');
  if (colon >= 0 && (s.startsWith('sip') || s.startsWith('tel'))) s = s.substring(colon + 1);
  final at = s.indexOf('@');
  if (at >= 0) return Uri.decodeComponent(s.substring(0, at));
  final semi = s.indexOf(';');
  return semi >= 0 ? s.substring(0, semi) : s;
}

class _Call {
  _Call({required this.id, required this.direction, required this.remote, required this.createdAt});

  final String id;
  final CallDirection direction;
  CallParty remote;
  final DateTime createdAt;
  CallState state = CallState.dialing;
  DateTime? answeredAt;
  DateTime? endedAt;
  CallEndReason? endReason;
  int? sipStatusCode;
  String? sipReasonPhrase;
  bool localHold = false;
  bool remoteHold = false;
  bool transferring = false;
  bool merged = false;
  bool microphoneMissing = false;
  Timer? retention;

  bool get ended => state == CallState.ended;

  bool get established =>
      state == CallState.answered ||
      state == CallState.heldByMe ||
      state == CallState.heldByRemote ||
      state == CallState.reconnecting;

  CallSnapshot snapshot() => CallSnapshot(
    id: id,
    direction: direction,
    state: state,
    remote: remote,
    createdAt: createdAt,
    answeredAt: answeredAt,
    endedAt: endedAt,
    endReason: endReason,
    sipStatusCode: sipStatusCode,
    sipReasonPhrase: sipReasonPhrase,
    localHold: localHold,
    remoteHold: remoteHold,
    transferring: transferring,
    merged: merged,
    microphoneMissing: microphoneMissing,
  );
}
