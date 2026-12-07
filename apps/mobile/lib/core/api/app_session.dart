import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

import '../platform/install_key.dart';
import 'api_caller.dart';
import 'dpop.dart';
import 'generated/neopbx_api.g.dart';
import 'http_api_caller.dart';
import 'server_address.dart';

/// Why a phone system was signed out on this phone.
enum AppSignOutReason {
  /// Signed in, or signed out manually by the person.
  none(''),

  /// The server refused to renew the session (revoked, expired, password
  /// changed, account disabled, evicted or refresh token reuse detected).
  refreshRefused('refresh_refused'),

  /// The server requires a newer version of the app.
  updateRequired('update_required'),

  /// An older cookie session could not be carried over to app sessions.
  sessionMigrated('session_migrated');

  const AppSignOutReason(this.code);

  final String code;

  static AppSignOutReason fromCode(String? raw) {
    if (raw == null || raw.isEmpty) return AppSignOutReason.none;
    for (final value in AppSignOutReason.values) {
      if (value.code == raw) return value;
    }
    return AppSignOutReason.none;
  }
}

/// Thrown when app lock is active and refresh token use requires biometrics or
/// the device passcode before contacting the server. Does not sign the phone
/// system out or wipe credentials.
class AppLockRequiredException implements Exception {
  const AppLockRequiredException();

  @override
  String toString() => 'AppLockRequiredException(unlock required before using refresh token)';
}

/// Stored credentials for one native app session bound to an install key.
@immutable
class AppSessionCredentials {
  const AppSessionCredentials({
    required this.sessionId,
    required this.keyId,
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
    required this.refreshExpiresAt,
  });

  factory AppSessionCredentials.fromPair(AppTokenPair pair, {required String keyId}) {
    final accessExp = DateTime.tryParse(pair.accessExpiresAt)?.toUtc();
    final refreshExp = DateTime.tryParse(pair.refreshExpiresAt)?.toUtc();
    if (pair.sessionId.isEmpty ||
        pair.accessToken.isEmpty ||
        pair.refreshToken.isEmpty ||
        accessExp == null ||
        refreshExp == null) {
      throw const ApiException(ApiFailure.badAnswer, message: 'invalid app token pair');
    }
    return AppSessionCredentials(
      sessionId: pair.sessionId,
      keyId: validateInstallKeyId(keyId),
      accessToken: pair.accessToken,
      refreshToken: pair.refreshToken,
      accessExpiresAt: accessExp,
      refreshExpiresAt: refreshExp,
    );
  }

  static const storageKind = 'app_session';

  final String sessionId;
  final String keyId;
  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;
  final DateTime refreshExpiresAt;

  /// Decodes what [encode] wrote. Returns null for empty, corrupt or legacy
  /// cookie-jar entries so the app never falls back to browser cookies.
  static AppSessionCredentials? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) return null;
      if (decoded['kind'] != storageKind) return null;
      final sessionId = decoded['session_id'];
      final keyId = decoded['key_id'];
      final access = decoded['access_token'];
      final refresh = decoded['refresh_token'];
      final accessExpStr = decoded['access_expires_at'];
      final refreshExpStr = decoded['refresh_expires_at'];
      if (sessionId is! String ||
          sessionId.isEmpty ||
          keyId is! String ||
          keyId.isEmpty ||
          access is! String ||
          access.isEmpty ||
          refresh is! String ||
          refresh.isEmpty ||
          accessExpStr is! String ||
          refreshExpStr is! String) {
        return null;
      }
      final accessExp = DateTime.tryParse(accessExpStr)?.toUtc();
      final refreshExp = DateTime.tryParse(refreshExpStr)?.toUtc();
      if (accessExp == null || refreshExp == null) return null;
      validateInstallKeyId(keyId);
      return AppSessionCredentials(
        sessionId: sessionId,
        keyId: keyId,
        accessToken: access,
        refreshToken: refresh,
        accessExpiresAt: accessExp,
        refreshExpiresAt: refreshExp,
      );
    } on Object {
      return null;
    }
  }

  /// Reports whether [raw] looks like a legacy cookie-only session entry.
  static bool isLegacyCookieSession(String? raw) {
    if (raw == null || raw.isEmpty) return false;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, Object?> && decoded['kind'] != storageKind && decoded['neopbx.sid'] is String;
    } on Object {
      return false;
    }
  }

  String encode() => jsonEncode({
    'kind': storageKind,
    'session_id': sessionId,
    'key_id': keyId,
    'access_token': accessToken,
    'refresh_token': refreshToken,
    'access_expires_at': accessExpiresAt.toUtc().toIso8601String(),
    'refresh_expires_at': refreshExpiresAt.toUtc().toIso8601String(),
  });

  @override
  bool operator ==(Object other) =>
      other is AppSessionCredentials &&
      other.sessionId == sessionId &&
      other.keyId == keyId &&
      other.accessToken == accessToken &&
      other.refreshToken == refreshToken &&
      other.accessExpiresAt == accessExpiresAt &&
      other.refreshExpiresAt == refreshExpiresAt;

  @override
  int get hashCode => Object.hash(sessionId, keyId, accessToken, refreshToken, accessExpiresAt, refreshExpiresAt);

  /// Never includes access or refresh tokens.
  @override
  String toString() =>
      'AppSessionCredentials(sessionId: $sessionId, keyId: $keyId, accessExpiresAt: ${accessExpiresAt.toIso8601String()})';
}

