// Drives the native engine from Dart, as the apps will: the build hook
// builds and bundles it, and two accounts of one engine call each other over
// the loopback, each playing its own tone and measuring what it hears
// (native/src/testaudio.c).
@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:sip_core/sip_core.dart';
import 'package:test/test.dart';

const toneA = 1700;
const toneB = 1900;

void main() {
  final core = SipCore.instance;
  final seen = <SipEvent>[];
  final changed = StreamController<void>.broadcast();
  late int port;

  setUpAll(() {
    core.events.listen((e) {
      seen.add(e);
      changed.add(null);
    });
    port = 20000 + Random().nextInt(20000);
    core.start(SipEngineConfig(listen: '127.0.0.1:$port', loopback: true, verifyServer: false));
    // Steady test tones are not speech.
    core.audioProcessing(echoCancel: false, noiseSuppress: false);
  });

  tearDownAll(() async {
    core.stop();
    await changed.close();
  });

  Future<SipEvent> waitFor(int from, bool Function(SipEvent) match, String what) async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    var i = from;
    for (;;) {
      for (; i < seen.length; i++) {
        if (match(seen[i])) return seen[i];
      }
      final left = deadline.difference(DateTime.now());
      if (left.isNegative) fail('no $what; events: $seen');
      await changed.stream.first.timeout(left, onTimeout: () {});
    }
  }

  bool hearsOnly(Map<String, Object?> report, String device, int hz) {
    for (final p in (report['players'] as List).cast<Map<String, Object?>>()) {
      if (p['device'] != device) continue;
      if ((p['blocks'] as num) < 8 || (p['age_ms'] as num) > 100) return false;
      final tones = (p['tones'] as Map).cast<String, num>();
      final max = (p['max'] as Map).cast<String, num>();
      if (tones['$hz']! < 0.8) return false;
      return max.entries.every((t) => t.key == '$hz' || t.value <= 0.05);
    }
    return false;
  }

  Future<void> bothHear() async {
    final deadline = DateTime.now().add(const Duration(seconds: 10));
    var last = '';
    while (DateTime.now().isBefore(deadline)) {
      last = core.testHears();
      final r = jsonDecode(last) as Map<String, Object?>;
      if (hearsOnly(r, 'a', toneB) && hearsOnly(r, 'b', toneA)) return;
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    fail('a and b do not hear each other: $last');
  }

  test('the engine lists its audio drivers', () {
    final inputs = core.audioDevices(SipAudioRole.input);
    final outputs = core.audioDevices(SipAudioRole.output);
    // The test driver is left out; a build has its system's drivers.
    expect(inputs.where((d) => d.driver == 'sctest'), isEmpty);
    expect(outputs.where((d) => d.driver == 'sctest'), isEmpty);
    expect(() => core.selectAudio(SipAudioRole.input, 'no-such-driver'), throwsA(isA<SipCoreException>()));
  });

  test('two accounts call each other with audio both ways, SRTP, hold and keys', () async {
    expect(core.version, startsWith('sipcore '));
    for (final (id, hz) in [('a', toneA), ('b', toneB)]) {
      core.addAccount(
        id,
        SipAccountConfig(
          aor: 'sip:$id@127.0.0.1',
          registerSeconds: 0,
          codecs: 'opus',
          mediaEncryption: SipMediaEncryption.sdes,
          audioSource: 'sctest,$hz',
          audioPlayer: 'sctest,$id',
        ),
      );
    }
    expect(
      () => core.addAccount('a', const SipAccountConfig(aor: 'sip:a@127.0.0.1')),
      throwsA(isA<SipCoreException>()),
    );

    var m = seen.length;
    final call = core.dial('a', 'sip:b@127.0.0.1:$port');
    expect(call, startsWith('a:'));
    final incoming = await waitFor(m, (e) => e.type == SipEventType.callIncoming && e.account == 'b', 'incoming call');
    core.answer(incoming.call);
    await waitFor(m, (e) => e.type == SipEventType.callEstablished && e.account == 'a', 'a talks');
    await waitFor(m, (e) => e.type == SipEventType.callEstablished && e.account == 'b', 'b talks');
    await bothHear();

    final info = core.callInfo(call);
    expect(info.codec, 'opus');
    expect(info.secure, isTrue);
    expect(info.outgoing, isTrue);
    expect(core.calls().map((c) => c.account).toSet(), {'a', 'b'});

    m = seen.length;
    core.hold(call);
    await waitFor(m, (e) => e.type == SipEventType.callHeldRemote && e.account == 'b', 'b sees the hold');
    await waitFor(
      m,
      (e) => e.type == SipEventType.callMediaUpdated && e.account == 'a' && e.text == 'answer',
      'the hold answered',
    );
    expect(core.callInfo(call).onHold, isTrue);
    m = seen.length;
    core.hold(call, on: false);
    await waitFor(m, (e) => e.type == SipEventType.callResumedRemote && e.account == 'b', 'b sees the resume');
    await bothHear();

    m = seen.length;
    core.dtmf(call, '42');
    await waitFor(m, (e) => e.type == SipEventType.callDtmf && e.key == '4', 'key 4');
    await waitFor(m, (e) => e.type == SipEventType.callDtmf && e.key == '2', 'key 2');

    m = seen.length;
    core.hangup(call);
    await waitFor(m, (e) => e.type == SipEventType.callClosed && e.account == 'b', 'b hung up');
    expect(() => core.answer(call), throwsA(isA<SipCoreException>()));
    core.removeAccount('a');
    core.removeAccount('b');
    expect(core.calls(), isEmpty);
  }, timeout: const Timeout(Duration(seconds: 60)));
}
