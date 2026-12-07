import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/app/providers.dart';
import 'package:neopbx/core/api/cookie_jar.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/phone_systems/phone_system.dart';
import 'package:neopbx/core/platform/recording_audio.dart';
import 'package:neopbx/features/chat/chat_cache.dart';
import 'package:neopbx/features/chat/chat_models.dart';
import 'package:neopbx/features/chat/chat_notifications.dart';
import 'package:neopbx/features/chat/chat_platform.dart';
import 'package:neopbx/features/chat/chat_providers.dart';
import 'package:neopbx/features/voicemail/voicemail_audio_platform.dart';
import 'package:neopbx/features/voicemail/voicemail_player.dart';
import 'package:neopbx/features/voicemail/voicemail_providers.dart';

import '../support/harness.dart';

void main() {
  ProviderContainer containerWith(List<Object> systems) {
    final (prefs, secrets) = storesWith(systems.cast());
    final c = ProviderContainer(
      overrides: [preferencesProvider.overrideWithValue(prefs), secretStoreProvider.overrideWithValue(secrets)],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('a signed-in phone system has a connection with its stored session', () async {
    final c = containerWith([fernhill()]);
    final connection = await c.read(connectionProvider('fernhill').future);
    expect(connection, isNotNull);
    expect(connection!.address.origin, 'https://pbx.fernhill.example');
    expect(connection.cookies.hasSession, isTrue);
    expect(await c.read(activeConnectionProvider.future), isNotNull);
  });

  test('a signed-out or unknown phone system has none', () async {
    final c = containerWith([fernhill(signedIn: false)]);
    expect(await c.read(connectionProvider('fernhill').future), isNull);
    expect(await c.read(connectionProvider('nobody').future), isNull);
  });

  test('the list and the active one survive a new start', () async {
    final c = containerWith([fernhill()]);
    final systems = await c.read(phoneSystemsProvider.future);
    expect(systems.active!.name, 'Fernhill IT');
    await c.read(phoneSystemsProvider.notifier).markSignedOut('fernhill');
    final again = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(c.read(preferencesProvider)),
        secretStoreProvider.overrideWithValue(c.read(secretStoreProvider)),
      ],
    );
    addTearDown(again.dispose);
    final reloaded = await again.read(phoneSystemsProvider.future);
    expect(reloaded.active!.signedIn, isFalse);
    expect(await again.read(secretStoreProvider).read(fernhill().sessionKey), isNull);
  });

  test('signing in as another account on the same server reloads connectionProvider', () async {
    final c = containerWith([fernhill()]);
    final first = await c.read(connectionProvider('fernhill').future);
    expect(first, isNotNull);
    final firstHeader = first!.cookies.header;
    expect(firstHeader, isNotEmpty);
    expect(firstHeader, isNot('neopbx.sid=ada-session'));

    // Keep connectionProvider alive while the user signs in as a second account
    // on the same server address without signing out first.
    final sub = c.listen(connectionProvider('fernhill'), (_, _) {});
    addTearDown(sub.close);

    final secondSystem = fernhill().copyWith(username: 'ada');
    await c.read(phoneSystemsProvider.notifier).add(secondSystem, CookieJar({'neopbx.sid': 'ada-session'}));

    final second = await c.read(connectionProvider('fernhill').future);
    expect(second, isNotNull);
    expect(second, isNot(same(first)));
    expect(second!.cookies.header, 'neopbx.sid=ada-session');
  });

  test('removing a phone system wipes chat cache, drafts, outbox, notifications, voicemail playback and prefs without touching other systems', () async {
    final kanzlei = PhoneSystem(
      id: 'kanzlei',
      address: ServerAddress.parse('pbx.kanzlei.example').$1!,
      name: 'Kanzlei',
      version: '0.1.5',
      username: 'clara',
      signedIn: true,
    );
    final (prefs, secrets) = storesWith([kanzlei, fernhill()]);
    final cacheRoot = await Directory.systemTemp.createTemp('neopbx_remove_test_');
    addTearDown(() async {
      if (cacheRoot.existsSync()) await cacheRoot.delete(recursive: true);
    });
    final cache = FileChatCacheStore(() async => cacheRoot);
    final notifier = FakeChatLocalNotifier();
    final chatPlatform = FakeChatPlatform();
    final audioPlatform = FakeVoicemailAudioPlatform();
    final voicemailPlayer = FakeVoicemailAudioPlayer(audioPlatform);
    final recordingPlayer = FakeRecordingAudioPlayer();
    addTearDown(() async {
      await notifier.dispose();
      await voicemailPlayer.dispose();
      await audioPlatform.dispose();
      recordingPlayer.dispose();
    });

    final c = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        secretStoreProvider.overrideWithValue(secrets),
        chatCacheStoreProvider.overrideWithValue(cache),
        chatLocalNotifierProvider.overrideWithValue(notifier),
        chatPlatformProvider.overrideWithValue(chatPlatform),
        voicemailAudioPlatformProvider.overrideWithValue(audioPlatform),
        voicemailPlayerProvider.overrideWithValue(voicemailPlayer),
        recordingAudioPlayerProvider.overrideWithValue(recordingPlayer),
      ],
    );
    addTearDown(c.dispose);

    // Seed per-system chat cache files, drafts, outbox and notifications for both systems.
    for (final id in ['kanzlei', 'fernhill']) {
      await cache.writeDraft(id, 'conv-1', 'Draft for $id');
      await cache.writeOutbox(id, [
        OutboxMessage(
          clientId: 'cid-$id',
          conversationId: 'conv-1',
          body: 'Queued for $id',
          createdAt: '2026-12-07T09:00:00.000Z',
        ),
      ]);
      await cache.writeFile(id, 'file-1', 'note.pdf', Uint8List.fromList([1, 2, 3, 4]));
      await notifier.showMessage(
        ChatLocalNotification(systemId: id, conversationId: 'conv-1', title: 'Jonas', body: 'Hello $id'),
      );
      await prefs.setString('recent_seen:$id', '2026-12-07T09:00:00Z');
      await prefs.setString('favourites:$id', '["201"]');
      await secrets.write('sip.$id', 'secret-for-$id');
      await PhoneSystemsController.registerSystemSecretKey(prefs, id, 'sip.$id');
    }

    // Load active voicemail audio into memory.
    await voicemailPlayer.loadBytes(
      'msg:v1',
      Uint8List.fromList([0, 1, 2, 3]),
      fallbackDuration: const Duration(seconds: 5),
    );
    await voicemailPlayer.play();
    expect(voicemailPlayer.current.status, VoicemailPlaybackStatus.playing);

    final kanzleiDir = Directory('${cacheRoot.path}/${FileChatCacheStore.encodeSystemDir('kanzlei')}');
    final fernhillDir = Directory('${cacheRoot.path}/${FileChatCacheStore.encodeSystemDir('fernhill')}');
    expect(kanzleiDir.existsSync(), isTrue);
    expect(fernhillDir.existsSync(), isTrue);

    await c.read(phoneSystemsProvider.notifier).remove('kanzlei');

    // Removed system's chat folder, drafts, outbox, files, notifications and prefs are gone.
    expect(kanzleiDir.existsSync(), isFalse);
    expect(await cache.readDrafts('kanzlei'), isEmpty);
    expect(await cache.readOutbox('kanzlei'), isEmpty);
    expect(await cache.readFile('kanzlei', 'file-1', 'note.pdf'), isNull);
    expect(notifier.cancelledSystems, ['kanzlei']);
    expect(await prefs.getString('recent_seen:kanzlei'), isNull);
    expect(await prefs.getString('favourites:kanzlei'), isNull);
    expect(await secrets.read('sip.kanzlei'), isNull);
    expect(await prefs.getString('system_secret_keys.kanzlei'), isNull);
    expect(voicemailPlayer.current.status, VoicemailPlaybackStatus.idle);
    expect(voicemailPlayer.current.sourceKey, isNull);

    // Other phone system stays intact.
    expect(fernhillDir.existsSync(), isTrue);
    expect(await cache.readDrafts('fernhill'), {'conv-1': 'Draft for fernhill'});
    expect(await cache.readOutbox('fernhill'), hasLength(1));
    expect(await cache.readFile('fernhill', 'file-1', 'note.pdf'), isNotNull);
    expect(notifier.cancelledSystems, isNot(contains('fernhill')));
    expect(await prefs.getString('recent_seen:fernhill'), '2026-12-07T09:00:00Z');
    expect(await prefs.getString('favourites:fernhill'), '["201"]');
    expect(await secrets.read('sip.fernhill'), 'secret-for-fernhill');
  });

  test('signing out or switching to a different account on the same server wipes previous account caches and secrets', () async {
    final (prefs, secrets) = storesWith([fernhill()]);
    final cacheRoot = await Directory.systemTemp.createTemp('neopbx_switch_test_');
    addTearDown(() async {
      if (cacheRoot.existsSync()) await cacheRoot.delete(recursive: true);
    });
    final cache = FileChatCacheStore(() async => cacheRoot);
    final notifier = FakeChatLocalNotifier();
    final chatPlatform = FakeChatPlatform();
    final audioPlatform = FakeVoicemailAudioPlatform();
    final voicemailPlayer = FakeVoicemailAudioPlayer(audioPlatform);
    final recordingPlayer = FakeRecordingAudioPlayer();
    addTearDown(() async {
      await notifier.dispose();
      await voicemailPlayer.dispose();
      await audioPlatform.dispose();
      recordingPlayer.dispose();
    });

    final c = ProviderContainer(
      overrides: [
        preferencesProvider.overrideWithValue(prefs),
        secretStoreProvider.overrideWithValue(secrets),
        chatCacheStoreProvider.overrideWithValue(cache),
        chatLocalNotifierProvider.overrideWithValue(notifier),
        chatPlatformProvider.overrideWithValue(chatPlatform),
        voicemailAudioPlatformProvider.overrideWithValue(audioPlatform),
        voicemailPlayerProvider.overrideWithValue(voicemailPlayer),
        recordingAudioPlayerProvider.overrideWithValue(recordingPlayer),
      ],
    );
    addTearDown(c.dispose);

    // 1. markSignedOut wipes chat cache, notifications and active voicemail audio even without HomeShell mounted.
    await cache.writeDraft('fernhill', 'conv-1', 'Clara draft');
    await notifier.showMessage(
      const ChatLocalNotification(systemId: 'fernhill', conversationId: 'conv-1', title: 'Jonas', body: 'Hi'),
    );
    await voicemailPlayer.loadBytes(
      'msg:v1',
      Uint8List.fromList([0, 1, 2, 3]),
      fallbackDuration: const Duration(seconds: 5),
    );
    await voicemailPlayer.play();
    await c.read(phoneSystemsProvider.notifier).markSignedOut('fernhill');
    expect(await cache.readDrafts('fernhill'), isEmpty);
    expect(notifier.cancelledSystems, contains('fernhill'));
    expect(voicemailPlayer.current.status, VoicemailPlaybackStatus.idle);

    // 2. Signing back in as Clara, seeding per-user data, then signing in as Ada on the same server wipes Clara's data.
    await c.read(phoneSystemsProvider.notifier).add(fernhill(), CookieJar({'neopbx.sid': 'clara-session'}));
    final claraConn = await c.read(connectionProvider('fernhill').future);
    expect(claraConn!.cookies.hasSession, isTrue);
    final sub = c.listen(connectionProvider('fernhill'), (_, _) {});
    addTearDown(sub.close);

    await cache.writeDraft('fernhill', 'conv-1', 'Clara private draft');
    await prefs.setString('recent_seen:fernhill', '2026-12-07T09:00:00Z');
    await prefs.setString('favourites:fernhill', '["201"]');
    await secrets.write('sip.fernhill', 'clara-sip-secret');
    await PhoneSystemsController.registerSystemSecretKey(prefs, 'fernhill', 'sip.fernhill');

    await c
        .read(phoneSystemsProvider.notifier)
        .add(fernhill().copyWith(username: 'ada'), CookieJar({'neopbx.sid': 'ada-session'}));
    final adaConn = await c.read(connectionProvider('fernhill').future);

    expect(claraConn.cookies.hasSession, isFalse, reason: 'disposed connection wipes in-memory cookies');
    expect(adaConn!.cookies.header, 'neopbx.sid=ada-session');
    expect(await cache.readDrafts('fernhill'), isEmpty);
    expect(await prefs.getString('recent_seen:fernhill'), isNull);
    expect(await prefs.getString('favourites:fernhill'), isNull);
    expect(await secrets.read('sip.fernhill'), isNull);
  });
}
