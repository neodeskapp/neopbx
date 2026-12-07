import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'call_quality.dart';
import 'call_sheets.dart';
import 'call_state.dart';

/// "01:38", "1:02:05".
String formatClock(Duration d) {
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// The one entry point the shell uses for a call: the incoming call or the
/// call itself.
class CallView extends StatelessWidget {
  const CallView({required this.state, required this.actions, super.key});

  final CallViewState state;
  final CallActions actions;

  @override
  Widget build(BuildContext context) => state.phase == CallPhase.incoming
      ? IncomingCallScreen(state: state, actions: actions)
      : ActiveCallScreen(state: state, actions: actions);
}

/// A column that fills the screen and scrolls when the text is large, with
/// [bottom] kept at the foot.
class _CallFrame extends StatelessWidget {
  const _CallFrame({required this.children, required this.bottom, this.label});

  final List<Widget> children;
  final Widget bottom;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: label,
    explicitChildNodes: true,
    child: LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: IntrinsicHeight(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, 0, NeoSpace.s5, NeoSpace.s5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ...children,
                  const Spacer(),
                  const SizedBox(height: NeoSpace.s5),
                  bottom,
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// The incoming call: the line it came in on, the caller, Send to voicemail
/// and Reply with a message, and Decline and Answer.
class IncomingCallScreen extends StatelessWidget {
  const IncomingCallScreen({required this.state, required this.actions, super.key});

  final CallViewState state;
  final CallActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final party = state.party;
    final meta = [if (party.number.isNotEmpty) party.number, ?party.detail].join(', ');
    return _CallFrame(
      label: l10n.callIncomingFrom(party.name),
      bottom: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: NeoSpace.s2,
            children: [
              NeoTextButton(label: l10n.callSendVoicemail, onPressed: actions.sendToVoicemail),
              Builder(
                builder: (anchor) => NeoTextButton(
                  label: l10n.callReply,
                  onPressed: () => showReplySheet(context, name: party.name, actions: actions, anchor: anchor),
                ),
              ),
            ],
          ),
          const SizedBox(height: NeoSpace.s5),
          Row(
            children: [
              Expanded(
                child: Center(
                  child: RoundCallAction(label: l10n.decline, tone: CallTone.red, onPressed: actions.decline),
                ),
              ),
              Expanded(
                child: Center(
                  child: RoundCallAction(label: l10n.answer, tone: CallTone.lime, onPressed: actions.answer),
                ),
              ),
            ],
          ),
        ],
      ),
      children: [
        Padding(
          padding: const EdgeInsets.only(top: NeoSpace.s6),
          child: Text(
            state.line == null ? '' : l10n.callIncomingOn(state.line!),
            textAlign: TextAlign.center,
            style: NeoText.rowTitle.copyWith(color: c.ink),
          ),
        ),
        const Spacer(),
        const SizedBox(height: NeoSpace.s5),
        Center(
          child: Avatar(name: party.name, size: AvatarSize.call, ringing: true),
        ),
        const SizedBox(height: NeoSpace.s4),
        Semantics(
          header: true,
          child: Text(
            party.name,
            textAlign: TextAlign.center,
            style: NeoText.callName.copyWith(color: c.ink),
          ),
        ),
        if (meta.isNotEmpty) ...[
          const SizedBox(height: NeoSpace.s2),
          Text(
            meta,
            textAlign: TextAlign.center,
            style: NeoText.body.copyWith(color: c.ink2),
          ),
        ],
      ],
    );
  }
}

/// The call: in a call, on hold, two calls, a second call ringing, weak
/// connection, reconnecting and call moved, all from [state].
class ActiveCallScreen extends StatelessWidget {
  const ActiveCallScreen({required this.state, required this.actions, super.key});

  final CallViewState state;
  final CallActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final party = state.party;
    final reconnecting = state.phase == CallPhase.reconnecting;
    final held = state.phase == CallPhase.held;
    final moved = state.phase == CallPhase.moved;
    final compact = state.onHoldCall != null || state.waiting != null;
    final number = party.number;

    final String meta;
    if (state.line != null) {
      meta = l10n.callOnLineFrom(state.line!, number);
    } else if (number.isEmpty || number == party.name) {
      meta = '';
    } else {
      meta = state.outgoing ? l10n.callYouCalled(number) : l10n.callCalledYou(number);
    }

