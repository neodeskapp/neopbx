import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Prompts the person's fingerprint, face or device unlock via `local_auth`.
abstract interface class BiometricAuthenticator {
  Future<bool> isSupported();
  Future<bool> authenticate({required String localizedReason});
}

/// Real [BiometricAuthenticator] backed by `local_auth`.
class PlatformBiometricAuthenticator implements BiometricAuthenticator {
  PlatformBiometricAuthenticator([LocalAuthentication? auth]) : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<bool> isSupported() async {
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      return supported || canCheck;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: localizedReason,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );
    } on Object {
      return false;
    }
  }
}

/// In-memory [BiometricAuthenticator] fake for tests.
class FakeBiometricAuthenticator implements BiometricAuthenticator {
  FakeBiometricAuthenticator({this.supported = true, this.nextResult = true});

  bool supported;
  bool nextResult;
  final List<String> reasons = [];

  @override
  Future<bool> isSupported() async => supported;

  @override
  Future<bool> authenticate({required String localizedReason}) async {
    reasons.add(localizedReason);
    return nextResult;
  }
}

/// Controls native app-switcher privacy protection (`setRecentsScreenshotEnabled`
/// on Android 13+, `FLAG_SECURE` on Android 9-12 and when app lock is on,
/// privacy cover view in `SceneDelegate` on iOS) and reads monotonic uptime that
/// continues ticking during device sleep.
abstract interface class AppSwitcherShield {
  Future<void> setProtected(bool enabled, {bool blockScreenshots = false});

  /// Milliseconds since boot including deep sleep, immune to system clock
  /// changes (`SystemClock.elapsedRealtime` on Android, `CLOCK_MONOTONIC` on
  /// Darwin), or `null` on desktop/test platforms without the native channel.
  Future<int?> elapsedRealtimeMs();
}

/// [AppSwitcherShield] over the platform channel `org.neopbx.app/app_security`.
class PlatformAppSwitcherShield implements AppSwitcherShield {
  const PlatformAppSwitcherShield([MethodChannel? channel]) : _channel = channel ?? defaultChannel;

  static const defaultChannel = MethodChannel('org.neopbx.app/app_security');
  final MethodChannel _channel;

  @override
  Future<void> setProtected(bool enabled, {bool blockScreenshots = false}) async {
    try {
      await _channel.invokeMethod<void>('setScreenProtection', {
        'enabled': enabled,
        'blockScreenshots': blockScreenshots,
      });
    } on MissingPluginException {
      // Non-mobile platforms ignore screen protection.
    } on PlatformException {
      // Best effort; the Dart lifecycle cover still protects the screen.
    }
  }

  @override
  Future<int?> elapsedRealtimeMs() async {
    try {
      return await _channel.invokeMethod<int>('elapsedRealtimeMs');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

/// In-memory [AppSwitcherShield] fake for tests.
class FakeAppSwitcherShield implements AppSwitcherShield {
  FakeAppSwitcherShield({this.elapsedRealtime});

  bool protected = false;
  bool blockingScreenshots = false;
  int? elapsedRealtime;
  final List<bool> history = [];
  final List<({bool protected, bool blockScreenshots})> calls = [];

  @override
  Future<void> setProtected(bool enabled, {bool blockScreenshots = false}) async {
    protected = enabled;
    blockingScreenshots = blockScreenshots;
    history.add(enabled);
    calls.add((protected: enabled, blockScreenshots: blockScreenshots));
  }

  @override
  Future<int?> elapsedRealtimeMs() async => elapsedRealtime;
}

final biometricAuthenticatorProvider = Provider<BiometricAuthenticator>((ref) => PlatformBiometricAuthenticator());

final appSwitcherShieldProvider = Provider<AppSwitcherShield>((ref) => const PlatformAppSwitcherShield());
