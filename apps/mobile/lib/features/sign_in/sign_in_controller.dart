import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/api/api_caller.dart';
import '../../core/api/app_api_caller.dart';
import '../../core/api/app_session.dart';
import '../../core/api/dpop.dart';
import '../../core/api/generated/neopbx_api.g.dart';
import '../../core/api/server_address.dart';
import '../../core/phone_systems/connection.dart';
import '../../core/phone_systems/phone_system.dart';
import '../../core/platform/install_key.dart';
import '../../core/platform/passkey_sign_in.dart';
import 'provider_sign_in.dart';

/// Return URL schemes this app handles for browser-based identity provider
/// sign-in.
const supportedAppReturnUrls = <String>['org.neopbx.app:/sign-in', 'org.neopbx.app:/oauth/callback'];

/// Picks the first return URL advertised by the server that this app can
/// handle, or null when the server offers none this app supports.
String? pickSupportedReturnUrl(List<String> serverReturnUrls) {
  for (final candidate in supportedAppReturnUrls) {
    if (serverReturnUrls.contains(candidate)) return candidate;
  }
  return null;
}

/// Where the sign-in is.
enum SignInStep {
  /// Typing the phone system's address.
  address,

  /// Choosing a sign-in method offered by the server (password, passkey, or
  /// an identity provider).
  password,

  /// The code of the authenticator app or a recovery code.
  secondFactor,

  /// Signed in; the screen leaves.
  done,
}

/// What went wrong, for the screen to say.
enum SignInProblem {
  addressEmpty,
  addressInvalid,
  plainHttp,
  notNeoPbx,

  /// The server answered `/api/health` as NeoPBX but does not support app
  /// sign-in (`/api/app/discovery`). Never falls back to cookies.
  serverTooOld,

  /// The server requires a newer app sign-in protocol version than this build
  /// implements.
  appTooOld,
  network,
  certificate,

  /// The server's own sentence is in [SignInState.serverMessage].
  refused,
  mustEnrol,
  passkeyNoCredential,
  passkeyFailed,
  providerUnsupported,
  providerFailed,
  unknown,
}

/// An identity provider the sign-in page offers.
@immutable
class SignInProvider {
  const SignInProvider(this.id, this.name);

  final String id;
  final String name;
}

@immutable
class SignInState {
  const SignInState({
    this.step = SignInStep.address,
    this.address,
    this.version = '',
    this.passwordEnabled = true,
    this.passkeyEnabled = false,
    this.providers = const [],
    this.returnUrls = const [],
    this.methods = const [],
    this.useRecovery = false,
    this.busy = false,
    this.problem,
    this.serverMessage = '',
    this.problemProvider = '',
    this.username = '',
    this.signedOutReason = AppSignOutReason.none,
  });

  final SignInStep step;
  final ServerAddress? address;

  /// The server's version from `GET /api/app/discovery`.
  final String version;

  /// Whether the server allows password sign-in for apps.
  final bool passwordEnabled;

  /// Whether the server allows passkey sign-in for this phone platform.
  final bool passkeyEnabled;

  final List<SignInProvider> providers;
  final List<String> returnUrls;

  /// The second factors the server takes: "totp", "recovery_code".
  final List<String> methods;
  final bool useRecovery;
  final bool busy;
  final SignInProblem? problem;
  final String serverMessage;

  /// The provider a provider problem is about.
  final String problemProvider;
  final String username;

  /// Why a resumed phone system was signed out, when applicable.
  final AppSignOutReason signedOutReason;

  /// Whether discovery offered at least one sign-in method this app can use.
  bool get hasAnyMethod => passwordEnabled || passkeyEnabled || providers.isNotEmpty;

