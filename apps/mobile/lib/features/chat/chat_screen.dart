import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../recent/recent_screen.dart';

/// Conversations. The screens workstream fills it; it shows its designed
/// empty state until then.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) => TabPage(
    child: EmptyState(icon: NeoIcons.chat, title: context.l10n.chatEmptyTitle, text: context.l10n.chatEmptyText),
  );
}
