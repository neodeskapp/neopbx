import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../recent/recent_screen.dart';

/// Voicemail. The screens workstream fills it; it shows its designed empty
/// state until then.
class VoicemailScreen extends StatelessWidget {
  const VoicemailScreen({super.key});

  @override
  Widget build(BuildContext context) => TabPage(
    child: EmptyState(
      icon: NeoIcons.voicemail,
      title: context.l10n.voicemailEmptyTitle,
      text: context.l10n.voicemailEmptyText,
    ),
  );
}
