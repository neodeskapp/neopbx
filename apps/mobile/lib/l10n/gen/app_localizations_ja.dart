// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get addAddress => 'アドレス';

  @override
  String get addChecking => 'アドレスを確認中';

  @override
  String get addErrorCertificate => 'このアドレスの証明書が有効でないため、アプリは接続しません。';

  @override
  String get addErrorEmpty => '先にアドレスを入力してください。';

  @override
  String get addErrorHttp => 'アプリは https でのみ接続します。';

  @override
  String get addErrorInvalid => 'これはアドレスではありません。pbx.example.com のように入力してください。';

  @override
  String get addErrorNetwork => 'アドレスに接続できません。アドレスと接続を確認してください。';

  @override
  String get addErrorNotNeopbx => 'このアドレスで応答する NeoPBX はありません。';

  @override
  String get addText => '電話システムのアドレスを入力してください。管理者に確認できます。';

  @override
  String get answer => '応答';

  @override
  String get askFirst => '先に確認';

  @override
  String get audio => 'オーディオ';

  @override
  String get backToCall => '通話に戻る';

  @override
  String get barSettings => '設定';

  @override
  String barSystem(String name) {
    return '電話システム: $name。切り替え';
  }

  @override
  String get call => '発信';

  @override
  String get callAddNow => '通話に追加';

  @override
  String get callAddPerson => '人を追加';

  @override
  String get callAddTitle => '通話に人を追加';

  @override
  String callCalledYou(String number) {
    return '$number から着信';
  }

  @override
  String get callControls => '通話の操作';

  @override
  String get callFindColleague => '同僚を検索';

  @override
  String get callGood => '良好な接続';

  @override
  String get callHangUp => '通話終了';

  @override
  String callHeldRow(String name) {
    return '$name、保留中。この通話に切り替え';
  }

  @override
  String get callHereNow => 'この通話は今ここにあります';

  @override
  String get callHoldAnswer => '保留して応答';

  @override
  String callIncomingFrom(String name) {
    return '$name からの着信';
  }

  @override
  String callIncomingOn(String line) {
    return '$line への着信';
  }

  @override
  String get callJoin => '統合';

  @override
  String get callMicOpen => '電話の設定を開く';

  @override
  String get callMicText => 'NeoPBX で通話するにはマイクが必要です。電話の設定で NeoPBX のマイクをオンにしてから戻ってください。';

  @override
  String get callMicTitle => 'マイクを許可';

  @override
  String get callMove => 'この通話を移動';

  @override
  String get callMoveBack => 'この電話に戻す';

  @override
  String get callMoveCall => '通話を移動';

  @override
  String get callNoise => 'ノイズ抑制';

  @override
  String callNowOn(String device) {
    return '現在 $device';
  }

  @override
  String callOnHold(String time) {
    return '保留中 $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return '$line で $number から';
  }

  @override
  String callReconnecting(String seconds) {
    return '再接続中、$seconds 秒';
  }

  @override
  String get callReply => 'メッセージで返信';

  @override
  String get callReplyBusy => '別の通話中です。メッセージを残してください。';

  @override
  String get callReplyChat => 'チャットでメッセージを送ってもらえますか?';

  @override
  String get callReplyLater => '数分後にかけ直します。';

  @override
  String get callReplyOwn => 'または自分で入力';

  @override
  String get callReplySend => '送信して拒否';

  @override
  String callReplyTitle(String name) {
    return '$name に返信';
  }

  @override
  String get callResume => '再開';

  @override
  String get callSecondCall => '2 件目の着信';

  @override
  String get callSendNow => '今すぐ転送';

  @override
  String get callSendVoicemail => 'ボイスメールに転送';

  @override
  String get callSwap => '切り替え';

  @override
  String get callTonesSent => '送信したトーン';

  @override
  String get callTransfer => '転送';

  @override
  String callTransferTitle(String name) {
    return '$name を転送';
  }

  @override
  String get callVideo => 'ビデオ';

  @override
  String get callWeak => '弱い接続';

  @override
  String get callWeakNote => '接続が弱い: ネットワークで音声が途切れています';

  @override
  String callWith(String name) {
    return '$name との通話';
  }

  @override
  String callYouCalled(String number) {
    return '$number に発信';
  }

  @override
  String get cancel => 'キャンセル';

  @override
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'ファイルを添付';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'この端末ではカメラを利用できません。';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'ファイルを選択';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => '写真を選択';

  @override
  String get chatClose => 'Mark dealt with';

  @override
  String get chatCloseText => 'It leaves the open lists. A new message of the person starts a new conversation.';

  @override
  String chatCloseTitle(String title) {
    return 'Mark $title dealt with?';
  }

  @override
  String get chatClosedDone => 'The conversation was marked dealt with.';

  @override
  String get chatClosedNotice => 'This conversation was dealt with. Open it again to answer.';

  @override
  String get chatContactOptedOut => 'Does not want messages (STOP)';

  @override
  String get chatConversationActions => 'Conversation actions';

  @override
  String get chatConversations => '会話';

  @override
  String get chatCopied => 'クリップボードにコピーしました';

  @override
  String get chatCopy => 'コピー';

  @override
  String get chatDayToday => '今日';

  @override
  String get chatDayYesterday => '昨日';

  @override
  String get chatDelete => '削除';

  @override
  String get chatDeleteMessage => 'Delete message';

  @override
  String get chatDeleteMessageText =>
      'Everyone in the conversation sees that a message was deleted. Its text and files are gone.';

  @override
  String get chatDeleteMessageTitle => 'Delete this message?';

  @override
  String get chatDeleteText => 'Every message and file of the conversation is deleted for everyone.';

  @override
  String chatDeleteTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get chatDeliveryDelivered => '配信済み';

  @override
  String get chatDeliveryFailed => '未配信';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => '送信済み';

  @override
  String get chatDepartment => '部署';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return '下書き: $text';
  }

  @override
  String get chatEdit => '編集';

  @override
  String get chatEdited => '編集済み';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => '同僚とのチャットや外部からのメッセージがここに表示されます。';

  @override
  String get chatEmptyTitle => 'まだ会話はありません';

  @override
  String get chatExtension => '内線';

  @override
  String get chatFileOpenFailed => 'ファイルを開けませんでした。';

  @override
  String chatFileTooLarge(String max) {
    return 'ファイルが $max を超えています。';
  }

  @override
  String get chatFileTypeNotAllowed => 'このファイル形式は許可されていません。';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return '1件のメッセージに添付できるファイルは最大 $max 件です。';
  }

  @override
  String get chatForbidden => 'この操作の権限がありません。';

  @override
  String get chatGroupTitle => 'Name of the group';

  @override
  String get chatLeave => 'Leave';

  @override
  String get chatLeaveText => 'You no longer see the group and its messages.';

  @override
  String chatLeaveTitle(String title) {
    return 'Leave $title?';
  }

  @override
  String get chatLinkOpenFailed => 'リンクを開けませんでした。';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => '以前のメッセージを読み込む';

  @override
  String get chatLoadingConversations => 'Loading conversations.';

  @override
  String get chatLoadingMembers => 'Loading members.';

  @override
  String get chatLoadingMessages => 'Loading messages.';

  @override
  String get chatLoadingPeople => 'Loading people.';

  @override
  String chatLost(String title) {
    return 'You no longer see the conversation $title.';
  }

  @override
  String get chatMakeAdmin => 'Make admin';

  @override
  String get chatMakeMember => 'Make member';

  @override
  String get chatMakeOwner => 'Hand the group on';

  @override
  String chatMemberActions(String name) {
    return 'Actions for $name';
  }

  @override
  String get chatMembers => 'メンバー';

  @override
  String chatMembersCount(String count) {
    return 'Members: $count';
  }

  @override
  String get chatMembersFailed => 'The members could not be loaded.';

  @override
  String chatMembersTitle(String title) {
    return 'Members of $title';
  }

  @override
  String get chatMessageActions => 'Message actions';

  @override
  String get chatMessageDeleted => 'このメッセージは削除されました。';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'メッセージ';

  @override
  String get chatMute => 'ミュート';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => '新しい会話';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => '新しいメッセージ';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => '新しい会話';

  @override
  String get chatNoConversation => 'No conversation open';

  @override
  String get chatNoConversationsFiltered => 'No conversation matches.';

  @override
  String get chatNoMembers => 'No members.';

  @override
  String get chatNoMessages => 'No messages yet. Write the first one.';

  @override
  String get chatNoPeople => 'There is nobody you can chat with yet.';

  @override
  String get chatNoPeopleFound => 'Nobody matches.';

  @override
  String get chatNoSmsNumbers => 'No number of yours takes SMS yet.';

  @override
  String get chatNotificationChannel => 'チャットメッセージ';

  @override
  String get chatNotificationReply => '返信';

  @override
  String get chatNotificationReplyHint => '返信を入力';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => 'オフライン';

  @override
  String get chatOfflineQueued => '接続を待機中';

  @override
  String get chatOnline => 'オンライン';

  @override
  String get chatOpen => '開く';

  @override
  String get chatOpenFile => 'ファイルを開く';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return '$name の詳細';
  }

  @override
  String get chatPick => '一覧から会話を選んでください。';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'クイック返信';

  @override
  String get chatReadOnlyNotice => 'Take the conversation to answer.';

  @override
  String chatRemoveFile(String name) {
    return 'Remove $name';
  }

  @override
  String get chatRemoveMember => 'Remove';

  @override
  String get chatRemoveMemberText => 'They no longer see the group and its messages.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get chatRename => 'Rename';

  @override
  String get chatRenameTitle => 'Rename the group';

  @override
  String get chatReopen => '再開';

  @override
  String get chatReply => '返信';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => '再試行';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'ファイルを保存';

  @override
  String get chatSearchConversations => '会話を検索';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => '既読';

  @override
  String get chatSend => '送信';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => 'すべて';

  @override
  String get chatShowClosed => '完了';

  @override
  String get chatShowExternal => '顧客';

  @override
  String get chatShowLabel => '表示';

  @override
  String get chatShowMine => '自分';

  @override
  String get chatShowTeam => 'チーム';

  @override
  String get chatShowWaiting => '待機中';

  @override
  String get chatSignedOut => 'メッセージの閲覧と送信には再度サインインしてください。';

  @override
  String get chatSmsFirstMessage => 'First message';

  @override
  String get chatSmsFrom => 'Send from';

  @override
  String get chatSmsTo => 'To number';

  @override
  String get chatSmsToHint => 'As you dial it, such as 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS to $number';
  }

  @override
  String get chatSomeone => 'Someone';

  @override
  String get chatStart => '開始';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => '対応中';

  @override
  String get chatStateClosed => '完了';

  @override
  String get chatStateWaiting => '待機中';

  @override
  String chatSystemClosed(String name) {
    return '$name marked the conversation dealt with.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Closed after $days days without a message.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name wants messages again.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name asked for no more messages.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name started the group $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name renamed the group to $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name added $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name left the group.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name removed $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name made $member an admin.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name made $member a member.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name handed the group to $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name opened the conversation again.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name took the conversation.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name sent the conversation back to $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name handed the conversation to $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => '担当する';

  @override
  String get chatTakePhoto => '写真を撮る';

  @override
  String chatTakenBy(String name) {
    return 'with $name';
  }

  @override
  String chatTooLong(String max) {
    return 'The message is longer than $max characters.';
  }

  @override
  String get chatTranscriptHint => 'Leave it empty to send no mail.';

  @override
  String get chatTranscriptTo => 'Mail the transcript to';

  @override
  String get chatTransfer => 'Hand on';

  @override
  String chatTransferBack(String name) {
    return 'Back to $name, where the first who answers takes it';
  }

  @override
  String get chatTransferFailed => 'The conversation could not be handed on.';

  @override
  String chatTransferTitle(String title) {
    return 'Hand on $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'People typing: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name is typing.';
  }

  @override
  String get chatUnmute => 'ミュート解除';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return 'アップロード中、$percent%';
  }

  @override
  String get chatWriteMessage => 'メッセージを入力';

  @override
  String get chatYou => 'あなた';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => '閉じる';

  @override
  String get commonBack => '戻る';

  @override
  String get commonContinue => '続行';

  @override
  String get commonDone => '完了';

  @override
  String get commonNobodyMatches => '一致する人はいません。';

  @override
  String get decline => '拒否';

  @override
  String dialCallAgain(String name, String number) {
    return '$name に再発信、$number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name に発信';
  }

  @override
  String get dialErase => '最後の文字を削除';

  @override
  String dialExtension(String number) {
    return '内線 $number';
  }

  @override
  String dialFillsIn(String name) {
    return '発信、$name を入力';
  }

  @override
  String get dialHash => 'シャープ';

  @override
  String get dialNothingTyped => '未入力';

  @override
  String get dialPad => 'ダイヤルパッド';

  @override
  String get dialPlaceholder => '名前または番号を入力';

  @override
  String get dialPlus => 'プラス記号を入力';

  @override
  String get dialStar => 'スター';

  @override
  String get hold => '保留';

  @override
  String get keypad => 'キーパッド';

  @override
  String get microphone => 'マイク';

  @override
  String get mute => 'ミュート';

  @override
  String get password => 'パスワード';

  @override
  String get recentEmptyText => 'どのデバイスでかけた通話も受けた通話もここに表示されます。';

  @override
  String get recentEmptyTitle => 'まだ通話はありません';

  @override
  String get recentOpenDialPad => 'ダイヤルパッドを開く';

  @override
  String get record => '録音';

  @override
  String get recoveryCode => 'リカバリーコード';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsClose => '設定を閉じる';

  @override
  String get settingsGallery => 'コンポーネントギャラリー';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLicences => 'ライセンス';

  @override
  String get settingsRemove => 'この電話から削除';

  @override
  String get settingsRemoveText => 'アプリはサインアウトし、この電話システムを削除します。後でもう一度追加できます。';

  @override
  String settingsRemoveTitle(String name) {
    return '$name を削除しますか?';
  }

  @override
  String get settingsSameAsPhone => '電話の設定に合わせる';

  @override
  String get settingsSignInAgain => 'もう一度サインイン';

  @override
  String get settingsTitle => '設定';

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get signIn => 'サインイン';

  @override
  String get signInCode => 'コード';

  @override
  String get signInCodeText => '認証アプリを開き、この電話システム用に表示される 6 桁を入力してください。';

  @override
  String get signInCodeTitle => 'コードを入力';

  @override
  String get signInErrorUnknown => '問題が発生しました。もう一度お試しください。';

  @override
  String get signInMustEnrol => '電話システムは先に第 2 要素を求めています。ウェブコンソールで設定してから、ここでサインインしてください。';

  @override
  String get signInOtherAddress => '別のアドレスを使う';

  @override
  String signInProvider(String name) {
    return '$name でサインイン';
  }

  @override
  String signInProviderFailed(String name) {
    return '$name でのサインインが完了しませんでした。';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'この電話システムは、まだ $name でアプリにサインインできません。パスワードでサインインするか、管理者に問い合わせてください。';
  }

  @override
  String signInServer(String host, String version) {
    return '$host、NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return '$name にサインイン';
  }

  @override
  String get signInUseAppCode => 'アプリのコードを使う';

  @override
  String get signInUseRecovery => 'リカバリーコードを使う';

  @override
  String get signOut => 'サインアウト';

  @override
  String get speaker => 'スピーカー';

  @override
  String get statusAvailable => '在席';

  @override
  String get statusAvailableDetail => 'すべてのデバイスで着信します';

  @override
  String get statusAway => '不在';

  @override
  String get statusAwayDetail => '着信は続き、チームには離席中と表示されます';

  @override
  String statusChange(String status) {
    return 'あなたのステータス: $status。ステータスを変更';
  }

  @override
  String get statusDnd => '応答不可';

  @override
  String get statusDndDetail => '着信はボイスメールに転送されます';

  @override
  String get statusTitle => 'あなたのステータス';

  @override
  String get systemsAdd => '電話システムを追加';

  @override
  String systemsDetail(String name, String number) {
    return '$name、内線 $number';
  }

  @override
  String get systemsHeading => '電話システム';

  @override
  String get systemsSignedOut => 'サインアウト済み';

  @override
  String get systemsTitle => '電話システム';

  @override
  String get tabsChat => 'チャット';

  @override
  String get tabsRecent => '履歴';

  @override
  String get tabsTeam => 'チーム';

  @override
  String get tabsVoicemail => 'ボイスメール';

  @override
  String get teamEmptyText => '同僚とそのステータスがここに表示されます。';

  @override
  String get teamEmptyTitle => '表示する同僚はいません';

  @override
  String get themeDark => 'ダーク';

  @override
  String get themeLight => 'ライト';

  @override
  String get username => 'ユーザー名';

  @override
  String get voicemailEmptyText => 'あなた宛てのメッセージと、聞くことができるボックスがここに表示されます。';

  @override
  String get voicemailEmptyTitle => 'メッセージはありません';
}
