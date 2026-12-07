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
  String get callControls => 'عناصر التحكم في المكالمة';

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
  String get callWeakDelay => 'اتصال ضعيف: يصل صوتك متأخرًا';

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
  String get chatEmptyText => 'تظهر هنا الدردشات مع زملائك والرسائل من الخارج.';

  @override
  String get chatEmptyTitle => 'لا محادثات بعد';

  @override
  String get close => 'يغلق';

  @override
  String get commonBack => 'رجوع';

  @override
  String get commonContinue => 'متابعة';

  @override
  String get commonCopied => 'تم النسخ إلى الحافظة';

  @override
  String get commonDone => 'تم';

  @override
  String get commonNobodyMatches => 'لا أحد يطابق.';

  @override
  String get commonRefresh => 'تحديث';

  @override
  String get commonRetry => 'حاول مرة أخرى';

  @override
  String get commonToday => 'اليوم';

  @override
  String get commonYesterday => 'أمس';

  @override
  String get contactKindFax => 'فاكس';

  @override
  String get contactKindHome => 'المنزل';

  @override
  String get contactKindMobile => 'الجوال';

  @override
  String get contactKindOther => 'آخر';

  @override
  String get contactKindWork => 'العمل';

  @override
  String get decline => 'رفض';

  @override
  String get deleteLabel => 'حذف';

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
  String get mute => 'كتم الصوت';

  @override
  String get password => 'كلمة المرور';

  @override
  String get queuesActionFailed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get queuesEndBreak => 'إنهاء الاستراحة';

  @override
  String get queuesLogInAll => 'تسجيل الدخول في الكل';

  @override
  String get queuesLogOutAll => 'تسجيل الخروج من الكل';

  @override
  String get queuesLoggedIn => 'مسجّل الدخول';

  @override
  String queuesLoggedInTo(String name) {
    return 'مسجّل الدخول في $name';
  }

  @override
  String get queuesMineFailed => 'تعذّر تحميل طوابيرك.';

  @override
  String get queuesOnBreakSince => 'في استراحة منذ';

  @override
  String get queuesStateAvailable => 'متاح';

  @override
  String get queuesStateBusy => 'في مكالمة';

  @override
  String get queuesStateLoggedOut => 'مسجّل الخروج';

  @override
  String get queuesStateOnBreak => 'في استراحة';

  @override
  String get queuesStateRinging => 'يرنّ';

  @override
  String get queuesStateWrapUp => 'إنهاء المهام';

  @override
  String get queuesTakeBreak => 'أخذ استراحة';

  @override
  String get queuesTitle => 'طوابيري';

  @override
  String get readOnlyPage => 'يمكنك عرض هذه الصفحة دون تغييرها.';

  @override
  String get recentAddContact => 'إضافة إلى جهات الاتصال';

  @override
  String get recentAll => 'الكل';

  @override
  String get recentCallBack => 'معاودة الاتصال';

  @override
  String get recentContactsDenied => 'اسمح بالوصول إلى جهات الاتصال في إعدادات الهاتف لحفظ هذا الرقم.';

  @override
  String get recentCopyNumber => 'نسخ الرقم';

  @override
  String get recentDetailFailed => 'تعذّر تحميل تفاصيل المكالمة.';

  @override
  String get recentEarpiece => 'سماعة الأذن';

  @override
  String get recentElsewhere => 'ردّ عليها شخص آخر';

  @override
  String get recentEmptyIncoming => 'لا مكالمات واردة.';

  @override
  String get recentEmptyMissed => 'لا مكالمات فائتة.';

  @override
  String get recentEmptyOutgoing => 'لا مكالمات صادرة.';

  @override
  String get recentEmptyText => 'تظهر هنا المكالمات التي تجريها وتتلقاها على أي من أجهزتك.';

  @override
  String get recentEmptyTitle => 'لا مكالمات بعد';

  @override
  String get recentFactCall => 'المكالمة';

  @override
  String get recentFactDevice => 'الجهاز';

  @override
  String get recentFactLength => 'المدة';

  @override
  String get recentFactLine => 'الخط';

  @override
  String get recentFactQuality => 'الجودة';

  @override
  String get recentFactQueue => 'قائمة الانتظار';

  @override
  String get recentFactWhen => 'متى';

  @override
  String get recentHiddenNumber => 'رقم مخفي';

  @override
  String get recentIncoming => 'واردة';

  @override
  String recentKindIncoming(String number) {
    return 'واردة، $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'واردة على $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'فائتة، $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'صادرة، $number';
  }

  @override
  String get recentLoadFailed => 'تعذر تحميل المكالمات.';

  @override
  String get recentLoadMore => 'تحميل المزيد';

  @override
  String get recentMissed => 'فائتة';

  @override
  String get recentNoExtension => 'لا يحتوي حسابك على تحويلة بعد.';

  @override
  String get recentOpenDialPad => 'فتح لوحة الاتصال';

  @override
  String get recentOutgoing => 'صادرة';

  @override
  String get recentPause => 'إيقاف مؤقت';

  @override
  String get recentPlay => 'تشغيل';

  @override
  String get recentPlayerFailed => 'تعذر تشغيل الصوت.';

  @override
  String get recentPosition => 'الموضع';

  @override
  String get recentRecordingForbidden => 'لا يمكنك الاستماع إلى التسجيلات على هذا الخادم.';

  @override
  String get recentRecordingProcessing => 'جار تجهيز التسجيل.';

  @override
  String get recentRecordingTitle => 'تسجيل';

  @override
  String get recentSavedContact => 'تم الحفظ في جهات الاتصال';

  @override
  String recentSpeakerChannel(String channel) {
    return 'المتحدث $channel';
  }

  @override
  String get recentSummaryTitle => 'الملخص';

  @override
  String get recentTranscribe => 'تفريغ';

  @override
  String get recentTranscriptLoadFailed => 'تعذّر تحميل النص المفرغ.';

  @override
  String get recentTranscriptNone => 'لا يوجد نص مفرغ.';

  @override
  String get recentTranscriptPending => 'يجري إنشاء النص المفرغ.';

  @override
  String get recentTranscriptSilent => 'لم يتحدث فيه أحد.';

  @override
  String get recentTranscriptTitle => 'النص المفرغ';

  @override
  String get record => 'تسجيل';

  @override
  String get recoveryCode => 'رمز الاسترداد';

  @override
  String get refresh => 'تحديث';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get save => 'حفظ';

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
  String get speechMakeTranscript => 'تفريغ';

  @override
  String get speechMakeTranscriptAgain => 'التفريغ مرة أخرى';

  @override
  String get speechSummaryPending => 'يجري كتابة الملخص.';

  @override
  String get speechSummaryTitle => 'الملخص';

  @override
  String speechTranscriptFailed(String reason) {
    return 'لا يوجد نص مفرغ: $reason';
  }

  @override
  String get speechTranscriptPending => 'يجري إنشاء النص المفرغ.';

  @override
  String get speechTranscriptSilent => 'لم يتحدث فيه أحد.';

  @override
  String get speechTranscriptTitle => 'النص المفرغ';

  @override
  String get statusActive => 'نشط';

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
  String get stop => 'إيقاف';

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
  String tabsRecentCount(String count) {
    return 'الأخيرة ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'الأخيرة، $count فائتة';
  }

  @override
  String get tabsTeam => 'الفريق';

  @override
  String get tabsVoicemail => 'البريد الصوتي';

  @override
  String get teamAllDepartments => 'كل الأقسام';

  @override
  String get teamChatAction => 'الدردشة';

  @override
  String get teamDepartment => 'القسم';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department، تحويلة $number';
  }

  @override
  String get teamEmptyText => 'يظهر هنا زملاؤك وحالاتهم.';

  @override
  String get teamEmptyTitle => 'لا زملاء لعرضهم';

  @override
  String get teamEveryone => 'الجميع';

  @override
  String teamExtensionLine(String number) {
    return 'تحويلة $number';
  }

  @override
  String get teamFavourite => 'مفضل';

  @override
  String get teamFavouriteFailed => 'تعذر حفظ المفضلة. حاول مرة أخرى.';

  @override
  String get teamFavourites => 'المفضلة';

  @override
  String get teamFavouritesOnly => 'إظهار المفضلة فقط';

  @override
  String get teamLoadFailed => 'تعذر تحميل الزملاء.';

  @override
  String get teamNobodyMatches => 'لا يوجد أحد في الفريق يطابق البحث.';

  @override
  String get teamNumbers => 'الأرقام';

  @override
  String get teamPresenceOffline => 'غير متصل';

  @override
  String get teamPresenceOnCall => 'في مكالمة';

  @override
  String get teamPresenceOnHold => 'قيد الانتظار';

  @override
  String get teamPresenceRinging => 'يرن';

  @override
  String get teamQueueBreak => 'في استراحة';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state، لا أحد ينتظر';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state، $count في الانتظار';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active من $total نشطة';
  }

  @override
  String get teamSearch => 'البحث في الفريق';

  @override
  String get teamStatusCustom1 => 'الغداء';

  @override
  String get teamStatusCustom2 => 'رحلة عمل';

  @override
  String get teamStatusNote => 'الحالة';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get today => 'اليوم';

  @override
  String get undo => 'تراجع';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get voicemailAccessDenied => 'ليس لديك إذن لعرض صندوق البريد الصوتي هذا أو تغييره.';

  @override
  String get voicemailActionFailed => 'لم ينجح ذلك. حاول مرة أخرى.';

  @override
  String get voicemailActiveGreeting => 'التحية النشطة';

  @override
  String get voicemailAudioFailed => 'تعذر تشغيل التسجيل. حاول مرة أخرى.';

  @override
  String get voicemailAudioOutput => 'مخرج الصوت';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'مخرج الصوت: $output';
  }

  @override
  String get voicemailBluetooth => 'بلوتوث';

  @override
  String get voicemailBoxOff => 'متوقف: لا يمكن للمتصلين ترك رسائل';

  @override
  String get voicemailBoxPicker => 'صندوق البريد الصوتي';

  @override
  String get voicemailCallBack => 'معاودة الاتصال';

  @override
  String get voicemailChatUnavailable => 'تعذر فتح المحادثة مع هذا الزميل.';

  @override
  String get voicemailColCaller => 'المتصل';

  @override
  String get voicemailColLength => 'المدة';

  @override
  String get voicemailColReceived => 'وقت الاستلام';

  @override
  String get voicemailDelete => 'حذف الرسالة';

  @override
  String get voicemailDeletedDone => 'تم حذف الرسالة.';

  @override
  String get voicemailDeliveryAttach => 'بريد مع التسجيل';

  @override
  String get voicemailDeliveryAttachDelete => 'بريد مع التسجيل، ثم حذفه';

  @override
  String get voicemailDeliveryNone => 'بدون بريد';

  @override
  String get voicemailDeliveryNotify => 'بريد مع رابط';

  @override
  String get voicemailEarpiece => 'سماعة الأذن';

  @override
  String get voicemailEmptyFiltered => 'لا توجد رسالة تطابق عامل التصفية.';

  @override
  String get voicemailEmptyText => 'تظهر هنا الرسائل الموجهة إليك وصناديق البريد التي يحق لك سماعها.';

  @override
  String get voicemailEmptyTitle => 'لا رسائل';

  @override
  String get voicemailFilterAll => 'الكل';

  @override
  String get voicemailFilterHeard => 'تم الاستماع إليها';

  @override
  String get voicemailFilterNew => 'جديدة';

  @override
  String get voicemailForward => 'إعادة توجيه';

  @override
  String get voicemailForwardHint => 'يحصل الصندوق على نسخة؛ ويحتفظ هذا الصندوق بالرسالة.';

  @override
  String get voicemailForwardPick => 'اختر صندوق بريد صوتي';

  @override
  String get voicemailForwardTitle => 'إعادة توجيه الرسالة';

  @override
  String voicemailForwardedDone(String box) {
    return 'أُرسلت نسخة إلى $box.';
  }

  @override
  String get voicemailGreetingBusy => 'في مكالمة';

  @override
  String get voicemailGreetingBusyHint => 'تُشغَّل وأنت في مكالمة أخرى.';

  @override
  String get voicemailGreetingByPhone => 'مسجلة بالهاتف';

  @override
  String get voicemailGreetingDefault => 'الإعلان الافتراضي';

  @override
  String get voicemailGreetingDelete => 'حذف التحية';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'هل تريد حذف التحية $greeting؟ سيُشغَّل الإعلان الافتراضي مرة أخرى.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'هل تريد حذف هذه التحية؟';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'تم حذف التحية $greeting.';
  }

  @override
  String get voicemailGreetingName => 'اسمك';

  @override
  String get voicemailGreetingNameHint => 'يُقال في الإعلان الافتراضي بدلًا من الرقم.';

  @override
  String get voicemailGreetingTemporary => 'مؤقتة';

  @override
  String get voicemailGreetingTemporaryHint => 'تُشغَّل بدلًا من الأخريات ما دامت مفعّلة، مثلًا في العطلة.';

  @override
  String get voicemailGreetingUnavailable => 'غير متاح';

  @override
  String get voicemailGreetingUnavailableHint => 'تُشغَّل عندما لا يرد أحد أو لا يكون أي هاتف متصلًا.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'تم حفظ التحية $greeting.';
  }

  @override
  String get voicemailGreetingUploadedState => 'مرفوعة';

  @override
  String get voicemailGreetingsFailed => 'تعذر تحميل التحيات.';

  @override
  String get voicemailGreetingsIntro => 'يسمع المتصلون تحية قبل النغمة. بدون تحية خاصة بك يُشغَّل الإعلان الافتراضي.';

  @override
  String get voicemailGroupAdmin => 'صندوق البريد الصوتي';

  @override
  String get voicemailGroupMenu => 'قائمة الاتصال';

  @override
  String get voicemailGroupMenuDesc =>
      'اطلب *97 على هاتف، أو اتصل من الخارج وأدخل صندوق البريد الصوتي ورمز PIN الخاص به.';

  @override
  String get voicemailGroupTemporary => 'التحية المؤقتة';

  @override
  String get voicemailHeadphones => 'سماعات الرأس';

  @override
  String get voicemailLanguageDe => 'الألمانية';

  @override
  String get voicemailLanguageDefault => 'مثل القسم';

  @override
  String get voicemailLanguageEn => 'الإنجليزية';

  @override
  String get voicemailListFailed => 'تعذر تحميل الرسائل.';

  @override
  String get voicemailListen => 'استماع';

  @override
  String get voicemailLoadFailed => 'تعذر تحميل صناديق بريدك الصوتي.';

  @override
  String get voicemailLoadMore => 'عرض المزيد';

  @override
  String get voicemailLockedUntil => 'مقفل بعد رموز PIN خاطئة حتى';

  @override
  String get voicemailMailAddressInvalid => 'أدخل عنوان بريد إلكتروني صالحًا أو اتركه فارغًا.';

  @override
  String get voicemailMarkHeard => 'وضع علامة تم الاستماع';

  @override
  String get voicemailMarkNew => 'وضع علامة جديدة';

  @override
  String get voicemailMicDeniedText =>
      'يحتاج NeoPBX إلى الميكروفون لتسجيل تحية. فعّل الميكروفون لتطبيق NeoPBX في إعدادات الهاتف ثم حاول مرة أخرى.';

  @override
  String voicemailNewCount(String count) {
    return '$count جديدة';
  }

  @override
  String get voicemailNoBox => 'ليس لحسابك تحويلة، لذا ليس له صندوق بريد صوتي.';

  @override
  String get voicemailNoForwardTargets => 'لا يوجد صندوق بريد صوتي آخر متاح لإعادة التوجيه إليه.';

  @override
  String get voicemailPause => 'إيقاف مؤقت';

  @override
  String get voicemailPinAgain => 'رمز PIN نفسه مرة أخرى';

  @override
  String get voicemailPinChange => 'تغيير رمز PIN…';

  @override
  String get voicemailPinChoose => 'اختيار رمز PIN…';

  @override
  String get voicemailPinInvalid => 'أدخل من 4 إلى 12 رقمًا.';

  @override
  String get voicemailPinMismatch => 'رمزا PIN غير متطابقين.';

  @override
  String get voicemailPinNew => 'رمز PIN جديد';

  @override
  String get voicemailPinRules =>
      'أرقام فقط، أربعة على الأقل. تُرفض الأرقام المكررة والتسلسلات مثل 1234 ورقم التحويلة.';

  @override
  String get voicemailPinSave => 'حفظ رمز PIN';

  @override
  String get voicemailPinSaved => 'تم حفظ رمز PIN.';

  @override
  String get voicemailPinSetHelp => 'لصندوق البريد الصوتي رمز PIN.';

  @override
  String get voicemailPinUnsetHelp => 'بدون رمز PIN لا يُفتح الصندوق إلا من هواتفه.';

  @override
  String get voicemailPlay => 'تشغيل';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'سرعة التشغيل: $speed';
  }

  @override
  String get voicemailRecordAgain => 'تسجيل مرة أخرى';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'تسجيل $greeting';
  }

  @override
  String get voicemailRecording => 'جارٍ التسجيل';

  @override
  String get voicemailScrubPosition => 'الموضع في الرسالة';

  @override
  String get voicemailSelectMessage => 'اختر رسالة للاستماع وقراءة النص.';

  @override
  String get voicemailSetDelivery => 'بريد عن الرسائل الجديدة';

  @override
  String get voicemailSetDeliveryHelp => 'يُرسل إلى العنوان أدناه، وإلا إلى عنوان الحساب.';

  @override
  String get voicemailSetEnabled => 'يمكن للمتصلين ترك رسائل';

  @override
  String get voicemailSetEnabledHelp => 'متوقف: لا يصل أحد إلى الصندوق ويبقى مصباح الرسائل مطفأً.';

  @override
  String get voicemailSetLanguage => 'لغة الإعلانات';

  @override
  String get voicemailSetLanguageHelp => 'ما يسمعه المتصلون وقائمة الاتصال.';

  @override
  String get voicemailSetLocked => 'القفل';

  @override
  String get voicemailSetMailAddress => 'عنوان البريد';

  @override
  String get voicemailSetMailAddressHelp => 'فارغ: عنوان حسابك.';

  @override
  String get voicemailSetPin => 'رمز PIN';

  @override
  String get voicemailSetPlayCallerId => 'قل من اتصل قبل الرسالة';

  @override
  String get voicemailSetPlayReceivedAt => 'قل متى وصلت الرسالة';

  @override
  String get voicemailSetSkipPin => 'بدون رمز PIN من هواتفي';

  @override
  String get voicemailSetSkipPinHelp => 'طلب *97 على أحد أجهزتك يفتح الصندوق فورًا.';

  @override
  String get voicemailSetTakeUnanswered => 'استقبال المكالمات التي لا يرد عليها أحد';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'عندما لا تأخذ أي قاعدة تحويل مكالمةً لم يُرد عليها أو مشغولة أو لم تجد هاتفًا، تنتهي هنا.';

  @override
  String get voicemailSetTemporary => 'تشغيل التحية المؤقتة';

  @override
  String get voicemailSetTemporaryHelp => 'يسمعها المتصلون بدلًا من التحيات الأخرى.';

  @override
  String get voicemailSetTemporaryMissing => 'سجّل أو ارفع تحية مؤقتة أولًا.';

  @override
  String get voicemailSettingsSaved => 'تم حفظ إعدادات صندوق البريد الصوتي.';

  @override
  String get voicemailStateHeard => 'تم الاستماع';

  @override
  String get voicemailStateNew => 'جديدة';

  @override
  String get voicemailTabGreetings => 'التحيات';

  @override
  String voicemailTabNewLabel(String count) {
    return 'البريد الصوتي، $count جديدة';
  }

  @override
  String get voicemailTabSettings => 'الإعدادات';

  @override
  String get voicemailUnknownCaller => 'متصل غير معروف';

  @override
  String get voicemailUnlock => 'إنهاء القفل';

  @override
  String get voicemailUnlocked => 'انتهى القفل.';

  @override
  String get yesterday => 'أمس';
}
