import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'dial_contacts.dart';
import 'matching.dart';
import 'number_format.dart';

/// The people the dial pad matches against. Override it with the real lists.
final dialContactsProvider = Provider<DialContactsRepository>((ref) => const FakeDialContacts());

/// What is typed on the dial pad.
@immutable
class DialState {
  const DialState({this.typed = ''});

  final String typed;

  bool get isEmpty => typed.isEmpty;

  /// Letters were typed (a name), not a number.
  bool get hasLetters => RegExp(r'[^\d+*#]').hasMatch(typed);

  /// The typed number as it is shown: grouped, or as typed when it holds
  /// letters, star or hash.
  String get shown => hasLetters || typed.contains(RegExp(r'[*#]')) ? typed : formatNumber(typed);
}

final dialProvider = NotifierProvider<DialController, DialState>(DialController.new);

class DialController extends Notifier<DialState> {
  /// The longest dial string: E.164 has 15 digits, plus prefixes and codes.
  static const maxLength = 32;

  @override
  DialState build() => const DialState();

  /// A key: a digit, "*", "#", or "+" (only at the start).
  void key(String key) {
    if (key == '+' && state.typed.isNotEmpty) return;
    if (state.typed.length >= maxLength) return;
    state = DialState(typed: state.typed + key);
  }

  void erase() {
    if (state.typed.isEmpty) return;
    final chars = state.typed.characters;
    state = DialState(typed: chars.take(chars.length - 1).toString());
  }

  void clear() => state = const DialState();

  /// A pasted, shared or linked number ("tel:" links) replaces what is typed.
  void paste(String text) {
    final normalized = normalizePastedNumber(text);
    state = DialState(typed: normalized.characters.take(maxLength).toString());
  }

  /// Letters from a hardware keyboard, for searching a name.
  void type(String text) {
    if (state.typed.length + text.length > maxLength) return;
    state = DialState(typed: state.typed + text);
  }
}

/// Up to three matches for what is typed.
final dialMatchesProvider = FutureProvider<List<DialContact>>((ref) async {
  final typed = ref.watch(dialProvider.select((s) => s.typed));
  if (typed.isEmpty) return const [];
  final repo = ref.watch(dialContactsProvider);
  return rankMatches(typed, await repo.candidates(typed));
});

/// The last number dialled, for the redial row.
final lastDialledProvider = FutureProvider<DialContact?>((ref) => ref.watch(dialContactsProvider).lastDialled());