  SignInState copyWith({
    SignInStep? step,
    ServerAddress? address,
    String? version,
    bool? passwordEnabled,
    bool? passkeyEnabled,
    List<SignInProvider>? providers,
    List<String>? returnUrls,
    List<String>? methods,
    bool? useRecovery,
    bool? busy,
    SignInProblem? problem,
    bool clearProblem = false,
    String? serverMessage,
    String? problemProvider,
    String? username,
    AppSignOutReason? signedOutReason,
  }) => SignInState(
    step: step ?? this.step,
    address: address ?? this.address,
    version: version ?? this.version,
    passwordEnabled: passwordEnabled ?? this.passwordEnabled,
    passkeyEnabled: passkeyEnabled ?? this.passkeyEnabled,
    providers: providers ?? this.providers,
    returnUrls: returnUrls ?? this.returnUrls,
    methods: methods ?? this.methods,
    useRecovery: useRecovery ?? this.useRecovery,
    busy: busy ?? this.busy,
    problem: clearProblem ? null : (problem ?? this.problem),
    serverMessage: clearProblem ? '' : (serverMessage ?? this.serverMessage),
    problemProvider: clearProblem ? '' : (problemProvider ?? this.problemProvider),
    username: username ?? this.username,
    signedOutReason: signedOutReason ?? this.signedOutReason,
  );
}

/// The sign-in of one phone system: discover app sign-in methods first, create
/// a per-system hardware install key on first sign-in attempt, sign in with
/// DPoP over `/api/app/sign-in/*`, and store the resulting token pair.
final signInProvider = NotifierProvider.autoDispose<SignInFlow, SignInState>(SignInFlow.new);

class SignInFlow extends Notifier<SignInState> {
  final _random = Random.secure();
  ServerConnection? _publicConnection;
  String? _pendingKeyId;
  AppInstall? _pendingInstall;
  String _challenge = '';
  String? _systemId;

  @override
  SignInState build() {
    ref.onDispose(_disposeResources);
    return const SignInState();
  }

  void _disposeResources() {
    _closeConnection();
    final keyId = _pendingKeyId;
    _pendingKeyId = null;
    _pendingInstall = null;
    if (keyId != null) {
      unawaited(_deleteKeyBestEffort(keyId));
    }
  }

  void _closeConnection() {
    _publicConnection?.close();
    _publicConnection = null;
  }

  Future<void> _discardPendingKey() async {
    final keyId = _pendingKeyId;
    _pendingKeyId = null;
    _pendingInstall = null;
    if (keyId != null) {
      await _deleteKeyBestEffort(keyId);
    }
  }

  Future<void> _deleteKeyBestEffort(String keyId) async {
    try {
      await ref.read(installKeyStoreProvider).deleteKey(keyId);
    } on Object {
      // Best-effort cleanup when platform bindings are unavailable.
    }
  }

  HttpConnectionFactory get _factory {
    final factory = ref.read(connectionFactoryProvider);
    if (factory is HttpConnectionFactory) return factory;
    throw StateError('App sign-in requires HttpConnectionFactory');
  }

