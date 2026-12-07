import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';

/// Numeric unread count pill styled in Quiet's ink on inverse.
class VoicemailCountPill extends StatelessWidget {
  const VoicemailCountPill({required this.count, super.key, this.semanticLabel});

  final int count;
  final String? semanticLabel;

  static String formatCount(int count) => count > 99 ? '99+' : '$count';

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();
    final c = context.neo;
    final text = formatCount(count);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: DecoratedBox(
        decoration: BoxDecoration(color: c.ink, borderRadius: BorderRadius.circular(NeoRadius.round)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Text(
                text,
                maxLines: 1,
                textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.25),
                style: NeoText.caption.copyWith(color: c.inverse, fontWeight: FontWeight.w600, height: 1.2),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Overlays a live new-message count on the Voicemail slot of [NeoTabBar]
/// without altering `lib/design/widgets/bars.dart`. When [unreadCount] is 0,
/// [child] is returned unchanged.
class VoicemailTabBarBadge extends StatelessWidget {
  const VoicemailTabBarBadge({
    required this.tabCount,
    required this.tabIndex,
    required this.unreadCount,
    required this.semanticLabel,
    required this.child,
    super.key,
  });

  final int tabCount;
  final int tabIndex;
  final int unreadCount;
  final String semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (unreadCount <= 0) return child;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: IgnorePointer(
            child: Padding(
              padding: EdgeInsets.only(
                left: NeoSpace.s2,
                right: NeoSpace.s2,
                top: 4,
                bottom: NeoSpace.s1 + MediaQuery.viewPaddingOf(context).bottom,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < tabCount; i++)
                    Expanded(
                      child: i == tabIndex
                          ? Align(
                              alignment: Alignment.topCenter,
                              child: Transform.translate(
                                offset: Offset(isRtl ? -16 : 16, 0),
                                child: VoicemailCountPill(
                                  key: const Key('voicemail_tab_badge'),
                                  count: unreadCount,
                                  semanticLabel: semanticLabel,
                                ),
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
