import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'desktop_permissions.dart';
import 'desktop_platform.dart';

/// State of a system permission the app checks before using audio or alerts.
enum PermissionState {
  /// The system has not asked the person yet.
  notDetermined,

  /// Allowed by the system.
  granted,

  /// Denied or blocked; the person enables it in phone settings.
  denied,
}

/// Checks and asks for microphone, notification and Bluetooth permissions and
/// opens the phone's settings for NeoPBX.
abstract interface class AppPermissions {
  Future<PermissionState> microphoneStatus();
  Future<PermissionState> requestMicrophone();
  Future<PermissionState> notificationsStatus();
  Future<PermissionState> requestNotifications();
  Future<PermissionState> bluetoothStatus();
  Future<PermissionState> requestBluetooth();
  Future<bool> openAppSettings();

  /// Whether Do Not Disturb keeps a call from ringing now (Android; false
  /// where the system's call screen follows the person's Focus itself).
  Future<bool> callsHeldByDoNotDisturb();

  /// Opens the phone's Do Not Disturb settings.
  Future<bool> openDoNotDisturbSettings();
}

/// [AppPermissions] over the platform channel `org.neopbx.app/permissions`.
class PlatformAppPermissions implements AppPermissions {
  const PlatformAppPermissions([MethodChannel? channel]) : _channel = channel ?? defaultChannel;

  static const defaultChannel = MethodChannel('org.neopbx.app/permissions');
  final MethodChannel _channel;

  @override
  Future<PermissionState> microphoneStatus() => _invokeState('microphoneStatus');

  @override
  Future<PermissionState> requestMicrophone() => _invokeState('requestMicrophone');

  @override
  Future<PermissionState> notificationsStatus() => _invokeState('notificationsStatus');

  @override
  Future<PermissionState> requestNotifications() => _invokeState('requestNotifications');

  @override
  Future<PermissionState> bluetoothStatus() => _invokeState('bluetoothStatus');

  @override
  Future<PermissionState> requestBluetooth() => _invokeState('requestBluetooth');

  @override
  Future<bool> openAppSettings() async {
    try {
      final opened = await _channel.invokeMethod<bool>('openAppSettings');
      return opened ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> callsHeldByDoNotDisturb() => _invokeBool('callsHeldByDoNotDisturb');

  @override
  Future<bool> openDoNotDisturbSettings() => _invokeBool('openDoNotDisturbSettings');

  Future<bool> _invokeBool(String method) async {
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  Future<PermissionState> _invokeState(String method) async {
    try {
      final raw = await _channel.invokeMethod<String>(method);
      return _parseState(raw);
    } on MissingPluginException {
      return PermissionState.notDetermined;
    } on PlatformException {
      return PermissionState.notDetermined;
    }
  }

  static PermissionState _parseState(String? raw) => switch (raw) {
    'granted' => PermissionState.granted,
    'denied' => PermissionState.denied,
    _ => PermissionState.notDetermined,
  };
}

/// In-memory [AppPermissions] fake for tests.
class FakeAppPermissions implements AppPermissions {
  FakeAppPermissions({
    this.microphone = PermissionState.granted,
    this.notifications = PermissionState.granted,
    this.bluetooth = PermissionState.granted,
    this.requestMicrophoneResult = PermissionState.granted,
    this.requestNotificationsResult = PermissionState.granted,
    this.requestBluetoothResult = PermissionState.granted,
  });

  PermissionState microphone;
  PermissionState notifications;
  PermissionState bluetooth;
  PermissionState requestMicrophoneResult;
  PermissionState requestNotificationsResult;
  PermissionState requestBluetoothResult;
  int openedSettingsCount = 0;
  bool doNotDisturbHoldsCalls = false;
  int openedDoNotDisturbCount = 0;
  int requestedMicrophoneCount = 0;
  int requestedNotificationsCount = 0;
  int requestedBluetoothCount = 0;

  @override
  Future<PermissionState> microphoneStatus() async => microphone;

  @override
  Future<PermissionState> requestMicrophone() async {
    requestedMicrophoneCount++;
    microphone = requestMicrophoneResult;
    return microphone;
  }

  @override
  Future<PermissionState> notificationsStatus() async => notifications;

  @override
  Future<PermissionState> requestNotifications() async {
    requestedNotificationsCount++;
    notifications = requestNotificationsResult;
    return notifications;
  }

  @override
  Future<PermissionState> bluetoothStatus() async => bluetooth;

  @override
  Future<PermissionState> requestBluetooth() async {
    requestedBluetoothCount++;
    bluetooth = requestBluetoothResult;
    return bluetooth;
  }

  @override
  Future<bool> openAppSettings() async {
    openedSettingsCount++;
    return true;
  }

  @override
  Future<bool> callsHeldByDoNotDisturb() async => doNotDisturbHoldsCalls;

  @override
  Future<bool> openDoNotDisturbSettings() async {
    openedDoNotDisturbCount++;
    return true;
  }
}

final appPermissionsProvider = Provider<AppPermissions>(
  (ref) => isDesktopPlatform ? DesktopAppPermissions() : const PlatformAppPermissions(),
);
