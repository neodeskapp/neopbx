import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../recent/recent_screen.dart';

/// The team with favourites and presence. The screens workstream fills it;
/// it shows its designed empty state until then.
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key});

  @override
  Widget build(BuildContext context) => TabPage(
    child: EmptyState(icon: NeoIcons.team, title: context.l10n.teamEmptyTitle, text: context.l10n.teamEmptyText),
  );
}