/// Gate invoked before using the refresh token. Returns true if refresh may
/// proceed, false if app lock denied or cancelled unlock.
typedef RefreshGate = Future<bool> Function();

/// Serializes refresh operations per phone system across callers and isolates.
abstract interface class SessionRefreshLock {
  Future<T> runExclusive<T>(String systemId, Future<T> Function() action);
}

/// In-isolate + cross-isolate exclusive lock per phone system.
///
/// Within one isolate, calls queue in FIFO order. Across isolates (or separate
/// processes), an atomic `O_CREAT | O_EXCL` lock file under [directoryProvider]
/// serializes refreshes and recovers from crashed holders after [leaseDuration].
class FileSessionRefreshLock implements SessionRefreshLock {
  FileSessionRefreshLock(
    this._directoryProvider, {
    this.leaseDuration = const Duration(seconds: 30),
    this.acquireTimeout = const Duration(seconds: 35),
    this.pollInterval = const Duration(milliseconds: 25),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Future<String?> Function() _directoryProvider;
  final Duration leaseDuration;
  final Duration acquireTimeout;
  final Duration pollInterval;
  final DateTime Function() _clock;
  final _localQueues = <String, Future<void>>{};
  final _ownerId = randomDpopJti(Random.secure());

  @override
  Future<T> runExclusive<T>(String systemId, Future<T> Function() action) {
    final previous = _localQueues[systemId] ?? Future<void>.value();
    final completer = Completer<void>();
    final nextQueue = previous.whenComplete(() => completer.future);
    _localQueues[systemId] = nextQueue;

    return previous.then((_) async {
      try {
        return await _runWithFileLock(systemId, action);
      } finally {
        completer.complete();
        if (identical(_localQueues[systemId], nextQueue)) {
          unawaited(_localQueues.remove(systemId));
        }
      }
    });
  }

  Future<T> _runWithFileLock<T>(String systemId, Future<T> Function() action) async {
    final dirPath = await _directoryProvider();
    if (dirPath == null || dirPath.isEmpty) {
      return action();
    }
    final dir = Directory(dirPath);
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    final hash = sha256.convert(utf8.encode(systemId)).toString().substring(0, 24);
    final lockFile = File('${dir.path}${Platform.pathSeparator}refresh_$hash.lock');
    final deadline = _clock().toUtc().add(acquireTimeout);
    var acquired = false;

    while (!acquired) {
      try {
        await lockFile.create(exclusive: true);
        acquired = true;
        final expiresAtMs = _clock().toUtc().add(leaseDuration).millisecondsSinceEpoch;
        await lockFile.writeAsString(jsonEncode({'owner': _ownerId, 'expires_ms': expiresAtMs}), flush: true);
      } on PathExistsException {
        if (await _isStale(lockFile)) {
          try {
            await lockFile.delete();
          } on FileSystemException {
            // Another isolate deleted it first; retry.
          }
          continue;
        }
        if (!_clock().toUtc().isBefore(deadline)) {
          throw const ApiException(ApiFailure.network, message: 'timed out waiting for session refresh lock');
        }
        await Future<void>.delayed(pollInterval);
      } on FileSystemException {
        // Lock directory unavailable (for example read-only test environment):
        // fall back to in-isolate lock only.
        return action();
      }
    }

    try {
      return await action();
    } finally {
      try {
        if (lockFile.existsSync()) {
          await lockFile.delete();
        }
      } on FileSystemException {
        // Best-effort cleanup.
      }
    }
  }

  Future<bool> _isStale(File lockFile) async {
    final nowMs = _clock().toUtc().millisecondsSinceEpoch;
    try {
      final stat = lockFile.statSync();
      if (stat.type == FileSystemEntityType.notFound) return false;
      final content = await lockFile.readAsString();
      if (content.isNotEmpty) {
        final decoded = jsonDecode(content);
        if (decoded is Map<String, Object?> && decoded['expires_ms'] is int) {
          return nowMs > (decoded['expires_ms']! as int);
        }
      }
      // File created without payload yet: only stale after full lease duration.
      return nowMs - stat.modified.toUtc().millisecondsSinceEpoch > leaseDuration.inMilliseconds;
    } on Object {
      return false;
    }
  }
}

/// In-memory [SessionRefreshLock] for single-isolate unit tests.
class MemorySessionRefreshLock implements SessionRefreshLock {
  final _queues = <String, Future<void>>{};

  @override
  Future<T> runExclusive<T>(String systemId, Future<T> Function() action) {
    final previous = _queues[systemId] ?? Future<void>.value();
    final completer = Completer<void>();
    final nextQueue = previous.whenComplete(() => completer.future);
    _queues[systemId] = nextQueue;
    return previous.then((_) async {
      try {
        return await action();
      } finally {
        completer.complete();
        if (identical(_queues[systemId], nextQueue)) {
          unawaited(_queues.remove(systemId));
        }
      }
    });
  }
}

/// Sends one raw HTTP request without automatic authentication or retries.
typedef RawTransport = Future<ApiResponse> Function(
  String method,
  String path, {
  Map<String, String>? headers,
  ApiBody? body,
});

/// Manages one phone system's DPoP app session: proof signing, clock-skew
/// calibration, serialized token rotation (in-isolate and across isolates),
/// persisting each new token pair before use, single lost-answer retry inside
/// the server's 20-second grace window, app-lock gating of refresh token use,
/// and credential wipe on refusal.
class AppSessionManager {
  AppSessionManager({
    required this.systemId,
    required this.address,
    required AppSessionCredentials initialSession,
    required this.keyStore,
    required this.readStored,
    required this.writeStored,
    required this.onRevoked,
    required this._sendRaw,
    SessionRefreshLock? lock,
    this.refreshGate,
    DateTime Function()? clock,
    Random? random,
    this.proactiveRefreshMargin = const Duration(seconds: 60),
    this.graceWindow = const Duration(seconds: 20),
  }) : _session = initialSession,
       _lock = lock ?? MemorySessionRefreshLock(),
       _clock = clock ?? DateTime.now,
       _proofBuilder = DpopProofBuilder(keyStore: keyStore, keyId: initialSession.keyId, clock: clock, random: random);

  final String systemId;
  final ServerAddress address;
  final InstallKeyStore keyStore;
  final Future<AppSessionCredentials?> Function() readStored;
  final Future<void> Function(AppSessionCredentials session) writeStored;
  final Future<void> Function(AppSignOutReason reason, ApiException? error) onRevoked;
  final RawTransport _sendRaw;
  final SessionRefreshLock _lock;
  final RefreshGate? refreshGate;
  final DateTime Function() _clock;
  final Duration proactiveRefreshMargin;
  final Duration graceWindow;
  final DpopProofBuilder _proofBuilder;

  AppSessionCredentials _session;
  Duration _clockOffset = Duration.zero;
  Future<AppSessionCredentials>? _inFlight;
  bool _revoked = false;

  String get sessionId => _session.sessionId;
  String get keyId => _session.keyId;
  bool get isRevoked => _revoked;
  Duration get clockOffset => _clockOffset;

  /// Current UTC time calibrated against the server's `Date` header when the
  /// phone clock is skewed beyond 15 seconds.
  DateTime get serverNow => _clock().toUtc().add(_clockOffset);

  /// Updates [_clockOffset] from an HTTP `Date` response header.
  void observeServerDate(String? dateHeader) {
    final parsed = _parseHttpDateHeader(dateHeader);
    if (parsed == null) return;
    final diff = parsed.difference(_clock().toUtc());
    _clockOffset = diff.abs() > const Duration(seconds: 15) ? diff : Duration.zero;
  }

  /// Checks whether [dateHeader] shows a >30 s clock difference from [sentAt],
  /// updating [_clockOffset] if so. Returns true when the offset changed enough
  /// to explain a rejected DPoP `iat`.
  bool adjustClockIfSkewed(String? dateHeader, DateTime sentAt) {
    final parsed = _parseHttpDateHeader(dateHeader);
    if (parsed == null) return false;
    final skew = parsed.difference(sentAt.toUtc()).abs();
    if (skew <= const Duration(seconds: 30)) return false;
    _clockOffset = parsed.difference(_clock().toUtc());
    return true;
  }

  /// Returns an access token that is not near expiry, rotating if needed.
  Future<AppSessionCredentials> currentAccessToken() async {
    if (_revoked) {
      throw const ApiException(ApiFailure.refused, status: 401, code: 'token_invalid');
    }
    if (!serverNow.isBefore(_session.accessExpiresAt.subtract(proactiveRefreshMargin))) {
      return refresh(failedAccessToken: _session.accessToken);
    }
    return _session;
  }

  /// Builds `Authorization: DPoP ...` and a fresh `DPoP` proof header for
  /// [method] and [path] on [address], rotating proactively when near expiry.
  Future<(Map<String, String> headers, AppSessionCredentials session, DateTime sentAt)> buildAuthHeaders(
    String method,
    String path, {
    bool includeAppVersion = false,
  }) async {
    final creds = await currentAccessToken();
    return buildAuthHeadersFor(method, path, creds, includeAppVersion: includeAppVersion);
  }

  /// Builds headers for a specific [creds] snapshot without triggering refresh.
  Future<(Map<String, String> headers, AppSessionCredentials session, DateTime sentAt)> buildAuthHeadersFor(
    String method,
    String path,
    AppSessionCredentials creds, {
    bool includeAppVersion = false,
  }) async {
    final sentAt = serverNow;
    final proof = await _proofBuilder.build(
      method: method,
      address: address,
      path: path,
      token: creds.accessToken,
      now: sentAt,
    );
    final headers = <String, String>{
      HttpHeaders.authorizationHeader: 'DPoP ${creds.accessToken}',
      'DPoP': proof,
      if (includeAppVersion) 'X-NeoPBX-App-Version': '$appSignInProtocolVersion',
    };
    return (headers, creds, sentAt);
  }

  /// Rotates the token pair via `POST /api/app/refresh`.
  ///
  /// Serialized per phone system in-isolate and across isolates. Re-reads
  /// secure storage inside the lock so a concurrent isolate's already-stored
  /// rotation is reused without replaying a spent refresh token. Persists the
  /// new pair before updating in-memory state or returning it. Retries once
  /// with the old refresh token inside [graceWindow] when a response is lost.
  Future<AppSessionCredentials> refresh({String? failedAccessToken}) {
    if (_revoked) {
      return Future.error(const ApiException(ApiFailure.refused, status: 401, code: 'token_invalid'));
    }
    final existing = _inFlight;
    if (existing != null) return existing;

    late final Future<AppSessionCredentials> future;
    future = _runRefresh(failedAccessToken, () {
      if (identical(_inFlight, future)) _inFlight = null;
    });
    _inFlight = future;
    return future;
  }

  Future<AppSessionCredentials> _runRefresh(String? failedAccessToken, void Function() clearInFlight) async {
    await Future<void>.value();
    try {
      return await _lock.runExclusive(systemId, () => _refreshLocked(failedAccessToken));
    } finally {
      clearInFlight();
    }
  }

  Future<AppSessionCredentials> _refreshLocked(String? failedAccessToken) async {
    if (_revoked) {
      throw const ApiException(ApiFailure.refused, status: 401, code: 'token_invalid');
    }

    // Re-read secure storage inside the cross-isolate lock: another isolate
    // may have already rotated while we waited.
    final stored = await readStored();
    if (stored == null) {
      await _triggerRevoked(AppSignOutReason.refreshRefused, null);
      throw const ApiException(ApiFailure.refused, status: 401, code: 'token_invalid');
    }
    final rotatedElsewhere = stored.refreshToken != _session.refreshToken;
    _session = stored;
    if (rotatedElsewhere &&
        (failedAccessToken == null || stored.accessToken != failedAccessToken) &&
        serverNow.isBefore(stored.accessExpiresAt.subtract(proactiveRefreshMargin))) {
      return stored;
    }

    // App lock guards the refresh token's use after the configured timeout.
    final gate = refreshGate;
    if (gate != null && !await gate()) {
      throw const AppLockRequiredException();
    }

    final oldRefreshToken = _session.refreshToken;
    final firstAttemptWall = _clock().toUtc();
    var lostAnswerRetried = false;
    var clockSkewRetried = false;

    while (true) {
      final sentAt = serverNow;
      final proof = await _proofBuilder.build(
        method: 'POST',
        address: address,
        path: '/api/app/refresh',
        token: oldRefreshToken,
        now: sentAt,
      );
      final headers = <String, String>{
        'DPoP': proof,
        'X-NeoPBX-App-Version': '$appSignInProtocolVersion',
        HttpHeaders.acceptHeader: 'application/json',
      };
      final body = ApiBody.json({'refresh_token': oldRefreshToken});

      ApiResponse response;
      try {
        response = await _sendRaw('POST', '/api/app/refresh', headers: headers, body: body);
      } on ApiException catch (e) {
        final isLostAnswer = e.failure == ApiFailure.network || e.failure == ApiFailure.badAnswer;
        final withinGrace = _clock().toUtc().difference(firstAttemptWall) < graceWindow;
        if (isLostAnswer && !lostAnswerRetried && withinGrace) {
          lostAnswerRetried = true;
          continue;
        }
        rethrow;
      }

      final error = readEnvelope(response);
      if (error == null) {
        observeServerDate(response.headers['date']);
        final decoded = response.body.isEmpty ? null : jsonDecode(response.text);
        final data = decoded is Map<String, Object?> ? decoded['data'] : null;
        if (data is! Map<String, Object?>) {
          final withinGrace = _clock().toUtc().difference(firstAttemptWall) < graceWindow;
          if (!lostAnswerRetried && withinGrace) {
            lostAnswerRetried = true;
            continue;
          }
          throw ApiException(ApiFailure.badAnswer, status: response.status, message: 'missing token pair');
        }
        final next = AppSessionCredentials.fromPair(AppTokenPair.fromJson(data), keyId: _session.keyId);
        // Save both new tokens atomically BEFORE using or exposing them.
        await writeStored(next);
        _session = next;
        return next;
      }

      // Incomplete or non-JSON body on a broken connection counts as a lost answer.
      if (error.failure == ApiFailure.badAnswer) {
        final withinGrace = _clock().toUtc().difference(firstAttemptWall) < graceWindow;
        if (!lostAnswerRetried && withinGrace) {
          lostAnswerRetried = true;
          continue;
        }
        throw error;
      }

      // Clock skew on proof iat: the server checks DPoP before touching spent
      // state, so adjusting clock offset and retrying once is safe.
      if (error.status == 401 && !clockSkewRetried && adjustClockIfSkewed(response.headers['date'], sentAt)) {
        clockSkewRetried = true;
        continue;
      }

      observeServerDate(response.headers['date']);

      if (error.status == 400 && error.code == 'app_update_required') {
        await _triggerRevoked(AppSignOutReason.updateRequired, error);
        throw error;
      }

      if (error.status == 401 || error.status == 403) {
        await _triggerRevoked(AppSignOutReason.refreshRefused, error);
        throw error;
      }

      // 5xx or 429: transient server error; keep local credentials intact.
      throw error;
    }
  }

  Future<void> _triggerRevoked(AppSignOutReason reason, ApiException? error) async {
    if (_revoked) return;
    _revoked = true;
    _proofBuilder.clearCache();
    await onRevoked(reason, error);
  }

  /// Drops cached key material when closing the connection.
  void dispose() {
    _proofBuilder.clearCache();
  }
}

DateTime? _parseHttpDateHeader(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    return HttpDate.parse(raw).toUtc();
  } on Object {
    return null;
  }
}
