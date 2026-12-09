import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx_car/neopbx_car.dart';

void main() {
  final placeholder = RegExp(r'\{(\w+)\}');

  test('every text has English and German with the same placeholders', () {
    for (final t in CarText.values) {
      expect(t.english.trim(), isNotEmpty, reason: t.key);
      expect(t.german.trim(), isNotEmpty, reason: t.key);
      expect(
        placeholder.allMatches(t.german).map((m) => m[1]).toSet(),
        placeholder.allMatches(t.english).map((m) => m[1]).toSet(),
        reason: t.key,
      );
    }
  });

  test('keys are unique snake case under mobile.car', () {
    final keys = CarText.values.map((t) => t.key).toList();
    expect(keys.toSet(), hasLength(keys.length));
    for (final k in keys) {
      expect(RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(k), isTrue, reason: k);
    }
    expect(CarText.lockedText.productKey, 'mobile.car.locked_text');
  });

  test('plain writing: no exclamation marks, dashes as separators or dot separators', () {
    for (final t in CarText.values) {
      for (final text in [t.english, t.german]) {
        expect(text.contains('!'), isFalse, reason: text);
        expect(text.contains('—'), isFalse, reason: text);
        expect(text.contains('·'), isFalse, reason: text);
      }
    }
  });

  test('German says du, never Sie', () {
    for (final t in CarText.values) {
      expect(RegExp(r'\b(Sie|Ihr|Ihnen)\b').hasMatch(t.german), isFalse, reason: t.german);
    }
  });

  test('a missing or empty text falls back to English, placeholders are filled', () {
    final s = CarStrings({CarText.favourites: '  ', CarText.waiting: '{count} attendent'});
    expect(s[CarText.favourites], 'Favourites');
    expect(s[CarText.recent], 'Recent');
    expect(s.format(CarText.waiting, {'count': 3}), '3 attendent');
    expect(CarStrings.builtIn('de-DE')[CarText.more], 'Mehr');
    expect(CarStrings.builtIn('fr')[CarText.more], 'More');
  });
}