    final outgoingPhase = state.phase == CallPhase.outgoing;
    final Widget timeLine;
    if (reconnecting) {
      timeLine = Text(
        l10n.callReconnecting('${state.reconnectingFor.inSeconds}'),
        style: NeoText.timer.copyWith(color: c.ink2),
      );
    } else if (held) {
      timeLine = Text(l10n.callOnHold(formatClock(state.heldFor)), style: NeoText.timer.copyWith(color: c.ink));
    } else if (outgoingPhase) {
      timeLine = Text(
        state.ringingOut ? l10n.callStateRingingOut : l10n.callStateDialing,
        style: NeoText.timer.copyWith(color: c.ink2),
      );
    } else {
      timeLine = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(formatClock(state.elapsed), style: NeoText.timer.copyWith(color: c.ink)),
          const SizedBox(width: NeoSpace.s3),
          QualityBars(
            weak: state.quality == CallQuality.weak,
            semanticLabel: state.quality == CallQuality.weak ? l10n.callWeak : l10n.callGood,
          ),
        ],
      );
    }

    final weakText = _weakQualityText(l10n, state);

    return _CallFrame(
      label: l10n.callWith(party.name),
      // Hang up stays where it is, also while the call reconnects.
      bottom: HangUpButton(label: l10n.callHangUp, onPressed: actions.hangUp),
      children: [
        if (state.waiting != null) _Waiting(state: state, actions: actions),
        if (state.onHoldCall != null) ...[
          _HeldRow(state: state, actions: actions),
          _PairBar(state: state, actions: actions),
        ],
        Padding(
          padding: EdgeInsets.only(top: compact ? NeoSpace.s5 : NeoSpace.s6),
          child: Column(
            children: [
              if (!compact) ...[Avatar(name: party.name, size: AvatarSize.call), const SizedBox(height: NeoSpace.s4)],
              Semantics(
                header: true,
                child: Text(
                  party.name,
                  textAlign: TextAlign.center,
                  style: NeoText.callName.copyWith(color: held ? c.ink2 : c.ink),
                ),
              ),
              if (meta.isNotEmpty) ...[
                const SizedBox(height: NeoSpace.s1),
                Text(
                  meta,
                  textAlign: TextAlign.center,
                  style: NeoText.body.copyWith(color: c.ink2),
                ),
              ],
              const SizedBox(height: NeoSpace.s3),
              Semantics(liveRegion: reconnecting, child: timeLine),
              if (state.remoteHeld && !reconnecting && !held && !outgoingPhase) ...[
                const SizedBox(height: NeoSpace.s1),
                Text(
                  l10n.callStateRemoteHeld,
                  textAlign: TextAlign.center,
                  style: NeoText.body.copyWith(color: c.ink2),
                ),
              ],
              if (state.quality == CallQuality.weak && !reconnecting && !held && !outgoingPhase) ...[
                const SizedBox(height: NeoSpace.s1),
                Text(
                  weakText,
                  textAlign: TextAlign.center,
                  style: NeoText.body.copyWith(color: c.amber),
                ),
              ],
              if (state.notice != null && state.notice!.isNotEmpty) ...[
                const SizedBox(height: NeoSpace.s2),
                Text(
                  state.notice!,
                  textAlign: TextAlign.center,
                  style: NeoText.body.copyWith(color: c.ink2),
                ),
              ],
            ],
          ),
        ),
        if (held && !moved)
          Padding(
            padding: const EdgeInsets.only(top: NeoSpace.s4),
            child: Center(
              child: CallPillButton(
                label: l10n.callResume,
                icon: NeoIcons.resume,
                tone: CallTone.lime,
                height: 48,
                minWidth: 200,
                onPressed: () => actions.setHeld(false),
              ),
            ),
          ),
        if (moved)
          _Moved(state: state, actions: actions)
        else ...[
          Padding(
            padding: EdgeInsets.only(top: compact ? NeoSpace.s5 : NeoSpace.s6),
            child: _Controls(state: state, actions: actions, disabled: reconnecting),
          ),
          const SizedBox(height: NeoSpace.s5),
          const Hairline(),
          LineRow(
            icon: NeoIcons.noise,
            label: l10n.callNoise,
            switchValue: state.noiseSuppression,
            onPressed: reconnecting ? null : () => actions.setNoiseSuppression(!state.noiseSuppression),
          ),
          Builder(
            builder: (anchor) => LineRow(
              icon: NeoIcons.move,
              label: l10n.callMove,
              onPressed: reconnecting || !state.moveAllowed || state.devices.isEmpty
                  ? null
                  : () => showMoveSheet(context, state: state, actions: actions, anchor: anchor),
            ),
          ),
        ],
      ],
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.state, required this.actions, required this.disabled});

  final CallViewState state;
  final CallActions actions;
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    VoidCallback? on(VoidCallback f) => disabled ? null : f;
    final controls = <Widget>[
      CallControl(
        icon: state.muted ? NeoIcons.micOff : NeoIcons.mic,
        label: l10n.mute,
        on: state.muted,
        onPressed: on(() => actions.setMuted(!state.muted)),
      ),
      CallControl(
        icon: NeoIcons.hold,
        label: l10n.hold,
        on: state.phase == CallPhase.held,
        onPressed: on(() => actions.setHeld(state.phase != CallPhase.held)),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.dialPad,
          label: l10n.keypad,
          onPressed: on(() => showKeypadSheet(context, actions: actions, anchor: anchor)),
        ),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.audio,
          label: l10n.audio,
          onPressed: state.audioRouteItems.isEmpty && state.audioRoutes.isEmpty
              ? null
              : on(() => showAudioSheet(context, state: state, actions: actions, anchor: anchor)),
        ),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.transfer,
          label: l10n.callTransfer,
          onPressed: state.transferAllowed
              ? on(() => showTransferSheet(context, name: state.party.name, actions: actions, anchor: anchor))
              : null,
        ),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.addPerson,
          label: l10n.callAddPerson,
          onPressed: on(() => showAddPersonSheet(context, actions: actions, anchor: anchor)),
        ),
      ),
      CallControl(
        icon: NeoIcons.record,
        label: l10n.record,
        on: state.recording,
        labelWidget: state.recording ? RecordingLabel(time: formatClock(state.recordingFor)) : null,
        onPressed: state.recordAllowed ? on(() => actions.setRecording(!state.recording)) : null,
      ),
      CallControl(
        icon: NeoIcons.video,
        label: l10n.callVideo,
        on: state.video,
        onPressed: state.videoAllowed ? on(() => actions.setVideo(!state.video)) : null,
      ),
    ];
    return Semantics(
      container: true,
      label: l10n.callControls,
      explicitChildNodes: true,
      child: Column(
        children: [
          for (var row = 0; row < 2; row++) ...[
            if (row > 0) const SizedBox(height: NeoSpace.s4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [for (var i = 0; i < 4; i++) Expanded(child: Center(child: controls[row * 4 + i]))],
            ),
          ],
        ],
      ),
    );
  }
}

