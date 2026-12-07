import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/platform/app_permissions.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../calls/call_providers.dart';
import '../settings/no_microphone_view.dart';
import '../settings/settings_providers.dart';
import '../status/status_view.dart';
import 'dial_contacts.dart';
import 'dial_controller.dart';
import 'number_format.dart';

/// The start screen: the status, the typed number, up to three matches or
/// the redial row, the keys and the lime Call button.
class DialScreen extends ConsumerWidget {
  const DialScreen({super.key});

  /// Height of everything but the key grid in portrait.
  static const _fixed = 48.0 + 56 + 132 + 12 + NeoSize.callButton + 12 + NeoSpace.s4;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mic = ref.watch(permissionsProvider.select((p) => p.value?.microphone));
    if (mic == PermissionState.denied) {
      return NoMicrophonePermissionView(
        onOpenSettings: () => unawaited(ref.read(permissionsProvider.notifier).openAppSettings()),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final landscape = width >= 520 && width > height && height < 560;
        final keyForWidth = (width - 2 * NeoSpace.s5) / (3 + 64 / NeoSize.key);
        if (!landscape) {
          final keyForHeight = (height - _fixed - NeoSize.touch) / (4 + 48 / NeoSize.key);
          final keySize = math.max(48.0, math.min(NeoSize.key, math.min(keyForWidth, keyForHeight)));
          return _DialKeyboard(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: height),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, 0, NeoSpace.s5, NeoSpace.s4),
                  child: Column(
                    children: [
                      const _DialTop(),
                      const _Display(),
                      const SizedBox(height: NeoSpace.s1),
                      const SizedBox(height: 132, child: _Assist()),
                      const SizedBox(height: NeoSpace.s2),
                      _Keys(keySize: keySize),
                      const SizedBox(height: NeoSpace.s3),
                      _Call(width: DialPad.gridWidth(keySize)),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        // A phone on its side: the number and matches on the start side, the
        // keys on the end side.
        final keySize = math.max(
          40.0,
          math.min(NeoSize.key, (height - NeoSize.touch - NeoSpace.s4) / (4 + 48 / NeoSize.key)),
        );
        return _DialKeyboard(
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, 0, NeoSpace.s5, NeoSpace.s2),
            child: Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const _DialTop(),
                        const _Display(),
                        const SizedBox(height: 132, child: _Assist()),
                        _Call(width: math.min(DialPad.gridWidth(NeoSize.key), width / 2 - NeoSpace.s6)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: NeoSpace.s5),
                Center(child: _Keys(keySize: keySize)),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Digits, Backspace and Enter from a hardware keyboard (tablets, the
/// emulator), and letters for a name.
class _DialKeyboard extends ConsumerWidget {
  const _DialKeyboard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Focus(
    autofocus: true,
    onKeyEvent: (node, event) {
      if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
      final dial = ref.read(dialProvider.notifier);
      if (event.logicalKey == LogicalKeyboardKey.backspace) {
        dial.erase();
        return KeyEventResult.handled;
      }
      if (event.logicalKey == LogicalKeyboardKey.enter || event.logicalKey == LogicalKeyboardKey.numpadEnter) {
        unawaited(placeCall(ref));
        return KeyEventResult.handled;
      }
      final c = event.character;
      if (c == null || c.isEmpty) return KeyEventResult.ignored;
      if (RegExp(r'^[\d*#+]$').hasMatch(c)) {
        dial.key(c);
        return KeyEventResult.handled;
      }
      if (RegExp(r'^\p{L}$|^ $', unicode: true).hasMatch(c)) {
        dial.type(c);
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    },
    child: child,
  );
}

/// What the Call button does: with nothing typed it fills in the redial
/// number; with a name typed it calls the best match; else the number.
Future<void> placeCall(WidgetRef ref) async {
  final dial = ref.read(dialProvider);
  if (dial.isEmpty) {
    final redial = await ref.read(lastDialledProvider.future);
    if (redial != null) ref.read(dialProvider.notifier).paste(redial.number);
    return;
  }
  final matches = await ref.read(dialMatchesProvider.future);
  final best = matches.firstOrNull;
  final String target;
  if (dial.hasLetters) {
    if (best == null) return;
    target = best.number;
  } else {
    target = best != null && sameNumber(best.number, dial.typed) ? best.number : dialDigits(dial.typed);
  }
  await ref.read(callStarterProvider).call(target);
}

class _DialTop extends ConsumerWidget {
  const _DialTop();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final extension = ref.watch(activeSystemProvider.select((s) => s?.extension ?? ''));
    return SizedBox(
      height: 48,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Transform.translate(
              offset: Offset((Directionality.of(context) == TextDirection.rtl ? 1 : -1) * NeoSpace.s2, 0),
              child: const StatusPickerButton(),
            ),
          ),
          if (extension.isNotEmpty) ...[
            const SizedBox(width: NeoSpace.s2),
            Text(context.l10n.dialExtension(extension), style: NeoText.caption.copyWith(color: context.neo.ink2)),
          ],
        ],
      ),
    );
  }
}

class _Display extends ConsumerWidget {
  const _Display();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shown = ref.watch(dialProvider.select((s) => s.shown));
    return SizedBox(
      height: 56,
      child: Center(
        child: TypedNumber(
          text: shown,
          placeholder: context.l10n.dialPlaceholder,
          emptyLabel: context.l10n.dialNothingTyped,
        ),
      ),
    );
  }
}

/// Up to three matches while typing, the redial row while nothing is typed.
class _Assist extends ConsumerWidget {
  const _Assist();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final typed = ref.watch(dialProvider.select((s) => s.typed));
    if (typed.isEmpty) {
      final redial = ref.watch(lastDialledProvider).value;
      if (redial == null) return const SizedBox.shrink();
      return Align(
        alignment: Alignment.topCenter,
        child: MatchRow(
          contact: redial,
          redial: true,
          semanticLabel: l10n.dialCallAgain(redial.name, redial.extension ?? formatNumber(redial.number)),
          onPressed: () => ref.read(callStarterProvider).call(redial.number),
        ),
      );
    }
    final matches = ref.watch(dialMatchesProvider).value ?? const <DialContact>[];
    return Column(
      children: [
        for (var i = 0; i < matches.length; i++)
          MatchRow(
            contact: matches[i],
            best: i == 0,
            semanticLabel: l10n.dialCallTarget(matches[i].name),
            onPressed: () => ref.read(callStarterProvider).call(matches[i].number),
          ),
      ],
    );
  }
}

/// A match under the typed number: the presence mark, the name and the
/// number. The best one sits on the fill colour.
class MatchRow extends StatelessWidget {
  const MatchRow({
    required this.contact,
    required this.semanticLabel,
    super.key,
    this.best = false,
    this.redial = false,
    this.onPressed,
  });

