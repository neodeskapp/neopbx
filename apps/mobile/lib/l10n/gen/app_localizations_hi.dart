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
  String get addErrorCertificate =>
      'इस पते का प्रमाणपत्र मान्य नहीं है, इसलिए ऐप नहीं जुड़ता.';

  @override
  String get addErrorEmpty => 'पहले पता लिखें.';

  @override
  String get addErrorHttp => 'ऐप केवल https से जुड़ता है.';

  @override
  String get addErrorInvalid =>
      'यह पता नहीं है. इसे pbx.example.com जैसे लिखें.';

  @override
  String get addErrorNetwork =>
      'पते तक नहीं पहुँचा जा सकता. पता और कनेक्शन जाँचें.';

  @override
  String get addErrorNotNeopbx => 'इस पते पर कोई NeoPBX जवाब नहीं देता.';

  @override
  String get addText =>
      'अपने फ़ोन सिस्टम का पता लिखें. आपके व्यवस्थापक इसे बता सकते हैं.';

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
  String get chatEmptyText =>
      'सहकर्मियों के साथ चैट और बाहर से आए संदेश यहाँ दिखते हैं.';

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
  String get commonNobodyMatches => 'कोई मेल नहीं खाता.';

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
  String get recentEmptyText =>
      'आपके किसी भी डिवाइस पर की गई और ली गई कॉल यहाँ दिखती हैं.';

  @override
  String get recentEmptyTitle => 'अभी कोई कॉल नहीं';

  @override
  String get recentOpenDialPad => 'डायल पैड खोलें';

  @override
  String get record => 'रिकॉर्ड';

  @override
  String get recoveryCode => 'रिकवरी कोड';

  @override
  String get settingsAbout => 'परिचय';

  @override
  String get settingsAppearance => 'रूप';

  @override
  String get settingsClose => 'सेटिंग्स बंद करें';

  @override
  String get settingsGallery => 'कंपोनेंट गैलरी';

  @override
  String get settingsLanguage => 'भाषा';

  @override
  String get settingsLicences => 'लाइसेंस';

  @override
  String get settingsRemove => 'इस फ़ोन से हटाएँ';

  @override
  String get settingsRemoveText =>
      'ऐप साइन आउट करके यह फ़ोन सिस्टम भूल जाता है. आप इसे बाद में फिर जोड़ सकते हैं.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name हटाएँ?';
  }

  @override
  String get settingsSameAsPhone => 'फ़ोन के जैसा';

  @override
  String get settingsSignInAgain => 'फिर से साइन इन करें';

  @override
  String get settingsTitle => 'सेटिंग्स';

  @override
  String settingsVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get signIn => 'साइन इन करें';

  @override
  String get signInCode => 'कोड';

  @override
  String get signInCodeText =>
      'अपना ऑथेंटिकेटर ऐप खोलें और इस फ़ोन सिस्टम के लिए दिखाए गए छह अंक डालें.';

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
  String get statusAwayDetail =>
      'कॉल बजती रहती हैं, टीम देखती है कि आप दूर हैं';

  @override
  String statusChange(String status) {
    return 'आपकी स्थिति: $status. स्थिति बदलें';
  }

  @override
  String get statusDnd => 'परेशान न करें';

  @override
  String get statusDndDetail => 'कॉल वॉइसमेल पर जाती हैं';

  @override
  String get statusTitle => 'आपकी स्थिति';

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
  String get voicemailEmptyText =>
      'आपके लिए संदेश और जिन मेलबॉक्स को आप सुन सकते हैं, वे यहाँ दिखते हैं.';

  @override
  String get voicemailEmptyTitle => 'कोई संदेश नहीं';
}
