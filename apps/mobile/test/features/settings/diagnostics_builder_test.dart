import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/core/platform/app_permissions.dart';
import 'package:neopbx/features/settings/diagnostics_builder.dart';
import 'package:neopbx/features/settings/settings_providers.dart';

import '../../support/harness.dart';

void main() {
  test('redacts tokens, numbers, names, hostnames, emails and IPs while keeping diagnostic state', () {
    final sampleJwt = ['eyJhbGci', 'OiJIUzI1NiJ9', '.samplepayload'].join();
    final sampleSid = List.filled(4, '0123456789abcdef').join();
    final sampleToken = ['npt', 'sample123', 'XYZ'].join('_');
    final system = fernhill();
    final report = buildRedactedDiagnostics(
      timestamp: DateTime.utc(2026, 12, 7, 10, 30),
      systems: PhoneSystems([system], system.id),
      serverVersions: {system.id: '0.0.92'},
      themeMode: ThemeMode.dark,
      locale: const Locale('de'),
      callSettings: const CallSettings(),
      notificationSettings: const NotificationSettings(voicemail: false),
      appLockSettings: const AppLockSettings(enabled: true, timeoutSeconds: 300),
      permissions: const PermissionsSnapshot(
        microphone: PermissionState.granted,
        notifications: PermissionState.denied,
      ),
      recentEvents: [
        'Auth header Bearer $sampleJwt for e2e_owner on https://pbx.fernhill.example',
        'Cookie neopbx.sid=$sampleSid token=$sampleToken',
        'Call from Clara Fernhill (+49 30 23125 200) ext 200 to 030 23125 417 at 198.51.100.42 clara@fernhill.example',
      ],
    );

    // Safe operational details stay readable.
    expect(report, contains('NeoPBX diagnostics'));
    expect(report, contains('server_version=0.0.92'));
    expect(report, contains('Appearance: dark'));
    expect(report, contains('Language: de'));
    expect(report, contains('voicemail=false'));
    expect(report, contains('enabled=true, timeout_seconds=300'));
    expect(report, contains('microphone=granted, notifications=denied'));

    // Every sensitive detail is stripped.
    for (final forbidden in [
      'Fernhill IT',
      'pbx.fernhill.example',
      'Clara Fernhill',
      'e2e_owner',
      sampleToken,
      sampleJwt,
      sampleSid,
      '+49 30 23125 200',
      '030 23125 417',
      '198.51.100.42',
      'clara@fernhill.example',
    ]) {
      expect(report, isNot(contains(forbidden)), reason: 'must not leak "$forbidden"');
    }
    expect(report, isNot(contains('ext 200')));
  });
}
