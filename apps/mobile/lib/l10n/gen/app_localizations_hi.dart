// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get addAddress => 'पता';

  @override
  String get addChecking => 'पता जाँचा जा रहा है';

  @override
  String get addErrorCertificate => 'इस पते का प्रमाणपत्र मान्य नहीं है, इसलिए ऐप नहीं जुड़ता.';

  @override
  String get addErrorEmpty => 'पहले पता लिखें.';

  @override
  String get addErrorHttp => 'ऐप केवल https से जुड़ता है.';

  @override
  String get addErrorInvalid => 'यह पता नहीं है. इसे pbx.example.com जैसे लिखें.';

  @override
  String get addErrorNetwork => 'पते तक नहीं पहुँचा जा सकता. पता और कनेक्शन जाँचें.';

  @override
  String get addErrorNotNeopbx => 'इस पते पर कोई NeoPBX जवाब नहीं देता.';

  @override
  String get addText => 'अपने फ़ोन सिस्टम का पता लिखें. आपके व्यवस्थापक इसे बता सकते हैं.';

  @override
  String get answer => 'उठाएँ';

  @override
  String get askFirst => 'पहले पूछें';

  @override
  String get audio => 'ऑडियो';

  @override
  String get backToCall => 'कॉल पर वापस जाएँ';

  @override
  String get barSettings => 'सेटिंग्स';

  @override
  String barSystem(String name) {
    return 'फ़ोन सिस्टम: $name. बदलें';
  }

  @override
  String get call => 'कॉल करें';

  @override
  String get callAddNow => 'कॉल में जोड़ें';

  @override
  String get callAddPerson => 'व्यक्ति जोड़ें';

  @override
  String get callAddTitle => 'कॉल में एक व्यक्ति जोड़ें';

  @override
  String callCalledYou(String number) {
    return '$number से आपको कॉल किया';
  }

  @override
  String get callControls => 'कॉल नियंत्रण';

  @override
  String get callFindColleague => 'सहकर्मी खोजें';

  @override
  String get callGood => 'अच्छा कनेक्शन';

  @override
  String get callHangUp => 'कॉल काटें';

  @override
  String callHeldRow(String name) {
    return '$name, होल्ड पर. इस कॉल पर जाएँ';
  }

  @override
  String get callHereNow => 'यह कॉल अब यहाँ है';

  @override
  String get callHoldAnswer => 'होल्ड करके जवाब दें';

  @override
  String callIncomingFrom(String name) {
    return '$name से आने वाली कॉल';
  }

  @override
  String callIncomingOn(String line) {
    return '$line पर आने वाली';
  }

  @override
  String get callJoin => 'जोड़ें';

  @override
  String get callMicOpen => 'फ़ोन की सेटिंग्स खोलें';

  @override
  String get callMicText =>
      'कॉल करने और लेने के लिए NeoPBX को माइक्रोफ़ोन चाहिए. फ़ोन की सेटिंग्स में NeoPBX के लिए माइक्रोफ़ोन चालू करें, फिर वापस आएँ.';

  @override
  String get callMicTitle => 'माइक्रोफ़ोन की अनुमति दें';

  @override
  String get callMove => 'यह कॉल ले जाएँ';

  @override
  String get callMoveBack => 'इस फ़ोन पर वापस लाएँ';

  @override
  String get callMoveCall => 'कॉल ले जाएँ';

  @override
  String get callNoise => 'शोर कम करना';

  @override
  String callNowOn(String device) {
    return 'अब $device पर';
  }

  @override
  String callOnHold(String time) {
    return 'होल्ड पर $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return '$line पर $number से';
  }

  @override
  String callReconnecting(String seconds) {
    return 'फिर जुड़ रहा है, $seconds सेकंड';
  }

  @override
  String get callReply => 'संदेश से जवाब दें';

  @override
  String get callReplyBusy => 'मैं दूसरी कॉल पर हूँ. कृपया संदेश छोड़ें.';

  @override
  String get callReplyChat => 'क्या आप मुझे चैट संदेश भेज सकते हैं?';

  @override
  String get callReplyLater => 'मैं कुछ मिनट में वापस कॉल करूँगा.';

  @override
  String get callReplyOwn => 'या अपना लिखें';

  @override
  String get callReplySend => 'भेजें और अस्वीकार करें';

  @override
  String callReplyTitle(String name) {
    return '$name को जवाब दें';
  }

  @override
  String get callResume => 'फिर शुरू करें';

  @override
  String get callSecondCall => 'दूसरी कॉल';

  @override
  String get callSendNow => 'अभी ट्रांसफ़र करें';

  @override
  String get callSendVoicemail => 'वॉइसमेल पर भेजें';

  @override
  String get callSwap => 'बदलें';

  @override
  String get callTonesSent => 'भेजी गई टोन';

  @override
  String get callTransfer => 'ट्रांसफ़र करें';

  @override
  String callTransferTitle(String name) {
    return '$name को ट्रांसफ़र करें';
  }

  @override
  String get callVideo => 'वीडियो';

  @override
  String get callWeak => 'कमज़ोर कनेक्शन';

  @override
  String get callWeakNote => 'कमज़ोर कनेक्शन: आपका नेटवर्क आवाज़ खो रहा है';

  @override
  String callWith(String name) {
    return '$name के साथ कॉल';
  }

  @override
  String callYouCalled(String number) {
    return 'आपने $number को कॉल किया';
  }

  @override
  String get cancel => 'रद्द करना';

  @override
  String get chatEmptyText => 'सहकर्मियों के साथ चैट और बाहर से आए संदेश यहाँ दिखते हैं.';

  @override
  String get chatEmptyTitle => 'अभी कोई बातचीत नहीं';

  @override
  String get close => 'बंद करना';

  @override
  String get commonBack => 'वापस';

  @override
  String get commonContinue => 'जारी रखें';

  @override
  String get commonDone => 'हो गया';

  @override
  String get commonLoading => 'लोड हो रहा है...';

  @override
  String get commonNobodyMatches => 'कोई मेल नहीं खाता.';

  @override
  String get commonNone => 'कोई नहीं';

  @override
  String get commonOff => 'बंद';

  @override
  String get commonOn => 'चालू';

  @override
  String get commonReadOnlyPage => 'आप यह पेज देख सकते हैं, पर इसे बदल नहीं सकते।';

  @override
  String get commonRefresh => 'रीफ़्रेश करें';

  @override
  String get commonRetry => 'पुनः प्रयास';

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
  String get decline => 'अस्वीकार करें';

  @override
  String dialCallAgain(String name, String number) {
    return '$name को फिर कॉल करें, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name को कॉल करें';
  }

  @override
  String get dialErase => 'आख़िरी अक्षर मिटाएँ';

  @override
  String dialExtension(String number) {
    return 'एक्सटेंशन $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'कॉल करें, $name भरता है';
  }

  @override
  String get dialHash => 'हैश';

  @override
  String get dialNothingTyped => 'कुछ नहीं लिखा';

  @override
  String get dialPad => 'डायल पैड';

  @override
  String get dialPlaceholder => 'नाम या नंबर लिखें';

  @override
  String get dialPlus => 'प्लस चिह्न जोड़ें';

  @override
  String get dialStar => 'स्टार';

  @override
  String get errorNetwork => 'सर्वर तक नहीं पहुँच सके। अपना कनेक्शन जाँचें और फिर से कोशिश करें।';

  @override
  String get errorNoPermission => 'आपको यह करने की अनुमति नहीं है। किसी व्यवस्थापक से पूछें।';

  @override
  String get errorTryAgain => 'फिर से कोशिश करें';

  @override
  String forwardingAllCallers(String when) {
    return '$when: सभी कॉलर';
  }

  @override
  String get forwardingAllCallersShort => 'सभी कॉलर';

  @override
  String get forwardingBoxUnknown => 'ऐसा वॉइसमेल बॉक्स जिसे तुम नहीं देख सकते';

  @override
  String get forwardingBusyNow => 'व्यस्त';

  @override
  String get forwardingCallerPattern => 'कॉलर';

  @override
  String get forwardingCallerPatternHint =>
      'एक नंबर, एक एक्सटेंशन, anonymous, या शुरुआत या अंत में * वाले अंक। सभी कॉलर के लिए खाली छोड़ें।';

  @override
  String forwardingCallersLine(String pattern) {
    return 'कॉलर: $pattern';
  }

  @override
  String get forwardingChooseBox => 'वॉइसमेल बॉक्स चुनो';

  @override
  String get forwardingChooseExtension => 'एक एक्सटेंशन चुनें';

  @override
  String get forwardingColDays => 'दिन';

  @override
  String get forwardingDaysEvery => 'हर दिन';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from से $to तक';
  }

  @override
  String get forwardingDaysWeekdays => 'सोमवार से शुक्रवार';

  @override
  String get forwardingDaysWeekend => 'सप्ताहांत';

  @override
  String get forwardingDid => 'कॉल किया गया नंबर';

  @override
  String get forwardingDidHint => 'केवल इस नंबर पर आने वाली कॉल। हर कॉल के लिए खाली छोड़ें।';

  @override
  String forwardingDidLine(String number) {
    return '$number पर';
  }

  @override
  String get forwardingDndNote =>
      'परेशान न करें किसी डिवाइस पर घंटी नहीं बजाता। कॉल वहाँ जाती हैं जहाँ नीचे के नियम कहते हैं, या समाप्त हो जाती हैं।';

  @override
  String get forwardingDuration => 'कितनी देर के लिए';

  @override
  String get forwardingDurationHint => 'इस समय के बाद स्थिति पिछली पर लौट आती है।';

  @override
  String get forwardingDurationNone => 'जब तक मैं न बदलूँ';

  @override
  String get forwardingExceptionAdd => 'अपवाद जोड़ें';

  @override
  String get forwardingExceptionAddTitle => 'अपवाद जोड़ें';

  @override
  String get forwardingExceptionDelete => 'हटाएँ';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'अपवाद $name हटाएँ? इसकी कॉल फिर से स्थिति के नियमों का पालन करेंगी।';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'अपवाद हटाएँ';

  @override
  String get forwardingExceptionDeleted => 'अपवाद हटाया गया।';

  @override
  String get forwardingExceptionDestination => 'कॉल कहाँ जाती हैं';

  @override
  String get forwardingExceptionEdit => 'संपादित करें';

  @override
  String get forwardingExceptionEditTitle => 'अपवाद संपादित करें';

  @override
  String get forwardingExceptionName => 'नाम';

  @override
  String get forwardingExceptionNameHint => 'इसे फिर से ढूँढने के लिए, जैसे हैम्बर्ग कार्यालय।';

  @override
  String get forwardingExceptionSave => 'अपवाद सहेजें';

  @override
  String get forwardingExceptionSaved => 'अपवाद सहेजा गया।';

  @override
  String get forwardingExceptionUnnamed => 'बिना नाम';

  @override
  String get forwardingExceptionsEmpty => 'कोई अपवाद नहीं। हर कॉल स्थिति के नियमों का पालन करती है।';

  @override
  String get forwardingExceptionsNote =>
      'अपवाद स्थिति के नियमों से पहले, इसी क्रम में आते हैं। कॉलर, नंबर और समय से मेल खाने वाला पहला अपवाद कॉल लेता है।';

  @override
  String get forwardingExceptionsTitle => 'अपवाद';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: बाहर के कॉलर';
  }

  @override
  String get forwardingFrom => 'से';

  @override
  String get forwardingHoursInvalid => 'दोनों समय लिखें या कोई नहीं, और दोनों अलग हों।';

  @override
  String get forwardingHoursNote =>
      'दिन न चुनने पर हर दिन लागू होता है। समय न लिखने पर पूरा दिन लागू होता है। समय विभाग के समय क्षेत्र में है।';

  @override
  String get forwardingHoursTitle => 'दिन और समय';

  @override
  String get forwardingIgnoreRingGroups => 'रिंग समूह की कॉल में मुझे शामिल न करें';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: इस फ़ोन सिस्टम के कॉलर';
  }

  @override
  String get forwardingLoadFailed => 'यह लोड नहीं हो सका।';

  @override
  String get forwardingMessage => 'संदेश';

  @override
  String get forwardingMessageHint => 'दूसरे इसे आपकी स्थिति के पास देखते हैं, जैसे दोपहर 2 बजे लौटूँगा।';

  @override
  String get forwardingMobileConfirm => 'मोबाइल पर कॉल 1 दबाकर स्वीकार करें';

  @override
  String get forwardingMobileConfirmHint =>
      'मोबाइल एक टोन सुनता है और 1 दबाकर कॉल लेता है। अगर मोबाइल का वॉइसमेल उत्तर दे, तो कॉल अनुत्तरित मानी जाती है।';

  @override
  String get forwardingMobileNumber => 'मोबाइल नंबर';

  @override
  String get forwardingMobileNumberHint =>
      'वह नंबर जिस पर मेरा मोबाइल कॉल करता है। कॉल आपकी अपनी कॉल की तरह, आपके कॉल प्रतिबंध के साथ, बाहर जाती है।';

  @override
  String get forwardingMobileTitle => 'मेरा मोबाइल';

  @override
  String get forwardingMultipleCalls => 'कॉल के दौरान और कॉल स्वीकार करें';

  @override
  String get forwardingMultipleCallsHint => 'बंद: जब आप कॉल पर हों, नई कॉल व्यस्त वाले नियम का पालन करती हैं।';

  @override
  String get forwardingNameCustom1 => 'पहली अपनी स्थिति का नाम';

  @override
  String get forwardingNameCustom2 => 'दूसरी अपनी स्थिति का नाम';

  @override
  String get forwardingNamesNote =>
      'दो अपनी स्थितियों के लिए आपके नाम। खाली छोड़ने पर फ़ोन सिस्टम का नाम लिया जाता है।';

  @override
  String get forwardingNamesTitle => 'स्थितियों के नाम';

  @override
  String get forwardingNoExtension =>
      'आपके खाते का कोई एक्सटेंशन नहीं है, इसलिए कोई स्थिति या अग्रेषण नहीं है। किसी व्यवस्थापक से एक माँगें।';

  @override
  String get forwardingPush => 'आने वाली कॉल की सूचना ऐप को दें';

  @override
  String get forwardingQueues => 'कतारें';

  @override
  String get forwardingQueuesHint => 'यह स्थिति आपकी कतार लॉगिन के साथ क्या करती है।';

  @override
  String get forwardingQueuesKeep => 'जैसे हैं वैसे रखें';

  @override
  String get forwardingQueuesLogIn => 'मेरी कतारों में लॉग इन करें';

  @override
  String get forwardingQueuesLogOut => 'मेरी कतारों से लॉग आउट करें';

  @override
  String get forwardingRingDevices => 'मेरे डिवाइस पर घंटी बजाएँ';

  @override
  String get forwardingRingDevicesHint => 'बंद होने पर हर कॉल तुरंत कोई उत्तर नहीं वाले नियम पर जाती है।';

  @override
  String get forwardingRingMobile => 'साथ ही मेरे मोबाइल पर घंटी बजाएँ';

  @override
  String get forwardingRingMobileHint => 'नीचे एक मोबाइल नंबर चाहिए।';

  @override
  String get forwardingRingSeconds => 'घंटी का समय सेकंड में';

  @override
  String get forwardingRingSecondsHint =>
      'कॉल को अनुत्तरित मानने से पहले डिवाइस कितनी देर बजते हैं। 0 एक्सटेंशन का घंटी समय लेता है।';

  @override
  String get forwardingRingSecondsInvalid => 'घंटी का समय 0 या 5 से 600 सेकंड है।';

  @override
  String get forwardingRulesNote =>
      'एक स्थिति चुनें और बताएँ कि उसकी कॉल कहाँ जाएँ। इस फ़ोन सिस्टम के कॉलर और बाहर के कॉलर अलग जगह जा सकते हैं।';

  @override
  String get forwardingRulesTitle => 'स्थिति के अनुसार अग्रेषण';

  @override
  String get forwardingSameForAll => 'सभी कॉलर के लिए एक जैसा';

  @override
  String get forwardingSave => 'अग्रेषण सहेजें';

  @override
  String get forwardingSaveFailed => 'अग्रेषण सहेजा नहीं जा सका।';

  @override
  String get forwardingSaved => 'अग्रेषण सहेजा गया।';

  @override
  String get forwardingSendTo => 'कॉल यहाँ भेजें';

  @override
  String get forwardingStatusCustom1 => 'दोपहर का भोजन';

  @override
  String get forwardingStatusCustom2 => 'व्यावसायिक यात्रा';

  @override
  String get forwardingTargetBusy => 'व्यस्त टोन';

  @override
  String get forwardingTargetExtension => 'दूसरा एक्सटेंशन';

  @override
  String get forwardingTargetExternal => 'बाहरी नंबर';

  @override
  String forwardingTargetIncomplete(String status) {
    return '$status के एक नियम में एक्सटेंशन या नंबर नहीं है।';
  }

  @override
  String get forwardingTargetMissing => 'एक एक्सटेंशन चुनें या नंबर लिखें।';

  @override
  String get forwardingTargetMyMobile => 'मेरा मोबाइल';

  @override
  String get forwardingTargetNone => 'कहीं नहीं, कॉल समाप्त करें';

  @override
  String get forwardingTargetVoicemail => 'वॉइसमेल';

  @override
  String get forwardingTo => 'तक';

  @override
  String forwardingUntilLine(String at, String status) {
    return '$at तक, फिर $status';
  }

  @override
  String get forwardingWhenBusy => 'व्यस्त होने पर';

  @override
  String get forwardingWhenBusyHint => 'जब आप और कॉल नहीं लेते या कोई कॉल अस्वीकार करते हैं।';

  @override
  String get forwardingWhenNoAnswer => 'जब कोई उत्तर न दे';

  @override
  String get forwardingWhenNoAnswerHint => 'घंटी के समय के बाद, या तुरंत जब कोई डिवाइस न बजे।';

  @override
  String get forwardingWhenUnregistered => 'जब कोई डिवाइस ऑनलाइन न हो';

  @override
  String get forwardingWhenUnregisteredHint => 'जब आपका कोई फ़ोन, ऐप या वेब फ़ोन साइन इन न हो।';

  @override
  String get hold => 'होल्ड';

  @override
  String get keypad => 'कीपैड';

  @override
  String get microphone => 'माइक्रोफ़ोन';

  @override
  String get mute => 'म्यूट';

  @override
  String get password => 'पासवर्ड';

  @override
  String get recentEmptyText => 'आपके किसी भी डिवाइस पर की गई और ली गई कॉल यहाँ दिखती हैं.';

  @override
  String get recentEmptyTitle => 'अभी कोई कॉल नहीं';

  @override
  String get recentOpenDialPad => 'डायल पैड खोलें';

  @override
  String get record => 'रिकॉर्ड';

  @override
  String get recoveryCode => 'रिकवरी कोड';

  @override
  String get sessionsEmpty => 'कोई सेशन नहीं।';

  @override
  String get sessionsEnd => 'खत्म करें';

  @override
  String get sessionsEndFailed => 'सेशन खत्म नहीं हो सका।';

  @override
  String sessionsLastSeen(String time) {
    return 'आखिरी गतिविधि: $time';
  }

  @override
  String get sessionsLoadFailed => 'सेशन लोड नहीं हो सके।';

  @override
  String get sessionsOwnNote => 'आपका खाता अभी कहाँ साइन इन है।';

  @override
  String get sessionsSignOutEverywhere => 'हर जगह से साइन आउट करें…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'आपके खाते का हर सेशन खत्म होगा, यह वाला भी। फिर आप दोबारा साइन इन करेंगे।';

  @override
  String sessionsStartedAt(String date) {
    return 'साइन इन $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'साइन इन $date, $ip से';
  }

  @override
  String get sessionsTitle => 'सेशन';

  @override
  String get sessionsUnknownDevice => 'अज्ञात ब्राउज़र';

  @override
  String get settingsAbout => 'परिचय';

  @override
  String get settingsAllowNotifications => 'सूचनाओं की अनुमति दें';

  @override
  String get settingsAppLock => 'ऐप लॉक';

  @override
  String get settingsAppLock15m => '15 मिनट';

  @override
  String get settingsAppLock1m => '1 मिनट';

  @override
  String get settingsAppLock30m => '30 मिनट';

  @override
  String get settingsAppLock5m => '5 मिनट';

  @override
  String get settingsAppLockAfter => 'इसके बाद लॉक करें';

  @override
  String get settingsAppLockHint =>
      'फ़िंगरप्रिंट, फेस अनलॉक या फ़ोन के स्क्रीन लॉक से ऐप खोलना लॉक करता है और ऐप स्विचर में सामग्री छिपाता है। आने वाली कॉल और सूचनाएँ फिर भी दिखती हैं।';

  @override
  String get settingsAppLockImmediately => 'तुरंत';

  @override
  String get settingsAppLockUnavailable => 'पहले फ़ोन की सेटिंग में फ़िंगरप्रिंट, फेस अनलॉक या स्क्रीन लॉक सेट करें।';

  @override
  String get settingsAppLockedReason => 'NeoPBX अनलॉक करें';

  @override
  String get settingsAppLockedTitle => 'NeoPBX लॉक है';

  @override
  String get settingsAppUnlock => 'अनलॉक करें';

  @override
  String get settingsAppearance => 'रूप';

  @override
  String get settingsCallWaiting => 'कॉल वेटिंग';

  @override
  String get settingsCallWaitingHint => 'कॉल के दौरान दूसरी कॉल बजने दें।';

  @override
  String get settingsCalls => 'कॉल';

  @override
  String get settingsClose => 'सेटिंग्स बंद करें';

  @override
  String get settingsDefaultRoute => 'डिफ़ॉल्ट ऑडियो मार्ग';

  @override
  String get settingsDeviceOffline => 'ऑफ़लाइन';

  @override
  String get settingsDeviceOnline => 'ऑनलाइन';

  @override
  String get settingsDevicesEmpty => 'कोई पंजीकृत उपकरण नहीं।';

  @override
  String get settingsDevicesHeading => 'पंजीकृत उपकरण';

  @override
  String get settingsDevicesNoPermission => 'केवल प्रशासक इस फ़ोन सिस्टम के उपकरण देख सकते हैं।';

  @override
  String get settingsDiagnostics => 'निदान सहेजें';

  @override
  String get settingsDiagnosticsFailed => 'निदान फ़ाइल सहेजी नहीं जा सकी।';

  @override
  String get settingsDiagnosticsHint => 'टोकन, फ़ोन नंबर या नाम के बिना एक फ़ाइल लिखता है।';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'निदान $path में सहेजा गया।';
  }

  @override
  String get settingsForwarding => 'कॉल अग्रेषण';

  @override
  String get settingsForwardingTitle => 'स्थिति और अग्रेषण';

  @override
  String get settingsGallery => 'कंपोनेंट गैलरी';

  @override
  String get settingsInputLevel => 'इनपुट स्तर';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLicences => 'लाइसेंस';

  @override
  String get settingsLicencesNotices => 'तृतीय-पक्ष सूचनाएँ';

  @override
  String get settingsLicencesPackages => 'पैकेज';

  @override
  String get settingsMoveDown => 'नीचे ले जाएँ';

  @override
  String get settingsMoveUp => 'ऊपर ले जाएँ';

  @override
  String get settingsNoiseDefault => 'डिफ़ॉल्ट रूप से शोर दमन';

  @override
  String get settingsNotifications => 'सूचनाएँ';

  @override
  String get settingsNotifyCalls => 'इनकमिंग कॉल';

  @override
  String get settingsNotifyCallsHint => 'हमेशा चालू रहता है ताकि कोई कॉल न छूटे।';

  @override
  String get settingsNotifyMessages => 'संदेश';

  @override
  String get settingsNotifyMissed => 'मिस्ड कॉल';

  @override
  String get settingsNotifyPermissionOff => 'फ़ोन की सेटिंग में सूचनाएँ बंद हैं।';

  @override
  String get settingsNotifyVoicemail => 'वॉइसमेल';

  @override
  String get settingsOpenPhoneSettings => 'फ़ोन सेटिंग खोलें';

  @override
  String get settingsPermissionDefault => 'अभी पूछा नहीं गया';

  @override
  String get settingsPermissionDenied => 'रोकी गईं';

  @override
  String get settingsPermissionGranted => 'अनुमति है';

  @override
  String get settingsPhoneCallList => 'फ़ोन की कॉल सूची में कॉल दिखाएँ';

  @override
  String get settingsPhoneSystemActive => 'डायल पैड यहाँ से कॉल करता है';

  @override
  String get settingsPhoneSystemName => 'इस फ़ोन पर नाम';

  @override
  String get settingsPhoneSystemRename => 'नाम बदलें';

  @override
  String get settingsPhoneSystemRenameTitle => 'फ़ोन सिस्टम का नाम बदलें';

  @override
  String get settingsPlayTone => 'रिंग टोन चलाएँ';

  @override
  String get settingsRemove => 'इस फ़ोन से हटाएँ';

  @override
  String get settingsRemoveText => 'ऐप साइन आउट करके यह फ़ोन सिस्टम भूल जाता है. आप इसे बाद में फिर जोड़ सकते हैं.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get settingsRingTone => 'रिंग टोन';

  @override
  String get settingsRingToneSystem => 'फ़ोन का डिफ़ॉल्ट';

  @override
  String get settingsRouteBluetooth => 'ब्लूटूथ या हेडसेट';

  @override
  String get settingsRouteEarpiece => 'फ़ोन';

  @override
  String get settingsRouteSpeaker => 'स्पीकर';

  @override
  String get settingsRunSetup => 'सेटअप फिर से चलाएँ';

  @override
  String get settingsSameAsPhone => 'फ़ोन के जैसा';

  @override
  String get settingsSecurity => 'सुरक्षा';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: सर्वर $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: संस्करण उपलब्ध नहीं';
  }

  @override
  String get settingsSessionsAndDevices => 'सत्र और उपकरण';

  @override
  String get settingsSessionsThisPhone => 'यह फ़ोन';

  @override
  String get settingsSignInAgain => 'फिर से साइन इन करें';

  @override
  String get settingsSignOutPhone => 'इस फ़ोन से साइन आउट करें';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'जब तक आप फिर से साइन इन नहीं करते, इस फ़ोन पर $name से कॉल नहीं आएँगी।';
  }

  @override
  String get settingsStopTest => 'रोकें';

  @override
  String get settingsTestMic => 'माइक्रोफ़ोन जाँचें';

  @override
  String get settingsTestSpeaker => 'परीक्षण टोन चलाएँ';

  @override
  String get settingsTextSize => 'टेक्स्ट का आकार';

  @override
  String get settingsTextSizeHint => 'फ़ोन की टेक्स्ट आकार सेटिंग का पालन करता है।';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String get settingsToneBright => 'चमकीली';

  @override
  String get settingsToneChord => 'कॉर्ड';

  @override
  String get settingsToneClassic => 'क्लासिक';

  @override
  String get settingsToneSoft => 'मधुर';

  @override
  String settingsVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get settingsVibration => 'कंपन';

  @override
  String get setupAudioText => 'कुछ बोलें। जब माइक्रोफ़ोन आपको सुनेगा तो पट्टी हिलेगी।';

  @override
  String get setupAudioTitle => 'अपना ऑडियो जाँचें';

  @override
  String get setupMicAllow => 'माइक्रोफ़ोन की अनुमति दें';

  @override
  String get setupMicAllowed => 'माइक्रोफ़ोन की अनुमति मिल गई।';

  @override
  String get setupMicText =>
      'कॉल करने और लेने के लिए NeoPBX को माइक्रोफ़ोन की आवश्यकता है। ऑडियो केवल कॉल के दौरान भेजा जाता है।';

  @override
  String get setupNotificationsAllowed => 'सूचनाओं की अनुमति मिल गई।';

  @override
  String get setupNotificationsText =>
      'NeoPBX आपको इनकमिंग कॉल, संदेश और वॉइसमेल की सूचना देने के लिए सूचनाओं का उपयोग करता है।';

  @override
  String get setupPlayTestSound => 'परीक्षण ध्वनि चलाएँ';

  @override
  String get setupSkip => 'छोड़ें';

  @override
  String get setupStart => 'शुरू करें';

  @override
  String setupStep(String current, String total) {
    return 'चरण $current / $total';
  }

  @override
  String get setupSystemText =>
      'डायल पैड से कॉल इस फ़ोन सिस्टम के माध्यम से जाती हैं। आप बाद में सेटिंग में दूसरा जोड़ सकते हैं।';

  @override
  String get setupSystemTitle => 'अपना फ़ोन सिस्टम चुनें';

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get signInCode => 'कोड';

  @override
  String get signInCodeText => 'अपना ऑथेंटिकेटर ऐप खोलें और इस फ़ोन सिस्टम के लिए दिखाए गए छह अंक डालें.';

  @override
  String get signInCodeTitle => 'कोड डालें';

  @override
  String get signInErrorUnknown => 'कुछ गड़बड़ हो गई. फिर से कोशिश करें.';

  @override
  String get signInMustEnrol =>
      'आपका फ़ोन सिस्टम पहले दूसरा फ़ैक्टर माँगता है. उसे वेब कंसोल में सेट करें, फिर यहाँ साइन इन करें.';

  @override
  String get signInOtherAddress => 'दूसरा पता इस्तेमाल करें';

  @override
  String signInProvider(String name) {
    return '$name से साइन इन करें';
  }

  @override
  String signInProviderFailed(String name) {
    return '$name से साइन इन पूरा नहीं हुआ.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'यह फ़ोन सिस्टम अभी $name से ऐप में साइन इन नहीं करा सकता. अपने पासवर्ड से साइन इन करें या अपने व्यवस्थापक से पूछें.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return '$name में साइन इन करें';
  }

  @override
  String get signInUseAppCode => 'ऐप का कोड इस्तेमाल करें';

  @override
  String get signInUseRecovery => 'रिकवरी कोड इस्तेमाल करें';

  @override
  String get signOut => 'साइन आउट करें';

  @override
  String get speaker => 'स्पीकर';

  @override
  String get statusAvailable => 'उपलब्ध';

  @override
  String get statusAvailableDetail => 'कॉल आपके सभी डिवाइस पर बजती हैं';

  @override
  String get statusAway => 'दूर';

  @override
  String get statusAwayDetail => 'कॉल बजती रहती हैं, टीम देखती है कि आप दूर हैं';

  @override
  String statusChange(String status) {
    return 'आपकी स्थिति: $status. स्थिति बदलें';
  }

  @override
  String get statusClear => 'स्थिति साफ़ करें';

  @override
  String get statusCustomTime => 'समय चुनें';

  @override
  String get statusDnd => 'परेशान न करें';

  @override
  String get statusDndDetail => 'कॉल वॉइसमेल पर जाती हैं';

  @override
  String get statusDuration1h => '1 घंटा';

  @override
  String get statusDuration2h => '2 घंटे';

  @override
  String get statusDuration30m => '30 मिनट';

  @override
  String get statusDuration4h => '4 घंटे';

  @override
  String get statusDuration8h => '8 घंटे';

  @override
  String get statusNoRingDetail => 'कॉल आपके उपकरणों पर नहीं बजतीं';

  @override
  String get statusRevertTo => 'फिर वापस जाएँ';

  @override
  String get statusSave => 'सहेजें';

  @override
  String get statusTitle => 'आपकी स्थिति';

  @override
  String statusUntilShort(String time) {
    return '$time तक';
  }

  @override
  String get systemsAdd => 'फ़ोन सिस्टम जोड़ें';

  @override
  String systemsDetail(String name, String number) {
    return '$name, एक्सटेंशन $number';
  }

  @override
  String get systemsHeading => 'फ़ोन सिस्टम';

  @override
  String get systemsSignedOut => 'साइन आउट';

  @override
  String get systemsTitle => 'फ़ोन सिस्टम';

  @override
  String get tabsChat => 'चैट';

  @override
  String get tabsRecent => 'हाल के';

  @override
  String get tabsTeam => 'टीम';

  @override
  String get tabsVoicemail => 'वॉइसमेल';

  @override
  String get teamEmptyText => 'आपके सहकर्मी और उनकी स्थिति यहाँ दिखती है.';

  @override
  String get teamEmptyTitle => 'दिखाने के लिए कोई सहकर्मी नहीं';

  @override
  String get themeDark => 'गहरा';

  @override
  String get themeLight => 'हल्का';

  @override
  String get username => 'उपयोगकर्ता नाम';

  @override
  String get voicemailEmptyText => 'आपके लिए संदेश और जिन मेलबॉक्स को आप सुन सकते हैं, वे यहाँ दिखते हैं.';

  @override
  String get voicemailEmptyTitle => 'कोई संदेश नहीं';
}
