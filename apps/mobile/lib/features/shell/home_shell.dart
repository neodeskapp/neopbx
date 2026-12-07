import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/providers.dart';
import '../../core/api/app_session.dart';
import '../../core/phone_systems/phone_system.dart';
import '../../design/design.dart';
import '../../l10n/l10n.dart';
import '../calls/call_overlay.dart';
import '../calls/call_providers.dart';
import '../calls/call_screens.dart';
import '../calls/call_service.dart';
import '../chat/chat_providers.dart';
import '../chat/chat_screen.dart';
import '../dialpad/dial_screen.dart';
import '../recent/recent_providers.dart';
import '../voicemail/voicemail_providers.dart';

/// The tabs in their order; the router's branches follow it.
enum HomeTab {
  team('/team'),
  contacts('/contacts'),
  dial('/dial'),
  recent('/recent'),
  chat('/chat'),
  voicemail('/voicemail');

  const HomeTab(this.path);

  final String path;
}

const _tabletTabs = [HomeTab.team, HomeTab.contacts, HomeTab.recent, HomeTab.chat, HomeTab.voicemail];

/// While a call is up the person can look at the tabs; the call then sits
/// in the "Back to the call" strip.
final callBrowsingProvider = NotifierProvider<CallBrowsing, bool>(CallBrowsing.new);

class CallBrowsing extends Notifier<bool> {
  @override
  bool build() {
    // A new call always comes to the front.
    ref.listen(currentCallProvider.select((c) => c.value == null), (_, noCall) {
      if (noCall) state = false;
    });
    return false;
  }

  void set(bool browsing) => state = browsing;
}

/// The app's frame: the top bar, the current tab or the call, and the tab
/// bar. On a tablet two columns: the dial pad on the start side and the
/// tabs on the end side; a call takes the end column.
class HomeShell extends ConsumerWidget {
  const HomeShell({required this.shell, super.key});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final layout = NeoLayout.of(context);
    final call = ref.watch(currentCallProvider).value;
    final elsewhere = ref.watch(elsewhereCallProvider).value;
    final browsing = ref.watch(callBrowsingProvider);
    final source = ref.watch(callStateSourceProvider);
    final showCall = call != null && !browsing;
    final chatUnread = ref.watch(chatUnreadCountProvider);
    final chatSemantic = chatUnread > 0 ? l10n.chatTabUnread('$chatUnread', l10n.tabsChat) : l10n.tabsChat;
    final missedCount = ref.watch(missedCallsCountProvider);
    final recentSemantic = missedCount > 0 ? l10n.tabsRecentCount('$missedCount') : l10n.tabsRecent;
    final voicemailUnread = ref.watch(voicemailUnreadCountProvider);
    final voicemailSemantic = voicemailUnread > 0 ? l10n.voicemailTabNewLabel('$voicemailUnread') : l10n.tabsVoicemail;

    void goTab(int index) {
      if (call != null) ref.read(callBrowsingProvider.notifier).set(true);
      if (index == HomeTab.recent.index) {
        unawaited(ref.read(missedCallsSeenProvider.notifier).markSeen());
      }
      shell.goBranch(index, initialLocation: index == shell.currentIndex);
    }

    Widget? strip;
    if (call != null && browsing) {
      strip = ReturnToCallStrip(
        name: call.party.name,
        time: formatClock(call.elapsed),
        label: l10n.backToCall,
        onPressed: () => ref.read(callBrowsingProvider.notifier).set(false),
      );
    } else if (call == null && elsewhere != null) {
      strip = ElsewhereCallStrip(
        call: elsewhere,
        onTake: source is MobileCallService ? () => unawaited(source.takeElsewhereCall(elsewhere)) : null,
      );
    }
    final callView = call == null ? null : CallView(state: call, actions: source.actions);

