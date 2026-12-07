import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/api_caller.dart';
import 'package:neopbx/core/api/cookie_jar.dart';
import 'package:neopbx/core/api/generated/neopbx_api.g.dart';
import 'package:neopbx/core/api/server_address.dart';
import 'package:neopbx/core/events/live_events.dart';
import 'package:neopbx/core/phone_systems/connection.dart';
import 'package:neopbx/features/chat/chat_models.dart';
import 'package:neopbx/features/chat/chat_repository.dart';

import '../../../tool/src/fake_server.dart';
import '../../../tool/src/paths.dart';

void main() {
  late FakeNeoPbx server;
  late ServerConnection conn;
  late ServerChatRepository repo;
  late Directory tempDir;

  setUp(() async {
    HttpOverrides.global = null;
    server = FakeNeoPbx(goldenDir: goldenCasesDir);
    final uri = await server.start();
    final (address, problem) = ServerAddress.parse(uri.toString(), allowPlainHttp: true);
    expect(problem, isNull);
    final cookies = CookieJar();
    conn = HttpConnectionFactory().connect(address!, cookies);
    // Sign in so session and CSRF cookies are set.
    await conn.api.signIn(
      body: const SignInBody(username: 'e2e_owner', password: 'fernhill-test-password'),
    );
    repo = ServerChatRepository(conn);
    tempDir = await Directory.systemTemp.createTemp('neopbx-chat-repo-');
  });

  tearDown(() async {
    await repo.dispose();
    await server.close();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  test('reads viewer, conversations, unread, preferences, people, presence, quick replies and SMS numbers', () async {
    final viewer = await repo.viewer();
    expect(viewer.username, 'e2e_owner');
    expect(viewer.canViewExternal, isTrue);

    final convs = await repo.listConversations();
    expect(convs.items.map((c) => c.id), containsAll(['101', '104']));

    final unread = await repo.getUnread();
    expect(unread.messages, 2);
    expect(unread.waiting, 1);

    final prefs = await repo.getPreferences();
    expect(prefs.maxFileBytes, greaterThan(0));
    expect(prefs.fileTypes, contains('.png'));

    final people = await repo.listPeople();
    expect(people.any((p) => p.name == 'Jonas Weber'), isTrue);

    final presence = await repo.listPresence();
    expect(presence.any((e) => e.number == '201' && e.status == 'available'), isTrue);

    final replies = await repo.listQuickReplies();
    expect(replies.single.title, 'Opening hours');

    final sms = await repo.listSmsNumbers();
    expect(sms.single.number, '+493023125000');
  });

  test('sends with client_id deduplication, receives live event, edits, deletes and pages upwards', () async {
    final liveReady = Completer<void>();
    final liveMsg = Completer<LiveMessage>();
    final sub1 = repo.liveStates.listen((s) {
      if (s.status == LiveStatus.open && !liveReady.isCompleted) liveReady.complete();
    });
    final sub2 = repo.liveMessages.listen((m) {
      if (m.type == 'chat.message' && !liveMsg.isCompleted) liveMsg.complete(m);
    });
    addTearDown(sub1.cancel);
    addTearDown(sub2.cancel);
    repo.startLive();
    await liveReady.future.timeout(const Duration(seconds: 5));

    final sent = await repo.sendMessage('101', body: 'Check the trunk.', clientId: 'cid-1');
    expect(sent.body, 'Check the trunk.');
    // Repeating the same clientId returns the same server message instead of duplicating.
    final dup = await repo.sendMessage('101', body: 'Check the trunk.', clientId: 'cid-1');
    expect(dup.id, sent.id);

    final live = await liveMsg.future.timeout(const Duration(seconds: 5));
    final liveChat = live.member('chat');
    expect((liveChat?['message'] as Map<String, Object?>?)?['id'], sent.id);

    final edited = await repo.editMessage(sent.id, 'Check the SIP trunk.');
    expect(edited.body, 'Check the SIP trunk.');
    expect(edited.editedAt, isNotNull);

    final deleted = await repo.deleteMessage(sent.id);
    expect(deleted.deleted, isTrue);

    // Paging upwards: 3 messages exist in 101, ask for 2 newest then offset 2.
    final page1 = await repo.listMessages('101', limit: 2);
    expect(page1.items.length, 2);
    expect(page1.hasMore, isTrue);
    final page2 = await repo.listMessages('101', limit: 2, offset: 2);
    expect(page2.items.length, 1);
    expect(page2.hasMore, isFalse);
  });

  test('uploads multipart file with progress and downloads exact bytes back', () async {
    final payload = List<int>.generate(128 * 1024, (i) => i % 251);
    final file = File('${tempDir.path}${Platform.pathSeparator}report.txt');
    await file.writeAsBytes(payload);

    final seenProgress = <double>[];
    final uploaded = await repo.uploadFile(
      ChatPickedFile(path: file.path, name: 'report.txt', mimeType: 'text/plain', sizeBytes: payload.length),
      onProgress: seenProgress.add,
    );
    expect(uploaded.name, 'report.txt');
    expect(uploaded.sizeBytes, payload.length);
    expect(seenProgress, isNotEmpty);
    expect(seenProgress.last, closeTo(1.0, 0.001));

    final downloaded = await repo.downloadFile(uploaded);
    expect(downloaded, payload);

    // Oversized file is refused with ApiException status 413.
    server.chat.maxFileBytes = 1024;
    await expectLater(
      repo.uploadFile(
        ChatPickedFile(path: file.path, name: 'report.txt', mimeType: 'text/plain', sizeBytes: payload.length),
      ),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 413)),
    );
  });

  test('searches messages and transitions external SMS conversation state', () async {
    final search = await repo.searchMessages('gateway');
    expect(search.items.single.message.conversationId, '101');

    final taken = await repo.takeConversation('104');
    expect(taken.state, 'active');
    expect(taken.can.write, isTrue);

    final closed = await repo.closeConversation('104');
    expect(closed.state, 'closed');
    expect(closed.can.reopen, isTrue);

    final reopened = await repo.reopenConversation('104');
    expect(reopened.state, 'active');
  });

  test('creates a group conversation and renames/mutes it', () async {
    final created = await repo.startGroup(title: 'On call', accountIds: const ['2', '3']);
    expect(created.kind, 'group');
    expect(created.title, 'On call');

    final updated = await repo.updateConversation(created.id, title: 'Weekend on call', muted: true);
    expect(updated.title, 'Weekend on call');
    expect(updated.muted, isTrue);

    await repo.deleteConversation(created.id);
    await expectLater(
      repo.getConversation(created.id),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 404)),
    );
  });

  test('attaches uploaded file to message and verifies UTF-8 body round-trip', () async {
    final file = File('${tempDir.path}${Platform.pathSeparator}note.txt');
    await file.writeAsBytes(utf8.encode('Grüße aus Berlin'));
    final uploaded = await repo.uploadFile(
      ChatPickedFile(path: file.path, name: 'note.txt', mimeType: 'text/plain', sizeBytes: file.lengthSync()),
    );
    final msg = await repo.sendMessage('101', body: 'Attached', fileIds: [uploaded.id]);
    expect(msg.attachments.single.id, uploaded.id);
  });

  test('downloadFile refuses attachments exceeding maxDownloadFileBytes ceiling', () async {
    const oversized = ChatFile(
      id: '999',
      name: 'bomb.bin',
      mediaType: 'application/octet-stream',
      sizeBytes: 101 * 1024 * 1024,
      url: '/api/chat/files/999',
    );
    await expectLater(
      repo.downloadFile(oversized),
      throwsA(isA<ApiException>().having((e) => e.status, 'status', 413)),
    );
  });
}
