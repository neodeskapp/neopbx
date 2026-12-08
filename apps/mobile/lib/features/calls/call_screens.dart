import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import 'call_quality.dart';
import 'call_sheets.dart';
import 'call_state.dart';

/// Responsive geometry for call screens so controls, avatars and typography use
/// the available screen size across small phones (320x568), large phones
/// (430x932), landscape phones and tablet call columns without overflowing or
/// floating in empty space.
@immutable
class CallLayoutMetrics {
  const CallLayoutMetrics({
    required this.landscape,
    required this.maxContentWidth,
    required this.sidePadding,
    required this.bottomPadding,
    required this.topPadding,
    required this.sectionGap,
    required this.avatarSize,
    required this.incomingAvatarSize,
    required this.showActiveAvatar,
    required this.controlSize,
    required this.controlRowGap,
    required this.answerActionSize,
    required this.hangUpHeight,
    required this.nameFontSize,
    required this.metaFontSize,
    required this.timerFontSize,
    required this.resumeMinWidth,
    required this.resumeHeight,
  });

  factory CallLayoutMetrics.compute({required double maxWidth, required double maxHeight, required bool compact}) {
    final safeW = maxWidth.isFinite ? math.max(240.0, maxWidth) : 390.0;
    final safeH = maxHeight.isFinite ? math.max(240.0, maxHeight) : 780.0;
    final landscape = safeW >= 500 && safeW > safeH && safeH < 500;
    final contentWidth = landscape ? math.min(safeW, 760.0) : math.min(safeW, 480.0);
    final sidePadding = contentWidth < 340 ? NeoSpace.s4 : (contentWidth >= 420 ? NeoSpace.s6 : NeoSpace.s5);

    if (landscape) {
      final colWidth = math.max(160.0, (contentWidth - sidePadding * 2 - NeoSpace.s5) / 2);
      final sh = ((safeH - 280.0) / (460.0 - 280.0)).clamp(0.0, 1.0);
      final maxCtrlByWidth = math.max(44.0, (colWidth - 24.0) / 4);
      final maxCtrlByHeight = math.max(44.0, (safeH - 160.0) / 2.6);
      final controlSize = math.min(64.0, math.min(maxCtrlByWidth, maxCtrlByHeight)).clamp(44.0, 64.0).toDouble();
      final shortScale = maxHeight.isFinite ? ((maxHeight - 200.0) / 80.0).clamp(0.0, 1.0) : 1.0;
      final landscapeAnswerSize = maxHeight.isFinite && maxHeight < 280 ? _lerp(48, 60, shortScale) : _lerp(60, 74, sh);
      return CallLayoutMetrics(
        landscape: true,
        maxContentWidth: contentWidth,
        sidePadding: sidePadding,
        bottomPadding: safeH < 340 ? NeoSpace.s2 : NeoSpace.s3,
        topPadding: safeH < 340 ? NeoSpace.s2 : NeoSpace.s3,
        sectionGap: safeH < 340 ? NeoSpace.s2 : NeoSpace.s3,
        avatarSize: 0,
        incomingAvatarSize: _lerp(52, 68, sh),
        showActiveAvatar: false,
        controlSize: controlSize,
        controlRowGap: _lerp(8, 14, sh),
        answerActionSize: landscapeAnswerSize,
        hangUpHeight: _lerp(46, 54, sh),
        nameFontSize: _lerp(20, 26, sh),
        metaFontSize: _lerp(12, 14, sh),
        timerFontSize: _lerp(18, 22, sh),
        resumeMinWidth: math.min(180.0, colWidth),
        resumeHeight: 44,
      );
    }

    final innerWidth = math.max(200.0, contentWidth - sidePadding * 2);
    final sw = ((contentWidth - 320.0) / (430.0 - 320.0)).clamp(0.0, 1.2);
    final sh = ((safeH - 460.0) / (860.0 - 460.0)).clamp(0.0, 1.15);
    final scale = math.min(sw, sh).clamp(0.0, 1.15);
    final sizeScale = (sw * 0.6 + sh * 0.4).clamp(0.0, 1.15);

    final maxControlByWidth = (innerWidth - 30.0) / 4;
    final controlSize = math.min(maxControlByWidth, _lerp(50, 74, sizeScale)).clamp(48.0, 76.0).toDouble();

    final showActiveAvatar = !compact && safeH >= 500;
    final avatarSize = showActiveAvatar ? _lerp(56, 88, scale).clamp(52.0, 92.0).toDouble() : 0.0;
    final incomingAvatarSize = _lerp(64, 96, sizeScale).clamp(56.0, 100.0).toDouble();
    final answerActionSize = _lerp(64, 84, sizeScale).clamp(60.0, 88.0).toDouble();
    final hangUpHeight = _lerp(48, 60, sizeScale).clamp(48.0, 62.0).toDouble();

    return CallLayoutMetrics(
      landscape: false,
      maxContentWidth: contentWidth,
      sidePadding: sidePadding,
      bottomPadding: _lerp(NeoSpace.s3, NeoSpace.s5, sh),
      topPadding: compact ? _lerp(NeoSpace.s2, NeoSpace.s4, sh) : _lerp(NeoSpace.s3, NeoSpace.s6, sh),
      sectionGap: _lerp(NeoSpace.s2, NeoSpace.s5, sh),
      avatarSize: avatarSize,
      incomingAvatarSize: incomingAvatarSize,
      showActiveAvatar: showActiveAvatar,
      controlSize: controlSize,
      controlRowGap: _lerp(NeoSpace.s2, NeoSpace.s5, sh),
      answerActionSize: answerActionSize,
      hangUpHeight: hangUpHeight,
      nameFontSize: _lerp(23, 32, sizeScale).clamp(22.0, 34.0).toDouble(),
      metaFontSize: _lerp(13, 15.5, sizeScale).clamp(13.0, 16.0).toDouble(),
      timerFontSize: _lerp(19, 26, sizeScale).clamp(18.0, 28.0).toDouble(),
      resumeMinWidth: _lerp(180, 232, sw).clamp(160.0, 240.0).toDouble(),
      resumeHeight: _lerp(44, 52, sizeScale).clamp(44.0, 52.0).toDouble(),
    );
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  final bool landscape;
  final double maxContentWidth;
  final double sidePadding;
  final double bottomPadding;
  final double topPadding;
  final double sectionGap;
  final double avatarSize;
  final double incomingAvatarSize;
  final bool showActiveAvatar;
  final double controlSize;
  final double controlRowGap;
  final double answerActionSize;
  final double hangUpHeight;
  final double nameFontSize;
  final double metaFontSize;
  final double timerFontSize;
  final double resumeMinWidth;
  final double resumeHeight;
}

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
  Widget build(BuildContext context) => SafeArea(
    child: state.phase == CallPhase.incoming
        ? IncomingCallScreen(state: state, actions: actions)
        : ActiveCallScreen(state: state, actions: actions),
  );
}

