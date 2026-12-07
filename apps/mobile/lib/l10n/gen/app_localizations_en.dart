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
  String get addErrorCertificate => 'The certificate of this address is not valid, so the app does not connect.';

  @override
  String get addErrorEmpty => 'Type the address first.';

  @override
  String get addErrorHttp => 'The app only connects over https.';

  @override
  String get addErrorInvalid => 'This is not an address. Type it like pbx.example.com.';

  @override
  String get addErrorNetwork => 'The address cannot be reached. Check it and the connection.';

  @override
  String get addErrorNotNeopbx => 'No NeoPBX answers at this address.';

  @override
  String get addText => 'Type the address of your phone system. Your administrator can tell you what it is.';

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
  String get chatEmptyText => 'Chats with your colleagues and messages from outside show up here.';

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
  String get commonLoading => 'Loading...';

  @override
  String get commonNobodyMatches => 'Nobody matches.';

  @override
  String get commonNone => 'None';

  @override
  String get commonOff => 'Off';

  @override
  String get commonOn => 'On';

  @override
  String get commonReadOnlyPage => 'You can view this page but not change it.';

  @override
  String get commonRefresh => 'Refresh';

  @override
  String get commonRetry => 'Retry';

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
  String get errorNetwork => 'Could not reach the server. Check your connection and try again.';

  @override
  String get errorNoPermission => 'You don\'t have permission to do this. Ask an administrator.';

  @override
  String get errorTryAgain => 'Try again';

  @override
  String forwardingAllCallers(String when) {
    return '$when: all callers';
  }

  @override
  String get forwardingAllCallersShort => 'All callers';

  @override
  String get forwardingBoxUnknown => 'A mailbox you cannot see';

  @override
  String get forwardingBusyNow => 'Busy';

  @override
  String get forwardingCallerPattern => 'Callers';

  @override
  String get forwardingCallerPatternHint =>
      'A number, an extension, anonymous, or digits with * at the start or end. Empty for all callers.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Callers: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Choose a mailbox';

  @override
  String get forwardingChooseExtension => 'Choose an extension';

  @override
  String get forwardingColDays => 'Days';

  @override
  String get forwardingDaysEvery => 'Every day';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from to $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Monday to Friday';

  @override
  String get forwardingDaysWeekend => 'Weekend';

  @override
  String get forwardingDid => 'Number called';

  @override
  String get forwardingDidHint => 'Only calls to this number. Empty for every call.';

  @override
  String forwardingDidLine(String number) {
    return 'To $number';
  }

  @override
  String get forwardingDndNote => 'Do not disturb rings no device. Calls go where the rules below say, or end.';

  @override
  String get forwardingDuration => 'For how long';

  @override
  String get forwardingDurationHint => 'After this time the status goes back to the one before.';

  @override
  String get forwardingDurationNone => 'Until I change it';

  @override
  String get forwardingExceptionAdd => 'Add exception';

  @override
  String get forwardingExceptionAddTitle => 'Add exception';

  @override
  String get forwardingExceptionDelete => 'Delete';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Delete the exception $name? Its calls follow the status rules again.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Delete exception';

  @override
  String get forwardingExceptionDeleted => 'Exception deleted.';

  @override
  String get forwardingExceptionDestination => 'Where the calls go';

  @override
  String get forwardingExceptionEdit => 'Edit';

  @override
  String get forwardingExceptionEditTitle => 'Edit exception';

  @override
  String get forwardingExceptionName => 'Name';

  @override
  String get forwardingExceptionNameHint => 'For you to find it again, such as Hamburg office.';

  @override
  String get forwardingExceptionSave => 'Save exception';

  @override
  String get forwardingExceptionSaved => 'Exception saved.';

  @override
  String get forwardingExceptionUnnamed => 'Without a name';

  @override
  String get forwardingExceptionsEmpty => 'No exceptions. Every call follows the status rules.';

  @override
  String get forwardingExceptionsNote =>
      'Exceptions come before the status rules, in this order. The first that matches the caller, the number and the time takes the call.';

  @override
  String get forwardingExceptionsTitle => 'Exceptions';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: callers from outside';
  }

  @override
  String get forwardingFrom => 'From';

  @override
  String get forwardingHoursInvalid => 'Enter both times, or neither, and two different times.';

  @override
  String get forwardingHoursNote =>
      'No days means every day. Without times the whole day counts. Times are in the zone of the department.';

  @override
  String get forwardingHoursTitle => 'Days and hours';

  @override
  String get forwardingIgnoreRingGroups => 'Leave me out of ring group calls';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: callers of this phone system';
  }

  @override
  String get forwardingLoadFailed => 'This could not be loaded.';

  @override
  String get forwardingMessage => 'Message';

  @override
  String get forwardingMessageHint => 'Others see it next to your status, such as Back at 2 pm.';

  @override
  String get forwardingMobileConfirm => 'Accept calls on the mobile with 1';

  @override
  String get forwardingMobileConfirmHint =>
      'The mobile hears a tone and takes the call with 1. A call taken by voicemail on the mobile then counts as not answered.';

  @override
  String get forwardingMobileNumber => 'Mobile number';

  @override
  String get forwardingMobileNumberHint =>
      'The number My mobile rings. The call goes out like a call you make, with your call barring.';

  @override
  String get forwardingMobileTitle => 'My mobile';

  @override
  String get forwardingMultipleCalls => 'Accept more calls while on a call';

  @override
  String get forwardingMultipleCallsHint => 'Off: while you are on a call, new calls take the busy rule.';

  @override
  String get forwardingNameCustom1 => 'Name of the first own status';

  @override
  String get forwardingNameCustom2 => 'Name of the second own status';

  @override
  String get forwardingNamesNote => 'Your names for the two own statuses. Empty takes the name the phone system uses.';

  @override
  String get forwardingNamesTitle => 'Status names';

  @override
  String get forwardingNoExtension =>
      'Your account has no extension, so it has no status or forwarding. Ask an administrator for one.';

  @override
  String get forwardingPush => 'Notify the apps of incoming calls';

  @override
  String get forwardingQueues => 'Queues';

  @override
  String get forwardingQueuesHint => 'What this status does to your queue logins.';

  @override
  String get forwardingQueuesKeep => 'Keep as they are';

  @override
  String get forwardingQueuesLogIn => 'Log in to my queues';

  @override
  String get forwardingQueuesLogOut => 'Log out of my queues';

  @override
  String get forwardingRingDevices => 'Ring my devices';

  @override
  String get forwardingRingDevicesHint => 'Off sends every call to the no answer rule at once.';

  @override
  String get forwardingRingMobile => 'Ring my mobile at the same time';

  @override
  String get forwardingRingMobileHint => 'Needs a mobile number below.';

  @override
  String get forwardingRingSeconds => 'Ring time in seconds';

  @override
  String get forwardingRingSecondsHint =>
      'How long the devices ring before a call counts as not answered. 0 takes the extension\'s ring time.';

  @override
  String get forwardingRingSecondsInvalid => 'The ring time is 0, or 5 to 600 seconds.';

  @override
  String get forwardingRulesNote =>
      'Pick a status, then say where its calls go. Callers of this phone system and callers from outside can go to different places.';

  @override
  String get forwardingRulesTitle => 'Forwarding by status';

  @override
  String get forwardingSameForAll => 'Same for all callers';

  @override
  String get forwardingSave => 'Save forwarding';

  @override
  String get forwardingSaveFailed => 'The forwarding could not be saved.';

  @override
  String get forwardingSaved => 'Forwarding saved.';

  @override
  String get forwardingSendTo => 'Send the calls to';

  @override
  String get forwardingStatusCustom1 => 'Lunch';

  @override
  String get forwardingStatusCustom2 => 'Business trip';

  @override
  String get forwardingTargetBusy => 'Busy signal';

  @override
  String get forwardingTargetExtension => 'Another extension';

  @override
  String get forwardingTargetExternal => 'Outside number';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'A rule of $status misses its extension or number.';
  }

  @override
  String get forwardingTargetMissing => 'Choose an extension or enter a number.';

  @override
  String get forwardingTargetMyMobile => 'My mobile';

  @override
  String get forwardingTargetNone => 'Nowhere, end the call';

  @override
  String get forwardingTargetVoicemail => 'Voicemail';

  @override
  String get forwardingTo => 'To';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Until $at, then $status';
  }

  @override
  String get forwardingWhenBusy => 'When busy';

  @override
  String get forwardingWhenBusyHint => 'When you take no more calls or decline one.';

  @override
  String get forwardingWhenNoAnswer => 'When nobody answers';

  @override
  String get forwardingWhenNoAnswerHint => 'After the ring time, or at once when no device rings.';

  @override
  String get forwardingWhenUnregistered => 'When no device is online';

  @override
  String get forwardingWhenUnregisteredHint => 'When none of your phones, apps or web callers is signed in.';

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
  String get recentEmptyText => 'Calls you make and take on any of your devices show up here.';

  @override
  String get recentEmptyTitle => 'No calls yet';

  @override
  String get recentOpenDialPad => 'Open the dial pad';

  @override
  String get record => 'Record';

  @override
  String get recoveryCode => 'Recovery code';

  @override
  String get sessionsEmpty => 'No sessions.';

  @override
  String get sessionsEnd => 'End';

  @override
  String get sessionsEndFailed => 'Could not end the session.';

  @override
  String sessionsLastSeen(String time) {
    return 'Last seen: $time';
  }

  @override
  String get sessionsLoadFailed => 'Could not load the sessions.';

  @override
  String get sessionsOwnNote => 'Where your account is signed in now.';

  @override
  String get sessionsSignOutEverywhere => 'Sign out everywhere…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Every session of your account ends, this one too. You then sign in again.';

  @override
  String sessionsStartedAt(String date) {
    return 'Signed in $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Signed in $date from $ip';
  }

  @override
  String get sessionsTitle => 'Sessions';

  @override
  String get sessionsUnknownDevice => 'Unknown browser';

  @override
  String get settingsAbout => 'About';

  @override
  String get settingsAllowNotifications => 'Allow notifications';

  @override
  String get settingsAppLock => 'App lock';

  @override
  String get settingsAppLock15m => '15 minutes';

  @override
  String get settingsAppLock1m => '1 minute';

  @override
  String get settingsAppLock30m => '30 minutes';

  @override
  String get settingsAppLock5m => '5 minutes';

  @override
  String get settingsAppLockAfter => 'Lock after';

  @override
  String get settingsAppLockHint =>
      'Locks opening the app with fingerprint, face or the phone’s screen lock, and hides content in the app switcher. Incoming calls and notifications still appear.';

  @override
  String get settingsAppLockImmediately => 'Immediately';

  @override
  String get settingsAppLockUnavailable =>
      'Set up fingerprint, face unlock or a screen lock in the phone settings first.';

  @override
  String get settingsAppLockedReason => 'Unlock NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX is locked';

  @override
  String get settingsAppUnlock => 'Unlock';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsCallWaiting => 'Call waiting';

  @override
  String get settingsCallWaitingHint => 'Allow a second call to ring while you are on a call.';

  @override
  String get settingsCalls => 'Calls';

  @override
  String get settingsClose => 'Close settings';

  @override
  String get settingsDefaultRoute => 'Default audio route';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'No registered devices.';

  @override
  String get settingsDevicesHeading => 'Registered devices';

  @override
  String get settingsDevicesNoPermission => 'Only administrators can list the devices on this phone system.';

  @override
  String get settingsDiagnostics => 'Save diagnostics';

  @override
  String get settingsDiagnosticsFailed => 'Could not save the diagnostics file.';

  @override
  String get settingsDiagnosticsHint => 'Writes a file without tokens, phone numbers or names.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostics saved to $path.';
  }

  @override
  String get settingsForwarding => 'Forwarding';

  @override
  String get settingsForwardingTitle => 'Status and forwarding';

  @override
  String get settingsGallery => 'Component gallery';

  @override
  String get settingsInputLevel => 'Input level';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLicences => 'Licences';

  @override
  String get settingsLicencesNotices => 'Third-party notices';

  @override
  String get settingsLicencesPackages => 'Packages';

  @override
  String get settingsMoveDown => 'Move down';

  @override
  String get settingsMoveUp => 'Move up';

  @override
  String get settingsNoiseDefault => 'Noise suppression by default';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotifyCalls => 'Incoming calls';

  @override
  String get settingsNotifyCallsHint => 'Always on so you do not miss a call.';

  @override
  String get settingsNotifyMessages => 'Messages';

  @override
  String get settingsNotifyMissed => 'Missed calls';

  @override
  String get settingsNotifyPermissionOff => 'Notifications are off in the phone settings.';

  @override
  String get settingsNotifyVoicemail => 'Voicemail';

  @override
  String get settingsOpenPhoneSettings => 'Open phone settings';

  @override
  String get settingsPermissionDefault => 'Not asked yet';

  @override
  String get settingsPermissionDenied => 'Blocked';

  @override
  String get settingsPermissionGranted => 'Allowed';

  @override
  String get settingsPhoneCallList => 'Show calls in the phone’s own call list';

  @override
  String get settingsPhoneSystemActive => 'Dial pad calls from here';

  @override
  String get settingsPhoneSystemName => 'Name on this phone';

  @override
  String get settingsPhoneSystemRename => 'Rename';

  @override
  String get settingsPhoneSystemRenameTitle => 'Rename phone system';

  @override
  String get settingsPlayTone => 'Play the ring tone';

  @override
  String get settingsRemove => 'Remove from this phone';

  @override
  String get settingsRemoveText => 'The app signs out and forgets this phone system. You can add it again later.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get settingsRingTone => 'Ring tone';

  @override
  String get settingsRingToneSystem => 'Phone’s default';

  @override
  String get settingsRouteBluetooth => 'Bluetooth or headset';

  @override
  String get settingsRouteEarpiece => 'Phone';

  @override
  String get settingsRouteSpeaker => 'Speaker';

  @override
  String get settingsRunSetup => 'Run setup again';

  @override
  String get settingsSameAsPhone => 'Same as the phone';

  @override
  String get settingsSecurity => 'Security';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: version unavailable';
  }

  @override
  String get settingsSessionsAndDevices => 'Sessions and devices';

  @override
  String get settingsSessionsThisPhone => 'This phone';

  @override
  String get settingsSignInAgain => 'Sign in again';

  @override
  String get settingsSignOutPhone => 'Sign out of this phone';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'You will stop getting calls from $name on this phone until you sign in again.';
  }

  @override
  String get settingsStopTest => 'Stop';

  @override
  String get settingsTestMic => 'Test the microphone';

  @override
  String get settingsTestSpeaker => 'Play a test tone';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsTextSizeHint => 'Follows the phone’s text size setting.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsToneBright => 'Bright';

  @override
  String get settingsToneChord => 'Chord';

  @override
  String get settingsToneClassic => 'Classic';

  @override
  String get settingsToneSoft => 'Soft';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get setupAudioText => 'Say something. The bar moves when the microphone hears you.';

  @override
  String get setupAudioTitle => 'Test your audio';

  @override
  String get setupMicAllow => 'Allow microphone';

  @override
  String get setupMicAllowed => 'Microphone allowed.';

  @override
  String get setupMicText =>
      'NeoPBX needs the microphone to make and take calls. Audio is only sent while a call is up.';

  @override
  String get setupNotificationsAllowed => 'Notifications allowed.';

  @override
  String get setupNotificationsText =>
      'NeoPBX uses notifications to tell you about incoming calls, messages and voicemail.';

  @override
  String get setupPlayTestSound => 'Play a test sound';

  @override
  String get setupSkip => 'Skip';

  @override
  String get setupStart => 'Start';

  @override
  String setupStep(String current, String total) {
    return 'Step $current of $total';
  }

  @override
  String get setupSystemText =>
      'Calls from the dial pad go through this phone system. You can add another one later in Settings.';

  @override
  String get setupSystemTitle => 'Choose your phone system';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeText => 'Open your authenticator app and enter the six digits it shows for this phone system.';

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
  String get statusClear => 'Clear status';

  @override
  String get statusCustomTime => 'Pick a time';

  @override
  String get statusDnd => 'Do not disturb';

  @override
  String get statusDndDetail => 'Calls go to voicemail';

  @override
  String get statusDuration1h => '1 hour';

  @override
  String get statusDuration2h => '2 hours';

  @override
  String get statusDuration30m => '30 minutes';

  @override
  String get statusDuration4h => '4 hours';

  @override
  String get statusDuration8h => '8 hours';

  @override
  String get statusNoRingDetail => 'Calls do not ring on your devices';

  @override
  String get statusRevertTo => 'Then switch back to';

  @override
  String get statusSave => 'Save';

  @override
  String get statusTitle => 'Your status';

  @override
  String statusUntilShort(String time) {
    return 'until $time';
  }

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
  String get voicemailEmptyText => 'Messages for you and the mailboxes you may hear show up here.';

  @override
  String get voicemailEmptyTitle => 'No messages';
}
