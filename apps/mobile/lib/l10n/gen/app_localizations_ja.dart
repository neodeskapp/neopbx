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
  String get callMicText =>
      'NeoPBX で通話するにはマイクが必要です。電話の設定で NeoPBX のマイクをオンにしてから戻ってください。';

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
  String get signInMustEnrol =>
      '電話システムは先に第 2 要素を求めています。ウェブコンソールで設定してから、ここでサインインしてください。';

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
