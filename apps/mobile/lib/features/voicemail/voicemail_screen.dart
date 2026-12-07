import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/api_caller.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../calls/call_providers.dart';
import 'voicemail_message_detail.dart';
import 'voicemail_models.dart';
import 'voicemail_providers.dart';
import 'voicemail_tab_badge.dart';

/// Voicemail tab: mailbox switcher (when the person may hear more than one
/// mailbox), live unread counts, All/New/Heard filter, message list with
/// swipe actions (call back, delete with undo) and inline/two-pane detail
/// with audio player, selectable transcript, forward, and colleague chat.
class VoicemailScreen extends ConsumerWidget {
  const VoicemailScreen({super.key});

  Future<void> _showMailboxSheet(BuildContext context, WidgetRef ref, VoicemailState data, {BuildContext? anchor}) =>
      showNeoSheet<void>(
        context: context,
        anchor: anchor,
        builder: (sheetContext, bottom) {
          final l10n = sheetContext.l10n;
          final selectedId = data.selectedBox?.id;
          return NeoSheet(
            title: l10n.voicemailBoxPicker,
            bottom: bottom,
            body: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final box in data.boxes)
                  OptionRow(
                    key: Key('voicemail_box_option_${box.id}'),
                    title: box.name.trim().isNotEmpty ? box.name.trim() : box.number,
                    subtitle: box.name.trim().isNotEmpty && box.number.trim().isNotEmpty ? box.number : null,
                    end: box.newMessages > 0 ? l10n.voicemailNewCount('${box.newMessages}') : null,
                    leading: const Icon(NeoIcons.voicemail),
                    selected: box.id == selectedId,
                    onPressed: () {
                      Navigator.of(sheetContext).pop();
                      unawaited(ref.read(voicemailControllerProvider.notifier).selectBox(box.id));
                    },
                  ),
              ],
            ),
          );
        },
      );

  Future<void> _showForwardSheet(
    BuildContext context,
    WidgetRef ref,
    VoicemailEntry message,
    VoicemailBox currentBox,
  ) async {
    final controller = ref.read(voicemailControllerProvider.notifier);
    List<VoicemailForwardTarget> targets;
    try {
      targets = await controller.forwardTargets(currentBox.id);
    } on ApiException catch (e) {
      if (!context.mounted) return;
      controller.setNotice(e.message.isNotEmpty ? e.message : context.l10n.voicemailActionFailed);
      return;
    } on Object {
      if (!context.mounted) return;
      controller.setNotice(context.l10n.voicemailActionFailed);
      return;
    }
    if (!context.mounted) return;

    await showNeoSheet<void>(
      context: context,
      builder: (sheetContext, bottom) => _ForwardSheet(
        bottom: bottom,
        targets: targets,
        onForward: (target) async {
          await controller.forwardMessage(message, target.id);
          if (sheetContext.mounted) {
            controller.setNotice(sheetContext.l10n.voicemailForwardedDone(target.displayLabel));
            Navigator.of(sheetContext).pop();
          }
        },
      ),
    );
  }

  Future<void> _openColleagueChat(BuildContext context, WidgetRef ref, VoicemailEntry message) async {
    final controller = ref.read(voicemailControllerProvider.notifier);
    try {
      final convId = await controller.openColleagueChat(message);
      if (!context.mounted) return;
      if (convId != null && convId.isNotEmpty) {
        context.go('/chat?conversation=${Uri.encodeComponent(convId)}');
      } else {
        controller.setNotice(context.l10n.voicemailChatUnavailable);
      }
    } on ApiException catch (e) {
      if (!context.mounted) return;
      controller.setNotice(e.message.isNotEmpty ? e.message : context.l10n.voicemailChatUnavailable);
    } on Object {
      if (!context.mounted) return;
      controller.setNotice(context.l10n.voicemailChatUnavailable);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final c = context.neo;
    final asyncState = ref.watch(voicemailControllerProvider);
    final now = ref.watch(voicemailClockProvider)();

    if (asyncState.isLoading) {
      return _VoicemailScrollFrame(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: NeoSpace.s7),
          child: Semantics(
            label: l10n.tabsVoicemail,
            child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: c.ink2)),
          ),
        ),
      );
    }

    if (asyncState.hasError) {
      final error = asyncState.error;
      final forbidden = error is ApiException && error.status == 403;
      return _VoicemailScrollFrame(
        child: _VoicemailBlockedState(
          icon: forbidden ? NeoIcons.lock : NeoIcons.problem,
          text: forbidden ? l10n.voicemailAccessDenied : l10n.voicemailLoadFailed,
          action: NeoButton(label: l10n.retry, onPressed: () => ref.invalidate(voicemailControllerProvider)),
        ),
      );
    }

    final data = asyncState.value!;
    final box = data.selectedBox;

    // Preserves the foundation empty state identically when the account has no mailboxes.
    if (box == null) {
      return RefreshIndicator(
        color: c.ink,
        backgroundColor: c.raised,
        onRefresh: () => ref.read(voicemailControllerProvider.notifier).refresh(),
        child: _VoicemailScrollFrame(
          child: EmptyState(icon: NeoIcons.voicemail, title: l10n.voicemailEmptyTitle, text: l10n.voicemailEmptyText),
        ),
      );
    }

    final controller = ref.read(voicemailControllerProvider.notifier);

    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(1.0);
        final isWide = constraints.maxWidth >= 600 && (constraints.maxWidth / textScale) >= 540;
        final selectedMessage = data.expandedMessage ?? (isWide ? data.messages.firstOrNull : null);
        if (isWide &&
            data.expandedMessage == null &&
            selectedMessage != null &&
            !data.transcripts.containsKey(selectedMessage.id)) {
          final autoSelectedId = selectedMessage.id;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) unawaited(controller.loadTranscript(autoSelectedId));
          });
        }

        final header = _VoicemailHeader(
          data: data,
          box: box,
          onPickBox: (anchor) => unawaited(_showMailboxSheet(context, ref, data, anchor: anchor)),
          onOpenGreetings: () => context.push('/voicemail/greetings?box=${Uri.encodeComponent(box.id)}'),
          onOpenSettings: data.access.canChangeBox(box)
              ? () => context.push('/voicemail/settings?box=${Uri.encodeComponent(box.id)}')
              : null,
          onFilterChanged: (f) => unawaited(controller.setFilter(f)),
          onUndoDelete: controller.undoDelete,
        );

        final listBody = _MessageListArea(
          data: data,
          box: box,
          now: now,
          isWide: isWide,
          selectedMessageId: selectedMessage?.id,
          onRefresh: controller.refresh,
          onRetry: controller.refresh,
          onLoadMore: controller.loadMore,
          onSelectMessage: (m) => controller.toggleExpanded(m.id, allowCollapse: !isWide),
          onTogglePlay: controller.togglePlayMessage,
          onCallBack: (m) => unawaited(ref.read(callStarterProvider).call(m.callerNumber)),
          onOpenChat: (m) => unawaited(_openColleagueChat(context, ref, m)),
          onToggleHeard: (m) => unawaited(controller.markHeard(m.id, heard: !m.heard)),
          onForward: (m) => unawaited(_showForwardSheet(context, ref, m, box)),
          onDelete: (m) => unawaited(controller.deleteWithUndo(m)),
          onRequestTranscript: (m) => unawaited(controller.requestTranscript(m.id)),
        );

        if (!isWide) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              header,
              Expanded(child: listBody),
            ],
          );
        }

        final listWidth = math.min(340.0, math.max(260.0, constraints.maxWidth * 0.44));
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            header,
            const Hairline(),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(width: listWidth, child: listBody),
                  VerticalDivider(width: 1, thickness: 1, color: c.line),
                  Expanded(
                    child: selectedMessage == null
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(NeoSpace.s5),
                              child: Text(
                                l10n.voicemailSelectMessage,
                                textAlign: TextAlign.center,
                                style: NeoText.body.copyWith(color: c.ink2),
                              ),
                            ),
                          )
                        : SingleChildScrollView(
                            padding: const EdgeInsetsDirectional.all(NeoSpace.s5),
                            child: VoicemailMessageDetail(
                              message: selectedMessage,
                              box: box,
                              now: now,
                              isTabletDetail: true,
                              transcriptState: data.transcripts[selectedMessage.id],
                              onTogglePlay: () => controller.togglePlayMessage(selectedMessage),
                              onCallBack: () =>
                                  unawaited(ref.read(callStarterProvider).call(selectedMessage.callerNumber)),
                              onOpenChat: () => unawaited(_openColleagueChat(context, ref, selectedMessage)),
                              onToggleHeard: () =>
                                  unawaited(controller.markHeard(selectedMessage.id, heard: !selectedMessage.heard)),
                              onForward: () => unawaited(_showForwardSheet(context, ref, selectedMessage, box)),
                              onDelete: () => unawaited(controller.deleteWithUndo(selectedMessage)),
                              onRequestTranscript: () => unawaited(controller.requestTranscript(selectedMessage.id)),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VoicemailHeader extends StatelessWidget {
  const _VoicemailHeader({
    required this.data,
    required this.box,
    required this.onPickBox,
    required this.onOpenGreetings,
    required this.onFilterChanged,
    required this.onUndoDelete,
    this.onOpenSettings,
  });

  final VoicemailState data;
  final VoicemailBox box;
  final ValueChanged<BuildContext> onPickBox;
  final VoidCallback onOpenGreetings;
  final VoidCallback? onOpenSettings;
  final ValueChanged<VoicemailFilter> onFilterChanged;
  final VoidCallback onUndoDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final hasMultipleBoxes = data.boxes.length > 1;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, NeoSpace.s2, NeoSpace.s3, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: hasMultipleBoxes
                      ? Builder(
                          builder: (anchor) => PickerButton(
                            key: const Key('voicemail_box_switcher'),
                            label: box.displayLabel,
                            semanticLabel: '${l10n.voicemailBoxPicker}: ${box.displayLabel}',
                            maxLabelWidth: 240,
                            leading: box.newMessages > 0 ? VoicemailCountPill(count: box.newMessages) : null,
                            onPressed: () => onPickBox(anchor),
                          ),
                        )
                      : box.newMessages > 0
                      ? Padding(
                          padding: const EdgeInsetsDirectional.only(start: NeoSpace.s1),
                          child: Text(
                            l10n.voicemailNewCount('${box.newMessages}'),
                            key: const Key('voicemail_box_new_count'),
                            style: NeoText.bodyStrong.copyWith(color: c.ink2),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
              ),
              NeoIconButton(
                key: const Key('voicemail_greetings_button'),
                icon: NeoIcons.mic,
                label: l10n.voicemailTabGreetings,
                onPressed: onOpenGreetings,
              ),
              if (onOpenSettings != null)
                NeoIconButton(
                  key: const Key('voicemail_settings_button'),
                  icon: NeoIcons.settings,
                  label: l10n.voicemailTabSettings,
                  onPressed: onOpenSettings,
                ),
            ],
          ),
          if (!box.enabled)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: NeoSpace.s2, top: NeoSpace.s2),
              child: NoticeBox(icon: NeoIcons.voicemail, text: l10n.voicemailBoxOff),
            ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: NeoSpace.s2),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: FilterChips<VoicemailFilter>(
                values: VoicemailFilter.values,
                selected: data.filter,
                labelOf: (f) => switch (f) {
                  VoicemailFilter.all => l10n.voicemailFilterAll,
                  VoicemailFilter.newOnly => l10n.voicemailFilterNew,
                  VoicemailFilter.heard => l10n.voicemailFilterHeard,
                },
                onChanged: onFilterChanged,
              ),
            ),
          ),
          if (data.notice != null && data.notice!.trim().isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: NeoSpace.s2, bottom: NeoSpace.s2),
              child: NoticeBox(text: data.notice!),
            )
          else if (data.messagesError != null && data.messages.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: NeoSpace.s2, bottom: NeoSpace.s2),
              child: NoticeBox(
                icon: data.messagesError is ApiException && (data.messagesError! as ApiException).status == 403
                    ? NeoIcons.lock
                    : NeoIcons.problem,
                text: data.messagesError is ApiException && (data.messagesError! as ApiException).status == 403
                    ? l10n.voicemailAccessDenied
                    : l10n.voicemailListFailed,
              ),
            ),
          if (data.pendingDelete != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: NeoSpace.s2, bottom: NeoSpace.s2),
              child: Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s3, NeoSpace.s2, NeoSpace.s2, NeoSpace.s2),
                  decoration: BoxDecoration(
                    color: c.raised,
                    border: Border.all(color: c.lineStrong),
                    borderRadius: BorderRadius.circular(NeoRadius.m),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(l10n.voicemailDeletedDone, style: NeoText.body.copyWith(color: c.ink)),
                      ),
                      const SizedBox(width: NeoSpace.s2),
                      NeoButton(
                        key: const Key('voicemail_undo_delete'),
                        label: l10n.undo,
                        icon: NeoIcons.redial,
                        onPressed: onUndoDelete,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MessageListArea extends StatelessWidget {
  const _MessageListArea({
    required this.data,
    required this.box,
    required this.now,
    required this.isWide,
    required this.selectedMessageId,
    required this.onRefresh,
    required this.onRetry,
    required this.onLoadMore,
    required this.onSelectMessage,
    required this.onTogglePlay,
    required this.onCallBack,
    required this.onOpenChat,
    required this.onToggleHeard,
    required this.onForward,
    required this.onDelete,
    required this.onRequestTranscript,
  });

  final VoicemailState data;
  final VoicemailBox box;
  final DateTime now;
  final bool isWide;
  final String? selectedMessageId;
  final Future<void> Function() onRefresh;
  final Future<void> Function() onRetry;
  final Future<void> Function() onLoadMore;
  final ValueChanged<VoicemailEntry> onSelectMessage;
  final Future<void> Function(VoicemailEntry) onTogglePlay;
  final ValueChanged<VoicemailEntry> onCallBack;
  final ValueChanged<VoicemailEntry> onOpenChat;
  final ValueChanged<VoicemailEntry> onToggleHeard;
  final ValueChanged<VoicemailEntry> onForward;
  final ValueChanged<VoicemailEntry> onDelete;
  final ValueChanged<VoicemailEntry> onRequestTranscript;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();

    if (data.loadingMessages && data.messages.isEmpty) {
      return Center(
        child: SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: c.ink2)),
      );
    }

    if (data.messagesError != null && data.messages.isEmpty) {
      final forbidden = data.messagesError is ApiException && (data.messagesError! as ApiException).status == 403;
      return RefreshIndicator(
        color: c.ink,
        backgroundColor: c.raised,
        onRefresh: onRefresh,
        child: _VoicemailScrollFrame(
          child: _VoicemailBlockedState(
            icon: forbidden ? NeoIcons.lock : NeoIcons.problem,
            text: forbidden ? l10n.voicemailAccessDenied : l10n.voicemailListFailed,
            action: NeoButton(label: l10n.retry, onPressed: () => unawaited(onRetry())),
          ),
        ),
      );
    }

    if (data.messages.isEmpty) {
      return RefreshIndicator(
        color: c.ink,
        backgroundColor: c.raised,
        onRefresh: onRefresh,
        child: _VoicemailScrollFrame(
          child: EmptyState(
            icon: NeoIcons.voicemail,
            title: l10n.voicemailEmptyTitle,
            text: data.filter == VoicemailFilter.all ? l10n.voicemailEmptyText : l10n.voicemailEmptyFiltered,
          ),
        ),
      );
    }

    final itemCount = data.messages.length + (data.hasMoreMessages ? 1 : 0);

    return RefreshIndicator(
      color: c.ink,
      backgroundColor: c.raised,
      onRefresh: onRefresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsetsDirectional.fromSTEB(
          isWide ? NeoSpace.s4 : NeoSpace.s5,
          0,
          isWide ? NeoSpace.s4 : NeoSpace.s5,
          NeoSpace.s5,
        ),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          if (index == data.messages.length) {
            return Padding(
              padding: const EdgeInsets.only(top: NeoSpace.s4),
              child: Center(
                child: NeoButton(
                  label: l10n.voicemailLoadMore,
                  onPressed: data.loadingMore ? null : () => unawaited(onLoadMore()),
                ),
              ),
            );
          }

          final message = data.messages[index];
          final expanded = selectedMessageId == message.id;
          final caller = message.displayCaller(l10n.voicemailUnknownCaller);
          final whenText = formatVoicemailWhen(
            message.receivedAt,
            now: now,
            todayLabel: l10n.today,
            yesterdayLabel: l10n.yesterday,
            locale: locale,
          );
          final durationText = formatVoicemailDuration(message.duration);
          final preview = message.transcriptPreview;
          final stateText = message.heard ? l10n.voicemailStateHeard : l10n.voicemailStateNew;
          final rowSemanticLabel = [
            caller,
            stateText,
            whenText,
            durationText,
            if (preview.isNotEmpty) preview,
          ].join(', ');

          final row = NeoRow(
            key: Key('voicemail_row_${message.id}'),
            title: caller,
            emphasized: !message.heard,
            selected: isWide && expanded,
            semanticLabel: rowSemanticLabel,
            leading: message.heard
                ? Icon(NeoIcons.voicemail, size: 18, color: c.ink3)
                : Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: c.ink),
                  ),
            subtitleWidget: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  whenText,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeoText.body.copyWith(color: c.ink2),
                ),
                if (preview.isNotEmpty && (!expanded || isWide))
                  Text(
                    preview,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NeoText.body.copyWith(color: c.ink2),
                  ),
              ],
            ),
            trailing: Text(durationText, style: NeoText.caption.copyWith(color: c.ink2)),
            onPressed: () => onSelectMessage(message),
          );

          final swipeableRow = Dismissible(
            key: ValueKey('voicemail_dismiss_${message.id}'),
            direction: message.hasCallerNumber ? DismissDirection.horizontal : DismissDirection.endToStart,
            background: Container(
              color: c.fill,
              alignment: AlignmentDirectional.centerStart,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(NeoIcons.call, size: 20, color: c.ink),
                  const SizedBox(width: NeoSpace.s2),
                  Text(l10n.voicemailCallBack, style: NeoText.bodyStrong.copyWith(color: c.ink)),
                ],
              ),
            ),
            secondaryBackground: Container(
              color: c.fill,
              alignment: AlignmentDirectional.centerEnd,
              padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l10n.deleteLabel, style: NeoText.bodyStrong.copyWith(color: c.ink)),
                  const SizedBox(width: NeoSpace.s2),
                  Icon(NeoIcons.remove, size: 20, color: c.ink),
                ],
              ),
            ),
            confirmDismiss: (direction) async {
              if (direction == DismissDirection.startToEnd) {
                if (message.hasCallerNumber) onCallBack(message);
                return false;
              }
              return true;
            },
            onDismissed: (direction) {
              if (direction == DismissDirection.endToStart) {
                onDelete(message);
              }
            },
            child: row,
          );

          if (isWide || !expanded) return swipeableRow;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              swipeableRow,
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s1, NeoSpace.s3, NeoSpace.s1, NeoSpace.s4),
                child: VoicemailMessageDetail(
                  message: message,
                  box: box,
                  now: now,
                  isTabletDetail: false,
                  transcriptState: data.transcripts[message.id],
                  onTogglePlay: () => onTogglePlay(message),
                  onCallBack: () => onCallBack(message),
                  onOpenChat: () => onOpenChat(message),
                  onToggleHeard: () => onToggleHeard(message),
                  onForward: () => onForward(message),
                  onDelete: () => onDelete(message),
                  onRequestTranscript: () => onRequestTranscript(message),
                ),
              ),
              const Hairline(),
            ],
          );
        },
      ),
    );
  }
}

