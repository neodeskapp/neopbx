import 'dial_contacts.dart';
import 'number_format.dart';

/// The letters on each key, for typing a name with the digits.
const _t9 = {
  'a': '2',
  'b': '2',
  'c': '2',
  'ä': '2',
  'd': '3',
  'e': '3',
  'f': '3',
  'g': '4',
  'h': '4',
  'i': '4', //
  'j': '5',
  'k': '5',
  'l': '5',
  'm': '6',
  'n': '6',
  'o': '6',
  'ö': '6',
  'p': '7',
  'q': '7',
  'r': '7', //
  's': '7',
  'ß': '7',
  't': '8',
  'u': '8',
  'v': '8',
  'ü': '8',
  'w': '9',
  'x': '9',
  'y': '9',
  'z': '9', //
};

/// A word as the digits of its letters: "Lea" is "532".
String t9Word(String word) => word.toLowerCase().split('').map((c) => _t9[c] ?? '').join();

/// Up to [limit] contacts that match [query], the best first.
///
/// Digits match a whole number (100), the start of an extension (85), the
/// start of a number (70), a name typed on the keys (60) or the inside of a
/// number (40). Letters match the start of the name (90), the start of a
/// word in it (80) or anything inside it (50). People called lately rank
/// higher.
List<DialContact> rankMatches(String query, List<DialContact> contacts, {int limit = 3}) {
  final q = query.trim();
  if (q.isEmpty) return const [];
  final letters = RegExp(r'[^\d\s+*#()\-/.]').hasMatch(q);
  final scored = <(DialContact, double)>[];
  for (final c in contacts) {
    var score = 0.0;
    if (letters) {
      final name = c.name.toLowerCase();
      final lower = q.toLowerCase();
      if (name.startsWith(lower)) {
        score = 90;
      } else if (name.split(RegExp(r'\s+')).any((w) => w.startsWith(lower))) {
        score = 80;
      } else if (name.contains(lower)) {
        score = 50;
      }
    } else {
      final digits = dialDigits(q);
      final number = dialDigits(c.number);
      final local = number.replaceFirst(RegExp(r'^\+49'), '0');
      if (digits.isEmpty) continue;
      if (number == digits || local == digits || sameNumber(number, digits)) {
        score = 100;
      } else if (c.extension != null && c.extension!.startsWith(digits)) {
        score = 85;
      } else if (local.startsWith(digits) || number.startsWith(digits)) {
        score = 70;
      } else if (digits.length > 1 && c.name.split(RegExp(r'\s+')).any((w) => t9Word(w).startsWith(digits))) {
        score = 60;
      } else if (digits.length > 1 && local.contains(digits)) {
        score = 40;
      }
    }
    if (score > 0) {
      final rank = c.recentRank;
      scored.add((c, score + (rank == null ? 0 : (6 - rank * 0.5).clamp(0, 6))));
    }
  }
  scored.sort((a, b) => b.$2.compareTo(a.$2));
  return [for (final s in scored.take(limit)) s.$1];
}
