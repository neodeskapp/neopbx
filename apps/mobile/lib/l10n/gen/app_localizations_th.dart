// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Thai (`th`).
class AppLocalizationsTh extends AppLocalizations {
  AppLocalizationsTh([String locale = 'th']) : super(locale);

  @override
  String get addAddress => 'ที่อยู่';

  @override
  String get addChecking => 'กำลังตรวจสอบที่อยู่';

  @override
  String get addErrorCertificate => 'ใบรับรองของที่อยู่นี้ไม่ถูกต้อง แอปจึงไม่เชื่อมต่อ';

  @override
  String get addErrorEmpty => 'พิมพ์ที่อยู่ก่อน';

  @override
  String get addErrorHttp => 'แอปเชื่อมต่อผ่าน https เท่านั้น';

  @override
  String get addErrorInvalid => 'นี่ไม่ใช่ที่อยู่ พิมพ์แบบ pbx.example.com';

  @override
  String get addErrorNetwork => 'ติดต่อที่อยู่นี้ไม่ได้ ตรวจสอบที่อยู่และการเชื่อมต่อ';

  @override
  String get addErrorNotNeopbx => 'ไม่มี NeoPBX ตอบที่ที่อยู่นี้';

  @override
  String get addText => 'พิมพ์ที่อยู่ของระบบโทรศัพท์ของคุณ ผู้ดูแลระบบบอกคุณได้';

  @override
  String get answer => 'รับสาย';

  @override
  String get askFirst => 'ถามก่อน';

  @override
  String get audio => 'เสียง';

  @override
  String get backToCall => 'กลับไปที่สาย';

  @override
  String get barSettings => 'การตั้งค่า';

  @override
  String barSystem(String name) {
    return 'ระบบโทรศัพท์: $name สลับ';
  }

  @override
  String get call => 'โทร';

  @override
  String get callAddNow => 'เพิ่มเข้าสาย';

  @override
  String get callAddPerson => 'เพิ่มคน';

  @override
  String get callAddTitle => 'เพิ่มคนเข้าสาย';

  @override
  String callCalledYou(String number) {
    return 'โทรหาคุณจาก $number';
  }

  @override
  String get callControls => 'ปุ่มควบคุมสาย';

  @override
  String get callFindColleague => 'ค้นหาเพื่อนร่วมงาน';

  @override
  String get callGood => 'การเชื่อมต่อดี';

  @override
  String get callHangUp => 'วางสาย';

  @override
  String callHeldRow(String name) {
    return '$name พักสายอยู่ สลับไปสายนี้';
  }

  @override
  String get callHereNow => 'สายนี้อยู่ที่นี่แล้ว';

  @override
  String get callHoldAnswer => 'พักสายแล้วรับ';

  @override
  String callIncomingFrom(String name) {
    return 'สายเรียกเข้าจาก $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'สายเข้าทาง $line';
  }

  @override
  String get callJoin => 'รวมสาย';

  @override
  String get callMicOpen => 'เปิดการตั้งค่าโทรศัพท์';

  @override
  String get callMicText =>
      'NeoPBX ต้องใช้ไมโครโฟนเพื่อโทรออกและรับสาย เปิดไมโครโฟนสำหรับ NeoPBX ในการตั้งค่าของโทรศัพท์ แล้วกลับมา';

  @override
  String get callMicTitle => 'อนุญาตไมโครโฟน';

  @override
  String get callMove => 'ย้ายสายนี้';

  @override
  String get callMoveBack => 'ย้ายกลับมาที่โทรศัพท์นี้';

  @override
  String get callMoveCall => 'ย้ายสาย';

  @override
  String get callNoise => 'ลดเสียงรบกวน';

  @override
  String callNowOn(String device) {
    return 'ตอนนี้อยู่ที่ $device';
  }

  @override
  String callOnHold(String time) {
    return 'พักสาย $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'ทาง $line จาก $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'กำลังเชื่อมต่อใหม่, $seconds วิ';
  }

