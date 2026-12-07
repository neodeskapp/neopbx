import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_caller.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../dialpad/number_format.dart';
import 'recent_detail_screen.dart';
import 'recent_models.dart';
import 'recent_providers.dart';

/// Recent calls: the person's own call journal, filtered, grouped by day,
/// paginated, live on call end, with call detail on tap (or beside the list
/// on wide tablet screens).
class RecentScreen extends ConsumerWidget {
  const RecentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final tablet = NeoLayout.of(context).isTablet;
    final listAsync = ref.watch(recentListProvider);

    return listAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (err, _) {
        final forbidden = err is ApiException && err.status == 403;
        final detail = err is ApiException && err.message.trim().isNotEmpty ? err.message.trim() : null;
        return TabPage(
          child: EmptyState(
            icon: forbidden ? NeoIcons.lock : NeoIcons.problem,
            title: l10n.recentLoadFailed,
            text: forbidden ? (detail ?? '') : (detail ?? l10n.signInErrorUnknown),
            action: forbidden
                ? null
                : NeoButton(label: l10n.commonRetry, onPressed: () => ref.invalidate(recentListProvider)),
          ),
        );
      },
      data: (data) {
        if (data.noExtension) {
          return TabPage(
            child: EmptyState(icon: NeoIcons.recent, title: l10n.recentEmptyTitle, text: l10n.recentNoExtension),
          );
        }
        if (data.items.isEmpty) {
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
        return LayoutBuilder(
          builder: (context, constraints) {
            final split = constraints.maxWidth >= 600;
            final list = _RecentListPane(
              state: data,
              split: split,
              onSelect: (call) {
                unawaited(ref.read(missedCallsSeenProvider.notifier).markSeen());
                if (split) {
                  ref.read(recentListProvider.notifier).selectCall(call.id);
                } else {
                  context.push('/recent/${Uri.encodeComponent(call.id)}');
                }
              },
            );
            if (!split) return list;
            final selectedId = data.selectedId ?? data.filteredItems.firstOrNull?.id;
            return Row(
              children: [
                Expanded(flex: 5, child: list),
                VerticalDivider(width: 1, thickness: 1, color: context.neo.line),
                Expanded(
                  flex: 6,
                  child: selectedId == null
                      ? const SizedBox.shrink()
                      : RecentDetailView(
                          callId: selectedId,
                          embedded: true,
                          onClose: () => ref.read(recentListProvider.notifier).selectCall(null),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _RecentListPane extends ConsumerWidget {
  const _RecentListPane({required this.state, required this.split, required this.onSelect});

  final RecentListState state;
  final bool split;
  final ValueChanged<RecentCallItem> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.neo;
    final l10n = context.l10n;
    final now = ref.watch(recentNowProvider)();
    final items = state.filteredItems;
    final selectedId = split ? (state.selectedId ?? items.firstOrNull?.id) : null;
    final groups = _groupByDay(context, items, now);

    return NotificationListener<ScrollNotification>(
      onNotification: (notification) {
        if (state.hasMore &&
            !state.loadingMore &&
            notification.metrics.pixels >= notification.metrics.maxScrollExtent - 200) {
          unawaited(ref.read(recentListProvider.notifier).loadMore());
        }
        return false;
      },
      child: RefreshIndicator(
        color: c.ink,
        backgroundColor: c.raised,
        onRefresh: () async {
          await ref.read(recentListProvider.notifier).refresh();
          await ref.read(missedCallsSeenProvider.notifier).markSeen();
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, 0, NeoSpace.s5, NeoSpace.s7),
          children: [
            _LabeledFilterChips<RecentFilter>(
              values: RecentFilter.values,
              selected: state.filter,
              labelOf: (f) => switch (f) {
                RecentFilter.all => l10n.recentAll,
                RecentFilter.missed => l10n.recentMissed,
                RecentFilter.incoming => l10n.recentIncoming,
                RecentFilter.outgoing => l10n.recentOutgoing,
              },
              onChanged: (f) => unawaited(ref.read(recentListProvider.notifier).setFilter(f)),
            ),
            if (items.isEmpty)
              EmptyState(
                icon: NeoIcons.recent,
                title: _filteredEmptyText(l10n, state.filter),
                text: l10n.recentEmptyText,
              )
            else ...[
              for (final group in groups) ...[
                GroupLabel(group.label),
                const Hairline(),
                for (final call in group.items)
                  _RecentRow(call: call, selected: call.id == selectedId, onPressed: () => onSelect(call)),
              ],
            ],
            if (state.hasMore)
              Padding(
                padding: const EdgeInsets.only(top: NeoSpace.s4),
                child: Center(
                  child: state.loadingMore
                      ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2))
                      : NeoButton(
                          label: l10n.recentLoadMore,
                          onPressed: () => unawaited(ref.read(recentListProvider.notifier).loadMore()),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  static String _filteredEmptyText(AppLocalizations l10n, RecentFilter filter) => switch (filter) {
    RecentFilter.all => l10n.recentEmptyTitle,
    RecentFilter.missed => l10n.recentEmptyMissed,
    RecentFilter.incoming => l10n.recentEmptyIncoming,
    RecentFilter.outgoing => l10n.recentEmptyOutgoing,
  };

  static List<({String label, List<RecentCallItem> items})> _groupByDay(
    BuildContext context,
    List<RecentCallItem> items,
    DateTime now,
  ) {
    final l10n = context.l10n;
    final tag = Localizations.localeOf(context).toLanguageTag();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final map = <DateTime, List<RecentCallItem>>{};
    for (final item in items) {
      final key = DateTime(item.startedAt.year, item.startedAt.month, item.startedAt.day);
      map.putIfAbsent(key, () => []).add(item);
    }
    final out = <({String label, List<RecentCallItem> items})>[];
    for (final entry in map.entries) {
      final day = entry.key;
      final String label;
      if (day == today) {
        label = l10n.commonToday;
      } else if (day == yesterday) {
        label = l10n.commonYesterday;
      } else if (day.year == now.year) {
        label = intl.DateFormat.MMMd(tag).format(day);
      } else {
        label = intl.DateFormat.yMMMd(tag).format(day);
      }
      out.add((label: label, items: entry.value));
    }
    return out;
  }
}

class _RecentRow extends StatelessWidget {
  const _RecentRow({required this.call, required this.selected, required this.onPressed});

  final RecentCallItem call;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tag = Localizations.localeOf(context).toLanguageTag();
    final time = intl.DateFormat.Hm(tag).format(call.startedAt);
    final formattedNumber = call.number.isEmpty ? '' : formatNumber(call.number);
    final title = call.name.isNotEmpty
        ? call.name
        : (formattedNumber.isNotEmpty ? formattedNumber : l10n.recentHiddenNumber);
    final subtitle = _subtitle(l10n, formattedNumber);
    final icon = switch (call.kind) {
      RecentCallKind.missed => NeoIcons.missed,
      RecentCallKind.incoming => NeoIcons.incoming,
      RecentCallKind.outgoing => NeoIcons.outgoing,
    };

    return NeoRow(
      leading: Icon(icon),
      title: title,
      subtitle: subtitle,
      trailing: Text(time, textDirection: TextDirection.ltr),
      emphasized: call.kind == RecentCallKind.missed,
      selected: selected,
      semanticLabel: '$title, $subtitle, $time',
      onPressed: onPressed,
    );
  }

  String _subtitle(AppLocalizations l10n, String formattedNumber) {
    if (call.elsewhere) return l10n.recentElsewhere;
    final lineOrQueue = call.queueName.isNotEmpty ? call.queueName : call.lineName;
    if (call.kind == RecentCallKind.incoming && lineOrQueue.isNotEmpty) {
      return l10n.recentKindIncomingLine(lineOrQueue);
    }
    if (call.name.isEmpty || formattedNumber.isEmpty) {
      return switch (call.kind) {
        RecentCallKind.missed => l10n.recentMissed,
        RecentCallKind.incoming => l10n.recentIncoming,
        RecentCallKind.outgoing => l10n.recentOutgoing,
      };
    }
    return switch (call.kind) {
      RecentCallKind.missed => l10n.recentKindMissed(formattedNumber),
      RecentCallKind.incoming => l10n.recentKindIncoming(formattedNumber),
      RecentCallKind.outgoing => l10n.recentKindOutgoing(formattedNumber),
    };
  }
}

/// Filter chips styled like [FilterChips] in `lib/design/widgets/rows.dart`,
/// with explicit semantic labels on every chip so screen readers and
/// `labeledTapTargetGuideline` read each option.
class _LabeledFilterChips<T> extends StatelessWidget {
  const _LabeledFilterChips({
    required this.values,
    required this.selected,
    required this.labelOf,
    required this.onChanged,
  });

  final List<T> values;
  final T selected;
  final String Function(T) labelOf;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return Padding(
      padding: const EdgeInsets.only(top: NeoSpace.s3, bottom: NeoSpace.s1),
      child: Wrap(
        spacing: NeoSpace.s1,
        runSpacing: NeoSpace.s1,
        children: [
          for (final value in values)
            NeoPressable(
              onPressed: () => onChanged(value),
              selected: value == selected,
              semanticLabel: labelOf(value),
              builder: (context, state) {
                final on = value == selected;
                return Container(
                  constraints: const BoxConstraints(minWidth: NeoSize.touch, minHeight: NeoSize.touch),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Container(
                    constraints: const BoxConstraints(minWidth: NeoSize.touch, minHeight: 36),
                    padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s3),
                    decoration: BoxDecoration(
                      color: on ? c.bg : (state.pressed ? c.pressed : null),
                      borderRadius: BorderRadius.circular(NeoRadius.round),
                      border: state.focused
                          ? Border.all(color: c.focus, width: 2)
                          : (on ? Border.all(color: c.lineStrong) : null),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [Text(labelOf(value), style: NeoText.bodyStrong.copyWith(color: on ? c.ink : c.ink2))],
                    ),
                  ),
                );
              },
            ),
        ],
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