    final Widget body;
    if (layout.isTablet) {
      if (shell.currentIndex == HomeTab.dial.index) {
        // The dial pad is always on the start side; the end side shows a list.
        WidgetsBinding.instance.addPostFrameCallback((_) => shell.goBranch(HomeTab.recent.index));
      }
      final currentTab = HomeTab.values[shell.currentIndex];
      final currentIdx = _tabletTabs.indexOf(currentTab);
      final current = currentIdx >= 0 ? currentIdx : _tabletTabs.indexOf(HomeTab.recent);
      body = Row(
        children: [
          const SizedBox(width: NeoLayout.dialColumnWidth, child: DialScreen()),
          VerticalDivider(width: 1, thickness: 1, color: context.neo.line),
          Expanded(
            child: callView != null && !browsing
                ? _LiveColumn(child: callView)
                : Column(
                    children: [
                      ?strip,
                      NeoListTabs(
                        tabs: [l10n.tabsTeam, l10n.tabsContacts, l10n.tabsRecent, l10n.tabsChat, l10n.tabsVoicemail],
                        badges: [0, 0, missedCount, chatUnread, voicemailUnread],
                        badgeKeys: const [
                          null,
                          null,
                          Key('recent_tab_badge'),
                          Key('chat_tab_badge'),
                          Key('voicemail_tab_badge'),
                        ],
                        semanticLabels: [
                          l10n.tabsTeam,
                          l10n.tabsContacts,
                          recentSemantic,
                          chatSemantic,
                          voicemailSemantic,
                        ],
                        current: current,
                        onSelected: (i) => goTab(_tabletTabs[i].index),
                      ),
                      Expanded(child: shell),
                    ],
                  ),
          ),
        ],
      );
    } else {
      body = showCall
          ? callView!
          : Column(
              children: [
                ?strip,
                Expanded(child: shell),
              ],
            );
    }

    final activeSystem = ref.watch(activeSystemProvider);
    final reachabilityBlock = ref.watch(activeReachabilityBlockProvider);
    final reachabilityBannerText = activeSystem != null && activeSystem.signedIn && reachabilityBlock != null
        ? phoneSystemReachabilityText(l10n, reachabilityBlock)
        : null;
    final signedOutBannerText =
        activeSystem != null && !activeSystem.signedIn && activeSystem.signedOutReason != AppSignOutReason.none
        ? phoneSystemSignedOutReason(l10n, activeSystem.signedOutReason)
        : null;