  @override
  String get callReply => 'ตอบด้วยข้อความ';

  @override
  String get callReplyBusy => 'กำลังคุยสายอื่นอยู่ กรุณาฝากข้อความ';

  @override
  String get callReplyChat => 'ช่วยส่งข้อความแชทมาได้ไหม';

  @override
  String get callReplyLater => 'จะโทรกลับในอีกไม่กี่นาที';

  @override
  String get callReplyOwn => 'หรือเขียนเอง';

  @override
  String get callReplySend => 'ส่งและปฏิเสธ';

  @override
  String callReplyTitle(String name) {
    return 'ตอบ $name';
  }

  @override
  String get callResume => 'กลับมาคุย';

  @override
  String get callSecondCall => 'สายที่สอง';

  @override
  String get callSendNow => 'โอนทันที';

  @override
  String get callSendVoicemail => 'ส่งไปที่ข้อความเสียง';

  @override
  String get callSwap => 'สลับ';

  @override
  String get callTonesSent => 'เสียงที่ส่งแล้ว';

  @override
  String get callTransfer => 'โอนสาย';

  @override
  String callTransferTitle(String name) {
    return 'โอน $name';
  }

  @override
  String get callVideo => 'วิดีโอ';

  @override
  String get callWeak => 'การเชื่อมต่ออ่อน';

  @override
  String get callWeakNote => 'การเชื่อมต่ออ่อน: เครือข่ายของคุณทำเสียงหาย';

  @override
  String callWith(String name) {
    return 'สายกับ $name';
  }

  @override
  String callYouCalled(String number) {
    return 'คุณโทรหา $number';
  }

  @override
  String get cancel => 'ยกเลิก';

  @override
  String get chatActionFailed => 'ดำเนินการไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get chatAddMember => 'เพิ่ม';

  @override
  String get chatAddPeople => 'เพิ่มบุคคล';

  @override
  String get chatAttach => 'แนบไฟล์';

  @override
  String get chatAttachedFiles => 'ไฟล์ที่แนบ';

  @override
  String get chatBackToList => 'กลับไปที่การสนทนา';

  @override
  String get chatCameraUnavailable => 'ไม่มีกล้องบนอุปกรณ์นี้';

  @override
  String get chatCancelEdit => 'หยุดแก้ไข';

  @override
  String get chatCancelReply => 'ยกเลิกการตอบกลับ';

  @override
  String get chatChooseFile => 'เลือกไฟล์';

  @override
  String get chatChooseMembers => 'เลือกสมาชิก';

  @override
  String get chatChoosePerson => 'เลือกบุคคล';

  @override
  String get chatChoosePhoto => 'เลือกรูปภาพ';

  @override
  String get chatClose => 'ทำเครื่องหมายว่าเสร็จสิ้น';

  @override
  String get chatCloseText => 'การสนทนาจะออกจากรายการที่เปิดอยู่ ข้อความใหม่จากบุคคลนี้จะเริ่มการสนทนาใหม่';

  @override
  String chatCloseTitle(String title) {
    return 'ทำเครื่องหมาย $title ว่าเสร็จสิ้นหรือไม่';
  }

  @override
  String get chatClosedDone => 'ทำเครื่องหมายการสนทนาว่าเสร็จสิ้นแล้ว';

  @override
  String get chatClosedNotice => 'การสนทนานี้เสร็จสิ้นแล้ว เปิดใหม่อีกครั้งเพื่อตอบกลับ';

  @override
  String get chatContactOptedOut => 'ไม่ต้องการรับข้อความ (STOP)';

  @override
  String get chatConversationActions => 'การดำเนินการของการสนทนา';

  @override
  String get chatConversations => 'การสนทนา';

  @override
  String get chatCopied => 'คัดลอกไปยังคลิปบอร์ดแล้ว';

  @override
  String get chatCopy => 'คัดลอก';

  @override
  String get chatDayToday => 'วันนี้';

