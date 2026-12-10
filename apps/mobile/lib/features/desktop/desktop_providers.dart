import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/platform/desktop_links.dart';
import '../../core/platform/desktop_platform.dart';
import 'desktop_browser_sign_in.dart';
import 'desktop_integration.dart';

/// Starting with the computer and taking links, per system.
final desktopIntegrationProvider = Provider<DesktopIntegration>((ref) => DesktopIntegration());

/// The links the system hands the app; none on a phone.
final desktopLinksProvider = Provider<DesktopLinks>((ref) {
  if (!isDesktopPlatform) return const NoDesktopLinks();
  final links = PlatformDesktopLinks();
  ref.onDispose(links.dispose);
  return links;
});

/// The identity provider's sign-in in the default browser; its way back
/// comes through [desktopLinksProvider].
final desktopBrowserSignInProvider = Provider<DesktopBrowserSignIn>((ref) => DesktopBrowserSignIn());

/// The desktop's own settings.
@immutable
class DesktopSettings {
  const DesktopSettings({this.openPhoneLinks = true, this.startAtSignIn = false});

  /// tel:, callto: and sip: links from other programs come to NeoPBX.
  final bool openPhoneLinks;

  /// The app starts hidden when the person signs in to the computer.
  final bool startAtSignIn;

  DesktopSettings copyWith({bool? openPhoneLinks, bool? startAtSignIn}) => DesktopSettings(
    openPhoneLinks: openPhoneLinks ?? this.openPhoneLinks,
    startAtSignIn: startAtSignIn ?? this.startAtSignIn,
  );
}

const _openLinksKey = 'desktop.open_phone_links';

final desktopSettingsProvider = AsyncNotifierProvider<DesktopSettingsController, DesktopSettings>(
  DesktopSettingsController.new,
);

class DesktopSettingsController extends AsyncNotifier<DesktopSettings> {
  @override
  Future<DesktopSettings> build() async {
    final prefs = ref.watch(preferencesProvider);
    final integration = ref.watch(desktopIntegrationProvider);
    final open = await prefs.getString(_openLinksKey) != 'false';
    var start = false;
    try {
      start = await integration.autostartEnabled();
    } on Object {
      // The system did not answer: shown as off.
    }
    return DesktopSettings(openPhoneLinks: open, startAtSignIn: start);
  }

  /// Takes the app's links, and phone links as the setting says. The app
  /// does it at every start of a release build, so a moved or updated app
  /// keeps its links.
  Future<void> registerLinks() async {
    final s = await future;
    await ref.read(desktopIntegrationProvider).registerLinks(phoneLinks: s.openPhoneLinks);
  }

  Future<void> setOpenPhoneLinks(bool on) async {
    final current = await future;
    await ref.read(preferencesProvider).setString(_openLinksKey, on ? 'true' : 'false');
    state = AsyncData(current.copyWith(openPhoneLinks: on));
    try {
      await ref.read(desktopIntegrationProvider).registerLinks(phoneLinks: on);
    } on Object {
      // Kept as set; the next start tries again.
    }
  }

  Future<void> setStartAtSignIn(bool on) async {
    final current = await future;
    try {
      await ref.read(desktopIntegrationProvider).setAutostart(on);
      state = AsyncData(current.copyWith(startAtSignIn: on));
    } on Object {
      state = AsyncData(current.copyWith(startAtSignIn: await ref.read(desktopIntegrationProvider).autostartEnabled()));
    }
  }
}

/// Starts the desktop's links at the app's start: in a release build the
/// app takes its schemes. Debug builds leave the system's handlers alone.
void startDesktopIntegration(ProviderContainer container) {
  if (!isDesktopPlatform || !kReleaseMode) return;
  unawaited(container.read(desktopSettingsProvider.notifier).registerLinks().catchError((Object _) {}));
}
