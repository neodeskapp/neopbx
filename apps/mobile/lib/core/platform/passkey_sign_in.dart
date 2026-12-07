import 'dart:convert';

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

/// Extracts the W3C `PublicKeyCredentialRequestOptions` map from the server's
/// `PasskeyOptions.options` payload (which wraps `{"publicKey": {...}}`), and
/// checks that `rpId` and `challenge` are non-empty strings.
Map<String, Object?>? extractPublicKeyRequestOptions(Map<String, Object?> serverOptions) {
  final inner = serverOptions['publicKey'];
  final map = inner is Map<String, Object?> ? inner : serverOptions;
  final rpId = map['rpId'];
  final challenge = map['challenge'];
  if (rpId is! String || rpId.trim().isEmpty) return null;
  if (challenge is! String || challenge.trim().isEmpty) return null;
  return map;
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
