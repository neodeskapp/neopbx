import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/api/api_caller.dart';
import '../../core/api/generated/neopbx_api.g.dart' hide Provider;
import '../../core/phone_systems/connection.dart';
import '../../core/phone_systems/phone_system.dart';

/// A registered phone or app returned by the server for the person's extension.
@immutable
class RegisteredDeviceInfo {
  const RegisteredDeviceInfo({
    required this.id,
    required this.name,
    required this.deviceType,
    required this.registered,
    this.address = '',
  });

  final String id;
  final String name;
  final String deviceType;
  final bool registered;
  final String address;
}

/// Active sessions and registered devices as far as the server's routes show
/// them for the signed-in account.
@immutable
class SessionsAndDevicesSnapshot {
  const SessionsAndDevicesSnapshot({
    required this.sessions,
    required this.devices,
    this.devicesPermissionDenied = false,
  });

  final List<Session> sessions;
  final List<RegisteredDeviceInfo> devices;
  final bool devicesPermissionDenied;
}

/// Reads and ends the person's own sessions, lists visible registered devices,
/// and reads server versions per phone system.
abstract interface class AccountSecurityRepository {
  Future<SessionsAndDevicesSnapshot> loadSessionsAndDevices();
  Future<void> endSession(String sessionId);
  Future<void> signOutEverywhere();
  Future<Map<String, String>> loadServerVersions(List<PhoneSystem> systems);
}

/// Server-backed [AccountSecurityRepository].
class ServerAccountSecurityRepository implements AccountSecurityRepository {
  const ServerAccountSecurityRepository({required this.getActiveConnection, required this.getConnectionForSystem});

  final Future<ServerConnection?> Function() getActiveConnection;
  final Future<ServerConnection?> Function(String systemId) getConnectionForSystem;

  @override
  Future<SessionsAndDevicesSnapshot> loadSessionsAndDevices() async {
    final conn = await getActiveConnection();
    if (conn == null) {
      return const SessionsAndDevicesSnapshot(sessions: [], devices: []);
    }
    final sessionPage = await conn.api.listMySessions();
    final (devices, denied) = await _loadDevices(conn);
    return SessionsAndDevicesSnapshot(
      sessions: List.unmodifiable(sessionPage.items),
      devices: List.unmodifiable(devices),
      devicesPermissionDenied: denied,
    );
  }

  Future<(List<RegisteredDeviceInfo>, bool)> _loadDevices(ServerConnection conn) async {
    String? extensionId;
    try {
      final status = await conn.api.getMyStatus();
      extensionId = status.extensionId.trim();
    } on ApiException {
      return (const <RegisteredDeviceInfo>[], false);
    }
    if (extensionId.isEmpty) {
      return (const <RegisteredDeviceInfo>[], false);
    }

    try {
      final page = await conn.api.listDevices(extensionId: extensionId, limit: 100, offset: 0);
      final onlineIds = <String>{};
      try {
        final regs = await conn.api.listDeviceRegistrations(extensionId: extensionId);
        for (final item in regs.items) {
          if (item.state == 'registered' || item.state == 'online') {
            onlineIds.add(item.deviceId);
          }
        }
      } on ApiException {
        // Registrations are optional; fall back to device list without live status.
      }
      final list = [
        for (final d in page.items)
          if (d.extensionId == extensionId)
            RegisteredDeviceInfo(
              id: d.id,
              name: d.name.isNotEmpty ? d.name : d.sipUsername,
              deviceType: d.kind,
              registered: onlineIds.contains(d.id),
            ),
      ];
      return (list, false);
    } on ApiException catch (e) {
      if (e.status == 403 || e.code == 'permission_denied') {
        return (const <RegisteredDeviceInfo>[], true);
      }
      return (const <RegisteredDeviceInfo>[], false);
    }
  }

  @override
  Future<void> endSession(String sessionId) async {
    final conn = await getActiveConnection();
    if (conn == null) throw const ApiException(ApiFailure.network);
    await conn.api.endMySession(id: sessionId);
  }

  @override
  Future<void> signOutEverywhere() async {
    final conn = await getActiveConnection();
    if (conn == null) throw const ApiException(ApiFailure.network);
    await conn.api.signOutEverywhere();
  }

  @override
  Future<Map<String, String>> loadServerVersions(List<PhoneSystem> systems) async {
    final versions = <String, String>{};
    for (final system in systems) {
      if (system.version.isNotEmpty) versions[system.id] = system.version;
      if (!system.signedIn) continue;
      try {
        final conn = await getConnectionForSystem(system.id);
        if (conn == null) continue;
        final health = await conn.api.getHealth();
        if (health.version.isNotEmpty) versions[system.id] = health.version;
      } on Object {
        // Keep the stored version when offline.
      }
    }
    return versions;
  }
}

/// In-memory fake [AccountSecurityRepository] for tests.
class FakeAccountSecurityRepository implements AccountSecurityRepository {
  FakeAccountSecurityRepository({
    SessionsAndDevicesSnapshot? initial,
    Map<String, String>? serverVersions,
    this.loadError,
    this.endError,
    this.signOutEverywhereError,
  }) : _snapshot = initial ?? defaultSnapshot(),
       _serverVersions = {...?serverVersions};

