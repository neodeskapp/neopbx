import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/platform/app_permissions.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'call_audio_service.dart';
import 'no_microphone_view.dart';
import 'settings_providers.dart';

/// Shared microphone level meter and speaker test tone widget used by Settings
/// and the first run.
class AudioTestPanel extends ConsumerStatefulWidget {
  const AudioTestPanel({super.key, this.compactBlocked = true});

  final bool compactBlocked;

  @override
  ConsumerState<AudioTestPanel> createState() => _AudioTestPanelState();
}

class _AudioTestPanelState extends ConsumerState<AudioTestPanel> {
  CallAudioService? _audio;
  StreamSubscription<double>? _micSub;
  bool _testingMic = false;
  bool _playingTone = false;
  double _level = 0;

  @override
  void dispose() {
    unawaited(_micSub?.cancel());
    _micSub = null;
    if (_playingTone) {
      unawaited(_audio?.stopTestTone());
    }
    super.dispose();
  }

  Future<void> _toggleMic() async {
    if (_testingMic) {
      final sub = _micSub;
      _micSub = null;
      setState(() {
        _testingMic = false;
        _level = 0;
      });
      await sub?.cancel();
      return;
    }
    final perms = ref.read(permissionsProvider).value;
    if (perms != null && perms.microphone != PermissionState.granted) return;
    final stream = ref.read(callAudioServiceProvider).microphoneLevel();
    setState(() {
      _testingMic = true;
      _level = 0.05;
    });
    _micSub = stream.listen((value) {
      if (mounted) setState(() => _level = value.clamp(0.0, 1.0));
    });
  }

  Future<void> _toggleTone() async {
    final audio = ref.read(callAudioServiceProvider);
    _audio = audio;
    if (_playingTone) {
      await audio.stopTestTone();
      if (mounted) setState(() => _playingTone = false);
      return;
    }
    await audio.playTestTone();
    if (mounted) setState(() => _playingTone = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final perms = ref.watch(permissionsProvider).value;

    if (perms?.microphone == PermissionState.denied) {
      return NoMicrophonePermissionView(
        compact: widget.compactBlocked,
        onOpenSettings: () => unawaited(ref.read(permissionsProvider.notifier).openAppSettings()),
      );
    }

    if (perms?.microphone == PermissionState.notDetermined) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NoticeBox(icon: NeoIcons.mic, text: l10n.setupMicText),
          const SizedBox(height: NeoSpace.s3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NeoButton(
              label: l10n.setupMicAllow,
              icon: NeoIcons.mic,
              onPressed: () => unawaited(ref.read(permissionsProvider.notifier).requestMicrophone()),
            ),
          ),
        ],
      );
    }

    final percent = (_level * 100).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: NeoSpace.s2, bottom: NeoSpace.s2),
          child: Row(
            children: [
              Icon(NeoIcons.mic, size: 20, color: c.ink2),
              const SizedBox(width: NeoSpace.s2),
              Expanded(
                child: Semantics(
                  label: l10n.settingsInputLevel,
                  value: '$percent%',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(NeoRadius.round),
                    child: Container(
                      key: const Key('audio-level-meter'),
                      height: 10,
                      color: c.fill,
                      alignment: AlignmentDirectional.centerStart,
                      child: FractionallySizedBox(
                        widthFactor: _testingMic ? _level.clamp(0.04, 1.0) : 0,
                        child: Container(color: c.ink),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Wrap(
          spacing: NeoSpace.s2,
          runSpacing: NeoSpace.s2,
          children: [
            NeoButton(
              label: _testingMic ? l10n.settingsStopTest : l10n.settingsTestMic,
              icon: NeoIcons.mic,
              onPressed: _toggleMic,
            ),
            NeoButton(
              label: _playingTone ? l10n.settingsStopTest : l10n.setupPlayTestSound,
              icon: NeoIcons.audio,
              onPressed: _toggleTone,
            ),
          ],
        ),
      ],
    );
  }
}
