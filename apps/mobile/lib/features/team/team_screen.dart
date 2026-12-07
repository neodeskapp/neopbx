import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_caller.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../dialpad/number_format.dart';
import '../recent/recent_screen.dart';
import 'person_detail_screen.dart';
import 'team_models.dart';
import 'team_providers.dart';

/// Team directory: colleagues with live presence and status text, search by
/// name/number/department, visible department filters, favourites, a person's
/// sheet, and the queues the signed-in person is an agent of.
class TeamScreen extends ConsumerStatefulWidget {
  const TeamScreen({super.key});

  @override
  ConsumerState<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends ConsumerState<TeamScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final teamAsync = ref.watch(teamProvider);

    return teamAsync.when(
      loading: () => const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (err, _) {
        final forbidden = err is ApiException && err.status == 403;
        final detail = err is ApiException && err.message.trim().isNotEmpty ? err.message.trim() : null;
        return TabPage(
          child: EmptyState(
            icon: forbidden ? NeoIcons.lock : NeoIcons.problem,
            title: l10n.teamLoadFailed,
            text: forbidden ? (detail ?? '') : (detail ?? l10n.signInErrorUnknown),
            action: forbidden
                ? null
                : NeoButton(label: l10n.commonRetry, onPressed: () => ref.invalidate(teamProvider)),
          ),
        );
      },
      data: (team) {
        if (team.snapshot.colleagues.isEmpty && team.snapshot.queues.isEmpty) {
          return TabPage(
            child: EmptyState(icon: NeoIcons.team, title: l10n.teamEmptyTitle, text: l10n.teamEmptyText),
          );
        }
        return LayoutBuilder(
          builder: (context, constraints) {
            final split = constraints.maxWidth >= 600;
            final list = _TeamListPane(
              team: team,
              searchController: _searchController,
              split: split,
              onSelect: (person, anchor) {
                if (split) {
                  ref.read(teamProvider.notifier).selectColleague(person.extensionId);
                } else {
                  unawaited(showPersonSheet(context, extensionId: person.extensionId, anchor: anchor));
                }
              },
            );
            if (!split) return list;
            final selectedId = team.selectedExtensionId ?? team.filteredColleagues.firstOrNull?.extensionId;
            final selected = selectedId == null ? null : team.byId(selectedId);
            return Row(
              children: [
                Expanded(flex: 5, child: list),
                VerticalDivider(width: 1, thickness: 1, color: context.neo.line),
                Expanded(
                  flex: 6,
                  child: selected == null
                      ? const SizedBox.shrink()
                      : PersonDetailPane(
                          person: selected,
                          statusNames: team.snapshot.statusNames,
                          isFavourite: team.snapshot.favouriteIds.contains(selected.extensionId),
                          embedded: true,
                          onClose: () => ref.read(teamProvider.notifier).selectColleague(null),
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

class _TeamListPane extends ConsumerWidget {
  const _TeamListPane({
    required this.team,
    required this.searchController,
    required this.split,
    required this.onSelect,
  });

  final TeamState team;
  final TextEditingController searchController;
  final bool split;
  final void Function(TeamColleague person, BuildContext anchor) onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.neo;
    final l10n = context.l10n;
    final notifier = ref.read(teamProvider.notifier);
    final favourites = team.favourites;
    final others = team.others;
    final selectedId = split ? (team.selectedExtensionId ?? team.filteredColleagues.firstOrNull?.extensionId) : null;
    final departments = team.snapshot.departments;

    return RefreshIndicator(
      color: c.ink,
      backgroundColor: c.raised,
      onRefresh: notifier.refresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, NeoSpace.s3, NeoSpace.s5, NeoSpace.s7),
        children: [
          if (team.snapshot.colleagues.isNotEmpty) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: NeoTextField(
                    label: l10n.teamSearch,
                    controller: searchController,
                    icon: NeoIcons.search,
                    hint: l10n.teamSearch,
                    onChanged: notifier.setQuery,
                  ),
                ),
                const SizedBox(width: NeoSpace.s2),
                NeoIconButton(
                  icon: team.favouritesOnly ? NeoIcons.starFilled : NeoIcons.star,
                  label: l10n.teamFavouritesOnly,
                  outline: true,
                  on: team.favouritesOnly,
                  onPressed: notifier.toggleFavouritesOnly,
                ),
              ],
            ),
            if (departments.length > 1)
              _TeamFilterChips<String?>(
                values: [null, for (final d in departments) d.id],
                selected: team.selectedDepartmentId,
                labelOf: (id) => id == null ? l10n.teamAllDepartments : departments.firstWhere((d) => d.id == id).name,
                onChanged: notifier.setDepartment,
              ),
          ],
          if (team.notice != null) ...[
            const SizedBox(height: NeoSpace.s3),
            NoticeBox(icon: NeoIcons.problem, text: team.notice!),
          ],
          if (!team.snapshot.queues.isEmpty && team.query.trim().isEmpty)
            _MyQueuesSection(queues: team.snapshot.queues, busy: team.queueBusy),
          if (team.snapshot.colleagues.isNotEmpty) ...[
            if (favourites.isEmpty && others.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: NeoSpace.s6),
                child: Text(
                  l10n.teamNobodyMatches,
                  textAlign: TextAlign.center,
                  style: NeoText.body.copyWith(color: c.ink2),
                ),
              )
            else ...[
              if (favourites.isNotEmpty) ...[
                GroupLabel(l10n.teamFavourites),
                const Hairline(),
                for (final person in favourites)
                  _TeamRow(
                    person: person,
                    statusNames: team.snapshot.statusNames,
                    selected: person.extensionId == selectedId,
                    onSelect: onSelect,
                  ),
              ],
              if (others.isNotEmpty) ...[
                GroupLabel(l10n.teamEveryone),
                const Hairline(),
                for (final person in others)
                  _TeamRow(
                    person: person,
                    statusNames: team.snapshot.statusNames,
                    selected: person.extensionId == selectedId,
                    onSelect: onSelect,
                  ),
              ],
            ],
          ],
        ],
      ),
    );
  }
}

class _TeamRow extends StatelessWidget {
  const _TeamRow({required this.person, required this.statusNames, required this.selected, required this.onSelect});

