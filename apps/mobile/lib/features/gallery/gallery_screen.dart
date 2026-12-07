import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../calls/call_samples.dart';
import '../calls/call_screens.dart';
import '../calls/call_state.dart';

/// Every component of the design with its states, and every call screen.
/// Only in debug builds (Settings, Component gallery). Its texts are the
/// developers', in English.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    backgroundColor: context.neo.bg,
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsetsDirectional.fromSTEB(NeoSpace.s5, 0, NeoSpace.s5, NeoSpace.s7),
        children: [
          PageBar(backLabel: context.l10n.commonBack, onBack: () => context.pop()),
          const PageTitle('Component gallery'),
          for (final section in gallerySections(context)) ...[
            GroupLabel(section.$1),
            const Hairline(),
            const SizedBox(height: NeoSpace.s3),
            section.$2,
            const SizedBox(height: NeoSpace.s3),
          ],
          const GroupLabel('Call screens'),
          const Hairline(),
          for (final e in CallSamples.all.entries)
            NeoRow(
              title: e.key,
              trailing: const Icon(NeoIcons.next),
              onPressed: () =>
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => CallPreview(state: e.value))),
            ),
          NeoRow(
            title: 'no-microphone',
            trailing: const Icon(NeoIcons.next),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const CallPreview())),
          ),
        ],
      ),
    ),
  );
}

/// A call screen alone, as the shell shows it; without [state] the
/// microphone prompt.
class CallPreview extends StatelessWidget {
  const CallPreview({super.key, this.state});

  final CallViewState? state;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.neo.bg,
    body: SafeArea(
      child: state == null
          ? const NoMicrophoneScreen(actions: CallActions.none)
          : CallView(state: state!, actions: CallActions.none),
    ),
  );
}

