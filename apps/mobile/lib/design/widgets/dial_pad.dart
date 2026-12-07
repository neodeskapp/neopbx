import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import '../theme.dart';
import 'pressable.dart';

/// The twelve keys with the letters under the digits.
const dialKeys = [
  ('1', ''),
  ('2', 'ABC'),
  ('3', 'DEF'),
  ('4', 'GHI'),
  ('5', 'JKL'),
  ('6', 'MNO'),
  ('7', 'PQRS'),
  ('8', 'TUV'),
  ('9', 'WXYZ'),
  ('*', ''),
  ('0', '+'),
  ('#', ''),
];

/// One round key of the dial pad, 72 px by default.
class DialKey extends StatelessWidget {
  const DialKey({
    required this.digit,
    required this.letters,
    required this.semanticLabel,
    super.key,
    this.onPressed,
    this.onLongPress,
    this.size = NeoSize.key,
    this.showLetters = true,
  });

  final String digit;
  final String letters;

  /// "2", "Star", "Hash": what a screen reader says.
  final String semanticLabel;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;
  final double size;

  /// The keypad during a call shows digits only.
  final bool showLetters;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final symbol = digit == '*' || digit == '#';
    final scale = size / NeoSize.key;
    return NeoPressable(
      onPressed: onPressed,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      builder: (context, state) {
        final duration = context.reduceMotion ? Duration.zero : NeoMotion.press;
        return AnimatedScale(
          scale: state.pressed ? 0.95 : 1,
          duration: duration,
          curve: NeoMotion.easeOut,
          child: AnimatedContainer(
            duration: duration,
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: state.pressed ? c.pressed : Colors.transparent,
              border: Border.all(
                color: state.focused ? c.focus : (state.pressed ? c.ink3 : c.lineStrong),
                width: state.focused ? 2 : 1,
              ),
            ),
            // The keys keep their size at large text: the digits are already
            // large and the grid must fit the screen.
            child: MediaQuery.withNoTextScaling(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // The design's star (U+2217) is in neither font; the plain
                  // asterisk sits high in both, so it moves down to the middle.
                  Transform.translate(
                    offset: Offset(0, digit == '*' ? 7 * scale : 0),
                    child: Text(
                      digit,
                      style: NeoText.keyDigit.copyWith(
                        color: c.ink,
                        fontSize: (symbol ? NeoType.size4 : NeoType.size5) * scale,
                        height: symbol ? NeoType.line1 / NeoType.size4 : 1,
                      ),
                    ),
                  ),
                  if (showLetters && size >= 56)
                    SizedBox(
                      height: NeoType.line1,
                      child: Text(
                        letters,
                        style: NeoText.caption.copyWith(
                          color: c.ink2,
                          fontWeight: FontWeight.w500,
                          letterSpacing: NeoType.size1 * 0.1,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The texts a [DialPad] needs, in the person's language.
@immutable
class DialPadLabels {
  const DialPadLabels({required this.star, required this.hash, required this.plus, required this.erase});

  final String star;
  final String hash;
  final String plus;
  final String erase;
}

/// The key grid: three columns of round keys, and under them the plus and
/// erase keys. Holding 0 types a plus; holding erase clears the number.
class DialPad extends StatelessWidget {
  const DialPad({
    required this.labels,
    required this.onKey,
    super.key,
    this.onErase,
    this.onClear,
    this.keySize = NeoSize.key,
    this.smallKeys = true,
    this.plusEnabled = true,
  });

  final DialPadLabels labels;

  /// A digit, "*", "#" or "+".
  final ValueChanged<String> onKey;

  /// Null hides nothing but disables the key (nothing typed).
  final VoidCallback? onErase;
  final VoidCallback? onClear;
  final double keySize;

  /// The plus and erase row; the keypad during a call leaves it out.
  final bool smallKeys;

  /// Plus only starts a number.
  final bool plusEnabled;

  /// The width of the grid for [keySize]: three keys and two gaps.
  static double gridWidth(double keySize) => keySize * 3 + 2 * columnGap(keySize);

  static double columnGap(double keySize) => 32 * keySize / NeoSize.key;

  static double rowGap(double keySize) => 12 * keySize / NeoSize.key;

  /// The height of the grid for [keySize], with the small keys.
  static double gridHeight(double keySize, {bool smallKeys = true}) =>
      keySize * 4 + rowGap(keySize) * (smallKeys ? 4 : 3) + (smallKeys ? NeoSize.touch : 0);

  void _press(String key) {
    HapticFeedback.selectionClick();
    onKey(key);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final colGap = columnGap(keySize);
    final rGap = rowGap(keySize);
    Widget key((String, String) entry) => DialKey(
      digit: entry.$1,
      letters: entry.$2,
      size: keySize,
      semanticLabel: switch (entry.$1) {
        '*' => labels.star,
        '#' => labels.hash,
        final d => d,
      },
      onPressed: () => _press(entry.$1),
      onLongPress: entry.$1 == '0' && plusEnabled ? () => _press('+') : null,
    );
    final rows = <Widget>[
      for (var r = 0; r < 4; r++) ...[
        if (r > 0) SizedBox(height: rGap),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++) ...[if (i > 0) SizedBox(width: colGap), key(dialKeys[r * 3 + i])],
          ],
        ),
      ],
    ];
    if (smallKeys) {
      Widget small(IconData icon, String label, VoidCallback? onPressed, {VoidCallback? onLongPress}) => SizedBox(
        width: keySize,
        child: Center(
          child: NeoPressable(
            onPressed: onPressed,
            onLongPress: onLongPress,
            semanticLabel: label,
            builder: (context, state) => AnimatedOpacity(
              opacity: state.enabled ? 1 : 0.3,
              duration: context.reduceMotion ? Duration.zero : NeoMotion.press,
              child: Container(
                width: NeoSize.touch,
                height: NeoSize.touch,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: state.pressed ? c.pressed : null,
                  border: focusRing(context, state),
                ),
                child: Icon(icon, color: c.ink2, size: 24),
              ),
            ),
          ),
        ),
      );
      rows.addAll([
        SizedBox(height: rGap),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            small(NeoIcons.plus, labels.plus, plusEnabled ? () => _press('+') : null),
            SizedBox(width: colGap * 2 + keySize),
            small(NeoIcons.erase, labels.erase, onErase, onLongPress: onErase == null ? null : onClear),
          ],
        ),
      ]);
    }
    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(mainAxisSize: MainAxisSize.min, children: rows),
    );
  }
}

/// The typed number: Funnel Display at 44 px, stepping down to 32 and 24 px
/// so it never wraps. Past that it shows its end, the digits just typed.
/// Empty, it shows [placeholder] in ink 2.
class TypedNumber extends StatelessWidget {
  const TypedNumber({required this.text, required this.placeholder, required this.emptyLabel, super.key});