/// A second call ringing during this one: Decline and Hold and answer.
class _Waiting extends StatelessWidget {
  const _Waiting({required this.state, required this.actions});

  final CallViewState state;
  final CallActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final waiting = state.waiting!;
    final line = [
      if (state.waitingLine != null) l10n.callIncomingOn(state.waitingLine!),
      if (waiting.number.isNotEmpty) waiting.number,
    ].join(', ');
    return Semantics(
      container: true,
      label: l10n.callSecondCall,
      explicitChildNodes: true,
      child: Container(
        margin: const EdgeInsets.only(top: NeoSpace.s3),
        padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s4, NeoSpace.s3, NeoSpace.s4, NeoSpace.s4),
        decoration: BoxDecoration(
          border: Border.all(color: c.lineStrong),
          borderRadius: BorderRadius.circular(NeoRadius.l),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(waiting.name, style: NeoText.rowTitle.copyWith(color: c.ink)),
            if (line.isNotEmpty) Text(line, style: NeoText.body.copyWith(color: c.ink2)),
            const SizedBox(height: NeoSpace.s3),
            Row(
              children: [
                Expanded(
                  child: CallPillButton(
                    label: l10n.decline,
                    icon: NeoIcons.end,
                    tone: CallTone.red,
                    onPressed: actions.decline,
                  ),
                ),
                const SizedBox(width: NeoSpace.s2),
                Expanded(
                  flex: 2,
                  child: CallPillButton(
                    label: l10n.callHoldAnswer,
                    icon: NeoIcons.call,
                    tone: CallTone.lime,
                    onPressed: actions.holdAndAnswer,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// The call on hold while another is up: tap to swap.
class _HeldRow extends StatelessWidget {
  const _HeldRow({required this.state, required this.actions});

  final CallViewState state;
  final CallActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final held = state.onHoldCall!;
    return NeoPressable(
      onPressed: actions.swap,
      semanticLabel: l10n.callHeldRow(held.name),
      builder: (context, s) => Container(
        margin: const EdgeInsets.only(top: NeoSpace.s2),
        constraints: const BoxConstraints(minHeight: 64),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s1),
        decoration: BoxDecoration(
          color: s.pressed ? c.pressed : null,
          border: s.focused ? Border.all(color: c.focus, width: 2) : Border(bottom: BorderSide(color: c.line)),
        ),
        child: Row(
          children: [
            Avatar(name: held.name, size: AvatarSize.small),
            const SizedBox(width: NeoSpace.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    held.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: NeoText.rowTitle.copyWith(color: c.ink),
                  ),
                  Text(l10n.callOnHold(formatClock(state.onHoldFor)), style: NeoText.body.copyWith(color: c.ink2)),
                ],
              ),
            ),
            Icon(NeoIcons.hold, color: c.ink2),
          ],
        ),
      ),
    );
  }
}

/// Swap, Join and, during Ask first, Transfer.
class _PairBar extends StatelessWidget {
  const _PairBar({required this.state, required this.actions});

  final CallViewState state;
  final CallActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    Widget pair(String label, IconData icon, VoidCallback onPressed) => NeoPressable(
      onPressed: onPressed,
      builder: (context, s) => Container(
        constraints: const BoxConstraints(minHeight: NeoSize.touch),
        padding: const EdgeInsetsDirectional.symmetric(horizontal: NeoSpace.s4),
        decoration: BoxDecoration(
          color: s.pressed ? c.pressed : null,
          borderRadius: BorderRadius.circular(NeoRadius.round),
          border: Border.all(color: s.focused ? c.focus : c.lineStrong, width: s.focused ? 2 : 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: c.ink),
            const SizedBox(width: NeoSpace.s2),
            Text(label, style: NeoText.bodyStrong.copyWith(color: c.ink)),
          ],
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(vertical: NeoSpace.s3),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: NeoSpace.s2,
        runSpacing: NeoSpace.s2,
        children: [
          pair(l10n.callSwap, NeoIcons.swap, actions.swap),
          if (state.joinAllowed) pair(l10n.callJoin, NeoIcons.join, actions.join),
          if (state.consulting) pair(l10n.callTransfer, NeoIcons.transfer, actions.completeTransfer),
        ],
      ),
    );
  }
}

/// "Now on Desktop app" and "Move back to this phone".
class _Moved extends StatelessWidget {
  const _Moved({required this.state, required this.actions});

