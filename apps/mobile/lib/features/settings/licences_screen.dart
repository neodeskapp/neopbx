import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/http_api_caller.dart';
import '../../core/licences.g.dart';
import '../../core/platform/desktop_platform.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';

/// Open-source licences built from Flutter's bundled [LicenseRegistry] (every
/// tree-shaken runtime package, the Flutter framework, the engine and the
/// bundled fonts registered at startup) paired with the pinned package versions
/// and notices from `pubspec.lock` and `THIRD_PARTY_NOTICES.md`.
class LicencesScreen extends StatefulWidget {
  const LicencesScreen({super.key});

  @override
  State<LicencesScreen> createState() => _LicencesScreenState();
}

class _LicencesScreenState extends State<LicencesScreen> {
  Map<String, List<String>>? _registryTexts;

  @override
  void initState() {
    super.initState();
    unawaited(_warmRegistry());
  }

  Future<void> _warmRegistry() async {
    await _loadRegistry();
    if (mounted) setState(() {});
  }

  Future<Map<String, List<String>>> _loadRegistry() async {
    if (_registryTexts != null) return _registryTexts!;
    final map = <String, List<String>>{};
    await for (final entry in LicenseRegistry.licenses) {
      final text = entry.paragraphs.map((p) => p.text).join('\n\n');
      for (final pkg in entry.packages) {
        if (pkg.isEmpty) continue;
        map.putIfAbsent(pkg, () => []).add(text);
      }
    }
    _registryTexts = map;
    return map;
  }

  List<String> _textsFor(Map<String, List<String>> registry, {String? packageName, ThirdPartyNotice? notice}) {
    if (packageName != null) {
      final direct = registry[packageName];
      if (direct != null && direct.isNotEmpty) return direct;
    }
    if (notice == null) return const [];
    final out = <String>[];
    final seen = <String>{};
    void addPkg(String key) {
      for (final text in registry[key] ?? const <String>[]) {
        if (seen.add(text)) out.add(text);
      }
    }

    addPkg(notice.name);
    final lower = notice.name.toLowerCase();
    if (lower.startsWith('funnel display')) addPkg('Funnel Display');
    if (lower.startsWith('ibm plex sans')) addPkg('IBM Plex Sans');
    for (final token in notice.name.split(RegExp(r'[, ]+'))) {
      if (token.isNotEmpty) addPkg(token);
    }
    if (lower.contains('and its platform packages')) {
      final prefix = '${notice.name.split(' ').first}_';
      for (final key in registry.keys) {
        if (key.startsWith(prefix)) addPkg(key);
      }
    }
    return out;
  }

  Future<void> _showLicenceSheet(
    String title,
    String? fallbackSubtitle, {
    String? packageName,
    ThirdPartyNotice? notice,
  }) async {
    final registry = await _loadRegistry();
    final texts = _textsFor(registry, packageName: packageName, notice: notice);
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

  List<({String name, String? subtitle, String sheetTitle, String fallback})> _bundledPackages() {
    final byName = {for (final p in appPackageLicences) p.name: p};
    final registry = _registryTexts;
    // In a compiled APK/iOS bundle, Flutter's NOTICES.Z populates `flutter` and
    // `engine` alongside the exact tree-shaken packages in use.
    final hasCompiledNotices = registry != null && (registry.containsKey('flutter') || registry.containsKey('engine'));
    bool shipsHere(String name) => packageShipsHere(byName[name], desktop: isDesktopPlatform);
    final names = <String>{
      if (hasCompiledNotices) ...registry.keys else ...byName.keys,
      if (!hasCompiledNotices && registry != null) ...registry.keys,
    }.where(shipsHere).toList()..sort();

    return [
      for (final name in names)
        (
          name: name,
          subtitle: byName[name] == null ? null : '${byName[name]!.version}, ${byName[name]!.licence}',
          sheetTitle: byName[name] == null ? name : '$name ${byName[name]!.version}',
          fallback: byName[name] == null ? name : '${byName[name]!.version}, ${byName[name]!.licence}',
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final isTablet = NeoLayout.of(context).isTablet;
    final packages = _bundledPackages();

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
            onPressed: () => _showLicenceSheet(notice.name, '${notice.licence}\n\n${notice.detail}', notice: notice),
          ),
      ],
    );

    final packagesCol = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(l10n.settingsLicencesPackages),
        const Hairline(),
        for (final pkg in packages)
          NeoRow(
            title: pkg.name,
            subtitle: pkg.subtitle,
            trailing: const Icon(NeoIcons.next),
            onPressed: () => _showLicenceSheet(pkg.sheetTitle, pkg.fallback, packageName: pkg.name),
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

/// Whether [package] ships in this app: a plugin's Windows, macOS and Linux
/// parts only in the desktop app, its Android and iOS parts only on phones.
/// A name the list does not know (from Flutter's own notices) ships.
bool packageShipsHere(PackageLicence? package, {required bool desktop}) => switch (package?.ships) {
  PackageShips.desktop => desktop,
  PackageShips.phone => !desktop,
  _ => true,
};
