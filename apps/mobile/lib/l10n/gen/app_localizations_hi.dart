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
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'फ़ाइलें जोड़ें';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'इस डिवाइस पर कैमरा उपलब्ध नहीं है।';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'फ़ाइल चुनें';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'फ़ोटो चुनें';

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
  String get chatDeliveryDelivered => 'पहुँचाया गया';

  @override
  String get chatDeliveryFailed => 'नहीं पहुँचा';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'भेजा गया';

  @override
  String get chatDepartment => 'विभाग';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'ड्राफ़्ट: $text';
  }

  @override
  String get chatEdit => 'बदलें';

  @override
  String get chatEdited => 'बदला गया';

  @override
  String get chatEditing => 'Editing your message';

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
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'प्रति संदेश अधिकतम $max फ़ाइलें।';
  }

  @override
  String get chatForbidden => 'आपके पास इसके लिए अनुमति नहीं है।';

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
  String get chatLinkOpenFailed => 'लिंक खोला नहीं जा सका।';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'पुराने संदेश लोड करें';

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
  String get chatMembers => 'सदस्य';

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
  String get chatMessageDeleted => 'यह संदेश हटा दिया गया।';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'संदेश';

  @override
  String get chatMute => 'म्यूट करें';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'नई बातचीत';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'नया संदेश';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'नई बातचीत';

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
  String get chatNotificationChannel => 'चैट संदेश';

  @override
  String get chatNotificationReply => 'जवाब दें';

  @override
  String get chatNotificationReplyHint => 'जवाब लिखें';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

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
  String get chatPeopleFailed => 'The people could not be loaded.';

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
  String get chatReopen => 'फिर खोलें';

  @override
  String get chatReply => 'जवाब दें';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'फिर से प्रयास करें';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'फ़ाइल सहेजें';

  @override
  String get chatSearchConversations => 'बातचीत खोजें';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'देखा गया';

  @override
  String get chatSend => 'भेजें';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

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
  String get chatStart => 'शुरू करें';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'ली गई';

  @override
  String get chatStateClosed => 'बंद';

  @override
  String get chatStateWaiting => 'प्रतीक्षा में';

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
  String get chatTake => 'लें';

  @override
  String get chatTakePhoto => 'फ़ोटो लें';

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
  String get chatUnmute => 'म्यूट हटाएँ';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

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
    return '$name (you)';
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
