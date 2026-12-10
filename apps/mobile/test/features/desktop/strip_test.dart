@Tags(['golden'])
library;

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/core/platform/desktop_window.dart';
import 'package:neopbx/features/calls/call_providers.dart';
import 'package:neopbx/features/calls/call_samples.dart';
import 'package:neopbx/features/calls/call_state.dart';
import 'package:neopbx/features/desktop/desktop_integration.dart';
import 'package:neopbx/features/desktop/desktop_providers.dart';
import 'package:neopbx/features/desktop/strip/strip_state.dart';

import '../../support/harness.dart';

/// Calls that come after the app is up, as they do.
class _Calls implements CallStateSource {
  final _changes = StreamController<CallViewState?>.broadcast();

  @override
  CallViewState? current;

  void set(CallViewState? call) {
    current = call;
    _changes.add(call);
  }

  @override
  Stream<CallViewState?> get changes => _changes.stream;

  final done = <String>[];

  @override
  CallActions get actions => _Recorded(done);

  @override
  bool get microphoneAllowed => true;
}

/// Records Answer and Decline; the rest does nothing.
class _Recorded implements CallActions {
  _Recorded(this.done);

  final List<String> done;

  @override
  void answer() => done.add('answer');

  @override
  void decline() => done.add('decline');

  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// A ringing call pulses for ever: pump a while instead of settling.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _desktop = TargetPlatformVariant(<TargetPlatform>{TargetPlatform.linux});

Future<(ProviderContainer, FixedDesktopWindow)> _pump(
  WidgetTester tester, {
  DockMode mode = DockMode.appBar,
  CallViewState? call,
  bool dark = false,
  List<Override> overrides = const [],
  _Calls? callSource,
}) async {
  final window = FixedDesktopWindow(DockCapabilities(mode));
  final calls = callSource ?? _Calls();
  final container = await pumpApp(
    tester,
    size: const Size(416, 720),
    dark: dark,
    overrides: [
      desktopWindowProvider.overrideWithValue(window),
      // Nothing written to this machine's autostart or links.
      desktopIntegrationProvider.overrideWithValue(
        DesktopIntegration(platform: TargetPlatform.android, environment: const {}),
      ),
      callStateSourceProvider.overrideWithValue(calls),
      ...overrides,
    ],
  );
  await _settle(tester);
  if (call != null) {
    calls.set(call);
    await _settle(tester);
  }
  return (container, window);
}

/// Draws the window [size] wide, as the runner makes it.
Future<void> _resize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size * tester.view.devicePixelRatio;
  await _settle(tester);
}

