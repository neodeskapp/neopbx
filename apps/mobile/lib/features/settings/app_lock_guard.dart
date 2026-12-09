import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/app_security.dart';
import 'settings_providers.dart';

/// Shared app-lock state used by both [AppLockGate] (UI overlay) and
/// [AppSessionManager] (guarding refresh token use after the chosen timeout).
class AppLockGuard extends ChangeNotifier {
  AppLockGuard(this._ref);

  final Ref _ref;

  bool _locked = false;
  bool _covered = false;
  bool _unlockedOnce = false;
  DateTime? _backgroundedWall;
  Duration? _backgroundedMono;
  int? _backgroundedBootMs;
  Future<bool>? _inFlightPrompt;
  String _localizedReason = 'Unlock NeoPBX';

  bool get isLocked => _locked;

  /// The person unlocked the app since it started.
  bool get unlockedOnce => _unlockedOnce;
  bool get isCovered => _covered;
  bool get isPrompting => _inFlightPrompt != null;
  DateTime? get backgroundedWall => _backgroundedWall;
  Duration? get backgroundedMono => _backgroundedMono;
  int? get backgroundedBootMs => _backgroundedBootMs;

  void setLocalizedReason(String reason) {
    if (reason.isNotEmpty) _localizedReason = reason;
  }

  /// Called once on cold start once [appLockSettingsProvider] settles.
  void markInitialChecked({required bool enabled, required bool hasError}) {
    final shouldLock = enabled || hasError;
    _locked = shouldLock;
    if (shouldLock) _unlockedOnce = false;
  }

  /// Called right after the person turns app lock ON in Settings (having just
  /// passed biometric/passcode confirmation).
  void markEnabledFromSettings() {
    _locked = false;
    _covered = false;
    _unlockedOnce = true;
    clearBackgroundTimestamps();
    notifyListeners();
  }

  /// Called when the person turns app lock OFF.
  void markDisabled({bool notify = true}) {
    final changed = _locked || _covered || _unlockedOnce || _backgroundedWall != null;
    _locked = false;
    _covered = false;
    _unlockedOnce = false;
    clearBackgroundTimestamps();
    if (changed && notify) notifyListeners();
  }

  /// Marks the app backgrounded/inactive and records the first backgrounding
  /// timestamps across wall clock and monotonic clock. Returns true when this
  /// is the first background transition since the app was active.
  bool markBackgrounded({required DateTime wallNow, required Duration monoNow}) {
    final firstBg = _backgroundedWall == null;
    _backgroundedWall ??= wallNow;
    _backgroundedMono ??= monoNow;
    if (!_covered) {
      _covered = true;
      notifyListeners();
    }
    return firstBg;
  }

  void updateBackgroundBootMs(int? bootMs) {
    if (_backgroundedWall != null) {
      _backgroundedBootMs ??= bootMs;
    }
  }

  void setCovered(bool covered) {
    if (_covered == covered) return;
    _covered = covered;
    notifyListeners();
  }

  void setLockState({required bool locked, required bool covered, bool notify = true}) {
    final changed = _locked != locked || _covered != covered;
    _locked = locked;
    _covered = covered;
    if (!locked) _unlockedOnce = true;
    if (changed && notify) notifyListeners();
  }

  void clearBackgroundTimestamps() {
    _backgroundedWall = null;
    _backgroundedMono = null;
    _backgroundedBootMs = null;
  }

  /// Returns true when the configured app-lock timeout has elapsed (or the
  /// system clock was rewound) since the recorded background timestamps.
  bool hasTimedOut({
    required AppLockSettings settings,
    required DateTime wallNow,
    required Duration monoNow,
    int? bootNow,
    DateTime? bgWall,
    Duration? bgMono,
    int? bgBootMs,
  }) {
    final timeout = Duration(seconds: settings.timeoutSeconds);
    final checkWall = bgWall ?? _backgroundedWall;
    final checkMono = bgMono ?? _backgroundedMono;
    final checkBoot = bgBootMs ?? _backgroundedBootMs;
    final wallElapsed = checkWall == null ? null : wallNow.difference(checkWall);
    final monoElapsed = checkMono == null ? null : monoNow - checkMono;
    if (wallElapsed != null && (wallElapsed.isNegative || wallElapsed >= timeout)) return true;
    if (monoElapsed != null && (monoElapsed.isNegative || monoElapsed >= timeout)) return true;
    if (checkBoot != null) {
      if (bootNow == null || bootNow < checkBoot) return true;
      if (Duration(milliseconds: bootNow - checkBoot) >= timeout) return true;
    }
    return false;
  }

  /// Prompts biometrics or device passcode once (deduplicating concurrent
  /// callers) and unlocks both the UI gate and refresh token use on success.
  Future<bool> authenticate({String? localizedReason}) {
    final existing = _inFlightPrompt;
    if (existing != null) return existing;
    late final Future<bool> future;
    future = _runAuthenticate(localizedReason ?? _localizedReason, () {
      if (identical(_inFlightPrompt, future)) _inFlightPrompt = null;
    });
    _inFlightPrompt = future;
    return future;
  }

  Future<bool> _runAuthenticate(String reason, void Function() clearInFlight) async {
    await Future<void>.value();
    try {
      final ok = await _ref.read(biometricAuthenticatorProvider).authenticate(localizedReason: reason);
      if (ok) {
        _locked = false;
        _covered = false;
        _unlockedOnce = true;
        clearBackgroundTimestamps();
        notifyListeners();
      }
      return ok;
    } finally {
      clearInFlight();
    }
  }

  /// [RefreshGate] consulted by [AppSessionManager] before sending a refresh
  /// token to `POST /api/app/refresh`.
  Future<bool> authorizeRefresh() async {
    final AppLockSettings settings;
    try {
      settings = await _ref.read(appLockSettingsProvider.future);
    } on Object {
      // Fail closed if app-lock settings cannot be read.
      return false;
    }
    if (!settings.enabled) return true;

    final wallNow = _ref.read(settingsClockProvider)();
    final monoNow = _ref.read(monotonicClockProvider)();
    int? bootNow;
    if (_backgroundedBootMs != null) {
      bootNow = await _ref.read(appSwitcherShieldProvider).elapsedRealtimeMs();
    }
    final timedOut = hasTimedOut(settings: settings, wallNow: wallNow, monoNow: monoNow, bootNow: bootNow);
    if (!_locked && _unlockedOnce && !timedOut) {
      return true;
    }

    if (!_locked) {
      _locked = true;
      notifyListeners();
    }
    return authenticate();
  }
}

final appLockGuardProvider = Provider<AppLockGuard>((ref) {
  final guard = AppLockGuard(ref);
  ref.onDispose(guard.dispose);
  return guard;
});
