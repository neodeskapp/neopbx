import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:call_engine/call_engine.dart';
import 'package:call_engine/flutter_webrtc.dart';
import 'package:flutter/widgets.dart';

import 'neopbx_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final scenario = Platform.environment['CALL_ENGINE_SCENARIO'] ?? '';
  if (scenario == 'ci') {
    runApp(const _CiRunnerApp());
    return;
  }
  runApp(const _InteractiveExampleApp());
}

// ---------------------------------------------------------------------------
// Automated CI scenario runner (against real NeoPBX server + Asterisk 24)
// ---------------------------------------------------------------------------

class _CiRunnerApp extends StatefulWidget {
  const _CiRunnerApp();

  @override
  State<_CiRunnerApp> createState() => _CiRunnerAppState();
}

class _CiRunnerAppState extends State<_CiRunnerApp> {
  String _status = 'Starting call_engine CI scenario...';

  @override
  void initState() {
    super.initState();
    unawaited(_runAndExit());
  }

  Future<void> _runAndExit() async {
    try {
      await _runCiScenario((msg) {
        stdout.writeln('[call_engine_example] $msg');
        if (mounted) {
          setState(() => _status = msg);
        }
      });
      stdout.writeln('[call_engine_example] PASS');
      await stdout.flush();
      exit(0);
    } catch (e, st) {
      stderr.writeln('[call_engine_example] FAIL: $e');
      stderr.writeln(st);
      await stderr.flush();
      exit(1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFF111111),
        child: Center(
          child: Text(
            _status,
            style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 16),
          ),
        ),
      ),
    );
  }
}