  @override
  String get chatDayYesterday => 'เมื่อวาน';

  @override
  String get chatDelete => 'ลบ';

  @override
  String get chatDeleteMessage => 'ลบข้อความ';

  @override
  String get chatDeleteMessageText => 'ทุกคนในการสนทนาจะเห็นว่ามีข้อความถูกลบ เนื้อหาและไฟล์จะหายไป';

  @override
  String get chatDeleteMessageTitle => 'ลบข้อความนี้หรือไม่';

  @override
  String get chatDeleteText => 'ข้อความและไฟล์ทั้งหมดในการสนทนาจะถูกลบสำหรับทุกคน';

  @override
  String chatDeleteTitle(String title) {
    return 'ลบ $title หรือไม่';
  }

  @override
  String get chatDeliveryDelivered => 'ส่งถึงแล้ว';

  @override
  String get chatDeliveryFailed => 'ส่งไม่ถึง';

  @override
  String get chatDeliveryQueued => 'รอการส่งออก';

  @override
  String get chatDeliverySent => 'ส่งแล้ว';

  @override
  String get chatDepartment => 'แผนก';

  @override
  String get chatDepartmentConversation => 'ทุกคนในแผนก';

  @override
  String chatDraftPrefix(String text) {
    return 'ฉบับร่าง: $text';
  }

  @override
  String get chatEdit => 'แก้ไข';

  @override
  String get chatEdited => 'แก้ไขแล้ว';

  @override
  String get chatEditing => 'กำลังแก้ไขข้อความของคุณ';

  @override
  String get chatEmptyText => 'แชทกับเพื่อนร่วมงานและข้อความจากภายนอกจะแสดงที่นี่';

  @override
  String get chatEmptyTitle => 'ยังไม่มีการสนทนา';

  @override
  String get chatExtension => 'หมายเลขภายใน';

  @override
  String get chatFileOpenFailed => 'ไม่สามารถเปิดไฟล์ได้';

  @override
  String chatFileTooLarge(String max) {
    return 'ไฟล์มีขนาดใหญ่กว่า $max';
  }

  @override
  String get chatFileTypeNotAllowed => 'ไม่อนุญาตไฟล์ประเภทนี้';

  @override
  String chatFilesCount(String count) {
    return 'ไฟล์: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'แนบได้สูงสุด $max ไฟล์ต่อข้อความ';
  }

  @override
  String get chatForbidden => 'คุณไม่มีสิทธิ์ดำเนินการนี้';

  @override
  String get chatGroupTitle => 'ชื่อกลุ่ม';

  @override
  String get chatLeave => 'ออก';

  @override
  String get chatLeaveText => 'คุณจะไม่เห็นกลุ่มนี้และข้อความในกลุ่มอีก';

  @override
  String chatLeaveTitle(String title) {
    return 'ออกจาก $title หรือไม่';
  }

  @override
  String get chatLinkOpenFailed => 'ไม่สามารถเปิดลิงก์ได้';

  @override
  String get chatLoadFailed => 'โหลดแชทไม่ได้';

  @override
  String get chatLoadOlder => 'โหลดข้อความเก่า';

  @override
  String get chatLoadingConversations => 'กำลังโหลดการสนทนา';

  @override
  String get chatLoadingMembers => 'กำลังโหลดสมาชิก';

  @override
  String get chatLoadingMessages => 'กำลังโหลดข้อความ';

  @override
  String get chatLoadingPeople => 'กำลังโหลดรายชื่อบุคคล';

  @override
  String chatLost(String title) {
    return 'คุณไม่เห็นการสนทนา $title อีกแล้ว';
  }

  @override
  String get chatMakeAdmin => 'ตั้งเป็นผู้ดูแลระบบ';

  @override
  String get chatMakeMember => 'ตั้งเป็นสมาชิก';

  @override
  String get chatMakeOwner => 'โอนสิทธิ์เจ้าของกลุ่ม';

  @override
  String chatMemberActions(String name) {
    return 'การดำเนินการสำหรับ $name';
  }