  static String _currentPasskeyPlatform() => switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'ios',
    TargetPlatform.android => 'android',
    _ => 'desktop',
  };

  /// Signing in again to a phone system the app already has.
  Future<void> resume(String systemId) async {
    final systems = await ref.read(phoneSystemsProvider.future);
    if (!ref.mounted) return;
    final system = systems.byId(systemId);
    if (system == null) return;
    _systemId = system.id;
    state = state.copyWith(username: system.username, signedOutReason: system.signedOutReason);
    await checkAddress(system.address.origin);
  }

  /// Calls `GET /api/app/discovery` without cookies or credentials, checks
  /// that a NeoPBX with app sign-in answers there, and shows only the methods
  /// it offers. Never falls back to cookie sign-in.
  Future<void> checkAddress(String text) async {
    final (address, problem) = parseAddress(ref, text);
    if (address == null) {
      state = state.copyWith(
        problem: switch (problem!) {
          AddressProblem.empty => SignInProblem.addressEmpty,
          AddressProblem.invalid => SignInProblem.addressInvalid,
          AddressProblem.plainHttp => SignInProblem.plainHttp,
        },
      );
      return;
    }
    state = state.copyWith(busy: true, clearProblem: true);
    _closeConnection();
    await _discardPendingKey();
    if (!ref.mounted) return;
    final connection = _factory.connectPublic(address: address);
    try {
      final discovery = await connection.api.discoverAppSignIn();
      if (!ref.mounted) {
        connection.close();
        return;
      }
      if (discovery.product.toLowerCase() != 'neopbx') {
        connection.close();
        state = state.copyWith(busy: false, problem: SignInProblem.notNeoPbx);
        return;
      }
      if (discovery.minimumAppVersion > appSignInProtocolVersion) {
        connection.close();
        state = state.copyWith(busy: false, problem: SignInProblem.appTooOld);
        return;
      }
      final platform = _currentPasskeyPlatform();
      final passkeyEnabled = discovery.passkey && discovery.passkeyPlatforms.contains(platform);
      final canUseProvider = pickSupportedReturnUrl(discovery.returnUrls) != null;
      final providers = canUseProvider
          ? [for (final p in discovery.providers) SignInProvider(p.id, p.name)]
          : const <SignInProvider>[];

      _publicConnection = connection;
      state = state.copyWith(
        step: SignInStep.password,
        address: address,
        version: discovery.version,
        passwordEnabled: discovery.password,
        passkeyEnabled: passkeyEnabled,
        providers: providers,
        returnUrls: List.unmodifiable(discovery.returnUrls),
        busy: false,
      );
    } on ApiException catch (e) {
      if (e.status == 404 || e.status == 405 || e.status == 501) {
        final isOldNeoPbx = await _isOldNeoPbxServer(connection);
        connection.close();
        if (!ref.mounted) return;
        state = state.copyWith(
          busy: false,
          problem: isOldNeoPbx ? SignInProblem.serverTooOld : SignInProblem.notNeoPbx,
        );
        return;
      }
      connection.close();
      if (!ref.mounted) return;
      state = _failed(e, notNeoPbx: true);
    } on Object {
      connection.close();
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: SignInProblem.notNeoPbx);
    }
  }

  Future<bool> _isOldNeoPbxServer(ServerConnection connection) async {
    try {
      final health = await connection.api.getHealth();
      return health.product.toLowerCase() == 'neopbx';
    } on Object {
      return false;
    }
  }

  SignInState _failed(ApiException e, {bool notNeoPbx = false}) {
    if (e.code == 'second_factor_enrolment_required') {
      return state.copyWith(busy: false, problem: SignInProblem.mustEnrol);
    }
    if (e.code == 'app_update_required') {
      return state.copyWith(busy: false, problem: SignInProblem.appTooOld);
    }
    if (e.code == 'app_https_required') {
      return state.copyWith(busy: false, problem: SignInProblem.plainHttp);
    }
    return switch (e.failure) {
      ApiFailure.network => state.copyWith(busy: false, problem: SignInProblem.network),
      ApiFailure.certificate => state.copyWith(busy: false, problem: SignInProblem.certificate),
      ApiFailure.plainHttp => state.copyWith(busy: false, problem: SignInProblem.plainHttp),
      ApiFailure.badAnswer => state.copyWith(
        busy: false,
        problem: notNeoPbx ? SignInProblem.notNeoPbx : SignInProblem.unknown,
      ),
      ApiFailure.refused =>
        notNeoPbx && e.message.isEmpty
            ? state.copyWith(busy: false, problem: SignInProblem.notNeoPbx)
            : state.copyWith(busy: false, problem: SignInProblem.refused, serverMessage: e.message),
    };
  }

  /// Back to the address step; discards any uncommitted install key.
  void otherAddress() {
    _closeConnection();
    unawaited(_discardPendingKey());
    _challenge = '';
    _systemId = null;
    state = const SignInState();
  }

  /// Lazily generates this sign-in's hardware P-256 install key on first use
  /// and binds it to the active [PublicAppApiCaller].
  Future<(String keyId, AppInstall install)> _ensureSigningReady(ServerConnection connection) async {
    final keyStore = ref.read(installKeyStoreProvider);
    var keyId = _pendingKeyId;
    var install = _pendingInstall;
    if (keyId == null || install == null) {
      keyId = _newKeyId();
      await keyStore.ensureKey(keyId);
      final rawName = await keyStore.installName();
      install = AppInstall(name: sanitizeInstallName(rawName), kind: 'mobile');
      _pendingKeyId = keyId;
      _pendingInstall = install;
    }
    final caller = connection.caller;
    if (caller is PublicAppApiCaller) {
      caller.proofBuilder = DpopProofBuilder(keyStore: keyStore, keyId: keyId);
    }
    return (keyId, install);
  }

  /// Signs in with username and password via `POST /api/app/sign-in/password`.
  Future<void> signIn(String username, String password) async {
    final connection = _publicConnection;
    if (connection == null || !state.passwordEnabled) return;
    final trimmed = username.trim();
    state = state.copyWith(busy: true, clearProblem: true, username: trimmed);
    try {
      final (_, install) = await _ensureSigningReady(connection);
      final answer = await connection.api.signInAppWithPassword(
        body: SignInAppWithPasswordBody(username: trimmed, password: password, install: install),
      );
      if (!ref.mounted) return;
      if (answer.secondFactorRequired) {
        _challenge = answer.challenge;
        state = state.copyWith(
          step: SignInStep.secondFactor,
          methods: List.unmodifiable(answer.methods),
          useRecovery: !answer.methods.contains('totp'),
          busy: false,
        );
        return;
      }
      final pair = answer.session;
      if (pair == null) {
        state = state.copyWith(busy: false, problem: SignInProblem.unknown);
        return;
      }
      await _finish(pair, username: trimmed);
    } on ApiException catch (e) {
      if (!ref.mounted) return;
      state = _failed(e);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: SignInProblem.unknown);
    }
  }

  /// Submits a TOTP or recovery code via `POST /api/app/sign-in/second-factor`,
  /// bound to the same install key and [AppInstall] used for the password step.
  Future<void> submitCode(String code) async {
    final connection = _publicConnection;
    if (connection == null || _challenge.isEmpty) return;
    state = state.copyWith(busy: true, clearProblem: true);
    try {
      final (_, install) = await _ensureSigningReady(connection);
      final pair = await connection.api.finishAppSecondFactor(
        body: FinishAppSecondFactorBody(challenge: _challenge, code: code.replaceAll(' ', '').trim(), install: install),
      );
      if (!ref.mounted) return;
      await _finish(pair, username: state.username);
    } on ApiException catch (e) {
      if (!ref.mounted) return;
      if (e.code == 'challenge_ended') {
        _challenge = '';
        state = state.copyWith(
          step: SignInStep.password,
          busy: false,
          problem: SignInProblem.refused,
          serverMessage: e.message,
        );
        return;
      }
      state = _failed(e);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: SignInProblem.unknown);
    }
  }

  void useRecovery(bool recovery) => state = state.copyWith(useRecovery: recovery, clearProblem: true);

  /// Signs in with a passkey via `POST /api/app/sign-in/passkey/options`,
  /// the platform's passkey API, and `POST /api/app/sign-in/passkey`.
  Future<void> passkey() async {
    final connection = _publicConnection;
    if (connection == null || !state.passkeyEnabled) return;
    state = state.copyWith(busy: true, clearProblem: true);
    try {
      final (_, install) = await _ensureSigningReady(connection);
      final options = await connection.api.getAppPasskeyOptions(body: GetAppPasskeyOptionsBody(install: install));
      if (!ref.mounted) return;
      final requestOptions = extractPublicKeyRequestOptions(options.options);
      if (requestOptions == null) {
        state = state.copyWith(busy: false, problem: SignInProblem.passkeyFailed);
        return;
      }
      final credential = await ref.read(passkeySignInProvider).getAssertion(requestOptions);
      if (!ref.mounted) return;
      if (credential == null) {
        state = state.copyWith(busy: false);
        return;
      }
      final pair = await connection.api.signInAppWithPasskey(
        body: SignInAppWithPasskeyBody(install: install, ceremony: options.ceremony, credential: credential),
      );
      if (!ref.mounted) return;
      await _finish(pair, username: '');
    } on PasskeyException catch (e) {
      if (!ref.mounted) return;
      state = state.copyWith(
        busy: false,
        problem: e.failure == PasskeyFailure.noCredential
            ? SignInProblem.passkeyNoCredential
            : SignInProblem.passkeyFailed,
      );
    } on ApiException catch (e) {
      if (!ref.mounted) return;
      state = _failed(e);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: SignInProblem.passkeyFailed);
    }
  }

  /// Signs in through an identity provider in the system browser over
  /// `/api/app/sign-in/provider/start` and `/api/app/sign-in/provider/exchange`.
  Future<void> provider(SignInProvider provider) async {
    final connection = _publicConnection;
    if (connection == null) return;
    final returnUrl = pickSupportedReturnUrl(state.returnUrls);
    if (returnUrl == null) {
      state = state.copyWith(busy: false, problem: SignInProblem.providerUnsupported, problemProvider: provider.name);
      return;
    }
    state = state.copyWith(busy: true, clearProblem: true);
    try {
      final (_, install) = await _ensureSigningReady(connection);
      final result = await ProviderSignIn(ref.read(browserSignInProvider))
          .run(connection, providerId: provider.id, returnUrl: returnUrl, install: install);
      if (!ref.mounted) return;
      switch (result.outcome) {
        case ProviderOutcome.signedIn:
          await _finish(result.tokens!, username: '');
        case ProviderOutcome.cancelled:
          state = state.copyWith(busy: false);
        case ProviderOutcome.unsupported:
          state = state.copyWith(
            busy: false,
            problem: SignInProblem.providerUnsupported,
            problemProvider: provider.name,
          );
        case ProviderOutcome.failed:
          if (result.serverMessage.isNotEmpty) {
            state = state.copyWith(busy: false, problem: SignInProblem.refused, serverMessage: result.serverMessage);
          } else {
            state = state.copyWith(busy: false, problem: SignInProblem.providerFailed, problemProvider: provider.name);
          }
      }
    } on ApiException catch (e) {
      if (!ref.mounted) return;
      state = _failed(e);
    } on Object {
      if (!ref.mounted) return;
      state = state.copyWith(busy: false, problem: SignInProblem.providerFailed, problemProvider: provider.name);
    }
  }

  /// Learns the server's name, the person's name and extension using the new
  /// DPoP app session, and stores the phone system and token pair.
  Future<void> _finish(AppTokenPair pair, {required String username}) async {
    final address = state.address!;
    final keyId = _pendingKeyId!;
    final existing = (await ref.read(phoneSystemsProvider.future)).byAddress(address);
    final id = _systemId ?? existing?.id ?? _newId();

    var current = AppSessionCredentials.fromPair(pair, keyId: keyId);
    final temp = _factory.connectApp(
      systemId: id,
      address: address,
      session: current,
      keyStore: ref.read(installKeyStoreProvider),
      readStored: () async => current,
      writeStored: (next) async => current = next,
      onRevoked: (_, _) async {},
      lock: ref.read(sessionRefreshLockProvider),
    );
    var name = address.display;
    var displayName = '';
    var user = username;
    var extension = '';
    try {
      try {
        final boot = await temp.api.getBootstrap();
        if (boot.serverName.trim().isNotEmpty) name = boot.serverName.trim();
        displayName = boot.user.displayName;
        user = boot.user.username;
      } on Object {
        // The name stays the host; the switcher shows it.
      }
      try {
        extension = (await temp.api.getWebCallerProfile()).extension?.number ?? '';
      } on Object {
        // No extension, or not allowed: the dial pad says nothing about it.
      }
    } finally {
      temp.close();
    }

    await ref
        .read(phoneSystemsProvider.notifier)
        .addAppSession(
          PhoneSystem(
            id: id,
            address: address,
            name: name,
            version: state.version,
            username: user,
            displayName: displayName,
            extension: extension,
            signedIn: true,
            installKeyId: keyId,
          ),
          current,
        );
    // The key now belongs to the stored phone system; do not delete on dispose.
    _pendingKeyId = null;
    _pendingInstall = null;
    _challenge = '';
    _closeConnection();
    if (!ref.mounted) return;
    state = state.copyWith(step: SignInStep.done, busy: false, signedOutReason: AppSignOutReason.none);
  }

  String _newKeyId() {
    final hex = List<int>.generate(
      16,
      (_) => _random.nextInt(256),
    ).map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return 'k_$hex';
  }

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);
}