Future<void> _runCiScenario(void Function(String msg) log) async {
  final env = Platform.environment;
  final serverUrl = Uri.parse(env['CALL_ENGINE_SERVER_URL']!);
  final controlUrl = Uri.parse(env['CALL_ENGINE_CONTROL_URL']!);
  final username = env['CALL_ENGINE_USERNAME'] ?? 'e2e_owner';
  final password = env['CALL_ENGINE_PASSWORD']!;
  final target = env['CALL_ENGINE_TARGET'] ?? '201';
  final transferTarget = env['CALL_ENGINE_TRANSFER_TARGET'] ?? '203';
  final selfExtension = env['CALL_ENGINE_SELF_EXTENSION'] ?? '200';
  final clientKind = env['CALL_ENGINE_CLIENT_KIND'] ?? '';
  final disableProcessing =
      env['CALL_ENGINE_DISABLE_AUDIO_PROCESSING'] == '1';

  final client = NeopbxSessionClient(
    serverUrl: serverUrl,
    username: username,
    password: password,
    clientKind: clientKind,
    clientId: clientKind == 'mobile' ? 'callengineci00000000000000000001' : '',
    clientName: clientKind == 'mobile' ? 'CallEngine Linux' : '',
  );
  final control = _ControlClient(controlUrl);
  final engine = CallEngine(
    CallEngineConfig(
      socketBase: client.socketBase,
      credentialProvider: client,
      mediaEngine: const FlutterWebRtcMediaEngine(),
      audioCaptureConfig: AudioCaptureConfig(
        echoCancellation: !disableProcessing,
        noiseSuppression: !disableProcessing,
        autoGainControl: !disableProcessing,
      ),
      statisticsInterval: const Duration(seconds: 1),
    ),
  );

  try {
    // 1. Register as seeded device and confirm Asterisk sees it online.
    log('1/10 Starting engine and registering against $serverUrl');
    await engine.start();
    final regState = await _waitForState(
      engine,
      (s) => s.registration == RegistrationState.registered,
      timeout: const Duration(seconds: 25),
      label: 'registration',
    );
    final deviceId = regState.deviceId!;
    log('Registered as device=$deviceId ext=${regState.extension}');
    await control.post('/verify/registered', <String, Object?>{
      'device_id': deviceId,
    });

    // 2. Call phone B and answer on phone B.
    log('2/10 Dialling $target');
    final answerFuture = control.post('/step/answer-b', <String, Object?>{});
    final call1 = await engine.dial(target);
    await answerFuture;
    await _waitForCall(
      engine,
      call1,
      (c) => c.state == CallState.answered,
      timeout: const Duration(seconds: 25),
      label: 'call1 answered',
    );

    // 3. Check two-way audio by frequency and Opus codec in stats.
    log('3/10 Verifying two-way audio by frequency and Opus statistics');
    await control.post('/step/verify-two-way', <String, Object?>{});
    final withStats = await _waitForCall(
      engine,
      call1,
      (c) =>
          c.statistics != null &&
          c.statistics!.codec == 'opus' &&
          c.statistics!.rttMs != null,
      timeout: const Duration(seconds: 12),
      label: 'opus stats',
    );
    log(
      'Stats confirmed: codec=${withStats.statistics!.codec} '
      'rttMs=${withStats.statistics!.rttMs} '
      'jitterMs=${withStats.statistics!.jitterMs} '
      'loss=${withStats.statistics!.packetsLostPercent}%',
    );

    // 4. Hold (phone B hears MOH, engine speaker silent) and resume.
    log('4/10 Holding call $call1');
    await engine.hold(call1);
    await _waitForCall(
      engine,
      call1,
      (c) => c.state == CallState.heldByMe,
      timeout: const Duration(seconds: 10),
      label: 'call1 held',
    );
    await control.post('/step/verify-held', <String, Object?>{});

    log('4b/10 Resuming call $call1');
    await engine.resume(call1);
    await _waitForCall(
      engine,
      call1,
      (c) => c.state == CallState.answered,
      timeout: const Duration(seconds: 10),
      label: 'call1 resumed',
    );
    await control.post('/step/verify-two-way', <String, Object?>{});

    // 5. Send DTMF tones and confirm phone B receives them.
    log('5/10 Sending DTMF 159#');
    final dtmfWait = control.post('/step/verify-dtmf', <String, Object?>{
      'keys': '159#',
    });
    await engine.sendDtmf(call1, '159#');
    await dtmfWait;

    // 6. Blind transfer call1 to phone C and verify B <-> C audio.
    log('6/10 Blind transferring call $call1 to $transferTarget');
    final transferCheck =
        control.post('/step/verify-transfer', <String, Object?>{});
    await engine.blindTransfer(call1, transferTarget);
    await _waitForCall(
      engine,
      call1,
      (c) =>
          c.state == CallState.ended &&
          c.endReason == CallEndReason.transferred,
      timeout: const Duration(seconds: 25),
      label: 'call1 transferred',
    );
    await transferCheck;

    // 7. Place a second call, verify audio, then hang up cleanly.
    log('7/10 Placing second call to $target and testing hangup');
    final answer2 = control.post('/step/answer-b', <String, Object?>{});
    final call2 = await engine.dial(target);
    await answer2;
    await _waitForCall(
      engine,
      call2,
      (c) => c.state == CallState.answered,
      timeout: const Duration(seconds: 25),
      label: 'call2 answered',
    );
    await control.post('/step/verify-two-way', <String, Object?>{});
    await engine.hangup(call2);
    await _waitForCall(
      engine,
      call2,
      (c) =>
          c.state == CallState.ended &&
          c.endReason == CallEndReason.localHangup,
      timeout: const Duration(seconds: 10),
      label: 'call2 hung up',
    );
    await control.post('/step/verify-b-ended', <String, Object?>{});

    // 8. Incoming call from phone B -> answer, verify two-way audio, hang up.
    log('8/10 Receiving incoming call from phone B to $selfExtension');
    final incomingFuture = _waitForState(
      engine,
      (s) => s.calls.any(
        (c) =>
            c.direction == CallDirection.incoming &&
            c.state == CallState.ringingIn,
      ),
      timeout: const Duration(seconds: 25),
      label: 'incoming call ringing',
    );
    await control.post('/step/call-from-b', <String, Object?>{
      'target': selfExtension,
    });
    final incomingState = await incomingFuture;
    final incoming = incomingState.calls.firstWhere(
      (c) =>
          c.direction == CallDirection.incoming &&
          c.state == CallState.ringingIn,
    );
    log('Answering incoming call ${incoming.id} from ${incoming.remote.number}');
    await engine.answer(incoming.id);
    await _waitForCall(
      engine,
      incoming.id,
      (c) => c.state == CallState.answered,
      timeout: const Duration(seconds: 25),
      label: 'incoming call answered',
    );
    await control.post('/step/wait-b-answered', <String, Object?>{});
    await control.post('/step/verify-two-way', <String, Object?>{});
    await engine.hangup(incoming.id);
    await _waitForCall(
      engine,
      incoming.id,
      (c) =>
          c.state == CallState.ended &&
          c.endReason == CallEndReason.localHangup,
      timeout: const Duration(seconds: 10),
      label: 'incoming call hung up',
    );
    await control.post('/step/verify-b-ended', <String, Object?>{});

    // 9. Mid-call /ws/sip socket drop -> reconnect, ICE restart, audio survives,
    //    and remote hangup delivers BYE over the new socket.
    log('9/10 Placing call to $target for mid-call socket-drop recovery');
    final answer3 = control.post('/step/answer-b', <String, Object?>{});
    final call3 = await engine.dial(target);
    await answer3;
    await _waitForCall(
      engine,
      call3,
      (c) => c.state == CallState.answered,
      timeout: const Duration(seconds: 25),
      label: 'call3 answered',
    );
    await control.post('/step/verify-two-way', <String, Object?>{});

    log('9b/10 Dropping /ws/sip socket mid-call and verifying recovery');
    final reconnectingFuture = _waitForCall(
      engine,
      call3,
      (c) => c.state == CallState.reconnecting,
      timeout: const Duration(seconds: 15),
      label: 'call3 reconnecting after socket drop',
    );
    await control.post('/step/drop-sip-socket', <String, Object?>{});
    await reconnectingFuture;

    await _waitForState(
      engine,
      (s) {
        final c = s.callById(call3);
        return s.registration == RegistrationState.registered &&
            c != null &&
            c.state == CallState.answered;
      },
      timeout: const Duration(seconds: 30),
      label: 'call3 recovered after socket drop',
    );
    await control.post('/step/verify-two-way', <String, Object?>{});

    log('9c/10 Hanging up from phone B to verify BYE over recovered socket');
    final remoteEndFuture = _waitForCall(
      engine,
      call3,
      (c) =>
          c.state == CallState.ended &&
          c.endReason == CallEndReason.remoteHangup,
      timeout: const Duration(seconds: 15),
      label: 'call3 remote hangup after recovery',
    );
    await control.post('/step/hangup-b', <String, Object?>{});
    await remoteEndFuture;

    // 10. Unregister and stop cleanly.
    log('10/10 Stopping engine and unregistering');
    await engine.stop();
    if (engine.state.registration != RegistrationState.off) {
      throw StateError(
        'Expected registration off after stop, got ${engine.state.registration}',
      );
    }
  } finally {
    await engine.dispose();
    client.close();
    control.close();
  }
}

