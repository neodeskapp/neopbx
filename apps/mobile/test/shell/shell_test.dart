import 'dart:ui' show SemanticsAction, Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/calls/call_samples.dart';
import 'package:neopbx/features/calls/call_state.dart';
import 'package:neopbx/features/chat/chat_repository.dart';
import 'package:neopbx/features/dialpad/dial_screen.dart';
import 'package:neopbx/features/recent/recent_providers.dart';
import 'package:neopbx/features/recent/recent_repository.dart';
import 'package:neopbx/features/voicemail/voicemail_providers.dart';
import 'package:neopbx/features/voicemail/voicemail_repository.dart';

import 'package:neopbx/l10n/l10n.dart';

import '../support/harness.dart';

final kanzlei = PhoneSystem(
  id: 'kanzlei',
  address: ServerAddress.parse('pbx.kanzlei.example').$1!,
  name: 'Kanzlei Voss & Partner',
  username: 'clara',
  displayName: 'Clara Fernhill',
  extension: '31',
  signedIn: true,
);

class _OneCall implements CallStateSource {
  _OneCall(this.current);

  @override
  final CallViewState? current;

  @override
  Stream<CallViewState?> get changes => const Stream.empty();

  @override
  CallActions get actions => CallActions.none;

  @override
  bool get microphoneAllowed => true;
}

