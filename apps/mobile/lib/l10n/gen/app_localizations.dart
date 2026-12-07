import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_id.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_th.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('cs'),
    Locale('da'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fi'),
    Locale('fr'),
    Locale('hi'),
    Locale('hu'),
    Locale('id'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nb'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ro'),
    Locale('sv'),
    Locale('th'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// Product key mobile.add.address
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get addAddress;

  /// Product key mobile.add.checking
  ///
  /// In en, this message translates to:
  /// **'Checking the address'**
  String get addChecking;

  /// Product key mobile.add.error_certificate
  ///
  /// In en, this message translates to:
  /// **'The certificate of this address is not valid, so the app does not connect.'**
  String get addErrorCertificate;

  /// Product key mobile.add.error_empty
  ///
  /// In en, this message translates to:
  /// **'Type the address first.'**
  String get addErrorEmpty;

  /// Product key mobile.add.error_http
  ///
  /// In en, this message translates to:
  /// **'The app only connects over https.'**
  String get addErrorHttp;

  /// Product key mobile.add.error_invalid
  ///
  /// In en, this message translates to:
  /// **'This is not an address. Type it like pbx.example.com.'**
  String get addErrorInvalid;

  /// Product key mobile.add.error_network
  ///
  /// In en, this message translates to:
  /// **'The address cannot be reached. Check it and the connection.'**
  String get addErrorNetwork;

  /// Product key mobile.add.error_not_neopbx
  ///
  /// In en, this message translates to:
  /// **'No NeoPBX answers at this address.'**
  String get addErrorNotNeopbx;

  /// Product key mobile.add.text
  ///
  /// In en, this message translates to:
  /// **'Type the address of your phone system. Your administrator can tell you what it is.'**
  String get addText;

  /// Product key webcaller.incoming.answer
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get answer;

  /// Product key webcaller.transfer.ask_first
  ///
  /// In en, this message translates to:
  /// **'Ask first'**
  String get askFirst;

  /// Product key webcaller.settings.audio
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get audio;

  /// Product key webcaller.back_to_call
  ///
  /// In en, this message translates to:
  /// **'Back to the call'**
  String get backToCall;

  /// Product key mobile.bar.settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get barSettings;

  /// Product key mobile.bar.system
  ///
  /// In en, this message translates to:
  /// **'Phone system: {name}. Switch'**
  String barSystem(String name);

  /// Product key webcaller.call_button
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// Product key mobile.call.add_now
  ///
  /// In en, this message translates to:
  /// **'Add to call'**
  String get callAddNow;

  /// Product key mobile.call.add_person
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get callAddPerson;

  /// Product key mobile.call.add_title
  ///
  /// In en, this message translates to:
  /// **'Add a person to the call'**
  String get callAddTitle;

  /// Product key mobile.call.called_you
  ///
  /// In en, this message translates to:
  /// **'Called you from {number}'**
  String callCalledYou(String number);

  /// Product key webcaller.call.controls
  ///
  /// In en, this message translates to:
  /// **'Call controls'**
  String get callControls;

  /// Product key mobile.call.find_colleague
  ///
  /// In en, this message translates to:
  /// **'Find a colleague'**
  String get callFindColleague;

  /// Product key mobile.call.good
  ///
  /// In en, this message translates to:
  /// **'Good connection'**
  String get callGood;

  /// Product key mobile.call.hang_up
  ///
  /// In en, this message translates to:
  /// **'Hang up'**
  String get callHangUp;

  /// Product key mobile.call.held_row
  ///
  /// In en, this message translates to:
  /// **'{name}, on hold. Swap to this call'**
  String callHeldRow(String name);

  /// Product key mobile.call.here_now
  ///
  /// In en, this message translates to:
  /// **'This call is here now'**
  String get callHereNow;

  /// Product key mobile.call.hold_answer
  ///
  /// In en, this message translates to:
  /// **'Hold and answer'**
  String get callHoldAnswer;

  /// Product key mobile.call.incoming_from
  ///
  /// In en, this message translates to:
  /// **'Incoming call from {name}'**
  String callIncomingFrom(String name);

  /// Product key mobile.call.incoming_on
  ///
  /// In en, this message translates to:
  /// **'Incoming on {line}'**
  String callIncomingOn(String line);

  /// Product key mobile.call.join
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get callJoin;

  /// Product key mobile.call.mic_open
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get callMicOpen;

  /// Product key mobile.call.mic_text
  ///
  /// In en, this message translates to:
  /// **'NeoPBX needs the microphone to make and take calls. Turn on Microphone for NeoPBX in the phone’s settings, then come back.'**
  String get callMicText;

  /// Product key mobile.call.mic_title
  ///
  /// In en, this message translates to:
  /// **'Allow the microphone'**
  String get callMicTitle;

  /// Product key mobile.call.move
  ///
  /// In en, this message translates to:
  /// **'Move this call'**
  String get callMove;

  /// Product key mobile.call.move_back
  ///
  /// In en, this message translates to:
  /// **'Move back to this phone'**
  String get callMoveBack;

  /// Product key mobile.call.move_call
  ///
  /// In en, this message translates to:
  /// **'Move call'**
  String get callMoveCall;

  /// Product key mobile.call.noise
  ///
  /// In en, this message translates to:
  /// **'Noise suppression'**
  String get callNoise;

  /// Product key mobile.call.now_on
  ///
  /// In en, this message translates to:
  /// **'Now on {device}'**
  String callNowOn(String device);

  /// Product key mobile.call.on_hold
  ///
  /// In en, this message translates to:
  /// **'On hold {time}'**
  String callOnHold(String time);

  /// Product key mobile.call.on_line_from
  ///
  /// In en, this message translates to:
  /// **'On {line} from {number}'**
  String callOnLineFrom(String line, String number);

  /// Product key mobile.call.reconnecting
  ///
  /// In en, this message translates to:
  /// **'Reconnecting, {seconds} s'**
  String callReconnecting(String seconds);

  /// Product key mobile.call.reply
  ///
  /// In en, this message translates to:
  /// **'Reply with a message'**
  String get callReply;

  /// Product key mobile.call.reply_busy
  ///
  /// In en, this message translates to:
  /// **'I’m on another call. Please leave a message.'**
  String get callReplyBusy;

  /// Product key mobile.call.reply_chat
  ///
  /// In en, this message translates to:
  /// **'Can you send me a chat message?'**
  String get callReplyChat;

  /// Product key mobile.call.reply_later
  ///
  /// In en, this message translates to:
  /// **'I’ll call you back in a few minutes.'**
  String get callReplyLater;

  /// Product key mobile.call.reply_own
  ///
  /// In en, this message translates to:
  /// **'Or write your own'**
  String get callReplyOwn;

  /// Product key mobile.call.reply_send
  ///
  /// In en, this message translates to:
  /// **'Send and decline'**
  String get callReplySend;

  /// Product key mobile.call.reply_title
  ///
  /// In en, this message translates to:
  /// **'Reply to {name}'**
  String callReplyTitle(String name);

  /// Product key mobile.call.resume
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get callResume;

  /// Product key mobile.call.second_call
  ///
  /// In en, this message translates to:
  /// **'Second call'**
  String get callSecondCall;

  /// Product key mobile.call.send_now
  ///
  /// In en, this message translates to:
  /// **'Send now'**
  String get callSendNow;

  /// Product key mobile.call.send_voicemail
  ///
  /// In en, this message translates to:
  /// **'Send to voicemail'**
  String get callSendVoicemail;

  /// Product key mobile.call.swap
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get callSwap;

  /// Product key mobile.call.tones_sent
  ///
  /// In en, this message translates to:
  /// **'Tones sent'**
  String get callTonesSent;

  /// Product key mobile.call.transfer
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get callTransfer;

  /// Product key mobile.call.transfer_title
  ///
  /// In en, this message translates to:
  /// **'Transfer {name}'**
  String callTransferTitle(String name);

  /// Product key mobile.call.video
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get callVideo;

  /// Product key mobile.call.weak
  ///
  /// In en, this message translates to:
  /// **'Weak connection'**
  String get callWeak;

  /// Product key mobile.call.weak_note
  ///
  /// In en, this message translates to:
  /// **'Weak connection: your network is losing audio'**
  String get callWeakNote;

  /// Product key mobile.call.with
  ///
  /// In en, this message translates to:
  /// **'Call with {name}'**
  String callWith(String name);

  /// Product key mobile.call.you_called
  ///
  /// In en, this message translates to:
  /// **'You called {number}'**
  String callYouCalled(String number);

  /// Product key common.cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Product key mobile.chat.empty_text
  ///
  /// In en, this message translates to:
  /// **'Chats with your colleagues and messages from outside show up here.'**
  String get chatEmptyText;

  /// Product key mobile.chat.empty_title
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get chatEmptyTitle;

  /// Product key common.close
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Product key mobile.common.back
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// Product key mobile.common.continue
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// Product key common.copied
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get commonCopied;

  /// Product key mobile.common.done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Product key mobile.common.nobody_matches
  ///
  /// In en, this message translates to:
  /// **'Nobody matches.'**
  String get commonNobodyMatches;

  /// Product key common.refresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// Product key errors.try_again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// Product key reports.period_today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// Product key reports.period_yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// Product key webcaller.incoming.decline
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// Product key mobile.dial.call_again
  ///
  /// In en, this message translates to:
  /// **'Call {name} again, {number}'**
  String dialCallAgain(String name, String number);

  /// Product key mobile.dial.call_target
  ///
  /// In en, this message translates to:
  /// **'Call {name}'**
  String dialCallTarget(String name);

  /// Product key mobile.dial.erase
  ///
  /// In en, this message translates to:
  /// **'Delete the last character'**
  String get dialErase;

  /// Product key mobile.dial.extension
  ///
  /// In en, this message translates to:
  /// **'Extension {number}'**
  String dialExtension(String number);

  /// Product key mobile.dial.fills_in
  ///
  /// In en, this message translates to:
  /// **'Call, fills in {name}'**
  String dialFillsIn(String name);

  /// Product key mobile.dial.hash
  ///
  /// In en, this message translates to:
  /// **'Hash'**
  String get dialHash;

  /// Product key mobile.dial.nothing_typed
  ///
  /// In en, this message translates to:
  /// **'Nothing typed'**
  String get dialNothingTyped;

  /// Product key webcaller.dial_pad
  ///
  /// In en, this message translates to:
  /// **'Dial pad'**
  String get dialPad;

  /// Product key mobile.dial.placeholder
  ///
  /// In en, this message translates to:
  /// **'Type a name or number'**
  String get dialPlaceholder;

  /// Product key mobile.dial.plus
  ///
  /// In en, this message translates to:
  /// **'Add a plus sign'**
  String get dialPlus;

  /// Product key mobile.dial.star
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get dialStar;

  /// Product key webcaller.call.hold
  ///
  /// In en, this message translates to:
  /// **'Hold'**
  String get hold;

  /// Product key webcaller.call.keypad
  ///
  /// In en, this message translates to:
  /// **'Keypad'**
  String get keypad;

  /// Product key webcaller.settings.microphone
  ///
  /// In en, this message translates to:
  /// **'Microphone'**
  String get microphone;

  /// Product key webcaller.call.mute
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get mute;

  /// Product key auth.password
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Product key queues.action_failed
  ///
  /// In en, this message translates to:
  /// **'That did not work. Try again.'**
  String get queuesActionFailed;

  /// Product key queues.end_break
  ///
  /// In en, this message translates to:
  /// **'End break'**
  String get queuesEndBreak;

  /// Product key queues.log_in_all
  ///
  /// In en, this message translates to:
  /// **'Log into all'**
  String get queuesLogInAll;

  /// Product key queues.log_out_all
  ///
  /// In en, this message translates to:
  /// **'Log out of all'**
  String get queuesLogOutAll;

  /// Product key queues.logged_in
  ///
  /// In en, this message translates to:
  /// **'Logged in'**
  String get queuesLoggedIn;

  /// Product key queues.logged_in_to
  ///
  /// In en, this message translates to:
  /// **'Logged into {name}'**
  String queuesLoggedInTo(String name);

  /// Product key queues.mine_failed
  ///
  /// In en, this message translates to:
  /// **'Your queues could not be loaded.'**
  String get queuesMineFailed;

  /// Product key queues.on_break_since
  ///
  /// In en, this message translates to:
  /// **'On a break since'**
  String get queuesOnBreakSince;

  /// Product key queues.state_available
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get queuesStateAvailable;

  /// Product key queues.state_busy
  ///
  /// In en, this message translates to:
  /// **'On a call'**
  String get queuesStateBusy;

  /// Product key queues.state_logged_out
  ///
  /// In en, this message translates to:
  /// **'Logged out'**
  String get queuesStateLoggedOut;

  /// Product key queues.state_on_break
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get queuesStateOnBreak;

  /// Product key queues.state_ringing
  ///
  /// In en, this message translates to:
  /// **'Ringing'**
  String get queuesStateRinging;

  /// Product key queues.state_wrap_up
  ///
  /// In en, this message translates to:
  /// **'Wrapping up'**
  String get queuesStateWrapUp;

  /// Product key queues.take_break
  ///
  /// In en, this message translates to:
  /// **'Take a break'**
  String get queuesTakeBreak;

  /// Product key server.nav.my_queues
  ///
  /// In en, this message translates to:
  /// **'My queues'**
  String get queuesTitle;

  /// Product key mobile.recent.add_contact
  ///
  /// In en, this message translates to:
  /// **'Add to contacts'**
  String get recentAddContact;

  /// Product key webcaller.history.all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get recentAll;

  /// Product key webcaller.history.call_back
  ///
  /// In en, this message translates to:
  /// **'Call back'**
  String get recentCallBack;

  /// Product key mobile.recent.contacts_denied
  ///
  /// In en, this message translates to:
  /// **'Allow contacts in the phone\'s settings to save this number.'**
  String get recentContactsDenied;

  /// Product key mobile.recent.copy_number
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get recentCopyNumber;

  /// Product key calls.detail_failed
  ///
  /// In en, this message translates to:
  /// **'The call\'s details could not be loaded.'**
  String get recentDetailFailed;

  /// Product key mobile.recent.earpiece
  ///
  /// In en, this message translates to:
  /// **'Earpiece'**
  String get recentEarpiece;

  /// Product key webcaller.history.elsewhere
  ///
  /// In en, this message translates to:
  /// **'Answered by someone else'**
  String get recentElsewhere;

  /// Product key mobile.recent.empty_incoming
  ///
  /// In en, this message translates to:
  /// **'No incoming calls.'**
  String get recentEmptyIncoming;

  /// Product key mobile.recent.empty_missed
  ///
  /// In en, this message translates to:
  /// **'No missed calls.'**
  String get recentEmptyMissed;

  /// Product key mobile.recent.empty_outgoing
  ///
  /// In en, this message translates to:
  /// **'No outgoing calls.'**
  String get recentEmptyOutgoing;

  /// Product key mobile.recent.empty_text
  ///
  /// In en, this message translates to:
  /// **'Calls you make and take on any of your devices show up here.'**
  String get recentEmptyText;

  /// Product key mobile.recent.empty_title
  ///
  /// In en, this message translates to:
  /// **'No calls yet'**
  String get recentEmptyTitle;

  /// Product key mobile.recent.fact_call
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get recentFactCall;

  /// Product key home.col_device
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get recentFactDevice;

  /// Product key recordings.fact_duration
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get recentFactLength;

  /// Product key presence.line
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get recentFactLine;

  /// Product key mobile.recent.fact_quality
  ///
  /// In en, this message translates to:
  /// **'Quality'**
  String get recentFactQuality;

  /// Product key mobile.recent.fact_queue
  ///
  /// In en, this message translates to:
  /// **'Queue'**
  String get recentFactQueue;

  /// Product key meetings.field_when
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get recentFactWhen;

  /// Product key webcaller.history.hidden_number
  ///
  /// In en, this message translates to:
  /// **'Hidden number'**
  String get recentHiddenNumber;

  /// Product key webcaller.history.incoming
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get recentIncoming;

  /// Product key mobile.recent.kind_incoming
  ///
  /// In en, this message translates to:
  /// **'Incoming, {number}'**
  String recentKindIncoming(String number);

  /// Product key mobile.recent.kind_incoming_line
  ///
  /// In en, this message translates to:
  /// **'Incoming on {line}'**
  String recentKindIncomingLine(String line);

  /// Product key mobile.recent.kind_missed
  ///
  /// In en, this message translates to:
  /// **'Missed, {number}'**
  String recentKindMissed(String number);

  /// Product key mobile.recent.kind_outgoing
  ///
  /// In en, this message translates to:
  /// **'Outgoing, {number}'**
  String recentKindOutgoing(String number);

  /// Product key webcaller.history.load_failed
  ///
  /// In en, this message translates to:
  /// **'The calls could not be loaded.'**
  String get recentLoadFailed;

  /// Product key mobile.recent.load_more
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get recentLoadMore;

  /// Product key webcaller.history.missed
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get recentMissed;

  /// Product key mobile.recent.no_extension
  ///
  /// In en, this message translates to:
  /// **'Your account has no extension yet.'**
  String get recentNoExtension;

  /// Product key mobile.recent.open_dial_pad
  ///
  /// In en, this message translates to:
  /// **'Open the dial pad'**
  String get recentOpenDialPad;

  /// Product key webcaller.history.outgoing
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get recentOutgoing;

  /// Product key mobile.recent.pause
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get recentPause;

  /// Product key voicemail.play
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get recentPlay;

  /// Product key recordings.player_failed
  ///
  /// In en, this message translates to:
  /// **'The audio could not be played.'**
  String get recentPlayerFailed;

  /// Product key mobile.recent.position
  ///
  /// In en, this message translates to:
  /// **'Position'**
  String get recentPosition;

  /// Product key mobile.recent.quality_fair
  ///
  /// In en, this message translates to:
  /// **'Fair'**
  String get recentQualityFair;

  /// Product key mobile.recent.quality_good
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get recentQualityGood;

  /// Product key mobile.recent.quality_poor
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get recentQualityPoor;

  /// Product key mobile.recent.quality_reason_jitter
  ///
  /// In en, this message translates to:
  /// **'Unsteady connection'**
  String get recentQualityReasonJitter;

  /// Product key mobile.recent.quality_reason_latency
  ///
  /// In en, this message translates to:
  /// **'High delay'**
  String get recentQualityReasonLatency;

  /// Product key mobile.recent.quality_reason_no_audio
  ///
  /// In en, this message translates to:
  /// **'Lost audio'**
  String get recentQualityReasonNoAudio;

  /// Product key mobile.recent.quality_reason_packet_loss
  ///
  /// In en, this message translates to:
  /// **'Packet loss'**
  String get recentQualityReasonPacketLoss;

  /// Product key mobile.recent.recording_forbidden
  ///
  /// In en, this message translates to:
  /// **'You cannot listen to recordings on this server.'**
  String get recentRecordingForbidden;

  /// Product key mobile.recent.recording_processing
  ///
  /// In en, this message translates to:
  /// **'The recording is being prepared.'**
  String get recentRecordingProcessing;

  /// Product key audit.target_recording
  ///
  /// In en, this message translates to:
  /// **'Recording'**
  String get recentRecordingTitle;

  /// Product key mobile.recent.saved_contact
  ///
  /// In en, this message translates to:
  /// **'Saved to contacts'**
  String get recentSavedContact;

  /// Product key speech.speaker_channel
  ///
  /// In en, this message translates to:
  /// **'Speaker {channel}'**
  String recentSpeakerChannel(String channel);

  /// Product key speech.summary_title
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get recentSummaryTitle;

  /// Product key speech.make_transcript
  ///
  /// In en, this message translates to:
  /// **'Transcribe'**
  String get recentTranscribe;

  /// Product key speech.transcript_load_failed
  ///
  /// In en, this message translates to:
  /// **'The transcript could not be loaded.'**
  String get recentTranscriptLoadFailed;

  /// Product key speech.transcript_none
  ///
  /// In en, this message translates to:
  /// **'There is no transcript.'**
  String get recentTranscriptNone;

  /// Product key speech.transcript_pending
  ///
  /// In en, this message translates to:
  /// **'The transcript is being made.'**
  String get recentTranscriptPending;

  /// Product key speech.transcript_silent
  ///
  /// In en, this message translates to:
  /// **'Nobody spoke in it.'**
  String get recentTranscriptSilent;

  /// Product key speech.transcript_title
  ///
  /// In en, this message translates to:
  /// **'Transcript'**
  String get recentTranscriptTitle;

  /// Product key webcaller.call.record
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get record;

  /// Product key auth.recovery_code
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get recoveryCode;

  /// Product key mobile.settings.about
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Product key mobile.settings.appearance
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Product key mobile.settings.close
  ///
  /// In en, this message translates to:
  /// **'Close settings'**
  String get settingsClose;

  /// Product key mobile.settings.gallery
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get settingsGallery;

  /// Product key mobile.settings.language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// Product key mobile.settings.licences
  ///
  /// In en, this message translates to:
  /// **'Licences'**
  String get settingsLicences;

  /// Product key mobile.settings.remove
  ///
  /// In en, this message translates to:
  /// **'Remove from this phone'**
  String get settingsRemove;

  /// Product key mobile.settings.remove_text
  ///
  /// In en, this message translates to:
  /// **'The app signs out and forgets this phone system. You can add it again later.'**
  String get settingsRemoveText;

  /// Product key mobile.settings.remove_title
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String settingsRemoveTitle(String name);

  /// Product key mobile.settings.same_as_phone
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get settingsSameAsPhone;

  /// Product key mobile.settings.sign_in_again
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get settingsSignInAgain;

  /// Product key mobile.settings.title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Product key mobile.settings.version
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// Product key auth.sign_in
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// Product key mobile.sign_in.code
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get signInCode;

  /// Product key mobile.sign_in.code_text
  ///
  /// In en, this message translates to:
  /// **'Open your authenticator app and enter the six digits it shows for this phone system.'**
  String get signInCodeText;

  /// Product key mobile.sign_in.code_title
  ///
  /// In en, this message translates to:
  /// **'Enter the code'**
  String get signInCodeTitle;

  /// Product key mobile.sign_in.error_unknown
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Try again.'**
  String get signInErrorUnknown;

  /// Product key mobile.sign_in.must_enrol
  ///
  /// In en, this message translates to:
  /// **'Your phone system asks for a second factor first. Set one up in the web console, then sign in here.'**
  String get signInMustEnrol;

  /// Product key mobile.sign_in.other_address
  ///
  /// In en, this message translates to:
  /// **'Use another address'**
  String get signInOtherAddress;

  /// Product key mobile.sign_in.provider
  ///
  /// In en, this message translates to:
  /// **'Sign in with {name}'**
  String signInProvider(String name);

  /// Product key mobile.sign_in.provider_failed
  ///
  /// In en, this message translates to:
  /// **'The sign-in through {name} did not finish.'**
  String signInProviderFailed(String name);

  /// Product key mobile.sign_in.provider_unsupported
  ///
  /// In en, this message translates to:
  /// **'This phone system cannot sign the app in through {name} yet. Sign in with your password, or ask your administrator.'**
  String signInProviderUnsupported(String name);

  /// Product key mobile.sign_in.server
  ///
  /// In en, this message translates to:
  /// **'{host}, NeoPBX {version}'**
  String signInServer(String host, String version);

  /// Product key mobile.sign_in.title
  ///
  /// In en, this message translates to:
  /// **'Sign in to {name}'**
  String signInTitle(String name);

  /// Product key mobile.sign_in.use_app_code
  ///
  /// In en, this message translates to:
  /// **'Use the code from the app'**
  String get signInUseAppCode;

  /// Product key mobile.sign_in.use_recovery
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code'**
  String get signInUseRecovery;

  /// Product key user_menu.sign_out
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Product key webcaller.settings.speaker
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get speaker;

  /// Product key webcaller.status.available
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get statusAvailable;

  /// Product key mobile.status.available_detail
  ///
  /// In en, this message translates to:
  /// **'Calls ring on all your devices'**
  String get statusAvailableDetail;

  /// Product key forwarding.status_away
  ///
  /// In en, this message translates to:
  /// **'Away'**
  String get statusAway;

  /// Product key mobile.status.away_detail
  ///
  /// In en, this message translates to:
  /// **'Calls still ring, the team sees you are away'**
  String get statusAwayDetail;

  /// Product key mobile.status.change
  ///
  /// In en, this message translates to:
  /// **'Your status: {status}. Change status'**
  String statusChange(String status);

  /// Product key forwarding.status_dnd
  ///
  /// In en, this message translates to:
  /// **'Do not disturb'**
  String get statusDnd;

  /// Product key mobile.status.dnd_detail
  ///
  /// In en, this message translates to:
  /// **'Calls go to voicemail'**
  String get statusDndDetail;

  /// Product key mobile.status.title
  ///
  /// In en, this message translates to:
  /// **'Your status'**
  String get statusTitle;

  /// Product key mobile.systems.add
  ///
  /// In en, this message translates to:
  /// **'Add a phone system'**
  String get systemsAdd;

  /// Product key mobile.systems.detail
  ///
  /// In en, this message translates to:
  /// **'{name}, extension {number}'**
  String systemsDetail(String name, String number);

  /// Product key mobile.systems.heading
  ///
  /// In en, this message translates to:
  /// **'Phone systems'**
  String get systemsHeading;

  /// Product key mobile.systems.signed_out
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get systemsSignedOut;

  /// Product key mobile.systems.title
  ///
  /// In en, this message translates to:
  /// **'Phone system'**
  String get systemsTitle;

  /// Product key mobile.tabs.chat
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get tabsChat;

  /// Product key mobile.tabs.recent
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get tabsRecent;

  /// Product key mobile.tabs.recent_count
  ///
  /// In en, this message translates to:
  /// **'Recent ({count})'**
  String tabsRecentCount(String count);

  /// Product key mobile.tabs.recent_missed_label
  ///
  /// In en, this message translates to:
  /// **'Recent, {count} missed'**
  String tabsRecentMissedLabel(String count);

  /// Product key mobile.tabs.team
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get tabsTeam;

  /// Product key mobile.tabs.voicemail
  ///
  /// In en, this message translates to:
  /// **'Voicemail'**
  String get tabsVoicemail;

  /// Product key calls.department_any
  ///
  /// In en, this message translates to:
  /// **'All departments'**
  String get teamAllDepartments;

  /// Product key chat.title
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get teamChatAction;

  /// Product key calls.department
  ///
  /// In en, this message translates to:
  /// **'Department'**
  String get teamDepartment;

  /// Product key mobile.team.department_extension
  ///
  /// In en, this message translates to:
  /// **'{department}, extension {number}'**
  String teamDepartmentExtension(String department, String number);

  /// Product key mobile.team.empty_text
  ///
  /// In en, this message translates to:
  /// **'Your colleagues and their status show up here.'**
  String get teamEmptyText;

  /// Product key mobile.team.empty_title
  ///
  /// In en, this message translates to:
  /// **'No colleagues to show'**
  String get teamEmptyTitle;

  /// Product key paging.intercom_scope_everyone
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get teamEveryone;

  /// Product key mobile.team.extension_line
  ///
  /// In en, this message translates to:
  /// **'Extension {number}'**
  String teamExtensionLine(String number);

  /// Product key mobile.team.favourite
  ///
  /// In en, this message translates to:
  /// **'Favourite'**
  String get teamFavourite;

  /// Product key mobile.team.favourite_failed
  ///
  /// In en, this message translates to:
  /// **'Could not save the favourite. Try again.'**
  String get teamFavouriteFailed;

  /// Product key webcaller.favourites.title
  ///
  /// In en, this message translates to:
  /// **'Favourites'**
  String get teamFavourites;

  /// Product key mobile.team.favourites_only
  ///
  /// In en, this message translates to:
  /// **'Show favourites only'**
  String get teamFavouritesOnly;

  /// Product key webcaller.contacts.colleagues_failed
  ///
  /// In en, this message translates to:
  /// **'The colleagues could not be loaded.'**
  String get teamLoadFailed;

  /// Product key mobile.team.nobody_matches
  ///
  /// In en, this message translates to:
  /// **'Nobody in the team matches.'**
  String get teamNobodyMatches;

  /// Product key mobile.team.numbers
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get teamNumbers;

  /// Product key webcaller.lamp.offline
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get teamPresenceOffline;

  /// Product key webcaller.lamp.busy
  ///
  /// In en, this message translates to:
  /// **'On a call'**
  String get teamPresenceOnCall;

  /// Product key webcaller.lamp.held
  ///
  /// In en, this message translates to:
  /// **'On hold'**
  String get teamPresenceOnHold;

  /// Product key webcaller.lamp.ringing
  ///
  /// In en, this message translates to:
  /// **'Ringing'**
  String get teamPresenceRinging;

  /// Product key mobile.team.queue_break
  ///
  /// In en, this message translates to:
  /// **'On a break'**
  String get teamQueueBreak;

  /// Product key mobile.team.queue_none_waiting
  ///
  /// In en, this message translates to:
  /// **'Nobody waiting'**
  String get teamQueueNoneWaiting;

  /// Product key mobile.team.queue_waiting
  ///
  /// In en, this message translates to:
  /// **'{count} waiting'**
  String teamQueueWaiting(String count);

  /// Product key mobile.team.queues_summary
  ///
  /// In en, this message translates to:
  /// **'{active} of {total} active'**
  String teamQueuesSummary(String active, String total);

  /// Product key mobile.team.search
  ///
  /// In en, this message translates to:
  /// **'Search the team'**
  String get teamSearch;

  /// Product key webcaller.status.custom_1
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get teamStatusCustom1;

  /// Product key webcaller.status.custom_2
  ///
  /// In en, this message translates to:
  /// **'Business trip'**
  String get teamStatusCustom2;

  /// Product key mobile.team.status_note
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get teamStatusNote;

  /// Product key theme.dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// Product key theme.light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// Product key auth.username
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get username;

  /// Product key mobile.voicemail.empty_text
  ///
  /// In en, this message translates to:
  /// **'Messages for you and the mailboxes you may hear show up here.'**
  String get voicemailEmptyText;

  /// Product key mobile.voicemail.empty_title
  ///
  /// In en, this message translates to:
  /// **'No messages'**
  String get voicemailEmptyTitle;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'cs',
    'da',
    'de',
    'en',
    'es',
    'fi',
    'fr',
    'hi',
    'hu',
    'id',
    'it',
    'ja',
    'ko',
    'nb',
    'nl',
    'pl',
    'pt',
    'ro',
    'sv',
    'th',
    'tr',
    'uk',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'cs':
      return AppLocalizationsCs();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fi':
      return AppLocalizationsFi();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'hu':
      return AppLocalizationsHu();
    case 'id':
      return AppLocalizationsId();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'nb':
      return AppLocalizationsNb();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'sv':
      return AppLocalizationsSv();
    case 'th':
      return AppLocalizationsTh();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