  @override
  String get chatMembers => 'สมาชิก';

  @override
  String chatMembersCount(String count) {
    return 'สมาชิก: $count';
  }

  @override
  String get chatMembersFailed => 'โหลดรายชื่อสมาชิกไม่ได้';

  @override
  String chatMembersTitle(String title) {
    return 'สมาชิกของ $title';
  }

  @override
  String get chatMessageActions => 'การดำเนินการของข้อความ';

  @override
  String get chatMessageDeleted => 'ข้อความนี้ถูกลบแล้ว';

  @override
  String chatMessageTo(String title) {
    return 'ข้อความถึง $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'ข้อความกับ $title';
  }

  @override
  String get chatMessagesMatching => 'ข้อความ';

  @override
  String get chatMute => 'ปิดเสียง';

  @override
  String get chatMuted => 'ปิดเสียงแล้ว คุณจะได้รับการแจ้งเตือนเฉพาะเมื่อมีข้อความเอ่ยถึงคุณ';

  @override
  String get chatNew => 'การสนทนาใหม่';

  @override
  String get chatNewDirect => 'บุคคลเดียว';

  @override
  String get chatNewGroup => 'กลุ่ม';

  @override
  String get chatNewKind => 'การสนทนากับ';

  @override
  String get chatNewMessage => 'ข้อความใหม่';

  @override
  String chatNewMessageFrom(String name) {
    return 'ข้อความใหม่จาก $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'การสนทนาใหม่';

  @override
  String get chatNoConversation => 'ไม่มีการสนทนาที่เปิดอยู่';

  @override
  String get chatNoConversationsFiltered => 'ไม่มีการสนทนาที่ตรงกัน';

  @override
  String get chatNoMembers => 'ไม่มีสมาชิก';

  @override
  String get chatNoMessages => 'ยังไม่มีข้อความ พิมพ์ข้อความแรกได้เลย';

  @override
  String get chatNoPeople => 'ยังไม่มีใครให้แชทด้วย';

  @override
  String get chatNoPeopleFound => 'ไม่พบบุคคลที่ตรงกัน';

  @override
  String get chatNoPermission => 'คุณไม่มีสิทธิ์ทำสิ่งนี้ โปรดติดต่อผู้ดูแลระบบ';

  @override
  String get chatNoSmsNumbers => 'ยังไม่มีหมายเลขของคุณที่รับ SMS';

  @override
  String get chatNotificationChannel => 'ข้อความแชท';

  @override
  String get chatNotificationReply => 'ตอบกลับ';

  @override
  String get chatNotificationReplyHint => 'เขียนคำตอบ';

  @override
  String get chatNumbersFailed => 'โหลดหมายเลข SMS ไม่ได้';

  @override
  String get chatOffline => 'ออฟไลน์';

  @override
  String get chatOfflineQueued => 'รอการเชื่อมต่อ';

  @override
  String get chatOnline => 'ออนไลน์';

  @override
  String get chatOpen => 'เปิด';

  @override
  String get chatOpenFile => 'เปิดไฟล์';

  @override
  String get chatPeopleFailed => 'โหลดรายชื่อบุคคลไม่ได้';

  @override
  String chatPersonInfo(String name) {
    return 'รายละเอียดของ $name';
  }

  @override
  String get chatPick => 'เลือกการสนทนาจากรายการ';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'คำตอบด่วน';

  @override
  String get chatReadOnlyNotice => 'รับการสนทนาเพื่อตอบกลับ';

  @override
  String chatRemoveFile(String name) {
    return 'นำ $name ออก';
  }

  @override
  String get chatRemoveMember => 'นำออก';

  @override
  String get chatRemoveMemberText => 'บุคคลนี้จะไม่เห็นกลุ่มและข้อความในกลุ่มอีก';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'นำ $name ออกหรือไม่';
  }

  @override
  String get chatRename => 'เปลี่ยนชื่อ';