  final DialContact contact;
  final String semanticLabel;
  final bool best;
  final bool redial;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final number = contact.extension ?? formatNumber(contact.number);
    return NeoPressable(
      onPressed: onPressed,
      semanticLabel: semanticLabel,
      builder: (context, state) => Container(
        constraints: const BoxConstraints(minHeight: NeoSize.touch),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s3),
        decoration: BoxDecoration(
          color: state.pressed ? c.pressed : (best ? c.fill : null),
          borderRadius: BorderRadius.circular(NeoRadius.m),
          border: focusRing(context, state),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 16,
              child: Center(
                child: redial
                    ? Icon(NeoIcons.redial, size: 18, color: c.ink2)
                    : contact.presence == null
                    ? null
                    : PresenceMark(kind: contact.presence!),
              ),
            ),
            const SizedBox(width: NeoSpace.s3),
            Expanded(
              child: Text(
                contact.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: NeoText.rowTitle.copyWith(color: c.ink, fontWeight: redial ? FontWeight.w400 : FontWeight.w500),
              ),
            ),
            const SizedBox(width: NeoSpace.s3),
            Text(
              number,
              textDirection: TextDirection.ltr,
              style: NeoText.body.copyWith(color: c.ink2),
            ),
          ],
        ),
      ),
    );
  }
}

class _Keys extends ConsumerWidget {
  const _Keys({required this.keySize});

  final double keySize;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final empty = ref.watch(dialProvider.select((s) => s.isEmpty));
    final dial = ref.read(dialProvider.notifier);
    // The key grid is the same in every language: 1 2 3 from the left.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: DialPad(
        keySize: keySize,
        labels: DialPadLabels(star: l10n.dialStar, hash: l10n.dialHash, plus: l10n.dialPlus, erase: l10n.dialErase),
        onKey: dial.key,
        plusEnabled: empty,
        onErase: empty ? null : dial.erase,
        onClear: dial.clear,
      ),
    );
  }
}

class _Call extends ConsumerWidget {
  const _Call({required this.width});

  final double width;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final dial = ref.watch(dialProvider);
    final best = ref.watch(dialMatchesProvider).value?.firstOrNull;
    final redial = ref.watch(lastDialledProvider).value;
    final disabled = dial.hasLetters && best == null;
    final String label;
    if (dial.isEmpty) {
      label = redial == null ? l10n.call : l10n.dialFillsIn(redial.name);
    } else if (best != null && (dial.hasLetters || sameNumber(best.number, dial.typed))) {
      label = l10n.dialCallTarget(best.name);
    } else {
      label = l10n.dialCallTarget(dial.shown);
    }
    return CallButton(
      label: l10n.call,
      semanticLabel: label,
      width: width,
      onPressed: disabled ? null : () => placeCall(ref),
    );
  }
}
