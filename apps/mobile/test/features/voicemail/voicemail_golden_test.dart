@Tags(['golden'])
library;

import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:neopbx/features/voicemail/voicemail_audio_platform.dart';
import 'package:neopbx/features/voicemail/voicemail_player.dart';
import 'package:neopbx/features/voicemail/voicemail_providers.dart';
import 'package:neopbx/features/voicemail/voicemail_recorder.dart';
import 'package:neopbx/features/voicemail/voicemail_repository.dart';

import '../../support/harness.dart';

final _goldenNow = DateTime(2026, 12, 7, 10, 0);

List<Override> _goldenOverrides() {
  final platform = FakeVoicemailAudioPlatform();
  return [
    voicemailClockProvider.overrideWithValue(() => _goldenNow),
    voicemailRepositoryProvider.overrideWith((ref) {
      final repo = FakeVoicemailRepository.fernhill(now: _goldenNow);
      ref.onDispose(repo.dispose);
      return repo;
    }),
    voicemailAudioPlatformProvider.overrideWith((ref) {
      ref.onDispose(platform.dispose);
      return platform;
    }),
    voicemailPlayerProvider.overrideWith((ref) {
      final player = FakeVoicemailAudioPlayer(ref.watch(voicemailAudioPlatformProvider));
      ref.onDispose(player.dispose);
      return player;
    }),
    voicemailRecorderProvider.overrideWith((ref) {
      final recorder = FakeVoicemailGreetingRecorder();
      ref.onDispose(recorder.dispose);
      return recorder;
    }),
  ];
}

void main() {
  for (final e in {'light': (false, 1.0), 'dark': (true, 1.0), 'large': (false, 2.0)}.entries) {
    testWidgets('voicemail list expanded, ${e.key}', (tester) async {
      await pumpApp(
        tester,
        pixelRatio: 1,
        dark: e.value.$1,
        textScale: e.value.$2,
        includeVoicemailDefaults: false,
        overrides: _goldenOverrides(),
      );
      await tester.tap(find.text('Voicemail').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('voicemail_row_v1')));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/voicemail-list-${e.key}.png'));
    });
  }

  for (final dark in [false, true]) {
    final tone = dark ? 'dark' : 'light';

    testWidgets('voicemail tablet landscape, $tone', (tester) async {
      await pumpApp(
        tester,
        size: const Size(1180, 820),
        pixelRatio: 1,
        dark: dark,
        includeVoicemailDefaults: false,
        overrides: _goldenOverrides(),
      );
      await tester.tap(find.text('Voicemail (3)'));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/voicemail-tablet-$tone.png'));
    });

    testWidgets('voicemail greetings, $tone', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: dark, includeVoicemailDefaults: false, overrides: _goldenOverrides());
      await tester.tap(find.text('Voicemail').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('voicemail_greetings_button')));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/voicemail-greetings-$tone.png'));
    });

    testWidgets('voicemail settings, $tone', (tester) async {
      await pumpApp(tester, pixelRatio: 1, dark: dark, includeVoicemailDefaults: false, overrides: _goldenOverrides());
      await tester.tap(find.text('Voicemail').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('voicemail_settings_button')));
      await tester.pumpAndSettle();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/voicemail-settings-$tone.png'));
    });
  }

  testWidgets('voicemail list from right to left, Arabic', (tester) async {
    await pumpApp(
      tester,
      pixelRatio: 1,
      locale: const Locale('ar'),
      includeVoicemailDefaults: false,
      overrides: _goldenOverrides(),
    );
    await tester.tap(find.text('البريد الصوتي').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('voicemail_row_v1')));
    await tester.pumpAndSettle();
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/voicemail-list-ar.png'));
  });
}
