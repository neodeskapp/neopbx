import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';

/// Recent calls. The screens workstream fills it with the call journal; it
/// shows its designed empty state until then.
class RecentScreen extends ConsumerWidget {
  const RecentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tablet = NeoLayout.of(context).isTablet;
    return TabPage(
      child: EmptyState(
        icon: NeoIcons.recent,
        title: l10n.recentEmptyTitle,
        text: l10n.recentEmptyText,
        // On a tablet the dial pad is always beside the list.
        action: tablet ? null : NeoButton(label: l10n.recentOpenDialPad, onPressed: () => context.go('/dial')),
      ),
    );
  }
}

/// The frame of a tab's page: scrolls, keeps 24 px from the edges.
class TabPage extends StatelessWidget {
  const TabPage({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s5),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight, minWidth: double.infinity),
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
}
