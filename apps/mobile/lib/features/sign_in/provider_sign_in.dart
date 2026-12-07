import 'dart:math';

import '../../core/api/api_caller.dart';
import '../../core/phone_systems/connection.dart';
import '../../core/platform/browser_sign_in.dart';

/// How a sign-in through an identity provider ended.
enum ProviderOutcome {
  /// The app holds a session now.
  signedIn,

  /// The person closed the browser.
  cancelled,

  /// The server cannot sign an app in through a provider yet.
  unsupported,

  /// The provider or the server refused, or the answer did not fit.
  failed,
}

/// Signs the app in through an identity provider in the system browser.
///
/// The server's provider sign-in (docs/identity.md) ends in a browser
/// session cookie, which the app cannot read. So the app asks for one more
/// step the server adds for apps (issue "Sign-in through an identity
/// provider from the phone app"):
///
/// 1. `GET /api/auth/oidc/{id}/start?app_redirect_uri=org.neopbx.app:/sign-in`
///    `&app_state=<random>&app_code_challenge=<S256 of a verifier>`
///    `&app_code_challenge_method=S256` opens in the system browser, which
///    runs the provider's sign-in as usual.
/// 2. Instead of a session the callback sends the browser to
///    `org.neopbx.app:/sign-in?app_state=...&code=<one-time code>` (or
///    `&error=<code>`); the code lives 60 seconds and works once.
/// 3. The app sends `POST /api/auth/app/exchange` with `code` and
///    `code_verifier` on its own connection and gets the session cookie.
///
/// A server says it can do this with `app_sign_in: true` in
/// `GET /api/auth/sign-in-options`; without it the app says so and offers
/// the password.
class ProviderSignIn {
  ProviderSignIn(this.browser, {Random? random}) : _random = random ?? Random.secure();

  final BrowserSignIn browser;
  final Random _random;

  /// Whether the server signs apps in through providers.
  static Future<bool> supported(ServerConnection connection) async {
    final data = await connection.caller.json('GET', '/api/auth/sign-in-options');
    return data is Map<String, Object?> && data['app_sign_in'] == true;
  }

  Future<(ProviderOutcome, String?)> run(ServerConnection connection, String providerId) async {
    if (!await supported(connection)) return (ProviderOutcome.unsupported, null);
    final pkce = Pkce.random(_random);
    final state = Pkce.random(_random).verifier;
    final start = connection.address.resolve('/api/auth/oidc/${Uri.encodeComponent(providerId)}/start', {
      'app_redirect_uri': appRedirectUri,
      'app_state': state,
      'app_code_challenge': pkce.challenge,
      'app_code_challenge_method': 'S256',
    });
    final back = await browser.authenticate(start);
    if (back == null) return (ProviderOutcome.cancelled, null);
    final query = back.queryParameters;
    if (back.scheme != appRedirectScheme ||
        back.host.isNotEmpty ||
        back.path != '/sign-in' ||
        query['app_state'] != state) {
      return (ProviderOutcome.failed, null);
    }
    if (query['error'] != null) return (ProviderOutcome.failed, query['error']);
    final code = query['code'];
    if (code == null || code.isEmpty) return (ProviderOutcome.failed, null);
    try {
      await connection.caller.json(
        'POST',
        '/api/auth/app/exchange',
        body: {'code': code, 'code_verifier': pkce.verifier},
      );
    } on ApiException catch (e) {
      return (ProviderOutcome.failed, e.code);
    }
    return connection.cookies.hasSession ? (ProviderOutcome.signedIn, null) : (ProviderOutcome.failed, null);
  }
}
