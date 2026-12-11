// What NativeCallEngine makes of the native engine's events and what it asks
// the engine to do, with a stand-in for the engine. The calls themselves run
// through the real engine in loopback_test.dart.
import 'dart:async';

import 'package:call_engine/call_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_call_engine/native_call_engine.dart';
import 'package:sip_core/sip_core.dart';

class FakeSipCore implements SipCore {
  final StreamController<SipEvent> _events = StreamController<SipEvent>.broadcast(sync: true);
  final List<String> log = <String>[];
  final Set<String> accounts = <String>{};
  bool _running = false;
  int _next = 0;

  void emit(SipEvent e) => _events.add(e);

  @override
  Stream<SipEvent> get events => _events.stream;

  @override
  bool get running => _running;

  @override
  void start([SipEngineConfig config = const SipEngineConfig()]) {
    log.add('start');
    _running = true;
  }

  @override
  void stop() {
    log.add('stop');
    _running = false;
  }

  @override
  void addAccount(String id, SipAccountConfig a) {
    if (!accounts.add(id)) throw SipCoreException('add account', -17);
    log.add('add $id');
  }

  @override
  void removeAccount(String id) {
    accounts.remove(id);
    log.add('remove $id');
  }

  @override
  void register(String id, {bool on = true}) => log.add('register $id');

  @override
  String dial(String account, String uri) {
    log.add('dial $account $uri');
    return '$account:out${_next++}';
  }

  @override
  void answer(String call) => log.add('answer $call');

  @override
  void hangup(String call, {int status = 0}) => log.add('hangup $call $status');

  @override
  void hold(String call, {bool on = true}) => log.add('${on ? 'hold' : 'resume'} $call');

  @override
  void mute(String call, {bool on = true}) => log.add('${on ? 'mute' : 'unmute'} $call');

  @override
  void dtmf(String call, String keys) => log.add('dtmf $call $keys');

  @override
  void transfer(String call, String uri) => log.add('transfer $call $uri');

  @override
  void attendedTransfer(String call, String consult) => log.add('attended $call $consult');

  @override
  void conference({bool on = true}) => log.add('conference $on');