  /// The number as it is shown, with its group spaces.
  final String text;
  final String placeholder;

  /// What a screen reader says while nothing is typed.
  final String emptyLabel;

  /// The sizes it steps through.
  static const steps = [NeoType.size6, NeoType.size5, NeoType.size4];

  /// The largest step at which [text] fits [width] on one line.
  static double fittingSize(String text, double width, TextDirection direction) {
    for (final size in steps) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: NeoText.typedNumber(size)),
        textDirection: direction,
        maxLines: 1,
      )..layout();
      final fits = painter.width <= width;
      painter.dispose();
      if (fits) return size;
    }
    return steps.last;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    if (text.isEmpty) {
      return Semantics(
        liveRegion: true,
        label: emptyLabel,
        excludeSemantics: true,
        child: SizedBox(
          height: NeoType.line6,
          child: Center(
            child: Text(
              placeholder,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: NeoText.timer.copyWith(color: c.ink2),
              textScaler: TextScaler.noScaling,
            ),
          ),
        ),
      );
    }
    return Semantics(
      liveRegion: true,
      label: text,
      excludeSemantics: true,
      // Phone numbers read left to right in every language.
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = fittingSize(text, constraints.maxWidth, TextDirection.ltr);
            final style = NeoText.typedNumber(size).copyWith(color: c.ink);
            final last = text.substring(text.length - 1);
            final head = text.substring(0, text.length - 1);
            return SizedBox(
              height: NeoType.line6,
              child: ClipRect(
                child: OverflowBox(
                  maxWidth: double.infinity,
                  alignment: Alignment.centerRight,
                  child: Container(
                    constraints: BoxConstraints(minWidth: constraints.maxWidth),
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      key: ValueKey(size),
                      children: [
                        Text(head, style: style, textScaler: TextScaler.noScaling, maxLines: 1, softWrap: false),
                        _NewDigit(
                          key: ValueKey(text.length),
                          child: Text(last, style: style, textScaler: TextScaler.noScaling, maxLines: 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// A digit that fades and slides in over 80 ms; instant with reduced motion.
class _NewDigit extends StatelessWidget {
  const _NewDigit({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: NeoMotion.digit,
      curve: NeoMotion.easeOut,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(offset: Offset(0, 6 * (1 - t)), child: child),
      ),
      child: child,
    );
  }
}
