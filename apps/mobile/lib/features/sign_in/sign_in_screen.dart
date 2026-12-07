import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';

/// Adding a phone system and signing in to it.
class SignInScreen extends StatelessWidget {
  const SignInScreen({super.key, this.systemId});

  /// Sign in again to this phone system; null adds a new one.
  final String? systemId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.neo.bg,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(NeoSpace.s5),
        children: [PageTitle(context.l10n.systemsAdd), Text(context.l10n.addText)],
      ),
    ),
  );
}
