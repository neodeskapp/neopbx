import 'dart:io';

import 'package:flutter/foundation.dart';

import 'app_permissions.dart';

/// Runs a program and returns its exit code and standard output.
typedef ProcessRunner = Future<({int exitCode, String stdout})> Function(String executable, List<String> arguments);

Future<({int exitCode, String stdout})> _runProcess(String executable, List<String> arguments) async {
  final result = await Process.run(executable, arguments);
  return (exitCode: result.exitCode, stdout: '${result.stdout}');
}

/// [AppPermissions] on a computer.
///
/// - macOS asks for the microphone itself and keeps the answer: the runner's
///   `org.neopbx.app/permissions` channel (`AppDelegate.swift`) reads and asks
///   for it, as on iOS.
/// - Windows asks no app; the person turns the microphone off for desktop
///   apps in Settings, Privacy, Microphone. The app reads that switch from
///   the registry and opens that page.
/// - Linux has no such permission.
///
/// Notifications and Bluetooth need no permission on Windows and Linux.
class DesktopAppPermissions implements AppPermissions {
  DesktopAppPermissions({TargetPlatform? platform, AppPermissions? macOS, ProcessRunner? run})
    : _platform = platform ?? defaultTargetPlatform,
      _macOS = macOS ?? const PlatformAppPermissions(),
      _run = run ?? _runProcess;

  final TargetPlatform _platform;
  final AppPermissions _macOS;
  final ProcessRunner _run;

  static const _consentStore =
      r'HKCU\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\microphone';

  bool get _isMac => _platform == TargetPlatform.macOS;
  bool get _isWindows => _platform == TargetPlatform.windows;

  /// Whether a `reg query` answer says `Value REG_SZ Deny`.
  static bool saysDeny(String regOutput) =>
      RegExp(r'^\s*Value\s+REG_SZ\s+Deny\s*$', multiLine: true, caseSensitive: false).hasMatch(regOutput);

  Future<bool> _windowsDenied(String key) async {
    try {
      final r = await _run('reg', ['query', key, '/v', 'Value']);
      return r.exitCode == 0 && saysDeny(r.stdout);
    } on Object {
      return false;
    }
  }

  @override
  Future<PermissionState> microphoneStatus() async {
    if (_isMac) return _macOS.microphoneStatus();
    if (_isWindows) {
      // Off for the whole computer, or off for desktop apps.
      if (await _windowsDenied(_consentStore) || await _windowsDenied('$_consentStore\\NonPackaged')) {
        return PermissionState.denied;
      }
    }
    return PermissionState.granted;
  }

  @override
  Future<PermissionState> requestMicrophone() async {
    if (_isMac) return _macOS.requestMicrophone();
    return microphoneStatus();
  }

  @override
  Future<PermissionState> notificationsStatus() async =>
      _isMac ? _macOS.notificationsStatus() : PermissionState.granted;

  @override
  Future<PermissionState> requestNotifications() async =>
      _isMac ? _macOS.requestNotifications() : PermissionState.granted;

  @override
  Future<PermissionState> bluetoothStatus() async => PermissionState.granted;

  @override
  Future<PermissionState> requestBluetooth() async => PermissionState.granted;

  @override
  Future<bool> openAppSettings() async {
    if (_isMac) return _macOS.openAppSettings();
    if (_isWindows) {
      try {
        await _run('explorer.exe', ['ms-settings:privacy-microphone']);
        return true;
      } on Object {
        return false;
      }
    }
    return false;
  }

  @override
  Future<bool> callsHeldByDoNotDisturb() async => false;

  @override
  Future<bool> openDoNotDisturbSettings() async => false;
}
