/// The app's dependency injection: every service a screen uses comes from a
/// provider here or in its feature's `providers.dart`. `main.dart` overrides
/// the platform ones; tests override whatever they fake.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/api/cookie_jar.dart';
import '../core/api/server_address.dart';
import '../core/events/live_events.dart';
import '../core/phone_systems/connection.dart';
import '../core/phone_systems/phone_system.dart';
import '../core/phone_systems/phone_systems_repository.dart';
import '../core/platform/browser_sign_in.dart';
import '../core/platform/device_contacts.dart';
import '../core/platform/recording_audio.dart';
import '../core/storage/stores.dart';

/// Settings fixed at build time.
@immutable
class AppConfig {
  const AppConfig({this.allowPlainHttp = false, this.showGallery = false});

  /// From the build: `--dart-define=NEOPBX_ALLOW_HTTP=true` in a debug build
  /// lets the app talk plain http, for the test stack on an emulator
  /// (`http://10.0.2.2:PORT`). A release build never does, whatever is set.
  factory AppConfig.fromEnvironment() =>
      const AppConfig(allowPlainHttp: kDebugMode && bool.fromEnvironment('NEOPBX_ALLOW_HTTP'), showGallery: kDebugMode);

  final bool allowPlainHttp;

  /// The component gallery is reachable from Settings.
  final bool showGallery;
}

final appConfigProvider = Provider<AppConfig>((ref) => AppConfig.fromEnvironment());

/// Must be overridden: `main.dart` gives [PlatformSecretStore], tests a
/// [MemorySecretStore].
final secretStoreProvider = Provider<SecretStore>((ref) => throw UnimplementedError('override secretStoreProvider'));

/// Must be overridden like [secretStoreProvider].
final preferencesProvider = Provider<PreferencesStore>(
  (ref) => throw UnimplementedError('override preferencesProvider'),
);

final connectionFactoryProvider = Provider<ConnectionFactory>((ref) => HttpConnectionFactory());

/// The system browser for an identity provider's sign-in.
final browserSignInProvider = Provider<BrowserSignIn>((ref) => const PlatformBrowserSignIn());

/// The phone's own address book, read on the device only with permission.
final deviceContactsProvider = Provider<DeviceContacts>((ref) => const PlatformDeviceContacts());

/// Plays call recordings through the earpiece or speaker with scrubbing.
final recordingAudioPlayerProvider = Provider<RecordingAudioPlayer>((ref) {
  final player = PlatformRecordingAudioPlayer();
  ref.listen(activeSystemProvider.select((s) => (s?.id, s?.signedIn, s?.username)), (prev, next) {
    if (prev != null && prev != next) {
      unawaited(player.stop());
    }
  });
  ref.onDispose(player.dispose);
  return player;
});

/// Live messages from the active phone system's `/ws/console-events` socket.
/// Emits a synthetic [LiveMessage.resync] whenever a lost socket reconnects.
final liveEventMessagesProvider = StreamProvider<LiveMessage>((ref) {
  final system = ref.watch(activeSystemProvider);
  final connection = (system == null || !system.signedIn) ? null : ref.watch(connectionProvider(system.id)).value;
  if (system == null || connection == null) return const Stream<LiveMessage>.empty();
  final controller = StreamController<LiveMessage>();
  final socket = connection.liveEvents();
  var openedOnce = false;
  final msgSub = socket.messages.listen((msg) {
    if (!controller.isClosed) controller.add(msg);
  });
  final stateSub = socket.states.listen((conn) {
    if (conn.status == LiveStatus.open) {
      if (openedOnce && !controller.isClosed) {
        controller.add(LiveMessage(LiveMessage.resync, DateTime.now().toUtc(), const {'type': LiveMessage.resync}));
      }
      openedOnce = true;
    } else if (conn.status == LiveStatus.signedOut) {
      unawaited(ref.read(phoneSystemsProvider.notifier).markSignedOut(system.id));
    }
  });
  socket.start();
  ref.onDispose(() {
    unawaited(msgSub.cancel());
    unawaited(stateSub.cancel());
    unawaited(socket.dispose());
    unawaited(controller.close());
  });
  return controller.stream;
});

final phoneSystemsRepositoryProvider = Provider<PhoneSystemsRepository>(
  (ref) => PhoneSystemsRepository(
    preferences: ref.watch(preferencesProvider),
    secrets: ref.watch(secretStoreProvider),
    allowPlainHttp: ref.watch(appConfigProvider).allowPlainHttp,
  ),
);

/// The phone systems on this phone and the active one.
final phoneSystemsProvider = AsyncNotifierProvider<PhoneSystemsController, PhoneSystems>(PhoneSystemsController.new);

