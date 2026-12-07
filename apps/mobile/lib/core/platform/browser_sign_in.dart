import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';

/// The scheme the server sends the system browser back to after an
/// identity provider's sign-in: `org.neopbx.app:/sign-in?code=...`.
const appRedirectScheme = 'org.neopbx.app';

/// The address the server sends the browser back to.
const appRedirectUri = '$appRedirectScheme:/sign-in';

/// Opens a sign-in page in the system browser (ASWebAuthenticationSession on
/// iOS, the default browser on Android) and waits until the page sends the
/// browser to [appRedirectScheme].
abstract interface class BrowserSignIn {
  /// The address the browser was sent back to, or null when the person
  /// closed the page.
  Future<Uri?> authenticate(Uri start);
}

/// [BrowserSignIn] through the app's platform channel
/// `org.neopbx.app/browser_sign_in` (ios/Runner/BrowserSignIn.swift,
/// android/.../BrowserSignIn.kt).
class PlatformBrowserSignIn implements BrowserSignIn {
  const PlatformBrowserSignIn();

  static const channel = MethodChannel('org.neopbx.app/browser_sign_in');

  @override
  Future<Uri?> authenticate(Uri start) async {
    final result = await channel.invokeMethod<String>('authenticate', {
      'url': start.toString(),
      'callbackScheme': appRedirectScheme,
    });
    return result == null ? null : Uri.tryParse(result);
  }
}

/// A PKCE pair (RFC 7636, S256): the app keeps [verifier] and sends
/// [challenge], so only the app that started a sign-in can finish it.
class Pkce {
  Pkce(this.verifier) : challenge = challengeOf(verifier);

  /// A new pair with 32 random bytes.
  factory Pkce.random([Random? random]) {
    final r = random ?? Random.secure();
    return Pkce(_base64Url(List<int>.generate(32, (_) => r.nextInt(256))));
  }

  final String verifier;
  final String challenge;

  static String challengeOf(String verifier) => _base64Url(sha256.convert(ascii.encode(verifier)).bytes);

  static String _base64Url(List<int> bytes) => base64Url.encode(bytes).replaceAll('=', '');
}
