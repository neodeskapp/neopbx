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
  String get commonDone => 'تم';

  @override
  String get commonLoading => 'تحميل...';

  @override
  String get commonNobodyMatches => 'لا أحد يطابق.';

  @override
  String get commonNone => 'لا يوجد';

  @override
  String get commonOff => 'معطّل';

  @override
  String get commonOn => 'مفعّل';

  @override
  String get commonReadOnlyPage => 'يمكنك عرض هذه الصفحة دون تغييرها.';

  @override
  String get commonRefresh => 'تحديث';

  @override
  String get commonRetry => 'إعادة المحاولة';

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
  String get errorNetwork => 'تعذّر الوصول إلى الخادم. تحقّق من اتصالك وحاول مرة أخرى.';

  @override
  String get errorNoPermission => 'ليست لديك صلاحية للقيام بذلك. اطلب ذلك من مسؤول.';

  @override
  String get errorTryAgain => 'حاول مرة أخرى';

  @override
  String forwardingAllCallers(String when) {
    return '$when: كل المتصلين';
  }

  @override
  String get forwardingAllCallersShort => 'كل المتصلين';

  @override
  String get forwardingBoxUnknown => 'صندوق بريد صوتي لا يمكنك رؤيته';

  @override
  String get forwardingBusyNow => 'مشغول';

  @override
  String get forwardingCallerPattern => 'المتصلون';

  @override
  String get forwardingCallerPatternHint =>
      'رقم أو تحويلة أو anonymous أو أرقام مع * في البداية أو النهاية. اتركه فارغًا لكل المتصلين.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'المتصلون: $pattern';
  }

  @override
  String get forwardingChooseBox => 'اختر صندوق بريد صوتي';

  @override
  String get forwardingChooseExtension => 'اختر تحويلة';

  @override
  String get forwardingColDays => 'الأيام';

  @override
  String get forwardingDaysEvery => 'كل يوم';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days، من $from إلى $to';
  }

  @override
  String get forwardingDaysWeekdays => 'من الاثنين إلى الجمعة';

  @override
  String get forwardingDaysWeekend => 'عطلة نهاية الأسبوع';

  @override
  String get forwardingDid => 'الرقم المطلوب';

  @override
  String get forwardingDidHint => 'المكالمات إلى هذا الرقم فقط. اتركه فارغًا لكل المكالمات.';

  @override
  String forwardingDidLine(String number) {
    return 'إلى $number';
  }

  @override
  String get forwardingDndNote => 'عدم الإزعاج لا يرن أي جهاز. تذهب المكالمات إلى حيث تقول القواعد أدناه أو تنتهي.';

  @override
  String get forwardingDuration => 'إلى متى';

  @override
  String get forwardingDurationHint => 'بعد هذه المدة تعود الحالة إلى السابقة.';

  @override
  String get forwardingDurationNone => 'حتى أغيّرها';

  @override
  String get forwardingExceptionAdd => 'إضافة استثناء';

  @override
  String get forwardingExceptionAddTitle => 'إضافة استثناء';

  @override
  String get forwardingExceptionDelete => 'حذف';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'حذف الاستثناء $name؟ ستتبع مكالماته قواعد الحالة مرة أخرى.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'حذف الاستثناء';

  @override
  String get forwardingExceptionDeleted => 'تم حذف الاستثناء.';

  @override
  String get forwardingExceptionDestination => 'إلى أين تذهب المكالمات';

  @override
  String get forwardingExceptionEdit => 'تعديل';

  @override
  String get forwardingExceptionEditTitle => 'تعديل الاستثناء';

  @override
  String get forwardingExceptionName => 'الاسم';

  @override
  String get forwardingExceptionNameHint => 'لتجده مرة أخرى، مثل مكتب هامبورغ.';

  @override
  String get forwardingExceptionSave => 'حفظ الاستثناء';

  @override
  String get forwardingExceptionSaved => 'تم حفظ الاستثناء.';

  @override
  String get forwardingExceptionUnnamed => 'بلا اسم';

  @override
  String get forwardingExceptionsEmpty => 'لا توجد استثناءات. كل مكالمة تتبع قواعد الحالة.';

  @override
  String get forwardingExceptionsNote =>
      'تأتي الاستثناءات قبل قواعد الحالة بهذا الترتيب. أول استثناء يطابق المتصل والرقم والوقت يأخذ المكالمة.';

  @override
  String get forwardingExceptionsTitle => 'الاستثناءات';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: المتصلون من الخارج';
  }

  @override
  String get forwardingFrom => 'من';

  @override
  String get forwardingHoursInvalid => 'أدخل الوقتين أو لا تدخل أيًا منهما، ويجب أن يكونا مختلفين.';

  @override
  String get forwardingHoursNote =>
      'بلا أيام يعني كل يوم. بلا أوقات يعني اليوم كله. الأوقات حسب المنطقة الزمنية للقسم.';

  @override
  String get forwardingHoursTitle => 'الأيام والأوقات';

  @override
  String get forwardingIgnoreRingGroups => 'استبعدني من مكالمات مجموعات الرنين';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: متصلو هذا المقسم';
  }

  @override
  String get forwardingLoadFailed => 'تعذر التحميل.';

  @override
  String get forwardingMessage => 'الرسالة';

  @override
  String get forwardingMessageHint => 'يراها الآخرون بجانب حالتك، مثل سأعود الساعة 2 ظهرًا.';

  @override
  String get forwardingMobileConfirm => 'قبول المكالمات على الجوال بالرقم 1';

  @override
  String get forwardingMobileConfirmHint =>
      'يسمع الجوال نغمة ويقبل المكالمة بالرقم 1. إذا ردّ البريد الصوتي للجوال تُحسب المكالمة دون رد.';

  @override
  String get forwardingMobileNumber => 'رقم الجوال';

  @override
  String get forwardingMobileNumberHint =>
      'الرقم الذي يتصل به جوالي. تخرج المكالمة كأنك أجريتها بنفسك، مع حظر المكالمات الخاص بك.';

  @override
  String get forwardingMobileTitle => 'جوالي';

  @override
  String get forwardingMultipleCalls => 'قبول مكالمات أخرى أثناء مكالمة';

  @override
  String get forwardingMultipleCallsHint => 'متوقف: أثناء مكالمتك تتبع المكالمات الجديدة قاعدة الانشغال.';

  @override
  String get forwardingNameCustom1 => 'اسم الحالة الخاصة الأولى';

  @override
  String get forwardingNameCustom2 => 'اسم الحالة الخاصة الثانية';

  @override
  String get forwardingNamesNote => 'أسماؤك للحالتين الخاصتين. الفارغ يأخذ اسم المقسم.';

  @override
  String get forwardingNamesTitle => 'أسماء الحالات';

  @override
  String get forwardingNoExtension => 'لا يملك حسابك تحويلة، لذا لا حالة ولا تحويل. اطلب واحدة من المسؤول.';

  @override
  String get forwardingPush => 'إشعار التطبيقات بالمكالمات الواردة';

  @override
  String get forwardingQueues => 'قوائم الانتظار';

  @override
  String get forwardingQueuesHint => 'ما تفعله هذه الحالة بتسجيل دخولك في قوائم الانتظار.';

  @override
  String get forwardingQueuesKeep => 'إبقاؤها كما هي';

  @override
  String get forwardingQueuesLogIn => 'تسجيل دخولي إلى قوائمي';

  @override
  String get forwardingQueuesLogOut => 'تسجيل خروجي من قوائمي';

  @override
  String get forwardingRingDevices => 'رنين أجهزتي';

  @override
  String get forwardingRingDevicesHint => 'عند الإيقاف تذهب كل مكالمة فورًا إلى قاعدة عدم الرد.';

  @override
  String get forwardingRingMobile => 'رنين جوالي في الوقت نفسه';

  @override
  String get forwardingRingMobileHint => 'يحتاج إلى رقم جوال أدناه.';

  @override
  String get forwardingRingSeconds => 'مدة الرنين بالثواني';

  @override
  String get forwardingRingSecondsHint => 'كم ترن الأجهزة قبل أن تُحسب المكالمة دون رد. 0 يأخذ مدة رنين التحويلة.';

  @override
  String get forwardingRingSecondsInvalid => 'مدة الرنين 0 أو من 5 إلى 600 ثانية.';

  @override
  String get forwardingRulesNote =>
      'اختر حالة وحدد إلى أين تذهب مكالماتها. يمكن أن يذهب متصلو هذا المقسم والمتصلون من الخارج إلى أماكن مختلفة.';

  @override
  String get forwardingRulesTitle => 'التحويل حسب الحالة';

  @override
  String get forwardingSameForAll => 'نفسه لكل المتصلين';

  @override
  String get forwardingSave => 'حفظ التحويل';

  @override
  String get forwardingSaveFailed => 'تعذر حفظ التحويل.';

  @override
  String get forwardingSaved => 'تم حفظ التحويل.';

  @override
  String get forwardingSendTo => 'إرسال المكالمات إلى';

  @override
  String get forwardingStatusCustom1 => 'استراحة الغداء';

  @override
  String get forwardingStatusCustom2 => 'رحلة عمل';

  @override
  String get forwardingTargetBusy => 'نغمة الانشغال';

  @override
  String get forwardingTargetExtension => 'تحويلة أخرى';

  @override
  String get forwardingTargetExternal => 'رقم خارجي';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'تنقص قاعدة في $status التحويلة أو الرقم.';
  }

  @override
  String get forwardingTargetMissing => 'اختر تحويلة أو أدخل رقمًا.';

  @override
  String get forwardingTargetMyMobile => 'جوالي';

  @override
  String get forwardingTargetNone => 'لا مكان، إنهاء المكالمة';

  @override
  String get forwardingTargetVoicemail => 'البريد الصوتي';

  @override
  String get forwardingTo => 'إلى';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'حتى $at، ثم $status';
  }

  @override
  String get forwardingWhenBusy => 'عند الانشغال';

  @override
  String get forwardingWhenBusyHint => 'عندما لا تقبل مكالمات أخرى أو ترفض مكالمة.';

  @override
  String get forwardingWhenNoAnswer => 'عندما لا يرد أحد';

  @override
  String get forwardingWhenNoAnswerHint => 'بعد مدة الرنين، أو فورًا إذا لم يرن أي جهاز.';

  @override
  String get forwardingWhenUnregistered => 'عندما لا يكون أي جهاز متصلًا';

  @override
  String get forwardingWhenUnregisteredHint => 'عندما لا يكون أي من هواتفك أو تطبيقاتك أو هواتف الويب مسجّل الدخول.';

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
  String get sessionsEmpty => 'لا توجد جلسات.';

  @override
  String get sessionsEnd => 'إنهاء';

  @override
  String get sessionsEndFailed => 'تعذّر إنهاء الجلسة.';

  @override
  String sessionsLastSeen(String time) {
    return 'آخر نشاط: $time';
  }

  @override
  String get sessionsLoadFailed => 'تعذّر تحميل الجلسات.';

  @override
  String get sessionsOwnNote => 'حيث يكون حسابك مسجّل الدخول الآن.';

  @override
  String get sessionsSignOutEverywhere => 'تسجيل الخروج من كل مكان…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'تنتهي كل جلسة لحسابك، بما فيها هذه الجلسة. بعد ذلك تسجّل الدخول من جديد.';

  @override
  String sessionsStartedAt(String date) {
    return 'تسجيل الدخول $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'تسجيل الدخول $date من $ip';
  }

  @override
  String get sessionsTitle => 'الجلسات';

  @override
  String get sessionsUnknownDevice => 'متصفح غير معروف';

  @override
  String get settingsAbout => 'حول';

  @override
  String get settingsAllowNotifications => 'السماح بالإشعارات';

  @override
  String get settingsAppLock => 'قفل التطبيق';

  @override
  String get settingsAppLock15m => '15 دقيقة';

  @override
  String get settingsAppLock1m => 'دقيقة واحدة';

  @override
  String get settingsAppLock30m => '30 دقيقة';

  @override
  String get settingsAppLock5m => '5 دقائق';

  @override
  String get settingsAppLockAfter => 'القفل بعد';

  @override
  String get settingsAppLockHint =>
      'يقفل فتح التطبيق بالبصمة أو الوجه أو قفل شاشة الهاتف ويخفي المحتوى في مبدّل التطبيقات. تستمر المكالمات الواردة والإشعارات في الظهور.';

  @override
  String get settingsAppLockImmediately => 'فورًا';

  @override
  String get settingsAppLockUnavailable =>
      'قم بإعداد البصمة أو فتح القفل بالوجه أو قفل الشاشة في إعدادات الهاتف أولًا.';

  @override
  String get settingsAppLockedReason => 'فتح قفل NeoPBX';

  @override
  String get settingsAppLockedTitle => 'تطبيق NeoPBX مقفل';

  @override
  String get settingsAppUnlock => 'فتح القفل';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsCallWaiting => 'انتظار المكالمات';

  @override
  String get settingsCallWaitingHint => 'السماح برنين مكالمة ثانية أثناء وجودك في مكالمة.';

  @override
  String get settingsCalls => 'المكالمات';

  @override
  String get settingsClose => 'إغلاق الإعدادات';

  @override
  String get settingsDefaultRoute => 'مسار الصوت الافتراضي';

  @override
  String get settingsDeviceOffline => 'غير متصل';

  @override
  String get settingsDeviceOnline => 'متصل';

  @override
  String get settingsDevicesEmpty => 'لا توجد أجهزة مسجّلة.';

  @override
  String get settingsDevicesHeading => 'الأجهزة المسجّلة';

  @override
  String get settingsDevicesNoPermission => 'يمكن للمسؤولين فقط عرض الأجهزة على نظام الهاتف هذا.';

  @override
  String get settingsDiagnostics => 'حفظ بيانات التشخيص';

  @override
  String get settingsDiagnosticsFailed => 'تعذر حفظ ملف التشخيص.';

  @override
  String get settingsDiagnosticsHint => 'يكتب ملفًا من دون رموز أو أرقام هواتف أو أسماء.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'تم حفظ التشخيص في $path.';
  }

  @override
  String get settingsForwarding => 'التحويل';

  @override
  String get settingsForwardingTitle => 'الحالة والتحويل';

  @override
  String get settingsGallery => 'معرض المكونات';

  @override
  String get settingsInputLevel => 'مستوى الإدخال';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLicences => 'التراخيص';

  @override
  String get settingsLicencesNotices => 'إشعارات الطرف الثالث';

  @override
  String get settingsLicencesPackages => 'الحزم';

  @override
  String get settingsMoveDown => 'تحريك لأسفل';

  @override
  String get settingsMoveUp => 'تحريك لأعلى';

  @override
  String get settingsNoiseDefault => 'كتم الضوضاء افتراضيًا';

  @override
  String get settingsNotifications => 'الإشعارات';

  @override
  String get settingsNotifyCalls => 'المكالمات الواردة';

  @override
  String get settingsNotifyCallsHint => 'مفعّل دائمًا حتى لا تفوتك أي مكالمة.';

  @override
  String get settingsNotifyMessages => 'الرسائل';

  @override
  String get settingsNotifyMissed => 'المكالمات الفائتة';

  @override
  String get settingsNotifyPermissionOff => 'الإشعارات متوقفة في إعدادات الهاتف.';

  @override
  String get settingsNotifyVoicemail => 'البريد الصوتي';

  @override
  String get settingsOpenPhoneSettings => 'فتح إعدادات الهاتف';

  @override
  String get settingsPermissionDefault => 'لم يُطلب بعد';

  @override
  String get settingsPermissionDenied => 'محظورة';

  @override
  String get settingsPermissionGranted => 'مسموح بها';

  @override
  String get settingsPhoneCallList => 'إظهار المكالمات في سجل مكالمات الهاتف';

  @override
  String get settingsPhoneSystemActive => 'تتصل لوحة الأرقام من هنا';

  @override
  String get settingsPhoneSystemName => 'الاسم على هذا الهاتف';

  @override
  String get settingsPhoneSystemRename => 'إعادة التسمية';

  @override
  String get settingsPhoneSystemRenameTitle => 'إعادة تسمية نظام الهاتف';

  @override
  String get settingsPlayTone => 'تشغيل نغمة الرنين';

  @override
  String get settingsRemove => 'إزالة من هذا الهاتف';

  @override
  String get settingsRemoveText => 'يسجّل التطبيق الخروج وينسى نظام الهاتف هذا. يمكنك إضافته مرة أخرى لاحقًا.';

  @override
  String settingsRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get settingsRingTone => 'نغمة الرنين';

  @override
  String get settingsRingToneSystem => 'افتراضي الهاتف';

  @override
  String get settingsRouteBluetooth => 'بلوتوث أو سماعة رأس';

  @override
  String get settingsRouteEarpiece => 'الهاتف';

  @override
  String get settingsRouteSpeaker => 'مكبر الصوت';

  @override
  String get settingsRunSetup => 'إعادة تشغيل الإعداد';

  @override
  String get settingsSameAsPhone => 'مثل الهاتف';

  @override
  String get settingsSecurity => 'الأمان';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: الخادم $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: الإصدار غير متاح';
  }

  @override
  String get settingsSessionsAndDevices => 'الجلسات والأجهزة';

  @override
  String get settingsSessionsThisPhone => 'هذا الهاتف';

  @override
  String get settingsSignInAgain => 'تسجيل الدخول مرة أخرى';

  @override
  String get settingsSignOutPhone => 'تسجيل الخروج من هذا الهاتف';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'لن تتلقى مكالمات من $name على هذا الهاتف حتى تسجّل الدخول مرة أخرى.';
  }

  @override
  String get settingsStopTest => 'إيقاف';

  @override
  String get settingsTestMic => 'اختبار الميكروفون';

  @override
  String get settingsTestSpeaker => 'تشغيل نغمة اختبار';

  @override
  String get settingsTextSize => 'حجم النص';

  @override
  String get settingsTextSizeHint => 'يتبع إعداد حجم النص في الهاتف.';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsToneBright => 'ساطعة';

  @override
  String get settingsToneChord => 'وتر';

  @override
  String get settingsToneClassic => 'كلاسيكية';

  @override
  String get settingsToneSoft => 'هادئة';

  @override
  String settingsVersion(String version) {
    return 'الإصدار $version';
  }

  @override
  String get settingsVibration => 'الاهتزاز';

  @override
  String get setupAudioText => 'قل شيئًا. يتحرك الشريط عندما يسمعك الميكروفون.';

  @override
  String get setupAudioTitle => 'اختبر الصوت';

  @override
  String get setupMicAllow => 'السماح بالميكروفون';

  @override
  String get setupMicAllowed => 'تم السماح بالميكروفون.';

  @override
  String get setupMicText =>
      'يحتاج NeoPBX إلى الميكروفون لإجراء المكالمات واستقبالها. لا يُرسل الصوت إلا أثناء المكالمة.';

  @override
  String get setupNotificationsAllowed => 'تم السماح بالإشعارات.';

  @override
  String get setupNotificationsText => 'يستخدم NeoPBX الإشعارات لإخبارك بالمكالمات الواردة والرسائل والبريد الصوتي.';

  @override
  String get setupPlayTestSound => 'تشغيل صوت اختبار';

  @override
  String get setupSkip => 'تخطي';

  @override
  String get setupStart => 'ابدأ';

  @override
  String setupStep(String current, String total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get setupSystemText =>
      'تُجرى المكالمات من لوحة الأرقام عبر نظام الهاتف هذا. يمكنك إضافة نظام آخر لاحقًا من الإعدادات.';

  @override
  String get setupSystemTitle => 'اختر نظام الهاتف';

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
  String get statusClear => 'مسح الحالة';

  @override
  String get statusCustomTime => 'اختر وقتًا';

  @override
  String get statusDnd => 'عدم الإزعاج';

  @override
  String get statusDndDetail => 'تذهب المكالمات إلى البريد الصوتي';

  @override
  String get statusDuration1h => 'ساعة واحدة';

  @override
  String get statusDuration2h => 'ساعتان';

  @override
  String get statusDuration30m => '30 دقيقة';

  @override
  String get statusDuration4h => '4 ساعات';

  @override
  String get statusDuration8h => '8 ساعات';

  @override
  String get statusNoRingDetail => 'لا ترن المكالمات على أجهزتك';

  @override
  String get statusRevertTo => 'ثم العودة إلى';

  @override
  String get statusSave => 'حفظ';

  @override
  String get statusTitle => 'حالتك';

  @override
  String statusUntilShort(String time) {
    return 'حتى $time';
  }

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
