import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/platform/desktop_platform.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../calls/call_providers.dart';
import '../dialpad/dial_controller.dart';
import '../dialpad/number_format.dart';
import 'desktop_link.dart';
import 'strip/strip_state.dart';

/// Asks what to do with a phone link from another program. A link comes
/// from any web page or document, so it never calls without the person's
/// click: Call, or Put in dial pad to look at it first. Emergency numbers go
/// the way a typed one goes (the call service's own check); the sheet says
/// that the number is one, and no button has the focus.
///
/// One link is asked at a time: a link that arrives while the person is
/// asked about another is dropped, so no new number slides in under a
/// click meant for the one they read.
Future<void> showPhoneLinkSheet(BuildContext context, PhoneLink link) async {
  final asking = _asking;
  if (asking != null ? asking.mounted : _opening) return;
  _opening = true;
  _asking = null;
  try {
    await _showPhoneLinkSheet(context, link);
  } finally {
    _opening = false;
    _asking = null;
  }
}

/// A sheet is on its way (its first frame is not built yet).
bool _opening = false;

/// The sheet that asks now; a sheet taken away without an answer (the app
/// went elsewhere) is no longer mounted and asks nothing.
BuildContext? _asking;

Future<void> _showPhoneLinkSheet(BuildContext context, PhoneLink link) async {
  final l10n = context.l10n;
  final ref = ProviderScope.containerOf(context, listen: false);
  final signedIn = ref.read(activeSystemProvider)?.signedIn ?? false;
  // An emergency number is said as such (#1184), and no button has the
  // focus, so Enter alone places no call.
  String? emergency;
  if (signedIn) {
    try {
      emergency = await ref.read(emergencyNumberProvider)(link.number).timeout(const Duration(seconds: 2));
    } on Object {
      emergency = null;
    }
  }
  if (!context.mounted) return;
  return showNeoSheet<void>(
    context: context,
    builder: (sheetContext, bottom) {
      _asking = sheetContext;
      final c = sheetContext.neo;
      final height = bottom ? 48.0 : 44.0;
      if (!signedIn) {
        return NeoSheet(
          key: const ValueKey('phone-link-sheet'),
          title: l10n.desktopLinkTitle,
          bottom: bottom,
          body: Text(l10n.desktopLinkNoSystem, style: NeoText.body.copyWith(color: c.ink)),
          actions: [NeoButton(label: l10n.close, height: height, onPressed: () => Navigator.of(sheetContext).pop())],
        );
      }
      return NeoSheet(
        key: const ValueKey('phone-link-sheet'),
        title: l10n.desktopLinkTitle,
        bottom: bottom,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SelectableText(
              formatNumber(link.number),
              textDirection: TextDirection.ltr,
              style: NeoText.pageTitle.copyWith(color: c.ink),
            ),
            const SizedBox(height: NeoSpace.s1),
            Text(l10n.desktopLinkFrom('${link.scheme}:'), style: NeoText.caption.copyWith(color: c.ink2)),
            if (emergency != null) ...[
              const SizedBox(height: NeoSpace.s3),
              Text(
                l10n.desktopLinkEmergency,
                key: const ValueKey('phone-link-emergency'),
                style: NeoText.body.copyWith(color: c.ink, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
        actions: [
          NeoButton(
            label: l10n.desktopLinkPrefill,
            height: height,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              ref.read(dialProvider.notifier)
                ..clear()
                ..type(link.number);
              if (isDesktopPlatform) {
                // The desktop's field is the strip's.
                ref.read(stripProvider.notifier).type(link.number);
              } else {
                GoRouter.of(context).go('/dial');
              }
            },
          ),
          NeoButton(
            key: const ValueKey('phone-link-call'),
            label: l10n.call,
            icon: NeoIcons.call,
            kind: NeoButtonKind.lime,
            height: height,
            onPressed: () {
              Navigator.of(sheetContext).pop();
              unawaited(ref.read(callStarterProvider).call(link.number));
            },
          ),
        ],
      );
    },
  );
}