  final TeamColleague person;
  final CustomStatusNames statusNames;
  final bool selected;
  final void Function(TeamColleague person, BuildContext anchor) onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final presenceText = presenceLabelText(l10n, person, statusNames);
    final extFormatted = formatNumber(person.number);
    final subtitle = person.statusMessage.isNotEmpty
        ? person.statusMessage
        : person.departmentName.isNotEmpty
        ? l10n.teamDepartmentExtension(person.departmentName, extFormatted)
        : l10n.teamExtensionLine(extFormatted);

    return Builder(
      builder: (rowContext) => NeoRow(
        leading: Avatar(name: person.name, ringing: person.ringing),
        title: person.name,
        subtitle: subtitle,
        trailing: PresenceLabel(kind: person.presenceKind, label: presenceText),
        selected: selected,
        semanticLabel: '${person.name}, $subtitle, $presenceText',
        onPressed: () => onSelect(person, rowContext),
      ),
    );
  }
}

class _MyQueuesSection extends ConsumerWidget {
  const _MyQueuesSection({required this.queues, required this.busy});

  final AgentQueuesStatus queues;
  final bool busy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.neo;
    final l10n = context.l10n;
    final notifier = ref.read(teamProvider.notifier);
    final tag = Localizations.localeOf(context).toLanguageTag();
    final breakSince = queues.onBreak && queues.breakStartedAt != null
        ? ' ${l10n.queuesOnBreakSince} ${intl.DateFormat.Hm(tag).format(queues.breakStartedAt!)}'
        : '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GroupLabel(l10n.queuesTitle),
        Padding(
          padding: const EdgeInsets.only(bottom: NeoSpace.s2),
          child: Text(
            '${l10n.teamQueuesSummary('${queues.loggedInQueues}', '${queues.totalQueues}')}$breakSince',
            style: NeoText.body.copyWith(color: c.ink2),
          ),
        ),
        const Hairline(),
        for (final q in queues.queues)
          _QueueRow(
            queue: q,
            busy: busy,
            onToggle: () => unawaited(
              notifier.setQueueLogin(q.queueId, loggedIn: !q.loggedIn, errorMessage: l10n.queuesActionFailed),
            ),
          ),
        const SizedBox(height: NeoSpace.s3),
        Wrap(
          spacing: NeoSpace.s2,
          runSpacing: NeoSpace.s2,
          children: [
            NeoButton(
              label: queues.onBreak ? l10n.queuesEndBreak : l10n.queuesTakeBreak,
              kind: queues.onBreak ? NeoButtonKind.primary : NeoButtonKind.outline,
              onPressed: busy
                  ? null
                  : () => unawaited(
                      notifier.setAgentState(onBreak: !queues.onBreak, errorMessage: l10n.queuesActionFailed),
                    ),
            ),
            if (queues.queues.length > 1) ...[
              NeoButton(
                label: l10n.queuesLogInAll,
                onPressed: busy
                    ? null
                    : () => unawaited(notifier.setAgentState(loggedIn: true, errorMessage: l10n.queuesActionFailed)),
              ),
              NeoButton(
                label: l10n.queuesLogOutAll,
                onPressed: busy
                    ? null
                    : () => unawaited(notifier.setAgentState(loggedIn: false, errorMessage: l10n.queuesActionFailed)),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _QueueRow extends StatelessWidget {
  const _QueueRow({required this.queue, required this.busy, required this.onToggle});

  final AgentQueueItem queue;
  final bool busy;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final l10n = context.l10n;
    final stateText = _queueStateText(l10n, queue);
    final waitingText = queue.waiting == null
        ? ''
        : (queue.waiting == 0 ? l10n.teamQueueNoneWaiting : l10n.teamQueueWaiting('${queue.waiting}'));
    final subtitle = waitingText.isEmpty ? stateText : '$stateText, $waitingText';
    final title = queue.number.isNotEmpty ? '${queue.name}, ${formatNumber(queue.number)}' : queue.name;

    return NeoPressable(
      onPressed: busy ? null : onToggle,
      toggled: queue.loggedIn,
      semanticLabel: '${l10n.queuesLoggedInTo(queue.name)}, $subtitle',
      builder: (context, state) => Opacity(
        opacity: busy ? 0.5 : 1,
        child: Container(
          constraints: const BoxConstraints(minHeight: NeoSize.row),
          padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s1, NeoSpace.s2, NeoSpace.s2, NeoSpace.s2),
          decoration: BoxDecoration(
            color: state.pressed ? c.pressed : null,
            border: state.focused ? Border.all(color: c.focus, width: 2) : Border(bottom: BorderSide(color: c.line)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NeoText.rowTitle.copyWith(color: c.ink),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: NeoText.body.copyWith(color: c.ink2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: NeoSpace.s3),
              NeoSwitch(value: queue.loggedIn),
            ],
          ),
        ),
      ),
    );
  }

  static String _queueStateText(AppLocalizations l10n, AgentQueueItem q) => switch (q.state) {
    'available' => l10n.queuesStateAvailable,
    'ringing' => l10n.queuesStateRinging,
    'busy' => l10n.queuesStateBusy,
    'wrap_up' => l10n.queuesStateWrapUp,
    'on_break' => l10n.queuesStateOnBreak,
    'logged_out' => l10n.queuesStateLoggedOut,
    _ => q.loggedIn ? l10n.queuesLoggedIn : l10n.queuesStateLoggedOut,
  };
}

class _TeamFilterChips<T> extends StatelessWidget {
  const _TeamFilterChips({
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
