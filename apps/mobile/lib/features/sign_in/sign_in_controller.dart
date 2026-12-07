import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/api/api_caller.dart';
import '../../core/api/cookie_jar.dart';
import '../../core/api/generated/neopbx_api.g.dart';
import '../../core/api/http_api_caller.dart';
import '../../core/api/server_address.dart';
import '../../core/phone_systems/connection.dart';
import '../../core/phone_systems/phone_system.dart';
import 'provider_sign_in.dart';

/// Where the sign-in is.
enum SignInStep {
  /// Typing the phone system's address.
  address,

  /// Username and password, or a provider's button.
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
  network,
  certificate,

  /// The server's own sentence is in [SignInState.serverMessage].
  refused,
  mustEnrol,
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
    this.providers = const [],
    this.methods = const [],
    this.useRecovery = false,
    this.busy = false,
    this.problem,
    this.serverMessage = '',
    this.problemProvider = '',
    this.username = '',
  });

  final SignInStep step;
  final ServerAddress? address;

  /// The server's version from `GET /api/health`.
  final String version;
  final List<SignInProvider> providers;

  /// The second factors the server takes: "totp", "recovery_code", "passkey".
  final List<String> methods;
  final bool useRecovery;
  final bool busy;
  final SignInProblem? problem;
  final String serverMessage;

  /// The provider a provider problem is about.
  final String problemProvider;
  final String username;

  SignInState copyWith({
    SignInStep? step,
    ServerAddress? address,
    String? version,
    List<SignInProvider>? providers,
    List<String>? methods,
    bool? useRecovery,
    bool? busy,
    SignInProblem? problem,
    bool clearProblem = false,
    String? serverMessage,
    String? problemProvider,
    String? username,
  }) => SignInState(
    step: step ?? this.step,
    address: address ?? this.address,
    version: version ?? this.version,
    providers: providers ?? this.providers,
    methods: methods ?? this.methods,
    useRecovery: useRecovery ?? this.useRecovery,
    busy: busy ?? this.busy,
    problem: clearProblem ? null : (problem ?? this.problem),
    serverMessage: clearProblem ? '' : (serverMessage ?? this.serverMessage),
    problemProvider: clearProblem ? '' : (problemProvider ?? this.problemProvider),
    username: username ?? this.username,
  );
}

/// Counts mounted sign-in screens so the app switcher covers credentials and
/// second-factor codes even when no phone system is signed in yet.
final signInActiveCountProvider = NotifierProvider<SignInActiveCountNotifier, int>(SignInActiveCountNotifier.new);

class SignInActiveCountNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void enter() {
    if (!ref.mounted) return;
    state = state + 1;
  }

  void leave() {
    if (!ref.mounted) return;
    state = state > 0 ? state - 1 : 0;
  }
}

/// The sign-in of one phone system: check the address, then password and
/// second factor or an identity provider, then store the session.
/// Passkeys and QR sign-in come with the mobile-sign-in workstream: they add
/// a step here and buttons on the password step.
final signInProvider = NotifierProvider.autoDispose<SignInFlow, SignInState>(SignInFlow.new);

class SignInFlow extends Notifier<SignInState> {
  ServerConnection? _connection;
  CookieJar? _cookies;
  String _challenge = '';
  String? _systemId;

  @override
  SignInState build() {
    ref.onDispose(_closeConnection);
    return const SignInState();
  }

  void _closeConnection() {
    _cookies?.clear();
    _cookies = null;
    _connection?.close();
    _connection = null;
  }

  ConnectionFactory get _factory => ref.read(connectionFactoryProvider);

  /// Signing in again to a phone system the app has.
  Future<void> resume(String systemId) async {
    final systems = await ref.read(phoneSystemsProvider.future);
    final system = systems.byId(systemId);
    if (system == null) return;
    _systemId = system.id;
    state = state.copyWith(username: system.username);
    await checkAddress(system.address.origin);
  }