class _ForwardSheet extends StatefulWidget {
  const _ForwardSheet({required this.bottom, required this.targets, required this.onForward});

  final bool bottom;
  final List<VoicemailForwardTarget> targets;
  final Future<void> Function(VoicemailForwardTarget target) onForward;

  @override
  State<_ForwardSheet> createState() => _ForwardSheetState();
}

class _ForwardSheetState extends State<_ForwardSheet> {
  VoicemailForwardTarget? _selected;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.targets.isNotEmpty) {
      _selected = widget.targets.first;
    }
  }

  Future<void> _submit() async {
    final target = _selected;
    if (target == null || _sending) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await widget.onForward(target);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = e.message.isNotEmpty ? e.message : context.l10n.voicemailActionFailed;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _sending = false;
        _error = context.l10n.voicemailActionFailed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    return NeoSheet(
      title: l10n.voicemailForwardTitle,
      bottom: widget.bottom,
      actions: [
        NeoButton(label: l10n.cancel, onPressed: _sending ? null : () => Navigator.of(context).pop()),
        if (widget.targets.isNotEmpty)
          NeoButton(
            key: const Key('voicemail_forward_confirm'),
            label: l10n.voicemailForward,
            kind: NeoButtonKind.primary,
            onPressed: _sending || _selected == null ? null : () => unawaited(_submit()),
          ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.voicemailForwardHint, style: NeoText.body.copyWith(color: c.ink2)),
          const SizedBox(height: NeoSpace.s3),
          if (_error != null) ...[NoticeBox(text: _error!), const SizedBox(height: NeoSpace.s3)],
          if (widget.targets.isEmpty)
            Text(l10n.voicemailNoForwardTargets, style: NeoText.body.copyWith(color: c.ink))
          else
            for (final target in widget.targets)
              OptionRow(
                key: Key('voicemail_forward_target_${target.id}'),
                title: target.name.trim().isNotEmpty ? target.name.trim() : target.number,
                subtitle: target.name.trim().isNotEmpty && target.number.trim().isNotEmpty ? target.number : null,
                leading: const Icon(NeoIcons.voicemail),
                selected: _selected?.id == target.id,
                onPressed: _sending ? null : () => setState(() => _selected = target),
              ),
        ],
      ),
    );
  }
}

class _VoicemailScrollFrame extends StatelessWidget {
  const _VoicemailScrollFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s5),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight, minWidth: double.infinity),
        child: Align(alignment: Alignment.topCenter, child: child),
      ),
    ),
  );
}

class _VoicemailBlockedState extends StatelessWidget {
  const _VoicemailBlockedState({required this.icon, required this.text, this.action});

  final IconData icon;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: NeoSpace.s5, vertical: NeoSpace.s7),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          StateMark(icon: icon),
          const SizedBox(height: NeoSpace.s4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: NeoText.body.copyWith(color: c.ink2),
            ),
          ),
          if (action != null) ...[const SizedBox(height: NeoSpace.s3), action!],
        ],
      ),
    );
  }
}
