// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get addAddress => 'Địa chỉ';

  @override
  String get addChecking => 'Đang kiểm tra địa chỉ';

  @override
  String get addErrorCertificate => 'Chứng chỉ của địa chỉ này không hợp lệ nên ứng dụng không kết nối.';

  @override
  String get addErrorEmpty => 'Hãy nhập địa chỉ trước.';

  @override
  String get addErrorHttp => 'Ứng dụng chỉ kết nối qua https.';

  @override
  String get addErrorInvalid => 'Đây không phải địa chỉ. Hãy nhập như pbx.example.com.';

  @override
  String get addErrorNetwork => 'Không thể truy cập địa chỉ. Hãy kiểm tra địa chỉ và kết nối.';

  @override
  String get addErrorNotNeopbx => 'Không có NeoPBX nào trả lời tại địa chỉ này.';

  @override
  String get addText => 'Nhập địa chỉ hệ thống điện thoại của bạn. Quản trị viên có thể cho bạn biết.';

  @override
  String get answer => 'Nghe máy';

  @override
  String get askFirst => 'Hỏi trước';

  @override
  String get audio => 'Âm thanh';

  @override
  String get backToCall => 'Quay lại cuộc gọi';

  @override
  String get barSettings => 'Cài đặt';

  @override
  String barSystem(String name) {
    return 'Hệ thống điện thoại: $name. Chuyển';
  }

  @override
  String get call => 'Gọi';

  @override
  String get callAddNow => 'Thêm vào cuộc gọi';

  @override
  String get callAddPerson => 'Thêm người';

  @override
  String get callAddTitle => 'Thêm người vào cuộc gọi';

  @override
  String callCalledYou(String number) {
    return 'Đã gọi cho bạn từ $number';
  }

  @override
  String get callControls => 'Điều khiển cuộc gọi';

  @override
  String get callFindColleague => 'Tìm đồng nghiệp';

  @override
  String get callGood => 'Kết nối tốt';

  @override
  String get callHangUp => 'Gác máy';

  @override
  String callHeldRow(String name) {
    return '$name, đang giữ. Chuyển sang cuộc gọi này';
  }

  @override
  String get callHereNow => 'Cuộc gọi này hiện ở đây';

  @override
  String get callHoldAnswer => 'Giữ và trả lời';

  @override
  String callIncomingFrom(String name) {
    return 'Cuộc gọi đến từ $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Gọi đến trên $line';
  }

  @override
  String get callJoin => 'Gộp';

  @override
  String get callMicOpen => 'Mở cài đặt điện thoại';

  @override
  String get callMicText =>
      'NeoPBX cần micrô để gọi và nhận cuộc gọi. Hãy bật Micrô cho NeoPBX trong cài đặt của điện thoại rồi quay lại.';

  @override
  String get callMicTitle => 'Cho phép micrô';

  @override
  String get callMove => 'Chuyển cuộc gọi này';

  @override
  String get callMoveBack => 'Chuyển lại về điện thoại này';

  @override
  String get callMoveCall => 'Chuyển cuộc gọi';

  @override
  String get callNoise => 'Khử tiếng ồn';

  @override
  String callNowOn(String device) {
    return 'Hiện trên $device';
  }

  @override
  String callOnHold(String time) {
    return 'Đang giữ $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Trên $line từ $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Đang kết nối lại, $seconds giây';
  }

  @override
  String get callReply => 'Trả lời bằng tin nhắn';

  @override
  String get callReplyBusy => 'Tôi đang có cuộc gọi khác. Vui lòng để lại lời nhắn.';

  @override
  String get callReplyChat => 'Bạn có thể gửi tin nhắn trò chuyện cho tôi không?';

  @override
  String get callReplyLater => 'Tôi sẽ gọi lại cho bạn sau vài phút.';

  @override
  String get callReplyOwn => 'Hoặc tự viết';

  @override
  String get callReplySend => 'Gửi và từ chối';

  @override
  String callReplyTitle(String name) {
    return 'Trả lời $name';
  }

  @override
  String get callResume => 'Tiếp tục';

  @override
  String get callSecondCall => 'Cuộc gọi thứ hai';

  @override
  String get callSendNow => 'Chuyển ngay';

  @override
  String get callSendVoicemail => 'Chuyển vào hộp thư thoại';

  @override
  String get callSwap => 'Hoán đổi';

  @override
  String get callTonesSent => 'Âm đã gửi';

  @override
  String get callTransfer => 'Chuyển tiếp';

  @override
  String callTransferTitle(String name) {
    return 'Chuyển tiếp $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Kết nối yếu';

  @override
  String get callWeakNote => 'Kết nối yếu: mạng của bạn đang mất âm thanh';

  @override
  String callWith(String name) {
    return 'Cuộc gọi với $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Bạn đã gọi $number';
  }

  @override
  String get cancel => 'Hủy bỏ';

  @override
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'Đính kèm tệp';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'Thiết bị này không có máy ảnh.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'Chọn tệp';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'Chọn ảnh';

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
  String get chatConversations => 'Cuộc trò chuyện';

  @override
  String get chatCopied => 'Đã sao chép vào bảng nhớ tạm';

  @override
  String get chatCopy => 'Sao chép';

  @override
  String get chatDayToday => 'Hôm nay';

  @override
  String get chatDayYesterday => 'Hôm qua';

  @override
  String get chatDelete => 'Xóa';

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
  String get chatDeliveryDelivered => 'Đã giao';

  @override
  String get chatDeliveryFailed => 'Chưa giao';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'Đã gửi';

  @override
  String get chatDepartment => 'Phòng ban';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'Bản nháp: $text';
  }

  @override
  String get chatEdit => 'Sửa';

  @override
  String get chatEdited => 'đã sửa';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => 'Trò chuyện với đồng nghiệp và tin nhắn từ bên ngoài sẽ hiện ở đây.';

  @override
  String get chatEmptyTitle => 'Chưa có cuộc trò chuyện';

  @override
  String get chatExtension => 'Số máy lẻ';

  @override
  String get chatFileOpenFailed => 'Không thể mở tệp.';

  @override
  String chatFileTooLarge(String max) {
    return 'Tệp lớn hơn $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Không cho phép loại tệp này.';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Tối đa $max tệp cho mỗi tin nhắn.';
  }

  @override
  String get chatForbidden => 'Bạn không có quyền thực hiện việc này.';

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
  String get chatLinkOpenFailed => 'Không thể mở liên kết.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'Tải tin nhắn cũ hơn';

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
  String get chatMembers => 'Thành viên';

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
  String get chatMessageDeleted => 'Tin nhắn này đã bị xóa.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'Tin nhắn';

  @override
  String get chatMute => 'Tắt tiếng';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'Cuộc trò chuyện mới';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'Tin nhắn mới';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Cuộc trò chuyện mới';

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
  String get chatNotificationChannel => 'Tin nhắn trò chuyện';

  @override
  String get chatNotificationReply => 'Trả lời';

  @override
  String get chatNotificationReplyHint => 'Viết câu trả lời';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => 'Ngoại tuyến';

  @override
  String get chatOfflineQueued => 'Đang chờ kết nối';

  @override
  String get chatOnline => 'Trực tuyến';

  @override
  String get chatOpen => 'Mở';

  @override
  String get chatOpenFile => 'Mở tệp';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return 'Chi tiết về $name';
  }

  @override
  String get chatPick => 'Chọn một cuộc trò chuyện trong danh sách.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Trả lời nhanh';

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
  String get chatReopen => 'Mở lại';

  @override
  String get chatReply => 'Trả lời';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'Thử lại';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'Lưu tệp';

  @override
  String get chatSearchConversations => 'Tìm cuộc trò chuyện';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'Đã xem';

  @override
  String get chatSend => 'Gửi';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => 'Tất cả';

  @override
  String get chatShowClosed => 'Đã xong';

  @override
  String get chatShowExternal => 'Khách hàng';

  @override
  String get chatShowLabel => 'Hiển thị';

  @override
  String get chatShowMine => 'Của tôi';

  @override
  String get chatShowTeam => 'Nhóm';

  @override
  String get chatShowWaiting => 'Đang chờ';

  @override
  String get chatSignedOut => 'Đăng nhập lại để đọc và gửi tin nhắn.';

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
  String get chatStart => 'Bắt đầu';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'Đã nhận';

  @override
  String get chatStateClosed => 'Đã xong';

  @override
  String get chatStateWaiting => 'Đang chờ';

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
  String get chatTake => 'Nhận';

  @override
  String get chatTakePhoto => 'Chụp ảnh';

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
  String get chatUnmute => 'Bật tiếng';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return 'Đang tải lên, $percent%';
  }

  @override
  String get chatWriteMessage => 'Viết tin nhắn';

  @override
  String get chatYou => 'Bạn';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => 'Đóng';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonContinue => 'Tiếp tục';

  @override
  String get commonDone => 'Xong';

  @override
  String get commonNobodyMatches => 'Không có ai khớp.';

  @override
  String get decline => 'Từ chối';

  @override
  String dialCallAgain(String name, String number) {
    return 'Gọi lại $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Gọi $name';
  }

  @override
  String get dialErase => 'Xóa ký tự cuối';

  @override
  String dialExtension(String number) {
    return 'Số máy lẻ $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Gọi, điền $name';
  }

  @override
  String get dialHash => 'Dấu thăng';

  @override
  String get dialNothingTyped => 'Chưa nhập gì';

  @override
  String get dialPad => 'Bàn phím quay số';

  @override
  String get dialPlaceholder => 'Nhập tên hoặc số';

  @override
  String get dialPlus => 'Thêm dấu cộng';

  @override
  String get dialStar => 'Dấu sao';

  @override
  String get hold => 'Giữ máy';

  @override
  String get keypad => 'Bàn phím';

  @override
  String get microphone => 'Micrô';

  @override
  String get mute => 'Tắt tiếng';

  @override
  String get password => 'Mật khẩu';

  @override
  String get recentEmptyText => 'Các cuộc gọi bạn thực hiện và nhận trên bất kỳ thiết bị nào sẽ hiện ở đây.';

  @override
  String get recentEmptyTitle => 'Chưa có cuộc gọi';

  @override
  String get recentOpenDialPad => 'Mở bàn phím số';

  @override
  String get record => 'Ghi âm';

  @override
  String get recoveryCode => 'Mã khôi phục';

  @override
  String get settingsAbout => 'Giới thiệu';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get settingsClose => 'Đóng cài đặt';

  @override
  String get settingsGallery => 'Thư viện thành phần';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLicences => 'Giấy phép';

  @override
  String get settingsRemove => 'Gỡ khỏi điện thoại này';

  @override
  String get settingsRemoveText => 'Ứng dụng sẽ đăng xuất và quên hệ thống điện thoại này. Bạn có thể thêm lại sau.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Gỡ $name?';
  }

  @override
  String get settingsSameAsPhone => 'Giống điện thoại';

  @override
  String get settingsSignInAgain => 'Đăng nhập lại';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String settingsVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get signInCode => 'Mã';

  @override
  String get signInCodeText => 'Mở ứng dụng xác thực và nhập sáu chữ số nó hiển thị cho hệ thống điện thoại này.';

  @override
  String get signInCodeTitle => 'Nhập mã';

  @override
  String get signInErrorUnknown => 'Đã xảy ra lỗi. Hãy thử lại.';

  @override
  String get signInMustEnrol =>
      'Hệ thống điện thoại của bạn yêu cầu yếu tố thứ hai trước. Hãy thiết lập trong bảng điều khiển web rồi đăng nhập ở đây.';

  @override
  String get signInOtherAddress => 'Dùng địa chỉ khác';

  @override
  String signInProvider(String name) {
    return 'Đăng nhập bằng $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Đăng nhập qua $name chưa hoàn tất.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Hệ thống điện thoại này chưa thể đăng nhập ứng dụng qua $name. Hãy đăng nhập bằng mật khẩu hoặc hỏi quản trị viên.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Đăng nhập vào $name';
  }

  @override
  String get signInUseAppCode => 'Dùng mã từ ứng dụng';

  @override
  String get signInUseRecovery => 'Dùng mã khôi phục';

  @override
  String get signOut => 'Đăng xuất';

  @override
  String get speaker => 'Loa';

  @override
  String get statusAvailable => 'Sẵn sàng';

  @override
  String get statusAvailableDetail => 'Cuộc gọi đổ chuông trên mọi thiết bị của bạn';

  @override
  String get statusAway => 'Vắng mặt';

  @override
  String get statusAwayDetail => 'Cuộc gọi vẫn đổ chuông, nhóm thấy bạn đang vắng mặt';

  @override
  String statusChange(String status) {
    return 'Trạng thái của bạn: $status. Đổi trạng thái';
  }

  @override
  String get statusDnd => 'Không làm phiền';

  @override
  String get statusDndDetail => 'Cuộc gọi chuyển vào hộp thư thoại';

  @override
  String get statusTitle => 'Trạng thái của bạn';

  @override
  String get systemsAdd => 'Thêm hệ thống điện thoại';

  @override
  String systemsDetail(String name, String number) {
    return '$name, số máy lẻ $number';
  }

  @override
  String get systemsHeading => 'Hệ thống điện thoại';

  @override
  String get systemsSignedOut => 'Đã đăng xuất';

  @override
  String get systemsTitle => 'Hệ thống điện thoại';

  @override
  String get tabsChat => 'Trò chuyện';

  @override
  String get tabsRecent => 'Gần đây';

  @override
  String get tabsTeam => 'Nhóm';

  @override
  String get tabsVoicemail => 'Hộp thư thoại';

  @override
  String get teamEmptyText => 'Đồng nghiệp và trạng thái của họ sẽ hiện ở đây.';

  @override
  String get teamEmptyTitle => 'Không có đồng nghiệp để hiển thị';

  @override
  String get themeDark => 'Tối';

  @override
  String get themeLight => 'Sáng';

  @override
  String get username => 'Tên người dùng';

  @override
  String get voicemailEmptyText => 'Tin nhắn cho bạn và các hộp thư bạn được nghe sẽ hiện ở đây.';

  @override
  String get voicemailEmptyTitle => 'Không có tin nhắn';
}
