// Two NativeCallEngines, accounts 201 and 202 of one native engine, call each
// other over the loopback with test tones (sip_core's testaudio.c): what the
// app sees in CallEngineState, and what the other side hears.
@TestOn('vm')
library;

import 'dart:convert';
import 'dart:math';

import 'package:call_engine/call_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:native_call_engine/native_call_engine.dart';
import 'package:sip_core/sip_core.dart';

const toneA = 1700;
const toneB = 1900;

void main() {
  final core = SipCore.instance;
  final port = 20000 + Random().nextInt(20000);
  late NativeCallEngine a;
  late NativeCallEngine b;

  NativeCallEngine engine(String id, String number, int hz) => NativeCallEngine(
    NativeCallEngineConfig(
      accountId: id,
      account: SipAccountConfig(
        aor: 'sip:$number@127.0.0.1:$port',
        registerSeconds: 0,
        codecs: 'opus',
        mediaEncryption: SipMediaEncryption.sdes,
        audioSource: 'sctest,$hz',
        audioPlayer: 'sctest,$id',
      ),
      engineConfig: SipEngineConfig(listen: '127.0.0.1:$port', loopback: true, verifyServer: false),
      // Steady test tones are not speech.
      echoCancellation: false,
      noiseSuppression: false,
      endedCallRetention: const Duration(seconds: 30),
    ),
  );

  Future<CallEngineState> until(NativeCallEngine e, bool Function(CallEngineState) ok, String what) => e
      .watchState()
      .firstWhere(ok)
      .timeout(const Duration(seconds: 10), onTimeout: () => fail('no $what; state: ${e.state}'));

  /// Whether [player] heard [hz] in every block of the last 200 ms ([yes]),
  /// or in none of them.
  bool heard(String player, int hz, {required bool yes}) {
    final report = jsonDecode(core.testHears()) as Map<String, Object?>;
    for (final p in (report['players'] as List).cast<Map<String, Object?>>()) {
      if (p['device'] != player) continue;
      if ((p['blocks'] as num) < 8 || (p['age_ms'] as num) > 100) return false;
      // "tones" is each tone's smallest share over those blocks, "max" its largest.
      final smallest = ((p['tones'] as Map).cast<String, num>()['$hz'] ?? 0).toDouble();
      final largest = ((p['max'] as Map).cast<String, num>()['$hz'] ?? 0).toDouble();
      return yes ? smallest >= 0.8 : largest <= 0.05;
    }
    return false;
  }

  Future<void> hears(String player, int hz, {bool yes = true}) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    while (DateTime.now().isBefore(deadline)) {
      if (heard(player, hz, yes: yes)) return;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    fail('$player ${yes ? 'does not hear' : 'still hears'} $hz Hz: ${core.testHears()}');
  }

  setUpAll(() async {
    a = engine('a', '201', toneA);
    b = engine('b', '202', toneB);
    await a.start();
    await b.start();
  });

  tearDownAll(() async {
    await a.dispose();
    await b.dispose();
    expect(core.running, isFalse);
  });

  test('both accounts take calls', () {
    expect(core.running, isTrue);
    expect(a.state.registration, RegistrationState.registered);
    expect(a.state.extension, '201');
  });

  test('a call with audio both ways, mute, hold both ways, keys and hangup', () async {
    final keys = <String>[];
    final keySub = core.events
        .where((e) => e.type == SipEventType.callDtmf && e.account == 'b')
        .listen((e) => keys.add(e.key));
    addTearDown(keySub.cancel);

    final out = await a.dial('202');
    final ringing = await until(b, (s) => s.ringingCalls.isNotEmpty, 'incoming call at b');
    final incoming = ringing.ringingCalls.single;
    expect(incoming.remote.number, '201');
    expect(incoming.direction, CallDirection.incoming);
    expect(a.state.callById(out)!.direction, CallDirection.outgoing);

    await b.answer(incoming.id);
    await until(a, (s) => s.callById(out)?.state == CallState.answered, 'answered at a');
    await until(b, (s) => s.callById(incoming.id)?.state == CallState.answered, 'answered at b');
    expect(a.state.activeCallId, out);
    await hears('a', toneB);
    await hears('b', toneA);

    await a.setMuted(muted: true);
    await hears('b', toneA, yes: false);
    await a.setMuted(muted: false);
    await hears('b', toneA);

    await a.hold(out);
    expect(a.state.callById(out)!.state, CallState.heldByMe);
    await until(b, (s) => s.callById(incoming.id)?.state == CallState.heldByRemote, 'held by a, at b');
    await a.resume(out);
    await until(b, (s) => s.callById(incoming.id)?.state == CallState.answered, 'resumed by a, at b');
    await hears('b', toneA);

    await a.sendDtmf(out, '15#');
    final deadline = DateTime.now().add(const Duration(seconds: 5));
    while (keys.length < 3 && DateTime.now().isBefore(deadline)) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
    }
    expect(keys.join(), '15#');

    await b.hangup(incoming.id);
    expect(b.state.callById(incoming.id)!.endReason, CallEndReason.localHangup);
    final ended = await until(a, (s) => s.callById(out)?.isEnded ?? false, 'call ended at a');
    expect(ended.callById(out)!.endReason, CallEndReason.remoteHangup);
  });

  test('a declined call ends busy for the caller', () async {
    final out = await a.dial('202');
    final ringing = await until(b, (s) => s.ringingCalls.isNotEmpty, 'incoming call at b');
    await b.decline(ringing.ringingCalls.single.id, statusCode: 486, reasonPhrase: 'Busy Here');
    final ended = await until(a, (s) => s.callById(out)?.isEnded ?? false, 'declined call ended at a');
    expect(ended.callById(out)!.endReason, CallEndReason.busy);
    expect(ended.callById(out)!.sipStatusCode, 486);
  });

  test('call waiting: a second answered call holds the first, swap goes back', () async {
    final first = await a.dial('202');
    var ringing = await until(b, (s) => s.ringingCalls.isNotEmpty, 'first call at b');
    final b1 = ringing.ringingCalls.single.id;
    await b.answer(b1);
    await until(a, (s) => s.callById(first)?.state == CallState.answered, 'first call answered');

    final second = await a.dial('202');
    expect(a.state.callById(first)!.state, CallState.heldByMe);
    ringing = await until(b, (s) => s.ringingCalls.isNotEmpty, 'second call at b');
    final b2 = ringing.ringingCalls.single.id;
    await b.answer(b2);
    await until(a, (s) => s.callById(second)?.state == CallState.answered, 'second call answered');
    await until(b, (s) => s.callById(b2)?.state == CallState.answered, 'second call answered at b');
    expect(b.state.callById(b1)!.localHold, isTrue);
    expect(b.state.activeCallId, b2);

    await b.swap();
    expect(b.state.activeCallId, b1);
    expect(b.state.callById(b2)!.state, CallState.heldByMe);
    await until(a, (s) => s.callById(second)?.remoteHold ?? false, 'second call held by b, at a');

    await a.hangup(first);
    await a.hangup(second);
    await until(b, (s) => s.liveCalls.isEmpty, 'both calls ended at b');
  });
}
