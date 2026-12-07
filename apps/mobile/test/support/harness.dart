import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/app.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/core/phone_systems/phone_systems_repository.dart';
import 'package:neopbx/core/platform/app_permissions.dart';
import 'package:neopbx/core/platform/app_security.dart';
import 'package:neopbx/core/platform/diagnostics_exporter.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/settings/account_security_repository.dart';
import 'package:neopbx/features/settings/call_audio_service.dart';
import 'package:neopbx/features/settings/forwarding_repository.dart';
import 'package:neopbx/features/status/status_repository.dart';
import 'package:neopbx/l10n/l10n.dart';

/// A phone system of the sample company, signed in.
PhoneSystem fernhill({bool signedIn = true}) => PhoneSystem(
  id: 'fernhill',
  address: ServerAddress.parse('pbx.fernhill.example')!.$1!,
  name: 'Fernhill IT',
  version: '0.0.92',
  username: 'e2e_owner',
  displayName: 'Clara Fernhill',
  extension: '200',
  signedIn: signedIn,
);

/// Stores that already hold [systems], the first one active.
(MemoryPreferencesStore, MemorySecretStore) storesWith(List<PhoneSystem> systems) {
  final prefs = MemoryPreferencesStore({
    PhoneSystemsRepository.key: jsonEncode({
      'systems': [for (final s in systems) s.toJson()],
      'active': systems.isEmpty ? null : systems.first.id,
    }),
  });
  final secrets = MemorySecretStore({
    for (final s in systems)
      if (s.signedIn) s.sessionKey: jsonEncode({'neopbx.sid': 'x' * 64}),
  });
  return (prefs, secrets);
}

/// Pumps the whole app at [size] with [systems] on the phone.
Future<ProviderContainer> pumpApp(
  WidgetTester tester, {
  List<PhoneSystem>? systems,
  Size size = const Size(390, 844),
  List<Override> overrides = const [],
  StatusRepository? statusRepository,
  ForwardingRepository? forwardingRepository,
  AccountSecurityRepository? accountSecurityRepository,
  AppPermissions? appPermissions,
  BiometricAuthenticator? biometricAuthenticator,
  AppSwitcherShield? appSwitcherShield,
  DiagnosticsExporter? diagnosticsExporter,
  CallAudioService? callAudioService,
  Map<String, String> extraPrefs = const {},
  double textScale = 1,
  Locale? locale,
  double pixelRatio = 3,
  bool dark = false,
}) async {
  tester.view
    ..physicalSize = size * pixelRatio
    ..devicePixelRatio = pixelRatio;
  tester.platformDispatcher.platformBrightnessTestValue = dark ? Brightness.dark : Brightness.light;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final (prefs, secrets) = storesWith(systems ?? [fernhill()]);
  prefs.values.addAll(extraPrefs);
  if (locale != null) prefs.values['language'] = localeTag(locale);
  final container = ProviderContainer(
    retry: (count, error) => null,
    overrides: [
      preferencesProvider.overrideWithValue(prefs),
      secretStoreProvider.overrideWithValue(secrets),
      statusRepositoryProvider.overrideWith((ref) {
        if (statusRepository != null) return statusRepository;
        final repo = FakeStatusRepository();
        ref.onDispose(repo.dispose);
        return repo;
      }),
      forwardingRepositoryProvider.overrideWithValue(forwardingRepository ?? FakeForwardingRepository()),
      accountSecurityRepositoryProvider.overrideWithValue(accountSecurityRepository ?? FakeAccountSecurityRepository()),
      appPermissionsProvider.overrideWithValue(appPermissions ?? FakeAppPermissions()),
      biometricAuthenticatorProvider.overrideWithValue(biometricAuthenticator ?? FakeBiometricAuthenticator()),
      appSwitcherShieldProvider.overrideWithValue(appSwitcherShield ?? FakeAppSwitcherShield()),
      diagnosticsExporterProvider.overrideWithValue(diagnosticsExporter ?? FakeDiagnosticsExporter()),
      callAudioServiceProvider.overrideWith((ref) {
        if (callAudioService != null) return callAudioService;
        final audio = FakeCallAudioService();
        ref.onDispose(audio.dispose);
        return audio;
      }),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const NeoPbxApp()));
  await tester.pumpAndSettle();
  await settleImages(tester);
  return container;
}

/// Decodes every image on screen (the logo) so a picture never misses one.
Future<void> settleImages(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}
