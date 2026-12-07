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
  String get chatActionFailed => '操作に失敗しました。再試行してください。';

  @override
  String get chatAddMember => '追加';

  @override
  String get chatAddPeople => 'メンバーを追加';

  @override
  String get chatAttach => 'ファイルを添付';

  @override
  String get chatAttachedFiles => '添付ファイル';

  @override
  String get chatBackToList => '会話一覧に戻る';

  @override
  String get chatCameraUnavailable => 'この端末ではカメラを利用できません。';

  @override
  String get chatCancelEdit => '編集を中止';

  @override
  String get chatCancelReply => '返信を中止';

  @override
  String get chatChooseFile => 'ファイルを選択';

  @override
  String get chatChooseMembers => 'メンバーを選択';

  @override
  String get chatChoosePerson => '相手を選択';

  @override
  String get chatChoosePhoto => '写真を選択';

  @override
  String get chatClose => '対応済みにする';

  @override
  String get chatCloseText => '対応中の一覧から外れます。相手から新しいメッセージが届くと新しい会話が始まります。';

  @override
  String chatCloseTitle(String title) {
    return '$title を対応済みにしますか？';
  }

  @override
  String get chatClosedDone => '会話を対応済みにしました。';

  @override
  String get chatClosedNotice => 'この会話は対応済みです。返信するには再開してください。';

  @override
  String get chatContactOptedOut => '受信停止中（STOP）';

  @override
  String get chatConversationActions => '会話の操作';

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
  String get chatDeleteMessage => 'メッセージを削除';

  @override
  String get chatDeleteMessageText => 'メッセージが削除されたことは会話の全員に表示されます。本文とファイルは消去されます。';

  @override
  String get chatDeleteMessageTitle => 'このメッセージを削除しますか？';

  @override
  String get chatDeleteText => 'この会話のすべてのメッセージとファイルが全員から削除されます。';

  @override
  String chatDeleteTitle(String title) {
    return '$title を削除しますか？';
  }

  @override
  String get chatDeliveryDelivered => '配信済み';

  @override
  String get chatDeliveryFailed => '未配信';

  @override
  String get chatDeliveryQueued => '送信待ち';

  @override
  String get chatDeliverySent => '送信済み';

  @override
  String get chatDepartment => '部署';

  @override
  String get chatDepartmentConversation => '部署の全員';

  @override
  String chatDraftPrefix(String text) {
    return '下書き: $text';
  }

  @override
  String get chatEdit => '編集';

  @override
  String get chatEdited => '編集済み';

  @override
  String get chatEditing => 'メッセージを編集中';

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
    return 'ファイル: $count 件';
  }

  @override
  String chatFilesLimit(String max) {
    return '1件のメッセージに添付できるファイルは最大 $max 件です。';
  }

  @override
  String get chatForbidden => 'この操作の権限がありません。';

  @override
  String get chatGroupTitle => 'グループ名';

  @override
  String get chatLeave => '退出';

  @override
  String get chatLeaveText => 'このグループとメッセージは表示されなくなります。';

  @override
  String chatLeaveTitle(String title) {
    return '$title を退出しますか？';
  }

  @override
  String get chatLinkOpenFailed => 'リンクを開けませんでした。';

  @override
  String get chatLoadFailed => 'チャットを読み込めませんでした。';

  @override
  String get chatLoadOlder => '以前のメッセージを読み込む';

  @override
  String get chatLoadingConversations => '会話を読み込み中。';

  @override
  String get chatLoadingMembers => 'メンバーを読み込み中。';

  @override
  String get chatLoadingMessages => 'メッセージを読み込み中。';

  @override
  String get chatLoadingPeople => 'ユーザーを読み込み中。';

  @override
  String chatLost(String title) {
    return '会話 $title を表示できなくなりました。';
  }

  @override
  String get chatMakeAdmin => '管理者にする';

  @override
  String get chatMakeMember => 'メンバーにする';

  @override
  String get chatMakeOwner => 'グループを引き継ぐ';

  @override
  String chatMemberActions(String name) {
    return '$name の操作';
  }

  @override
  String get chatMembers => 'メンバー';

  @override
  String chatMembersCount(String count) {
    return 'メンバー: $count 人';
  }

  @override
  String get chatMembersFailed => 'メンバーを読み込めませんでした。';

  @override
  String chatMembersTitle(String title) {
    return '$title のメンバー';
  }

  @override
  String get chatMessageActions => 'メッセージの操作';

  @override
  String get chatMessageDeleted => 'このメッセージは削除されました。';

  @override
  String chatMessageTo(String title) {
    return '$title へのメッセージ';
  }

  @override
  String chatMessagesLabel(String title) {
    return '$title とのメッセージ';
  }

  @override
  String get chatMessagesMatching => 'メッセージ';

  @override
  String get chatMute => 'ミュート';

  @override
  String get chatMuted => 'ミュート中です。メンションされたときのみ通知されます。';

  @override
  String get chatNew => '新しい会話';

  @override
  String get chatNewDirect => '1 対 1';

  @override
  String get chatNewGroup => 'グループ';

  @override
  String get chatNewKind => '会話の種類';

  @override
  String get chatNewMessage => '新しいメッセージ';

  @override
  String chatNewMessageFrom(String name) {
    return '$name からの新着メッセージ';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => '新しい会話';

  @override
  String get chatNoConversation => '会話が開かれていません';

  @override
  String get chatNoConversationsFiltered => '一致する会話がありません。';

  @override
  String get chatNoMembers => 'メンバーがいません。';

  @override
  String get chatNoMessages => 'メッセージはまだありません。最初のメッセージを書きましょう。';

  @override
  String get chatNoPeople => 'チャットできる相手がまだいません。';

  @override
  String get chatNoPeopleFound => '一致する相手がいません。';

  @override
  String get chatNoPermission => 'この操作を行う権限がありません。管理者に依頼してください。';

  @override
  String get chatNoSmsNumbers => 'SMS を受信できる番号がまだありません。';

  @override
  String get chatNotificationChannel => 'チャットメッセージ';

  @override
  String get chatNotificationReply => '返信';

  @override
  String get chatNotificationReplyHint => '返信を入力';

  @override
  String get chatNumbersFailed => 'SMS 番号を読み込めませんでした。';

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
  String get chatPeopleFailed => 'ユーザーを読み込めませんでした。';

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
  String get chatReadOnlyNotice => '返信するにはこの会話を引き受けてください。';

  @override
  String chatRemoveFile(String name) {
    return '$name を削除';
  }

  @override
  String get chatRemoveMember => '削除';

  @override
  String get chatRemoveMemberText => 'このユーザーはグループとメッセージを見られなくなります。';

  @override
  String chatRemoveMemberTitle(String name) {
    return '$name を削除しますか？';
  }

  @override
  String get chatRename => '名前を変更';

  @override
  String get chatRenameTitle => 'グループ名を変更';

  @override
  String get chatReopen => '再開';

  @override
  String get chatReply => '返信';

  @override
  String chatReplyingTo(String name) {
    return '$name への返信';
  }

  @override
  String get chatRetry => '再試行';

  @override
  String get chatRoleAdmin => '管理者';

  @override
  String get chatRoleMember => 'メンバー';

  @override
  String get chatRoleOwner => 'オーナー';

  @override
  String get chatSaveEdit => '保存';

  @override
  String get chatSaveFile => 'ファイルを保存';

  @override
  String get chatSearchConversations => '会話を検索';

  @override
  String get chatSearchPeople => 'ユーザーを検索';

  @override
  String get chatSeen => '既読';

  @override
  String get chatSend => '送信';

  @override
  String get chatSendFailed => 'メッセージを送信できませんでした。';

  @override
  String get chatSending => '送信中';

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
  String get chatSmsFirstMessage => '最初のメッセージ';

  @override
  String get chatSmsFrom => '送信元番号';

  @override
  String get chatSmsTo => '宛先番号';

  @override
  String get chatSmsToHint => 'ダイヤルする形式で入力（例: 030 23125821）。';

  @override
  String chatSmsVia(String number) {
    return '$number への SMS';
  }

  @override
  String get chatSomeone => '不明なユーザー';

  @override
  String get chatStart => '開始';

  @override
  String get chatStartFailed => '会話を開始できませんでした。';

  @override
  String get chatStateActive => '対応中';

  @override
  String get chatStateClosed => '完了';

  @override
  String get chatStateWaiting => '待機中';

  @override
  String chatSystemClosed(String name) {
    return '$name が会話を対応済みにしました。';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return '$days 日間メッセージがなかったため閉じられました。';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name がメッセージ受信を再開しました。';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name がメッセージ受信の停止を希望しました。';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name がグループ $title を作成しました。';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name がグループ名を $title に変更しました。';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name が $member を追加しました。';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name がグループを退出しました。';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name が $member を削除しました。';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name が $member を管理者にしました。';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name が $member をメンバーにしました。';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name がグループを $member に引き継ぎました。';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name が会話を再開しました。';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name が会話を引き受けました。';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name が会話を $to へ戻しました。';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name が会話を $to へ引き継ぎました。';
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
    return '担当: $name';
  }

  @override
  String chatTooLong(String max) {
    return 'メッセージが $max 文字を超えています。';
  }

  @override
  String get chatTranscriptHint => 'メールを送らない場合は空のままにしてください。';

  @override
  String get chatTranscriptTo => '会話の記録をメール送信する宛先';

  @override
  String get chatTransfer => '引き継ぐ';

  @override
  String chatTransferBack(String name) {
    return '$name に戻す（最初に応答した担当者が引き受けます）';
  }

  @override
  String get chatTransferFailed => '会話を引き継げませんでした。';

  @override
  String chatTransferTitle(String title) {
    return '$title を引き継ぐ';
  }

  @override
  String chatTypingMany(String count) {
    return '入力中: $count 人';
  }

  @override
  String chatTypingOne(String name) {
    return '$name が入力中です。';
  }

  @override
  String get chatUnmute => 'ミュート解除';

  @override
  String get chatUploadFailed => 'ファイルをアップロードできませんでした。';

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
    return '$name（自分）';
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
