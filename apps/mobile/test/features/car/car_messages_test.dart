import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/api/generated/neopbx_api.g.dart' show ChatFile, ChatMention, ChatMessage, ChatParty;
import 'package:neopbx/features/chat/chat_cache.dart';
import 'package:neopbx/features/chat/chat_notifications.dart';
import 'package:neopbx/features/chat/chat_providers.dart';
import 'package:neopbx/features/chat/chat_repository.dart';

import '../../support/harness.dart';

// Messages in the car come through the chat notifications: Android Auto reads
// them aloud, sends the spoken answer through the reply action and marks the
// conversation read through the mark-as-read action.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const message = ChatMessage(
    id: '9100',
    conversationId: '1',
    author: ChatParty(kind: 'account', id: '2', name: 'Jonas Weber'),
    body: 'Are you on your way?',
    mentions: <ChatMention>[],
    attachments: <ChatFile>[],
    clientId: '',
    direction: 'in',
    delivery: '',
    deliveryError: '',
    deleted: false,
    createdAt: '2026-12-09T08:05:00Z',
  );

  test('a message notification carries the mark-as-read action in the person\'s language', () async {
    final notifier = FakeChatLocalNotifier();
    addTearDown(notifier.dispose);
    final handler = DefaultChatNotificationHandler(
      notifier: notifier,
      cache: MemoryChatCacheStore(),
      resolveRepository: (_) async => FakeChatRepository.fernhill(),
      openConversation: (_, _) async {},
      resolveReadLabel: () => 'Als gelesen markieren',
    );
    await handler.handleBackgroundLiveMessage(
      systemId: 'fernhill',
      message: message,
      conversation: null,
      myAccountId: '1',
    );
    final shown = notifier.shown.single;
    expect(shown.toMap()['readLabel'], 'Als gelesen markieren');
    expect(shown.body, 'Are you on your way?');
  });

  test('hidden previews leave nothing to read aloud and no read action', () async {
    final notifier = FakeChatLocalNotifier();
    addTearDown(notifier.dispose);
    final handler = DefaultChatNotificationHandler(
      notifier: notifier,
      cache: MemoryChatCacheStore(),
      resolveRepository: (_) async => FakeChatRepository.fernhill(),
      openConversation: (_, _) async {},
      shouldHidePreview: () async => true,
      resolveReadLabel: () => 'Mark as read',
    );
    await handler.handleBackgroundLiveMessage(
      systemId: 'fernhill',
      message: message,
      conversation: null,
      myAccountId: '1',
    );
    final shown = notifier.shown.single;
    expect(shown.hidePreview, isTrue);
    expect(shown.body, isNot(contains('on your way')));
    expect(shown.readLabel, isEmpty);
  });

  test('the native mark-as-read reaches Dart as a read action', () async {
    final notifier = PlatformChatLocalNotifier();
    addTearDown(notifier.dispose);
    final got = <ChatNotificationAction>[];
    final sub = notifier.actions.listen(got.add);
    addTearDown(sub.cancel);
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.handlePlatformMessage(
      PlatformChatLocalNotifier.channel.name,
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('onNotificationRead', {'systemId': 'fernhill', 'conversationId': '1'}),
      ),
      (_) {},
    );
    await Future<void>.delayed(Duration.zero);
    expect(got.single.kind, ChatNotificationActionKind.read);
    expect(got.single.conversationId, '1');
  });

  testWidgets('a read action marks the conversation read on the server', (tester) async {
    final notifier = FakeChatLocalNotifier();
    final repo = FakeChatRepository.fernhill();
    final container = await pumpApp(tester, chatNotifier: notifier, chatRepositoryFor: (_) => repo);
    container.read(chatControllerProvider);
    await tester.pumpAndSettle();
    final systemId = container.read(chatControllerProvider).systemId!;
    notifier.simulateAction(ChatNotificationAction.read(systemId: systemId, conversationId: '1'));
    await tester.pumpAndSettle();
    expect(repo.readMarksSent.map((m) => m.$1), contains('1'));
    unawaited(repo.dispose());
  });
}
