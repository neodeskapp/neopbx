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
  String get commonLoading => 'กำลังโหลด...';

  @override
  String get commonNobodyMatches => 'ไม่มีใครตรงกัน';

  @override
  String get commonNone => 'ไม่มี';

  @override
  String get commonOff => 'ปิด';

  @override
  String get commonOn => 'เปิด';

  @override
  String get commonReadOnlyPage => 'คุณดูหน้านี้ได้ แต่เปลี่ยนแปลงไม่ได้';

  @override
  String get commonRefresh => 'รีเฟรช';

  @override
  String get commonRetry => 'ลองอีกครั้ง';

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
  String get errorNetwork => 'เชื่อมต่อเซิร์ฟเวอร์ไม่ได้ ตรวจสอบการเชื่อมต่อแล้วลองอีกครั้ง';

  @override
  String get errorNoPermission => 'คุณไม่มีสิทธิ์ทำสิ่งนี้ โปรดติดต่อผู้ดูแลระบบ';

  @override
  String get errorTryAgain => 'ลองอีกครั้ง';

  @override
  String forwardingAllCallers(String when) {
    return '$when: ผู้โทรทั้งหมด';
  }

  @override
  String get forwardingAllCallersShort => 'ผู้โทรทั้งหมด';

  @override
  String get forwardingBoxUnknown => 'กล่องข้อความเสียงที่คุณมองไม่เห็น';

  @override
  String get forwardingBusyNow => 'ไม่ว่าง';

  @override
  String get forwardingCallerPattern => 'ผู้โทร';

  @override
  String get forwardingCallerPatternHint =>
      'หมายเลข เบอร์ภายใน anonymous หรือตัวเลขที่มี * ข้างหน้าหรือข้างท้าย เว้นว่างสำหรับผู้โทรทั้งหมด';

  @override
  String forwardingCallersLine(String pattern) {
    return 'ผู้โทร: $pattern';
  }

  @override
  String get forwardingChooseBox => 'เลือกกล่องข้อความเสียง';

  @override
  String get forwardingChooseExtension => 'เลือกเบอร์ภายใน';

  @override
  String get forwardingColDays => 'วัน';

  @override
  String get forwardingDaysEvery => 'ทุกวัน';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days $from ถึง $to';
  }

  @override
  String get forwardingDaysWeekdays => 'วันจันทร์ถึงวันศุกร์';

  @override
  String get forwardingDaysWeekend => 'สุดสัปดาห์';

  @override
  String get forwardingDid => 'หมายเลขที่ถูกโทร';

  @override
  String get forwardingDidHint => 'เฉพาะสายที่โทรเข้าหมายเลขนี้ เว้นว่างสำหรับทุกสาย';

  @override
  String forwardingDidLine(String number) {
    return 'ถึง $number';
  }

  @override
  String get forwardingDndNote => 'ห้ามรบกวนไม่ทำให้อุปกรณ์ใดดัง สายจะไปตามกฎด้านล่างหรือสิ้นสุดลง';

  @override
  String get forwardingDuration => 'นานเท่าไร';

  @override
  String get forwardingDurationHint => 'หลังจากนั้นสถานะจะกลับเป็นสถานะก่อนหน้า';

  @override
  String get forwardingDurationNone => 'จนกว่าฉันจะเปลี่ยน';

  @override
  String get forwardingExceptionAdd => 'เพิ่มข้อยกเว้น';

  @override
  String get forwardingExceptionAddTitle => 'เพิ่มข้อยกเว้น';

  @override
  String get forwardingExceptionDelete => 'ลบ';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'ลบข้อยกเว้น $name หรือไม่ สายของข้อยกเว้นนี้จะกลับไปทำตามกฎของสถานะ';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'ลบข้อยกเว้น';

  @override
  String get forwardingExceptionDeleted => 'ลบข้อยกเว้นแล้ว';

  @override
  String get forwardingExceptionDestination => 'สายไปที่ไหน';

  @override
  String get forwardingExceptionEdit => 'แก้ไข';

  @override
  String get forwardingExceptionEditTitle => 'แก้ไขข้อยกเว้น';

  @override
  String get forwardingExceptionName => 'ชื่อ';

  @override
  String get forwardingExceptionNameHint => 'เพื่อให้หาเจออีกครั้ง เช่น สำนักงานฮัมบูร์ก';

  @override
  String get forwardingExceptionSave => 'บันทึกข้อยกเว้น';

  @override
  String get forwardingExceptionSaved => 'บันทึกข้อยกเว้นแล้ว';

  @override
  String get forwardingExceptionUnnamed => 'ไม่มีชื่อ';

  @override
  String get forwardingExceptionsEmpty => 'ไม่มีข้อยกเว้น ทุกสายทำตามกฎของสถานะ';

  @override
  String get forwardingExceptionsNote =>
      'ข้อยกเว้นทำงานก่อนกฎของสถานะตามลำดับนี้ ข้อแรกที่ตรงกับผู้โทร หมายเลข และเวลาจะรับสายไป';

  @override
  String get forwardingExceptionsTitle => 'ข้อยกเว้น';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: ผู้โทรจากภายนอก';
  }

  @override
  String get forwardingFrom => 'ตั้งแต่';

  @override
  String get forwardingHoursInvalid => 'ใส่เวลาทั้งสองหรือไม่ใส่เลย และต้องเป็นเวลาที่ต่างกัน';

  @override
  String get forwardingHoursNote => 'ถ้าไม่เลือกวันหมายถึงทุกวัน ถ้าไม่ใส่เวลาหมายถึงทั้งวัน เวลาเป็นตามเขตเวลาของแผนก';

  @override
  String get forwardingHoursTitle => 'วันและเวลา';

  @override
  String get forwardingIgnoreRingGroups => 'ไม่ต้องให้ฉันดังเมื่อมีสายเข้ากลุ่มเรียก';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: ผู้โทรจากระบบโทรศัพท์นี้';
  }

  @override
  String get forwardingLoadFailed => 'โหลดไม่ได้';

  @override
  String get forwardingMessage => 'ข้อความ';

  @override
  String get forwardingMessageHint => 'คนอื่นจะเห็นข้อความนี้ข้างสถานะของคุณ เช่น กลับมาบ่ายสองโมง';

  @override
  String get forwardingMobileConfirm => 'รับสายบนมือถือด้วยการกด 1';

  @override
  String get forwardingMobileConfirmHint =>
      'มือถือจะได้ยินเสียงสัญญาณและรับสายด้วยการกด 1 ถ้าวอยซ์เมลของมือถือรับสาย จะนับเป็นสายที่ไม่ได้รับ';

  @override
  String get forwardingMobileNumber => 'หมายเลขมือถือ';

  @override
  String get forwardingMobileNumberHint =>
      'หมายเลขที่ มือถือของฉัน โทรไป สายจะออกไปเหมือนสายที่คุณโทรเอง พร้อมการจำกัดการโทรของคุณ';

  @override
  String get forwardingMobileTitle => 'มือถือของฉัน';

  @override
  String get forwardingMultipleCalls => 'รับสายอื่นระหว่างสนทนา';

  @override
  String get forwardingMultipleCallsHint => 'ปิด: ระหว่างที่คุณสนทนา สายใหม่จะทำตามกฎเมื่อไม่ว่าง';

  @override
  String get forwardingNameCustom1 => 'ชื่อของสถานะส่วนตัวแรก';

  @override
  String get forwardingNameCustom2 => 'ชื่อของสถานะส่วนตัวที่สอง';

  @override
  String get forwardingNamesNote => 'ชื่อของคุณสำหรับสถานะส่วนตัวทั้งสอง เว้นว่างเพื่อใช้ชื่อของระบบโทรศัพท์';

  @override
  String get forwardingNamesTitle => 'ชื่อสถานะ';

  @override
  String get forwardingNoExtension =>
      'บัญชีของคุณไม่มีเบอร์ภายใน จึงไม่มีสถานะหรือการโอนสาย ขอเบอร์ภายในจากผู้ดูแลระบบ';

  @override
  String get forwardingPush => 'แจ้งแอปเมื่อมีสายเข้า';

  @override
  String get forwardingQueues => 'คิว';

  @override
  String get forwardingQueuesHint => 'สิ่งที่สถานะนี้ทำกับการลงชื่อเข้าคิวของคุณ';

  @override
  String get forwardingQueuesKeep => 'คงไว้ตามเดิม';

  @override
  String get forwardingQueuesLogIn => 'ลงชื่อเข้าคิวของฉัน';

  @override
  String get forwardingQueuesLogOut => 'ลงชื่อออกจากคิวของฉัน';

  @override
  String get forwardingRingDevices => 'ให้อุปกรณ์ของฉันดัง';

  @override
  String get forwardingRingDevicesHint => 'เมื่อปิด ทุกสายจะไปที่กฎไม่มีผู้รับสายทันที';

  @override
  String get forwardingRingMobile => 'ให้มือถือของฉันดังพร้อมกัน';

  @override
  String get forwardingRingMobileHint => 'ต้องมีหมายเลขมือถือด้านล่าง';

  @override
  String get forwardingRingSeconds => 'เวลาเรียกเข้าเป็นวินาที';

  @override
  String get forwardingRingSecondsHint =>
      'อุปกรณ์ดังนานเท่าไรก่อนนับเป็นสายที่ไม่ได้รับ 0 ใช้เวลาเรียกเข้าของเบอร์ภายใน';

  @override
  String get forwardingRingSecondsInvalid => 'เวลาเรียกเข้าคือ 0 หรือ 5 ถึง 600 วินาที';

  @override
  String get forwardingRulesNote =>
      'เลือกสถานะแล้วกำหนดว่าสายไปที่ไหน ผู้โทรจากระบบโทรศัพท์นี้และจากภายนอกไปคนละที่ได้';

  @override
  String get forwardingRulesTitle => 'การโอนสายตามสถานะ';

  @override
  String get forwardingSameForAll => 'เหมือนกันสำหรับผู้โทรทั้งหมด';

  @override
  String get forwardingSave => 'บันทึกการโอนสาย';

  @override
  String get forwardingSaveFailed => 'บันทึกการโอนสายไม่ได้';

  @override
  String get forwardingSaved => 'บันทึกการโอนสายแล้ว';

  @override
  String get forwardingSendTo => 'ส่งสายไปที่';

  @override
  String get forwardingStatusCustom1 => 'พักกลางวัน';

  @override
  String get forwardingStatusCustom2 => 'เดินทางไปทำงาน';

  @override
  String get forwardingTargetBusy => 'สัญญาณสายไม่ว่าง';

  @override
  String get forwardingTargetExtension => 'เบอร์ภายในอื่น';

  @override
  String get forwardingTargetExternal => 'หมายเลขภายนอก';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'กฎหนึ่งของ $status ยังไม่มีเบอร์ภายในหรือหมายเลข';
  }

  @override
  String get forwardingTargetMissing => 'เลือกเบอร์ภายในหรือใส่หมายเลข';

  @override
  String get forwardingTargetMyMobile => 'มือถือของฉัน';

  @override
  String get forwardingTargetNone => 'ไม่ส่งต่อ วางสาย';

  @override
  String get forwardingTargetVoicemail => 'ข้อความเสียง';

  @override
  String get forwardingTo => 'ถึง';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'จนถึง $at จากนั้น $status';
  }

  @override
  String get forwardingWhenBusy => 'เมื่อไม่ว่าง';

  @override
  String get forwardingWhenBusyHint => 'เมื่อคุณไม่รับสายเพิ่มหรือปฏิเสธสาย';

  @override
  String get forwardingWhenNoAnswer => 'เมื่อไม่มีผู้รับสาย';

  @override
  String get forwardingWhenNoAnswerHint => 'หลังเวลาเรียกเข้า หรือทันทีเมื่อไม่มีอุปกรณ์ใดดัง';

  @override
  String get forwardingWhenUnregistered => 'เมื่อไม่มีอุปกรณ์ออนไลน์';

  @override
  String get forwardingWhenUnregisteredHint => 'เมื่อไม่มีโทรศัพท์ แอป หรือโทรศัพท์เว็บของคุณลงชื่อเข้าใช้';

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
  String get sessionsEmpty => 'ไม่มีเซสชัน';

  @override
  String get sessionsEnd => 'สิ้นสุด';

  @override
  String get sessionsEndFailed => 'สิ้นสุดเซสชันไม่ได้';

  @override
  String sessionsLastSeen(String time) {
    return 'ใช้งานล่าสุด: $time';
  }

  @override
  String get sessionsLoadFailed => 'โหลดเซสชันไม่ได้';

  @override
  String get sessionsOwnNote => 'ที่ที่บัญชีของคุณลงชื่อเข้าใช้อยู่ตอนนี้';

  @override
  String get sessionsSignOutEverywhere => 'ลงชื่อออกทุกที่…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'ทุกเซสชันของบัญชีคุณจะสิ้นสุด รวมทั้งเซสชันนี้ จากนั้นคุณลงชื่อเข้าใช้ใหม่';

  @override
  String sessionsStartedAt(String date) {
    return 'ลงชื่อเข้าใช้ $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'ลงชื่อเข้าใช้ $date จาก $ip';
  }

  @override
  String get sessionsTitle => 'เซสชัน';

  @override
  String get sessionsUnknownDevice => 'เบราว์เซอร์ที่ไม่รู้จัก';

  @override
  String get settingsAbout => 'เกี่ยวกับ';

  @override
  String get settingsAllowNotifications => 'อนุญาตการแจ้งเตือน';

  @override
  String get settingsAppLock => 'ล็อกแอป';

  @override
  String get settingsAppLock15m => '15 นาที';

  @override
  String get settingsAppLock1m => '1 นาที';

  @override
  String get settingsAppLock30m => '30 นาที';

  @override
  String get settingsAppLock5m => '5 นาที';

  @override
  String get settingsAppLockAfter => 'ล็อกหลังจาก';

  @override
  String get settingsAppLockHint =>
      'ล็อกการเปิดแอปด้วยลายนิ้วมือ ใบหน้า หรือการล็อกหน้าจอของโทรศัพท์ และซ่อนเนื้อหาในตัวสลับแอป สายเรียกเข้าและการแจ้งเตือนยังคงแสดงตามปกติ';

  @override
  String get settingsAppLockImmediately => 'ทันที';

  @override
  String get settingsAppLockUnavailable => 'ตั้งค่าลายนิ้วมือ ปลดล็อกด้วยใบหน้า หรือล็อกหน้าจอในการตั้งค่าโทรศัพท์ก่อน';

  @override
  String get settingsAppLockedReason => 'ปลดล็อก NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX ถูกล็อกอยู่';

  @override
  String get settingsAppUnlock => 'ปลดล็อก';

  @override
  String get settingsAppearance => 'รูปลักษณ์';

  @override
  String get settingsCallWaiting => 'สายซ้อน';

  @override
  String get settingsCallWaitingHint => 'อนุญาตให้สายที่สองดังขณะกำลังคุยสายอยู่';

  @override
  String get settingsCalls => 'การโทร';

  @override
  String get settingsClose => 'ปิดการตั้งค่า';

  @override
  String get settingsDefaultRoute => 'เส้นทางเสียงเริ่มต้น';

  @override
  String get settingsDeviceOffline => 'ออฟไลน์';

  @override
  String get settingsDeviceOnline => 'ออนไลน์';

  @override
  String get settingsDevicesEmpty => 'ไม่มีอุปกรณ์ที่ลงทะเบียน';

  @override
  String get settingsDevicesHeading => 'อุปกรณ์ที่ลงทะเบียน';

  @override
  String get settingsDevicesNoPermission => 'ผู้ดูแลระบบเท่านั้นที่ดูรายการอุปกรณ์ในระบบโทรศัพท์นี้ได้';

  @override
  String get settingsDiagnostics => 'บันทึกข้อมูลวินิจฉัย';

  @override
  String get settingsDiagnosticsFailed => 'ไม่สามารถบันทึกไฟล์ข้อมูลวินิจฉัยได้';

  @override
  String get settingsDiagnosticsHint => 'เขียนไฟล์โดยไม่มีโทเค็น หมายเลขโทรศัพท์ หรือชื่อ';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'บันทึกข้อมูลวินิจฉัยไปที่ $path แล้ว';
  }

  @override
  String get settingsForwarding => 'การโอนสาย';

  @override
  String get settingsForwardingTitle => 'สถานะและการโอนสาย';

  @override
  String get settingsGallery => 'คลังคอมโพเนนต์';

  @override
  String get settingsInputLevel => 'ระดับเสียงเข้า';

  @override
  String get settingsLanguage => 'ภาษา';

  @override
  String get settingsLicences => 'สัญญาอนุญาต';

  @override
  String get settingsLicencesNotices => 'ประกาศของบุคคลที่สาม';

  @override
  String get settingsLicencesPackages => 'แพ็กเกจ';

  @override
  String get settingsMoveDown => 'เลื่อนลง';

  @override
  String get settingsMoveUp => 'เลื่อนขึ้น';

  @override
  String get settingsNoiseDefault => 'เปิดลดเสียงรบกวนเป็นค่าเริ่มต้น';

  @override
  String get settingsNotifications => 'การแจ้งเตือน';

  @override
  String get settingsNotifyCalls => 'สายเรียกเข้า';

  @override
  String get settingsNotifyCallsHint => 'เปิดไว้เสมอเพื่อไม่ให้พลาดสายเรียกเข้า';

  @override
  String get settingsNotifyMessages => 'ข้อความ';

  @override
  String get settingsNotifyMissed => 'สายที่ไม่ได้รับ';

  @override
  String get settingsNotifyPermissionOff => 'ปิดการแจ้งเตือนไว้ในการตั้งค่าโทรศัพท์';

  @override
  String get settingsNotifyVoicemail => 'ข้อความเสียง';

  @override
  String get settingsOpenPhoneSettings => 'เปิดการตั้งค่าโทรศัพท์';

  @override
  String get settingsPermissionDefault => 'ยังไม่ได้ถาม';

  @override
  String get settingsPermissionDenied => 'ถูกบล็อก';

  @override
  String get settingsPermissionGranted => 'อนุญาตแล้ว';

  @override
  String get settingsPhoneCallList => 'แสดงการโทรในรายการโทรของโทรศัพท์';

  @override
  String get settingsPhoneSystemActive => 'แป้นกดโทรออกจากที่นี่';

  @override
  String get settingsPhoneSystemName => 'ชื่อบนโทรศัพท์เครื่องนี้';

  @override
  String get settingsPhoneSystemRename => 'เปลี่ยนชื่อ';

  @override
  String get settingsPhoneSystemRenameTitle => 'เปลี่ยนชื่อระบบโทรศัพท์';

  @override
  String get settingsPlayTone => 'เล่นเสียงเรียกเข้า';

  @override
  String get settingsRemove => 'ลบออกจากโทรศัพท์เครื่องนี้';

  @override
  String get settingsRemoveText => 'แอปจะออกจากระบบและลืมระบบโทรศัพท์นี้ คุณเพิ่มกลับมาได้ในภายหลัง';

  @override
  String settingsRemoveTitle(String name) {
    return 'ลบ $name หรือไม่';
  }

  @override
  String get settingsRingTone => 'เสียงเรียกเข้า';

  @override
  String get settingsRingToneSystem => 'ค่าเริ่มต้นของโทรศัพท์';

  @override
  String get settingsRouteBluetooth => 'บลูทูธหรือชุดหูฟัง';

  @override
  String get settingsRouteEarpiece => 'โทรศัพท์';

  @override
  String get settingsRouteSpeaker => 'ลำโพง';

  @override
  String get settingsRunSetup => 'ตั้งค่าใหม่อีกครั้ง';

  @override
  String get settingsSameAsPhone => 'เหมือนโทรศัพท์';

  @override
  String get settingsSecurity => 'ความปลอดภัย';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: เซิร์ฟเวอร์ $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: ไม่ทราบเวอร์ชัน';
  }

  @override
  String get settingsSessionsAndDevices => 'เซสชันและอุปกรณ์';

  @override
  String get settingsSessionsThisPhone => 'โทรศัพท์เครื่องนี้';

  @override
  String get settingsSignInAgain => 'เข้าสู่ระบบอีกครั้ง';

  @override
  String get settingsSignOutPhone => 'ออกจากระบบบนโทรศัพท์เครื่องนี้';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'คุณจะไม่ได้รับสายจาก $name บนโทรศัพท์เครื่องนี้จนกว่าจะลงชื่อเข้าใช้อีกครั้ง';
  }

  @override
  String get settingsStopTest => 'หยุด';

  @override
  String get settingsTestMic => 'ทดสอบไมโครโฟน';

  @override
  String get settingsTestSpeaker => 'เล่นเสียงทดสอบ';

  @override
  String get settingsTextSize => 'ขนาดข้อความ';

  @override
  String get settingsTextSizeHint => 'ใช้ตามการตั้งค่าขนาดข้อความของโทรศัพท์';

  @override
  String get settingsTitle => 'การตั้งค่า';

  @override
  String get settingsToneBright => 'สดใส';

  @override
  String get settingsToneChord => 'คอร์ด';

  @override
  String get settingsToneClassic => 'คลาสสิก';

  @override
  String get settingsToneSoft => 'นุ่มนวล';

  @override
  String settingsVersion(String version) {
    return 'เวอร์ชัน $version';
  }

  @override
  String get settingsVibration => 'การสั่น';

  @override
  String get setupAudioText => 'ลองพูดอะไรบางอย่าง แถบจะขยับเมื่อไมโครโฟนได้ยินเสียงคุณ';

  @override
  String get setupAudioTitle => 'ทดสอบเสียงของคุณ';

  @override
  String get setupMicAllow => 'อนุญาตไมโครโฟน';

  @override
  String get setupMicAllowed => 'อนุญาตไมโครโฟนแล้ว';

  @override
  String get setupMicText => 'NeoPBX ต้องใช้ไมโครโฟนเพื่อโทรออกและรับสาย เสียงจะถูกส่งเฉพาะขณะอยู่ในสายเท่านั้น';

  @override
  String get setupNotificationsAllowed => 'อนุญาตการแจ้งเตือนแล้ว';

  @override
  String get setupNotificationsText => 'NeoPBX ใช้การแจ้งเตือนเพื่อแจ้งสายเรียกเข้า ข้อความ และข้อความเสียง';

  @override
  String get setupPlayTestSound => 'เล่นเสียงทดสอบ';

  @override
  String get setupSkip => 'ข้าม';

  @override
  String get setupStart => 'เริ่มต้น';

  @override
  String setupStep(String current, String total) {
    return 'ขั้นตอนที่ $current จาก $total';
  }

  @override
  String get setupSystemText => 'การโทรจากแป้นกดจะผ่านระบบโทรศัพท์นี้ คุณสามารถเพิ่มระบบอื่นได้ภายหลังในการตั้งค่า';

  @override
  String get setupSystemTitle => 'เลือกระบบโทรศัพท์ของคุณ';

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
  String get statusClear => 'ล้างสถานะ';

  @override
  String get statusCustomTime => 'เลือกเวลา';

  @override
  String get statusDnd => 'ห้ามรบกวน';

  @override
  String get statusDndDetail => 'สายจะไปที่ข้อความเสียง';

  @override
  String get statusDuration1h => '1 ชั่วโมง';

  @override
  String get statusDuration2h => '2 ชั่วโมง';

  @override
  String get statusDuration30m => '30 นาที';

  @override
  String get statusDuration4h => '4 ชั่วโมง';

  @override
  String get statusDuration8h => '8 ชั่วโมง';

  @override
  String get statusNoRingDetail => 'สายเรียกเข้าจะไม่ดังบนอุปกรณ์ของคุณ';

  @override
  String get statusRevertTo => 'จากนั้นเปลี่ยนกลับเป็น';

  @override
  String get statusSave => 'บันทึก';

  @override
  String get statusTitle => 'สถานะของคุณ';

  @override
  String statusUntilShort(String time) {
    return 'จนถึง $time';
  }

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
