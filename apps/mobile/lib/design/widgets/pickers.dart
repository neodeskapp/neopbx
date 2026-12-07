import 'package:material_ui/material_ui.dart';

import '../icons.dart';
import 'avatar.dart';
import 'buttons.dart';
import 'rows.dart';
import 'sheet.dart';

/// A status the person can choose.
@immutable
class StatusOption {
  const StatusOption({required this.id, required this.kind, required this.label, this.detail});

  final String id;
  final PresenceKind kind;

  /// "Available".
  final String label;

  /// "Calls ring on all your devices".
  final String? detail;
}

/// The status sheet: the statuses as radio rows with their marks, and Done.
class StatusPicker extends StatelessWidget {
  const StatusPicker({
    required this.title,
    required this.doneLabel,
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
    this.bottom = true,
  });

  final String title;
  final String doneLabel;
  final List<StatusOption> options;
  final String selected;
  final ValueChanged<String> onSelected;
  final bool bottom;

  @override
  Widget build(BuildContext context) => NeoSheet(
    title: title,
    bottom: bottom,
    body: Semantics(
      container: true,
      label: title,
      child: Column(
        children: [
          const Hairline(),
          for (final option in options)
            OptionRow(
              leading: PresenceMark(kind: option.kind),
              title: option.label,
              subtitle: option.detail,
              selected: option.id == selected,
              onPressed: () => onSelected(option.id),
            ),
        ],
      ),
    ),
    actions: [
      NeoButton(
        label: doneLabel,
        kind: NeoButtonKind.primary,
        height: bottom ? 48 : 44,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}

/// A phone system in the switcher.
@immutable
class PhoneSystemOption {
  const PhoneSystemOption({required this.id, required this.name, required this.detail});

  final String id;

  /// "Fernhill IT".
  final String name;

  /// "Clara Fernhill, extension 200".
  final String detail;
}

/// The phone system sheet: the person's phone systems, Add a phone system
/// and Done.
class PhoneSystemPicker extends StatelessWidget {
  const PhoneSystemPicker({
    required this.title,
    required this.doneLabel,
    required this.addLabel,
    required this.options,
    required this.selected,
    required this.onSelected,
    required this.onAdd,
    super.key,
    this.bottom = true,
  });

  final String title;
  final String doneLabel;
  final String addLabel;
  final List<PhoneSystemOption> options;
  final String? selected;
  final ValueChanged<String> onSelected;
  final VoidCallback onAdd;
  final bool bottom;

  @override
  Widget build(BuildContext context) => NeoSheet(
    title: title,
    bottom: bottom,
    body: Semantics(
      container: true,
      label: title,
      child: Column(
        children: [
          const Hairline(),
          for (final option in options)
            OptionRow(
              title: option.name,
              subtitle: option.detail,
              selected: option.id == selected,
              onPressed: () => onSelected(option.id),
            ),
        ],
      ),
    ),
    actions: [
      NeoButton(label: addLabel, icon: NeoIcons.plus, height: bottom ? 48 : 44, onPressed: onAdd),
      NeoButton(
        label: doneLabel,
        kind: NeoButtonKind.primary,
        height: bottom ? 48 : 44,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
    ],
  );
}
