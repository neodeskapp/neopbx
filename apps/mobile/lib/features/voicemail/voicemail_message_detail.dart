import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'voicemail_models.dart';
import 'voicemail_player_bar.dart';

/// Detail view of one voicemail message: player bar, full selectable
/// transcript, optional summary, and keyboard / screen-reader accessible
/// actions (call back, chat with colleague, mark heard/new, forward, delete).
///
/// Rendered inline inside an expanded row on phones and narrow columns, and as
/// the end detail pane on wide tablets.
class VoicemailMessageDetail extends StatelessWidget {
  const VoicemailMessageDetail({
    required this.message,
    required this.box,
    required this.now,
    required this.isTabletDetail,
    required this.onTogglePlay,
    required this.onCallBack,
    required this.onOpenChat,
    required this.onToggleHeard,
    required this.onForward,
    required this.onDelete,
    required this.onRequestTranscript,
    super.key,
    this.transcriptState,
  });

  final VoicemailEntry message;
  final VoicemailBox box;
  final DateTime now;

  /// True in the tablet detail pane (shows header facts, uses outline for Call
  /// back because the dial pad's Call button already holds the one lime fill).
  final bool isTabletDetail;
  final AsyncValue<VoicemailTranscript?>? transcriptState;

  final Future<void> Function() onTogglePlay;
  final VoidCallback onCallBack;
  final VoidCallback onOpenChat;
  final VoidCallback onToggleHeard;
  final VoidCallback onForward;
  final VoidCallback onDelete;
  final VoidCallback onRequestTranscript;

  @override
  Widget build(BuildContext context) {
    final c = context.neo;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toLanguageTag();

    final remoteTranscript = transcriptState?.value;
    final transcriptText =
        (remoteTranscript != null && remoteTranscript.text.trim().isNotEmpty)
            ? remoteTranscript.text.trim()
            : message.transcript.trim();
    final transcriptStatus =
        (remoteTranscript != null && remoteTranscript.state.isNotEmpty)
            ? remoteTranscript.state
            : message.transcriptStatus;
    final summaryText = remoteTranscript?.summary.trim() ?? '';
    final summaryPending = remoteTranscript?.summaryState == 'pending';
    final transcriptError = remoteTranscript?.error.trim() ?? '';

    final whenText = formatVoicemailWhen(
      message.receivedAt,
      now: now,
      todayLabel: l10n.today,
      yesterdayLabel: l10n.yesterday,
      locale: locale,
    );
    final durationText = formatVoicemailDuration(message.duration);
    final statusText = message.heard ? l10n.voicemailStateHeard : l10n.voicemailStateNew;

    final headerFacts = [
      if (message.callerName.trim().isNotEmpty && message.formattedNumber.isNotEmpty) message.formattedNumber,
      whenText,
      durationText,
      statusText,
    ].join(', ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isTabletDetail) ...[
          PageTitle(
            message.displayCaller(l10n.voicemailUnknownCaller),
            subtitle: Text(headerFacts),
          ),
          const SizedBox(height: NeoSpace.s4),
        ],
        VoicemailPlayerBar(
          sourceKey: 'msg:${message.id}',
          fallbackDuration: message.duration,
          onTogglePlay: onTogglePlay,
        ),
        if (summaryText.isNotEmpty || summaryPending) ...[
          const SizedBox(height: NeoSpace.s3),
          Text(
            l10n.speechSummaryTitle,
            style: NeoText.caption.copyWith(color: c.ink2, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: NeoSpace.s1),
          if (summaryText.isNotEmpty)
            SelectableText(summaryText, style: NeoText.body.copyWith(color: c.ink))
          else
            Text(l10n.speechSummaryPending, style: NeoText.body.copyWith(color: c.ink2)),
        ],
        if (transcriptText.isNotEmpty) ...[
          const SizedBox(height: NeoSpace.s3),
          if (isTabletDetail || summaryText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: NeoSpace.s1),
              child: Text(
                l10n.speechTranscriptTitle,
                style: NeoText.caption.copyWith(color: c.ink2, fontWeight: FontWeight.w500),
              ),
            ),
          Container(
            padding: const EdgeInsetsDirectional.only(start: NeoSpace.s3),
            decoration: BoxDecoration(
              border: BorderDirectional(start: BorderSide(color: c.lineStrong, width: 2)),
            ),
            child: SelectableText(
              transcriptText,
              key: Key('voicemail_transcript_${message.id}'),
              style: NeoText.body.copyWith(color: c.ink),
            ),
          ),
        ] else if (transcriptStatus == 'pending') ...[
          const SizedBox(height: NeoSpace.s3),
          Text(l10n.speechTranscriptPending, style: NeoText.body.copyWith(color: c.ink2)),
        ] else if (transcriptStatus == 'failed') ...[
          const SizedBox(height: NeoSpace.s3),
          Text(
            l10n.speechTranscriptFailed(transcriptError.isNotEmpty ? transcriptError : l10n.voicemailActionFailed),
            style: NeoText.body.copyWith(color: c.ink2),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: NeoTextButton(
              label: l10n.speechMakeTranscriptAgain,
              onPressed: onRequestTranscript,
            ),
          ),
        ] else if (transcriptStatus == 'done') ...[
          const SizedBox(height: NeoSpace.s3),
          Text(l10n.speechTranscriptSilent, style: NeoText.body.copyWith(color: c.ink2)),
        ],
        const SizedBox(height: NeoSpace.s4),
        Wrap(
          spacing: NeoSpace.s2,
          runSpacing: NeoSpace.s2,
          children: [
            if (message.hasCallerNumber)
              NeoButton(
                key: Key('voicemail_callback_${message.id}'),
                label: l10n.voicemailCallBack,
                icon: NeoIcons.call,
                kind: NeoLayout.of(context).isTablet ? NeoButtonKind.outline : NeoButtonKind.lime,
                onPressed: onCallBack,
              ),
            if (message.isColleague)
              NeoButton(
                key: Key('voicemail_chat_${message.id}'),
                label: l10n.tabsChat,
                icon: NeoIcons.chat,
                onPressed: onOpenChat,
              ),
            NeoButton(
              key: Key('voicemail_toggle_heard_${message.id}'),
              label: message.heard ? l10n.voicemailMarkNew : l10n.voicemailMarkHeard,
              icon: message.heard ? NeoIcons.voicemail : NeoIcons.check,
              onPressed: onToggleHeard,
            ),
            NeoButton(
              key: Key('voicemail_forward_${message.id}'),
              label: l10n.voicemailForward,
              icon: NeoIcons.send,
              onPressed: onForward,
            ),
            NeoButton(
              key: Key('voicemail_delete_${message.id}'),
              label: l10n.deleteLabel,
              icon: NeoIcons.remove,
              onPressed: onDelete,
            ),
          ],
        ),
      ],
    );
  }
}
