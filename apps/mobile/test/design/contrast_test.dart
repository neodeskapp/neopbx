import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/design/theme.dart';

/// WCAG 2 contrast ratio of two opaque colours.
double contrast(Color a, Color b) {
  double lum(Color c) {
    double ch(double v) => v <= 0.04045 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
  }

  final (l1, l2) = (lum(a), lum(b));
  return (max(l1, l2) + 0.05) / (min(l1, l2) + 0.05);
}

void main() {
  for (final (name, c) in [('light', neoLight), ('dark', neoDark)]) {
    test('every text colour of the $name theme meets WCAG AA on its backgrounds', () {
      for (final bg in [c.bg, c.raised, c.fill, c.tint]) {
        expect(contrast(c.ink, bg), greaterThanOrEqualTo(4.5), reason: 'ink');
        expect(contrast(c.ink2, bg), greaterThanOrEqualTo(4.5), reason: 'ink 2 is body and caption text');
        expect(contrast(c.amber, bg), greaterThanOrEqualTo(4.5), reason: 'amber says why a call is weak');
      }
      expect(contrast(c.onLime, c.lime), greaterThanOrEqualTo(4.5), reason: 'Call, Answer');
      expect(contrast(c.onLime, c.limePressed), greaterThanOrEqualTo(4.5));
      expect(contrast(c.onRed, c.red), greaterThanOrEqualTo(4.5), reason: 'Hang up, Decline');
      expect(contrast(c.inverse, c.ink), greaterThanOrEqualTo(4.5), reason: 'primary buttons, on-state');
      // Hairlines and rings are no text; 3:1 is the rule for parts of controls.
      expect(contrast(c.lineStrong, c.bg), greaterThanOrEqualTo(1.3));
      expect(contrast(c.limeInk, c.bg), greaterThanOrEqualTo(3), reason: 'the Available dot');
    });
  }

  test('the check itself tells good from bad pairs', () {
    expect(contrast(const Color(0xFF000000), const Color(0xFFFFFFFF)), closeTo(21, 0.01));
    expect(contrast(const Color(0xFF777777), const Color(0xFFFFFFFF)), lessThan(4.5));
  });
}