  static SessionsAndDevicesSnapshot defaultSnapshot({bool devicesPermissionDenied = false}) =>
      SessionsAndDevicesSnapshot(
        sessions: const [
          Session(
            id: 'sess-current',
            createdAt: '2026-12-01T08:00:00.000Z',
            lastSeenAt: '2026-12-07T09:15:00.000Z',
            expiresAt: '2026-12-31T08:00:00.000Z',
            remember: true,
            ip: '198.51.100.12',
            userAgent: 'NeoPBX Mobile (Android)',
            current: true,
          ),
          Session(
            id: 'sess-desktop',
            createdAt: '2026-12-03T10:00:00.000Z',
            lastSeenAt: '2026-12-06T17:40:00.000Z',
            expiresAt: '2026-12-30T10:00:00.000Z',
            remember: true,
            ip: '198.51.100.25',
            userAgent: 'Firefox on Linux',
            current: false,
          ),
        ],
        devices: devicesPermissionDenied
            ? const []
            : const [
                RegisteredDeviceInfo(id: 'dev-1', name: 'Desk phone 200', deviceType: 'desk_phone', registered: true),
                RegisteredDeviceInfo(id: 'dev-2', name: 'Web caller', deviceType: 'web', registered: false),
              ],
        devicesPermissionDenied: devicesPermissionDenied,
      );

  SessionsAndDevicesSnapshot _snapshot;
  final Map<String, String> _serverVersions;
  ApiException? loadError;
  ApiException? endError;
  ApiException? signOutEverywhereError;

  final List<String> endedSessionIds = [];
  int signOutEverywhereCount = 0;

  @override
  Future<SessionsAndDevicesSnapshot> loadSessionsAndDevices() async {
    if (loadError != null) throw loadError!;
    return _snapshot;
  }

  @override
  Future<void> endSession(String sessionId) async {
    if (endError != null) throw endError!;
    endedSessionIds.add(sessionId);
    _snapshot = SessionsAndDevicesSnapshot(
      sessions: List.unmodifiable(_snapshot.sessions.where((s) => s.id != sessionId)),
      devices: _snapshot.devices,
      devicesPermissionDenied: _snapshot.devicesPermissionDenied,
    );
  }

  @override
  Future<void> signOutEverywhere() async {
    if (signOutEverywhereError != null) throw signOutEverywhereError!;
    signOutEverywhereCount++;
    _snapshot = SessionsAndDevicesSnapshot(
      sessions: const [],
      devices: _snapshot.devices,
      devicesPermissionDenied: _snapshot.devicesPermissionDenied,
    );
  }

  @override
  Future<Map<String, String>> loadServerVersions(List<PhoneSystem> systems) async {
    final out = <String, String>{};
    for (final s in systems) {
      final v = _serverVersions[s.id] ?? s.version;
      if (v.isNotEmpty) out[s.id] = v;
    }
    return out;
  }
}

final accountSecurityRepositoryProvider = Provider<AccountSecurityRepository>((ref) {
  ref.watch(activeSystemProvider.select((s) => (s?.id, s?.signedIn)));
  return ServerAccountSecurityRepository(
    getActiveConnection: () => ref.read(activeConnectionProvider.future),
    getConnectionForSystem: (id) => ref.read(connectionProvider(id).future),
  );
});

final sessionsAndDevicesProvider = AsyncNotifierProvider<SessionsAndDevicesController, SessionsAndDevicesSnapshot>(
  SessionsAndDevicesController.new,
);

class SessionsAndDevicesController extends AsyncNotifier<SessionsAndDevicesSnapshot> {
  @override
  Future<SessionsAndDevicesSnapshot> build() => ref.watch(accountSecurityRepositoryProvider).loadSessionsAndDevices();

  Future<void> refresh() async {
    final repo = ref.read(accountSecurityRepositoryProvider);
    state = await AsyncValue.guard(repo.loadSessionsAndDevices);
  }

  Future<void> endSession(String sessionId) async {
    await ref.read(accountSecurityRepositoryProvider).endSession(sessionId);
    final current = state.value;
    if (current != null) {
      state = AsyncData(
        SessionsAndDevicesSnapshot(
          sessions: List.unmodifiable(current.sessions.where((s) => s.id != sessionId)),
          devices: current.devices,
          devicesPermissionDenied: current.devicesPermissionDenied,
        ),
      );
    }
  }

  Future<void> signOutEverywhere() async {
    await ref.read(accountSecurityRepositoryProvider).signOutEverywhere();
    final activeId = ref.read(activeSystemProvider)?.id;
    if (activeId != null) {
      await ref.read(phoneSystemsProvider.notifier).markSignedOut(activeId);
    }
    state = const AsyncData(SessionsAndDevicesSnapshot(sessions: [], devices: []));
  }
}

final serverVersionsProvider = FutureProvider<Map<String, String>>((ref) async {
  final systems = ref.watch(phoneSystemsProvider).value?.systems ?? const [];
  if (systems.isEmpty) return const {};
  return ref.watch(accountSecurityRepositoryProvider).loadServerVersions(systems);
});
