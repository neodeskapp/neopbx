import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'status_repository.dart';

/// The status's name in the person's language.
String statusLabel(AppLocalizations l10n, String id) => switch (id) {
  'available' => l10n.statusAvailable,
  'away' => l10n.statusAway,
  'dnd' => l10n.statusDnd,
  _ => id,
};

String? statusDetail(AppLocalizations l10n, String id) => switch (id) {
  'available' => l10n.statusAvailableDetail,
  'away' => l10n.statusAwayDetail,
  'dnd' => l10n.statusDndDetail,
  _ => null,
};

/// The status button on the dial pad; it opens the status sheet.
class StatusPickerButton extends ConsumerWidget {
  const StatusPickerButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final status = ref.watch(myStatusProvider).value;
    if (status == null) return const SizedBox(height: NeoSize.touch);
    final (current, choices) = status;
    final kind = choices.where((c) => c.id == current).firstOrNull?.kind ?? PresenceKind.available;
    final label = statusLabel(l10n, current);
    return Builder(
      builder: (anchor) => StatusButton(
        kind: kind,
        label: label,
        semanticLabel: l10n.statusChange(label),
        onPressed: () => showStatusSheet(context, ref, anchor: anchor),
      ),
    );
  }
}

/// Opens the status sheet; a choice is set at once.
Future<void> showStatusSheet(BuildContext context, WidgetRef ref, {BuildContext? anchor}) => showNeoSheet<void>(
  context: context,
  anchor: anchor,
  builder: (context, bottom) => Consumer(
    builder: (context, ref, _) {
      final l10n = context.l10n;
      final status = ref.watch(myStatusProvider).value;
      if (status == null) return const SizedBox.shrink();
      return StatusPicker(
        bottom: bottom,
        title: l10n.statusTitle,
        doneLabel: l10n.commonDone,
        selected: status.$1,
        options: [
          for (final c in status.$2)
            StatusOption(id: c.id, kind: c.kind, label: statusLabel(l10n, c.id), detail: statusDetail(l10n, c.id)),
        ],
        onSelected: (id) => ref.read(myStatusProvider.notifier).set(id),
      );
    },
  ),
);
