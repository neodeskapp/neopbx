import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'pressable.dart';

/// How a [NeoButton] looks.
enum NeoButtonKind {
  /// A hairline outline: most buttons.
  outline,

  /// Filled with ink: the one primary action of a sheet or page.
  primary,

  /// Filled with lime: only a button that starts a call (Call back on a
  /// phone's detail page).
  lime,
}

/// A button with a text and an optional icon, radius 12, at least 44 high.
class NeoButton extends StatelessWidget {
  const NeoButton({
    required this.label,
    super.key,
    this.icon,
    this.onPressed,
    this.kind = NeoButtonKind.outline,
    this.expand = false,
    this.height = NeoSize.touch,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;
  final NeoButtonKind kind;

  /// As wide as the space it is given.
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return NeoPressable(
      onPressed: onPressed,
      pressScale: NeoMotion.pressScale,
      builder: (context, state) {
        final enabled = state.enabled;
        final (Color fill, Color text, Color border) = switch (kind) {
          _ when !enabled => (Colors.transparent, c.ink3, c.line),
          NeoButtonKind.outline => (state.pressed ? c.pressed : Colors.transparent, c.ink, c.lineStrong),
          NeoButtonKind.primary => (c.ink, c.inverse, c.ink),
          NeoButtonKind.lime => (state.pressed ? c.limePressed : c.lime, c.onLime, c.lime),
        };
        final style =
            (kind == NeoButtonKind.lime ? NeoText.primaryButton.copyWith(fontSize: NeoType.size2) : NeoText.bodyStrong)
                .copyWith(color: text);
        return AnimatedContainer(
          duration: context.reduceMotion ? Duration.zero : NeoMotion.press,
          constraints: BoxConstraints(minHeight: height, minWidth: expand ? double.infinity : 0),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s4),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(NeoRadius.m),
            border: Border.all(color: border),
          ),
          foregroundDecoration: state.focused
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(NeoRadius.m),
                  border: Border.all(color: c.focus, width: 2),
                )
              : null,
          child: Row(
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: text), const SizedBox(width: NeoSpace.s2)],
              Flexible(
                child: Text(label, style: style, overflow: TextOverflow.ellipsis, maxLines: 1),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A quiet text button in ink 2, such as "Send to voicemail".
class NeoTextButton extends StatelessWidget {
  const NeoTextButton({required this.label, super.key, this.icon, this.onPressed});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return NeoPressable(
      onPressed: onPressed,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: NeoSize.touch),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s3),
        decoration: BoxDecoration(
          color: state.pressed ? c.pressed : null,
          borderRadius: BorderRadius.circular(NeoRadius.m),
          border: focusRing(context, state),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: c.ink2), const SizedBox(width: NeoSpace.s2)],
            Flexible(
              child: Text(
                label,
                style: NeoText.bodyStrong.copyWith(color: state.enabled ? c.ink2 : c.ink3),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A round icon button with a 44 px target: the gear, back and close.
class NeoIconButton extends StatelessWidget {
  const NeoIconButton({
    required this.icon,
    required this.label,
    super.key,
    this.onPressed,
    this.outline = false,
    this.on,
    this.color,
  });

  final IconData icon;

  /// What a screen reader says; there is no visible text.
  final String label;
  final VoidCallback? onPressed;

  /// A hairline ring around it (Call in a row, Send).
  final bool outline;

  /// Toggle state: filled with ink when on (Favourites only).
  final bool? on;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return NeoPressable(
      onPressed: onPressed,
      semanticLabel: label,
      toggled: on,
      builder: (context, state) {
        final filled = on ?? false;
        final fg = !state.enabled ? c.ink3 : (filled && outline ? c.inverse : color ?? c.ink);
        return Tooltip(
          message: label,
          excludeFromSemantics: true,
          child: AnimatedContainer(
            duration: context.reduceMotion ? Duration.zero : NeoMotion.fill,
            width: NeoSize.touch,
            height: NeoSize.touch,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: outline ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: outline ? null : BorderRadius.circular(NeoRadius.m),
              color: filled
                  ? (outline ? c.ink : c.fill)
                  : state.pressed
                  ? c.pressed
                  : null,
              border: outline ? Border.all(color: filled ? c.ink : c.lineStrong) : null,
            ),
            foregroundDecoration: state.focused
                ? BoxDecoration(
                    shape: outline ? BoxShape.circle : BoxShape.rectangle,
                    borderRadius: outline ? null : BorderRadius.circular(NeoRadius.m),
                    border: Border.all(color: c.focus, width: 2),
                  )
                : null,
            child: Icon(icon, size: 24, color: fg),
          ),
        );
      },
    );
  }
}

/// The dial pad's Call button: lime, 56 high by default, as wide as the key
/// grid. The only lime fill on its screen.
class CallButton extends StatelessWidget {
  const CallButton({
    required this.label,
    super.key,
    this.onPressed,
    this.semanticLabel,
    this.width,
    this.height = NeoSize.callButton,
  });

  final String label;

  /// The longer sentence a screen reader says ("Call Lea Brandt").
  final String? semanticLabel;
  final VoidCallback? onPressed;

  /// Defaults to the width of the key grid.
  final double? width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return NeoPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      pressScale: NeoMotion.pressScale,
      builder: (context, state) {
        final fill = !state.enabled
            ? c.fill
            : state.pressed
            ? c.limePressed
            : c.lime;
        final fg = state.enabled ? c.onLime : c.ink3;
        return AnimatedContainer(
          duration: context.reduceMotion ? Duration.zero : NeoMotion.press,
          width: width ?? NeoSize.key * 3 + 64,
          height: height,
          padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s3),
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(NeoRadius.round)),
          foregroundDecoration: state.focused
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(NeoRadius.round),
                  border: Border.all(color: c.focus, width: 2),
                )
              : null,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.call, size: 24, color: fg),
              const SizedBox(width: NeoSpace.s2),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  style: NeoText.primaryButton.copyWith(color: fg),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Hang up: red, 56 high by default, the full width of the call area. Never
/// hidden and never moved, also while the call reconnects.
class HangUpButton extends StatelessWidget {
  const HangUpButton({required this.label, super.key, this.onPressed, this.height = NeoSize.callButton});

