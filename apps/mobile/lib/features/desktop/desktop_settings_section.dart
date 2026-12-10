import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'desktop_providers.dart';

/// Settings of the computer: start at sign-in and phone links. Shown on
/// Windows, macOS and Linux only.
class DesktopSettingsSection extends ConsumerWidget {
  const DesktopSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final settings = ref.watch(desktopSettingsProvider).value;
    if (settings == null) return const SizedBox.shrink();
    final controller = ref.read(desktopSettingsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(l10n.desktopStartTitle),
        const Hairline(),
        LineRow(
          key: const ValueKey('desktop-start-at-sign-in'),
          icon: NeoIcons.desktop,
          label: l10n.desktopStartAtSignIn,
          switchValue: settings.startAtSignIn,
          onPressed: () => unawaited(controller.setStartAtSignIn(!settings.startAtSignIn)),
        ),
        LineRow(
          key: const ValueKey('desktop-open-links'),
          icon: NeoIcons.call,
          label: l10n.desktopOpenLinks,
          switchValue: settings.openPhoneLinks,
          onPressed: () => unawaited(controller.setOpenPhoneLinks(!settings.openPhoneLinks)),
        ),
      ],
    );
  }
}
