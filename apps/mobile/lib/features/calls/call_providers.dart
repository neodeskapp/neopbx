import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'call_state.dart';

/// Places a call from the dial pad, a row or a detail page. The calling
/// workstream gives the real one; until then [NoCallStarter] places nothing.
abstract interface class CallStarter {
  /// [target] is what the person chose: an extension, a number as typed.
  Future<void> call(String target);
}

class NoCallStarter implements CallStarter {
  const NoCallStarter();

  @override
  Future<void> call(String target) async {}
}

/// The call engine's state. Override it with the engine's source.
final callStateSourceProvider = Provider<CallStateSource>((ref) => const NoCallsSource());

/// The call the screens show, null without one.
final currentCallProvider = StreamProvider<CallViewState?>((ref) async* {
  final source = ref.watch(callStateSourceProvider);
  yield source.current;
  yield* source.changes;
});

final callStarterProvider = Provider<CallStarter>((ref) => const NoCallStarter());
