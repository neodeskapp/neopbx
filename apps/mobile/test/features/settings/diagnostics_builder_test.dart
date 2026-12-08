import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/core/platform/app_permissions.dart';
import 'package:neopbx/features/settings/diagnostics_builder.dart';
import 'package:neopbx/features/settings/settings_providers.dart';

import '../../support/harness.dart';

void main() {
  test('redacts tokens, URIs, numbers, names, hostnames, emails and IPs while keeping diagnostic state', () {
    final sampleJwt = ['eyJhbGci', 'OiJIUzI1NiJ9', '.samplepayload'].join();
    final rawJwt = ['eyJhbGci', 'OiJFUzI1NiJ9', '.oidcpayload.sig'].join();
    final sampleSid = List.filled(4, '0123456789abcdef').join();
    final sampleToken = ['npt', 'sample123', 'XYZ'].join('_');
    final standaloneToken = ['npt', 'standalone987', 'ABC'].join('_');
    final sampleAccessToken = ['npa', 'accessSecret123', 'XYZ'].join('_');
    final sampleRefreshToken = ['npr', 'refreshSecret987', 'ABC'].join('_');
    final enrolSecret = 'enrolSecretValue_987654321';
    final oauthCode = 'oauthCodeValue_987654321';
    final system = fernhill();
    final shortUserSystem = PhoneSystem(
      id: 'short',
      address: ServerAddress.parse('pbx.branch.example').$1!,
      name: 'Branch',
      username: 'it',
      displayName: 'Jonas Weber',
      extension: '31',
      signedIn: true,
    );
    final report = buildRedactedDiagnostics(
      timestamp: DateTime.utc(2026, 12, 7, 10, 30),
      systems: PhoneSystems([system, shortUserSystem], system.id),
      serverVersions: {system.id: '0.0.92', shortUserSystem.id: '0.0.92+pbx.branch.example'},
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
        'Auth header Bearer $sampleJwt, Bearer opaqueSecret123 and raw $rawJwt for e2e_owner on https://pbx.fernhill.example',
        'Standalone key $standaloneToken and Cookie: neopbx.sid=$sampleSid; neopbx.csrf=shortcsrf',
        'token=$sampleToken wss://sip.relay.example/ws/sip turn:turn.relay.example:3478 sips:200@sip.relay.example',
        'Call from Clara Fernhill (+49 30 23125 200) ext 200 to 030 23125 417 and 030/23125 999 at 198.51.100.42 and [2001:db8::42]:5061 clara@fernhill.example',
        'DPoP $sampleAccessToken refresh=$sampleRefreshToken standalone $sampleRefreshToken neopbx://enrol#v=1&secret=$enrolSecret org.neopbx.app:/sign-in#code=$oauthCode',
        '2026-12-07T10:29:55.120Z call_state call=c1 direction=outgoing state=answered sip=200',
        '2026-12-07T10:29:56.000Z rtp_stats call=c1 codec=opus rtt_ms=31 jitter_ms=4 loss_percent=0.0 packets_received=200 bytes_received=32000 relayed=false',
        '2026-12-07T10:29:57.000Z route_request_failed code=3',
      ],
    );

    // Safe operational details stay readable and uncorrupted by short 2-char usernames ("it") or extensions ("200", "31").
    expect(report, isNot(contains(r'$1')));
    expect(report, isNot(contains('opaqueSecret123')));
    expect(report, contains('token=[redacted]'));
    expect(report, contains('Bearer [redacted-token], Bearer [redacted]'));
    expect(report, contains('2026-12-07T10:29:55.120Z call_state call=c1 direction=outgoing state=answered sip=200'));
    expect(report, contains('rtt_ms=31 jitter_ms=4'));
    expect(report, contains('packets_received=200'));
    expect(report, contains('route_request_failed code=3'));
    expect(report, contains('NeoPBX diagnostics'));
    expect(report, contains('Generated: 2026-12-07T10:30:00.000Z'));
    expect(report, contains('Active system index: 1'));
    expect(report, contains('Notifications: calls=true'));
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
      'pbx.branch.example',
      'sip.relay.example',
      'turn.relay.example',
      'Clara Fernhill',
      'Jonas Weber',
      'e2e_owner',
      sampleToken,
      standaloneToken,
      sampleAccessToken,
      sampleRefreshToken,
      enrolSecret,
      oauthCode,
      sampleJwt,
      rawJwt,
      sampleSid,
      'shortcsrf',
      '+49 30 23125 200',
      '030 23125 417',
      '030/23125 999',
      '198.51.100.42',
      '2001:db8::42',
      'clara@fernhill.example',
    ]) {
      expect(report, isNot(contains(forbidden)), reason: 'must not leak "$forbidden"');
    }
    expect(report, isNot(contains('ext 200')));
  });
}