  @override
  String get chatRenameTitle => 'เปลี่ยนชื่อกลุ่ม';

  @override
  String get chatReopen => 'เปิดอีกครั้ง';

  @override
  String get chatReply => 'ตอบกลับ';

  @override
  String chatReplyingTo(String name) {
    return 'กำลังตอบกลับ $name';
  }

  @override
  String get chatRetry => 'ลองอีกครั้ง';

  @override
  String get chatRoleAdmin => 'ผู้ดูแลระบบ';

  @override
  String get chatRoleMember => 'สมาชิก';

  @override
  String get chatRoleOwner => 'เจ้าของ';

  @override
  String get chatSaveEdit => 'บันทึก';

  @override
  String get chatSaveFile => 'บันทึกไฟล์';

  @override
  String get chatSearchConversations => 'ค้นหาการสนทนา';

  @override
  String get chatSearchPeople => 'ค้นหาบุคคล';

  @override
  String get chatSeen => 'เห็นแล้ว';

  @override
  String get chatSend => 'ส่ง';

  @override
  String get chatSendFailed => 'ส่งข้อความไม่ได้';

  @override
  String get chatSending => 'กำลังส่ง';

  @override
  String get chatShowAll => 'ทั้งหมด';

  @override
  String get chatShowClosed => 'ปิดแล้ว';

  @override
  String get chatShowExternal => 'ลูกค้า';

  @override
  String get chatShowLabel => 'แสดง';

  @override
  String get chatShowMine => 'ของฉัน';

  @override
  String get chatShowTeam => 'ทีม';

  @override
  String get chatShowWaiting => 'รออยู่';

  @override
  String get chatSignedOut => 'ลงชื่อเข้าใช้อีกครั้งเพื่ออ่านและส่งข้อความ';

  @override
  String get chatSmsFirstMessage => 'ข้อความแรก';

  @override
  String get chatSmsFrom => 'ส่งจาก';

  @override
  String get chatSmsTo => 'ไปยังหมายเลข';

  @override
  String get chatSmsToHint => 'ตามรูปแบบที่กดโทร เช่น 030 23125821';

  @override
  String chatSmsVia(String number) {
    return 'SMS ถึง $number';
  }

  @override
  String get chatSomeone => 'ใครบางคน';

  @override
  String get chatStart => 'เริ่ม';

  @override
  String get chatStartFailed => 'เริ่มการสนทนาไม่ได้';

  @override
  String get chatStateActive => 'รับเรื่องแล้ว';

  @override
  String get chatStateClosed => 'ปิดแล้ว';

  @override
  String get chatStateWaiting => 'รออยู่';

