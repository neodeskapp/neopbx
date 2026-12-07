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
  String get chatActionFailed => 'Không thực hiện được. Thử lại.';

  @override
  String get chatAddMember => 'Thêm';

  @override
  String get chatAddPeople => 'Thêm người';

  @override
  String get chatAttach => 'Đính kèm tệp';

  @override
  String get chatAttachedFiles => 'Tệp đính kèm';

  @override
  String get chatBackToList => 'Quay lại danh sách cuộc trò chuyện';

  @override
  String get chatCameraUnavailable => 'Thiết bị này không có máy ảnh.';

  @override
  String get chatCancelEdit => 'Dừng sửa';

  @override
  String get chatCancelReply => 'Hủy trả lời';

  @override
  String get chatChooseFile => 'Chọn tệp';

  @override
  String get chatChooseMembers => 'Chọn thành viên';

  @override
  String get chatChoosePerson => 'Chọn một người';

  @override
  String get chatChoosePhoto => 'Chọn ảnh';

  @override
  String get chatClose => 'Đánh dấu đã xử lý';

  @override
  String get chatCloseText =>
      'Cuộc trò chuyện sẽ rời khỏi danh sách đang mở. Tin nhắn mới từ người đó sẽ bắt đầu cuộc trò chuyện mới.';

  @override
  String chatCloseTitle(String title) {
    return 'Đánh dấu $title đã xử lý?';
  }

  @override
  String get chatClosedDone => 'Đã đánh dấu cuộc trò chuyện là đã xử lý.';

  @override
  String get chatClosedNotice => 'Cuộc trò chuyện này đã được xử lý. Mở lại để trả lời.';

  @override
  String get chatContactOptedOut => 'Không muốn nhận tin nhắn (STOP)';

  @override
  String get chatConversationActions => 'Thao tác cuộc trò chuyện';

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
  String get chatDeleteMessage => 'Xóa tin nhắn';

  @override
  String get chatDeleteMessageText =>
      'Mọi người trong cuộc trò chuyện sẽ thấy có tin nhắn bị xóa. Nội dung và tệp của nó sẽ mất.';

  @override
  String get chatDeleteMessageTitle => 'Xóa tin nhắn này?';

  @override
  String get chatDeleteText => 'Toàn bộ tin nhắn và tệp của cuộc trò chuyện sẽ bị xóa với mọi người.';

  @override
  String chatDeleteTitle(String title) {
    return 'Xóa $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Đã giao';

  @override
  String get chatDeliveryFailed => 'Chưa giao';

  @override
  String get chatDeliveryQueued => 'Đang chờ gửi';

  @override
  String get chatDeliverySent => 'Đã gửi';

  @override
  String get chatDepartment => 'Phòng ban';

  @override
  String get chatDepartmentConversation => 'Mọi người trong phòng ban';

  @override
  String chatDraftPrefix(String text) {
    return 'Bản nháp: $text';
  }

  @override
  String get chatEdit => 'Sửa';

  @override
  String get chatEdited => 'đã sửa';

  @override
  String get chatEditing => 'Đang sửa tin nhắn của bạn';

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
    return 'Tệp: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Tối đa $max tệp cho mỗi tin nhắn.';
  }

  @override
  String get chatForbidden => 'Bạn không có quyền thực hiện việc này.';

  @override
  String get chatGroupTitle => 'Tên nhóm';

  @override
  String get chatLeave => 'Rời nhóm';

  @override
  String get chatLeaveText => 'Bạn sẽ không còn thấy nhóm này và tin nhắn của nó.';

  @override
  String chatLeaveTitle(String title) {
    return 'Rời khỏi $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Không thể mở liên kết.';

  @override
  String get chatLoadFailed => 'Không thể tải trò chuyện.';

  @override
  String get chatLoadOlder => 'Tải tin nhắn cũ hơn';

  @override
  String get chatLoadingConversations => 'Đang tải cuộc trò chuyện.';

  @override
  String get chatLoadingMembers => 'Đang tải thành viên.';

  @override
  String get chatLoadingMessages => 'Đang tải tin nhắn.';

  @override
  String get chatLoadingPeople => 'Đang tải danh sách người.';

  @override
  String chatLost(String title) {
    return 'Bạn không còn thấy cuộc trò chuyện $title.';
  }

  @override
  String get chatMakeAdmin => 'Đặt làm quản trị viên';

  @override
  String get chatMakeMember => 'Đặt làm thành viên';

  @override
  String get chatMakeOwner => 'Chuyển quyền chủ nhóm';

  @override
  String chatMemberActions(String name) {
    return 'Thao tác cho $name';
  }

  @override
  String get chatMembers => 'Thành viên';

  @override
  String chatMembersCount(String count) {
    return 'Thành viên: $count';
  }

  @override
  String get chatMembersFailed => 'Không thể tải danh sách thành viên.';

  @override
  String chatMembersTitle(String title) {
    return 'Thành viên của $title';
  }

  @override
  String get chatMessageActions => 'Thao tác tin nhắn';

  @override
  String get chatMessageDeleted => 'Tin nhắn này đã bị xóa.';

  @override
  String chatMessageTo(String title) {
    return 'Tin nhắn gửi $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Tin nhắn với $title';
  }

  @override
  String get chatMessagesMatching => 'Tin nhắn';

  @override
  String get chatMute => 'Tắt tiếng';

  @override
  String get chatMuted => 'Đã tắt tiếng. Bạn chỉ nhận thông báo khi có tin nhắn nhắc đến bạn.';

  @override
  String get chatNew => 'Cuộc trò chuyện mới';

  @override
  String get chatNewDirect => 'Một người';

  @override
  String get chatNewGroup => 'Một nhóm';

  @override
  String get chatNewKind => 'Trò chuyện với';

  @override
  String get chatNewMessage => 'Tin nhắn mới';

  @override
  String chatNewMessageFrom(String name) {
    return 'Tin nhắn mới từ $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Cuộc trò chuyện mới';

  @override
  String get chatNoConversation => 'Chưa mở cuộc trò chuyện nào';

  @override
  String get chatNoConversationsFiltered => 'Không có cuộc trò chuyện phù hợp.';

  @override
  String get chatNoMembers => 'Không có thành viên.';

  @override
  String get chatNoMessages => 'Chưa có tin nhắn nào. Hãy viết tin nhắn đầu tiên.';

  @override
  String get chatNoPeople => 'Chưa có ai để bạn trò chuyện.';

  @override
  String get chatNoPeopleFound => 'Không tìm thấy ai phù hợp.';

  @override
  String get chatNoPermission => 'Bạn không có quyền làm việc này. Hãy hỏi quản trị viên.';

  @override
  String get chatNoSmsNumbers => 'Chưa có số nào của bạn nhận SMS.';

  @override
  String get chatNotificationChannel => 'Tin nhắn trò chuyện';

  @override
  String get chatNotificationReply => 'Trả lời';

  @override
  String get chatNotificationReplyHint => 'Viết câu trả lời';

  @override
  String get chatNumbersFailed => 'Không thể tải các số SMS.';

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
  String get chatPeopleFailed => 'Không thể tải danh sách người.';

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
  String get chatReadOnlyNotice => 'Nhận cuộc trò chuyện để trả lời.';

  @override
  String chatRemoveFile(String name) {
    return 'Gỡ $name';
  }

  @override
  String get chatRemoveMember => 'Gỡ';

  @override
  String get chatRemoveMemberText => 'Họ sẽ không còn thấy nhóm này và các tin nhắn của nhóm.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Gỡ $name?';
  }

  @override
  String get chatRename => 'Đổi tên';

  @override
  String get chatRenameTitle => 'Đổi tên nhóm';

  @override
  String get chatReopen => 'Mở lại';

  @override
  String get chatReply => 'Trả lời';

  @override
  String chatReplyingTo(String name) {
    return 'Đang trả lời $name';
  }

  @override
  String get chatRetry => 'Thử lại';

  @override
  String get chatRoleAdmin => 'Quản trị viên';

  @override
  String get chatRoleMember => 'Thành viên';

  @override
  String get chatRoleOwner => 'Chủ nhóm';

  @override
  String get chatSaveEdit => 'Lưu';

  @override
  String get chatSaveFile => 'Lưu tệp';

  @override
  String get chatSearchConversations => 'Tìm cuộc trò chuyện';

  @override
  String get chatSearchPeople => 'Tìm người';

  @override
  String get chatSeen => 'Đã xem';

  @override
  String get chatSend => 'Gửi';

  @override
  String get chatSendFailed => 'Không thể gửi tin nhắn.';

  @override
  String get chatSending => 'Đang gửi';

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
  String get chatSmsFirstMessage => 'Tin nhắn đầu tiên';

  @override
  String get chatSmsFrom => 'Gửi từ';

  @override
  String get chatSmsTo => 'Đến số';

  @override
  String get chatSmsToHint => 'Như cách bạn bấm gọi, ví dụ 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS tới $number';
  }

  @override
  String get chatSomeone => 'Ai đó';

  @override
  String get chatStart => 'Bắt đầu';

  @override
  String get chatStartFailed => 'Không thể bắt đầu cuộc trò chuyện.';

  @override
  String get chatStateActive => 'Đã nhận';

  @override
  String get chatStateClosed => 'Đã xong';

  @override
  String get chatStateWaiting => 'Đang chờ';

  @override
  String chatSystemClosed(String name) {
    return '$name đã đánh dấu cuộc trò chuyện là đã xử lý.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Đã đóng sau $days ngày không có tin nhắn.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name muốn nhận tin nhắn trở lại.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name đã yêu cầu ngừng nhận tin nhắn.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name đã tạo nhóm $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name đã đổi tên nhóm thành $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name đã thêm $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name đã rời nhóm.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name đã gỡ $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name đã đặt $member làm quản trị viên.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name đã đặt $member làm thành viên.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name đã chuyển quyền chủ nhóm cho $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name đã mở lại cuộc trò chuyện.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name đã nhận cuộc trò chuyện.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name đã chuyển cuộc trò chuyện về lại $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name đã chuyển cuộc trò chuyện cho $to.';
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
    return 'do $name phụ trách';
  }

  @override
  String chatTooLong(String max) {
    return 'Tin nhắn dài hơn $max ký tự.';
  }

  @override
  String get chatTranscriptHint => 'Để trống nếu không muốn gửi email.';

  @override
  String get chatTranscriptTo => 'Gửi bản ghi cuộc trò chuyện qua email tới';

  @override
  String get chatTransfer => 'Chuyển tiếp';

  @override
  String chatTransferBack(String name) {
    return 'Trả về $name, nơi người trả lời đầu tiên sẽ tiếp nhận';
  }

  @override
  String get chatTransferFailed => 'Không thể chuyển tiếp cuộc trò chuyện.';

  @override
  String chatTransferTitle(String title) {
    return 'Chuyển tiếp $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Số người đang nhập: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name đang nhập.';
  }

  @override
  String get chatUnmute => 'Bật tiếng';

  @override
  String get chatUploadFailed => 'Không thể tải tệp lên.';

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
    return '$name (bạn)';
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