  @override
  void audioProcessing({required bool echoCancel, required bool noiseSuppress}) =>
      log.add('processing $echoCancel $noiseSuppress');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

const aor = 'sip:200@pbx.example.com;transport=tls';

void main() {
  late FakeSipCore core;
  late NativeCallEngine engine;
  final clock = DateTime.utc(2026, 12, 11, 9);

  NativeCallEngine make(String id, {int registerSeconds = 600}) => NativeCallEngine(
    NativeCallEngineConfig(
      accountId: id,
      account: SipAccountConfig(aor: aor, registerSeconds: registerSeconds, displayName: 'Desk'),
      core: core,
      endedCallRetention: const Duration(milliseconds: 20),
      clock: () => clock,
    ),
  );

  SipEvent ev(SipEventType type, {String account = 'acc', String call = '', int status = 0, String uri = ''}) =>
      SipEvent(type: type, account: account, call: call, status: status, peerUri: uri);

  Future<void> registered() async {
    await engine.start();
    core.emit(ev(SipEventType.registered, status: 200));
  }

  /// An answered outgoing call.
  Future<String> talking(String number) async {
    final id = await engine.dial(number);
    core.emit(ev(SipEventType.callEstablished, call: id));
    return id;
  }

  setUp(() {
    core = FakeSipCore();
    engine = make('acc');
  });

  tearDown(() async {
    await engine.dispose();
  });

  test('registration follows the engine, refused and network failures differ, other accounts are ignored', () async {
    await engine.start();
    expect(engine.state.registration, RegistrationState.registering);
    expect(engine.state.extension, '200');
    core.emit(ev(SipEventType.registered, account: 'other', status: 200));
    expect(engine.state.registration, RegistrationState.registering);
    core.emit(ev(SipEventType.registered, status: 200));
    expect(engine.state.registration, RegistrationState.registered);
    // A refresh does not flicker.
    core.emit(ev(SipEventType.registering));
    expect(engine.state.registration, RegistrationState.registered);
    core.emit(ev(SipEventType.registerFailed, status: 0));
    expect(engine.state.registration, RegistrationState.reconnecting);
    expect(engine.state.error, CallEngineErrorCode.network);
    core.emit(ev(SipEventType.registerFailed, status: 403));
    expect(engine.state.registration, RegistrationState.failed);
    expect(engine.state.error, CallEngineErrorCode.registrationRefused);
    core.emit(ev(SipEventType.registered, status: 200));
    expect(engine.state.error, isNull);
  });

  test('an account without a registrar takes calls at once', () async {
    engine = make('acc', registerSeconds: 0);
    await engine.start();
    expect(engine.state.registration, RegistrationState.registered);
  });

  test('numbers are dialled on the account\'s server, SIP addresses as they are', () async {
    await expectLater(engine.dial('201'), throwsA(isA<CallEngineException>()));
    await registered();
    final id = await engine.dial('(0201) 555-12');
    expect(core.log, contains('dial acc sip:020155512@pbx.example.com'));
    expect(engine.state.activeCallId, id);
    expect(engine.state.callById(id)!.state, CallState.dialing);
    await engine.dial('sip:anna@example.org');
    expect(core.log, contains('dial acc sip:anna@example.org'));
    await expectLater(engine.dial('anna'), throwsArgumentError);
  });

  test('an incoming call rings, is answered and a second answer holds the first', () async {
    await registered();
    core.emit(ev(SipEventType.callIncoming, call: 'acc:in1', uri: '"Anna" <sip:201@pbx.example.com>'));
    var call = engine.state.callById('acc:in1')!;
    expect(call.state, CallState.ringingIn);
    expect(call.direction, CallDirection.incoming);
    expect(call.remote.number, '201');
    await engine.answer('acc:in1');
    expect(core.log, contains('answer acc:in1'));
    expect(engine.state.callById('acc:in1')!.state, CallState.connecting);
    core.emit(ev(SipEventType.callEstablished, call: 'acc:in1'));
    call = engine.state.callById('acc:in1')!;
    expect(call.state, CallState.answered);
    expect(call.answeredAt, clock);

    core.emit(ev(SipEventType.callIncoming, call: 'acc:in2', uri: 'sip:202@pbx.example.com'));
    await engine.answer('acc:in2');
    expect(core.log, containsAllInOrder(['hold acc:in1', 'answer acc:in2']));
    expect(engine.state.callById('acc:in1')!.state, CallState.heldByMe);
    core.emit(ev(SipEventType.callEstablished, call: 'acc:in2'));
    expect(engine.state.activeCallId, 'acc:in2');

    await engine.swap();
    expect(core.log, containsAllInOrder(['hold acc:in2', 'resume acc:in1']));
    expect(engine.state.activeCallId, 'acc:in1');
    expect(engine.state.callById('acc:in1')!.state, CallState.answered);
    expect(engine.state.callById('acc:in2')!.state, CallState.heldByMe);
  });

  test('each way a call ends has its reason', () async {
    await registered();
    final cases = <(int, bool, CallEndReason)>[
      (486, false, CallEndReason.busy),
      (603, false, CallEndReason.declined),
      (404, false, CallEndReason.notFound),
      (480, false, CallEndReason.noAnswer),
      (503, false, CallEndReason.unavailable),
      (0, true, CallEndReason.remoteHangup),
    ];
    for (final (status, answered, reason) in cases) {
      final id = answered ? await talking('201') : await engine.dial('201');
      core.emit(ev(SipEventType.callClosed, call: id, status: status));
      final call = engine.state.callById(id)!;
      expect(call.state, CallState.ended, reason: '$status');
      expect(call.endReason, reason, reason: '$status');
    }

    final transferred = await talking('201');
    await engine.blindTransfer(transferred, '203');
    expect(core.log, contains('transfer $transferred sip:203@pbx.example.com'));
    core.emit(ev(SipEventType.callClosed, call: transferred));
    expect(engine.state.callById(transferred)!.endReason, CallEndReason.transferred);

    final mine = await talking('201');
    await engine.hangup(mine);
    expect(core.log, contains('hangup $mine 0'));
    // The engine's own closed event afterwards changes nothing.
    core.emit(ev(SipEventType.callClosed, call: mine, status: 0));
    expect(engine.state.callById(mine)!.endReason, CallEndReason.localHangup);

    core.emit(ev(SipEventType.callIncoming, call: 'acc:in9', uri: 'sip:209@pbx.example.com'));
    await engine.decline('acc:in9', statusCode: 486, reasonPhrase: 'Busy Here');
    expect(core.log, contains('hangup acc:in9 486'));
    expect(engine.state.callById('acc:in9')!.endReason, CallEndReason.busy);

    // Ended calls leave the state after the retention time.
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(engine.state.calls, isEmpty);
  });

  test('hold both ways, mute for every call, keys and a merge', () async {
    await registered();
    final first = await talking('201');
    core.emit(ev(SipEventType.callHeldRemote, call: first));
    expect(engine.state.callById(first)!.state, CallState.heldByRemote);
    core.emit(ev(SipEventType.callResumedRemote, call: first));
    expect(engine.state.callById(first)!.state, CallState.answered);

    await engine.hold(first);
    expect(core.log.last, 'hold $first');
    expect(engine.state.callById(first)!.localHold, isTrue);
    await engine.resume(first);
    expect(core.log.last, 'resume $first');

    await engine.setMuted(muted: true);
    expect(core.log.last, 'mute $first');
    expect(engine.state.muted, isTrue);
    final second = await talking('202');
    // Dialling held the first and muted the new one.
    expect(core.log, containsAllInOrder(['hold $first', 'dial acc sip:202@pbx.example.com', 'mute $second']));

    await engine.sendDtmf(second, '1a#');
    expect(core.log.last, 'dtmf $second 1A#');
    await expectLater(engine.sendDtmf(second, '1x'), throwsArgumentError);

    await engine.mergeCalls(first, second);
    expect(core.log, containsAllInOrder(['resume $first', 'conference true']));
    expect(engine.state.calls.every((c) => c.merged), isTrue);
    core.emit(ev(SipEventType.callClosed, call: second));
    expect(core.log.last, 'conference false');
    expect(engine.state.callById(first)!.merged, isFalse);
  });

  test('accounts share one engine, which stops with the last', () async {
    final second = make('acc2');
    await engine.start();
    await second.start();
    expect(core.log.where((l) => l == 'start'), hasLength(1));
    await expectLater(make('acc').start(), throwsA(isA<SipCoreException>()));
    await engine.stop();
    expect(core.running, isTrue);
    expect(core.accounts, {'acc2'});
    await second.dispose();
    expect(core.running, isFalse);
    expect(core.log.last, 'stop');
  });
}
