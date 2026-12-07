import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/neopbx_api.g.dart';
import '../../design/widgets/avatar.dart';

/// Filter options for the conversation list, matching `GET /api/chat/conversations?show=...`.
enum ChatShowFilter {
  all(''),
  team('team'),
  external('external'),
  waiting('waiting'),
  mine('mine'),
  closed('closed');

  const ChatShowFilter(this.queryValue);

  /// The query parameter sent to the server (`''` omits `show`).
  final String queryValue;

  static ChatShowFilter fromQuery(String? value) {
    for (final f in values) {
      if (f.queryValue == value) return f;
    }
    return ChatShowFilter.all;
  }
}

/// Who is signed in to chat on the active phone system.
@immutable
class ChatViewer {
  const ChatViewer({
    required this.accountId,
    required this.username,
    required this.displayName,
    this.canViewExternal = false,
    this.canEditExternal = false,
  });

  factory ChatViewer.fromJson(Map<String, Object?> json) => ChatViewer(
    accountId: json['account_id'] as String? ?? '',
    username: json['username'] as String? ?? '',
    displayName: json['display_name'] as String? ?? '',
    canViewExternal: json['can_view_external'] as bool? ?? false,
    canEditExternal: json['can_edit_external'] as bool? ?? false,
  );

  static const empty = ChatViewer(accountId: '', username: '', displayName: '');

  final String accountId;
  final String username;
  final String displayName;

  /// Holds `chat.view` (or is owner): offered external SMS conversations and filters.
  final bool canViewExternal;

  /// Holds `chat.edit` (or is owner): supervises external conversations.
  final bool canEditExternal;

  Map<String, Object?> toJson() => {
    'account_id': accountId,
    'username': username,
    'display_name': displayName,
    'can_view_external': canViewExternal,
    'can_edit_external': canEditExternal,
  };
}

/// Colleague information resolved from `/api/chat/people` and `/api/presence`.
@immutable
class ChatPeerInfo {
  const ChatPeerInfo({
    required this.accountId,
    required this.username,
    required this.name,
    this.extension = '',
    this.departments = '',
    this.online = false,
    this.presenceKind = PresenceKind.offline,
    this.presenceStatus = '',
    this.presenceLine = '',
  });

  final String accountId;
  final String username;
  final String name;
  final String extension;
  final String departments;
  final bool online;
  final PresenceKind presenceKind;
  final String presenceStatus;
  final String presenceLine;
}

/// A file or photo selected on the phone before upload.
@immutable
class ChatPickedFile {
  const ChatPickedFile({
    required this.path,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    this.stripMetadata = false,
  });

  final String path;
  final String name;
  final String mimeType;
  final int sizeBytes;

  /// True for photos chosen from the gallery or taken with the camera so
  /// location and other non-display metadata are removed before upload.
  /// Arbitrary files chosen through "Choose a file" keep this false.
  final bool stripMetadata;

  ChatPickedFile copyWith({String? path, String? name, String? mimeType, int? sizeBytes, bool? stripMetadata}) =>
      ChatPickedFile(
        path: path ?? this.path,
        name: name ?? this.name,
        mimeType: mimeType ?? this.mimeType,
        sizeBytes: sizeBytes ?? this.sizeBytes,
        stripMetadata: stripMetadata ?? this.stripMetadata,
      );
}

/// Upload state of one attachment staged in the composer.
enum AttachmentUploadStatus { uploading, uploaded, failed }

/// One attachment staged in the composer, with upload progress and retry state.
@immutable
class PendingUpload {
  const PendingUpload({
    required this.localId,
    required this.file,
    this.progress = 0,
    this.status = AttachmentUploadStatus.uploading,
    this.uploaded,
    this.error,
  });

  final String localId;
  final ChatPickedFile file;
  final double progress;
  final AttachmentUploadStatus status;
  final ChatFile? uploaded;
  final String? error;

  PendingUpload copyWith({
    double? progress,
    AttachmentUploadStatus? status,
    ChatFile? uploaded,
    String? error,
    bool clearError = false,
  }) => PendingUpload(
    localId: localId,
    file: file,
    progress: progress ?? this.progress,
    status: status ?? this.status,
    uploaded: uploaded ?? this.uploaded,
    error: clearError ? null : (error ?? this.error),
  );
}

/// Lifecycle of a message stored in the local offline outbox.
enum OutboxStatus { queued, sending, failed }

/// A message written while offline or in flight, sent in FIFO order per conversation.
@immutable
class OutboxMessage {
  const OutboxMessage({
    required this.clientId,
    required this.conversationId,
    required this.body,
    required this.createdAt,
    this.replyTo,
    this.fileIds = const [],
    this.attachments = const [],
    this.status = OutboxStatus.queued,
    this.error,
  });

