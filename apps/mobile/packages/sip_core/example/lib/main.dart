// Shows the engine's version and the audio devices it finds. The work is
// in integration_test/loopback_test.dart.
import 'package:flutter/widgets.dart';
import 'package:sip_core/sip_core.dart';

void main() => runApp(const EngineInfo());

class EngineInfo extends StatelessWidget {
  const EngineInfo({super.key});

  @override
  Widget build(BuildContext context) {
    final core = SipCore.instance..start();
    final lines = [
      core.version,
      for (final d in core.audioDevices(SipAudioRole.input)) 'in: $d',
      for (final d in core.audioDevices(SipAudioRole.output)) 'out: $d',
    ];
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: const Color(0xFFFFFFFF),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [for (final l in lines) Text(l, style: const TextStyle(color: Color(0xFF000000)))],
        ),
      ),
    );
  }
}
