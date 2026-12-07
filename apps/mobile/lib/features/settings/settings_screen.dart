import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/api/http_api_caller.dart';
import '../../core/phone_systems/phone_system.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../shell/home_shell.dart';
import 'settings_providers.dart';

/// Settings: phone systems, appearance, language and about. The screens
/// workstream adds audio, ring tone, notifications, status and forwarding
/// as groups of their own above the phone systems.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final systems = ref.watch(phoneSystemsProvider).value ?? PhoneSystems.empty;
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final locale = ref.watch(localeProvider).value;
    final config = ref.watch(appConfigProvider);
    return Scaffold(
      backgroundColor: context.neo.bg,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, 0, NeoSpace.s5, NeoSpace.s6),
              children: [
                PageBar(backLabel: l10n.settingsClose, onBack: () => context.pop()),
                PageTitle(l10n.settingsTitle),
                GroupLabel(l10n.systemsHeading),
                const Hairline(),
                for (final s in systems.systems) _SystemRow(system: s, active: s.id == systems.active?.id),
                Padding(
                  padding: const EdgeInsets.only(top: NeoSpace.s3),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: NeoButton(
                      label: l10n.systemsAdd,
                      icon: NeoIcons.plus,
                      onPressed: () => context.push('/add'),
                    ),
                  ),
                ),
                GroupLabel(l10n.settingsAppearance),
                const Hairline(),
                for (final (m, label) in [
                  (ThemeMode.system, l10n.settingsSameAsPhone),
                  (ThemeMode.light, l10n.themeLight),
                  (ThemeMode.dark, l10n.themeDark),
                ])
                  OptionRow(
                    title: label,
                    selected: m == mode,
                    onPressed: () => ref.read(themeModeProvider.notifier).set(m),
                  ),
                GroupLabel(l10n.settingsLanguage),
                const Hairline(),
                OptionRow(
                  title: l10n.settingsSameAsPhone,
                  selected: locale == null,
                  onPressed: () => ref.read(localeProvider.notifier).set(null),
                ),
                for (final l in appLocales)
                  OptionRow(
                    title: localeNames[localeTag(l)] ?? localeTag(l),
                    selected: locale != null && localeTag(locale) == localeTag(l),
                    onPressed: () => ref.read(localeProvider.notifier).set(l),
                  ),
                GroupLabel(l10n.settingsAbout),
                const Hairline(),
                NeoRow(title: 'NeoPBX', subtitle: l10n.settingsVersion(appVersion)),
                NeoRow(
                  title: l10n.settingsLicences,
                  trailing: const Icon(NeoIcons.next),
                  onPressed: () =>
                      showLicensePage(context: context, applicationName: 'NeoPBX', applicationVersion: appVersion),
                ),
                if (config.showGallery)
                  NeoRow(
                    title: l10n.settingsGallery,
                    trailing: const Icon(NeoIcons.next),
                    onPressed: () => context.push('/gallery'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A phone system with what can be done with it: switch to it, sign out or
/// in again, remove it.
class _SystemRow extends ConsumerWidget {
  const _SystemRow({required this.system, required this.active});

  final PhoneSystem system;
  final bool active;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(phoneSystemsProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OptionRow(
          title: system.name,
          subtitle: '${phoneSystemDetail(l10n, system)}\n${system.address.display}',
          selected: active,
          onPressed: () => controller.setActive(system.id),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: NeoSpace.s2),
          child: Wrap(
            spacing: NeoSpace.s2,
            runSpacing: NeoSpace.s2,
            children: [
              if (system.signedIn)
                NeoButton(label: l10n.signOut, icon: NeoIcons.signOut, onPressed: () => controller.signOut(system.id))
              else
                NeoButton(
                  label: l10n.settingsSignInAgain,
                  onPressed: () => context.push('/add?system=${Uri.encodeComponent(system.id)}'),
                ),
              NeoButton(
                label: l10n.settingsRemove,
                icon: NeoIcons.remove,
                onPressed: () => _confirmRemove(context, ref),
              ),
            ],
          ),
        ),
        const Hairline(),
      ],
    );
  }

  Future<void> _confirmRemove(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final yes = await showNeoSheet<bool>(
      context: context,
      builder: (context, bottom) => NeoSheet(
        title: l10n.settingsRemoveTitle(system.name),
        bottom: bottom,
        body: Text(l10n.settingsRemoveText, style: NeoText.body.copyWith(color: context.neo.ink)),
        actions: [
          NeoButton(label: l10n.cancel, height: bottom ? 48 : 44, onPressed: () => Navigator.of(context).pop(false)),
          NeoButton(
            label: l10n.settingsRemove,
            kind: NeoButtonKind.primary,
            height: bottom ? 48 : 44,
            onPressed: () => Navigator.of(context).pop(true),
          ),
        ],
      ),
    );
    if (yes ?? false) await ref.read(phoneSystemsProvider.notifier).remove(system.id);
  }
}
