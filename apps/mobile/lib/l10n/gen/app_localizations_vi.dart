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
  String get chatEmptyText => 'Trò chuyện với đồng nghiệp và tin nhắn từ bên ngoài sẽ hiện ở đây.';

  @override
  String get chatEmptyTitle => 'Chưa có cuộc trò chuyện';

  @override
  String get close => 'Đóng';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonContinue => 'Tiếp tục';

  @override
  String get commonDone => 'Xong';

  @override
  String get commonLoading => 'Đang tải...';

  @override
  String get commonNobodyMatches => 'Không có ai khớp.';

  @override
  String get commonNone => 'Không có';

  @override
  String get commonOff => 'Tắt';

  @override
  String get commonOn => 'Bật';

  @override
  String get commonReadOnlyPage => 'Bạn có thể xem trang này nhưng không thể thay đổi.';

  @override
  String get commonRefresh => 'Làm mới';

  @override
  String get commonRetry => 'Thử lại';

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
  String get errorNetwork => 'Không kết nối được máy chủ. Hãy kiểm tra kết nối rồi thử lại.';

  @override
  String get errorNoPermission => 'Bạn không có quyền làm việc này. Hãy hỏi quản trị viên.';

  @override
  String get errorTryAgain => 'Thử lại';

  @override
  String forwardingAllCallers(String when) {
    return '$when: tất cả người gọi';
  }

  @override
  String get forwardingAllCallersShort => 'Tất cả người gọi';

  @override
  String get forwardingBoxUnknown => 'Một hộp thư bạn không xem được';

  @override
  String get forwardingBusyNow => 'Bận';

  @override
  String get forwardingCallerPattern => 'Người gọi';

  @override
  String get forwardingCallerPatternHint =>
      'Một số, một máy nhánh, anonymous, hoặc chữ số có * ở đầu hoặc cuối. Để trống cho tất cả người gọi.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Người gọi: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Chọn hộp thư';

  @override
  String get forwardingChooseExtension => 'Chọn máy nhánh';

  @override
  String get forwardingColDays => 'Ngày';

  @override
  String get forwardingDaysEvery => 'Mỗi ngày';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, từ $from đến $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Thứ Hai đến thứ Sáu';

  @override
  String get forwardingDaysWeekend => 'Cuối tuần';

  @override
  String get forwardingDid => 'Số được gọi';

  @override
  String get forwardingDidHint => 'Chỉ các cuộc gọi đến số này. Để trống cho mọi cuộc gọi.';

  @override
  String forwardingDidLine(String number) {
    return 'Đến $number';
  }

  @override
  String get forwardingDndNote =>
      'Không làm phiền không đổ chuông thiết bị nào. Cuộc gọi đi đến nơi các quy tắc bên dưới chỉ định, hoặc kết thúc.';

  @override
  String get forwardingDuration => 'Trong bao lâu';

  @override
  String get forwardingDurationHint => 'Sau thời gian này trạng thái trở lại trạng thái trước.';

  @override
  String get forwardingDurationNone => 'Đến khi tôi đổi';

  @override
  String get forwardingExceptionAdd => 'Thêm ngoại lệ';

  @override
  String get forwardingExceptionAddTitle => 'Thêm ngoại lệ';

  @override
  String get forwardingExceptionDelete => 'Xóa';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Xóa ngoại lệ $name? Các cuộc gọi của nó lại theo quy tắc trạng thái.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Xóa ngoại lệ';

  @override
  String get forwardingExceptionDeleted => 'Đã xóa ngoại lệ.';

  @override
  String get forwardingExceptionDestination => 'Cuộc gọi đi đâu';

  @override
  String get forwardingExceptionEdit => 'Sửa';

  @override
  String get forwardingExceptionEditTitle => 'Sửa ngoại lệ';

  @override
  String get forwardingExceptionName => 'Tên';

  @override
  String get forwardingExceptionNameHint => 'Để tìm lại dễ dàng, ví dụ Văn phòng Hamburg.';

  @override
  String get forwardingExceptionSave => 'Lưu ngoại lệ';

  @override
  String get forwardingExceptionSaved => 'Đã lưu ngoại lệ.';

  @override
  String get forwardingExceptionUnnamed => 'Không có tên';

  @override
  String get forwardingExceptionsEmpty => 'Không có ngoại lệ. Mọi cuộc gọi theo quy tắc trạng thái.';

  @override
  String get forwardingExceptionsNote =>
      'Ngoại lệ được áp dụng trước quy tắc trạng thái, theo thứ tự này. Ngoại lệ đầu tiên khớp với người gọi, số và giờ sẽ nhận cuộc gọi.';

  @override
  String get forwardingExceptionsTitle => 'Ngoại lệ';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: người gọi từ bên ngoài';
  }

  @override
  String get forwardingFrom => 'Từ';

  @override
  String get forwardingHoursInvalid => 'Nhập cả hai giờ hoặc không nhập giờ nào, và hai giờ phải khác nhau.';

  @override
  String get forwardingHoursNote =>
      'Không chọn ngày nghĩa là mọi ngày. Không nhập giờ nghĩa là cả ngày. Giờ tính theo múi giờ của phòng ban.';

  @override
  String get forwardingHoursTitle => 'Ngày và giờ';

  @override
  String get forwardingIgnoreRingGroups => 'Không đổ chuông tôi trong cuộc gọi nhóm đổ chuông';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: người gọi trong tổng đài này';
  }

  @override
  String get forwardingLoadFailed => 'Không tải được.';

  @override
  String get forwardingMessage => 'Tin nhắn';

  @override
  String get forwardingMessageHint => 'Người khác thấy nó cạnh trạng thái của bạn, ví dụ Quay lại lúc 14 giờ.';

  @override
  String get forwardingMobileConfirm => 'Nhận cuộc gọi trên di động bằng phím 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Di động nghe một âm báo và nhận cuộc gọi bằng phím 1. Nếu hộp thư thoại của di động trả lời, cuộc gọi được tính là không trả lời.';

  @override
  String get forwardingMobileNumber => 'Số di động';

  @override
  String get forwardingMobileNumberHint =>
      'Số mà Di động của tôi gọi đến. Cuộc gọi đi ra như cuộc gọi bạn tự gọi, theo chặn cuộc gọi của bạn.';

  @override
  String get forwardingMobileTitle => 'Di động của tôi';

  @override
  String get forwardingMultipleCalls => 'Nhận thêm cuộc gọi khi đang gọi';

  @override
  String get forwardingMultipleCallsHint => 'Tắt: khi bạn đang gọi, cuộc gọi mới theo quy tắc khi bận.';

  @override
  String get forwardingNameCustom1 => 'Tên trạng thái riêng thứ nhất';

  @override
  String get forwardingNameCustom2 => 'Tên trạng thái riêng thứ hai';

  @override
  String get forwardingNamesNote => 'Tên của bạn cho hai trạng thái riêng. Để trống thì dùng tên của tổng đài.';

  @override
  String get forwardingNamesTitle => 'Tên trạng thái';

  @override
  String get forwardingNoExtension =>
      'Tài khoản của bạn không có máy nhánh nên không có trạng thái hay chuyển tiếp. Hãy xin quản trị viên một máy nhánh.';

  @override
  String get forwardingPush => 'Báo cho ứng dụng về cuộc gọi đến';

  @override
  String get forwardingQueues => 'Hàng đợi';

  @override
  String get forwardingQueuesHint => 'Trạng thái này làm gì với việc đăng nhập hàng đợi của bạn.';

  @override
  String get forwardingQueuesKeep => 'Giữ nguyên';

  @override
  String get forwardingQueuesLogIn => 'Đăng nhập vào hàng đợi của tôi';

  @override
  String get forwardingQueuesLogOut => 'Đăng xuất khỏi hàng đợi của tôi';

  @override
  String get forwardingRingDevices => 'Đổ chuông thiết bị của tôi';

  @override
  String get forwardingRingDevicesHint => 'Tắt thì mọi cuộc gọi đi ngay đến quy tắc không trả lời.';

  @override
  String get forwardingRingMobile => 'Đổ chuông di động của tôi cùng lúc';

  @override
  String get forwardingRingMobileHint => 'Cần một số di động bên dưới.';

  @override
  String get forwardingRingSeconds => 'Thời gian đổ chuông (giây)';

  @override
  String get forwardingRingSecondsHint =>
      'Thiết bị đổ chuông bao lâu trước khi cuộc gọi được tính là không trả lời. 0 dùng thời gian của máy nhánh.';

  @override
  String get forwardingRingSecondsInvalid => 'Thời gian đổ chuông là 0 hoặc từ 5 đến 600 giây.';

  @override
  String get forwardingRulesNote =>
      'Chọn một trạng thái rồi cho biết cuộc gọi đi đâu. Người gọi trong tổng đài này và người gọi từ bên ngoài có thể đi đến nơi khác nhau.';

  @override
  String get forwardingRulesTitle => 'Chuyển tiếp theo trạng thái';

  @override
  String get forwardingSameForAll => 'Giống nhau cho mọi người gọi';

  @override
  String get forwardingSave => 'Lưu chuyển tiếp';

  @override
  String get forwardingSaveFailed => 'Không lưu được chuyển tiếp.';

  @override
  String get forwardingSaved => 'Đã lưu chuyển tiếp.';

  @override
  String get forwardingSendTo => 'Gửi cuộc gọi đến';

  @override
  String get forwardingStatusCustom1 => 'Nghỉ trưa';

  @override
  String get forwardingStatusCustom2 => 'Công tác';

  @override
  String get forwardingTargetBusy => 'Tín hiệu bận';

  @override
  String get forwardingTargetExtension => 'Máy nhánh khác';

  @override
  String get forwardingTargetExternal => 'Số bên ngoài';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Một quy tắc của $status thiếu máy nhánh hoặc số.';
  }

  @override
  String get forwardingTargetMissing => 'Chọn máy nhánh hoặc nhập số.';

  @override
  String get forwardingTargetMyMobile => 'Di động của tôi';

  @override
  String get forwardingTargetNone => 'Không chuyển, kết thúc cuộc gọi';

  @override
  String get forwardingTargetVoicemail => 'Hộp thư thoại';

  @override
  String get forwardingTo => 'Đến';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Đến $at, sau đó $status';
  }

  @override
  String get forwardingWhenBusy => 'Khi bận';

  @override
  String get forwardingWhenBusyHint => 'Khi bạn không nhận thêm cuộc gọi hoặc từ chối một cuộc gọi.';

  @override
  String get forwardingWhenNoAnswer => 'Khi không ai trả lời';

  @override
  String get forwardingWhenNoAnswerHint =>
      'Sau thời gian đổ chuông, hoặc ngay lập tức nếu không thiết bị nào đổ chuông.';

  @override
  String get forwardingWhenUnregistered => 'Khi không có thiết bị nào trực tuyến';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Khi không có điện thoại, ứng dụng hay điện thoại web nào của bạn đăng nhập.';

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
  String get sessionsEmpty => 'Không có phiên.';

  @override
  String get sessionsEnd => 'Kết thúc';

  @override
  String get sessionsEndFailed => 'Không kết thúc được phiên.';

  @override
  String sessionsLastSeen(String time) {
    return 'Hoạt động lần cuối: $time';
  }

  @override
  String get sessionsLoadFailed => 'Không tải được các phiên.';

  @override
  String get sessionsOwnNote => 'Nơi tài khoản của bạn đang đăng nhập.';

  @override
  String get sessionsSignOutEverywhere => 'Đăng xuất ở mọi nơi…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Mọi phiên của tài khoản bạn sẽ kết thúc, kể cả phiên này. Sau đó bạn đăng nhập lại.';

  @override
  String sessionsStartedAt(String date) {
    return 'Đăng nhập $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Đăng nhập $date từ $ip';
  }

  @override
  String get sessionsTitle => 'Phiên';

  @override
  String get sessionsUnknownDevice => 'Trình duyệt không rõ';

  @override
  String get settingsAbout => 'Giới thiệu';

  @override
  String get settingsAllowNotifications => 'Cho phép thông báo';

  @override
  String get settingsAppLock => 'Khóa ứng dụng';

  @override
  String get settingsAppLock15m => '15 phút';

  @override
  String get settingsAppLock1m => '1 phút';

  @override
  String get settingsAppLock30m => '30 phút';

  @override
  String get settingsAppLock5m => '5 phút';

  @override
  String get settingsAppLockAfter => 'Khóa sau';

  @override
  String get settingsAppLockHint =>
      'Khóa việc mở ứng dụng bằng vân tay, khuôn mặt hoặc khóa màn hình điện thoại và ẩn nội dung trong trình chuyển đổi ứng dụng. Cuộc gọi đến và thông báo vẫn hiển thị.';

  @override
  String get settingsAppLockImmediately => 'Ngay lập tức';

  @override
  String get settingsAppLockUnavailable =>
      'Hãy thiết lập vân tay, khuôn mặt hoặc khóa màn hình trong cài đặt điện thoại trước.';

  @override
  String get settingsAppLockedReason => 'Mở khóa NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX đang bị khóa';

  @override
  String get settingsAppUnlock => 'Mở khóa';

  @override
  String get settingsAppearance => 'Giao diện';

  @override
  String get settingsCallWaiting => 'Cuộc gọi chờ';

  @override
  String get settingsCallWaitingHint => 'Cho phép cuộc gọi thứ hai đổ chuông khi bạn đang gọi.';

  @override
  String get settingsCalls => 'Cuộc gọi';

  @override
  String get settingsClose => 'Đóng cài đặt';

  @override
  String get settingsDefaultRoute => 'Đường âm thanh mặc định';

  @override
  String get settingsDeviceOffline => 'Ngoại tuyến';

  @override
  String get settingsDeviceOnline => 'Trực tuyến';

  @override
  String get settingsDevicesEmpty => 'Không có thiết bị đã đăng ký.';

  @override
  String get settingsDevicesHeading => 'Thiết bị đã đăng ký';

  @override
  String get settingsDevicesNoPermission =>
      'Chỉ quản trị viên mới có thể xem danh sách thiết bị trên hệ thống điện thoại này.';

  @override
  String get settingsDiagnostics => 'Lưu chẩn đoán';

  @override
  String get settingsDiagnosticsFailed => 'Không thể lưu tệp chẩn đoán.';

  @override
  String get settingsDiagnosticsHint => 'Ghi tệp không chứa mã thông báo, số điện thoại hay tên.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Đã lưu chẩn đoán vào $path.';
  }

  @override
  String get settingsForwarding => 'Chuyển tiếp cuộc gọi';

  @override
  String get settingsForwardingTitle => 'Trạng thái và chuyển tiếp';

  @override
  String get settingsGallery => 'Thư viện thành phần';

  @override
  String get settingsInputLevel => 'Mức đầu vào';

  @override
  String get settingsLanguage => 'Ngôn ngữ';

  @override
  String get settingsLicences => 'Giấy phép';

  @override
  String get settingsLicencesNotices => 'Thông báo của bên thứ ba';

  @override
  String get settingsLicencesPackages => 'Gói';

  @override
  String get settingsMoveDown => 'Di chuyển xuống';

  @override
  String get settingsMoveUp => 'Di chuyển lên';

  @override
  String get settingsNoiseDefault => 'Giảm tiếng ồn mặc định';

  @override
  String get settingsNotifications => 'Thông báo';

  @override
  String get settingsNotifyCalls => 'Cuộc gọi đến';

  @override
  String get settingsNotifyCallsHint => 'Luôn bật để bạn không bỏ lỡ cuộc gọi nào.';

  @override
  String get settingsNotifyMessages => 'Tin nhắn';

  @override
  String get settingsNotifyMissed => 'Cuộc gọi nhỡ';

  @override
  String get settingsNotifyPermissionOff => 'Thông báo đang tắt trong cài đặt điện thoại.';

  @override
  String get settingsNotifyVoicemail => 'Thư thoại';

  @override
  String get settingsOpenPhoneSettings => 'Mở cài đặt điện thoại';

  @override
  String get settingsPermissionDefault => 'Chưa hỏi';

  @override
  String get settingsPermissionDenied => 'Bị chặn';

  @override
  String get settingsPermissionGranted => 'Được phép';

  @override
  String get settingsPhoneCallList => 'Hiển thị cuộc gọi trong danh sách cuộc gọi của điện thoại';

  @override
  String get settingsPhoneSystemActive => 'Bàn phím gọi từ đây';

  @override
  String get settingsPhoneSystemName => 'Tên trên điện thoại này';

  @override
  String get settingsPhoneSystemRename => 'Đổi tên';

  @override
  String get settingsPhoneSystemRenameTitle => 'Đổi tên hệ thống điện thoại';

  @override
  String get settingsPlayTone => 'Phát nhạc chuông';

  @override
  String get settingsRemove => 'Gỡ khỏi điện thoại này';

  @override
  String get settingsRemoveText => 'Ứng dụng sẽ đăng xuất và quên hệ thống điện thoại này. Bạn có thể thêm lại sau.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Gỡ $name?';
  }

  @override
  String get settingsRingTone => 'Nhạc chuông';

  @override
  String get settingsRingToneSystem => 'Mặc định của điện thoại';

  @override
  String get settingsRouteBluetooth => 'Bluetooth hoặc tai nghe';

  @override
  String get settingsRouteEarpiece => 'Điện thoại';

  @override
  String get settingsRouteSpeaker => 'Loa ngoài';

  @override
  String get settingsRunSetup => 'Chạy lại thiết lập';

  @override
  String get settingsSameAsPhone => 'Giống điện thoại';

  @override
  String get settingsSecurity => 'Bảo mật';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: máy chủ $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: không có thông tin phiên bản';
  }

  @override
  String get settingsSessionsAndDevices => 'Phiên và thiết bị';

  @override
  String get settingsSessionsThisPhone => 'Điện thoại này';

  @override
  String get settingsSignInAgain => 'Đăng nhập lại';

  @override
  String get settingsSignOutPhone => 'Đăng xuất khỏi điện thoại này';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Bạn sẽ không nhận được cuộc gọi từ $name trên điện thoại này cho đến khi đăng nhập lại.';
  }

  @override
  String get settingsStopTest => 'Dừng';

  @override
  String get settingsTestMic => 'Thử micrô';

  @override
  String get settingsTestSpeaker => 'Phát âm thử';

  @override
  String get settingsTextSize => 'Cỡ chữ';

  @override
  String get settingsTextSizeHint => 'Theo cài đặt cỡ chữ của điện thoại.';

  @override
  String get settingsTitle => 'Cài đặt';

  @override
  String get settingsToneBright => 'Trong trẻo';

  @override
  String get settingsToneChord => 'Hợp âm';

  @override
  String get settingsToneClassic => 'Cổ điển';

  @override
  String get settingsToneSoft => 'Êm dịu';

  @override
  String settingsVersion(String version) {
    return 'Phiên bản $version';
  }

  @override
  String get settingsVibration => 'Rung';

  @override
  String get setupAudioText => 'Hãy nói gì đó. Thanh mức sẽ di chuyển khi micrô nghe thấy bạn.';

  @override
  String get setupAudioTitle => 'Kiểm tra âm thanh';

  @override
  String get setupMicAllow => 'Cho phép micrô';

  @override
  String get setupMicAllowed => 'Đã cho phép micrô.';

  @override
  String get setupMicText => 'NeoPBX cần micrô để thực hiện và nhận cuộc gọi. Âm thanh chỉ được gửi khi đang gọi.';

  @override
  String get setupNotificationsAllowed => 'Đã cho phép thông báo.';

  @override
  String get setupNotificationsText => 'NeoPBX dùng thông báo để báo cuộc gọi đến, tin nhắn và thư thoại.';

  @override
  String get setupPlayTestSound => 'Phát âm thanh kiểm tra';

  @override
  String get setupSkip => 'Bỏ qua';

  @override
  String get setupStart => 'Bắt đầu';

  @override
  String setupStep(String current, String total) {
    return 'Bước $current / $total';
  }

  @override
  String get setupSystemText =>
      'Cuộc gọi từ bàn phím sẽ đi qua hệ thống điện thoại này. Bạn có thể thêm hệ thống khác sau trong Cài đặt.';

  @override
  String get setupSystemTitle => 'Chọn hệ thống điện thoại của bạn';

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
  String get statusClear => 'Xóa trạng thái';

  @override
  String get statusCustomTime => 'Chọn thời gian';

  @override
  String get statusDnd => 'Không làm phiền';

  @override
  String get statusDndDetail => 'Cuộc gọi chuyển vào hộp thư thoại';

  @override
  String get statusDuration1h => '1 giờ';

  @override
  String get statusDuration2h => '2 giờ';

  @override
  String get statusDuration30m => '30 phút';

  @override
  String get statusDuration4h => '4 giờ';

  @override
  String get statusDuration8h => '8 giờ';

  @override
  String get statusNoRingDetail => 'Cuộc gọi không đổ chuông trên thiết bị của bạn';

  @override
  String get statusRevertTo => 'Sau đó chuyển lại sang';

  @override
  String get statusSave => 'Lưu';

  @override
  String get statusTitle => 'Trạng thái của bạn';

  @override
  String statusUntilShort(String time) {
    return 'đến $time';
  }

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
