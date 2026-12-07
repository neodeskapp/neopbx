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
  String get chatEmptyText => 'แชทกับเพื่อนร่วมงานและข้อความจากภายนอกจะแสดงที่นี่';

  @override
  String get chatEmptyTitle => 'ยังไม่มีการสนทนา';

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
  String get deleteLabel => 'ลบ';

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
  String get readOnlyPage => 'คุณดูหน้านี้ได้ แต่เปลี่ยนแปลงไม่ได้';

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
  String get refresh => 'รีเฟรช';

  @override
  String get retry => 'ลองอีกครั้ง';

  @override
  String get save => 'บันทึก';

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
  String get speechMakeTranscript => 'ถอดความ';

  @override
  String get speechMakeTranscriptAgain => 'ถอดความอีกครั้ง';

  @override
  String get speechSummaryPending => 'กำลังเขียนสรุป';

  @override
  String get speechSummaryTitle => 'สรุป';

  @override
  String speechTranscriptFailed(String reason) {
    return 'ไม่มีข้อความถอดความ: $reason';
  }

  @override
  String get speechTranscriptPending => 'กำลังสร้างข้อความถอดความ';

  @override
  String get speechTranscriptSilent => 'ไม่มีใครพูด';

  @override
  String get speechTranscriptTitle => 'ข้อความถอดความ';

  @override
  String get statusActive => 'ใช้งานอยู่';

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
  String get stop => 'หยุด';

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
  String get today => 'วันนี้';

  @override
  String get undo => 'เลิกทำ';

  @override
  String get username => 'ชื่อผู้ใช้';

  @override
  String get voicemailAccessDenied => 'คุณไม่มีสิทธิ์ดูหรือแก้ไขกล่องข้อความเสียงนี้';

  @override
  String get voicemailActionFailed => 'ไม่สำเร็จ ลองอีกครั้ง';

  @override
  String get voicemailActiveGreeting => 'ข้อความทักทายที่ใช้งานอยู่';

  @override
  String get voicemailAudioFailed => 'ไม่สามารถเล่นเสียงบันทึกได้ ลองอีกครั้ง';

  @override
  String get voicemailAudioOutput => 'ช่องทางออกเสียง';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'ช่องทางออกเสียง: $output';
  }

  @override
  String get voicemailBluetooth => 'บลูทูธ';

  @override
  String get voicemailBoxOff => 'ปิด: ผู้โทรฝากข้อความไม่ได้';

  @override
  String get voicemailBoxPicker => 'กล่องข้อความเสียง';

  @override
  String get voicemailCallBack => 'โทรกลับ';

  @override
  String get voicemailChatUnavailable => 'ไม่สามารถเปิดแชทกับเพื่อนร่วมงานคนนี้ได้';

  @override
  String get voicemailColCaller => 'ผู้โทร';

  @override
  String get voicemailColLength => 'ความยาว';

  @override
  String get voicemailColReceived => 'ได้รับเมื่อ';

  @override
  String get voicemailDelete => 'ลบข้อความ';

  @override
  String get voicemailDeletedDone => 'ลบข้อความแล้ว';

  @override
  String get voicemailDeliveryAttach => 'อีเมลพร้อมไฟล์บันทึก';

  @override
  String get voicemailDeliveryAttachDelete => 'อีเมลพร้อมไฟล์บันทึก แล้วลบทิ้ง';

  @override
  String get voicemailDeliveryNone => 'ไม่ส่งอีเมล';

  @override
  String get voicemailDeliveryNotify => 'อีเมลพร้อมลิงก์';

  @override
  String get voicemailEarpiece => 'ลำโพงสนทนา';

  @override
  String get voicemailEmptyFiltered => 'ไม่มีข้อความที่ตรงกับตัวกรอง';

  @override
  String get voicemailEmptyText => 'ข้อความถึงคุณและกล่องข้อความที่คุณฟังได้จะแสดงที่นี่';

  @override
  String get voicemailEmptyTitle => 'ไม่มีข้อความ';

  @override
  String get voicemailFilterAll => 'ทั้งหมด';

  @override
  String get voicemailFilterHeard => 'ฟังแล้ว';

  @override
  String get voicemailFilterNew => 'ใหม่';

  @override
  String get voicemailForward => 'ส่งต่อ';

  @override
  String get voicemailForwardHint => 'กล่องปลายทางได้รับสำเนา กล่องนี้ยังเก็บข้อความไว้';

  @override
  String get voicemailForwardPick => 'เลือกกล่องข้อความเสียง';

  @override
  String get voicemailForwardTitle => 'ส่งต่อข้อความ';

  @override
  String voicemailForwardedDone(String box) {
    return 'ส่งสำเนาไปยัง $box แล้ว';
  }

  @override
  String get voicemailGreetingBusy => 'กำลังสนทนา';

  @override
  String get voicemailGreetingBusyHint => 'เล่นขณะที่คุณอยู่ในสายอื่น';

  @override
  String get voicemailGreetingByPhone => 'บันทึกทางโทรศัพท์';

  @override
  String get voicemailGreetingDefault => 'ข้อความแจ้งเริ่มต้น';

  @override
  String get voicemailGreetingDelete => 'ลบคำทักทาย';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'ลบคำทักทาย $greeting หรือไม่ ข้อความแจ้งเริ่มต้นจะกลับมาเล่นอีกครั้ง';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'ลบคำทักทายนี้หรือไม่';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'ลบคำทักทาย $greeting แล้ว';
  }

  @override
  String get voicemailGreetingName => 'ชื่อของคุณ';

  @override
  String get voicemailGreetingNameHint => 'พูดในข้อความแจ้งเริ่มต้นแทนหมายเลข';

  @override
  String get voicemailGreetingTemporary => 'ชั่วคราว';

  @override
  String get voicemailGreetingTemporaryHint => 'เล่นแทนคำทักทายอื่นตราบที่เปิดอยู่ เช่น ช่วงวันหยุด';

  @override
  String get voicemailGreetingUnavailable => 'ไม่ว่าง';

  @override
  String get voicemailGreetingUnavailableHint => 'เล่นเมื่อไม่มีใครรับสายหรือไม่มีโทรศัพท์ออนไลน์';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'บันทึกคำทักทาย $greeting แล้ว';
  }

  @override
  String get voicemailGreetingUploadedState => 'อัปโหลดแล้ว';

  @override
  String get voicemailGreetingsFailed => 'โหลดคำทักทายไม่ได้';

  @override
  String get voicemailGreetingsIntro =>
      'ผู้โทรจะได้ยินคำทักทายก่อนเสียงสัญญาณ ถ้าไม่มีของคุณเอง จะเล่นข้อความแจ้งเริ่มต้น';

  @override
  String get voicemailGroupAdmin => 'กล่องข้อความเสียง';

  @override
  String get voicemailGroupMenu => 'เมนูโทรเข้า';

  @override
  String get voicemailGroupMenuDesc => 'กด *97 บนโทรศัพท์ หรือโทรเข้าจากภายนอกแล้วป้อนกล่องข้อความเสียงและ PIN';

  @override
  String get voicemailGroupTemporary => 'คำทักทายชั่วคราว';

  @override
  String get voicemailHeadphones => 'หูฟัง';

  @override
  String get voicemailLanguageDe => 'ภาษาเยอรมัน';

  @override
  String get voicemailLanguageDefault => 'ตามแผนก';

  @override
  String get voicemailLanguageEn => 'ภาษาอังกฤษ';

  @override
  String get voicemailListFailed => 'โหลดข้อความไม่ได้';

  @override
  String get voicemailListen => 'ฟัง';

  @override
  String get voicemailLoadFailed => 'โหลดกล่องข้อความเสียงของคุณไม่ได้';

  @override
  String get voicemailLoadMore => 'แสดงเพิ่มเติม';

  @override
  String get voicemailLockedUntil => 'ถูกล็อกเพราะใส่ PIN ผิด จนถึง';

  @override
  String get voicemailMailAddressInvalid => 'ป้อนที่อยู่อีเมลที่ถูกต้องหรือเว้นว่างไว้';

  @override
  String get voicemailMarkHeard => 'ทำเครื่องหมายว่าฟังแล้ว';

  @override
  String get voicemailMarkNew => 'ทำเครื่องหมายว่าใหม่';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX ต้องใช้ไมโครโฟนเพื่อบันทึกข้อความทักทาย เปิดไมโครโฟนสำหรับ NeoPBX ในการตั้งค่าของโทรศัพท์ แล้วลองอีกครั้ง';

  @override
  String voicemailNewCount(String count) {
    return 'ใหม่ $count';
  }

  @override
  String get voicemailNoBox => 'บัญชีของคุณไม่มีหมายเลขภายใน จึงไม่มีกล่องข้อความเสียง';

  @override
  String get voicemailNoForwardTargets => 'ไม่มีกล่องข้อความเสียงอื่นที่สามารถส่งต่อได้';

  @override
  String get voicemailPause => 'หยุดชั่วคราว';

  @override
  String get voicemailPinAgain => 'PIN เดิมอีกครั้ง';

  @override
  String get voicemailPinChange => 'เปลี่ยน PIN…';

  @override
  String get voicemailPinChoose => 'ตั้ง PIN…';

  @override
  String get voicemailPinInvalid => 'ป้อนตัวเลข 4 ถึง 12 หลัก';

  @override
  String get voicemailPinMismatch => 'PIN ทั้งสองไม่ตรงกัน';

  @override
  String get voicemailPinNew => 'PIN ใหม่';

  @override
  String get voicemailPinRules =>
      'ตัวเลขเท่านั้น อย่างน้อยสี่หลัก ตัวเลขซ้ำ ลำดับอย่าง 1234 และหมายเลขภายในจะถูกปฏิเสธ';

  @override
  String get voicemailPinSave => 'บันทึก PIN';

  @override
  String get voicemailPinSaved => 'บันทึก PIN แล้ว';

  @override
  String get voicemailPinSetHelp => 'กล่องนี้มี PIN';

  @override
  String get voicemailPinUnsetHelp => 'หากไม่มี PIN กล่องจะเปิดได้จากโทรศัพท์ของตัวเองเท่านั้น';

  @override
  String get voicemailPlay => 'เล่น';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'ความเร็วในการเล่น: $speed';
  }

  @override
  String get voicemailRecordAgain => 'บันทึกอีกครั้ง';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'บันทึก$greeting';
  }

  @override
  String get voicemailRecording => 'กำลังบันทึก';

  @override
  String get voicemailScrubPosition => 'ตำแหน่งในข้อความ';

  @override
  String get voicemailSelectMessage => 'เลือกข้อความเพื่อฟังและอ่านคำถอดเสียง';

  @override
  String get voicemailSetDelivery => 'อีเมลเกี่ยวกับข้อความใหม่';

  @override
  String get voicemailSetDeliveryHelp => 'ส่งไปยังที่อยู่ด้านล่าง หรือที่อยู่ของบัญชีถ้าไม่มี';

  @override
  String get voicemailSetEnabled => 'ผู้โทรฝากข้อความได้';

  @override
  String get voicemailSetEnabledHelp => 'ปิด: ไม่มีใครเข้าถึงกล่องได้ และไฟแจ้งข้อความจะดับอยู่';

  @override
  String get voicemailSetLanguage => 'ภาษาของข้อความแจ้ง';

  @override
  String get voicemailSetLanguageHelp => 'สิ่งที่ผู้โทรและเมนูโทรเข้าได้ยิน';

  @override
  String get voicemailSetLocked => 'การล็อก';

  @override
  String get voicemailSetMailAddress => 'ที่อยู่อีเมล';

  @override
  String get voicemailSetMailAddressHelp => 'ว่าง: ที่อยู่ของบัญชีคุณ';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'บอกว่าใครโทรมาก่อนข้อความ';

  @override
  String get voicemailSetPlayReceivedAt => 'บอกเวลาที่ข้อความเข้ามา';

  @override
  String get voicemailSetSkipPin => 'ไม่ต้องใช้ PIN จากโทรศัพท์ของฉัน';

  @override
  String get voicemailSetSkipPinHelp => 'กด *97 บนอุปกรณ์ของคุณเครื่องใดก็ได้เพื่อเปิดกล่องทันที';

  @override
  String get voicemailSetTakeUnanswered => 'รับสายที่ไม่มีใครรับ';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'เมื่อไม่มีกฎการโอนสายใดรับสายที่ไม่มีคนรับ สายไม่ว่าง หรือไม่พบโทรศัพท์ สายนั้นจะมาสิ้นสุดที่นี่';

  @override
  String get voicemailSetTemporary => 'เล่นคำทักทายชั่วคราว';

  @override
  String get voicemailSetTemporaryHelp => 'ผู้โทรจะได้ยินคำทักทายนี้แทนคำทักทายอื่น';

  @override
  String get voicemailSetTemporaryMissing => 'บันทึกหรืออัปโหลดคำทักทายชั่วคราวก่อน';

  @override
  String get voicemailSettingsSaved => 'บันทึกการตั้งค่ากล่องข้อความเสียงแล้ว';

  @override
  String get voicemailStateHeard => 'ฟังแล้ว';

  @override
  String get voicemailStateNew => 'ใหม่';

  @override
  String get voicemailTabGreetings => 'คำทักทาย';

  @override
  String voicemailTabNewLabel(String count) {
    return 'ข้อความเสียง ใหม่ $count';
  }

  @override
  String get voicemailTabSettings => 'การตั้งค่า';

  @override
  String get voicemailUnknownCaller => 'ผู้โทรที่ไม่ทราบ';

  @override
  String get voicemailUnlock => 'ปลดล็อก';

  @override
  String get voicemailUnlocked => 'ปลดล็อกแล้ว';

  @override
  String get yesterday => 'เมื่อวาน';
}
