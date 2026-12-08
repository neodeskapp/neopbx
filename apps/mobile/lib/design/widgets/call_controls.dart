import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'pressable.dart';

/// A round call control, 64 px by default, with a 12 px label under it. Its
/// on-state (muted, held, recording) fills it with ink and reverses the icon
/// in 120 ms.
class CallControl extends StatelessWidget {
  const CallControl({
    required this.icon,
    required this.label,
    super.key,
    this.onPressed,
    this.on,
    this.labelWidget,
    this.size = NeoSize.control,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  /// Null for a control without an on-state (Keypad, Transfer).
  final bool? on;

  /// Replaces the label, such as the record dot with its timer.
  final Widget? labelWidget;

  /// Diameter of the round button; scales with the screen size on call screens.
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final isOn = on ?? false;
    final iconSize = (24 * size / NeoSize.control).clamp(20.0, 30.0);
    return NeoPressable(
      onPressed: onPressed,
      semanticLabel: label,
      toggled: on,
      builder: (context, state) {
        final duration = context.reduceMotion ? Duration.zero : NeoMotion.fill;
        return Opacity(
          opacity: state.enabled ? 1 : 0.38,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedScale(
                scale: state.pressed ? 0.95 : 1,
                duration: context.reduceMotion ? Duration.zero : NeoMotion.press,
                child: SizedBox(
                  width: size,
                  height: size,
                  child: AnimatedContainer(
                    duration: duration,
                    curve: NeoMotion.easeOut,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isOn ? c.ink : (state.pressed ? c.pressed : Colors.transparent),
                      border: Border.all(color: isOn ? c.ink : c.lineStrong),
                    ),
                    foregroundDecoration: state.focused
                        ? BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: c.focus, width: 2),
                          )
                        : null,
                    child: TweenAnimationBuilder<Color?>(
                      tween: ColorTween(end: isOn ? c.inverse : c.ink),
                      duration: duration,
                      builder: (context, color, _) => Icon(icon, size: iconSize, color: color),
                    ),
                  ),
                ),
              ),
              SizedBox(height: size < 56 ? NeoSpace.s1 : NeoSpace.s2),
              labelWidget ??
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: NeoText.caption.copyWith(
                      color: isOn ? c.ink : c.ink2,
                      fontWeight: isOn ? FontWeight.w500 : FontWeight.w400,
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}

/// The record control's label while recording: the red dot and its timer.
class RecordingLabel extends StatelessWidget {
  const RecordingLabel({required this.time, super.key});

  /// "00:12".
  final String time;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: c.red, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            time,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: NeoText.caption.copyWith(color: c.ink, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

/// The call quality as four bars: ink 2 when the call is good, two amber
/// bars when it is weak. Amber appears only when a call goes bad.
class QualityBars extends StatelessWidget {
  const QualityBars({required this.weak, required this.semanticLabel, super.key});

  final bool weak;

  /// "Good connection" or "Weak connection".
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return Semantics(
      label: semanticLabel,
      image: true,
      child: SizedBox(
        height: 14,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 2),
              Container(
                width: 3,
                height: 5.0 + 3 * i,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  color: weak ? (i < 2 ? c.amber : c.lineStrong) : c.ink2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