  /// Reads the address, checks that a NeoPBX answers there and what it
  /// offers, and goes on to the password.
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
    final cookies = CookieJar();
    final connection = _factory.connect(address, cookies);
    try {
      final health = await connection.api.getHealth();
      if (health.product != 'neopbx') throw const ApiException(ApiFailure.badAnswer);
      final options = await connection.api.getSignInOptions();
      _connection = connection;
      _cookies = cookies;
      state = state.copyWith(
        step: SignInStep.password,
        address: address,
        version: health.version,
        providers: [for (final p in options.providers) SignInProvider(p.id, p.name)],
        busy: false,
      );
    } on ApiException catch (e) {
      cookies.clear();
      connection.close();
      state = _failed(e, notNeoPbx: true);
    } on Object {
      cookies.clear();
      connection.close();
      state = state.copyWith(busy: false, problem: SignInProblem.notNeoPbx);
    }
  }

  SignInState _failed(ApiException e, {bool notNeoPbx = false}) => switch (e.failure) {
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

  /// Back to the address.
  void otherAddress() {
    _closeConnection();
    _challenge = '';
    _systemId = null;
    state = const SignInState();
  }

  Future<void> signIn(String username, String password) async {
    final connection = _connection;
    if (connection == null) return;
    state = state.copyWith(busy: true, clearProblem: true, username: username.trim());
    try {
      // remember: the session lasts 30 days instead of 12 hours; a phone
      // stays signed in like the web caller with "Remember me".
      final result = await connection.api.signIn(
        body: SignInBody(username: username.trim(), password: password, remember: true),
      );
      await _afterLogin(result);
    } on ApiException catch (e) {
      state = _failed(e);
    }
  }

  Future<void> submitCode(String code) async {
    final connection = _connection;
    if (connection == null) return;
    state = state.copyWith(busy: true, clearProblem: true);
    try {
      final result = await connection.api.signInSecondFactor(
        body: SignInSecondFactorBody(challenge: _challenge, code: code.replaceAll(' ', '').trim()),
      );
      await _afterLogin(result);
    } on ApiException catch (e) {
      state = _failed(e);
    }
  }

  void useRecovery(bool recovery) => state = state.copyWith(useRecovery: recovery, clearProblem: true);

  Future<void> _afterLogin(LoginResult result) async {
    if (result.secondFactorRequired) {
      _challenge = result.challenge;
      state = state.copyWith(
        step: SignInStep.secondFactor,
        methods: result.methods,
        useRecovery: !result.methods.contains('totp'),
        busy: false,
      );
      return;
    }
    if (result.mustEnrol) {
      // The account must set up a second factor in the console first; the
      // session it got can do nothing else.
      try {
        await _connection?.api.signOut();
      } on ApiException {
        // signed out here anyway
      } finally {
        _cookies?.clear();
        final c = _connection?.caller;
        if (c is HttpApiCaller) c.resetCsrf();
      }
      state = state.copyWith(busy: false, problem: SignInProblem.mustEnrol);
      return;
    }
    await _finish(result.user?.username ?? state.username);
  }

  /// Signs in through an identity provider in the system browser.
  Future<void> provider(SignInProvider provider) async {
    final connection = _connection;
    if (connection == null) return;
    state = state.copyWith(busy: true, clearProblem: true);
    try {
      final (outcome, _) = await ProviderSignIn(ref.read(browserSignInProvider)).run(connection, provider.id);
      switch (outcome) {
        case ProviderOutcome.signedIn:
          await _finish('');
        case ProviderOutcome.cancelled:
          state = state.copyWith(busy: false);
        case ProviderOutcome.unsupported:
          state = state.copyWith(
            busy: false,
            problem: SignInProblem.providerUnsupported,
            problemProvider: provider.name,
          );
        case ProviderOutcome.failed:
          state = state.copyWith(busy: false, problem: SignInProblem.providerFailed, problemProvider: provider.name);
      }
    } on ApiException catch (e) {
      state = _failed(e);
    } on Object {
      state = state.copyWith(busy: false, problem: SignInProblem.providerFailed, problemProvider: provider.name);
    }
  }

  /// Learns the server's name, the person's name and extension, and stores
  /// the phone system with its session.
  Future<void> _finish(String username) async {
    final connection = _connection!;
    final address = state.address!;
    await connection.refreshSession();
    var name = address.display;
    var displayName = '';
    var user = username;
    var extension = '';
    try {
      final boot = await connection.api.getBootstrap();
      if (boot.serverName.trim().isNotEmpty) name = boot.serverName.trim();
      displayName = boot.user.displayName;
      user = boot.user.username;
    } on Object {
      // The name stays the host; the switcher shows it.
    }
    try {
      extension = (await connection.api.getWebCallerProfile()).extension?.number ?? '';
    } on Object {
      // No extension, or not allowed: the dial pad says nothing about it.
    }
    final existing = (await ref.read(phoneSystemsProvider.future)).byAddress(address);
    final id = _systemId ?? existing?.id ?? _newId();
    await ref
        .read(phoneSystemsProvider.notifier)
        .add(
          PhoneSystem(
            id: id,
            address: address,
            name: name,
            version: state.version,
            username: user,
            displayName: displayName,
            extension: extension,
            signedIn: true,
          ),
          _cookies!,
        );
    _challenge = '';
    _closeConnection();
    state = state.copyWith(step: SignInStep.done, busy: false);
  }

  static String _newId() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);
}
