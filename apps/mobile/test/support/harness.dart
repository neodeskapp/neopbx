import 'dart:async';
import 'dart:convert';

import 'package:call_engine/call_engine.dart' as ce;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/app.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/events/live_events.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/core/phone_systems/phone_systems_repository.dart';
import 'package:neopbx/core/platform/app_permissions.dart';
import 'package:neopbx/core/platform/app_security.dart';
import 'package:neopbx/core/platform/device_contacts.dart';
import 'package:neopbx/core/platform/diagnostics_exporter.dart';
import 'package:neopbx/core/platform/phone_platform.dart';
import 'package:neopbx/core/platform/recording_audio.dart';
import 'package:neopbx/core/storage/stores.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/calls/call_state.dart';
import 'package:neopbx/features/calls/call_tones.dart';
import 'package:neopbx/features/chat/chat_cache.dart';
import 'package:neopbx/features/chat/chat_notifications.dart';
import 'package:neopbx/features/chat/chat_platform.dart';
import 'package:neopbx/features/chat/chat_providers.dart';
import 'package:neopbx/features/chat/chat_repository.dart';
import 'package:neopbx/features/contacts/contacts_providers.dart';
import 'package:neopbx/features/contacts/contacts_repository.dart';
import 'package:neopbx/features/dialpad/dial_contacts.dart';
import 'package:neopbx/features/dialpad/dial_controller.dart';
import 'package:neopbx/features/recent/recent_providers.dart';
import 'package:neopbx/features/recent/recent_repository.dart';
import 'package:neopbx/features/settings/account_security_repository.dart';
import 'package:neopbx/features/settings/call_audio_service.dart';
import 'package:neopbx/features/settings/forwarding_repository.dart';
import 'package:neopbx/features/status/status_repository.dart';
import 'package:neopbx/features/team/team_providers.dart';
import 'package:neopbx/features/team/team_repository.dart';
import 'package:neopbx/features/voicemail/voicemail_audio_platform.dart';
import 'package:neopbx/features/voicemail/voicemail_player.dart';
import 'package:neopbx/features/voicemail/voicemail_providers.dart';
import 'package:neopbx/features/voicemail/voicemail_recorder.dart';
import 'package:neopbx/features/voicemail/voicemail_repository.dart';
import 'package:neopbx/l10n/l10n.dart';
import 'package:telecom/telecom.dart' as tc;

/// A phone system of the sample company, signed in.
PhoneSystem fernhill({bool signedIn = true}) => PhoneSystem(
  id: 'fernhill',
  address: ServerAddress.parse('pbx.fernhill.example').$1!,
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
  bool includeVoicemailDefaults = true,
  double textScale = 1,
  Locale? locale,
  double pixelRatio = 3,
  bool dark = false,
  ChatRepository? Function(String systemId)? chatRepositoryFor,
  ChatCacheStore? chatCache,
  ChatLocalNotifier? chatNotifier,
  ChatPlatform? chatPlatform,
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
  final defaultChatRepos = <String, FakeChatRepository>{};
  final resolvedCache = chatCache ?? MemoryChatCacheStore();
  final resolvedNotifier = chatNotifier ?? FakeChatLocalNotifier();
  final resolvedPlatform = chatPlatform ?? FakeChatPlatform();
  final defaults = <Override>[
    preferencesProvider.overrideWithValue(prefs),
    secretStoreProvider.overrideWithValue(secrets),
    deviceContactsProvider.overrideWithValue(FakeDeviceContacts()),
    recordingAudioPlayerProvider.overrideWithValue(FakeRecordingAudioPlayer()),
    liveEventMessagesProvider.overrideWith((ref) => const Stream<LiveMessage>.empty()),
    dialContactsProvider.overrideWithValue(const FakeDialContacts()),
    contactsRepositoryProvider.overrideWithValue(FakeContactsRepository.empty()),
    recentRepositoryProvider.overrideWithValue(FakeRecentRepository.empty()),
    teamRepositoryProvider.overrideWithValue(FakeTeamRepository.empty()),
    chatCacheStoreProvider.overrideWithValue(resolvedCache),
    chatLocalNotifierProvider.overrideWithValue(resolvedNotifier),
    chatPlatformProvider.overrideWithValue(resolvedPlatform),
    chatSystemRepositoryProvider.overrideWith(
      (ref, id) async => chatRepositoryFor != null
          ? chatRepositoryFor(id)
          : defaultChatRepos.putIfAbsent(id, FakeChatRepository.empty),
    ),
    if (includeVoicemailDefaults) ...[
      voicemailRepositoryProvider.overrideWith((ref) {
        final repo = FakeVoicemailRepository.empty();
        ref.onDispose(() => unawaited(repo.dispose()));
        return repo;
      }),
      voicemailAudioPlatformProvider.overrideWith((ref) {
        final platform = FakeVoicemailAudioPlatform();
        ref.onDispose(() => unawaited(platform.dispose()));
        return platform;
      }),
      voicemailPlayerProvider.overrideWith((ref) {
        final player = FakeVoicemailAudioPlayer(ref.watch(voicemailAudioPlatformProvider));
        ref.onDispose(() => unawaited(player.dispose()));
        return player;
      }),
      voicemailRecorderProvider.overrideWith((ref) {
        final recorder = FakeVoicemailGreetingRecorder();
        ref.onDispose(() => unawaited(recorder.dispose()));
        return recorder;
      }),
    ],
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
    telecomProvider.overrideWith((ref) {
      final telecom = tc.FakeTelecom();
      ref.onDispose(() => unawaited(telecom.dispose()));
      return telecom;
    }),
    phoneDialerProvider.overrideWithValue(FakePhoneDialer()),
    connectivityMonitorProvider.overrideWithValue(const ce.StaticConnectivityMonitor()),
    callTonePlayerProvider.overrideWith((ref) {
      final player = FakeCallTonePlayer();
      ref.onDispose(() => unawaited(player.dispose()));
      return player;
    }),
    callStateSourceProvider.overrideWithValue(const NoCallsSource()),
    callStarterProvider.overrideWithValue(const NoCallStarter()),
    callAudioServiceProvider.overrideWith((ref) {
      if (callAudioService != null) return callAudioService;
      final audio = FakeCallAudioService();
      ref.onDispose(audio.dispose);
      return audio;
    }),
  ];
  final explicit = {for (final o in overrides) o.origin};
  final container = ProviderContainer(
    retry: (count, error) => null,
    overrides: [
      for (final d in defaults)
        if (!explicit.contains(d.origin)) d,
      ...overrides,
    ],
  );
  addTearDown(() async {
    for (final repo in defaultChatRepos.values) {
      await repo.dispose();
    }
    if (chatNotifier == null) {
      await resolvedNotifier.dispose();
    }
  });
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
