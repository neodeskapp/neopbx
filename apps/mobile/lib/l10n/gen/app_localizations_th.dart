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
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'แนบไฟล์';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'ไม่มีกล้องบนอุปกรณ์นี้';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'เลือกไฟล์';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'เลือกรูปภาพ';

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
  String get chatDeliveryDelivered => 'ส่งถึงแล้ว';

  @override
  String get chatDeliveryFailed => 'ส่งไม่ถึง';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'ส่งแล้ว';

  @override
  String get chatDepartment => 'แผนก';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'ฉบับร่าง: $text';
  }

  @override
  String get chatEdit => 'แก้ไข';

  @override
  String get chatEdited => 'แก้ไขแล้ว';

  @override
  String get chatEditing => 'Editing your message';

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
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'แนบได้สูงสุด $max ไฟล์ต่อข้อความ';
  }

  @override
  String get chatForbidden => 'คุณไม่มีสิทธิ์ดำเนินการนี้';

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
  String get chatLinkOpenFailed => 'ไม่สามารถเปิดลิงก์ได้';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'โหลดข้อความเก่า';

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
  String get chatMembers => 'สมาชิก';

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
  String get chatMessageDeleted => 'ข้อความนี้ถูกลบแล้ว';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'ข้อความ';

  @override
  String get chatMute => 'ปิดเสียง';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'การสนทนาใหม่';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'ข้อความใหม่';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'การสนทนาใหม่';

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
  String get chatNotificationChannel => 'ข้อความแชท';

  @override
  String get chatNotificationReply => 'ตอบกลับ';

  @override
  String get chatNotificationReplyHint => 'เขียนคำตอบ';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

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
  String get chatPeopleFailed => 'The people could not be loaded.';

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
  String get chatReopen => 'เปิดอีกครั้ง';

  @override
  String get chatReply => 'ตอบกลับ';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'ลองอีกครั้ง';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'บันทึกไฟล์';

  @override
  String get chatSearchConversations => 'ค้นหาการสนทนา';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'เห็นแล้ว';

  @override
  String get chatSend => 'ส่ง';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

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
  String get chatStart => 'เริ่ม';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'รับเรื่องแล้ว';

  @override
  String get chatStateClosed => 'ปิดแล้ว';

  @override
  String get chatStateWaiting => 'รออยู่';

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
  String get chatTake => 'รับเรื่อง';

  @override
  String get chatTakePhoto => 'ถ่ายรูป';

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
  String get chatUnmute => 'เปิดเสียง';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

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
    return '$name (you)';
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
