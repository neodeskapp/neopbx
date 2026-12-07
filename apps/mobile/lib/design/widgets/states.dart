import 'package:material_ui/material_ui.dart';

import '../theme.dart';

/// The round 72 px mark of an empty or blocked state.
class StateMark extends StatelessWidget {
  const StateMark({required this.icon, super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: NeoSize.avatarCall,
      height: NeoSize.avatarCall,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: context.neo.lineStrong),
      ),
      child: Icon(icon, size: 30, color: context.neo.ink2),
    ),
  );
}

/// A designed empty state: the mark, a title, a sentence and an optional
/// action. "No calls yet" on Recent, and the like.
class EmptyState extends StatelessWidget {
  const EmptyState({required this.icon, required this.title, required this.text, super.key, this.action});

  final IconData icon;
  final String title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NeoSpace.s5, vertical: NeoSpace.s7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StateMark(icon: icon),
          const SizedBox(height: NeoSpace.s3 + NeoSpace.s2),
          Semantics(
            header: true,
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: NeoText.pageTitle.copyWith(color: c.ink),
            ),
          ),
          const SizedBox(height: NeoSpace.s3),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: NeoText.body.copyWith(color: c.ink2),
            ),
          ),
          if (action != null) ...[const SizedBox(height: NeoSpace.s3), action!],
        ],
      ),
    );
  }
}

/// A page title in Funnel Display, 24 px.
class PageTitle extends StatelessWidget {
  const PageTitle(this.text, {super.key, this.subtitle});

  final String text;
  final Widget? subtitle;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(
        header: true,
        child: Text(text, style: NeoText.pageTitle.copyWith(color: context.neo.ink)),
      ),
      if (subtitle != null)
        Padding(
          padding: const EdgeInsets.only(top: NeoSpace.s1),
          child: DefaultTextStyle.merge(
            style: NeoText.body.copyWith(color: context.neo.ink2),
            child: subtitle!,
          ),
        ),
    ],
  );
}

/// A text field of the design: hairline, radius 12, 44 high, an optional
/// icon at the start.
class NeoTextField extends StatelessWidget {
  const NeoTextField({
    required this.label,
    super.key,
    this.controller,
    this.icon,
    this.hint,
    this.obscure = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.onChanged,
    this.enabled = true,
    this.autofocus = false,
    this.errorText,
    this.fieldKey,
    this.textDirection,
  });

  /// The visible label above the field, also what a screen reader says.
  final String label;
  final TextEditingController? controller;
  final IconData? icon;
  final String? hint;
  final bool obscure;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final bool autofocus;

  /// A sentence under the field when its value was refused.
  final String? errorText;
  final Key? fieldKey;

  /// Addresses and codes read left to right in every language.
  final TextDirection? textDirection;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(NeoRadius.m),
      borderSide: BorderSide(color: errorText == null ? c.lineStrong : c.red),
    );
    final field = MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: NeoSpace.s1),
            child: Text(label, style: NeoText.bodyStrong.copyWith(color: c.ink)),
          ),
          TextField(
            key: fieldKey,
            controller: controller,
            obscureText: obscure,
            enabled: enabled,
            autofocus: autofocus,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            autofillHints: autofillHints,
            onSubmitted: onSubmitted,
            onChanged: onChanged,
            autocorrect: false,
            enableSuggestions:
                !obscure && keyboardType != TextInputType.url && keyboardType != TextInputType.visiblePassword,
            textDirection: textDirection,
            style: NeoText.rowTitle.copyWith(color: c.ink, fontWeight: FontWeight.w400),
            cursorColor: c.ink,
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: NeoText.rowTitle.copyWith(color: c.ink3, fontWeight: FontWeight.w400),
              isDense: true,
              filled: true,
              fillColor: c.bg,
              prefixIcon: icon == null ? null : Icon(icon, size: 20, color: c.ink2),
              contentPadding: const EdgeInsets.symmetric(horizontal: NeoSpace.s3, vertical: 12),
              border: border,
              enabledBorder: border,
              disabledBorder: border.copyWith(borderSide: BorderSide(color: c.line)),
              focusedBorder: border.copyWith(borderSide: BorderSide(color: c.focus, width: 2)),
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        field,
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: NeoSpace.s1),
            child: Semantics(
              liveRegion: true,
              child: Text(errorText!, style: NeoText.body.copyWith(color: c.red)),
            ),
          ),
      ],
    );
  }
}

/// A sentence that says what went wrong, in a hairline box.
class NoticeBox extends StatelessWidget {
  const NoticeBox({required this.text, super.key, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(NeoSpace.s3),
        decoration: BoxDecoration(
          border: Border.all(color: c.lineStrong),
          borderRadius: BorderRadius.circular(NeoRadius.m),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: c.ink2), const SizedBox(width: NeoSpace.s2)],
            Expanded(
              child: Text(text, style: NeoText.body.copyWith(color: c.ink)),
            ),
          ],
        ),
      ),
    );
  }
}
