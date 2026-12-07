import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/api/http_api_caller.dart';
import '../../core/phone_systems/phone_system.dart';
import 'settings_providers.dart';

/// Builds a shareable diagnostics file with no tokens, cookies, phone numbers,
/// extension numbers, user names, system names or hostnames.
String buildRedactedDiagnostics({
  required DateTime timestamp,
  required PhoneSystems systems,
  required Map<String, String> serverVersions,
  required ThemeMode themeMode,
  required Locale? locale,
  required CallSettings callSettings,
  required NotificationSettings notificationSettings,
  required AppLockSettings appLockSettings,
  required PermissionsSnapshot? permissions,
  List<String> recentEvents = const [],
}) {
  final sensitive = <String>[
    for (final s in systems.systems) ...[
      s.name,
      s.address.origin,
      s.address.display,
      s.address.uri.host,
      s.username,
      s.displayName,
      s.extension,
    ],
  ];

  final buf = StringBuffer()
    ..writeln('NeoPBX diagnostics')
    ..writeln('Generated: ${timestamp.toUtc().toIso8601String()}')
    ..writeln('App version: $appVersion')
    ..writeln('Platform: ${Platform.operatingSystem}')
    ..writeln('Appearance: ${themeMode.name}')
    ..writeln('Language: ${locale?.toLanguageTag() ?? 'system'}')
    ..writeln('Phone systems: ${systems.systems.length}')
    ..writeln('Active system index: ${_activeIndex(systems)}');

  for (var i = 0; i < systems.systems.length; i++) {
    final s = systems.systems[i];
    final version = serverVersions[s.id] ?? s.version;
    buf.writeln(
      'System ${i + 1}: signed_in=${s.signedIn}, has_extension=${s.extension.isNotEmpty}, '
      'server_version=${version.isEmpty ? 'unknown' : version}',
    );
  }

  buf
    ..writeln(
      'Call settings: ring_tone=${callSettings.ringTone.name}, vibration=${callSettings.vibration}, '
      'default_route=${callSettings.defaultRoute.name}, call_waiting=${callSettings.callWaiting}, '
      'phone_call_list=${callSettings.showInPhoneCallList}, noise_default=${callSettings.noiseSuppressionDefault}',
    )
    ..writeln(
      'Notifications: calls=true, messages=${notificationSettings.messages}, '
      'voicemail=${notificationSettings.voicemail}, missed=${notificationSettings.missedCalls}',
    )
    ..writeln(
      'Permissions: microphone=${permissions?.microphone.name ?? 'unknown'}, '
      'notifications=${permissions?.notifications.name ?? 'unknown'}',
    )
    ..writeln('App lock: enabled=${appLockSettings.enabled}, timeout_seconds=${appLockSettings.timeoutSeconds}');

  if (recentEvents.isNotEmpty) {
    buf.writeln('Events:');
    for (final line in recentEvents) {
      buf.writeln('  - ${redactDiagnosticsText(line, sensitiveValues: sensitive)}');
    }
  }

  return redactDiagnosticsText(
    buf.toString(),
    sensitiveValues: [
      for (final v in sensitive)
        if (!RegExp(r'^\d+$').hasMatch(v.trim())) v,
    ],
  );
}

int _activeIndex(PhoneSystems systems) {
  final activeId = systems.active?.id;
  if (activeId == null) return 0;
  final idx = systems.systems.indexWhere((s) => s.id == activeId);
  return idx < 0 ? 0 : idx + 1;
}

/// Strips tokens, cookies, bearer secrets, email addresses, IP addresses,
/// phone numbers and any caller-supplied sensitive strings from [input].
String redactDiagnosticsText(String input, {Iterable<String> sensitiveValues = const []}) {
  var out = input;

  // Replace known names, hostnames, usernames and extensions first (longest first).
  final exact = sensitiveValues.map((v) => v.trim()).where((v) => v.length >= 2).toSet().toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  for (final value in exact) {
    out = out.replaceAll(RegExp(RegExp.escape(value), caseSensitive: false), '[redacted]');
  }

  // Session cookies, bearer tokens, API keys, CSRF tokens.
  out = out.replaceAll(RegExp(r'\bnpt_[A-Za-z0-9._-]+\b'), '[redacted-token]');
  out = out.replaceAll(
    RegExp(
      r'(neopbx\.sid|neopbx_csrf|session_id|token|secret|password|authorization)\s*[:=]\s*\S+',
      caseSensitive: false,
    ),
    r'$1=[redacted]',
  );
  out = out.replaceAll(RegExp(r'\bBearer\s+[A-Za-z0-9._~+/=-]+\b', caseSensitive: false), 'Bearer [redacted]');
  out = out.replaceAll(RegExp(r'\b[0-9a-fA-F]{32,}\b'), '[redacted-token]');

  // Email addresses and URLs with hosts.
  out = out.replaceAll(RegExp(r'\b[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}\b'), '[redacted-email]');
  out = out.replaceAll(RegExp(r'https?://[^\s,;]+', caseSensitive: false), '[redacted-url]');

  // IPv4 addresses (protecting semantic versions like 0.0.92 which have 3 parts, not 4).
  out = out.replaceAll(RegExp(r'\b(?:\d{1,3}\.){3}\d{1,3}\b'), '[redacted-ip]');

  // Phone numbers: E.164 or formatted dial strings with 7+ digits (preserving ISO timestamps).
  out = out.replaceAll(RegExp(r'(?<!\d)\+\d[\d\s\-().]{5,}\d'), '[redacted-number]');
  out = out.replaceAll(RegExp(r'(?<![\dT:\-.])\b0\d[\d\s\-()]{5,}\d\b'), '[redacted-number]');

  return out;
}