  factory OutboxMessage.fromJson(Map<String, Object?> json) => OutboxMessage(
    clientId: json['client_id'] as String? ?? '',
    conversationId: json['conversation_id'] as String? ?? '',
    body: json['body'] as String? ?? '',
    createdAt: json['created_at'] as String? ?? '',
    replyTo: json['reply_to'] is Map<String, Object?>
        ? ChatReplyRef.fromJson(json['reply_to']! as Map<String, Object?>)
        : null,
    fileIds: (json['file_ids'] as List<Object?>? ?? const []).whereType<String>().toList(),
    attachments: (json['attachments'] as List<Object?>? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(ChatFile.fromJson)
        .toList(),
    status: switch (json['status'] as String?) {
      'sending' => OutboxStatus.queued,
      'failed' => OutboxStatus.failed,
      _ => OutboxStatus.queued,
    },
    error: json['error'] as String?,
  );

  final String clientId;
  final String conversationId;
  final String body;
  final String createdAt;
  final ChatReplyRef? replyTo;
  final List<String> fileIds;
  final List<ChatFile> attachments;
  final OutboxStatus status;
  final String? error;

  OutboxMessage copyWith({OutboxStatus? status, String? error, bool clearError = false}) => OutboxMessage(
    clientId: clientId,
    conversationId: conversationId,
    body: body,
    createdAt: createdAt,
    replyTo: replyTo,
    fileIds: fileIds,
    attachments: attachments,
    status: status ?? this.status,
    error: clearError ? null : (error ?? this.error),
  );

  Map<String, Object?> toJson() => {
    'client_id': clientId,
    'conversation_id': conversationId,
    'body': body,
    'created_at': createdAt,
    if (replyTo != null) 'reply_to': replyTo!.toJson(),
    'file_ids': fileIds,
    'attachments': [for (final a in attachments) a.toJson()],
    'status': status.name,
    if (error != null) 'error': error,
  };
}

/// Who is currently typing in a conversation.
@immutable
class TypingPerson {
  const TypingPerson({required this.accountId, required this.name, required this.until});

  final String accountId;
  final String name;
  final DateTime until;
}

/// Persisted snapshot of one phone system's chat state for instant startup and offline display.
@immutable
class ChatSystemSnapshot {
  const ChatSystemSnapshot({
    required this.conversations,
    required this.unread,
    required this.viewer,
    this.preferences,
    this.people = const [],
    this.presence = const [],
    this.cachedAt,
  });

