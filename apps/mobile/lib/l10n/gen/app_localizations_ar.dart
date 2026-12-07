// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get addAddress => 'العنوان';

  @override
  String get addChecking => 'جارٍ التحقق من العنوان';

  @override
  String get addErrorCertificate => 'شهادة هذا العنوان غير صالحة، لذلك لا يتصل التطبيق.';

  @override
  String get addErrorEmpty => 'اكتب العنوان أولًا.';

  @override
  String get addErrorHttp => 'يتصل التطبيق عبر https فقط.';

  @override
  String get addErrorInvalid => 'هذا ليس عنوانًا. اكتبه مثل pbx.example.com.';

  @override
  String get addErrorNetwork => 'تعذّر الوصول إلى العنوان. تحقّق منه ومن الاتصال.';

  @override
  String get addErrorNotNeopbx => 'لا يجيب أي NeoPBX على هذا العنوان.';

  @override
  String get addText => 'اكتب عنوان نظام الهاتف الخاص بك. يمكن لمسؤولك أن يخبرك به.';

  @override
  String get answer => 'رد';

  @override
  String get askFirst => 'اسأل أولًا';

  @override
  String get audio => 'الصوت';

  @override
  String get backToCall => 'العودة إلى المكالمة';

  @override
  String get barSettings => 'الإعدادات';

  @override
  String barSystem(String name) {
    return 'نظام الهاتف: $name. تبديل';
  }

  @override
  String get call => 'اتصال';

  @override
  String get callAddNow => 'إضافة إلى المكالمة';

  @override
  String get callAddPerson => 'إضافة شخص';

  @override
  String get callAddTitle => 'إضافة شخص إلى المكالمة';

  @override
  String callCalledYou(String number) {
    return 'اتصل بك من $number';
  }

  @override
  String get callControls => 'أزرار المكالمة';

  @override
  String get callFindColleague => 'البحث عن زميل';

  @override
  String get callGood => 'اتصال جيد';

  @override
  String get callHangUp => 'إنهاء المكالمة';

  @override
  String callHeldRow(String name) {
    return '$name، في الانتظار. الانتقال إلى هذه المكالمة';
  }

  @override
  String get callHereNow => 'هذه المكالمة هنا الآن';

  @override
  String get callHoldAnswer => 'وضع في الانتظار والرد';

  @override
  String callIncomingFrom(String name) {
    return 'مكالمة واردة من $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'وارد على $line';
  }

  @override
  String get callJoin => 'دمج';

  @override
  String get callMicOpen => 'فتح إعدادات الهاتف';

  @override
  String get callMicText =>
      'يحتاج NeoPBX إلى الميكروفون لإجراء المكالمات وتلقيها. فعّل الميكروفون لـ NeoPBX في إعدادات الهاتف، ثم عُد.';

  @override
  String get callMicTitle => 'السماح بالميكروفون';

  @override
  String get callMove => 'نقل هذه المكالمة';

  @override
  String get callMoveBack => 'إعادتها إلى هذا الهاتف';

  @override
  String get callMoveCall => 'نقل المكالمة';

  @override
  String get callNoise => 'كتم الضوضاء';

  @override
  String callNowOn(String device) {
    return 'الآن على $device';
  }

  @override
  String callOnHold(String time) {
    return 'في الانتظار $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'على $line من $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'جارٍ إعادة الاتصال، $seconds ث';
  }

  @override
  String get callReply => 'الرد برسالة';

  @override
  String get callReplyBusy => 'أنا في مكالمة أخرى. يُرجى ترك رسالة.';

  @override
  String get callReplyChat => 'هل يمكنك أن ترسل لي رسالة دردشة؟';

  @override
  String get callReplyLater => 'سأتصل بك خلال بضع دقائق.';

  @override
  String get callReplyOwn => 'أو اكتب ردك';

  @override
  String get callReplySend => 'إرسال ورفض';

  @override
  String callReplyTitle(String name) {
    return 'الرد على $name';
  }

  @override
  String get callResume => 'استئناف';

  @override
  String get callSecondCall => 'مكالمة ثانية';

  @override
  String get callSendNow => 'تحويل الآن';

  @override
  String get callSendVoicemail => 'إرسال إلى البريد الصوتي';

  @override
  String get callSwap => 'تبديل';

  @override
  String get callTonesSent => 'النغمات المرسلة';

  @override
  String get callTransfer => 'تحويل';

  @override
  String callTransferTitle(String name) {
    return 'تحويل $name';
  }

  @override
  String get callVideo => 'فيديو';

  @override
  String get callWeak => 'اتصال ضعيف';

  @override
  String get callWeakNote => 'اتصال ضعيف: شبكتك تفقد الصوت';

  @override
  String callWith(String name) {
    return 'مكالمة مع $name';
  }

  @override
  String callYouCalled(String number) {
    return 'اتصلت بـ $number';
  }

  @override
  String get cancel => 'يلغي';

  @override
  String get chatActionFailed => 'تعذّر تنفيذ الإجراء. حاول مرة أخرى.';

  @override
  String get chatAddMember => 'إضافة';

  @override
  String get chatAddPeople => 'إضافة أشخاص';

  @override
  String get chatAttach => 'إرفاق ملفات';

  @override
  String get chatAttachedFiles => 'الملفات المرفقة';

  @override
  String get chatBackToList => 'العودة إلى المحادثات';

  @override
  String get chatCameraUnavailable => 'لا تتوفر كاميرا على هذا الجهاز.';

  @override
  String get chatCancelEdit => 'إلغاء التعديل';

  @override
  String get chatCancelReply => 'إلغاء الرد';

  @override
  String get chatChooseFile => 'اختر ملفًا';

  @override
  String get chatChooseMembers => 'اختر الأعضاء';

  @override
  String get chatChoosePerson => 'اختر شخصًا';

  @override
  String get chatChoosePhoto => 'اختر صورة';

  @override
  String get chatClose => 'تحديد كمنجزة';

  @override
  String get chatCloseText => 'تُزال من القوائم المفتوحة. تبدأ أي رسالة جديدة من الشخص محادثة جديدة.';

  @override
  String chatCloseTitle(String title) {
    return 'تحديد $title كمنجزة؟';
  }

  @override
  String get chatClosedDone => 'تم تحديد المحادثة كمنجزة.';

  @override
  String get chatClosedNotice => 'تم إنجاز هذه المحادثة. أعد فتحها للرد.';

  @override
  String get chatContactOptedOut => 'لا يرغب في الرسائل (STOP)';

  @override
  String get chatConversationActions => 'إجراءات المحادثة';

  @override
  String get chatConversations => 'المحادثات';

  @override
  String get chatCopied => 'تم النسخ إلى الحافظة';

  @override
  String get chatCopy => 'نسخ';

  @override
  String get chatDayToday => 'اليوم';

  @override
  String get chatDayYesterday => 'أمس';

  @override
  String get chatDelete => 'حذف';

  @override
  String get chatDeleteMessage => 'حذف الرسالة';

  @override
  String get chatDeleteMessageText => 'يرى الجميع في المحادثة أن رسالة حُذفت. يُحذف نصها وملفاتها.';

  @override
  String get chatDeleteMessageTitle => 'حذف هذه الرسالة؟';

  @override
  String get chatDeleteText => 'تُحذف جميع رسائل وملفات المحادثة لدى الجميع.';

  @override
  String chatDeleteTitle(String title) {
    return 'حذف $title؟';
  }

  @override
  String get chatDeliveryDelivered => 'تم التسليم';

  @override
  String get chatDeliveryFailed => 'لم تُسلَّم';

  @override
  String get chatDeliveryQueued => 'بانتظار الإرسال';

  @override
  String get chatDeliverySent => 'أُرسلت';

  @override
  String get chatDepartment => 'القسم';

  @override
  String get chatDepartmentConversation => 'الجميع في القسم';

  @override
  String chatDraftPrefix(String text) {
    return 'مسودة: $text';
  }

  @override
  String get chatEdit => 'تعديل';

  @override
  String get chatEdited => 'معدلة';

  @override
  String get chatEditing => 'جارٍ تعديل رسالتك';

  @override
  String get chatEmptyText => 'تظهر هنا الدردشات مع زملائك والرسائل من الخارج.';

  @override
  String get chatEmptyTitle => 'لا محادثات بعد';

  @override
  String get chatExtension => 'التحويلة';

  @override
  String get chatFileOpenFailed => 'تعذر فتح الملف.';

  @override
  String chatFileTooLarge(String max) {
    return 'الملف أكبر من $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'نوع الملف هذا غير مسموح به.';

  @override
  String chatFilesCount(String count) {
    return 'الملفات: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'بحد أقصى $max ملفات لكل رسالة.';
  }

  @override
  String get chatForbidden => 'ليس لديك صلاحية لهذا الإجراء.';

  @override
  String get chatGroupTitle => 'اسم المجموعة';

  @override
  String get chatLeave => 'مغادرة';

  @override
  String get chatLeaveText => 'لن ترى المجموعة ورسائلها بعد الآن.';

  @override
  String chatLeaveTitle(String title) {
    return 'مغادرة $title؟';
  }

  @override
  String get chatLinkOpenFailed => 'تعذر فتح الرابط.';

  @override
  String get chatLoadFailed => 'تعذّر تحميل الدردشة.';

  @override
  String get chatLoadOlder => 'تحميل الرسائل الأقدم';

  @override
  String get chatLoadingConversations => 'جارٍ تحميل المحادثات.';

  @override
  String get chatLoadingMembers => 'جارٍ تحميل الأعضاء.';

  @override
  String get chatLoadingMessages => 'جارٍ تحميل الرسائل.';

  @override
  String get chatLoadingPeople => 'جارٍ تحميل الأشخاص.';

  @override
  String chatLost(String title) {
    return 'لم تعد ترى المحادثة $title.';
  }

  @override
  String get chatMakeAdmin => 'جعله مشرفًا';

  @override
  String get chatMakeMember => 'جعله عضوًا';

  @override
  String get chatMakeOwner => 'تسليم المجموعة';

  @override
  String chatMemberActions(String name) {
    return 'إجراءات $name';
  }

  @override
  String get chatMembers => 'الأعضاء';

  @override
  String chatMembersCount(String count) {
    return 'الأعضاء: $count';
  }

  @override
  String get chatMembersFailed => 'تعذّر تحميل الأعضاء.';

  @override
  String chatMembersTitle(String title) {
    return 'أعضاء $title';
  }

  @override
  String get chatMessageActions => 'إجراءات الرسالة';

  @override
  String get chatMessageDeleted => 'تم حذف هذه الرسالة.';

  @override
  String chatMessageTo(String title) {
    return 'رسالة إلى $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'الرسائل مع $title';
  }

  @override
  String get chatMessagesMatching => 'الرسائل';

  @override
  String get chatMute => 'كتم';

  @override
  String get chatMuted => 'مكتومة. ستتلقى إشعارًا فقط عند ذكرك في رسالة.';

  @override
  String get chatNew => 'محادثة جديدة';

  @override
  String get chatNewDirect => 'شخص واحد';

  @override
  String get chatNewGroup => 'مجموعة';

  @override
  String get chatNewKind => 'محادثة مع';

  @override
  String get chatNewMessage => 'رسالة جديدة';

  @override
  String chatNewMessageFrom(String name) {
    return 'رسالة جديدة من $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'محادثة جديدة';

  @override
  String get chatNoConversation => 'لا توجد محادثة مفتوحة';

  @override
  String get chatNoConversationsFiltered => 'لا توجد محادثة مطابقة.';

  @override
  String get chatNoMembers => 'لا يوجد أعضاء.';

  @override
  String get chatNoMessages => 'لا توجد رسائل بعد. اكتب أول رسالة.';

  @override
  String get chatNoPeople => 'لا يوجد أحد يمكنك الدردشة معه بعد.';

  @override
  String get chatNoPeopleFound => 'لا يوجد شخص مطابق.';

  @override
  String get chatNoPermission => 'ليست لديك صلاحية للقيام بذلك. اطلب ذلك من مسؤول.';

  @override
  String get chatNoSmsNumbers => 'لا يستقبل أي رقم من أرقامك رسائل SMS بعد.';

  @override
  String get chatNotificationChannel => 'رسائل الدردشة';

  @override
  String get chatNotificationReply => 'رد';

  @override
  String get chatNotificationReplyHint => 'اكتب ردًا';

  @override
  String get chatNumbersFailed => 'تعذّر تحميل أرقام SMS.';

  @override
  String get chatOffline => 'غير متصل';

  @override
  String get chatOfflineQueued => 'في انتظار الاتصال';

  @override
  String get chatOnline => 'متصل';

  @override
  String get chatOpen => 'فتح';

  @override
  String get chatOpenFile => 'فتح الملف';

  @override
  String get chatPeopleFailed => 'تعذّر تحميل الأشخاص.';

  @override
  String chatPersonInfo(String name) {
    return 'تفاصيل $name';
  }

  @override
  String get chatPick => 'اختر محادثة من القائمة.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'ردود سريعة';

  @override
  String get chatReadOnlyNotice => 'تولَّ المحادثة للرد.';

  @override
  String chatRemoveFile(String name) {
    return 'إزالة $name';
  }

  @override
  String get chatRemoveMember => 'إزالة';

  @override
  String get chatRemoveMemberText => 'لن يرى المجموعة ورسائلها بعد الآن.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get chatRename => 'إعادة التسمية';

  @override
  String get chatRenameTitle => 'إعادة تسمية المجموعة';

  @override
  String get chatReopen => 'إعادة الفتح';

  @override
  String get chatReply => 'رد';

  @override
  String chatReplyingTo(String name) {
    return 'الرد على $name';
  }

  @override
  String get chatRetry => 'حاول مجددًا';

  @override
  String get chatRoleAdmin => 'مشرف';

  @override
  String get chatRoleMember => 'عضو';

  @override
  String get chatRoleOwner => 'مالك';

  @override
  String get chatSaveEdit => 'حفظ';

  @override
  String get chatSaveFile => 'حفظ الملف';

  @override
  String get chatSearchConversations => 'البحث في المحادثات';

  @override
  String get chatSearchPeople => 'بحث عن أشخاص';

  @override
  String get chatSeen => 'تمت المشاهدة';

  @override
  String get chatSend => 'إرسال';

  @override
  String get chatSendFailed => 'تعذّر إرسال الرسالة.';

  @override
  String get chatSending => 'جارٍ الإرسال';

  @override
  String get chatShowAll => 'الكل';

  @override
  String get chatShowClosed => 'المغلقة';

  @override
  String get chatShowExternal => 'العملاء';

  @override
  String get chatShowLabel => 'عرض';

  @override
  String get chatShowMine => 'محادثاتي';

  @override
  String get chatShowTeam => 'الفريق';

  @override
  String get chatShowWaiting => 'في الانتظار';

  @override
  String get chatSignedOut => 'سجّل الدخول مجددًا لقراءة الرسائل وإرسالها.';

  @override
  String get chatSmsFirstMessage => 'الرسالة الأولى';

  @override
  String get chatSmsFrom => 'الإرسال من';

  @override
  String get chatSmsTo => 'إلى الرقم';

  @override
  String get chatSmsToHint => 'كما تطلب الرقم، مثل 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS إلى $number';
  }

  @override
  String get chatSomeone => 'شخص ما';

  @override
  String get chatStart => 'بدء';

  @override
  String get chatStartFailed => 'تعذّر بدء المحادثة.';

  @override
  String get chatStateActive => 'تم التولي';

  @override
  String get chatStateClosed => 'مغلقة';

  @override
  String get chatStateWaiting => 'في الانتظار';

  @override
  String chatSystemClosed(String name) {
    return 'حدّد $name المحادثة كمنجزة.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'أُغلقت بعد $days يومًا دون رسائل.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return 'يرغب $name في الرسائل مجددًا.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return 'طلب $name عدم إرسال مزيد من الرسائل.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return 'أنشأ $name المجموعة $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return 'أعاد $name تسمية المجموعة إلى $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return 'أضاف $name العضو $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return 'غادر $name المجموعة.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return 'أزال $name العضو $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return 'جعل $name العضو $member مشرفًا.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return 'جعل $name العضو $member عضوًا.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return 'سلّم $name المجموعة إلى $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return 'أعاد $name فتح المحادثة.';
  }

  @override
  String chatSystemTaken(String name) {
    return 'تولّى $name المحادثة.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return 'أعاد $name المحادثة إلى $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return 'سلّم $name المحادثة إلى $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'تولي';

  @override
  String get chatTakePhoto => 'التقاط صورة';

  @override
  String chatTakenBy(String name) {
    return 'مع $name';
  }

  @override
  String chatTooLong(String max) {
    return 'الرسالة أطول من $max حرف.';
  }

  @override
  String get chatTranscriptHint => 'اتركه فارغًا لعدم إرسال بريد.';

  @override
  String get chatTranscriptTo => 'إرسال نسخة المحادثة بالبريد إلى';

  @override
  String get chatTransfer => 'تسليم';

  @override
  String chatTransferBack(String name) {
    return 'العودة إلى $name، حيث يتولاها أول من يرد';
  }

  @override
  String get chatTransferFailed => 'تعذّر تسليم المحادثة.';

  @override
  String chatTransferTitle(String title) {
    return 'تسليم $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'يكتب الآن: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name يكتب.';
  }

  @override
  String get chatUnmute => 'إلغاء الكتم';

  @override
  String get chatUploadFailed => 'تعذّر رفع الملف.';

  @override
  String chatUploading(String percent) {
    return 'جارٍ الرفع، $percent%';
  }

  @override
  String get chatWriteMessage => 'اكتب رسالة';

  @override
  String get chatYou => 'أنت';

  @override
  String chatYouNamed(String name) {
    return '$name (أنت)';
  }

  @override
  String get close => 'يغلق';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonDone => 'تم';

  @override
  String get commonNobodyMatches => 'لا أحد يطابق.';

  @override
  String get decline => 'رفض';

  @override
  String dialCallAgain(String name, String number) {
    return 'الاتصال بـ $name مرة أخرى، $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'اتصال بـ $name';
  }

  @override
  String get dialErase => 'حذف آخر حرف';

  @override
  String dialExtension(String number) {
    return 'التحويلة $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'اتصال، يملأ $name';
  }

  @override
  String get dialHash => 'شباك';

  @override
  String get dialNothingTyped => 'لم يُكتب شيء';

  @override
  String get dialPad => 'لوحة الاتصال';

  @override
  String get dialPlaceholder => 'اكتب اسمًا أو رقمًا';

  @override
  String get dialPlus => 'إضافة علامة زائد';

  @override
  String get dialStar => 'نجمة';

  @override
  String get hold => 'تعليق';

  @override
  String get keypad => 'لوحة المفاتيح';

  @override
  String get microphone => 'الميكروفون';

  @override
  String get mute => 'كتم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get recentEmptyText => 'تظهر هنا المكالمات التي تجريها وتتلقاها على أي من أجهزتك.';

  @override
  String get recentEmptyTitle => 'لا مكالمات بعد';

  @override
  String get recentOpenDialPad => 'فتح لوحة الاتصال';

  @override
  String get record => 'تسجيل';

  @override
  String get recoveryCode => 'رمز الاسترداد';

  @override
  String get settingsAbout => 'حول';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsClose => 'إغلاق الإعدادات';

  @override
  String get settingsGallery => 'معرض المكونات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLicences => 'التراخيص';

  @override
  String get settingsRemove => 'إزالة من هذا الهاتف';

  @override
  String get settingsRemoveText => 'يسجّل التطبيق الخروج وينسى نظام الهاتف هذا. يمكنك إضافته مرة أخرى لاحقًا.';

  @override
  String settingsRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get settingsSameAsPhone => 'مثل الهاتف';

  @override
  String get settingsSignInAgain => 'تسجيل الدخول مرة أخرى';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signInCode => 'الرمز';

  @override
  String get signInCodeText => 'افتح تطبيق المصادقة وأدخل الأرقام الستة التي يعرضها لنظام الهاتف هذا.';

  @override
  String get signInCodeTitle => 'أدخل الرمز';

  @override
  String get signInErrorUnknown => 'حدث خطأ ما. حاول مرة أخرى.';

  @override
  String get signInMustEnrol =>
      'يطلب نظام الهاتف عاملًا ثانيًا أولًا. اضبطه في وحدة التحكم على الويب، ثم سجّل الدخول هنا.';

  @override
  String get signInOtherAddress => 'استخدام عنوان آخر';

  @override
  String signInProvider(String name) {
    return 'تسجيل الدخول عبر $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'لم يكتمل تسجيل الدخول عبر $name.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'لا يستطيع نظام الهاتف هذا بعد تسجيل دخول التطبيق عبر $name. سجّل الدخول بكلمة المرور أو اسأل مسؤولك.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host، NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'تسجيل الدخول إلى $name';
  }

  @override
  String get signInUseAppCode => 'استخدام الرمز من التطبيق';

  @override
  String get signInUseRecovery => 'استخدام رمز استرداد';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get speaker => 'السماعة';

  @override
  String get statusAvailable => 'متاح';

  @override
  String get statusAvailableDetail => 'ترنّ المكالمات على كل أجهزتك';

  @override
  String get statusAway => 'غائب';

  @override
  String get statusAwayDetail => 'تظل المكالمات ترنّ، ويرى الفريق أنك بعيد';

  @override
  String statusChange(String status) {
    return 'حالتك: $status. تغيير الحالة';
  }

  @override
  String get statusDnd => 'عدم الإزعاج';

  @override
  String get statusDndDetail => 'تذهب المكالمات إلى البريد الصوتي';

  @override
  String get statusTitle => 'حالتك';

  @override
  String get systemsAdd => 'إضافة نظام هاتف';

  @override
  String systemsDetail(String name, String number) {
    return '$name، التحويلة $number';
  }

  @override
  String get systemsHeading => 'أنظمة الهاتف';

  @override
  String get systemsSignedOut => 'تم تسجيل الخروج';

  @override
  String get systemsTitle => 'نظام الهاتف';

  @override
  String get tabsChat => 'الدردشة';

  @override
  String get tabsRecent => 'الأخيرة';

  @override
  String get tabsTeam => 'الفريق';

  @override
  String get tabsVoicemail => 'البريد الصوتي';

  @override
  String get teamEmptyText => 'يظهر هنا زملاؤك وحالاتهم.';

  @override
  String get teamEmptyTitle => 'لا زملاء لعرضهم';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get voicemailEmptyText => 'تظهر هنا الرسائل الموجهة إليك وصناديق البريد التي يحق لك سماعها.';

  @override
  String get voicemailEmptyTitle => 'لا رسائل';
}
