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
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => '파일 첨부';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => '이 기기에서 카메라를 사용할 수 없습니다.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => '파일 선택';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => '사진 선택';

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
  String get chatConversations => '대화';

  @override
  String get chatCopied => '클립보드에 복사됨';

  @override
  String get chatCopy => '복사';

  @override
  String get chatDayToday => '오늘';

  @override
  String get chatDayYesterday => '어제';

  @override
  String get chatDelete => '삭제';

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
  String get chatDeliveryDelivered => '전달됨';

  @override
  String get chatDeliveryFailed => '전달 안 됨';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => '보냄';

  @override
  String get chatDepartment => '부서';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return '임시 보관: $text';
  }

  @override
  String get chatEdit => '편집';

  @override
  String get chatEdited => '수정됨';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => '동료와의 채팅과 외부 메시지가 여기에 표시됩니다.';

  @override
  String get chatEmptyTitle => '아직 대화가 없습니다';

  @override
  String get chatExtension => '내선';

  @override
  String get chatFileOpenFailed => '파일을 열 수 없습니다.';

  @override
  String chatFileTooLarge(String max) {
    return '파일 크기가 $max보다 큽니다.';
  }

  @override
  String get chatFileTypeNotAllowed => '허용되지 않는 파일 형식입니다.';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return '메시지당 파일은 최대 $max개까지 보낼 수 있습니다.';
  }

  @override
  String get chatForbidden => '이 작업에 대한 권한이 없습니다.';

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
  String get chatLinkOpenFailed => '링크를 열 수 없습니다.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => '이전 메시지 불러오기';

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
  String get chatMembers => '멤버';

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
  String get chatMessageDeleted => '이 메시지는 삭제되었습니다.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => '메시지';

  @override
  String get chatMute => '알림 끄기';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => '새 대화';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => '새 메시지';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => '새 대화';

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
  String get chatNotificationChannel => '채팅 메시지';

  @override
  String get chatNotificationReply => '답장';

  @override
  String get chatNotificationReplyHint => '답장 입력';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => '오프라인';

  @override
  String get chatOfflineQueued => '연결 대기 중';

  @override
  String get chatOnline => '온라인';

  @override
  String get chatOpen => '열기';

  @override
  String get chatOpenFile => '파일 열기';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return '$name 상세 정보';
  }

  @override
  String get chatPick => '목록에서 대화를 선택하세요.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => '빠른 답장';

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
  String get chatReopen => '다시 열기';

  @override
  String get chatReply => '답장';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => '다시 시도';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => '파일 저장';

  @override
  String get chatSearchConversations => '대화 검색';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => '읽음';

  @override
  String get chatSend => '보내기';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => '전체';

  @override
  String get chatShowClosed => '완료됨';

  @override
  String get chatShowExternal => '고객';

  @override
  String get chatShowLabel => '표시';

  @override
  String get chatShowMine => '내 대화';

  @override
  String get chatShowTeam => '팀';

  @override
  String get chatShowWaiting => '대기 중';

  @override
  String get chatSignedOut => '메시지를 읽고 보내려면 다시 로그인하세요.';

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
  String get chatStart => '시작';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => '처리 중';

  @override
  String get chatStateClosed => '완료됨';

  @override
  String get chatStateWaiting => '대기 중';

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
  String get chatTake => '맡기';

  @override
  String get chatTakePhoto => '사진 촬영';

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
  String get chatUnmute => '알림 켜기';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return '업로드 중, $percent%';
  }

  @override
  String get chatWriteMessage => '메시지 입력';

  @override
  String get chatYou => '나';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => '닫기';

  @override
  String get commonBack => '뒤로';

  @override
  String get commonContinue => '계속';

  @override
  String get commonDone => '완료';

  @override
  String get commonNobodyMatches => '일치하는 사람이 없습니다.';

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
