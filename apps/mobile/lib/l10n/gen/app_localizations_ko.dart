// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get addAddress => '주소';

  @override
  String get addChecking => '주소 확인 중';

  @override
  String get addErrorCertificate => '이 주소의 인증서가 유효하지 않아 앱이 연결하지 않습니다.';

  @override
  String get addErrorEmpty => '먼저 주소를 입력하세요.';

  @override
  String get addErrorHttp => '앱은 https로만 연결합니다.';

  @override
  String get addErrorInvalid => '주소가 아닙니다. pbx.example.com처럼 입력하세요.';

  @override
  String get addErrorNetwork => '주소에 연결할 수 없습니다. 주소와 연결을 확인하세요.';

  @override
  String get addErrorNotNeopbx => '이 주소에서 응답하는 NeoPBX가 없습니다.';

  @override
  String get addText => '전화 시스템의 주소를 입력하세요. 관리자가 알려 줄 수 있습니다.';

  @override
  String get answer => '받기';

  @override
  String get askFirst => '먼저 묻기';

  @override
  String get audio => '오디오';

  @override
  String get backToCall => '통화로 돌아가기';

  @override
  String get barSettings => '설정';

  @override
  String barSystem(String name) {
    return '전화 시스템: $name. 전환';
  }

  @override
  String get call => '전화 걸기';

  @override
  String get callAddNow => '통화에 추가';

  @override
  String get callAddPerson => '사람 추가';

  @override
  String get callAddTitle => '통화에 사람 추가';

  @override
  String callCalledYou(String number) {
    return '$number에서 전화함';
  }

  @override
  String get callControls => '통화 조작';

  @override
  String get callFindColleague => '동료 찾기';

  @override
  String get callGood => '연결 좋음';

  @override
  String get callHangUp => '통화 종료';

  @override
  String callHeldRow(String name) {
    return '$name, 보류 중. 이 통화로 전환';
  }

  @override
  String get callHereNow => '이 통화는 이제 여기 있습니다';

  @override
  String get callHoldAnswer => '보류하고 받기';

  @override
  String callIncomingFrom(String name) {
    return '$name의 수신 전화';
  }

  @override
  String callIncomingOn(String line) {
    return '$line(으)로 수신';
  }

  @override
  String get callJoin => '합치기';

  @override
  String get callMicOpen => '전화 설정 열기';

  @override
  String get callMicText => 'NeoPBX가 전화를 걸고 받으려면 마이크가 필요합니다. 전화 설정에서 NeoPBX의 마이크를 켠 뒤 돌아오세요.';

  @override
  String get callMicTitle => '마이크 허용';

  @override
  String get callMove => '이 통화 옮기기';

  @override
  String get callMoveBack => '이 전화로 다시 옮기기';

  @override
  String get callMoveCall => '통화 옮기기';

  @override
  String get callNoise => '소음 억제';

  @override
  String callNowOn(String device) {
    return '지금 $device';
  }

  @override
  String callOnHold(String time) {
    return '보류 중 $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return '$line에서 $number';
  }

  @override
  String callReconnecting(String seconds) {
    return '다시 연결 중, $seconds초';
  }

  @override
  String get callReply => '메시지로 답장';

  @override
  String get callReplyBusy => '다른 통화 중입니다. 메시지를 남겨 주세요.';

  @override
  String get callReplyChat => '채팅으로 메시지를 보내 줄 수 있나요?';

  @override
  String get callReplyLater => '몇 분 뒤에 다시 전화할게요.';

  @override
  String get callReplyOwn => '또는 직접 작성';

  @override
  String get callReplySend => '보내고 거절';

  @override
  String callReplyTitle(String name) {
    return '$name에게 답장';
  }

  @override
  String get callResume => '재개';

  @override
  String get callSecondCall => '두 번째 전화';

  @override
  String get callSendNow => '지금 돌려주기';

  @override
  String get callSendVoicemail => '음성 사서함으로 보내기';

  @override
  String get callSwap => '전환';

  @override
  String get callTonesSent => '보낸 톤';

  @override
  String get callTransfer => '돌려주기';

  @override
  String callTransferTitle(String name) {
    return '$name 돌려주기';
  }

  @override
  String get callVideo => '영상';

  @override
  String get callWeak => '연결 약함';

  @override
  String get callWeakNote => '연결 약함: 네트워크에서 소리가 끊깁니다';

  @override
  String callWith(String name) {
    return '$name과(와) 통화';
  }

  @override
  String callYouCalled(String number) {
    return '$number에 전화함';
  }

  @override
  String get cancel => '취소';

  @override
  String get chatEmptyText => '동료와의 채팅과 외부 메시지가 여기에 표시됩니다.';

  @override
  String get chatEmptyTitle => '아직 대화가 없습니다';

  @override
  String get close => '닫기';

  @override
  String get commonBack => '뒤로';

  @override
  String get commonContinue => '계속';

  @override
  String get commonCopied => '클립보드에 복사됨';

  @override
  String get commonDone => '완료';

  @override
  String get commonNobodyMatches => '일치하는 사람이 없습니다.';

  @override
  String get commonRefresh => '새로고침';

  @override
  String get commonRetry => '다시 시도';

  @override
  String get commonToday => '오늘';

  @override
  String get commonYesterday => '어제';

  @override
  String get decline => '거절';

  @override
  String dialCallAgain(String name, String number) {
    return '$name에게 다시 전화, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name에게 전화';
  }

  @override
  String get dialErase => '마지막 글자 지우기';

  @override
  String dialExtension(String number) {
    return '내선 $number';
  }

  @override
  String dialFillsIn(String name) {
    return '전화, $name 입력';
  }

  @override
  String get dialHash => '우물 정자';

  @override
  String get dialNothingTyped => '입력한 내용 없음';

  @override
  String get dialPad => '다이얼 패드';

  @override
  String get dialPlaceholder => '이름이나 번호 입력';

  @override
  String get dialPlus => '더하기 기호 추가';

  @override
  String get dialStar => '별표';

  @override
  String get hold => '보류';

  @override
  String get keypad => '키패드';

  @override
  String get microphone => '마이크';

  @override
  String get mute => '음소거';

  @override
  String get password => '비밀번호';

  @override
  String get queuesActionFailed => '실패했습니다. 다시 시도하세요.';

  @override
  String get queuesEndBreak => '휴식 끝내기';

  @override
  String get queuesLogInAll => '모두 로그인';

  @override
  String get queuesLogOutAll => '모두 로그아웃';

  @override
  String get queuesLoggedIn => '로그인됨';

  @override
  String queuesLoggedInTo(String name) {
    return '$name에 로그인됨';
  }

  @override
  String get queuesMineFailed => '내 대기열을 불러오지 못했습니다.';

  @override
  String get queuesOnBreakSince => '휴식 시작';

  @override
  String get queuesStateAvailable => '여유';

  @override
  String get queuesStateBusy => '통화 중';

  @override
  String get queuesStateLoggedOut => '로그아웃됨';

  @override
  String get queuesStateOnBreak => '휴식 중';

  @override
  String get queuesStateRinging => '울리는 중';

  @override
  String get queuesStateWrapUp => '후처리 중';

  @override
  String get queuesTakeBreak => '휴식하기';

  @override
  String get queuesTitle => '내 대기열';

  @override
  String get recentAddContact => '연락처에 추가';

  @override
  String get recentAll => '전체';

  @override
  String get recentCallBack => '다시 걸기';

  @override
  String get recentContactsDenied => '이 번호를 저장하려면 휴대전화 설정에서 연락처 접근을 허용하세요.';

  @override
  String get recentCopyNumber => '번호 복사';

  @override
  String get recentDetailFailed => '통화 세부 정보를 불러오지 못했습니다.';

  @override
  String get recentEarpiece => '수화기';

  @override
  String get recentElsewhere => '다른 사람이 받음';

  @override
  String get recentEmptyIncoming => '수신 통화가 없습니다.';

  @override
  String get recentEmptyMissed => '부재중 통화가 없습니다.';

  @override
  String get recentEmptyOutgoing => '발신 통화가 없습니다.';

  @override
  String get recentEmptyText => '어느 기기에서든 걸고 받은 통화가 여기에 표시됩니다.';

  @override
  String get recentEmptyTitle => '아직 통화가 없습니다';

  @override
  String get recentFactCall => '통화';

  @override
  String get recentFactDevice => '기기';

  @override
  String get recentFactLength => '길이';

  @override
  String get recentFactLine => '회선';

  @override
  String get recentFactQuality => '품질';

  @override
  String get recentFactQueue => '대기열';

  @override
  String get recentFactWhen => '일시';

  @override
  String get recentHiddenNumber => '발신자 번호 숨김';

  @override
  String get recentIncoming => '수신';

  @override
  String recentKindIncoming(String number) {
    return '수신, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return '$line 수신';
  }

  @override
  String recentKindMissed(String number) {
    return '부재중, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return '발신, $number';
  }

  @override
  String get recentLoadFailed => '통화를 불러올 수 없습니다.';

  @override
  String get recentLoadMore => '더 불러오기';

  @override
  String get recentMissed => '부재중';

  @override
  String get recentNoExtension => '계정에 아직 내선 번호가 없습니다.';

  @override
  String get recentOpenDialPad => '다이얼 패드 열기';

  @override
  String get recentOutgoing => '발신';

  @override
  String get recentPause => '일시정지';

  @override
  String get recentPlay => '재생';

  @override
  String get recentPlayerFailed => '오디오를 재생할 수 없습니다.';

  @override
  String get recentPosition => '재생 위치';

  @override
  String get recentQualityFair => '보통';

  @override
  String get recentQualityGood => '좋음';

  @override
  String get recentQualityPoor => '나쁨';

  @override
  String get recentQualityReasonJitter => '불안정한 연결';

  @override
  String get recentQualityReasonLatency => '높은 지연';

  @override
  String get recentQualityReasonNoAudio => '오디오 끊김';

  @override
  String get recentQualityReasonPacketLoss => '패킷 손실';

  @override
  String get recentRecordingForbidden => '이 서버에서는 녹음을 들을 수 없습니다.';

  @override
  String get recentRecordingProcessing => '녹음을 준비하고 있습니다.';

  @override
  String get recentRecordingTitle => '녹음';

  @override
  String get recentSavedContact => '연락처에 저장됨';

  @override
  String recentSpeakerChannel(String channel) {
    return '화자 $channel';
  }

  @override
  String get recentSummaryTitle => '요약';

  @override
  String get recentTranscribe => '전사';

  @override
  String get recentTranscriptLoadFailed => '전사를 불러오지 못했습니다.';

  @override
  String get recentTranscriptNone => '전사가 없습니다.';

  @override
  String get recentTranscriptPending => '전사를 만드는 중입니다.';

  @override
  String get recentTranscriptSilent => '아무도 말하지 않았습니다.';

  @override
  String get recentTranscriptTitle => '전사';

  @override
  String get record => '녹음';

  @override
  String get recoveryCode => '복구 코드';

  @override
  String get settingsAbout => '정보';

  @override
  String get settingsAppearance => '모양';

  @override
  String get settingsClose => '설정 닫기';

  @override
  String get settingsGallery => '구성 요소 갤러리';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLicences => '라이선스';

  @override
  String get settingsRemove => '이 전화에서 제거';

  @override
  String get settingsRemoveText => '앱이 로그아웃하고 이 전화 시스템을 잊습니다. 나중에 다시 추가할 수 있습니다.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name을(를) 제거할까요?';
  }

  @override
  String get settingsSameAsPhone => '전화와 동일';

  @override
  String get settingsSignInAgain => '다시 로그인';

  @override
  String get settingsTitle => '설정';

  @override
  String settingsVersion(String version) {
    return '버전 $version';
  }

  @override
  String get signIn => '로그인';

  @override
  String get signInCode => '코드';

  @override
  String get signInCodeText => '인증 앱을 열고 이 전화 시스템에 표시되는 여섯 자리를 입력하세요.';

  @override
  String get signInCodeTitle => '코드 입력';

  @override
  String get signInErrorUnknown => '문제가 발생했습니다. 다시 시도하세요.';

  @override
  String get signInMustEnrol => '전화 시스템이 먼저 2단계 인증을 요구합니다. 웹 콘솔에서 설정한 뒤 여기서 로그인하세요.';

  @override
  String get signInOtherAddress => '다른 주소 사용';

  @override
  String signInProvider(String name) {
    return '$name(으)로 로그인';
  }

  @override
  String signInProviderFailed(String name) {
    return '$name을(를) 통한 로그인이 끝나지 않았습니다.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return '이 전화 시스템은 아직 $name을(를) 통해 앱에 로그인할 수 없습니다. 비밀번호로 로그인하거나 관리자에게 문의하세요.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return '$name에 로그인';
  }

  @override
  String get signInUseAppCode => '앱의 코드 사용';

  @override
  String get signInUseRecovery => '복구 코드 사용';

  @override
  String get signOut => '로그아웃';

  @override
  String get speaker => '스피커';

  @override
  String get statusAvailable => '대기 중';

  @override
  String get statusAvailableDetail => '모든 기기에서 전화가 울립니다';

  @override
  String get statusAway => '자리 비움';

  @override
  String get statusAwayDetail => '전화는 계속 울리고, 팀은 자리 비움으로 봅니다';

  @override
  String statusChange(String status) {
    return '내 상태: $status. 상태 변경';
  }

  @override
  String get statusDnd => '방해 금지';

  @override
  String get statusDndDetail => '전화가 음성 사서함으로 갑니다';

  @override
  String get statusTitle => '내 상태';

  @override
  String get systemsAdd => '전화 시스템 추가';

  @override
  String systemsDetail(String name, String number) {
    return '$name, 내선 $number';
  }

  @override
  String get systemsHeading => '전화 시스템';

  @override
  String get systemsSignedOut => '로그아웃됨';

  @override
  String get systemsTitle => '전화 시스템';

  @override
  String get tabsChat => '채팅';

  @override
  String get tabsRecent => '최근';

  @override
  String tabsRecentCount(String count) {
    return '최근 ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return '최근, 부재중 $count건';
  }

  @override
  String get tabsTeam => '팀';

  @override
  String get tabsVoicemail => '음성 사서함';

  @override
  String get teamAllDepartments => '모든 부서';

  @override
  String get teamChatAction => '채팅';

  @override
  String get teamDepartment => '부서';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, 내선 $number';
  }

  @override
  String get teamEmptyText => '동료와 그 상태가 여기에 표시됩니다.';

  @override
  String get teamEmptyTitle => '표시할 동료가 없습니다';

  @override
  String get teamEveryone => '모두';

  @override
  String teamExtensionLine(String number) {
    return '내선 $number';
  }

  @override
  String get teamFavourite => '즐겨찾기';

  @override
  String get teamFavouriteFailed => '즐겨찾기를 저장하지 못했습니다. 다시 시도하세요.';

  @override
  String get teamFavourites => '즐겨찾기';

  @override
  String get teamFavouritesOnly => '즐겨찾기만 보기';

  @override
  String get teamLoadFailed => '동료를 불러올 수 없습니다.';

  @override
  String get teamNobodyMatches => '일치하는 팀원이 없습니다.';

  @override
  String get teamNumbers => '번호';

  @override
  String get teamPresenceOffline => '오프라인';

  @override
  String get teamPresenceOnCall => '통화 중';

  @override
  String get teamPresenceOnHold => '보류 중';

  @override
  String get teamPresenceRinging => '울리는 중';

  @override
  String get teamQueueBreak => '휴식 중';

  @override
  String get teamQueueNoneWaiting => '대기 없음';

  @override
  String teamQueueWaiting(String count) {
    return '$count명 대기 중';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$total개 중 $active개 활성';
  }

  @override
  String get teamSearch => '팀 검색';

  @override
  String get teamStatusCustom1 => '점심';

  @override
  String get teamStatusCustom2 => '출장';

  @override
  String get teamStatusNote => '상태';

  @override
  String get themeDark => '다크';

  @override
  String get themeLight => '라이트';

  @override
  String get username => '사용자 이름';

  @override
  String get voicemailEmptyText => '나에게 온 메시지와 들을 수 있는 사서함이 여기에 표시됩니다.';

  @override
  String get voicemailEmptyTitle => '메시지가 없습니다';
}
