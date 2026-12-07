import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../core/api/server_address.dart';
import 'provider_sign_in.dart';

/// Parsed one-time app enrolment link (`neopbx://enrol#v=1&server=...&secret=...`).
///
/// The [secret] is single-use and never exposed by [toString].
@immutable
class EnrolmentLink {
  const EnrolmentLink({required this.server, required this.secret, this.account});

  /// The confirmed NeoPBX server origin the app will redeem [secret] against.
  final ServerAddress server;

  /// One-time enrolment secret (sent only after the person confirms).
  final String secret;

  /// Optional account label if a server includes it in the enrolment link or file.
  final String? account;

  @override
  String toString() => 'EnrolmentLink(server: ${server.display})';
}

/// Why an enrolment link or setup file was rejected before any network call.
enum EnrolmentParseProblem { invalidFormat, unsupportedVersion, plainHttp }

/// Strictly parses a `neopbx://enrol#v=1&server=...&secret=...` URI.
///
/// Rejects non-`neopbx` schemes, non-`enrol` hosts, query parameters, duplicate
/// fragment keys, versions other than `1`, missing/short/whitespace secrets,
/// and plain HTTP servers unless [allowPlainHttp] is true.
(EnrolmentLink?, EnrolmentParseProblem?) parseEnrolmentUri(String raw, {bool allowPlainHttp = false}) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.length > 4096) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final uri = Uri.tryParse(trimmed);
  if (uri == null ||
      uri.scheme.toLowerCase() != 'neopbx' ||
      uri.host.toLowerCase() != 'enrol' ||
      uri.hasPort ||
      uri.userInfo.isNotEmpty ||
      (uri.path.isNotEmpty && uri.path != '/') ||
      uri.hasQuery ||
      uri.fragment.isEmpty) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }

  final params = ProviderSignIn.parseFragmentStrict(uri.fragment);
  if (params == null) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final version = params['v'];
  if (version != '1') {
    return (null, EnrolmentParseProblem.unsupportedVersion);
  }

  final rawServer = params['server'];
  if (rawServer == null || rawServer.trim().isEmpty) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final (server, srvProblem) = _parseEnrolmentServer(rawServer, allowPlainHttp: allowPlainHttp);
  if (server == null) {
    return (null, srvProblem);
  }

  final secret = params['secret'];
  if (secret == null || !_validSecret(secret)) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }

  final account = _cleanAccount(params['account']);

  return (EnrolmentLink(server: server, secret: secret, account: account), null);
}

/// Parses the contents of a `.enrolment` setup file.
///
/// Supports the web console's plain-text format (`neopbx://enrol#...\n`) as
/// well as a JSON object holding `{"link": "neopbx://enrol#..."}` or
/// `{"v": 1, "server": "...", "secret": "..."}`.
(EnrolmentLink?, EnrolmentParseProblem?) parseEnrolmentFile(String content, {bool allowPlainHttp = false}) {
  final trimmed = content.trim();
  if (trimmed.isEmpty || trimmed.length > 8192) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  if (trimmed.startsWith('{')) {
    try {
      final decoded = jsonDecode(trimmed);
      if (decoded is! Map<String, Object?>) {
        return (null, EnrolmentParseProblem.invalidFormat);
      }
      final link = decoded['link'];
      if (link is String) {
        return parseEnrolmentUri(link, allowPlainHttp: allowPlainHttp);
      }
      final v = decoded['v'];
      if (v != 1 && v != '1') {
        return (null, EnrolmentParseProblem.unsupportedVersion);
      }
      final rawServer = decoded['server'];
      final secret = decoded['secret'];
      if (rawServer is! String || secret is! String || !_validSecret(secret)) {
        return (null, EnrolmentParseProblem.invalidFormat);
      }
      final (server, srvProblem) = _parseEnrolmentServer(rawServer, allowPlainHttp: allowPlainHttp);
      if (server == null) {
        return (null, srvProblem);
      }
      final rawAccount = decoded['account'];
      final account = rawAccount is String ? _cleanAccount(rawAccount) : null;
      return (EnrolmentLink(server: server, secret: secret, account: account), null);
    } on FormatException {
      return (null, EnrolmentParseProblem.invalidFormat);
    }
  }

  for (final line in LineSplitter.split(trimmed)) {
    final candidate = line.trim();
    if (candidate.isEmpty || candidate.startsWith('#')) continue;
    return parseEnrolmentUri(candidate, allowPlainHttp: allowPlainHttp);
  }
  return (null, EnrolmentParseProblem.invalidFormat);
}

(ServerAddress?, EnrolmentParseProblem?) _parseEnrolmentServer(String rawServer, {required bool allowPlainHttp}) {
  final text = rawServer.trim();
  if (text.isEmpty || text.contains('\\') || text.contains('#')) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final lower = text.toLowerCase();
  if (!lower.startsWith('https://') && !lower.startsWith('http://')) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final uri = Uri.tryParse(text);
  if (uri == null ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      text.contains('?') ||
      (uri.path.isNotEmpty && uri.path != '/')) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final host = uri.host.toLowerCase();
  final bareHost = host.startsWith('[') && host.endsWith(']') ? host.substring(1, host.length - 1) : host;
  final isLoopbackName = bareHost == 'localhost' || bareHost.endsWith('.localhost');
  final ip = InternetAddress.tryParse(bareHost);
  if (_isForbiddenEnrolmentIp(ip)) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final isLoopback = isLoopbackName || (ip != null && ip.isLoopback);
  if (uri.scheme == 'http') {
    if (!allowPlainHttp || !isLoopback) {
      return (null, EnrolmentParseProblem.plainHttp);
    }
  }
  if (isLoopback && !allowPlainHttp) {
    return (null, EnrolmentParseProblem.invalidFormat);
  }
  final (server, addrProblem) = ServerAddress.parse(text, allowPlainHttp: allowPlainHttp);
  if (server == null) {
    return (
      null,
      addrProblem == AddressProblem.plainHttp ? EnrolmentParseProblem.plainHttp : EnrolmentParseProblem.invalidFormat,
    );
  }
  return (server, null);
}

bool _isForbiddenEnrolmentIp(InternetAddress? ip) {
  if (ip == null) return false;
  if (ip.isLinkLocal || ip.isMulticast) return true;
  final raw = ip.rawAddress;
  var allZero = true;
  for (final b in raw) {
    if (b != 0) {
      allZero = false;
      break;
    }
  }
  if (allZero) return true; // 0.0.0.0 or ::
  if (raw.length == 4) {
    // 0.0.0.0/8, 169.254.0.0/16 (link-local / cloud metadata), 224.0.0.0/4, 255.255.255.255
    if (raw[0] == 0) return true;
    if (raw[0] == 169 && raw[1] == 254) return true;
    if (raw[0] >= 224) return true;
  }
  return false;
}

String? _cleanAccount(String? raw) {
  if (raw == null) return null;
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.length > 160) return null;
  for (final code in trimmed.codeUnits) {
    if (code < 0x20 || code == 0x7f) return null;
  }
  return trimmed;
}

bool _validSecret(String secret) {
  if (secret.length < 16 || secret.length > 512) return false;
  for (final code in secret.codeUnits) {
    if (code <= 0x20 || code == 0x7f) return false;
  }
  return true;
}
