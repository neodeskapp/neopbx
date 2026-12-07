import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/http_api_caller.dart';
import '../../core/licences.g.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';

/// Open-source licences generated from the app's pinned packages
/// (`pubspec.lock`) and `THIRD_PARTY_NOTICES.md`, plus bundled full texts from
/// Flutter's [LicenseRegistry].
class LicencesScreen extends StatefulWidget {
  const LicencesScreen({super.key});

  @override
  State<LicencesScreen> createState() => _LicencesScreenState();
}

class _LicencesScreenState extends State<LicencesScreen> {
  Map<String, List<String>>? _registryTexts;

  Future<Map<String, List<String>>> _loadRegistry() async {
    if (_registryTexts != null) return _registryTexts!;
    final map = <String, List<String>>{};
    await for (final entry in LicenseRegistry.licenses) {
      final text = entry.paragraphs.map((p) => p.text).join('\n\n');
      for (final pkg in entry.packages) {
        map.putIfAbsent(pkg, () => []).add(text);
      }
    }
    _registryTexts = map;
    return map;
  }

  Future<void> _showLicenceSheet(String title, String? fallbackSubtitle, {String? packageName}) async {
    final registry = await _loadRegistry();
    final texts = packageName != null ? (registry[packageName] ?? const <String>[]) : const <String>[];
    if (!mounted) return;
    final bodyText = texts.isNotEmpty ? texts.join('\n\n---\n\n') : (fallbackSubtitle ?? title);
    await showNeoSheet<void>(
      context: context,
      builder: (context, bottom) => NeoSheet(
        title: title,
        bottom: bottom,
        body: SelectableText(bodyText, style: NeoText.body.copyWith(color: context.neo.ink)),
        actions: [
          NeoButton(
            label: context.l10n.commonDone,
            kind: NeoButtonKind.primary,
            height: bottom ? 48 : 44,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final isTablet = NeoLayout.of(context).isTablet;

    final noticesCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(l10n.settingsLicencesNotices),
        const Hairline(),
        for (final notice in appThirdPartyNotices)
          NeoRow(
            title: notice.name,
            subtitle: notice.licence,
            trailing: const Icon(NeoIcons.next),
            onPressed: () =>
                _showLicenceSheet(notice.name, '${notice.licence}\n\n${notice.detail}', packageName: notice.name),
          ),
      ],
    );

    final packagesCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(l10n.settingsLicencesPackages),
        const Hairline(),
        for (final pkg in appPackageLicences)
          NeoRow(
            title: pkg.name,
            subtitle: pkg.version,
            trailing: const Icon(NeoIcons.next),
            onPressed: () => _showLicenceSheet('${pkg.name} ${pkg.version}', pkg.version, packageName: pkg.name),
          ),
      ],
    );

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, 0, NeoSpace.s5, NeoSpace.s7),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isTablet ? 980 : 640),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageBar(backLabel: l10n.commonBack, onBack: () => context.pop()),
                  PageTitle(l10n.settingsLicences, subtitle: Text('NeoPBX ${l10n.settingsVersion(appVersion)}')),
                  const SizedBox(height: NeoSpace.s2),
                  if (isTablet)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: noticesCol),
                        const SizedBox(width: NeoSpace.s6),
                        Expanded(child: packagesCol),
                      ],
                    )
                  else ...[
                    noticesCol,
                    const SizedBox(height: NeoSpace.s4),
                    packagesCol,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
