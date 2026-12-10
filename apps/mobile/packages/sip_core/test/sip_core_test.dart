// Drives the native engine from Dart: two accounts of one engine call each
// other over the loopback, each playing its own tone and measuring what it
// hears (native/src/testaudio.c). SIPCORE_LIB names the built library
// (native/build.sh); without it the test skips.
@TestOn('vm')
library;

import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:sip_core/sip_core.dart';
import 'package:test/test.dart';

const toneA = 1700;
const toneB = 1900;

void main() {
  final lib = Platform.environment['SIPCORE_LIB'];

  test(
    'two accounts call each other with audio both ways and keys',
    () async {
      final core = SipCore.open(lib);
      final seen = <Map<String, Object?>>[];
      final changed = StreamController<void>.broadcast();
      core.events.listen((e) {
        seen.add(e);
        changed.add(null);
      });

      // Waits for the first event from index `from` on that matches.
      Future<Map<String, Object?>> waitFor(int from, bool Function(Map<String, Object?>) match, String what) async {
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
        final players = (report['players'] as List).cast<Map<String, Object?>>();
        for (final p in players) {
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
        while (DateTime.now().isBefore(deadline)) {
          final m = seen.length;
          core.command('hears');
          final r = await waitFor(m, (e) => e['type'] == 'hears', 'hears');
          if (hearsOnly(r, 'a', toneB) && hearsOnly(r, 'b', toneA)) return;
          await Future<void>.delayed(const Duration(milliseconds: 100));
        }
        fail('a and b do not hear each other; events: ${seen.where((e) => e['type'] == 'hears').last}');
      }

      final port = 20000 + Random().nextInt(20000);
      core.start(
        config:
            '''
sip_listen 127.0.0.1:$port
sipcore_loopback yes
sip_transports udp
audio_player sctest,probe
audio_source sctest,tone
audio_alert sctest,probe
audio_txmode thread
module g711.so
module opus.so
module srtp.so
''',
      );
      expect(core.version, startsWith('sipcore '));

      var m = seen.length;
      for (final (id, hz) in [('a', toneA), ('b', toneB)]) {
        core.command(
          'account $id <sip:$id@127.0.0.1>;regint=0;'
          'audio_source=sctest,$hz;audio_player=sctest,$id;'
          'audio_codecs=opus/48000/2;mediaenc=srtp-mand',
        );
      }
      await waitFor(m, (e) => e['type'] == 'account_added' && e['account'] == 'b', 'account b');

      m = seen.length;
      core.command('dial a sip:b@127.0.0.1:$port');
      final dialing = await waitFor(m, (e) => e['type'] == 'dialing', 'dialing');
      final incoming = await waitFor(m, (e) => e['type'] == 'CALL_INCOMING' && e['account'] == 'b', 'incoming call');
      core.command('answer ${incoming['call']}');
      await waitFor(m, (e) => e['type'] == 'CALL_ESTABLISHED' && e['account'] == 'a', 'a talks');
      await waitFor(m, (e) => e['type'] == 'CALL_ESTABLISHED' && e['account'] == 'b', 'b talks');
      await bothHear();

      m = seen.length;
      core.command('calls');
      final calls = await waitFor(m, (e) => e['type'] == 'calls', 'calls');
      for (final c in (calls['calls'] as List).cast<Map<String, Object?>>()) {
        expect(c['codec'], 'opus');
        expect(c['secure'], isTrue);
      }

      m = seen.length;
      core.command('dtmf ${dialing['call']} 42');
      await waitFor(m, (e) => e['type'] == 'CALL_DTMF_START' && e['param'] == '4', 'key 4');
      await waitFor(m, (e) => e['type'] == 'CALL_DTMF_START' && e['param'] == '2', 'key 2');

      m = seen.length;
      core.command('hangup ${dialing['call']}');
      await waitFor(m, (e) => e['type'] == 'CALL_CLOSED' && e['account'] == 'b', 'b hung up');
      await core.stop();
      await changed.close();
    },
    skip: lib == null ? 'SIPCORE_LIB is not set' : false,
    timeout: const Timeout(Duration(seconds: 60)),
  );
}