/// A column that fills the screen and scrolls when the text is large, with
/// [bottom] kept at the foot. When [pinBottom] is true, [bottom] stays pinned
/// in the viewport even when the upper content scrolls (for example Hang up on
/// very short screens or at 200 % text).
class _CallFrame extends StatelessWidget {
  const _CallFrame({
    required this.metrics,
    required this.children,
    required this.bottom,
    this.label,
    this.bottomFlex = 2,
    this.pinBottom = false,
  });

  final CallLayoutMetrics metrics;
  final List<Widget> children;
  final Widget bottom;
  final String? label;
  final int bottomFlex;
  final bool pinBottom;

  @override
  Widget build(BuildContext context) {
    final padding = EdgeInsetsDirectional.fromSTEB(metrics.sidePadding, 0, metrics.sidePadding, metrics.bottomPadding);
    return Semantics(
      container: true,
      label: label,
      explicitChildNodes: true,
      child: pinBottom
          ? Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: metrics.maxContentWidth),
                child: Padding(
                  padding: padding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, bodyBox) => SingleChildScrollView(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: bodyBox.maxHeight.isFinite ? bodyBox.maxHeight : 0,
                              ),
                              child: IntrinsicHeight(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    ...children,
                                    Spacer(flex: bottomFlex),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: metrics.sectionGap),
                      bottom,
                    ],
                  ),
                ),
              ),
            )
          : LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight.isFinite ? constraints.maxHeight : 0),
                  child: IntrinsicHeight(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: metrics.maxContentWidth),
                        child: Padding(
                          padding: padding,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ...children,
                              Spacer(flex: bottomFlex),
                              SizedBox(height: metrics.sectionGap),
                              bottom,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = CallLayoutMetrics.compute(
          maxWidth: constraints.maxWidth,
          maxHeight: constraints.maxHeight,
          compact: false,
        );
        final nameStyle = NeoText.callName.copyWith(color: c.ink, fontSize: metrics.nameFontSize, height: 1.15);
        final metaStyle = NeoText.body.copyWith(color: c.ink2, fontSize: metrics.metaFontSize);
        final lineWidget = Text(
          state.line == null ? '' : l10n.callIncomingOn(state.line!),
          textAlign: TextAlign.center,
          style: NeoText.rowTitle.copyWith(color: c.ink),
        );
        final quickActions = Wrap(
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
        );
        final primaryDecisionRow = Row(
          children: [
            Expanded(
              child: Center(
                child: RoundCallAction(
                  label: l10n.decline,
                  tone: CallTone.red,
                  size: metrics.answerActionSize,
                  onPressed: actions.decline,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: RoundCallAction(
                  label: l10n.answer,
                  tone: CallTone.lime,
                  size: metrics.answerActionSize,
                  onPressed: actions.answer,
                ),
              ),
            ),
          ],
        );
        final actionsBlock = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            quickActions,
            SizedBox(height: metrics.sectionGap),
            primaryDecisionRow,
          ],
        );

        if (metrics.landscape) {
          return Semantics(
            container: true,
            label: l10n.callIncomingFrom(party.name),
            explicitChildNodes: true,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: metrics.maxContentWidth),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    metrics.sidePadding,
                    metrics.topPadding,
                    metrics.sidePadding,
                    metrics.bottomPadding,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (state.line != null) ...[lineWidget, SizedBox(height: metrics.sectionGap)],
                                Avatar(
                                  name: party.name,
                                  size: AvatarSize.call,
                                  diameter: metrics.incomingAvatarSize,
                                  ringing: true,
                                ),
                                const SizedBox(height: NeoSpace.s3),
                                Semantics(
                                  header: true,
                                  child: Text(party.name, textAlign: TextAlign.center, style: nameStyle),
                                ),
                                if (meta.isNotEmpty) ...[
                                  const SizedBox(height: NeoSpace.s1),
                                  Text(meta, textAlign: TextAlign.center, style: metaStyle),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: NeoSpace.s5),
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(child: SingleChildScrollView(child: quickActions)),
                            SizedBox(height: metrics.sectionGap),
                            primaryDecisionRow,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return _CallFrame(
          metrics: metrics,
          label: l10n.callIncomingFrom(party.name),
          bottomFlex: 1,
          pinBottom: true,
          bottom: actionsBlock,
          children: [
            Padding(
              padding: EdgeInsets.only(top: metrics.topPadding),
              child: lineWidget,
            ),
            const Spacer(),
            SizedBox(height: metrics.sectionGap),
            Center(
              child: Avatar(
                name: party.name,
                size: AvatarSize.call,
                diameter: metrics.incomingAvatarSize,
                ringing: true,
              ),
            ),
            const SizedBox(height: NeoSpace.s4),
            Semantics(
              header: true,
              child: Text(party.name, textAlign: TextAlign.center, style: nameStyle),
            ),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: NeoSpace.s2),
              Text(meta, textAlign: TextAlign.center, style: metaStyle),
            ],
          ],
        );
      },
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
    final weakText = _weakQualityText(l10n, state);

    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = CallLayoutMetrics.compute(
          maxWidth: constraints.maxWidth,
          maxHeight: constraints.maxHeight,
          compact: compact,
        );
        final timerStyle = NeoText.timer.copyWith(fontSize: metrics.timerFontSize, height: 1.2);
        final Widget timeLine;
        if (reconnecting) {
          timeLine = Text(
            l10n.callReconnecting('${state.reconnectingFor.inSeconds}'),
            style: timerStyle.copyWith(color: c.ink2),
          );
        } else if (held) {
          timeLine = Text(l10n.callOnHold(formatClock(state.heldFor)), style: timerStyle.copyWith(color: c.ink));
        } else if (outgoingPhase) {
          timeLine = Text(
            state.ringingOut ? l10n.callStateRingingOut : l10n.callStateDialing,
            style: timerStyle.copyWith(color: c.ink2),
          );
        } else {
          timeLine = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(formatClock(state.elapsed), style: timerStyle.copyWith(color: c.ink)),
              const SizedBox(width: NeoSpace.s3),
              QualityBars(
                weak: state.quality == CallQuality.weak,
                semanticLabel: state.quality == CallQuality.weak ? l10n.callWeak : l10n.callGood,
              ),
            ],
          );
        }

        final nameStyle = NeoText.callName.copyWith(
          color: held ? c.ink2 : c.ink,
          fontSize: metrics.nameFontSize,
          height: 1.15,
        );
        final metaStyle = NeoText.body.copyWith(color: c.ink2, fontSize: metrics.metaFontSize);

        final headerBlock = Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (metrics.showActiveAvatar) ...[
              Avatar(name: party.name, size: AvatarSize.call, diameter: metrics.avatarSize),
              SizedBox(height: metrics.sectionGap < NeoSpace.s3 ? NeoSpace.s2 : NeoSpace.s4),
            ],
            Semantics(
              header: true,
              child: Text(party.name, textAlign: TextAlign.center, style: nameStyle),
            ),
            if (meta.isNotEmpty) ...[
              const SizedBox(height: NeoSpace.s1),
              Text(meta, textAlign: TextAlign.center, style: metaStyle),
            ],
            SizedBox(height: metrics.sectionGap < NeoSpace.s3 ? NeoSpace.s2 : NeoSpace.s3),
            Semantics(liveRegion: reconnecting, child: timeLine),
            if (state.remoteHeld && !reconnecting && !held && !outgoingPhase) ...[
              const SizedBox(height: NeoSpace.s1),
              Text(l10n.callStateRemoteHeld, textAlign: TextAlign.center, style: metaStyle),
            ],
            if (state.quality == CallQuality.weak && !reconnecting && !held && !outgoingPhase) ...[
              const SizedBox(height: NeoSpace.s1),
              Text(
                weakText,
                textAlign: TextAlign.center,
                style: metaStyle.copyWith(color: c.amber),
              ),
            ],
            if (state.notice != null && state.notice!.isNotEmpty) ...[
              const SizedBox(height: NeoSpace.s2),
              Text(state.notice!, textAlign: TextAlign.center, style: metaStyle),
            ],
          ],
        );

        final resumeBlock = held && !moved
            ? Padding(
                padding: EdgeInsets.only(top: metrics.sectionGap < NeoSpace.s3 ? NeoSpace.s2 : NeoSpace.s4),
                child: Center(
                  child: CallPillButton(
                    label: l10n.callResume,
                    icon: NeoIcons.resume,
                    tone: CallTone.lime,
                    height: metrics.resumeHeight,
                    minWidth: metrics.resumeMinWidth,
                    onPressed: () => actions.setHeld(false),
                  ),
                ),
              )
            : null;

        final optionsRows = [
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
        ];

        final textScale = MediaQuery.textScalerOf(context).scale(1);
        final waitingContainerWidth = metrics.landscape
            ? (metrics.maxContentWidth - metrics.sidePadding * 2 - NeoSpace.s5) / 2
            : metrics.maxContentWidth - metrics.sidePadding * 2;
        final stackWaitingButtons = textScale >= 1.35 || waitingContainerWidth < 296;
        final hangUp = HangUpButton(label: l10n.callHangUp, height: metrics.hangUpHeight, onPressed: actions.hangUp);

        if (metrics.landscape) {
          return Semantics(
            container: true,
            label: l10n.callWith(party.name),
            explicitChildNodes: true,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: metrics.maxContentWidth),
                child: Padding(
                  padding: EdgeInsetsDirectional.fromSTEB(
                    metrics.sidePadding,
                    metrics.topPadding,
                    metrics.sidePadding,
                    metrics.bottomPadding,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    if (state.waiting != null)
                                      _Waiting(state: state, actions: actions, stackButtons: stackWaitingButtons),
                                    if (state.onHoldCall != null) ...[
                                      _HeldRow(state: state, actions: actions),
                                      _PairBar(state: state, actions: actions),
                                    ],
                                    SizedBox(height: metrics.sectionGap),
                                    headerBlock,
                                    ?resumeBlock,
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: metrics.sectionGap),
                            hangUp,
                          ],
                        ),
                      ),
                      const SizedBox(width: NeoSpace.s5),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            child: moved
                                ? _Moved(state: state, actions: actions)
                                : Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      _Controls(
                                        state: state,
                                        actions: actions,
                                        disabled: reconnecting,
                                        controlSize: metrics.controlSize,
                                        rowGap: metrics.controlRowGap,
                                      ),
                                      SizedBox(height: metrics.sectionGap),
                                      ...optionsRows,
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return _CallFrame(
          metrics: metrics,
          label: l10n.callWith(party.name),
          pinBottom: true,
          // Hang up stays where it is, also while the call reconnects.
          bottom: hangUp,
          children: [
            if (state.waiting != null) _Waiting(state: state, actions: actions, stackButtons: stackWaitingButtons),
            if (state.onHoldCall != null) ...[
              _HeldRow(state: state, actions: actions),
              _PairBar(state: state, actions: actions),
            ],
            if (!compact) const Spacer(),
            Padding(
              padding: EdgeInsets.only(top: metrics.topPadding),
              child: headerBlock,
            ),
            ?resumeBlock,
            if (moved) ...[
              const Spacer(),
              _Moved(state: state, actions: actions),
            ] else ...[
              const Spacer(flex: 2),
              SizedBox(height: metrics.sectionGap),
              _Controls(
                state: state,
                actions: actions,
                disabled: reconnecting,
                controlSize: metrics.controlSize,
                rowGap: metrics.controlRowGap,
              ),
              const Spacer(),
              SizedBox(height: metrics.sectionGap),
              ...optionsRows,
            ],
          ],
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.state,
    required this.actions,
    required this.disabled,
    required this.controlSize,
    required this.rowGap,
  });

  final CallViewState state;
  final CallActions actions;
  final bool disabled;
  final double controlSize;
  final double rowGap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    VoidCallback? on(VoidCallback f) => disabled ? null : f;
    final controls = <Widget>[
      CallControl(
        icon: state.muted ? NeoIcons.micOff : NeoIcons.mic,
        label: l10n.mute,
        size: controlSize,
        on: state.muted,
        onPressed: on(() => actions.setMuted(!state.muted)),
      ),
      CallControl(
        icon: NeoIcons.hold,
        label: l10n.hold,
        size: controlSize,
        on: state.phase == CallPhase.held,
        onPressed: on(() => actions.setHeld(state.phase != CallPhase.held)),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.dialPad,
          label: l10n.keypad,
          size: controlSize,
          onPressed: on(() => showKeypadSheet(context, actions: actions, anchor: anchor)),
        ),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.audio,
          label: l10n.audio,
          size: controlSize,
          onPressed: state.audioRouteItems.isEmpty && state.audioRoutes.isEmpty
              ? null
              : on(() => showAudioSheet(context, state: state, actions: actions, anchor: anchor)),
        ),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.transfer,
          label: l10n.callTransfer,
          size: controlSize,
          onPressed: state.transferAllowed
              ? on(() => showTransferSheet(context, name: state.party.name, actions: actions, anchor: anchor))
              : null,
        ),
      ),
      Builder(
        builder: (anchor) => CallControl(
          icon: NeoIcons.addPerson,
          label: l10n.callAddPerson,
          size: controlSize,
          onPressed: on(() => showAddPersonSheet(context, actions: actions, anchor: anchor)),
        ),
      ),
      CallControl(
        icon: NeoIcons.record,
        label: l10n.record,
        size: controlSize,
        on: state.recording,
        labelWidget: state.recording ? RecordingLabel(time: formatClock(state.recordingFor)) : null,
        onPressed: state.recordAllowed ? on(() => actions.setRecording(!state.recording)) : null,
      ),
      CallControl(
        icon: NeoIcons.video,
        label: l10n.callVideo,
        size: controlSize,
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
            if (row > 0) SizedBox(height: rowGap),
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
  const _Waiting({required this.state, required this.actions, this.stackButtons = false});

  final CallViewState state;
  final CallActions actions;
  final bool stackButtons;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.neo;
    final waiting = state.waiting!;
    final line = [
      if (state.waitingLine != null) l10n.callIncomingOn(state.waitingLine!),
      if (waiting.number.isNotEmpty) waiting.number,
    ].join(', ');
    final declineButton = CallPillButton(
      label: l10n.decline,
      icon: NeoIcons.end,
      tone: CallTone.red,
      onPressed: actions.decline,
    );
    final answerButton = CallPillButton(
      label: l10n.callHoldAnswer,
      icon: NeoIcons.call,
      tone: CallTone.lime,
      onPressed: actions.holdAndAnswer,
    );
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
            if (stackButtons)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  declineButton,
                  const SizedBox(height: NeoSpace.s2),
                  answerButton,
                ],
              )
            else
              Row(
                children: [
                  Expanded(flex: 3, child: declineButton),
                  const SizedBox(width: NeoSpace.s2),
                  Expanded(flex: 5, child: answerButton),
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
