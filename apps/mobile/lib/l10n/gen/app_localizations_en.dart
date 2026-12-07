// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get addAddress => 'Address';

  @override
  String get addChecking => 'Checking the address';

  @override
  String get addErrorCertificate =>
      'The certificate of this address is not valid, so the app does not connect.';

  @override
  String get addErrorEmpty => 'Type the address first.';

  @override
  String get addErrorHttp => 'The app only connects over https.';

  @override
  String get addErrorInvalid =>
      'This is not an address. Type it like pbx.example.com.';

  @override
  String get addErrorNetwork =>
      'The address cannot be reached. Check it and the connection.';

  @override
  String get addErrorNotNeopbx => 'No NeoPBX answers at this address.';

  @override
  String get addText =>
      'Type the address of your phone system. Your administrator can tell you what it is.';

  @override
  String get answer => 'Answer';

  @override
  String get askFirst => 'Ask first';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Back to the call';

  @override
  String get barSettings => 'Settings';

  @override
  String barSystem(String name) {
    return 'Phone system: $name. Switch';
  }

  @override
  String get call => 'Call';

  @override
  String get callAddNow => 'Add to call';

  @override
  String get callAddPerson => 'Add person';

  @override
  String get callAddTitle => 'Add a person to the call';

  @override
  String callCalledYou(String number) {
    return 'Called you from $number';
  }

  @override
  String get callControls => 'Call controls';

  @override
  String get callFindColleague => 'Find a colleague';

  @override
  String get callGood => 'Good connection';

  @override
  String get callHangUp => 'Hang up';

  @override
  String callHeldRow(String name) {
    return '$name, on hold. Swap to this call';
  }

  @override
  String get callHereNow => 'This call is here now';

  @override
  String get callHoldAnswer => 'Hold and answer';

  @override
  String callIncomingFrom(String name) {
    return 'Incoming call from $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Incoming on $line';
  }

  @override
  String get callJoin => 'Join';

  @override
  String get callMicOpen => 'Open phone settings';

  @override
  String get callMicText =>
      'NeoPBX needs the microphone to make and take calls. Turn on Microphone for NeoPBX in the phone’s settings, then come back.';

  @override
  String get callMicTitle => 'Allow the microphone';

  @override
  String get callMove => 'Move this call';

  @override
  String get callMoveBack => 'Move back to this phone';

  @override
  String get callMoveCall => 'Move call';

  @override
  String get callNoise => 'Noise suppression';

  @override
  String callNowOn(String device) {
    return 'Now on $device';
  }

  @override
  String callOnHold(String time) {
    return 'On hold $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'On $line from $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Reconnecting, $seconds s';
  }

  @override
  String get callReply => 'Reply with a message';

  @override
  String get callReplyBusy => 'I’m on another call. Please leave a message.';

  @override
  String get callReplyChat => 'Can you send me a chat message?';

  @override
  String get callReplyLater => 'I’ll call you back in a few minutes.';

  @override
  String get callReplyOwn => 'Or write your own';

  @override
  String get callReplySend => 'Send and decline';

  @override
  String callReplyTitle(String name) {
    return 'Reply to $name';
  }

  @override
  String get callResume => 'Resume';

  @override
  String get callSecondCall => 'Second call';

  @override
  String get callSendNow => 'Send now';

  @override
  String get callSendVoicemail => 'Send to voicemail';

  @override
  String get callSwap => 'Swap';

  @override
  String get callTonesSent => 'Tones sent';

  @override
  String get callTransfer => 'Transfer';

  @override
  String callTransferTitle(String name) {
    return 'Transfer $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Weak connection';

  @override
  String get callWeakNote => 'Weak connection: your network is losing audio';

  @override
  String callWith(String name) {
    return 'Call with $name';
  }

  @override
  String callYouCalled(String number) {
    return 'You called $number';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get chatEmptyText =>
      'Chats with your colleagues and messages from outside show up here.';

  @override
  String get chatEmptyTitle => 'No conversations yet';

  @override
  String get close => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonDone => 'Done';

  @override
  String get commonNobodyMatches => 'Nobody matches.';

  @override
  String get decline => 'Decline';

  @override
  String dialCallAgain(String name, String number) {
    return 'Call $name again, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Call $name';
  }

  @override
  String get dialErase => 'Delete the last character';

  @override
  String dialExtension(String number) {
    return 'Extension $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Call, fills in $name';
  }

  @override
  String get dialHash => 'Hash';

  @override
  String get dialNothingTyped => 'Nothing typed';

  @override
  String get dialPad => 'Dial pad';

  @override
  String get dialPlaceholder => 'Type a name or number';

  @override
  String get dialPlus => 'Add a plus sign';

  @override
  String get dialStar => 'Star';

  @override
  String get hold => 'Hold';

  @override
  String get keypad => 'Keypad';

  @override
  String get microphone => 'Microphone';

  @override
  String get mute => 'Mute';

  @override
  String get password => 'Password';

  @override
  String get recentEmptyText =>
      'Calls you make and take on any of your devices show up here.';

  @override
  String get recentEmptyTitle => 'No calls yet';

  @override
  String get recentOpenDialPad => 'Open the dial pad';

  @override
  String get record => 'Record';

  @override
  String get recoveryCode => 'Recovery code';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsClose => 'Close settings';

  @override
  String get settingsGallery => 'Component gallery';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get settingsRemove => 'Remove from this phone';

  @override
  String get settingsRemoveText =>
      'The app signs out and forgets this phone system. You can add it again later.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get settingsSameAsPhone => 'Same as the phone';

  @override
  String get settingsSignInAgain => 'Sign in again';

  @override
  String get settingsTitle => 'Settings';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get signIn => 'Sign in';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeText =>
      'Open your authenticator app and enter the six digits it shows for this phone system.';

  @override
  String get signInCodeTitle => 'Enter the code';

  @override
  String get signInErrorUnknown => 'Something went wrong. Try again.';

  @override
  String get signInMustEnrol =>
      'Your phone system asks for a second factor first. Set one up in the web console, then sign in here.';

  @override
  String get signInOtherAddress => 'Use another address';

  @override
  String signInProvider(String name) {
    return 'Sign in with $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'The sign-in through $name did not finish.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'This phone system cannot sign the app in through $name yet. Sign in with your password, or ask your administrator.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Sign in to $name';
  }

  @override
  String get signInUseAppCode => 'Use the code from the app';

  @override
  String get signInUseRecovery => 'Use a recovery code';

  @override
  String get signOut => 'Sign out';

  @override
  String get speaker => 'Speaker';

  @override
  String get statusAvailable => 'Available';

  @override
  String get statusAvailableDetail => 'Calls ring on all your devices';

  @override
  String get statusAway => 'Away';

  @override
  String get statusAwayDetail => 'Calls still ring, the team sees you are away';

  @override
  String statusChange(String status) {
    return 'Your status: $status. Change status';
  }

  @override
  String get statusDnd => 'Do not disturb';

  @override
  String get statusDndDetail => 'Calls go to voicemail';

  @override
  String get statusTitle => 'Your status';

  @override
  String get systemsAdd => 'Add a phone system';

  @override
  String systemsDetail(String name, String number) {
    return '$name, extension $number';
  }

  @override
  String get systemsHeading => 'Phone systems';

  @override
  String get systemsSignedOut => 'Signed out';

  @override
  String get systemsTitle => 'Phone system';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recent';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Voicemail';

  @override
  String get teamEmptyText => 'Your colleagues and their status show up here.';

  @override
  String get teamEmptyTitle => 'No colleagues to show';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get username => 'Username';

  @override
  String get voicemailEmptyText =>
      'Messages for you and the mailboxes you may hear show up here.';

  @override
  String get voicemailEmptyTitle => 'No messages';
}
