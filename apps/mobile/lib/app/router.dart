import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design/design.dart';
import '../features/chat/chat_screen.dart';
import '../features/contacts/contact_detail_screen.dart';
import '../features/contacts/contacts_screen.dart';
import '../features/dialpad/dial_screen.dart';
import '../features/gallery/gallery_screen.dart';
import '../features/push/phone_checks.dart';
import '../features/recent/recent_detail_screen.dart';
import '../features/recent/recent_screen.dart';
import '../features/settings/first_run_screen.dart';
import '../features/settings/forwarding_screen.dart';
import '../features/settings/licences_screen.dart';
import '../features/settings/no_microphone_view.dart';
import '../features/settings/sessions_screen.dart';
import '../features/settings/settings_providers.dart';
import '../features/settings/settings_screen.dart';
import '../features/shell/home_shell.dart';
import '../features/sign_in/sign_in_screen.dart';
import '../features/team/person_detail_screen.dart';
import '../features/team/team_screen.dart';
import '../features/voicemail/voicemail_box_settings_screen.dart';
import '../features/voicemail/voicemail_greetings_screen.dart';
import '../features/voicemail/voicemail_screen.dart';
import 'providers.dart';

/// Every route of the app (docs/mobile.md, "How to add a screen").
///
/// - `/` waits while the phone systems load, then goes on.
/// - `/add` adds a phone system and signs in; `/add?system=<id>` signs in
///   again. Without any phone system the app shows only this.
/// - `/team`, `/contacts`, `/dial`, `/recent`, `/chat`, `/voicemail`: the tabs,
///   each a branch that keeps its own stack.
/// - `/settings`, and `/gallery` in debug builds.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier(0);
  ref
    ..listen(phoneSystemsProvider, (_, _) => refresh.value++)
    ..listen(firstRunProvider, (_, _) => refresh.value++)
    ..onDispose(refresh.dispose);
  final config = ref.read(appConfigProvider);
  final router = GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final systems = ref.read(phoneSystemsProvider);
      final path = state.uri.path;
      if (!systems.hasValue) return path == '/' ? null : '/';
      final none = systems.value!.systems.isEmpty;
      if (none && path != '/add') return '/add';
      final firstRunPending = ref.read(firstRunProvider).value?.pending ?? false;
      if (!none && firstRunPending && path != '/setup') return '/setup';
      if (path == '/') return HomeTab.dial.path;
      if (path == '/gallery' && !config.showGallery) return HomeTab.dial.path;
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const _Waiting()),
      GoRoute(
        path: '/add',
        builder: (context, state) => SignInScreen(systemId: state.uri.queryParameters['system']),
      ),
      GoRoute(path: '/setup', builder: (context, state) => const FirstRunScreen()),
      GoRoute(
        path: '/no-microphone',
        builder: (context, state) => Scaffold(
          backgroundColor: context.neo.bg,
          body: SafeArea(
            child: NoMicrophonePermissionView(
              onOpenSettings: () => unawaited(ref.read(permissionsProvider.notifier).openAppSettings()),
            ),
          ),
        ),
      ),
      GoRoute(path: '/settings', builder: (context, state) => const SettingsScreen()),
      GoRoute(path: '/settings/forwarding', builder: (context, state) => const ForwardingScreen()),
      GoRoute(path: '/settings/sessions', builder: (context, state) => const SessionsScreen()),
      GoRoute(path: '/settings/licences', builder: (context, state) => const LicencesScreen()),
      GoRoute(path: '/settings/calls-closed', builder: (context, state) => const PhoneChecksScreen()),
      GoRoute(path: '/gallery', builder: (context, state) => const GalleryScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => HomeShell(shell: shell),
        branches: [
          for (final tab in HomeTab.values)
            StatefulShellBranch(
              routes: [
                GoRoute(path: tab.path, builder: (context, state) => _tabScreen(tab), routes: _tabSubRoutes(tab)),
              ],
            ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

Widget _tabScreen(HomeTab tab) => switch (tab) {
  HomeTab.team => const TeamScreen(),
  HomeTab.contacts => const ContactsScreen(),
  HomeTab.dial => const DialScreen(),
  HomeTab.recent => const RecentScreen(),
  HomeTab.chat => const ChatScreen(),
  HomeTab.voicemail => const VoicemailScreen(),
};

List<RouteBase> _tabSubRoutes(HomeTab tab) => switch (tab) {
  HomeTab.contacts => [
    GoRoute(
      path: ':id',
      builder: (context, state) => ContactDetailScreen(contactId: Uri.decodeComponent(state.pathParameters['id']!)),
    ),
  ],
  HomeTab.recent => [
    GoRoute(
      path: ':id',
      builder: (context, state) => RecentDetailScreen(callId: Uri.decodeComponent(state.pathParameters['id']!)),
    ),
  ],
  HomeTab.team => [
    GoRoute(
      path: ':id',
      builder: (context, state) => PersonDetailScreen(extensionId: Uri.decodeComponent(state.pathParameters['id']!)),
    ),
  ],
  HomeTab.chat => [
    GoRoute(
      path: ':id',
      builder: (context, state) =>
          ChatConversationScreen(conversationId: Uri.decodeComponent(state.pathParameters['id']!)),
    ),
  ],
  HomeTab.voicemail => [
    GoRoute(
      path: 'greetings',
      builder: (context, state) => VoicemailGreetingsScreen(boxId: state.uri.queryParameters['box'] ?? ''),
    ),
    GoRoute(
      path: 'settings',
      builder: (context, state) => VoicemailBoxSettingsScreen(boxId: state.uri.queryParameters['box'] ?? ''),
    ),
  ],
  _ => const [],
};

/// The empty page while the phone systems load from storage.
class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => ColoredBox(color: context.neo.bg);
}