/// The sections of the gallery: a name and the components with their states.
/// The golden tests draw the same sections.
List<(String, Widget)> gallerySections(BuildContext context) {
  const pad = DialPadLabels(star: 'Star', hash: 'Hash', plus: 'Add a plus sign', erase: 'Delete the last character');
  Widget wrap(List<Widget> children) => Wrap(
    spacing: NeoSpace.s3,
    runSpacing: NeoSpace.s3,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
  return [
    (
      'Typed number',
      Column(
        children: const [
          TypedNumber(text: '', placeholder: 'Type a name or number', emptyLabel: 'Nothing typed'),
          TypedNumber(text: '202', placeholder: '', emptyLabel: ''),
          TypedNumber(text: '+49 30 23125 417', placeholder: '', emptyLabel: ''),
          TypedNumber(text: '+49 30 23125 417 0049 30 23125', placeholder: '', emptyLabel: ''),
        ],
      ),
    ),
    (
      'Dial pad',
      Center(
        child: Column(
          children: [
            DialPad(labels: pad, onKey: (_) {}, onErase: () {}),
            const SizedBox(height: NeoSpace.s3),
            DialPad(labels: pad, onKey: (_) {}, plusEnabled: false, keySize: 56),
          ],
        ),
      ),
    ),
    (
      'Call buttons',
      Column(
        children: [
          CallButton(label: 'Call', onPressed: () {}),
          const SizedBox(height: NeoSpace.s3),
          const CallButton(label: 'Call'),
          const SizedBox(height: NeoSpace.s3),
          HangUpButton(label: 'Hang up', onPressed: () {}),
          const SizedBox(height: NeoSpace.s3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              RoundCallAction(label: 'Decline', tone: CallTone.red, onPressed: () {}),
              RoundCallAction(label: 'Answer', tone: CallTone.lime, onPressed: () {}),
            ],
          ),
          const SizedBox(height: NeoSpace.s3),
          wrap([
            CallPillButton(label: 'Decline', icon: NeoIcons.end, tone: CallTone.red, onPressed: () {}),
            CallPillButton(label: 'Hold and answer', icon: NeoIcons.call, tone: CallTone.lime, onPressed: () {}),
            CallPillButton(
              label: 'Resume',
              icon: NeoIcons.resume,
              tone: CallTone.lime,
              height: 48,
              minWidth: 200,
              onPressed: () {},
            ),
          ]),
        ],
      ),
    ),
    (
      'Buttons',
      wrap([
        NeoButton(label: 'Chat', icon: NeoIcons.chat, onPressed: () {}),
        NeoButton(label: 'Done', kind: NeoButtonKind.primary, onPressed: () {}),
        NeoButton(label: 'Call back', icon: NeoIcons.call, kind: NeoButtonKind.lime, onPressed: () {}),
        const NeoButton(label: 'Send now'),
        NeoTextButton(label: 'Send to voicemail', onPressed: () {}),
        NeoIconButton(icon: NeoIcons.settings, label: 'Settings', onPressed: () {}),
        NeoIconButton(icon: NeoIcons.call, label: 'Call', outline: true, onPressed: () {}),
        NeoIconButton(icon: NeoIcons.star, label: 'Favourites only', outline: true, on: true, onPressed: () {}),
        const NeoIconButton(icon: NeoIcons.call, label: 'Call', outline: true),
      ]),
    ),
    (
      'Call controls',
      Column(
        children: [
          wrap([
            CallControl(icon: NeoIcons.mic, label: 'Mute', on: false, onPressed: () {}),
            CallControl(icon: NeoIcons.micOff, label: 'Mute', on: true, onPressed: () {}),
            CallControl(icon: NeoIcons.dialPad, label: 'Keypad', onPressed: () {}),
            const CallControl(icon: NeoIcons.video, label: 'Video', on: false),
            CallControl(
              icon: NeoIcons.record,
              label: 'Record',
              on: true,
              labelWidget: const RecordingLabel(time: '00:12'),
              onPressed: () {},
            ),
          ]),
          const SizedBox(height: NeoSpace.s3),
          wrap(const [
            QualityBars(weak: false, semanticLabel: 'Good connection'),
            QualityBars(weak: true, semanticLabel: 'Weak connection'),
          ]),
        ],
      ),
    ),
    (
      'Rows',
      Column(
        children: [
          const Hairline(),
          NeoRow(
            leading: const Icon(NeoIcons.incoming),
            title: 'Nordlicht Bäckerei',
            subtitle: 'Incoming on the Support line',
            trailing: const Text('09:42'),
            onPressed: () {},
          ),
          NeoRow(
            leading: const Icon(NeoIcons.missed),
            title: 'Praxis Dr. Albrecht',
            subtitle: 'Missed, 030 23125 234',
            trailing: const Text('09:18'),
            emphasized: true,
            onPressed: () {},
          ),
          NeoRow(
            leading: const Avatar(name: 'Jonas Weber'),
            title: 'Jonas Weber',
            subtitle: 'Extension 201',
            trailing: const PresenceLabel(kind: PresenceKind.available, label: 'Available'),
            selected: true,
            onPressed: () {},
          ),
          LineRow(icon: NeoIcons.noise, label: 'Noise suppression', switchValue: true, onPressed: () {}),
          LineRow(icon: NeoIcons.noise, label: 'Noise suppression', switchValue: false, onPressed: () {}),
          LineRow(icon: NeoIcons.move, label: 'Move this call', onPressed: () {}),
          const LineRow(icon: NeoIcons.move, label: 'Move this call'),
          OptionRow(title: 'Fernhill IT', subtitle: 'Clara Fernhill, extension 200', selected: true, onPressed: () {}),
          OptionRow(
            title: 'Kanzlei Voss & Partner',
            subtitle: 'Clara Fernhill, IT support',
            selected: false,
            onPressed: () {},
          ),
          OptionRow(
            leading: const Avatar(name: 'Ben Schulz', size: AvatarSize.small),
            title: 'Ben Schulz',
            subtitleWidget: const PresenceLabel(kind: PresenceKind.doNotDisturb, label: 'Do not disturb'),
            end: '301',
            selected: false,
            disabled: true,
          ),
          FilterChips<String>(
            values: const ['All', 'Missed', 'Incoming', 'Outgoing'],
            selected: 'All',
            labelOf: (v) => v,
            onChanged: (_) {},
          ),
        ],
      ),
    ),
    (
      'Presence and avatars',
      wrap(const [
        Avatar(name: 'Nordlicht Bäckerei', size: AvatarSize.call),
        Avatar(name: 'Mira Novak', size: AvatarSize.medium),
        Avatar(name: 'Lea Brandt'),
        Avatar(name: 'Ben Schulz', size: AvatarSize.small),
        PresenceLabel(kind: PresenceKind.available, label: 'Available'),
        PresenceLabel(kind: PresenceKind.onCall, label: 'On a call'),
        PresenceLabel(kind: PresenceKind.away, label: 'Away'),
        PresenceLabel(kind: PresenceKind.doNotDisturb, label: 'Do not disturb'),
        PresenceLabel(kind: PresenceKind.offline, label: 'Offline'),
      ]),
    ),
    (
      'Bars',
      Column(
        children: [
          NeoTopBar(
            logoLabel: 'NeoPBX',
            system: PickerButton(
              label: 'Fernhill IT',
              semanticLabel: 'Phone system: Fernhill IT. Switch',
              onPressed: () {},
            ),
            settings: NeoIconButton(icon: NeoIcons.settings, label: 'Settings', onPressed: () {}),
          ),
          const SizedBox(height: NeoSpace.s3),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusButton(
              kind: PresenceKind.available,
              label: 'Available',
              semanticLabel: 'Your status: Available. Change status',
              onPressed: () {},
            ),
          ),
          const SizedBox(height: NeoSpace.s3),
          NeoTabBar(
            current: 2,
            onSelected: (_) {},
            tabs: const [
              NeoTab(icon: NeoIcons.team, label: 'Team'),
              NeoTab(icon: NeoIcons.contacts, label: 'Contacts'),
              NeoTab(icon: NeoIcons.dialPad, label: 'Dial pad'),
              NeoTab(icon: NeoIcons.recent, label: 'Recent'),
              NeoTab(icon: NeoIcons.chat, label: 'Chat'),
              NeoTab(icon: NeoIcons.voicemail, label: 'Voicemail'),
            ],
          ),
          const SizedBox(height: NeoSpace.s3),
          NeoListTabs(tabs: const ['Team', 'Contacts', 'Recent', 'Chat', 'Voicemail'], current: 2, onSelected: (_) {}),
          const SizedBox(height: NeoSpace.s3),
          ReturnToCallStrip(name: 'Nordlicht Bäckerei', time: '01:38', label: 'Back to the call', onPressed: () {}),
        ],
      ),
    ),
    (
      'Sheets and pickers',
      Column(
        children: [
          StatusPicker(
            title: 'Your status',
            doneLabel: 'Done',
            selected: 'available',
            onSelected: (_) {},
            options: const [
              StatusOption(
                id: 'available',
                kind: PresenceKind.available,
                label: 'Available',
                detail: 'Calls ring on all your devices',
              ),
              StatusOption(
                id: 'away',
                kind: PresenceKind.away,
                label: 'Away',
                detail: 'Calls still ring, the team sees you are away',
              ),
              StatusOption(
                id: 'dnd',
                kind: PresenceKind.doNotDisturb,
                label: 'Do not disturb',
                detail: 'Calls go to voicemail',
              ),
            ],
          ),
          const SizedBox(height: NeoSpace.s4),
          PhoneSystemPicker(
            title: 'Phone system',
            doneLabel: 'Done',
            addLabel: 'Add a phone system',
            selected: 'a',
            onSelected: (_) {},
            onAdd: () {},
            bottom: false,
            options: const [
              PhoneSystemOption(id: 'a', name: 'Fernhill IT', detail: 'Clara Fernhill, extension 200'),
              PhoneSystemOption(id: 'b', name: 'Kanzlei Voss & Partner', detail: 'Clara Fernhill, IT support'),
            ],
          ),
        ],
      ),
    ),
    (
      'States',
      Column(
        children: [
          EmptyState(
            icon: NeoIcons.recent,
            title: 'No calls yet',
            text: 'Calls you make and take on any of your devices show up here.',
            action: NeoButton(label: 'Open the dial pad', onPressed: () {}),
          ),
          const NoticeBox(icon: NeoIcons.problem, text: 'No NeoPBX answers at this address.'),
          const SizedBox(height: NeoSpace.s3),
          const NeoTextField(label: 'Address', hint: 'pbx.example.com', icon: NeoIcons.system),
          const SizedBox(height: NeoSpace.s3),
          const NeoTextField(label: 'Code', errorText: 'This code is wrong.'),
        ],
      ),
    ),
  ];
}