/// Adds, switches, signs out and removes phone systems.
class PhoneSystemsController extends AsyncNotifier<PhoneSystems> {
  PhoneSystemsRepository get _repo => ref.read(phoneSystemsRepositoryProvider);

  @override
  Future<PhoneSystems> build() => _repo.load();

  Future<PhoneSystems> _current() async => state.value ?? await future;

  Future<void> _set(PhoneSystems value) async {
    state = AsyncData(value);
    await _repo.save(value);
  }

  /// Adds [system] signed in with [cookies], or replaces the one with its
  /// id or address (signing in again), and makes it the active one.
  Future<void> add(PhoneSystem system, CookieJar cookies) async {
    final now = await _current();
    final same = now.systems.where((s) => s.id == system.id || s.address == system.address).firstOrNull;
    final stored = same == null ? system : system.withId(same.id);
    await _repo.saveSession(stored, cookies);
    final list = [
      for (final s in now.systems)
        if (s.id == stored.id) stored else s,
      if (same == null) stored,
    ];
    await _set(PhoneSystems(List.unmodifiable(list), stored.id));
  }

  /// Changes what the app knows about [system] (its name, the person's
  /// extension), not its session.
  Future<void> updateSystem(PhoneSystem system) async {
    final now = await _current();
    await _set(PhoneSystems([for (final s in now.systems) s.id == system.id ? system : s], now.activeId));
  }

  Future<void> setActive(String id) async {
    final now = await _current();
    if (now.byId(id) == null) return;
    await _set(PhoneSystems(now.systems, id));
  }

  /// Signs out on the server (when it answers) and forgets the session.
  /// The phone system stays in the list, signed out.
  Future<void> signOut(String id) async {
    final now = await _current();
    final system = now.byId(id);
    if (system == null) return;
    try {
      // Its own connection: the shared one depends on this controller.
      final cookies = await _repo.session(system);
      if (cookies.hasSession) {
        await ref.read(connectionFactoryProvider).connect(system.address, cookies).api.signOut();
      }
    } on Object {
      // Signed out here anyway: the session is forgotten below.
    }
    await markSignedOut(id);
  }

  /// The server ended the session: forget it here.
  Future<void> markSignedOut(String id) async {
    final now = await _current();
    final system = now.byId(id);
    if (system == null) return;
    await _repo.forgetSession(system);
    if (!system.signedIn) return;
    await _set(PhoneSystems([for (final s in now.systems) s.id == id ? s.copyWith(signedIn: false) : s], now.activeId));
  }

  /// Signs out and removes the phone system from this phone.
  Future<void> remove(String id) async {
    await signOut(id);
    final now = await _current();
    final rest = now.systems.where((s) => s.id != id).toList();
    final active = now.activeId == id ? rest.firstOrNull?.id : now.activeId;
    await _set(PhoneSystems(List.unmodifiable(rest), active));
  }
}

/// The connection to a signed-in phone system, null while it is signed out.
/// It is made again only when the system's address, sign-in or user changes.
final connectionProvider = FutureProvider.family<ServerConnection?, String>((ref, id) async {
  final key = await ref.watch(
    phoneSystemsProvider.selectAsync((v) {
      final s = v.byId(id);
      return s == null ? null : (s.address.origin, s.signedIn, s.username);
    }),
  );
  if (key == null || !key.$2) return null;
  final systems = await ref.read(phoneSystemsProvider.future);
  final system = systems.byId(id)!;
  final repo = ref.read(phoneSystemsRepositoryProvider);
  final cookies = await repo.session(system);
  if (!cookies.hasSession) return null;
  return ref
      .read(connectionFactoryProvider)
      .connect(
        system.address,
        cookies,
        onCookiesChanged: () => repo.saveSession(system, cookies),
        onSignedOut: (_) => ref.read(phoneSystemsProvider.notifier).markSignedOut(id),
      );
});

/// The phone system the app shows.
final activeSystemProvider = Provider<PhoneSystem?>((ref) => ref.watch(phoneSystemsProvider).value?.active);

/// The connection of [activeSystemProvider].
final activeConnectionProvider = FutureProvider<ServerConnection?>((ref) async {
  final id = ref.watch(activeSystemProvider.select((s) => s?.id));
  if (id == null) return null;
  return ref.watch(connectionProvider(id).future);
});

/// Reads a typed address with the build's http rule.
(ServerAddress?, AddressProblem?) parseAddress(Ref ref, String input) =>
    ServerAddress.parse(input, allowPlainHttp: ref.read(appConfigProvider).allowPlainHttp);