Future<CallEngineState> _waitForState(
  CallEngine engine,
  bool Function(CallEngineState state) predicate, {
  required Duration timeout,
  required String label,
}) async {
  if (predicate(engine.state)) {
    return engine.state;
  }
  try {
    return await engine.states.firstWhere(predicate).timeout(timeout);
  } on TimeoutException {
    throw StateError(
      'Timed out waiting for $label. Last state: '
      'registration=${engine.state.registration}, '
      'error=${engine.state.error}, calls=${engine.state.calls}',
    );
  }
}

Future<CallSnapshot> _waitForCall(
  CallEngine engine,
  String callId,
  bool Function(CallSnapshot call) predicate, {
  required Duration timeout,
  required String label,
}) async {
  final current = engine.state.callById(callId);
  if (current != null && predicate(current)) {
    return current;
  }
  final matchedState = await _waitForState(
    engine,
    (s) {
      final c = s.callById(callId);
      return c != null && predicate(c);
    },
    timeout: timeout,
    label: label,
  );
  return matchedState.callById(callId)!;
}

class _ControlClient {
  _ControlClient(this._base);

  final Uri _base;
  final HttpClient _http = HttpClient();

  Future<Map<String, Object?>> post(
    String path,
    Map<String, Object?> body,
  ) async {
    final req = await _http.postUrl(_base.resolve(path));
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode(body));
    final resp = await req.close();
    final raw = await utf8.decodeStream(resp);
    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw StateError(
        'Control API POST $path failed (${resp.statusCode}): $raw',
      );
    }
    if (raw.trim().isEmpty) {
      return const <String, Object?>{};
    }
    return (jsonDecode(raw) as Map<String, Object?>?) ??
        const <String, Object?>{};
  }

  void close() {
    _http.close(force: true);
  }
}