void main() {
  testWidgets('the tabs open their screens and mark the current one', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Recent'));
    await tester.pumpAndSettle();
    expect(find.text('No calls yet'), findsOneWidget);
    await tester.tap(find.text('Voicemail'));
    await tester.pumpAndSettle();
    expect(find.text('No messages'), findsOneWidget);
    final tab = tester.getSemantics(find.bySemanticsLabel('Voicemail').last);
    expect(tab.flagsCollection.isSelected, Tristate.isTrue);
    await tester.tap(find.text('Dial pad'));
    await tester.pumpAndSettle();
    expect(find.byType(DialScreen), findsOneWidget);
  });

  testWidgets('a tablet shows the dial pad beside the tabs, in both orientations', (tester) async {
    for (final size in [const Size(1024, 768), const Size(768, 1024)]) {
      await pumpApp(tester, size: size);
      expect(find.byType(DialScreen), findsOneWidget);
      expect(find.byType(NeoTabBar), findsNothing);
      expect(find.byType(NeoListTabs), findsOneWidget);
      expect(find.text('No calls yet'), findsOneWidget, reason: 'the end column shows Recent at $size');
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('the phone system switcher changes the active system in one tap', (tester) async {
    final container = await pumpApp(tester, systems: [fernhill(), kanzlei]);
    await tester.tap(find.bySemanticsLabel('Phone system: Fernhill IT. Switch'));
    await tester.pumpAndSettle();
    expect(find.text('Clara Fernhill, extension 31'), findsOneWidget);
    await tester.tap(find.text('Kanzlei Voss & Partner'));
    await tester.pumpAndSettle();
    expect(container.read(activeSystemProvider)!.id, 'kanzlei');
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Phone system: Kanzlei Voss & Partner. Switch'), findsOneWidget);
    expect(find.text('Extension 31'), findsOneWidget, reason: 'the dial pad says which system it calls from');
  });

  testWidgets('a call covers the tabs; Recent shows the way back to it', (tester) async {
    await pumpApp(tester, overrides: [callStateSourceProvider.overrideWithValue(_OneCall(CallSamples.active))]);
    expect(find.text('Hang up'), findsOneWidget);
    await tester.tap(find.text('Recent'));
    await tester.pumpAndSettle();
    expect(find.text('No calls yet'), findsOneWidget);
    expect(find.text('Back to the call'), findsOneWidget);
    await tester.tap(find.text('Back to the call'));
    await tester.pumpAndSettle();
    expect(find.text('Hang up'), findsOneWidget);
  });

  testWidgets('settings sign out, switch the theme and remove a phone system', (tester) async {
    final container = await pumpApp(tester, systems: [fernhill(), kanzlei]);
    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out').first);
    await tester.pumpAndSettle();
    final systems = container.read(phoneSystemsProvider).value!;
    expect(systems.byId('fernhill')!.signedIn, isFalse);
    expect(await container.read(secretStoreProvider).read(fernhill().sessionKey), isNull);

    await tester.tap(find.text('Remove from this phone').last);
    await tester.pumpAndSettle();
    expect(find.text('Remove Kanzlei Voss & Partner?'), findsOneWidget);
    await tester.tap(find.text('Remove from this phone').last);
    await tester.pumpAndSettle();
    expect(container.read(phoneSystemsProvider).value!.systems.map((s) => s.id), ['fernhill']);

    await tester.scrollUntilVisible(find.text('Dark'), 200);
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(Theme.of(tester.element(find.text('Dark'))).brightness, Brightness.dark);
  });

  testWidgets('removing the last phone system leads to adding one', (tester) async {
    final container = await pumpApp(tester);
    await container.read(phoneSystemsProvider.notifier).remove('fernhill');
    await tester.pumpAndSettle();
    expect(find.byType(DialScreen), findsNothing);
    expect(find.text('Add a phone system'), findsWidgets);
  });

  testWidgets('tab badges for missed calls, unread chats and voicemail merge into tab button semantics', (
    tester,
  ) async {
    final fixedNow = DateTime.utc(2026, 12, 7, 9, 45);
    final semantics = tester.ensureSemantics();
    try {
      for (final size in [const Size(390, 844), const Size(1180, 820)]) {
        final chatRepo = FakeChatRepository.fernhill(referenceNow: fixedNow);
        final vmRepo = FakeVoicemailRepository.fernhill(now: fixedNow);
        addTearDown(() async {
          await chatRepo.dispose();
          await vmRepo.dispose();
        });
        await pumpApp(
          tester,
          size: size,
          pixelRatio: 1,
          chatRepositoryFor: (_) => chatRepo,
          overrides: [
            recentRepositoryProvider.overrideWithValue(FakeRecentRepository.sample(now: fixedNow)),
            voicemailRepositoryProvider.overrideWithValue(vmRepo),
          ],
        );

        // On tablet, landing redirects straight to Recent and marks missed calls seen,
        // so check Recent badge on phone and Chat + Voicemail badges on both sizes.
        expect(find.text('Chat (4)'), findsNothing, reason: 'count must sit in the badge slot, not the label');
        expect(find.text('Voicemail (3)'), findsNothing, reason: 'count must sit in the badge slot, not the label');
        expect(find.descendant(of: find.byKey(const Key('chat_tab_badge')), matching: find.text('4')), findsOneWidget);
        expect(
          find.descendant(of: find.byKey(const Key('voicemail_tab_badge')), matching: find.text('3')),
          findsOneWidget,
        );

        final vmSem = tester.getSemantics(find.bySemanticsLabel('Voicemail, 3 new'));
        expect(vmSem.flagsCollection.isButton, isTrue, reason: 'badge count must merge into the tab button (#717)');
        expect(vmSem.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

        final chatSem = tester.getSemantics(find.bySemanticsLabel('Chat (4)'));
        expect(chatSem.flagsCollection.isButton, isTrue);
        expect(chatSem.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

        if (size.width < 600) {
          expect(find.text('Recent (2)'), findsNothing, reason: 'count must sit in the badge slot, not the label');
          expect(
            find.descendant(of: find.byKey(const Key('recent_tab_badge')), matching: find.text('2')),
            findsOneWidget,
          );
          final recentSem = tester.getSemantics(find.bySemanticsLabel('Recent (2)'));
          expect(recentSem.flagsCollection.isButton, isTrue);
          expect(recentSem.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
        }
      }
    } finally {
      semantics.dispose();
    }
  });

  testWidgets('bottom bar has six tabs in exact order with Dial pad in the middle and opens on Dial pad', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(DialScreen), findsOneWidget);
    final bar = tester.widget<NeoTabBar>(find.byType(NeoTabBar));
    expect(bar.tabs.map((t) => t.label).toList(), ['Team', 'Contacts', 'Dial pad', 'Recent', 'Chat', 'Voicemail']);
    expect(bar.current, 2, reason: 'Dial pad sits in the middle and is selected on launch');
    // Verify left-to-right visual order on screen.
    final xs = [
      for (final label in ['Team', 'Contacts', 'Dial pad', 'Recent', 'Chat', 'Voicemail'])
        tester.getCenter(find.text(label)).dx,
    ];
    for (var i = 1; i < xs.length; i++) {
      expect(xs[i], greaterThan(xs[i - 1]));
    }
  });

  testWidgets(
    'six tabs fit a 320 px phone in all 26 languages and at large text without overlap and >= 48x48 targets',
    (tester) async {
      for (final locale in appLocales) {
        final isRtl = locale.languageCode == 'ar';
        for (final scale in [1.0, 2.0]) {
          await pumpApp(tester, size: const Size(320, 568), pixelRatio: 1, locale: locale, textScale: scale);
          expect(tester.takeException(), isNull, reason: 'no overflow for $locale at $scale');
          final tabButtons = find.descendant(of: find.byType(NeoTabBar), matching: find.byType(NeoPressable));
          expect(tabButtons, findsNWidgets(6), reason: 'six tabs for $locale');
          final rects = [for (var i = 0; i < 6; i++) tester.getRect(tabButtons.at(i))];
          for (var i = 0; i < rects.length; i++) {
            expect(rects[i].width, greaterThanOrEqualTo(48.0), reason: 'tab $i width in $locale at $scale');
            expect(rects[i].height, greaterThanOrEqualTo(48.0), reason: 'tab $i height in $locale at $scale');
          }
          // Adjacent tab text widgets must never overlap horizontally.
          final texts = find.descendant(of: find.byType(NeoTabBar), matching: find.byType(Text));
          expect(texts, findsNWidgets(6));
          final textRects = [for (var i = 0; i < 6; i++) tester.getRect(texts.at(i))];
          for (var i = 1; i < textRects.length; i++) {
            if (isRtl) {
              expect(
                textRects[i].right,
                lessThanOrEqualTo(textRects[i - 1].left + 0.5),
                reason: 'no label overlap in RTL $locale at $scale',
              );
            } else {
              expect(
                textRects[i - 1].right,
                lessThanOrEqualTo(textRects[i].left + 0.5),
                reason: 'no label overlap in $locale at $scale',
              );
            }
          }
        }
      }
    },
  );
}
