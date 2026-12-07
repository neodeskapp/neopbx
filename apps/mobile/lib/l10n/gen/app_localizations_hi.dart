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
  String get chatActionFailed => 'यह काम नहीं कर सका। फिर प्रयास करें।';

  @override
  String get chatAddMember => 'जोड़ें';

  @override
  String get chatAddPeople => 'लोग जोड़ें';

  @override
  String get chatAttach => 'फ़ाइलें जोड़ें';

  @override
  String get chatAttachedFiles => 'जुड़ी हुई फ़ाइलें';

  @override
  String get chatBackToList => 'बातचीत सूची पर लौटें';

  @override
  String get chatCameraUnavailable => 'इस डिवाइस पर कैमरा उपलब्ध नहीं है।';

  @override
  String get chatCancelEdit => 'बदलाव रोकें';

  @override
  String get chatCancelReply => 'उत्तर देना रोकें';

  @override
  String get chatChooseFile => 'फ़ाइल चुनें';

  @override
  String get chatChooseMembers => 'सदस्य चुनें';

  @override
  String get chatChoosePerson => 'कोई व्यक्ति चुनें';

  @override
  String get chatChoosePhoto => 'फ़ोटो चुनें';

  @override
  String get chatClose => 'निपटाया चिह्नित करें';

  @override
  String get chatCloseText => 'यह खुली सूचियों से हट जाती है। इस व्यक्ति का नया संदेश नई बातचीत शुरू करता है।';

  @override
  String chatCloseTitle(String title) {
    return '$title को निपटाया चिह्नित करें?';
  }

  @override
  String get chatClosedDone => 'बातचीत निपटाई गई चिह्नित की गई।';

  @override
  String get chatClosedNotice => 'यह बातचीत निपटाई जा चुकी है। उत्तर देने के लिए इसे फिर खोलें।';

  @override
  String get chatContactOptedOut => 'संदेश नहीं चाहता (STOP)';

  @override
  String get chatConversationActions => 'बातचीत की क्रियाएँ';

  @override
  String get chatConversations => 'बातचीत';

  @override
  String get chatCopied => 'क्लिपबोर्ड पर कॉपी किया गया';

  @override
  String get chatCopy => 'कॉपी करें';

  @override
  String get chatDayToday => 'आज';

  @override
  String get chatDayYesterday => 'कल';

  @override
  String get chatDelete => 'हटाएँ';

  @override
  String get chatDeleteMessage => 'संदेश हटाएँ';

  @override
  String get chatDeleteMessageText =>
      'बातचीत में सभी को दिखेगा कि एक संदेश हटाया गया। इसका टेक्स्ट और फ़ाइलें हट जाएँगी।';

  @override
  String get chatDeleteMessageTitle => 'यह संदेश हटाएँ?';

  @override
  String get chatDeleteText => 'बातचीत के सभी संदेश और फ़ाइलें सबके लिए हटा दी जाएँगी।';

  @override
  String chatDeleteTitle(String title) {
    return '$title हटाएँ?';
  }

  @override
  String get chatDeliveryDelivered => 'पहुँचाया गया';

  @override
  String get chatDeliveryFailed => 'नहीं पहुँचा';

  @override
  String get chatDeliveryQueued => 'भेजने की प्रतीक्षा में';

  @override
  String get chatDeliverySent => 'भेजा गया';

  @override
  String get chatDepartment => 'विभाग';

  @override
  String get chatDepartmentConversation => 'विभाग में सभी';

  @override
  String chatDraftPrefix(String text) {
    return 'ड्राफ़्ट: $text';
  }

  @override
  String get chatEdit => 'बदलें';

  @override
  String get chatEdited => 'बदला गया';

  @override
  String get chatEditing => 'आपका संदेश बदला जा रहा है';

  @override
  String get chatEmptyText => 'सहकर्मियों के साथ चैट और बाहर से आए संदेश यहाँ दिखते हैं.';

  @override
  String get chatEmptyTitle => 'अभी कोई बातचीत नहीं';

  @override
  String get chatExtension => 'एक्सटेंशन';

  @override
  String get chatFileOpenFailed => 'फ़ाइल खोली नहीं जा सकी।';

  @override
  String chatFileTooLarge(String max) {
    return 'फ़ाइल $max से बड़ी है।';
  }

  @override
  String get chatFileTypeNotAllowed => 'इस प्रकार की फ़ाइल की अनुमति नहीं है।';

  @override
  String chatFilesCount(String count) {
    return 'फ़ाइलें: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'प्रति संदेश अधिकतम $max फ़ाइलें।';
  }

  @override
  String get chatForbidden => 'आपके पास इसके लिए अनुमति नहीं है।';

  @override
  String get chatGroupTitle => 'समूह का नाम';

  @override
  String get chatLeave => 'छोड़ें';

  @override
  String get chatLeaveText => 'अब आपको यह समूह और इसके संदेश नहीं दिखेंगे।';

  @override
  String chatLeaveTitle(String title) {
    return '$title छोड़ें?';
  }

  @override
  String get chatLinkOpenFailed => 'लिंक खोला नहीं जा सका।';

  @override
  String get chatLoadFailed => 'चैट लोड नहीं हो सका।';

  @override
  String get chatLoadOlder => 'पुराने संदेश लोड करें';

  @override
  String get chatLoadingConversations => 'बातचीत लोड हो रही हैं।';

  @override
  String get chatLoadingMembers => 'सदस्य लोड हो रहे हैं।';

  @override
  String get chatLoadingMessages => 'संदेश लोड हो रहे हैं।';

  @override
  String get chatLoadingPeople => 'लोग लोड हो रहे हैं।';

  @override
  String chatLost(String title) {
    return 'अब आपको बातचीत $title नहीं दिखती।';
  }

  @override
  String get chatMakeAdmin => 'व्यवस्थापक बनाएँ';

  @override
  String get chatMakeMember => 'सदस्य बनाएँ';

  @override
  String get chatMakeOwner => 'समूह सौंपें';

  @override
  String chatMemberActions(String name) {
    return '$name के लिए क्रियाएँ';
  }

  @override
  String get chatMembers => 'सदस्य';

  @override
  String chatMembersCount(String count) {
    return 'सदस्य: $count';
  }

  @override
  String get chatMembersFailed => 'सदस्य लोड नहीं हो सके।';

  @override
  String chatMembersTitle(String title) {
    return '$title के सदस्य';
  }

  @override
  String get chatMessageActions => 'संदेश की क्रियाएँ';

  @override
  String get chatMessageDeleted => 'यह संदेश हटा दिया गया।';

  @override
  String chatMessageTo(String title) {
    return '$title को संदेश';
  }

  @override
  String chatMessagesLabel(String title) {
    return '$title के साथ संदेश';
  }

  @override
  String get chatMessagesMatching => 'संदेश';

  @override
  String get chatMute => 'म्यूट करें';

  @override
  String get chatMuted => 'म्यूट किया गया। किसी संदेश में आपका नाम आने पर ही सूचना मिलेगी।';

  @override
  String get chatNew => 'नई बातचीत';

  @override
  String get chatNewDirect => 'एक व्यक्ति';

  @override
  String get chatNewGroup => 'एक समूह';

  @override
  String get chatNewKind => 'बातचीत का प्रकार';

  @override
  String get chatNewMessage => 'नया संदेश';

  @override
  String chatNewMessageFrom(String name) {
    return '$name से नया संदेश';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'नई बातचीत';

  @override
  String get chatNoConversation => 'कोई बातचीत खुली नहीं है';

  @override
  String get chatNoConversationsFiltered => 'कोई बातचीत मेल नहीं खाई।';

  @override
  String get chatNoMembers => 'कोई सदस्य नहीं।';

  @override
  String get chatNoMessages => 'अभी कोई संदेश नहीं है। पहला संदेश लिखें।';

  @override
  String get chatNoPeople => 'अभी ऐसा कोई नहीं है जिससे आप चैट कर सकें।';

  @override
  String get chatNoPeopleFound => 'कोई मेल नहीं खाया।';

  @override
  String get chatNoPermission => 'आपको यह करने की अनुमति नहीं है। किसी व्यवस्थापक से पूछें।';

  @override
  String get chatNoSmsNumbers => 'आपका कोई भी नंबर अभी SMS प्राप्त नहीं करता।';

  @override
  String get chatNotificationChannel => 'चैट संदेश';

  @override
  String get chatNotificationReply => 'जवाब दें';

  @override
  String get chatNotificationReplyHint => 'जवाब लिखें';

  @override
  String get chatNumbersFailed => 'SMS नंबर लोड नहीं हो सके।';

  @override
  String get chatOffline => 'ऑफ़लाइन';

  @override
  String get chatOfflineQueued => 'कनेक्शन की प्रतीक्षा में';

  @override
  String get chatOnline => 'ऑनलाइन';

  @override
  String get chatOpen => 'खोलें';

  @override
  String get chatOpenFile => 'फ़ाइल खोलें';

  @override
  String get chatPeopleFailed => 'लोग लोड नहीं हो सके।';

  @override
  String chatPersonInfo(String name) {
    return '$name का विवरण';
  }

  @override
  String get chatPick => 'सूची से कोई बातचीत चुनें।';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'त्वरित जवाब';

  @override
  String get chatReadOnlyNotice => 'उत्तर देने के लिए बातचीत अपने हाथ में लें।';

  @override
  String chatRemoveFile(String name) {
    return '$name हटाएँ';
  }

  @override
  String get chatRemoveMember => 'हटाएँ';

  @override
  String get chatRemoveMemberText => 'उन्हें अब यह समूह और इसके संदेश नहीं दिखेंगे।';

  @override
  String chatRemoveMemberTitle(String name) {
    return '$name को हटाएँ?';
  }

  @override
  String get chatRename => 'नाम बदलें';

  @override
  String get chatRenameTitle => 'समूह का नाम बदलें';

  @override
  String get chatReopen => 'फिर खोलें';

  @override
  String get chatReply => 'जवाब दें';

  @override
  String chatReplyingTo(String name) {
    return '$name को उत्तर';
  }

  @override
  String get chatRetry => 'फिर से प्रयास करें';

  @override
  String get chatRoleAdmin => 'व्यवस्थापक';

  @override
  String get chatRoleMember => 'सदस्य';

  @override
  String get chatRoleOwner => 'स्वामी';

  @override
  String get chatSaveEdit => 'सहेजें';

  @override
  String get chatSaveFile => 'फ़ाइल सहेजें';

  @override
  String get chatSearchConversations => 'बातचीत खोजें';

  @override
  String get chatSearchPeople => 'लोग खोजें';

  @override
  String get chatSeen => 'देखा गया';

  @override
  String get chatSend => 'भेजें';

  @override
  String get chatSendFailed => 'संदेश भेजा नहीं जा सका।';

  @override
  String get chatSending => 'भेजा जा रहा है';

  @override
  String get chatShowAll => 'सभी';

  @override
  String get chatShowClosed => 'बंद';

  @override
  String get chatShowExternal => 'ग्राहक';

  @override
  String get chatShowLabel => 'दिखाएँ';

  @override
  String get chatShowMine => 'मेरी';

  @override
  String get chatShowTeam => 'टीम';

  @override
  String get chatShowWaiting => 'प्रतीक्षा में';

  @override
  String get chatSignedOut => 'संदेश पढ़ने और भेजने के लिए फिर से साइन इन करें।';

  @override
  String get chatSmsFirstMessage => 'पहला संदेश';

  @override
  String get chatSmsFrom => 'इस नंबर से भेजें';

  @override
  String get chatSmsTo => 'इस नंबर पर';

  @override
  String get chatSmsToHint => 'जैसे आप डायल करते हैं, जैसे 030 23125821।';

  @override
  String chatSmsVia(String number) {
    return '$number को SMS';
  }

  @override
  String get chatSomeone => 'कोई व्यक्ति';

  @override
  String get chatStart => 'शुरू करें';

  @override
  String get chatStartFailed => 'बातचीत शुरू नहीं हो सकी।';

  @override
  String get chatStateActive => 'ली गई';

  @override
  String get chatStateClosed => 'बंद';

  @override
  String get chatStateWaiting => 'प्रतीक्षा में';

  @override
  String chatSystemClosed(String name) {
    return '$name ने बातचीत को निपटाया चिह्नित किया।';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return '$days दिनों तक कोई संदेश न आने पर बंद किया गया।';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name फिर से संदेश चाहते हैं।';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name ने आगे संदेश न भेजने का अनुरोध किया।';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name ने समूह $title शुरू किया।';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name ने समूह का नाम बदलकर $title किया।';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name ने $member को जोड़ा।';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name ने समूह छोड़ दिया।';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name ने $member को हटाया।';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name ने $member को व्यवस्थापक बनाया।';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name ने $member को सदस्य बनाया।';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name ने समूह $member को सौंपा।';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name ने बातचीत फिर से खोली।';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name ने बातचीत ले ली।';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name ने बातचीत को वापस $to भेजा।';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name ने बातचीत $to को सौंपी।';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'लें';

  @override
  String get chatTakePhoto => 'फ़ोटो लें';

  @override
  String chatTakenBy(String name) {
    return '$name के साथ';
  }

  @override
  String chatTooLong(String max) {
    return 'संदेश $max अक्षरों से लंबा है।';
  }

  @override
  String get chatTranscriptHint => 'मेल न भेजने के लिए खाली छोड़ें।';

  @override
  String get chatTranscriptTo => 'प्रतिलेख इस मेल पर भेजें';

  @override
  String get chatTransfer => 'सौंपें';

  @override
  String chatTransferBack(String name) {
    return 'वापस $name पर, जहाँ पहला उत्तर देने वाला इसे ले लेता है';
  }

  @override
  String get chatTransferFailed => 'बातचीत सौंपी नहीं जा सकी।';

  @override
  String chatTransferTitle(String title) {
    return '$title सौंपें';
  }

  @override
  String chatTypingMany(String count) {
    return 'टाइप करने वाले लोग: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name टाइप कर रहे हैं।';
  }

  @override
  String get chatUnmute => 'म्यूट हटाएँ';

  @override
  String get chatUploadFailed => 'फ़ाइल अपलोड नहीं हो सकी।';

  @override
  String chatUploading(String percent) {
    return 'अपलोड हो रहा है, $percent%';
  }

  @override
  String get chatWriteMessage => 'संदेश लिखें';

  @override
  String get chatYou => 'आप';

  @override
  String chatYouNamed(String name) {
    return '$name (आप)';
  }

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
  String get settingsRemoveText => 'ऐप साइन आउट करके यह फ़ोन सिस्टम भूल जाता है. आप इसे बाद में फिर जोड़ सकते हैं.';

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
  String get voicemailEmptyText => 'आपके लिए संदेश और जिन मेलबॉक्स को आप सुन सकते हैं, वे यहाँ दिखते हैं.';

  @override
  String get voicemailEmptyTitle => 'कोई संदेश नहीं';
}