  factory ChatSystemSnapshot.fromJson(Map<String, Object?> json) => ChatSystemSnapshot(
    conversations: (json['conversations'] as List<Object?>? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(ChatConversation.fromJson)
        .toList(),
    unread: json['unread'] is Map<String, Object?>
        ? ChatUnread.fromJson(json['unread']! as Map<String, Object?>)
        : const ChatUnread(conversations: 0, messages: 0, waiting: 0),
    viewer: json['viewer'] is Map<String, Object?>
        ? ChatViewer.fromJson(json['viewer']! as Map<String, Object?>)
        : ChatViewer.empty,
    preferences: json['preferences'] is Map<String, Object?>
        ? ChatPreferences.fromJson(json['preferences']! as Map<String, Object?>)
        : null,
    people: (json['people'] as List<Object?>? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(ChatPersonResult.fromJson)
        .toList(),
    presence: (json['presence'] as List<Object?>? ?? const [])
        .whereType<Map<String, Object?>>()
        .map(PresenceEntry.fromJson)
        .toList(),
    cachedAt: json['cached_at'] as String?,
  );

  final List<ChatConversation> conversations;
  final ChatUnread unread;
  final ChatViewer viewer;
  final ChatPreferences? preferences;
  final List<ChatPersonResult> people;
  final List<PresenceEntry> presence;
  final String? cachedAt;

  Map<String, Object?> toJson() => {
    'conversations': [for (final c in conversations) c.toJson()],
    'unread': unread.toJson(),
    'viewer': viewer.toJson(),
    if (preferences != null) 'preferences': preferences!.toJson(),
    'people': [for (final p in people) p.toJson()],
    'presence': [for (final e in presence) e.toJson()],
    if (cachedAt != null) 'cached_at': cachedAt,
  };
}

/// State of the active phone system's conversation list and shared chat metadata.
@immutable
class ChatListState {
  const ChatListState({
    this.systemId,
    this.signedOut = false,
    this.conversations = const [],
    this.total = 0,
    this.show = ChatShowFilter.all,
    this.search = '',
    this.searchResults = const [],
    this.searchLoading = false,
    this.loading = false,
    this.error,
    this.forbidden = false,
    this.offline = false,
    this.unread = const ChatUnread(conversations: 0, messages: 0, waiting: 0),
    this.viewer = ChatViewer.empty,
    this.preferences,
    this.people = const {},
    this.presenceByExtension = const {},
    this.drafts = const {},
    this.outbox = const [],
    this.quickReplies = const [],
    this.selectedId,
  });

  final String? systemId;
  final bool signedOut;
  final List<ChatConversation> conversations;
  final int total;
  final ChatShowFilter show;
  final String search;
  final List<ChatSearchResult> searchResults;
  final bool searchLoading;
  final bool loading;
  final String? error;
  final bool forbidden;
  final bool offline;
  final ChatUnread unread;
  final ChatViewer viewer;
  final ChatPreferences? preferences;

  /// Reachable people keyed by account id.
  final Map<String, ChatPersonResult> people;

  /// Live extension presence keyed by extension number ("201").
  final Map<String, PresenceEntry> presenceByExtension;

  /// Per-conversation unsent draft text.
  final Map<String, String> drafts;

  /// Ordered local outbox messages for this phone system.
  final List<OutboxMessage> outbox;

  /// Quick replies for external conversations.
  final List<ChatQuickReply> quickReplies;

  /// Currently selected conversation in tablet split view.
  final String? selectedId;

  bool get showExternalFilters => viewer.canViewExternal || conversations.any((c) => c.kind == 'external');

  ChatListState copyWith({
    String? systemId,
    bool clearSystemId = false,
    bool? signedOut,
    List<ChatConversation>? conversations,
    int? total,
    ChatShowFilter? show,
    String? search,
    List<ChatSearchResult>? searchResults,
    bool? searchLoading,
    bool? loading,
    String? error,
    bool clearError = false,
    bool? forbidden,
    bool? offline,
    ChatUnread? unread,
    ChatViewer? viewer,
    ChatPreferences? preferences,
    Map<String, ChatPersonResult>? people,
    Map<String, PresenceEntry>? presenceByExtension,
    Map<String, String>? drafts,
    List<OutboxMessage>? outbox,
    List<ChatQuickReply>? quickReplies,
    String? selectedId,
    bool clearSelectedId = false,
  }) => ChatListState(
    systemId: clearSystemId ? null : (systemId ?? this.systemId),
    signedOut: signedOut ?? this.signedOut,
    conversations: conversations ?? this.conversations,
    total: total ?? this.total,
    show: show ?? this.show,
    search: search ?? this.search,
    searchResults: searchResults ?? this.searchResults,
    searchLoading: searchLoading ?? this.searchLoading,
    loading: loading ?? this.loading,
    error: clearError ? null : (error ?? this.error),
    forbidden: forbidden ?? this.forbidden,
    offline: offline ?? this.offline,
    unread: unread ?? this.unread,
    viewer: viewer ?? this.viewer,
    preferences: preferences ?? this.preferences,
    people: people ?? this.people,
    presenceByExtension: presenceByExtension ?? this.presenceByExtension,
    drafts: drafts ?? this.drafts,
    outbox: outbox ?? this.outbox,
    quickReplies: quickReplies ?? this.quickReplies,
    selectedId: clearSelectedId ? null : (selectedId ?? this.selectedId),
  );
}

/// State of one open conversation thread.
@immutable
class ChatThreadState {
  const ChatThreadState({
    required this.conversationId,
    this.conversation,
    this.messages = const [],
    this.hasMore = false,
    this.loading = true,
    this.loadingOlder = false,
    this.error,
    this.forbidden = false,
    this.gone = false,
    this.readMarks = const {},
    this.typing = const {},
    this.members = const [],
    this.membersLoaded = false,
    this.replyTo,
    this.editing,
    this.pendingUploads = const [],
    this.actionError,
  });

  final String conversationId;
  final ChatConversation? conversation;

  /// Server-confirmed messages, kept oldest first.
  final List<ChatMessage> messages;
  final bool hasMore;
  final bool loading;
  final bool loadingOlder;
  final String? error;
  final bool forbidden;
  final bool gone;

  /// Newest message id read by each other account (`accountId -> lastReadId`).
  final Map<String, String> readMarks;

  /// People currently typing (`accountId -> TypingPerson`).
  final Map<String, TypingPerson> typing;
  final List<ChatMember> members;
  final bool membersLoaded;
  final ChatMessage? replyTo;
  final ChatMessage? editing;
  final List<PendingUpload> pendingUploads;
  final String? actionError;

  ChatThreadState copyWith({
    ChatConversation? conversation,
    List<ChatMessage>? messages,
    bool? hasMore,
    bool? loading,
    bool? loadingOlder,
    String? error,
    bool clearError = false,
    bool? forbidden,
    bool? gone,
    Map<String, String>? readMarks,
    Map<String, TypingPerson>? typing,
    List<ChatMember>? members,
    bool? membersLoaded,
    ChatMessage? replyTo,
    bool clearReplyTo = false,
    ChatMessage? editing,
    bool clearEditing = false,
    List<PendingUpload>? pendingUploads,
    String? actionError,
    bool clearActionError = false,
  }) => ChatThreadState(
    conversationId: conversationId,
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    loading: loading ?? this.loading,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    error: clearError ? null : (error ?? this.error),
    forbidden: forbidden ?? this.forbidden,
    gone: gone ?? this.gone,
    readMarks: readMarks ?? this.readMarks,
    typing: typing ?? this.typing,
    members: members ?? this.members,
    membersLoaded: membersLoaded ?? this.membersLoaded,
    replyTo: clearReplyTo ? null : (replyTo ?? this.replyTo),
    editing: clearEditing ? null : (editing ?? this.editing),
    pendingUploads: pendingUploads ?? this.pendingUploads,
    actionError: clearActionError ? null : (actionError ?? this.actionError),
  );
}
