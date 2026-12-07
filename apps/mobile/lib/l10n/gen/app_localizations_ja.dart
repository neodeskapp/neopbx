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
  String get chatEmptyText => '同僚とのチャットや外部からのメッセージがここに表示されます。';

  @override
  String get chatEmptyTitle => 'まだ会話はありません';

  @override
  String get close => '閉じる';

  @override
  String get commonBack => '戻る';

  @override
  String get commonContinue => '続行';

  @override
  String get commonDone => '完了';

  @override
  String get commonLoading => '読み込み中...';

  @override
  String get commonNobodyMatches => '一致する人はいません。';

  @override
  String get commonNone => 'なし';

  @override
  String get commonOff => 'オフ';

  @override
  String get commonOn => 'オン';

  @override
  String get commonReadOnlyPage => 'このページは表示できますが、変更はできません。';

  @override
  String get commonRefresh => '更新';

  @override
  String get commonRetry => '再試行';

  @override
  String get dayFriday => 'Friday';

  @override
  String get dayMonday => 'Monday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get daySunday => 'Sunday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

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
  String get errorNetwork => 'サーバーに接続できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get errorNoPermission => 'この操作を行う権限がありません。管理者に依頼してください。';

  @override
  String get errorTryAgain => '再試行';

  @override
  String forwardingAllCallers(String when) {
    return '$when: すべての発信者';
  }

  @override
  String get forwardingAllCallersShort => 'すべての発信者';

  @override
  String get forwardingBoxUnknown => '表示できないボイスメールボックス';

  @override
  String get forwardingBusyNow => '通話中';

  @override
  String get forwardingCallerPattern => '発信者';

  @override
  String get forwardingCallerPatternHint => '番号、内線、anonymous、または先頭か末尾に * を付けた数字。空にするとすべての発信者が対象です。';

  @override
  String forwardingCallersLine(String pattern) {
    return '発信者: $pattern';
  }

  @override
  String get forwardingChooseBox => 'ボイスメールボックスを選択';

  @override
  String get forwardingChooseExtension => '内線を選ぶ';

  @override
  String get forwardingColDays => '曜日';

  @override
  String get forwardingDaysEvery => '毎日';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days、$from から $to';
  }

  @override
  String get forwardingDaysWeekdays => '月曜から金曜';

  @override
  String get forwardingDaysWeekend => '週末';

  @override
  String get forwardingDid => '着信番号';

  @override
  String get forwardingDidHint => 'この番号への着信だけが対象です。空にするとすべての着信が対象です。';

  @override
  String forwardingDidLine(String number) {
    return '$number への着信';
  }

  @override
  String get forwardingDndNote => '応答不可ではどの端末も鳴りません。着信は下のルールの転送先に送られるか、終了します。';

  @override
  String get forwardingDuration => '期間';

  @override
  String get forwardingDurationHint => 'この時間が過ぎると、前のステータスに戻ります。';

  @override
  String get forwardingDurationNone => '自分で変えるまで';

  @override
  String get forwardingExceptionAdd => '例外を追加';

  @override
  String get forwardingExceptionAddTitle => '例外を追加';

  @override
  String get forwardingExceptionDelete => '削除';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return '例外 $name を削除しますか？その着信は再びステータスのルールに従います。';
  }

  @override
  String get forwardingExceptionDeleteTitle => '例外を削除';

  @override
  String get forwardingExceptionDeleted => '例外を削除しました。';

  @override
  String get forwardingExceptionDestination => '着信の転送先';

  @override
  String get forwardingExceptionEdit => '編集';

  @override
  String get forwardingExceptionEditTitle => '例外を編集';

  @override
  String get forwardingExceptionName => '名前';

  @override
  String get forwardingExceptionNameHint => 'あとで見つけやすい名前。例: ハンブルク事務所。';

  @override
  String get forwardingExceptionSave => '例外を保存';

  @override
  String get forwardingExceptionSaved => '例外を保存しました。';

  @override
  String get forwardingExceptionUnnamed => '名前なし';

  @override
  String get forwardingExceptionsEmpty => '例外はありません。すべての着信がステータスのルールに従います。';

  @override
  String get forwardingExceptionsNote => '例外はこの順でステータスのルールより先に適用されます。発信者、番号、時刻が最初に一致した例外が着信を受け取ります。';

  @override
  String get forwardingExceptionsTitle => '例外';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: 外部からの発信者';
  }

  @override
  String get forwardingFrom => '開始';

  @override
  String get forwardingHoursInvalid => '時刻は両方入力するかどちらも空にし、異なる時刻にしてください。';

  @override
  String get forwardingHoursNote => '曜日を選ばなければ毎日、時刻がなければ終日が対象です。時刻は部署のタイムゾーンです。';

  @override
  String get forwardingHoursTitle => '曜日と時刻';

  @override
  String get forwardingIgnoreRingGroups => 'リンググループへの着信で自分を鳴らさない';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: この電話システムの発信者';
  }

  @override
  String get forwardingLoadFailed => '読み込めませんでした。';

  @override
  String get forwardingMessage => 'メッセージ';

  @override
  String get forwardingMessageHint => 'ほかの人にはステータスの横に表示されます。例: 14 時に戻ります。';

  @override
  String get forwardingMobileConfirm => '携帯電話で 1 を押して着信を受ける';

  @override
  String get forwardingMobileConfirmHint => '携帯電話に音が流れ、1 を押すと通話になります。携帯電話の留守番電話が応答した場合は不在着信として扱います。';

  @override
  String get forwardingMobileNumber => '携帯電話番号';

  @override
  String get forwardingMobileNumberHint => '自分の携帯電話が呼び出す番号です。通話は自分の発信と同じく、発信制限に従って外へ出ます。';

  @override
  String get forwardingMobileTitle => '自分の携帯電話';

  @override
  String get forwardingMultipleCalls => '通話中もほかの着信を受ける';

  @override
  String get forwardingMultipleCallsHint => 'オフ: 通話中の新しい着信は話中のルールに従います。';

  @override
  String get forwardingNameCustom1 => '1 つ目の独自ステータスの名前';

  @override
  String get forwardingNameCustom2 => '2 つ目の独自ステータスの名前';

  @override
  String get forwardingNamesNote => '2 つの独自ステータスに付ける名前です。空にすると電話システムの名前を使います。';

  @override
  String get forwardingNamesTitle => 'ステータスの名前';

  @override
  String get forwardingNoExtension => 'あなたのアカウントには内線がないため、ステータスも転送もありません。管理者に内線を頼んでください。';

  @override
  String get forwardingPush => '着信をアプリに通知する';

  @override
  String get forwardingQueues => 'キュー';

  @override
  String get forwardingQueuesHint => 'このステータスでキューへのログインをどうするか。';

  @override
  String get forwardingQueuesKeep => 'そのままにする';

  @override
  String get forwardingQueuesLogIn => '自分のキューにログイン';

  @override
  String get forwardingQueuesLogOut => '自分のキューからログアウト';

  @override
  String get forwardingRingDevices => '自分の端末を鳴らす';

  @override
  String get forwardingRingDevicesHint => 'オフにすると、着信はすぐに応答なしのルールに送られます。';

  @override
  String get forwardingRingMobile => '携帯電話も同時に鳴らす';

  @override
  String get forwardingRingMobileHint => '下に携帯電話番号が必要です。';

  @override
  String get forwardingRingSeconds => '呼び出し時間 (秒)';

  @override
  String get forwardingRingSecondsHint => '応答なしと見なすまでに端末を鳴らす時間です。0 なら内線の呼び出し時間を使います。';

  @override
  String get forwardingRingSecondsInvalid => '呼び出し時間は 0 か 5 から 600 秒です。';

  @override
  String get forwardingRulesNote => 'ステータスを選び、その着信の転送先を決めます。この電話システムの発信者と外部の発信者で別の転送先にできます。';

  @override
  String get forwardingRulesTitle => 'ステータスごとの転送';

  @override
  String get forwardingSameForAll => 'すべての発信者で同じ';

  @override
  String get forwardingSave => '転送を保存';

  @override
  String get forwardingSaveFailed => '転送を保存できませんでした。';

  @override
  String get forwardingSaved => '転送を保存しました。';

  @override
  String get forwardingSendTo => '着信の転送先';

  @override
  String get forwardingStatusCustom1 => '昼休み';

  @override
  String get forwardingStatusCustom2 => '出張';

  @override
  String get forwardingTargetBusy => '話中音';

  @override
  String get forwardingTargetExtension => '別の内線';

  @override
  String get forwardingTargetExternal => '外線番号';

  @override
  String forwardingTargetIncomplete(String status) {
    return '$status のルールに内線か番号がありません。';
  }

  @override
  String get forwardingTargetMissing => '内線を選ぶか、番号を入力してください。';

  @override
  String get forwardingTargetMyMobile => '自分の携帯電話';

  @override
  String get forwardingTargetNone => '転送しない、通話を終える';

  @override
  String get forwardingTargetVoicemail => 'ボイスメール';

  @override
  String get forwardingTo => '終了';

  @override
  String forwardingUntilLine(String at, String status) {
    return '$at まで、その後は $status';
  }

  @override
  String get forwardingWhenBusy => '話中のとき';

  @override
  String get forwardingWhenBusyHint => 'ほかの着信を受けないとき、または着信を拒否したとき。';

  @override
  String get forwardingWhenNoAnswer => '誰も応答しないとき';

  @override
  String get forwardingWhenNoAnswerHint => '呼び出し時間の後、またはどの端末も鳴らないときはすぐに。';

  @override
  String get forwardingWhenUnregistered => 'オンラインの端末がないとき';

  @override
  String get forwardingWhenUnregisteredHint => '電話、アプリ、Web 電話のどれもサインインしていないとき。';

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
  String get sessionsEmpty => 'セッションはありません。';

  @override
  String get sessionsEnd => '終了';

  @override
  String get sessionsEndFailed => 'セッションを終了できませんでした。';

  @override
  String sessionsLastSeen(String time) {
    return '最終アクティブ: $time';
  }

  @override
  String get sessionsLoadFailed => 'セッションを読み込めませんでした。';

  @override
  String get sessionsOwnNote => '今このアカウントがサインインしている場所。';

  @override
  String get sessionsSignOutEverywhere => 'すべての場所からサインアウト…';

  @override
  String get sessionsSignOutEverywhereConfirm => 'このセッションも含め、アカウントのすべてのセッションが終了します。その後もう一度サインインします。';

  @override
  String sessionsStartedAt(String date) {
    return '$date にサインイン';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return '$date に $ip からサインイン';
  }

  @override
  String get sessionsTitle => 'セッション';

  @override
  String get sessionsUnknownDevice => '不明なブラウザー';

  @override
  String get settingsAbout => 'このアプリについて';

  @override
  String get settingsAllowNotifications => '通知を許可';

  @override
  String get settingsAppLock => 'アプリロック';

  @override
  String get settingsAppLock15m => '15分';

  @override
  String get settingsAppLock1m => '1分';

  @override
  String get settingsAppLock30m => '30分';

  @override
  String get settingsAppLock5m => '5分';

  @override
  String get settingsAppLockAfter => 'ロックまでの時間';

  @override
  String get settingsAppLockHint => '指紋認証、顔認証、または端末の画面ロックでアプリの起動をロックし、アプリスイッチャーで内容を隠します。着信と通知は引き続き表示されます。';

  @override
  String get settingsAppLockImmediately => 'すぐに';

  @override
  String get settingsAppLockUnavailable => 'まず端末の設定で指紋認証、顔認証、または画面ロックを設定してください。';

  @override
  String get settingsAppLockedReason => 'NeoPBXのロックを解除';

  @override
  String get settingsAppLockedTitle => 'NeoPBXはロックされています';

  @override
  String get settingsAppUnlock => 'ロック解除';

  @override
  String get settingsAppearance => '外観';

  @override
  String get settingsCallWaiting => 'キャッチホン';

  @override
  String get settingsCallWaitingHint => '通話中に別の着信を鳴らすことを許可します。';

  @override
  String get settingsCalls => '通話';

  @override
  String get settingsClose => '設定を閉じる';

  @override
  String get settingsDefaultRoute => 'デフォルトの音声出力';

  @override
  String get settingsDeviceOffline => 'オフライン';

  @override
  String get settingsDeviceOnline => 'オンライン';

  @override
  String get settingsDevicesEmpty => '登録された端末はありません。';

  @override
  String get settingsDevicesHeading => '登録済みの端末';

  @override
  String get settingsDevicesNoPermission => 'この電話システムの端末一覧は管理者のみ表示できます。';

  @override
  String get settingsDiagnostics => '診断情報を保存';

  @override
  String get settingsDiagnosticsFailed => '診断ファイルを保存できませんでした。';

  @override
  String get settingsDiagnosticsHint => 'トークン、電話番号、名前を含まないファイルを作成します。';

  @override
  String settingsDiagnosticsSaved(String path) {
    return '診断情報を $path に保存しました。';
  }

  @override
  String get settingsForwarding => '着信転送';

  @override
  String get settingsForwardingTitle => 'ステータスと転送';

  @override
  String get settingsGallery => 'コンポーネントギャラリー';

  @override
  String get settingsInputLevel => '入力レベル';

  @override
  String get settingsLanguage => '言語';

  @override
  String get settingsLicences => 'ライセンス';

  @override
  String get settingsLicencesNotices => 'サードパーティの通知';

  @override
  String get settingsLicencesPackages => 'パッケージ';

  @override
  String get settingsMoveDown => '下へ移動';

  @override
  String get settingsMoveUp => '上へ移動';

  @override
  String get settingsNoiseDefault => 'ノイズ抑制をデフォルトで有効にする';

  @override
  String get settingsNotifications => '通知';

  @override
  String get settingsNotifyCalls => '着信';

  @override
  String get settingsNotifyCallsHint => '着信を逃さないよう常にオンです。';

  @override
  String get settingsNotifyMessages => 'メッセージ';

  @override
  String get settingsNotifyMissed => '不在着信';

  @override
  String get settingsNotifyPermissionOff => '端末の設定で通知がオフになっています。';

  @override
  String get settingsNotifyVoicemail => '留守番電話';

  @override
  String get settingsOpenPhoneSettings => '端末の設定を開く';

  @override
  String get settingsPermissionDefault => 'まだ確認していません';

  @override
  String get settingsPermissionDenied => 'ブロック';

  @override
  String get settingsPermissionGranted => '許可';

  @override
  String get settingsPhoneCallList => '端末の通話履歴に通話を表示する';

  @override
  String get settingsPhoneSystemActive => 'ダイヤルパッドの発信元';

  @override
  String get settingsPhoneSystemName => 'この端末での名前';

  @override
  String get settingsPhoneSystemRename => '名前を変更';

  @override
  String get settingsPhoneSystemRenameTitle => '電話システムの名前を変更';

  @override
  String get settingsPlayTone => '着信音を再生';

  @override
  String get settingsRemove => 'この電話から削除';

  @override
  String get settingsRemoveText => 'アプリはサインアウトし、この電話システムを削除します。後でもう一度追加できます。';

  @override
  String settingsRemoveTitle(String name) {
    return '$name を削除しますか?';
  }

  @override
  String get settingsRingTone => '着信音';

  @override
  String get settingsRingToneSystem => '端末のデフォルト';

  @override
  String get settingsRouteBluetooth => 'Bluetoothまたはヘッドセット';

  @override
  String get settingsRouteEarpiece => '受話口';

  @override
  String get settingsRouteSpeaker => 'スピーカー';

  @override
  String get settingsRunSetup => '初期設定をもう一度行う';

  @override
  String get settingsSameAsPhone => '電話の設定に合わせる';

  @override
  String get settingsSecurity => 'セキュリティ';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: サーバー $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: バージョン不明';
  }

  @override
  String get settingsSessionsAndDevices => 'セッションと端末';

  @override
  String get settingsSessionsThisPhone => 'この端末';

  @override
  String get settingsSignInAgain => 'もう一度サインイン';

  @override
  String get settingsSignOutPhone => 'この端末からサインアウト';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return '再度サインインするまで、この端末で $name からの着信を受けられなくなります。';
  }

  @override
  String get settingsStopTest => '停止';

  @override
  String get settingsTestMic => 'マイクをテスト';

  @override
  String get settingsTestSpeaker => 'テスト音を再生';

  @override
  String get settingsTextSize => '文字サイズ';

  @override
  String get settingsTextSizeHint => '端末の文字サイズ設定に従います。';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsToneBright => '明るい';

  @override
  String get settingsToneChord => '和音';

  @override
  String get settingsToneClassic => 'クラシック';

  @override
  String get settingsToneSoft => 'やわらか';

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get settingsVibration => 'バイブレーション';

  @override
  String get setupAudioText => '何か話してください。マイクが声を拾うとバーが動きます。';

  @override
  String get setupAudioTitle => '音声をテスト';

  @override
  String get setupMicAllow => 'マイクを許可';

  @override
  String get setupMicAllowed => 'マイクが許可されました。';

  @override
  String get setupMicText => 'NeoPBXは通話の発信と着信にマイクを使用します。音声は通話中のみ送信されます。';

  @override
  String get setupNotificationsAllowed => '通知が許可されました。';

  @override
  String get setupNotificationsText => 'NeoPBXは着信、メッセージ、留守番電話をお知らせするために通知を使用します。';

  @override
  String get setupPlayTestSound => 'テスト音を再生';

  @override
  String get setupSkip => 'スキップ';

  @override
  String get setupStart => '始める';

  @override
  String setupStep(String current, String total) {
    return 'ステップ $current/$total';
  }

  @override
  String get setupSystemText => 'ダイヤルパッドからの発信はこの電話システムを通ります。他のシステムは後で設定から追加できます。';

  @override
  String get setupSystemTitle => '電話システムを選択';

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
  String get statusClear => 'ステータスをクリア';

  @override
  String get statusCustomTime => '時刻を選択';

  @override
  String get statusDnd => '応答不可';

  @override
  String get statusDndDetail => '着信はボイスメールに転送されます';

  @override
  String get statusDuration1h => '1時間';

  @override
  String get statusDuration2h => '2時間';

  @override
  String get statusDuration30m => '30分';

  @override
  String get statusDuration4h => '4時間';

  @override
  String get statusDuration8h => '8時間';

  @override
  String get statusNoRingDetail => 'お使いの端末では着信音が鳴りません';

  @override
  String get statusRevertTo => '終了後に戻すステータス';

  @override
  String get statusSave => '保存';

  @override
  String get statusTitle => 'あなたのステータス';

  @override
  String statusUntilShort(String time) {
    return '$timeまで';
  }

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