  @override
  String chatSystemClosed(String name) {
    return '$name ทำเครื่องหมายการสนทนาว่าเสร็จสิ้น';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'ปิดหลังจากไม่มีข้อความเป็นเวลา $days วัน';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name ต้องการรับข้อความอีกครั้ง';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name ขอไม่รับข้อความเพิ่มเติม';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name สร้างกลุ่ม $title';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name เปลี่ยนชื่อกลุ่มเป็น $title';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name เพิ่ม $member';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name ออกจากกลุ่ม';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name นำ $member ออก';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name ตั้ง $member เป็นผู้ดูแลระบบ';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name ตั้ง $member เป็นสมาชิก';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name โอนกลุ่มให้ $member';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name เปิดการสนทนาอีกครั้ง';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name รับการสนทนาแล้ว';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name ส่งการสนทนากลับไปยัง $to';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name ส่งต่อการสนทนาให้ $to';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'รับเรื่อง';

  @override
  String get chatTakePhoto => 'ถ่ายรูป';

  @override
  String chatTakenBy(String name) {
    return 'ดูแลโดย $name';
  }

  @override
  String chatTooLong(String max) {
    return 'ข้อความยาวเกิน $max อักขระ';
  }

  @override
  String get chatTranscriptHint => 'เว้นว่างไว้หากไม่ต้องการส่งอีเมล';

  @override
  String get chatTranscriptTo => 'ส่งบันทึกการสนทนาทางอีเมลไปที่';

  @override
  String get chatTransfer => 'ส่งต่อ';

  @override
  String chatTransferBack(String name) {
    return 'ส่งกลับไปยัง $name โดยคนแรกที่ตอบจะเป็นผู้รับเรื่อง';
  }

  @override
  String get chatTransferFailed => 'ส่งต่อการสนทนาไม่ได้';

  @override
  String chatTransferTitle(String title) {
    return 'ส่งต่อ $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'กำลังพิมพ์: $count คน';
  }

  @override
  String chatTypingOne(String name) {
    return '$name กำลังพิมพ์';
  }

  @override
  String get chatUnmute => 'เปิดเสียง';

  @override
  String get chatUploadFailed => 'อัปโหลดไฟล์ไม่ได้';

  @override
  String chatUploading(String percent) {
    return 'กำลังอัปโหลด $percent%';
  }

  @override
  String get chatWriteMessage => 'เขียนข้อความ';

  @override
  String get chatYou => 'คุณ';

  @override
  String chatYouNamed(String name) {
    return '$name (คุณ)';
  }

  @override
  String get close => 'ปิด';

  @override
  String get commonBack => 'กลับ';

  @override
  String get commonContinue => 'ดำเนินการต่อ';

  @override
  String get commonDone => 'เสร็จ';

  @override
  String get commonNobodyMatches => 'ไม่มีใครตรงกัน';

  @override
  String get decline => 'ปฏิเสธ';

  @override
  String dialCallAgain(String name, String number) {
    return 'โทรหา $name อีกครั้ง, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'โทรหา $name';
  }

  @override
  String get dialErase => 'ลบอักขระสุดท้าย';

  @override
  String dialExtension(String number) {
    return 'เบอร์ภายใน $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'โทร โดยกรอก $name';
  }

  @override
  String get dialHash => 'สี่เหลี่ยม';

  @override
  String get dialNothingTyped => 'ยังไม่ได้พิมพ์';

  @override
  String get dialPad => 'แป้นโทร';

  @override
  String get dialPlaceholder => 'พิมพ์ชื่อหรือหมายเลข';

  @override
  String get dialPlus => 'เพิ่มเครื่องหมายบวก';

  @override
  String get dialStar => 'ดอกจัน';

  @override
  String get hold => 'พักสาย';

  @override
  String get keypad => 'แป้นกด';

  @override
  String get microphone => 'ไมโครโฟน';

  @override
  String get mute => 'ปิดเสียง';

  @override
  String get password => 'รหัสผ่าน';

  @override
  String get recentEmptyText => 'การโทรที่คุณโทรออกและรับสายในอุปกรณ์ใดก็ตามจะแสดงที่นี่';

  @override
  String get recentEmptyTitle => 'ยังไม่มีการโทร';

  @override
  String get recentOpenDialPad => 'เปิดแป้นกด';

  @override
  String get record => 'บันทึก';

  @override
  String get recoveryCode => 'รหัสกู้คืน';

  @override
  String get settingsAbout => 'เกี่ยวกับ';

  @override
  String get settingsAppearance => 'รูปลักษณ์';

  @override
  String get settingsClose => 'ปิดการตั้งค่า';

  @override
  String get settingsGallery => 'คลังคอมโพเนนต์';

  @override
  String get settingsLanguage => 'ภาษา';

  @override
  String get settingsLicences => 'สัญญาอนุญาต';

  @override
  String get settingsRemove => 'ลบออกจากโทรศัพท์เครื่องนี้';

  @override
  String get settingsRemoveText => 'แอปจะออกจากระบบและลืมระบบโทรศัพท์นี้ คุณเพิ่มกลับมาได้ในภายหลัง';

  @override
  String settingsRemoveTitle(String name) {
    return 'ลบ $name หรือไม่';
  }

  @override
  String get settingsSameAsPhone => 'เหมือนโทรศัพท์';

  @override
  String get settingsSignInAgain => 'เข้าสู่ระบบอีกครั้ง';

  @override
  String get settingsTitle => 'การตั้งค่า';

  @override
  String settingsVersion(String version) {
    return 'เวอร์ชัน $version';
  }

  @override
  String get signIn => 'เข้าสู่ระบบ';

  @override
  String get signInCode => 'รหัส';

  @override
  String get signInCodeText => 'เปิดแอปยืนยันตัวตนแล้วป้อนตัวเลขหกหลักที่แสดงสำหรับระบบโทรศัพท์นี้';

  @override
  String get signInCodeTitle => 'ป้อนรหัส';

  @override
  String get signInErrorUnknown => 'เกิดข้อผิดพลาด ลองอีกครั้ง';

  @override
  String get signInMustEnrol => 'ระบบโทรศัพท์ของคุณต้องการปัจจัยที่สองก่อน ตั้งค่าในเว็บคอนโซลแล้วเข้าสู่ระบบที่นี่';

  @override
  String get signInOtherAddress => 'ใช้ที่อยู่อื่น';

  @override
  String signInProvider(String name) {
    return 'เข้าสู่ระบบด้วย $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'การเข้าสู่ระบบผ่าน $name ไม่เสร็จสิ้น';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'ระบบโทรศัพท์นี้ยังให้แอปเข้าสู่ระบบผ่าน $name ไม่ได้ เข้าสู่ระบบด้วยรหัสผ่าน หรือสอบถามผู้ดูแลระบบ';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'เข้าสู่ระบบ $name';
  }

  @override
  String get signInUseAppCode => 'ใช้รหัสจากแอป';

  @override
  String get signInUseRecovery => 'ใช้รหัสกู้คืน';

  @override
  String get signOut => 'ออกจากระบบ';

  @override
  String get speaker => 'ลำโพง';

  @override
  String get statusAvailable => 'พร้อมรับสาย';

  @override
  String get statusAvailableDetail => 'สายเรียกเข้าจะดังในทุกอุปกรณ์ของคุณ';

  @override
  String get statusAway => 'ไม่อยู่';

  @override
  String get statusAwayDetail => 'สายยังคงดัง ทีมจะเห็นว่าคุณไม่อยู่';

  @override
  String statusChange(String status) {
    return 'สถานะของคุณ: $status เปลี่ยนสถานะ';
  }

  @override
  String get statusDnd => 'ห้ามรบกวน';

  @override
  String get statusDndDetail => 'สายจะไปที่ข้อความเสียง';

  @override
  String get statusTitle => 'สถานะของคุณ';

  @override
  String get systemsAdd => 'เพิ่มระบบโทรศัพท์';

  @override
  String systemsDetail(String name, String number) {
    return '$name, เบอร์ภายใน $number';
  }

  @override
  String get systemsHeading => 'ระบบโทรศัพท์';

  @override
  String get systemsSignedOut => 'ออกจากระบบแล้ว';

  @override
  String get systemsTitle => 'ระบบโทรศัพท์';

  @override
  String get tabsChat => 'แชท';

  @override
  String get tabsRecent => 'ล่าสุด';

  @override
  String get tabsTeam => 'ทีม';

  @override
  String get tabsVoicemail => 'ข้อความเสียง';

  @override
  String get teamEmptyText => 'เพื่อนร่วมงานและสถานะของพวกเขาจะแสดงที่นี่';

  @override
  String get teamEmptyTitle => 'ไม่มีเพื่อนร่วมงานที่จะแสดง';

  @override
  String get themeDark => 'มืด';

  @override
  String get themeLight => 'สว่าง';

  @override
  String get username => 'ชื่อผู้ใช้';

  @override
  String get voicemailEmptyText => 'ข้อความถึงคุณและกล่องข้อความที่คุณฟังได้จะแสดงที่นี่';

  @override
  String get voicemailEmptyTitle => 'ไม่มีข้อความ';
}
