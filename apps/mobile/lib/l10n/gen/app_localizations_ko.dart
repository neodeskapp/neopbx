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
  String get callControls => '통화 제어';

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
  String get commonDone => '완료';

  @override
  String get commonLoading => '로딩 중...';

  @override
  String get commonNobodyMatches => '일치하는 사람이 없습니다.';

  @override
  String get commonNone => '없음';

  @override
  String get commonOff => '꺼짐';

  @override
  String get commonOn => '켜짐';

  @override
  String get commonReadOnlyPage => '이 페이지를 볼 수는 있지만 변경할 수는 없습니다.';

  @override
  String get commonRefresh => '새로고침';

  @override
  String get commonRetry => '다시 시도';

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
  String get errorNetwork => '서버에 연결할 수 없습니다. 연결을 확인하고 다시 시도하세요.';

  @override
  String get errorNoPermission => '이 작업을 할 권한이 없습니다. 관리자에게 문의하세요.';

  @override
  String get errorTryAgain => '다시 시도';

  @override
  String forwardingAllCallers(String when) {
    return '$when: 모든 발신자';
  }

  @override
  String get forwardingAllCallersShort => '모든 발신자';

  @override
  String get forwardingBoxUnknown => '볼 수 없는 음성 사서함';

  @override
  String get forwardingBusyNow => '통화 중';

  @override
  String get forwardingCallerPattern => '발신자';

  @override
  String get forwardingCallerPatternHint => '번호, 내선, anonymous, 또는 앞이나 끝에 *가 붙은 숫자. 비우면 모든 발신자입니다.';

  @override
  String forwardingCallersLine(String pattern) {
    return '발신자: $pattern';
  }

  @override
  String get forwardingChooseBox => '음성 사서함 선택';

  @override
  String get forwardingChooseExtension => '내선 선택';

  @override
  String get forwardingColDays => '요일';

  @override
  String get forwardingDaysEvery => '매일';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from~$to';
  }

  @override
  String get forwardingDaysWeekdays => '월요일~금요일';

  @override
  String get forwardingDaysWeekend => '주말';

  @override
  String get forwardingDid => '걸려 온 번호';

  @override
  String get forwardingDidHint => '이 번호로 온 전화만 해당합니다. 비우면 모든 전화입니다.';

  @override
  String forwardingDidLine(String number) {
    return '$number(으)로 온 전화';
  }

  @override
  String get forwardingDndNote => '방해 금지는 어떤 기기도 울리지 않습니다. 전화는 아래 규칙이 정한 곳으로 가거나 끝납니다.';

  @override
  String get forwardingDuration => '기간';

  @override
  String get forwardingDurationHint => '이 시간이 지나면 이전 상태로 돌아갑니다.';

  @override
  String get forwardingDurationNone => '직접 바꿀 때까지';

  @override
  String get forwardingExceptionAdd => '예외 추가';

  @override
  String get forwardingExceptionAddTitle => '예외 추가';

  @override
  String get forwardingExceptionDelete => '삭제';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return '$name 예외를 삭제할까요? 해당 전화는 다시 상태 규칙을 따릅니다.';
  }

  @override
  String get forwardingExceptionDeleteTitle => '예외 삭제';

  @override
  String get forwardingExceptionDeleted => '예외를 삭제했습니다.';

  @override
  String get forwardingExceptionDestination => '전화가 가는 곳';

  @override
  String get forwardingExceptionEdit => '편집';

  @override
  String get forwardingExceptionEditTitle => '예외 편집';

  @override
  String get forwardingExceptionName => '이름';

  @override
  String get forwardingExceptionNameHint => '다시 찾기 쉬운 이름. 예: 함부르크 사무소.';

  @override
  String get forwardingExceptionSave => '예외 저장';

  @override
  String get forwardingExceptionSaved => '예외를 저장했습니다.';

  @override
  String get forwardingExceptionUnnamed => '이름 없음';

  @override
  String get forwardingExceptionsEmpty => '예외가 없습니다. 모든 전화가 상태 규칙을 따릅니다.';

  @override
  String get forwardingExceptionsNote => '예외는 이 순서대로 상태 규칙보다 먼저 적용됩니다. 발신자, 번호, 시각이 처음으로 맞는 예외가 전화를 받습니다.';

  @override
  String get forwardingExceptionsTitle => '예외';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: 외부 발신자';
  }

  @override
  String get forwardingFrom => '시작';

  @override
  String get forwardingHoursInvalid => '두 시각을 모두 입력하거나 둘 다 비우고, 서로 다른 시각으로 하세요.';

  @override
  String get forwardingHoursNote => '요일을 고르지 않으면 매일, 시각이 없으면 하루 종일입니다. 시각은 부서의 시간대 기준입니다.';

  @override
  String get forwardingHoursTitle => '요일과 시각';

  @override
  String get forwardingIgnoreRingGroups => '링 그룹으로 온 전화에서 나를 빼기';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: 이 전화 시스템의 발신자';
  }

  @override
  String get forwardingLoadFailed => '불러오지 못했습니다.';

  @override
  String get forwardingMessage => '메시지';

  @override
  String get forwardingMessageHint => '다른 사람에게 상태 옆에 보입니다. 예: 오후 2시에 복귀.';

  @override
  String get forwardingMobileConfirm => '휴대폰에서 1을 눌러 전화 받기';

  @override
  String get forwardingMobileConfirmHint => '휴대폰에 신호음이 들리고 1을 누르면 연결됩니다. 휴대폰 음성 사서함이 받으면 받지 않은 전화로 칩니다.';

  @override
  String get forwardingMobileNumber => '휴대폰 번호';

  @override
  String get forwardingMobileNumberHint => '내 휴대폰이 거는 번호입니다. 직접 건 전화처럼 내 발신 제한에 따라 나갑니다.';

  @override
  String get forwardingMobileTitle => '내 휴대폰';

  @override
  String get forwardingMultipleCalls => '통화 중에도 다른 전화 받기';

  @override
  String get forwardingMultipleCallsHint => '끔: 통화 중에 온 새 전화는 통화 중 규칙을 따릅니다.';

  @override
  String get forwardingNameCustom1 => '첫 번째 사용자 상태 이름';

  @override
  String get forwardingNameCustom2 => '두 번째 사용자 상태 이름';

  @override
  String get forwardingNamesNote => '두 사용자 상태에 붙일 이름입니다. 비우면 전화 시스템의 이름을 씁니다.';

  @override
  String get forwardingNamesTitle => '상태 이름';

  @override
  String get forwardingNoExtension => '계정에 내선이 없어서 상태와 착신 전환도 없습니다. 관리자에게 내선을 요청하세요.';

  @override
  String get forwardingPush => '걸려 오는 전화를 앱에 알리기';

  @override
  String get forwardingQueues => '대기열';

  @override
  String get forwardingQueuesHint => '이 상태가 대기열 로그인에 하는 일입니다.';

  @override
  String get forwardingQueuesKeep => '그대로 두기';

  @override
  String get forwardingQueuesLogIn => '내 대기열에 로그인';

  @override
  String get forwardingQueuesLogOut => '내 대기열에서 로그아웃';

  @override
  String get forwardingRingDevices => '내 기기 울리기';

  @override
  String get forwardingRingDevicesHint => '끄면 모든 전화가 바로 응답 없음 규칙으로 갑니다.';

  @override
  String get forwardingRingMobile => '내 휴대폰도 동시에 울리기';

  @override
  String get forwardingRingMobileHint => '아래에 휴대폰 번호가 필요합니다.';

  @override
  String get forwardingRingSeconds => '벨 시간(초)';

  @override
  String get forwardingRingSecondsHint => '받지 않은 전화로 치기 전에 기기가 울리는 시간입니다. 0이면 내선의 벨 시간을 씁니다.';

  @override
  String get forwardingRingSecondsInvalid => '벨 시간은 0 또는 5~600초입니다.';

  @override
  String get forwardingRulesNote => '상태를 고르고 그 전화가 갈 곳을 정하세요. 이 전화 시스템의 발신자와 외부 발신자를 다른 곳으로 보낼 수 있습니다.';

  @override
  String get forwardingRulesTitle => '상태별 착신 전환';

  @override
  String get forwardingSameForAll => '모든 발신자에게 같게';

  @override
  String get forwardingSave => '착신 전환 저장';

  @override
  String get forwardingSaveFailed => '착신 전환을 저장하지 못했습니다.';

  @override
  String get forwardingSaved => '착신 전환을 저장했습니다.';

  @override
  String get forwardingSendTo => '전화를 보낼 곳';

  @override
  String get forwardingStatusCustom1 => '점심시간';

  @override
  String get forwardingStatusCustom2 => '출장';

  @override
  String get forwardingTargetBusy => '통화 중 신호음';

  @override
  String get forwardingTargetExtension => '다른 내선';

  @override
  String get forwardingTargetExternal => '외부 번호';

  @override
  String forwardingTargetIncomplete(String status) {
    return '$status 규칙 하나에 내선이나 번호가 없습니다.';
  }

  @override
  String get forwardingTargetMissing => '내선을 고르거나 번호를 입력하세요.';

  @override
  String get forwardingTargetMyMobile => '내 휴대폰';

  @override
  String get forwardingTargetNone => '보내지 않고 통화 종료';

  @override
  String get forwardingTargetVoicemail => '음성 사서함';

  @override
  String get forwardingTo => '종료';

  @override
  String forwardingUntilLine(String at, String status) {
    return '$at까지, 그 뒤 $status';
  }

  @override
  String get forwardingWhenBusy => '통화 중일 때';

  @override
  String get forwardingWhenBusyHint => '더 이상 전화를 받지 않거나 전화를 거절했을 때.';

  @override
  String get forwardingWhenNoAnswer => '아무도 받지 않을 때';

  @override
  String get forwardingWhenNoAnswerHint => '벨 시간이 지난 뒤, 또는 울리는 기기가 없으면 바로.';

  @override
  String get forwardingWhenUnregistered => '온라인인 기기가 없을 때';

  @override
  String get forwardingWhenUnregisteredHint => '전화기, 앱, 웹 전화 중 어느 것도 로그인하지 않았을 때.';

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
  String get recentEmptyText => '어느 기기에서든 걸고 받은 통화가 여기에 표시됩니다.';

  @override
  String get recentEmptyTitle => '아직 통화가 없습니다';

  @override
  String get recentOpenDialPad => '다이얼 패드 열기';

  @override
  String get record => '녹음';

  @override
  String get recoveryCode => '복구 코드';

  @override
  String get sessionsEmpty => '세션이 없습니다.';

  @override
  String get sessionsEnd => '종료';

  @override
  String get sessionsEndFailed => '세션을 종료하지 못했습니다.';

  @override
  String sessionsLastSeen(String time) {
    return '마지막 활동: $time';
  }

  @override
  String get sessionsLoadFailed => '세션을 불러오지 못했습니다.';

  @override
  String get sessionsOwnNote => '지금 계정이 로그인되어 있는 곳.';

  @override
  String get sessionsSignOutEverywhere => '모든 곳에서 로그아웃…';

  @override
  String get sessionsSignOutEverywhereConfirm => '이 세션을 포함해 계정의 모든 세션이 끝납니다. 그 후 다시 로그인합니다.';

  @override
  String sessionsStartedAt(String date) {
    return '$date에 로그인';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return '$date에 $ip에서 로그인';
  }

  @override
  String get sessionsTitle => '세션';

  @override
  String get sessionsUnknownDevice => '알 수 없는 브라우저';

  @override
  String get settingsAbout => '정보';

  @override
  String get settingsAllowNotifications => '알림 허용';

  @override
  String get settingsAppLock => '앱 잠금';

  @override
  String get settingsAppLock15m => '15분';

  @override
  String get settingsAppLock1m => '1분';

  @override
  String get settingsAppLock30m => '30분';

  @override
  String get settingsAppLock5m => '5분';

  @override
  String get settingsAppLockAfter => '잠금 대기 시간';

  @override
  String get settingsAppLockHint => '지문, 얼굴 인식 또는 휴대폰 화면 잠금으로 앱 열기를 잠그고 앱 전환기에서 내용을 숨깁니다. 수신 전화와 알림은 계속 표시됩니다.';

  @override
  String get settingsAppLockImmediately => '즉시';

  @override
  String get settingsAppLockUnavailable => '먼저 휴대폰 설정에서 지문, 얼굴 인식 또는 화면 잠금을 설정하세요.';

  @override
  String get settingsAppLockedReason => 'NeoPBX 잠금 해제';

  @override
  String get settingsAppLockedTitle => 'NeoPBX가 잠겨 있습니다';

  @override
  String get settingsAppUnlock => '잠금 해제';

  @override
  String get settingsAppearance => '모양';

  @override
  String get settingsCallWaiting => '통화 대기';

  @override
  String get settingsCallWaitingHint => '통화 중일 때 두 번째 전화가 울리도록 허용합니다.';

  @override
  String get settingsCalls => '통화';

  @override
  String get settingsClose => '설정 닫기';

  @override
  String get settingsDefaultRoute => '기본 오디오 경로';

  @override
  String get settingsDeviceOffline => '오프라인';

  @override
  String get settingsDeviceOnline => '온라인';

  @override
  String get settingsDevicesEmpty => '등록된 기기가 없습니다.';

  @override
  String get settingsDevicesHeading => '등록된 기기';

  @override
  String get settingsDevicesNoPermission => '관리자만 이 전화 시스템의 기기 목록을 볼 수 있습니다.';

  @override
  String get settingsDiagnostics => '진단 정보 저장';

  @override
  String get settingsDiagnosticsFailed => '진단 파일을 저장할 수 없습니다.';

  @override
  String get settingsDiagnosticsHint => '토큰, 전화번호, 이름 없이 파일을 작성합니다.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return '진단 정보를 $path에 저장했습니다.';
  }

  @override
  String get settingsForwarding => '착신 전환';

  @override
  String get settingsForwardingTitle => '상태 및 착신 전환';

  @override
  String get settingsGallery => '구성 요소 갤러리';

  @override
  String get settingsInputLevel => '입력 레벨';

  @override
  String get settingsLanguage => '언어';

  @override
  String get settingsLicences => '라이선스';

  @override
  String get settingsLicencesNotices => '서드파티 고지';

  @override
  String get settingsLicencesPackages => '패키지';

  @override
  String get settingsMoveDown => '아래로 이동';

  @override
  String get settingsMoveUp => '위로 이동';

  @override
  String get settingsNoiseDefault => '기본으로 소음 억제 사용';

  @override
  String get settingsNotifications => '알림';

  @override
  String get settingsNotifyCalls => '수신 전화';

  @override
  String get settingsNotifyCallsHint => '전화를 놓치지 않도록 항상 켜져 있습니다.';

  @override
  String get settingsNotifyMessages => '메시지';

  @override
  String get settingsNotifyMissed => '부재중 전화';

  @override
  String get settingsNotifyPermissionOff => '휴대폰 설정에서 알림이 꺼져 있습니다.';

  @override
  String get settingsNotifyVoicemail => '음성 사서함';

  @override
  String get settingsOpenPhoneSettings => '휴대폰 설정 열기';

  @override
  String get settingsPermissionDefault => '아직 묻지 않음';

  @override
  String get settingsPermissionDenied => '차단됨';

  @override
  String get settingsPermissionGranted => '허용됨';

  @override
  String get settingsPhoneCallList => '휴대폰 기본 통화 기록에 통화 표시';

  @override
  String get settingsPhoneSystemActive => '다이얼 패드 발신 시스템';

  @override
  String get settingsPhoneSystemName => '이 기기에서의 이름';

  @override
  String get settingsPhoneSystemRename => '이름 바꾸기';

  @override
  String get settingsPhoneSystemRenameTitle => '전화 시스템 이름 바꾸기';

  @override
  String get settingsPlayTone => '벨소리 재생';

  @override
  String get settingsRemove => '이 전화에서 제거';

  @override
  String get settingsRemoveText => '앱이 로그아웃하고 이 전화 시스템을 잊습니다. 나중에 다시 추가할 수 있습니다.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name을(를) 제거할까요?';
  }

  @override
  String get settingsRingTone => '벨소리';

  @override
  String get settingsRingToneSystem => '휴대폰 기본값';

  @override
  String get settingsRouteBluetooth => '블루투스 또는 헤드셋';

  @override
  String get settingsRouteEarpiece => '수화기';

  @override
  String get settingsRouteSpeaker => '스피커';

  @override
  String get settingsRunSetup => '초기 설정 다시 실행';

  @override
  String get settingsSameAsPhone => '전화와 동일';

  @override
  String get settingsSecurity => '보안';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: 서버 $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: 버전 확인 불가';
  }

  @override
  String get settingsSessionsAndDevices => '세션 및 기기';

  @override
  String get settingsSessionsThisPhone => '이 휴대폰';

  @override
  String get settingsSignInAgain => '다시 로그인';

  @override
  String get settingsSignOutPhone => '이 기기에서 로그아웃';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return '다시 로그인할 때까지 이 휴대폰에서 $name의 전화를 받을 수 없습니다.';
  }

  @override
  String get settingsStopTest => '중지';

  @override
  String get settingsTestMic => '마이크 테스트';

  @override
  String get settingsTestSpeaker => '테스트 음 재생';

  @override
  String get settingsTextSize => '텍스트 크기';

  @override
  String get settingsTextSizeHint => '휴대폰의 텍스트 크기 설정을 따릅니다.';

  @override
  String get settingsTitle => '설정';

  @override
  String get settingsToneBright => '밝게';

  @override
  String get settingsToneChord => '화음';

  @override
  String get settingsToneClassic => '클래식';

  @override
  String get settingsToneSoft => '부드럽게';

  @override
  String settingsVersion(String version) {
    return '버전 $version';
  }

  @override
  String get settingsVibration => '진동';

  @override
  String get setupAudioText => '무언가 말해 보세요. 마이크에 소리가 들어오면 막대가 움직입니다.';

  @override
  String get setupAudioTitle => '오디오 테스트';

  @override
  String get setupMicAllow => '마이크 허용';

  @override
  String get setupMicAllowed => '마이크가 허용되었습니다.';

  @override
  String get setupMicText => 'NeoPBX는 전화를 걸고 받기 위해 마이크가 필요합니다. 오디오는 통화 중에만 전송됩니다.';

  @override
  String get setupNotificationsAllowed => '알림이 허용되었습니다.';

  @override
  String get setupNotificationsText => 'NeoPBX는 수신 전화, 메시지 및 음성 사서함을 알리기 위해 알림을 사용합니다.';

  @override
  String get setupPlayTestSound => '테스트 소리 재생';

  @override
  String get setupSkip => '건너뛰기';

  @override
  String get setupStart => '시작';

  @override
  String setupStep(String current, String total) {
    return '$total단계 중 $current단계';
  }

  @override
  String get setupSystemText => '다이얼 패드 통화는 이 전화 시스템을 통해 발신됩니다. 나중에 설정에서 다른 시스템을 추가할 수 있습니다.';

  @override
  String get setupSystemTitle => '전화 시스템 선택';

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
  String get statusClear => '상태 지우기';

  @override
  String get statusCustomTime => '시간 선택';

  @override
  String get statusDnd => '방해 금지';

  @override
  String get statusDndDetail => '전화가 음성 사서함으로 갑니다';

  @override
  String get statusDuration1h => '1시간';

  @override
  String get statusDuration2h => '2시간';

  @override
  String get statusDuration30m => '30분';

  @override
  String get statusDuration4h => '4시간';

  @override
  String get statusDuration8h => '8시간';

  @override
  String get statusNoRingDetail => '기기에서 전화가 울리지 않습니다';

  @override
  String get statusRevertTo => '이후 돌아갈 상태';

  @override
  String get statusSave => '저장';

  @override
  String get statusTitle => '내 상태';

  @override
  String statusUntilShort(String time) {
    return '$time까지';
  }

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
  String get tabsTeam => '팀';

  @override
  String get tabsVoicemail => '음성 사서함';

  @override
  String get teamEmptyText => '동료와 그 상태가 여기에 표시됩니다.';

  @override
  String get teamEmptyTitle => '표시할 동료가 없습니다';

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
