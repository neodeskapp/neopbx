import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';

/// Why a native passkey assertion did not complete with a credential.
enum PasskeyFailure {
  /// The device has no passkey matching the server's relying party.
  noCredential,

  /// Passkeys are unavailable on this OS version or build configuration.
  unsupported,

  /// The platform passkey sheet failed for another reason.
  failed,
}

/// Thrown by [PasskeySignIn.getAssertion] when the platform fails (not when
/// the person cancels, which returns null).
class PasskeyException implements Exception {
  const PasskeyException(this.failure);

  final PasskeyFailure failure;

  @override
  String toString() => 'PasskeyException($failure)';
}

final _dnsLabel = RegExp(r'^[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?$');
final _base64UrlText = RegExp(r'^[A-Za-z0-9_-]+$');

bool _isValidWebAuthnDnsHost(String host) {
  if (host.isEmpty || host.length > 253) return false;
  if (host == 'localhost' || host.endsWith('.localhost')) return false;
  if (host.startsWith('[') || host.contains(':')) return false;
  if (InternetAddress.tryParse(host) != null) return false;
  if (!host.contains('.') || host.startsWith('.') || host.endsWith('.')) return false;
  final labels = host.split('.');
  if (labels.length < 2) return false;
  for (final label in labels) {
    if (!_dnsLabel.hasMatch(label)) return false;
  }
  // Final TLD label must not be all digits.
  if (RegExp(r'^\d+$').hasMatch(labels.last)) return false;
  return true;
}

bool _isValidChallenge(String challenge) =>
    challenge.length >= 4 && challenge.length <= 256 && challenge.length % 4 != 1 && _base64UrlText.hasMatch(challenge);

/// Extracts and validates the W3C `PublicKeyCredentialRequestOptions` map from
/// the server's `PasskeyOptions.options` payload (which wraps
/// `{"publicKey": {...}}`).
///
/// Enforces that `rpId` equals the user-chosen server host ([expectedHost]) so
/// a hostile server cannot relay a challenge for another NeoPBX relying party,
/// rejects non-DNS hosts unless [allowPlainHttp] is enabled for local tests,
/// and returns a sanitized options map containing only known WebAuthn fields.
Map<String, Object?>? extractPublicKeyRequestOptions(
  Map<String, Object?> serverOptions, {
  required String expectedHost,
  bool allowPlainHttp = false,
}) {
  final host = expectedHost.trim().toLowerCase();
  if (host.isEmpty) return null;
  if (!allowPlainHttp && !_isValidWebAuthnDnsHost(host)) {
    return null;
  }
  final inner = serverOptions['publicKey'];
  final map = inner is Map<String, Object?> ? inner : serverOptions;
  final rawRpId = map['rpId'];
  final rawChallenge = map['challenge'];
  if (rawRpId is! String || rawChallenge is! String) return null;
  final rpId = rawRpId.trim().toLowerCase();
  final challenge = rawChallenge.trim();
  if (rpId.isEmpty || rpId != host) return null;
  if (!_isValidChallenge(challenge)) return null;

  final sanitized = <String, Object?>{'rpId': rpId, 'challenge': challenge};
  final timeout = map['timeout'];
  if (timeout is int && timeout > 0 && timeout <= 600000) {
    sanitized['timeout'] = timeout;
  }
  final uv = map['userVerification'];
  if (uv == 'required' || uv == 'preferred' || uv == 'discouraged') {
    sanitized['userVerification'] = uv;
  }
  final allowList = map['allowCredentials'];
  if (allowList is List) {
    final sanitizedAllow = <Map<String, Object?>>[];
    for (final item in allowList) {
      if (item is Map<String, Object?>) {
        final id = item['id'];
        final type = item['type'] ?? 'public-key';
        if (id is String && _isValidChallenge(id.trim()) && type == 'public-key') {
          final entry = <String, Object?>{'type': 'public-key', 'id': id.trim()};
          final transports = item['transports'];
          if (transports is List) {
            final cleanTransports = transports.whereType<String>().toList();
            if (cleanTransports.isNotEmpty) entry['transports'] = cleanTransports;
          }
          sanitizedAllow.add(entry);
        }
      }
    }
    if (sanitizedAllow.isNotEmpty) {
      sanitized['allowCredentials'] = sanitizedAllow;
    }
  }
  return sanitized;
}

/// Asserts a passkey through the platform's own API (iOS
/// `AuthenticationServices`, Android Credential Manager).
abstract interface class PasskeySignIn {
  /// Prompts the person to sign in with a passkey matching [requestOptions]
  /// (the unwrapped `PublicKeyCredentialRequestOptions` JSON map).
  ///
  /// Returns the W3C WebAuthn assertion JSON map to pass as `credential` to
  /// `POST /api/app/sign-in/passkey`, or null when the person cancelled.
  /// Throws [PasskeyException] when no credential exists or the platform fails.
  Future<Map<String, Object?>?> getAssertion(Map<String, Object?> requestOptions);
}

/// [PasskeySignIn] over the app's platform channel `org.neopbx.app/passkey`.
class PlatformPasskeySignIn implements PasskeySignIn {
  const PlatformPasskeySignIn();

  static const channel = MethodChannel('org.neopbx.app/passkey');

