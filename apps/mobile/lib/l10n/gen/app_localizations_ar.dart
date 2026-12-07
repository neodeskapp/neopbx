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
  String get recentQualityFair => 'متوسطة';

  @override
  String get recentQualityGood => 'جيدة';

  @override
  String get recentQualityPoor => 'ضعيفة';

  @override
  String get recentQualityReasonJitter => 'اتصال غير مستقر';

  @override
  String get recentQualityReasonLatency => 'تأخير مرتفع';

  @override
  String get recentQualityReasonNoAudio => 'انقطع الصوت';

  @override
  String get recentQualityReasonPacketLoss => 'فقدان الحزم';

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
  String get teamQueueNoneWaiting => 'لا أحد ينتظر';

  @override
  String teamQueueWaiting(String count) {
    return '$count في الانتظار';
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
  String get username => 'اسم المستخدم';

  @override
  String get voicemailEmptyText => 'تظهر هنا الرسائل الموجهة إليك وصناديق البريد التي يحق لك سماعها.';

  @override
  String get voicemailEmptyTitle => 'لا رسائل';
}