// ---------------------------------------------------------------------------
// Minimal developer example app (register, dial, hold, DTMF, transfer, hangup)
// ---------------------------------------------------------------------------

class _InteractiveExampleApp extends StatelessWidget {
  const _InteractiveExampleApp();

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      title: 'NeoPBX Call Engine Example',
      color: const Color(0xFF1D4ED8),
      builder: (context, _) => const _ExampleHomePage(),
    );
  }
}

class _ExampleHomePage extends StatefulWidget {
  const _ExampleHomePage();

  @override
  State<_ExampleHomePage> createState() => _ExampleHomePageState();
}

class _ExampleHomePageState extends State<_ExampleHomePage> {
  final TextEditingController _serverCtrl = TextEditingController(
    text: Platform.environment['CALL_ENGINE_SERVER_URL'] ??
        'http://127.0.0.1:8080',
  );
  final TextEditingController _userCtrl = TextEditingController(
    text: Platform.environment['CALL_ENGINE_USERNAME'] ?? 'e2e_owner',
  );
  final TextEditingController _passCtrl = TextEditingController(
    text: Platform.environment['CALL_ENGINE_PASSWORD'] ?? '',
  );
  final TextEditingController _targetCtrl = TextEditingController(
    text: Platform.environment['CALL_ENGINE_TARGET'] ?? '201',
  );
  final TextEditingController _transferCtrl = TextEditingController(
    text: Platform.environment['CALL_ENGINE_TRANSFER_TARGET'] ?? '203',
  );

  final FocusNode _serverFocus = FocusNode();
  final FocusNode _userFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();
  final FocusNode _targetFocus = FocusNode();
  final FocusNode _transferFocus = FocusNode();

  NeopbxSessionClient? _client;
  CallEngine? _engine;
  StreamSubscription<CallEngineState>? _sub;
  CallEngineState _state = CallEngineState();
  String _log = '';

  @override
  void dispose() {
    unawaited(_stopEngine());
    _serverCtrl.dispose();
    _userCtrl.dispose();
    _passCtrl.dispose();
    _targetCtrl.dispose();
    _transferCtrl.dispose();
    _serverFocus.dispose();
    _userFocus.dispose();
    _passFocus.dispose();
    _targetFocus.dispose();
    _transferFocus.dispose();
    super.dispose();
  }

  Future<void> _startEngine() async {
    await _stopEngine();
    final client = NeopbxSessionClient(
      serverUrl: Uri.parse(_serverCtrl.text.trim()),
      username: _userCtrl.text.trim(),
      password: _passCtrl.text,
    );
    final engine = CallEngine(
      CallEngineConfig(
        socketBase: client.socketBase,
        credentialProvider: client,
        mediaEngine: const FlutterWebRtcMediaEngine(),
      ),
    );
    _client = client;
    _engine = engine;
    _sub = engine.watchState().listen((s) {
      if (mounted) {
        setState(() => _state = s);
      }
    });
    try {
      await engine.start();
    } catch (e) {
      _setLog('Start failed: $e');
    }
  }

  Future<void> _stopEngine() async {
    await _sub?.cancel();
    _sub = null;
    await _engine?.dispose();
    _engine = null;
    _client?.close();
    _client = null;
    if (mounted) {
      setState(() => _state = CallEngineState());
    }
  }

  void _setLog(String msg) {
    if (mounted) {
      setState(() => _log = msg);
    }
  }

  Future<void> _runAction(Future<void> Function(CallEngine e) fn) async {
    final engine = _engine;
    if (engine == null) {
      _setLog('Register first');
      return;
    }
    try {
      await fn(engine);
      _setLog('');
    } catch (e) {
      _setLog('$e');
    }
  }

