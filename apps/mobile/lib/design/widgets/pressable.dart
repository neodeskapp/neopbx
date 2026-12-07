import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// Builds a control's look for its current interaction state.
typedef PressableBuilder = Widget Function(BuildContext context, PressState state);

/// Where a pressable control is in its interaction.
@immutable
class PressState {
  const PressState({required this.pressed, required this.focused, required this.enabled});

  /// A finger or the pointer holds it down.
  final bool pressed;

  /// It has the keyboard focus and the focus ring shows.
  final bool focused;

  final bool enabled;
}

/// The one base of every tappable control in the design: tap, long press,
/// keyboard activation, the focus ring, the press scale and the semantics a
/// screen reader reads. No ripple: the design shows a press by scale and fill.
class NeoPressable extends StatefulWidget {
  const NeoPressable({
    required this.builder,
    super.key,
    this.onPressed,
    this.onLongPress,
    this.semanticLabel,
    this.semanticHint,
    this.toggled,
    this.selected,
    this.checked,
    this.inMutuallyExclusiveGroup = false,
    this.pressScale = 1,
    this.focusNode,
    this.autofocus = false,
  });

  final PressableBuilder builder;
  final VoidCallback? onPressed;
  final VoidCallback? onLongPress;

  /// Replaces what the control's texts would say; null reads the texts.
  final String? semanticLabel;
  final String? semanticHint;

  /// A switch or an on-state control (mute, hold): read as on or off.
  final bool? toggled;

  /// The current tab or the chosen row.
  final bool? selected;

  /// A radio option.
  final bool? checked;
  final bool inMutuallyExclusiveGroup;

  /// The scale while pressed, such as 0.97 for the Call button.
  final double pressScale;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<NeoPressable> createState() => _NeoPressableState();
}

class _NeoPressableState extends State<NeoPressable> {
  bool _pressed = false;
  bool _focused = false;

  bool get _enabled => widget.onPressed != null || widget.onLongPress != null;

  void _setPressed(bool value) {
    if (_pressed != value && mounted) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _enabled;
    final state = PressState(pressed: _pressed && enabled, focused: _focused, enabled: enabled);
    final scale = state.pressed ? widget.pressScale : 1.0;
    Widget child = widget.builder(context, state);
    if (widget.pressScale != 1) {
      child = AnimatedScale(
        scale: scale,
        duration: context.reduceMotion ? Duration.zero : NeoMotion.press,
        curve: NeoMotion.easeOut,
        child: child,
      );
    }
    child = GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapUp: enabled ? (_) => _setPressed(false) : null,
      onTapCancel: () => _setPressed(false),
      onTap: widget.onPressed,
      onLongPress: widget.onLongPress == null
          ? null
          : () {
              _setPressed(false);
              widget.onLongPress!();
            },
      child: child,
    );
    child = FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      mouseCursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onShowFocusHighlight: (value) => setState(() => _focused = value),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.onPressed?.call();
            return null;
          },
        ),
      },
      child: child,
    );
    final semantics = Semantics(
      container: true,
      button: widget.checked == null && widget.toggled == null,
      enabled: enabled,
      toggled: widget.toggled,
      selected: widget.selected,
      checked: widget.checked,
      inMutuallyExclusiveGroup: widget.inMutuallyExclusiveGroup ? true : null,
      label: widget.semanticLabel,
      hint: widget.semanticHint,
      onTap: widget.onPressed,
      onLongPress: widget.onLongPress,
      excludeSemantics: widget.semanticLabel != null,
      child: widget.semanticLabel == null ? MergeSemantics(child: child) : child,
    );
    return semantics;
  }
}

/// The 2 px focus ring around a control with the keyboard focus.
BoxBorder? focusRing(BuildContext context, PressState state) =>
    state.focused ? Border.all(color: context.neo.focus, width: 2) : null;