void main() {
  testWidgets('folded, only the strip; Call opens the column with the field', (tester) async {
    final (container, window) = await _pump(tester);
    expect(find.byKey(const ValueKey('strip')), findsOneWidget);
    expect(find.byKey(const ValueKey('strip-field')), findsNothing);
    expect(window.docks.last, (edge: DockEdge.right, width: 76, reserve: 76, focus: false));

    await tester.tap(find.byKey(const ValueKey('strip-call')));
    await _settle(tester);
    expect(find.byKey(const ValueKey('strip-field')), findsOneWidget);
    expect(window.docks.last, (edge: DockEdge.right, width: 416, reserve: 76, focus: true));

    // Esc folds it again.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester);
    expect(container.read(stripProvider).expanded, isFalse);
    expect(find.byKey(const ValueKey('strip-field')), findsNothing);
  }, variant: _desktop);

  testWidgets('typing searches; a section opens and the same section folds', (tester) async {
    final (container, _) = await _pump(tester);
    await tester.tap(find.byKey(const ValueKey('strip-call')));
    await _settle(tester);
    await tester.enterText(find.byKey(const ValueKey('strip-field')), '030 23125 417');
    await _settle(tester);
    expect(find.byKey(const ValueKey('strip-results')), findsOneWidget);
    expect(
      find.descendant(of: find.byKey(const ValueKey('strip-results')), matching: find.textContaining('23125 417')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('strip-voicemail')));
    await _settle(tester);
    expect(container.read(stripProvider), const StripState(expanded: true, section: StripSection.voicemail));
    await tester.tap(find.byKey(const ValueKey('strip-voicemail')));
    await _settle(tester);
    expect(container.read(stripProvider).expanded, isFalse);
  }, variant: _desktop);

  testWidgets('a ringing call opens the column; Enter answers, Esc declines; folded, the strip shows both', (
    tester,
  ) async {
    final calls = _Calls();
    final (container, _) = await _pump(tester, call: CallSamples.incoming, callSource: calls);
    expect(find.text('Answer'), findsWidgets);
    expect(find.text('Enter'), findsOneWidget, reason: 'the key beside Answer');
    expect(container.read(stripProvider), const StripState(expanded: true, section: StripSection.call));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await _settle(tester);
    expect(calls.done, ['answer', 'decline']);
    container.read(stripProvider.notifier).toggle();
    await _settle(tester);
    expect(container.read(stripProvider).expanded, isFalse, reason: 'a call that only rings can be folded');
    await _resize(tester, const Size(76, 720));
    expect(find.byKey(const ValueKey('strip-live')), findsOneWidget);
    expect(find.text('Answer'), findsOneWidget);
    expect(find.text('Decline'), findsOneWidget);
  }, variant: _desktop);

  testWidgets('during a call the column shows it and Esc does not fold it', (tester) async {
    final (container, _) = await _pump(tester, call: CallSamples.active);
    container.read(stripProvider.notifier).show(StripSection.call);
    await _settle(tester);
    expect(find.text('Hang up'), findsWidgets);
    container.read(stripProvider.notifier).fold();
    await _settle(tester);
    expect(container.read(stripProvider).expanded, isTrue, reason: 'a running call keeps the column open');
    // The mark folds it, and the strip shows the call with Hang up.
    container.read(stripProvider.notifier).toggle();
    await _settle(tester);
    expect(container.read(stripProvider).expanded, isFalse);
    await _resize(tester, const Size(76, 720));
    expect(find.descendant(of: find.byKey(const ValueKey('strip')), matching: find.text('Hang up')), findsOneWidget);
  }, variant: _desktop);

  testWidgets('where the system cannot dock, a normal window with strip and column and no fold', (tester) async {
    final (container, window) = await _pump(tester, mode: DockMode.window);
    expect(find.byKey(const ValueKey('strip-field')), findsOneWidget);
    expect(find.bySemanticsLabel('Fold in'), findsNothing);
    expect(window.docks, isEmpty, reason: 'a normal window is left where the person put it');
    expect(container.read(stripProvider).expanded, isFalse);
  }, variant: _desktop);

  testWidgets('the edge in the settings moves the strip and the window', (tester) async {
    final (container, window) = await _pump(tester);
    await container.read(desktopSettingsProvider.notifier).setEdge(DockEdge.left);
    await _settle(tester);
    expect(window.docks.last.edge, DockEdge.left);
    final strip = tester.getRect(find.byKey(const ValueKey('strip')));
    expect(strip.left, 0);
  }, variant: _desktop);

  group('goldens', () {
    final states = <String, (Size, CallViewState?, void Function(ProviderContainer))>{
      'folded': (const Size(76, 720), null, (_) {}),
      'recent': (const Size(416, 720), null, (c) => c.read(stripProvider.notifier).show(StripSection.recent)),
      'dial': (const Size(416, 720), null, (c) => c.read(stripProvider.notifier).type('jonas')),
      'team': (const Size(416, 720), null, (c) => c.read(stripProvider.notifier).show(StripSection.team)),
      'chat': (const Size(416, 720), null, (c) => c.read(stripProvider.notifier).show(StripSection.chat)),
      'voicemail': (const Size(416, 720), null, (c) => c.read(stripProvider.notifier).show(StripSection.voicemail)),
      'settings': (const Size(416, 720), null, (c) => c.read(stripProvider.notifier).show(StripSection.settings)),
      'incoming-folded': (const Size(76, 720), CallSamples.incoming, (c) => c.read(stripProvider.notifier).fold()),
      'incoming': (
        const Size(416, 720),
        CallSamples.incoming,
        (c) => c.read(stripProvider.notifier).show(StripSection.call),
      ),
      'call': (const Size(416, 720), CallSamples.active, (c) => c.read(stripProvider.notifier).show(StripSection.call)),
      'call-folded': (const Size(76, 720), CallSamples.active, (c) => c.read(stripProvider.notifier).toggle()),
      'two-calls': (
        const Size(416, 720),
        CallSamples.twoCalls,
        (c) => c.read(stripProvider.notifier).show(StripSection.call),
      ),
      'transfer': (
        const Size(416, 720),
        CallSamples.transferAskFirst,
        (c) => c.read(stripProvider.notifier).show(StripSection.call),
      ),
      'wide': (
        const Size(796, 720),
        CallSamples.active,
        (c) => c.read(stripProvider.notifier).show(StripSection.recent),
      ),
    };
    for (final dark in [false, true]) {
      for (final MapEntry(key: name, value: (size, call, setUp)) in states.entries) {
        testWidgets('strip $name ${dark ? 'dark' : 'light'}', (tester) async {
          final (container, _) = await _pump(tester, call: call, dark: dark);
          setUp(container);
          await _settle(tester);
          await _resize(tester, size);
          await expectLater(
            find.byType(MaterialApp),
            matchesGoldenFile('goldens/strip/$name-${dark ? 'dark' : 'light'}.png'),
          );
        }, variant: _desktop);
      }
    }
    testWidgets('strip docked left light', (tester) async {
      final (container, _) = await _pump(tester);
      await container.read(desktopSettingsProvider.notifier).setEdge(DockEdge.left);
      container.read(stripProvider.notifier).show(StripSection.recent);
      await _settle(tester);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/strip/docked-left-light.png'));
    }, variant: _desktop);
  });
}