  Widget _field(
    String label,
    TextEditingController controller,
    FocusNode focusNode, {
    bool obscure = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF1F2937),
              border: Border.all(color: const Color(0xFF374151)),
              borderRadius: BorderRadius.circular(6),
            ),
            child: EditableText(
              controller: controller,
              focusNode: focusNode,
              obscureText: obscure,
              style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 14),
              cursorColor: const Color(0xFF60A5FA),
              backgroundCursorColor: const Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }

  Widget _button(String label, VoidCallback onPressed, {Color? color}) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: color ?? const Color(0xFF2563EB),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: const TextStyle(color: Color(0xFFFFFFFF), fontSize: 14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = _state.activeCall;
    return ColoredBox(
      color: const Color(0xFF111827),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: <Widget>[
            const Text(
              'NeoPBX Call Engine Example',
              style: TextStyle(
                color: Color(0xFFFFFFFF),
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _field('Server URL', _serverCtrl, _serverFocus),
            _field('Username', _userCtrl, _userFocus),
            _field('Password', _passCtrl, _passFocus, obscure: true),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _button('Register', _startEngine),
                _button(
                  'Unregister',
                  _stopEngine,
                  color: const Color(0xFF4B5563),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Registration: ${_state.registration.name}'
              '${_state.error != null ? ' (${_state.error!.name})' : ''}'
              '${_state.extension != null ? ' ext ${_state.extension}' : ''}',
              style: const TextStyle(color: Color(0xFFE5E7EB), fontSize: 14),
            ),
            const SizedBox(height: 16),
            _field('Number to dial', _targetCtrl, _targetFocus),
            _field('Transfer target', _transferCtrl, _transferFocus),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                _button(
                  'Dial',
                  () => _runAction(
                    (e) async => e.dial(_targetCtrl.text.trim()),
                  ),
                ),
                for (final incoming in _state.ringingCalls) ...<Widget>[
                  _button(
                    'Answer ${incoming.remote.number}',
                    () => _runAction((e) => e.answer(incoming.id)),
                    color: const Color(0xFF059669),
                  ),
                  _button(
                    'Decline ${incoming.remote.number}',
                    () => _runAction((e) => e.decline(incoming.id)),
                    color: const Color(0xFFDC2626),
                  ),
                ],
                if (active != null && active.isLive) ...<Widget>[
                  _button(
                    active.localHold ? 'Resume' : 'Hold',
                    () => _runAction(
                      (e) => active.localHold
                          ? e.resume(active.id)
                          : e.hold(active.id),
                    ),
                    color: const Color(0xFF4B5563),
                  ),
                  _button(
                    _state.muted ? 'Unmute' : 'Mute',
                    () => _runAction(
                      (e) => e.setMuted(muted: !_state.muted),
                    ),
                    color: const Color(0xFF4B5563),
                  ),
                  _button(
                    'DTMF 159#',
                    () => _runAction((e) => e.sendDtmf(active.id, '159#')),
                    color: const Color(0xFF4B5563),
                  ),
                  _button(
                    'Blind Transfer',
                    () => _runAction(
                      (e) => e.blindTransfer(
                        active.id,
                        _transferCtrl.text.trim(),
                      ),
                    ),
                    color: const Color(0xFFD97706),
                  ),
                  _button(
                    'Hang Up',
                    () => _runAction((e) => e.hangup(active.id)),
                    color: const Color(0xFFDC2626),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 16),
            for (final call in _state.calls)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${call.remote.number} (${call.state.name})',
                      style: const TextStyle(
                        color: Color(0xFFFFFFFF),
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'id=${call.id} '
                      '${call.endReason != null ? 'end=${call.endReason!.name} ' : ''}'
                      '${call.statistics != null ? 'codec=${call.statistics!.codec} rtt=${call.statistics!.rttMs}ms jitter=${call.statistics!.jitterMs}ms loss=${call.statistics!.packetsLostPercent}%' : ''}',
                      style: const TextStyle(
                        color: Color(0xFFD1D5DB),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            if (_log.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _log,
                  style: const TextStyle(
                    color: Color(0xFFF87171),
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