  final CallViewState state;
  final CallActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    return Container(
      margin: const EdgeInsets.only(top: NeoSpace.s6),
      padding: const EdgeInsets.symmetric(vertical: NeoSpace.s5),
      decoration: BoxDecoration(
        border: Border.symmetric(horizontal: BorderSide(color: c.line)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(NeoIcons.desktop, color: c.ink),
              const SizedBox(width: NeoSpace.s2),
              Flexible(
                child: Text(l10n.callNowOn(state.movedTo ?? ''), style: NeoText.rowTitle.copyWith(color: c.ink)),
              ),
            ],
          ),
          const SizedBox(height: NeoSpace.s4),
          NeoButton(label: l10n.callMoveBack, onPressed: actions.moveBack),
        ],
      ),
    );
  }
}

/// Formats the call quality level and reason in words when a real quality
/// stretch is available, falling back to [AppLocalizations.callWeakNote] for
/// static samples.
String _weakQualityText(AppLocalizations l10n, CallViewState state) {
  final reason = state.qualityReason;
  if (reason == null) return l10n.callWeakNote;
  final levelText = state.qualityLevel == QualityLevel.fair ? l10n.callQualityFair : l10n.callQualityPoor;
  final reasonText = switch (reason) {
    QualityReason.packetLoss => l10n.callQualityReasonPacketLoss,
    QualityReason.latency => l10n.callQualityReasonLatency,
    QualityReason.jitter => l10n.callQualityReasonJitter,
    QualityReason.noAudio => l10n.callQualityReasonNoAudio,
  };
  return l10n.callQualityLine(levelText, reasonText);
}

/// "Allow the microphone": shown when a call is placed or taken while the
/// microphone is blocked.
class NoMicrophoneScreen extends StatelessWidget {
  const NoMicrophoneScreen({required this.actions, super.key});

  final CallActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: NeoSpace.s5, vertical: NeoSpace.s6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const StateMark(icon: NeoIcons.micOff),
            const SizedBox(height: NeoSpace.s5),
            Semantics(
              header: true,
              child: Text(
                l10n.callMicTitle,
                textAlign: TextAlign.center,
                style: NeoText.pageTitle.copyWith(color: context.neo.ink),
              ),
            ),
            const SizedBox(height: NeoSpace.s3),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 300),
              child: Text(
                l10n.callMicText,
                textAlign: TextAlign.center,
                style: NeoText.body.copyWith(color: context.neo.ink2),
              ),
            ),
            const SizedBox(height: NeoSpace.s5),
            NeoButton(label: l10n.callMicOpen, kind: NeoButtonKind.primary, onPressed: actions.openMicrophoneSettings),
          ],
        ),
      ),
    );
  }
}
