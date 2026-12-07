import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/design/design.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/calls/call_samples.dart';
import 'package:neopbx/features/calls/call_state.dart';
import 'package:neopbx/features/dialpad/dial_screen.dart';

import '../support/harness.dart';

final kanzlei = PhoneSystem(
  id: 'kanzlei',
  address: ServerAddress.parse('pbx.kanzlei.example')!.$1!,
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
}