  @override
  Future<Map<String, Object?>?> getAssertion(Map<String, Object?> requestOptions) async {
    try {
      final raw = await channel.invokeMethod<String>('getAssertion', {'requestJson': jsonEncode(requestOptions)});
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) {
        throw const PasskeyException(PasskeyFailure.failed);
      }
      return decoded;
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'cancelled':
          return null;
        case 'no_credential':
          throw const PasskeyException(PasskeyFailure.noCredential);
        case 'unsupported':
          throw const PasskeyException(PasskeyFailure.unsupported);
        default:
          throw const PasskeyException(PasskeyFailure.failed);
      }
    } on FormatException {
      throw const PasskeyException(PasskeyFailure.failed);
    }
  }
}

/// Extracts and validates the W3C `PublicKeyCredentialCreationOptions` map
/// from the server's `PasskeyOptions.options` payload (`{"publicKey": {...}}`)
/// for making a passkey.
///
/// Enforces that `rp.id` equals the server host the person confirmed
/// ([expectedHost]), that the passkey is discoverable and verifies the
/// person, and keeps only known WebAuthn fields.
Map<String, Object?>? extractPublicKeyCreationOptions(
  Map<String, Object?> serverOptions, {
  required String expectedHost,
  bool allowPlainHttp = false,
}) {
  final host = expectedHost.trim().toLowerCase();
  if (host.isEmpty) return null;
  if (!allowPlainHttp && !_isValidWebAuthnDnsHost(host)) return null;
  final inner = serverOptions['publicKey'];
  final map = inner is Map<String, Object?> ? inner : serverOptions;
  final rp = map['rp'];
  final user = map['user'];
  final rawChallenge = map['challenge'];
  if (rp is! Map<String, Object?> || user is! Map<String, Object?> || rawChallenge is! String) return null;
  final rpId = rp['id'];
  if (rpId is! String || rpId.trim().toLowerCase() != host) return null;
  final challenge = rawChallenge.trim();
  if (!_isValidChallenge(challenge)) return null;
  final userId = user['id'];
  final userName = user['name'];
  final userDisplay = user['displayName'];
  if (userId is! String || !_isValidChallenge(userId) || userName is! String || userName.isEmpty) return null;
  final params = <Map<String, Object?>>[];
  final rawParams = map['pubKeyCredParams'];
  if (rawParams is List) {
    for (final p in rawParams) {
      if (p is Map<String, Object?> && p['type'] == 'public-key' && p['alg'] is int) {
        params.add({'type': 'public-key', 'alg': p['alg']});
      }
    }
  }
  if (params.isEmpty) params.add({'type': 'public-key', 'alg': -7});
  final sanitized = <String, Object?>{
    'rp': {'id': host, 'name': rp['name'] is String ? rp['name'] : 'NeoPBX'},
    'user': {'id': userId, 'name': userName, 'displayName': userDisplay is String ? userDisplay : userName},
    'challenge': challenge,
    'pubKeyCredParams': params,
    'authenticatorSelection': {'residentKey': 'required', 'requireResidentKey': true, 'userVerification': 'required'},
  };
  final timeout = map['timeout'];
  if (timeout is int && timeout > 0 && timeout <= 600000) sanitized['timeout'] = timeout;
  final exclude = map['excludeCredentials'];
  if (exclude is List) {
    final list = <Map<String, Object?>>[];
    for (final item in exclude) {
      if (item is Map<String, Object?> && item['id'] is String && _isValidChallenge((item['id']! as String).trim())) {
        list.add({'type': 'public-key', 'id': (item['id']! as String).trim()});
      }
    }
    if (list.isNotEmpty) sanitized['excludeCredentials'] = list;
  }
  return sanitized;
}

/// Makes a passkey through the platform's own API (iOS
/// `AuthenticationServices`, Android Credential Manager).
abstract interface class PasskeyCreator {
  /// Asks the person to make a passkey for [creationOptions] (the unwrapped
  /// `PublicKeyCredentialCreationOptions` JSON map).
  ///
  /// Returns the W3C WebAuthn registration JSON map to send as `credential`,
  /// or null when the person cancelled. Throws [PasskeyException] when the
  /// platform cannot make one.
  Future<Map<String, Object?>?> createCredential(Map<String, Object?> creationOptions);
}

/// [PasskeyCreator] over the app's platform channel `org.neopbx.app/passkey`.
class PlatformPasskeyCreator implements PasskeyCreator {
  const PlatformPasskeyCreator();

  @override
  Future<Map<String, Object?>?> createCredential(Map<String, Object?> creationOptions) async {
    try {
      final raw = await PlatformPasskeySignIn.channel.invokeMethod<String>('createCredential', {
        'requestJson': jsonEncode(creationOptions),
      });
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, Object?>) throw const PasskeyException(PasskeyFailure.failed);
      return decoded;
    } on PlatformException catch (e) {
      switch (e.code) {
        case 'cancelled':
          return null;
        case 'unsupported':
          throw const PasskeyException(PasskeyFailure.unsupported);
        default:
          throw const PasskeyException(PasskeyFailure.failed);
      }
    } on MissingPluginException {
      throw const PasskeyException(PasskeyFailure.unsupported);
    } on FormatException {
      throw const PasskeyException(PasskeyFailure.failed);
    }
  }
}
