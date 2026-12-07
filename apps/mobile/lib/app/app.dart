import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';
import '../features/settings/app_lock_gate.dart';
import '../features/settings/settings_providers.dart';
import '../l10n/l10n.dart';
import 'router.dart';

/// The app: the theme in light and dark, the 26 languages, the router.
class NeoPbxApp extends ConsumerWidget {
  const NeoPbxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;
    final locale = ref.watch(localeProvider).value;
    return MaterialApp.router(
      title: 'NeoPBX',
      debugShowCheckedModeBanner: false,
      theme: neoTheme(neoLight),
      darkTheme: neoTheme(neoDark),
      themeMode: mode,
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      // The system bars take the page's background and readable icons.
      builder: (context, child) {
        final c = context.neo;
        final dark = c.brightness == Brightness.dark;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: (dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
            statusBarColor: c.bg,
            systemNavigationBarColor: c.bg,
            systemNavigationBarDividerColor: c.line,
          ),
          child: AppLockGate(child: child ?? const SizedBox.shrink()),
        );
      },
    );
  }
}