  final String label;
  final VoidCallback? onPressed;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return NeoPressable(
      onPressed: onPressed,
      pressScale: NeoMotion.pressScale,
      builder: (context, state) => AnimatedContainer(
        duration: context.reduceMotion ? Duration.zero : NeoMotion.press,
        width: double.infinity,
        height: height,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s3),
        decoration: BoxDecoration(
          color: state.pressed ? c.redPressed : c.red,
          borderRadius: BorderRadius.circular(NeoRadius.round),
        ),
        foregroundDecoration: state.focused
            ? BoxDecoration(
                borderRadius: BorderRadius.circular(NeoRadius.round),
                border: Border.all(color: c.focus, width: 2),
              )
            : null,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.call_end, size: 24, color: c.onRed),
            const SizedBox(width: NeoSpace.s2),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                style: NeoText.primaryButton.copyWith(color: c.onRed),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Which strong colour a call action has.
enum CallTone {
  /// Starts or picks up a call: Answer, Hold and answer, Resume.
  lime,

  /// Ends a call: Decline, Hang up.
  red,
}

/// Answer and Decline on the incoming call: 72 px round by default with a
/// label under it.
class RoundCallAction extends StatelessWidget {
  const RoundCallAction({
    required this.label,
    required this.tone,
    super.key,
    this.onPressed,
    this.size = NeoSize.answer,
  });

  final String label;
  final CallTone tone;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final lime = tone == CallTone.lime;
    final iconSize = (28 * size / NeoSize.answer).clamp(24.0, 34.0);
    return NeoPressable(
      onPressed: onPressed,
      builder: (context, state) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedScale(
            scale: state.pressed ? NeoMotion.pressScale : 1,
            duration: context.reduceMotion ? Duration.zero : NeoMotion.press,
            child: Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: lime ? (state.pressed ? c.limePressed : c.lime) : (state.pressed ? c.redPressed : c.red),
              ),
              foregroundDecoration: state.focused
                  ? BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: c.focus, width: 2),
                    )
                  : null,
              child: Icon(lime ? Icons.call : Icons.call_end, size: iconSize, color: lime ? c.onLime : c.onRed),
            ),
          ),
          const SizedBox(height: NeoSpace.s2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: NeoText.bodyStrong.copyWith(color: c.ink),
          ),
        ],
      ),
    );
  }
}

/// A round-ended filled button for a call action next to other content:
/// "Hold and answer", "Decline" on a second call, "Resume".
class CallPillButton extends StatelessWidget {
  const CallPillButton({
    required this.label,
    required this.icon,
    required this.tone,
    super.key,
    this.onPressed,
    this.height = NeoSize.touch,
    this.minWidth = 0,
  });

  final String label;
  final IconData icon;
  final CallTone tone;
  final VoidCallback? onPressed;
  final double height;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final lime = tone == CallTone.lime;
    return NeoPressable(
      onPressed: onPressed,
      pressScale: NeoMotion.pressScale,
      builder: (context, state) {
        final fill = lime ? (state.pressed ? c.limePressed : c.lime) : (state.pressed ? c.redPressed : c.red);
        final fg = lime ? c.onLime : c.onRed;
        return Container(
          constraints: BoxConstraints(minHeight: height, minWidth: minWidth),
          padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s4),
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(NeoRadius.round)),
          foregroundDecoration: state.focused
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(NeoRadius.round),
                  border: Border.all(color: c.focus, width: 2),
                )
              : null,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 20, color: fg),
              const SizedBox(width: NeoSpace.s2),
              Flexible(
                child: Text(
                  label,
                  style: NeoText.bodyStrong.copyWith(color: fg, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