    return CallSessionHost(
      child: ChatLifecycleObserver(
        child: Scaffold(
          backgroundColor: context.neo.bg,
          body: SafeArea(
            bottom: layout.isTablet,
            child: Column(
              children: [
                const AppTopBar(),
                if (reachabilityBannerText != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(NeoSpace.s4, NeoSpace.s2, NeoSpace.s4, NeoSpace.s2),
                    child: NoticeBox(text: reachabilityBannerText, icon: NeoIcons.problem),
                  ),
                if (signedOutBannerText != null && activeSystem != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(NeoSpace.s4, NeoSpace.s2, NeoSpace.s4, NeoSpace.s2),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        NoticeBox(text: signedOutBannerText, icon: NeoIcons.problem),
                        const SizedBox(height: NeoSpace.s2),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: NeoButton(
                            label: l10n.settingsSignInAgain,
                            onPressed: () => context.push('/add?system=${Uri.encodeComponent(activeSystem.id)}'),
                          ),
                        ),
                      ],
                    ),
                  ),
                Expanded(
                  child: MediaQuery.removePadding(context: context, removeBottom: !layout.isTablet, child: body),
                ),
                if (!layout.isTablet)
                  NeoTabBar(
                    current: showCall ? null : shell.currentIndex,
                    onSelected: goTab,
                    tabs: [
                      NeoTab(icon: NeoIcons.team, label: l10n.tabsTeam),
                      NeoTab(icon: NeoIcons.contacts, label: l10n.tabsContacts),
                      NeoTab(icon: NeoIcons.dialPad, label: l10n.dialPad),
                      NeoTab(
                        icon: NeoIcons.recent,
                        label: l10n.tabsRecent,
                        badgeCount: missedCount,
                        badgeKey: const Key('recent_tab_badge'),
                        semanticLabel: recentSemantic,
                      ),
                      NeoTab(
                        icon: NeoIcons.chat,
                        label: l10n.tabsChat,
                        badgeCount: chatUnread,
                        badgeKey: const Key('chat_tab_badge'),
                        semanticLabel: chatSemantic,
                      ),
                      NeoTab(
                        icon: NeoIcons.voicemail,
                        label: l10n.tabsVoicemail,
                        badgeCount: voicemailUnread,
                        badgeKey: const Key('voicemail_tab_badge'),
                        semanticLabel: voicemailSemantic,
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The end column during a call on a tablet: the tint and a 2 px lime rule.
class _LiveColumn extends StatelessWidget {
  const _LiveColumn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: context.neo.tint,
      border: Border(top: BorderSide(color: context.neo.lime, width: 2)),
    ),
    child: child,
  );
}

/// The top bar with the phone system switcher and the gear.
class AppTopBar extends ConsumerWidget {
  const AppTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final system = ref.watch(activeSystemProvider);
    return NeoTopBar(
      logoLabel: 'NeoPBX',
      system: system == null
          ? null
          : Builder(
              builder: (anchor) => PickerButton(
                label: system.name,
                semanticLabel: l10n.barSystem(system.name),
                onPressed: () => showPhoneSystemSheet(context, ref, anchor: anchor),
              ),
            ),
      settings: NeoIconButton(
        icon: NeoIcons.settings,
        label: l10n.barSettings,
        onPressed: () => context.push('/settings'),
      ),
    );
  }
}

/// One sentence explaining why a signed-in phone system temporarily cannot be
/// reached from here while keeping its install key and tokens intact.
String phoneSystemReachabilityText(AppLocalizations l10n, AppReachabilityBlock block) => switch (block.kind) {
  AppReachabilityKind.addressNotAllowed => l10n.signInAddressNotAllowed,
  AppReachabilityKind.addressBlocked => l10n.errorAddressBlocked,
  AppReachabilityKind.rateLimited => l10n.errorRateLimited,
  AppReachabilityKind.serverError => l10n.errorServer,
};

/// One sentence explaining why a phone system was signed out, or null when
/// signed out deliberately by the person.
String? phoneSystemSignedOutReason(AppLocalizations l10n, AppSignOutReason reason) => switch (reason) {
  AppSignOutReason.none => null,
  AppSignOutReason.refreshRefused => l10n.signInSessionEnded,
  AppSignOutReason.updateRequired => l10n.addErrorAppTooOld,
  AppSignOutReason.sessionMigrated => l10n.signInSessionMigrated,
};

/// "Clara Fernhill, extension 200", or "Signed out".
String phoneSystemDetail(AppLocalizations l10n, PhoneSystem s) {
  if (!s.signedIn) return l10n.systemsSignedOut;
  if (s.extension.isEmpty) return s.displayName.isEmpty ? s.address.display : s.displayName;
  return l10n.systemsDetail(s.displayName.isEmpty ? s.username : s.displayName, s.extension);
}

/// The phone system sheet: switching is one tap.
Future<void> showPhoneSystemSheet(BuildContext context, WidgetRef ref, {BuildContext? anchor}) => showNeoSheet<void>(
  context: context,
  anchor: anchor,
  builder: (sheetContext, bottom) => Consumer(
    builder: (sheetContext, ref, _) {
      final l10n = sheetContext.l10n;
      final systems = ref.watch(phoneSystemsProvider).value ?? PhoneSystems.empty;
      return PhoneSystemPicker(
        bottom: bottom,
        title: l10n.systemsTitle,
        doneLabel: l10n.commonDone,
        addLabel: l10n.systemsAdd,
        selected: systems.active?.id,
        options: [
          for (final s in systems.systems)
            PhoneSystemOption(id: s.id, name: s.name, detail: phoneSystemDetail(l10n, s)),
        ],
        onSelected: (id) async {
          await ref.read(phoneSystemsProvider.notifier).setActive(id);
          final chosen = systems.byId(id);
          if (sheetContext.mounted && chosen != null && !chosen.signedIn) {
            Navigator.of(sheetContext).pop();
            if (context.mounted) await context.push('/add?system=${Uri.encodeComponent(id)}');
          }
        },
        onAdd: () {
          Navigator.of(sheetContext).pop();
          context.push('/add');
        },
      );
    },
  ),
);
