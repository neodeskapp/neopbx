import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';
import '../features/settings/app_lock_gate.dart';
import '../features/settings/settings_providers.dart';
import '../l10n/l10n.dart';
import 'providers.dart';
import 'router.dart';

/// The app: the theme in light and dark, the 26 languages, the router.
class NeoPbxApp extends ConsumerStatefulWidget {
  const NeoPbxApp({super.key});

  @override
  ConsumerState<NeoPbxApp> createState() => _NeoPbxAppState();
}

class _NeoPbxAppState extends ConsumerState<NeoPbxApp> {
  StreamSubscription<String>? _enrolLinks;

  @override
  void initState() {
    super.initState();
    Future.microtask(_listenForEnrolmentLinks);
  }

  Future<void> _listenForEnrolmentLinks() async {
    if (!mounted) return;
    final platform = ref.read(enrolmentPlatformProvider);
    _enrolLinks = platform.incomingLinks.listen(_handleEnrolmentLink);
    final initial = await platform.takeInitialLink();
    if (mounted && initial != null && initial.isNotEmpty) {
      _handleEnrolmentLink(initial);
    }
  }

  void _handleEnrolmentLink(String raw) {
    if (!mounted) return;
    ref.read(pendingEnrolmentLinkProvider.notifier).offer(raw);
    final router = ref.read(routerProvider);
    if (router.routerDelegate.currentConfiguration.uri.path != '/add') {
      final hasSystems = (ref.read(phoneSystemsProvider).value?.systems ?? const []).isNotEmpty;
      if (hasSystems) {
        unawaited(router.push('/add'));
      } else {
        router.go('/add');
      }
    }
  }

  @override
  void dispose() {
    unawaited(_enrolLinks?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      localeListResolutionCallback: resolveAppLocale,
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
