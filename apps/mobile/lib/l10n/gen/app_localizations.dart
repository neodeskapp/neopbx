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

  /// Product key mobile.common.done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Product key common.loading
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get commonLoading;

  /// Product key mobile.common.nobody_matches
  ///
  /// In en, this message translates to:
  /// **'Nobody matches.'**
  String get commonNobodyMatches;

  /// Product key common.none
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get commonNone;

  /// Product key common.off
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get commonOff;

  /// Product key common.on
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get commonOn;

  /// Product key common.read_only_page
  ///
  /// In en, this message translates to:
  /// **'You can view this page but not change it.'**
  String get commonReadOnlyPage;

  /// Product key common.refresh
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get commonRefresh;

  /// Product key actions.retry
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// Product key officehours.day_friday
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get dayFriday;

  /// Product key officehours.day_monday
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get dayMonday;

  /// Product key officehours.day_saturday
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get daySaturday;

  /// Product key officehours.day_sunday
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get daySunday;

  /// Product key officehours.day_thursday
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get dayThursday;

  /// Product key officehours.day_tuesday
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get dayTuesday;

  /// Product key officehours.day_wednesday
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get dayWednesday;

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

  /// Product key errors.network
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get errorNetwork;

  /// Product key errors.no_permission
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do this. Ask an administrator.'**
  String get errorNoPermission;

  /// Product key errors.try_again
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get errorTryAgain;

  /// Product key forwarding.all_callers
  ///
  /// In en, this message translates to:
  /// **'{when}: all callers'**
  String forwardingAllCallers(String when);

  /// Product key forwarding.all_callers_short
  ///
  /// In en, this message translates to:
  /// **'All callers'**
  String get forwardingAllCallersShort;

  /// Product key forwarding.box_unknown
  ///
  /// In en, this message translates to:
  /// **'A mailbox you cannot see'**
  String get forwardingBoxUnknown;

  /// Product key forwarding.busy_now
  ///
  /// In en, this message translates to:
  /// **'Busy'**
  String get forwardingBusyNow;

  /// Product key forwarding.caller_pattern
  ///
  /// In en, this message translates to:
  /// **'Callers'**
  String get forwardingCallerPattern;

  /// Product key forwarding.caller_pattern_hint
  ///
  /// In en, this message translates to:
  /// **'A number, an extension, anonymous, or digits with * at the start or end. Empty for all callers.'**
  String get forwardingCallerPatternHint;

  /// Product key forwarding.callers_line
  ///
  /// In en, this message translates to:
  /// **'Callers: {pattern}'**
  String forwardingCallersLine(String pattern);

  /// Product key forwarding.choose_box
  ///
  /// In en, this message translates to:
  /// **'Choose a mailbox'**
  String get forwardingChooseBox;

  /// Product key forwarding.choose_extension
  ///
  /// In en, this message translates to:
  /// **'Choose an extension'**
  String get forwardingChooseExtension;

  /// Product key forwarding.col_days
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get forwardingColDays;

  /// Product key forwarding.days_every
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get forwardingDaysEvery;

  /// Product key forwarding.days_hours
  ///
  /// In en, this message translates to:
  /// **'{days}, {from} to {to}'**
  String forwardingDaysHours(String days, String from, String to);

  /// Product key forwarding.days_weekdays
  ///
  /// In en, this message translates to:
  /// **'Monday to Friday'**
  String get forwardingDaysWeekdays;

  /// Product key forwarding.days_weekend
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get forwardingDaysWeekend;

  /// Product key forwarding.did
  ///
  /// In en, this message translates to:
  /// **'Number called'**
  String get forwardingDid;

  /// Product key forwarding.did_hint
  ///
  /// In en, this message translates to:
  /// **'Only calls to this number. Empty for every call.'**
  String get forwardingDidHint;

  /// Product key forwarding.did_line
  ///
  /// In en, this message translates to:
  /// **'To {number}'**
  String forwardingDidLine(String number);

  /// Product key forwarding.dnd_note
  ///
  /// In en, this message translates to:
  /// **'Do not disturb rings no device. Calls go where the rules below say, or end.'**
  String get forwardingDndNote;

  /// Product key forwarding.duration
  ///
  /// In en, this message translates to:
  /// **'For how long'**
  String get forwardingDuration;

  /// Product key forwarding.duration_hint
  ///
  /// In en, this message translates to:
  /// **'After this time the status goes back to the one before.'**
  String get forwardingDurationHint;

  /// Product key forwarding.duration_none
  ///
  /// In en, this message translates to:
  /// **'Until I change it'**
  String get forwardingDurationNone;

  /// Product key forwarding.exception_add
  ///
  /// In en, this message translates to:
  /// **'Add exception'**
  String get forwardingExceptionAdd;

  /// Product key forwarding.exception_add_title
  ///
  /// In en, this message translates to:
  /// **'Add exception'**
  String get forwardingExceptionAddTitle;

  /// Product key forwarding.exception_delete
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get forwardingExceptionDelete;

  /// Product key forwarding.exception_delete_confirm
  ///
  /// In en, this message translates to:
  /// **'Delete the exception {name}? Its calls follow the status rules again.'**
  String forwardingExceptionDeleteConfirm(String name);

  /// Product key forwarding.exception_delete_title
  ///
  /// In en, this message translates to:
  /// **'Delete exception'**
  String get forwardingExceptionDeleteTitle;

  /// Product key forwarding.exception_deleted
  ///
  /// In en, this message translates to:
  /// **'Exception deleted.'**
  String get forwardingExceptionDeleted;

  /// Product key forwarding.exception_destination
  ///
  /// In en, this message translates to:
  /// **'Where the calls go'**
  String get forwardingExceptionDestination;

  /// Product key forwarding.exception_edit
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get forwardingExceptionEdit;

  /// Product key forwarding.exception_edit_title
  ///
  /// In en, this message translates to:
  /// **'Edit exception'**
  String get forwardingExceptionEditTitle;

  /// Product key forwarding.exception_name
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get forwardingExceptionName;

  /// Product key forwarding.exception_name_hint
  ///
  /// In en, this message translates to:
  /// **'For you to find it again, such as Hamburg office.'**
  String get forwardingExceptionNameHint;

  /// Product key forwarding.exception_save
  ///
  /// In en, this message translates to:
  /// **'Save exception'**
  String get forwardingExceptionSave;

  /// Product key forwarding.exception_saved
  ///
  /// In en, this message translates to:
  /// **'Exception saved.'**
  String get forwardingExceptionSaved;

  /// Product key forwarding.exception_unnamed
  ///
  /// In en, this message translates to:
  /// **'Without a name'**
  String get forwardingExceptionUnnamed;

  /// Product key forwarding.exceptions_empty
  ///
  /// In en, this message translates to:
  /// **'No exceptions. Every call follows the status rules.'**
  String get forwardingExceptionsEmpty;

  /// Product key forwarding.exceptions_note
  ///
  /// In en, this message translates to:
  /// **'Exceptions come before the status rules, in this order. The first that matches the caller, the number and the time takes the call.'**
  String get forwardingExceptionsNote;

  /// Product key forwarding.exceptions_title
  ///
  /// In en, this message translates to:
  /// **'Exceptions'**
  String get forwardingExceptionsTitle;

  /// Product key forwarding.extension_option
  ///
  /// In en, this message translates to:
  /// **'{number} {name}'**
  String forwardingExtensionOption(String name, String number);

  /// Product key forwarding.external_callers
  ///
  /// In en, this message translates to:
  /// **'{when}: callers from outside'**
  String forwardingExternalCallers(String when);

  /// Product key forwarding.from
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get forwardingFrom;

  /// Product key forwarding.hours_invalid
  ///
  /// In en, this message translates to:
  /// **'Enter both times, or neither, and two different times.'**
  String get forwardingHoursInvalid;

  /// Product key forwarding.hours_note
  ///
  /// In en, this message translates to:
  /// **'No days means every day. Without times the whole day counts. Times are in the zone of the department.'**
  String get forwardingHoursNote;

  /// Product key forwarding.hours_title
  ///
  /// In en, this message translates to:
  /// **'Days and hours'**
  String get forwardingHoursTitle;

  /// Product key forwarding.ignore_ring_groups
  ///
  /// In en, this message translates to:
  /// **'Leave me out of ring group calls'**
  String get forwardingIgnoreRingGroups;

  /// Product key forwarding.internal_callers
  ///
  /// In en, this message translates to:
  /// **'{when}: callers of this phone system'**
  String forwardingInternalCallers(String when);

  /// Product key forwarding.load_failed
  ///
  /// In en, this message translates to:
  /// **'This could not be loaded.'**
  String get forwardingLoadFailed;

  /// Product key forwarding.message
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get forwardingMessage;

  /// Product key forwarding.message_hint
  ///
  /// In en, this message translates to:
  /// **'Others see it next to your status, such as Back at 2 pm.'**
  String get forwardingMessageHint;

  /// Product key forwarding.mobile_confirm
  ///
  /// In en, this message translates to:
  /// **'Accept calls on the mobile with 1'**
  String get forwardingMobileConfirm;

  /// Product key forwarding.mobile_confirm_hint
  ///
  /// In en, this message translates to:
  /// **'The mobile hears a tone and takes the call with 1. A call taken by voicemail on the mobile then counts as not answered.'**
  String get forwardingMobileConfirmHint;

  /// Product key forwarding.mobile_number
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get forwardingMobileNumber;

  /// Product key forwarding.mobile_number_hint
  ///
  /// In en, this message translates to:
  /// **'The number My mobile rings. The call goes out like a call you make, with your call barring.'**
  String get forwardingMobileNumberHint;

  /// Product key forwarding.mobile_title
  ///
  /// In en, this message translates to:
  /// **'My mobile'**
  String get forwardingMobileTitle;

  /// Product key forwarding.multiple_calls
  ///
  /// In en, this message translates to:
  /// **'Accept more calls while on a call'**
  String get forwardingMultipleCalls;

  /// Product key forwarding.multiple_calls_hint
  ///
  /// In en, this message translates to:
  /// **'Off: while you are on a call, new calls take the busy rule.'**
  String get forwardingMultipleCallsHint;

  /// Product key forwarding.name_custom_1
  ///
  /// In en, this message translates to:
  /// **'Name of the first own status'**
  String get forwardingNameCustom1;

  /// Product key forwarding.name_custom_2
  ///
  /// In en, this message translates to:
  /// **'Name of the second own status'**
  String get forwardingNameCustom2;

  /// Product key forwarding.names_note
  ///
  /// In en, this message translates to:
  /// **'Your names for the two own statuses. Empty takes the name the phone system uses.'**
  String get forwardingNamesNote;

  /// Product key forwarding.names_title
  ///
  /// In en, this message translates to:
  /// **'Status names'**
  String get forwardingNamesTitle;

  /// Product key forwarding.no_extension
  ///
  /// In en, this message translates to:
  /// **'Your account has no extension, so it has no status or forwarding. Ask an administrator for one.'**
  String get forwardingNoExtension;

  /// Product key forwarding.push
  ///
  /// In en, this message translates to:
  /// **'Notify the apps of incoming calls'**
  String get forwardingPush;

  /// Product key forwarding.queues
  ///
  /// In en, this message translates to:
  /// **'Queues'**
  String get forwardingQueues;

  /// Product key forwarding.queues_hint
  ///
  /// In en, this message translates to:
  /// **'What this status does to your queue logins.'**
  String get forwardingQueuesHint;

  /// Product key forwarding.queues_keep
  ///
  /// In en, this message translates to:
  /// **'Keep as they are'**
  String get forwardingQueuesKeep;

  /// Product key forwarding.queues_log_in
  ///
  /// In en, this message translates to:
  /// **'Log in to my queues'**
  String get forwardingQueuesLogIn;

  /// Product key forwarding.queues_log_out
  ///
  /// In en, this message translates to:
  /// **'Log out of my queues'**
  String get forwardingQueuesLogOut;

  /// Product key forwarding.ring_devices
  ///
  /// In en, this message translates to:
  /// **'Ring my devices'**
  String get forwardingRingDevices;

  /// Product key forwarding.ring_devices_hint
  ///
  /// In en, this message translates to:
  /// **'Off sends every call to the no answer rule at once.'**
  String get forwardingRingDevicesHint;

  /// Product key forwarding.ring_mobile
  ///
  /// In en, this message translates to:
  /// **'Ring my mobile at the same time'**
  String get forwardingRingMobile;

  /// Product key forwarding.ring_mobile_hint
  ///
  /// In en, this message translates to:
  /// **'Needs a mobile number below.'**
  String get forwardingRingMobileHint;

  /// Product key forwarding.ring_seconds
  ///
  /// In en, this message translates to:
  /// **'Ring time in seconds'**
  String get forwardingRingSeconds;

  /// Product key forwarding.ring_seconds_hint
  ///
  /// In en, this message translates to:
  /// **'How long the devices ring before a call counts as not answered. 0 takes the extension\'s ring time.'**
  String get forwardingRingSecondsHint;

  /// Product key forwarding.ring_seconds_invalid
  ///
  /// In en, this message translates to:
  /// **'The ring time is 0, or 5 to 600 seconds.'**
  String get forwardingRingSecondsInvalid;

  /// Product key forwarding.rules_note
  ///
  /// In en, this message translates to:
  /// **'Pick a status, then say where its calls go. Callers of this phone system and callers from outside can go to different places.'**
  String get forwardingRulesNote;

  /// Product key forwarding.rules_title
  ///
  /// In en, this message translates to:
  /// **'Forwarding by status'**
  String get forwardingRulesTitle;

  /// Product key forwarding.same_for_all
  ///
  /// In en, this message translates to:
  /// **'Same for all callers'**
  String get forwardingSameForAll;

  /// Product key forwarding.save
  ///
  /// In en, this message translates to:
  /// **'Save forwarding'**
  String get forwardingSave;

  /// Product key forwarding.save_failed
  ///
  /// In en, this message translates to:
  /// **'The forwarding could not be saved.'**
  String get forwardingSaveFailed;

  /// Product key forwarding.saved
  ///
  /// In en, this message translates to:
  /// **'Forwarding saved.'**
  String get forwardingSaved;

  /// Product key forwarding.send_to
  ///
  /// In en, this message translates to:
  /// **'Send the calls to'**
  String get forwardingSendTo;

  /// Product key forwarding.status_custom_1
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get forwardingStatusCustom1;

  /// Product key forwarding.status_custom_2
  ///
  /// In en, this message translates to:
  /// **'Business trip'**
  String get forwardingStatusCustom2;

  /// Product key forwarding.target_busy
  ///
  /// In en, this message translates to:
  /// **'Busy signal'**
  String get forwardingTargetBusy;

  /// Product key forwarding.target_extension
  ///
  /// In en, this message translates to:
  /// **'Another extension'**
  String get forwardingTargetExtension;

  /// Product key forwarding.target_external
  ///
  /// In en, this message translates to:
  /// **'Outside number'**
  String get forwardingTargetExternal;

  /// Product key forwarding.target_incomplete
  ///
  /// In en, this message translates to:
  /// **'A rule of {status} misses its extension or number.'**
  String forwardingTargetIncomplete(String status);

  /// Product key forwarding.target_missing
  ///
  /// In en, this message translates to:
  /// **'Choose an extension or enter a number.'**
  String get forwardingTargetMissing;

  /// Product key forwarding.target_my_mobile
  ///
  /// In en, this message translates to:
  /// **'My mobile'**
  String get forwardingTargetMyMobile;

  /// Product key forwarding.target_none
  ///
  /// In en, this message translates to:
  /// **'Nowhere, end the call'**
  String get forwardingTargetNone;

  /// Product key forwarding.target_voicemail
  ///
  /// In en, this message translates to:
  /// **'Voicemail'**
  String get forwardingTargetVoicemail;

  /// Product key forwarding.to
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get forwardingTo;

  /// Product key forwarding.until_line
  ///
  /// In en, this message translates to:
  /// **'Until {at}, then {status}'**
  String forwardingUntilLine(String at, String status);

  /// Product key forwarding.when_busy
  ///
  /// In en, this message translates to:
  /// **'When busy'**
  String get forwardingWhenBusy;

  /// Product key forwarding.when_busy_hint
  ///
  /// In en, this message translates to:
  /// **'When you take no more calls or decline one.'**
  String get forwardingWhenBusyHint;

  /// Product key forwarding.when_no_answer
  ///
  /// In en, this message translates to:
  /// **'When nobody answers'**
  String get forwardingWhenNoAnswer;

  /// Product key forwarding.when_no_answer_hint
  ///
  /// In en, this message translates to:
  /// **'After the ring time, or at once when no device rings.'**
  String get forwardingWhenNoAnswerHint;

  /// Product key forwarding.when_unregistered
  ///
  /// In en, this message translates to:
  /// **'When no device is online'**
  String get forwardingWhenUnregistered;

  /// Product key forwarding.when_unregistered_hint
  ///
  /// In en, this message translates to:
  /// **'When none of your phones, apps or web callers is signed in.'**
  String get forwardingWhenUnregisteredHint;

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

  /// Product key mobile.recent.open_dial_pad
  ///
  /// In en, this message translates to:
  /// **'Open the dial pad'**
  String get recentOpenDialPad;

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

  /// Product key sessions.empty
  ///
  /// In en, this message translates to:
  /// **'No sessions.'**
  String get sessionsEmpty;

  /// Product key sessions.end
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get sessionsEnd;

  /// Product key sessions.end_failed
  ///
  /// In en, this message translates to:
  /// **'Could not end the session.'**
  String get sessionsEndFailed;

  /// Product key sessions.last_seen
  ///
  /// In en, this message translates to:
  /// **'Last seen: {time}'**
  String sessionsLastSeen(String time);

  /// Product key sessions.load_failed
  ///
  /// In en, this message translates to:
  /// **'Could not load the sessions.'**
  String get sessionsLoadFailed;

  /// Product key sessions.own_note
  ///
  /// In en, this message translates to:
  /// **'Where your account is signed in now.'**
  String get sessionsOwnNote;

  /// Product key sessions.sign_out_everywhere
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere…'**
  String get sessionsSignOutEverywhere;

  /// Product key sessions.sign_out_everywhere_confirm
  ///
  /// In en, this message translates to:
  /// **'Every session of your account ends, this one too. You then sign in again.'**
  String get sessionsSignOutEverywhereConfirm;

  /// Product key sessions.started_at
  ///
  /// In en, this message translates to:
  /// **'Signed in {date}'**
  String sessionsStartedAt(String date);

  /// Product key sessions.started_from
  ///
  /// In en, this message translates to:
  /// **'Signed in {date} from {ip}'**
  String sessionsStartedFrom(String date, String ip);

  /// Product key sessions.title
  ///
  /// In en, this message translates to:
  /// **'Sessions'**
  String get sessionsTitle;

  /// Product key sessions.unknown_device
  ///
  /// In en, this message translates to:
  /// **'Unknown browser'**
  String get sessionsUnknownDevice;

  /// Product key mobile.settings.about
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// Product key webcaller.settings.allow_notifications
  ///
  /// In en, this message translates to:
  /// **'Allow notifications'**
  String get settingsAllowNotifications;

  /// Product key mobile.settings.app_lock
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settingsAppLock;

  /// Product key mobile.settings.app_lock_15m
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get settingsAppLock15m;

  /// Product key mobile.settings.app_lock_1m
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get settingsAppLock1m;

  /// Product key mobile.settings.app_lock_30m
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get settingsAppLock30m;

  /// Product key mobile.settings.app_lock_5m
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get settingsAppLock5m;

  /// Product key mobile.settings.app_lock_after
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get settingsAppLockAfter;

  /// Product key mobile.settings.app_lock_hint
  ///
  /// In en, this message translates to:
  /// **'Locks opening the app with fingerprint, face or the phone’s screen lock, and hides content in the app switcher. Incoming calls and notifications still appear.'**
  String get settingsAppLockHint;

  /// Product key mobile.settings.app_lock_immediately
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get settingsAppLockImmediately;

  /// Product key mobile.settings.app_lock_unavailable
  ///
  /// In en, this message translates to:
  /// **'Set up fingerprint, face unlock or a screen lock in the phone settings first.'**
  String get settingsAppLockUnavailable;

  /// Product key mobile.settings.app_locked_reason
  ///
  /// In en, this message translates to:
  /// **'Unlock NeoPBX'**
  String get settingsAppLockedReason;

  /// Product key mobile.settings.app_locked_title
  ///
  /// In en, this message translates to:
  /// **'NeoPBX is locked'**
  String get settingsAppLockedTitle;

  /// Product key mobile.settings.app_unlock
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get settingsAppUnlock;

  /// Product key mobile.settings.appearance
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Product key mobile.settings.call_waiting
  ///
  /// In en, this message translates to:
  /// **'Call waiting'**
  String get settingsCallWaiting;

  /// Product key mobile.settings.call_waiting_hint
  ///
  /// In en, this message translates to:
  /// **'Allow a second call to ring while you are on a call.'**
  String get settingsCallWaitingHint;

  /// Product key mobile.settings.calls
  ///
  /// In en, this message translates to:
  /// **'Calls'**
  String get settingsCalls;

  /// Product key mobile.settings.close
  ///
  /// In en, this message translates to:
  /// **'Close settings'**
  String get settingsClose;

  /// Product key mobile.settings.default_route
  ///
  /// In en, this message translates to:
  /// **'Default audio route'**
  String get settingsDefaultRoute;

  /// Product key mobile.settings.device_offline
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get settingsDeviceOffline;

  /// Product key mobile.settings.device_online
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get settingsDeviceOnline;

  /// Product key mobile.settings.devices_empty
  ///
  /// In en, this message translates to:
  /// **'No registered devices.'**
  String get settingsDevicesEmpty;

  /// Product key mobile.settings.devices_heading
  ///
  /// In en, this message translates to:
  /// **'Registered devices'**
  String get settingsDevicesHeading;

  /// Product key mobile.settings.devices_no_permission
  ///
  /// In en, this message translates to:
  /// **'Only administrators can list the devices on this phone system.'**
  String get settingsDevicesNoPermission;

  /// Product key mobile.settings.diagnostics
  ///
  /// In en, this message translates to:
  /// **'Save diagnostics'**
  String get settingsDiagnostics;

  /// Product key mobile.settings.diagnostics_failed
  ///
  /// In en, this message translates to:
  /// **'Could not save the diagnostics file.'**
  String get settingsDiagnosticsFailed;

  /// Product key mobile.settings.diagnostics_hint
  ///
  /// In en, this message translates to:
  /// **'Writes a file without tokens, phone numbers or names.'**
  String get settingsDiagnosticsHint;

  /// Product key mobile.settings.diagnostics_saved
  ///
  /// In en, this message translates to:
  /// **'Diagnostics saved to {path}.'**
  String settingsDiagnosticsSaved(String path);

  /// Product key mobile.settings.forwarding
  ///
  /// In en, this message translates to:
  /// **'Forwarding'**
  String get settingsForwarding;

  /// Product key mobile.settings.forwarding_title
  ///
  /// In en, this message translates to:
  /// **'Status and forwarding'**
  String get settingsForwardingTitle;

  /// Product key mobile.settings.gallery
  ///
  /// In en, this message translates to:
  /// **'Component gallery'**
  String get settingsGallery;

  /// Product key mobile.settings.input_level
  ///
  /// In en, this message translates to:
  /// **'Input level'**
  String get settingsInputLevel;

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

  /// Product key mobile.settings.licences_notices
  ///
  /// In en, this message translates to:
  /// **'Third-party notices'**
  String get settingsLicencesNotices;

  /// Product key mobile.settings.licences_packages
  ///
  /// In en, this message translates to:
  /// **'Packages'**
  String get settingsLicencesPackages;

  /// Product key mobile.settings.move_down
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get settingsMoveDown;

  /// Product key mobile.settings.move_up
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get settingsMoveUp;

  /// Product key mobile.settings.noise_default
  ///
  /// In en, this message translates to:
  /// **'Noise suppression by default'**
  String get settingsNoiseDefault;

  /// Product key webcaller.settings.notifications
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Product key mobile.settings.notify_calls
  ///
  /// In en, this message translates to:
  /// **'Incoming calls'**
  String get settingsNotifyCalls;

  /// Product key mobile.settings.notify_calls_hint
  ///
  /// In en, this message translates to:
  /// **'Always on so you do not miss a call.'**
  String get settingsNotifyCallsHint;

  /// Product key mobile.settings.notify_messages
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get settingsNotifyMessages;

  /// Product key mobile.settings.notify_missed
  ///
  /// In en, this message translates to:
  /// **'Missed calls'**
  String get settingsNotifyMissed;

  /// Product key mobile.settings.notify_permission_off
  ///
  /// In en, this message translates to:
  /// **'Notifications are off in the phone settings.'**
  String get settingsNotifyPermissionOff;

  /// Product key mobile.settings.notify_voicemail
  ///
  /// In en, this message translates to:
  /// **'Voicemail'**
  String get settingsNotifyVoicemail;

  /// Product key mobile.settings.open_phone_settings
  ///
  /// In en, this message translates to:
  /// **'Open phone settings'**
  String get settingsOpenPhoneSettings;

  /// Product key webcaller.settings.permission_default
  ///
  /// In en, this message translates to:
  /// **'Not asked yet'**
  String get settingsPermissionDefault;

  /// Product key webcaller.settings.permission_denied
  ///
  /// In en, this message translates to:
  /// **'Blocked'**
  String get settingsPermissionDenied;

  /// Product key webcaller.settings.permission_granted
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get settingsPermissionGranted;

  /// Product key mobile.settings.phone_call_list
  ///
  /// In en, this message translates to:
  /// **'Show calls in the phone’s own call list'**
  String get settingsPhoneCallList;

  /// Product key mobile.settings.phone_system_active
  ///
  /// In en, this message translates to:
  /// **'Dial pad calls from here'**
  String get settingsPhoneSystemActive;

  /// Product key mobile.settings.phone_system_name
  ///
  /// In en, this message translates to:
  /// **'Name on this phone'**
  String get settingsPhoneSystemName;

  /// Product key mobile.settings.phone_system_rename
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get settingsPhoneSystemRename;

  /// Product key mobile.settings.phone_system_rename_title
  ///
  /// In en, this message translates to:
  /// **'Rename phone system'**
  String get settingsPhoneSystemRenameTitle;

  /// Product key webcaller.settings.play_tone
  ///
  /// In en, this message translates to:
  /// **'Play the ring tone'**
  String get settingsPlayTone;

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

  /// Product key webcaller.settings.ring_tone
  ///
  /// In en, this message translates to:
  /// **'Ring tone'**
  String get settingsRingTone;

  /// Product key mobile.settings.ring_tone_system
  ///
  /// In en, this message translates to:
  /// **'Phone’s default'**
  String get settingsRingToneSystem;

  /// Product key mobile.settings.route_bluetooth
  ///
  /// In en, this message translates to:
  /// **'Bluetooth or headset'**
  String get settingsRouteBluetooth;

  /// Product key mobile.settings.route_earpiece
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get settingsRouteEarpiece;

  /// Product key mobile.settings.route_speaker
  ///
  /// In en, this message translates to:
  /// **'Speaker'**
  String get settingsRouteSpeaker;

  /// Product key mobile.settings.run_setup
  ///
  /// In en, this message translates to:
  /// **'Run setup again'**
  String get settingsRunSetup;

  /// Product key mobile.settings.same_as_phone
  ///
  /// In en, this message translates to:
  /// **'Same as the phone'**
  String get settingsSameAsPhone;

  /// Product key mobile.settings.security
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// Product key mobile.settings.server_version
  ///
  /// In en, this message translates to:
  /// **'{name}: server {version}'**
  String settingsServerVersion(String name, String version);

  /// Product key mobile.settings.server_version_unknown
  ///
  /// In en, this message translates to:
  /// **'{name}: version unavailable'**
  String settingsServerVersionUnknown(String name);

  /// Product key mobile.settings.sessions_and_devices
  ///
  /// In en, this message translates to:
  /// **'Sessions and devices'**
  String get settingsSessionsAndDevices;

  /// Product key mobile.settings.sessions_this_phone
  ///
  /// In en, this message translates to:
  /// **'This phone'**
  String get settingsSessionsThisPhone;

  /// Product key mobile.settings.sign_in_again
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get settingsSignInAgain;

  /// Product key mobile.settings.sign_out_phone
  ///
  /// In en, this message translates to:
  /// **'Sign out of this phone'**
  String get settingsSignOutPhone;

  /// Product key mobile.settings.sign_out_phone_confirm
  ///
  /// In en, this message translates to:
  /// **'You will stop getting calls from {name} on this phone until you sign in again.'**
  String settingsSignOutPhoneConfirm(String name);

  /// Product key webcaller.settings.stop_test
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get settingsStopTest;

  /// Product key webcaller.settings.test_mic
  ///
  /// In en, this message translates to:
  /// **'Test the microphone'**
  String get settingsTestMic;

  /// Product key webcaller.settings.test_speaker
  ///
  /// In en, this message translates to:
  /// **'Play a test tone'**
  String get settingsTestSpeaker;

  /// Product key mobile.settings.text_size
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// Product key mobile.settings.text_size_hint
  ///
  /// In en, this message translates to:
  /// **'Follows the phone’s text size setting.'**
  String get settingsTextSizeHint;

  /// Product key mobile.settings.title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Product key webcaller.settings.tone_bright
  ///
  /// In en, this message translates to:
  /// **'Bright'**
  String get settingsToneBright;

  /// Product key webcaller.settings.tone_chord
  ///
  /// In en, this message translates to:
  /// **'Chord'**
  String get settingsToneChord;

  /// Product key webcaller.settings.tone_classic
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get settingsToneClassic;

  /// Product key webcaller.settings.tone_soft
  ///
  /// In en, this message translates to:
  /// **'Soft'**
  String get settingsToneSoft;

  /// Product key mobile.settings.version
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// Product key mobile.settings.vibration
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsVibration;

  /// Product key mobile.setup.audio_text
  ///
  /// In en, this message translates to:
  /// **'Say something. The bar moves when the microphone hears you.'**
  String get setupAudioText;

  /// Product key mobile.setup.audio_title
  ///
  /// In en, this message translates to:
  /// **'Test your audio'**
  String get setupAudioTitle;

  /// Product key mobile.setup.mic_allow
  ///
  /// In en, this message translates to:
  /// **'Allow microphone'**
  String get setupMicAllow;

  /// Product key mobile.setup.mic_allowed
  ///
  /// In en, this message translates to:
  /// **'Microphone allowed.'**
  String get setupMicAllowed;

  /// Product key mobile.setup.mic_text
  ///
  /// In en, this message translates to:
  /// **'NeoPBX needs the microphone to make and take calls. Audio is only sent while a call is up.'**
  String get setupMicText;

  /// Product key mobile.setup.notifications_allowed
  ///
  /// In en, this message translates to:
  /// **'Notifications allowed.'**
  String get setupNotificationsAllowed;

  /// Product key mobile.setup.notifications_text
  ///
  /// In en, this message translates to:
  /// **'NeoPBX uses notifications to tell you about incoming calls, messages and voicemail.'**
  String get setupNotificationsText;

  /// Product key mobile.setup.play_test_sound
  ///
  /// In en, this message translates to:
  /// **'Play a test sound'**
  String get setupPlayTestSound;

  /// Product key mobile.setup.skip
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get setupSkip;

  /// Product key mobile.setup.start
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get setupStart;

  /// Product key mobile.setup.step
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String setupStep(String current, String total);

  /// Product key mobile.setup.system_text
  ///
  /// In en, this message translates to:
  /// **'Calls from the dial pad go through this phone system. You can add another one later in Settings.'**
  String get setupSystemText;

  /// Product key mobile.setup.system_title
  ///
  /// In en, this message translates to:
  /// **'Choose your phone system'**
  String get setupSystemTitle;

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

  /// Product key mobile.status.clear
  ///
  /// In en, this message translates to:
  /// **'Clear status'**
  String get statusClear;

  /// Product key mobile.status.custom_time
  ///
  /// In en, this message translates to:
  /// **'Pick a time'**
  String get statusCustomTime;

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

  /// Product key mobile.status.duration_1h
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get statusDuration1h;

  /// Product key mobile.status.duration_2h
  ///
  /// In en, this message translates to:
  /// **'2 hours'**
  String get statusDuration2h;

  /// Product key mobile.status.duration_30m
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get statusDuration30m;

  /// Product key mobile.status.duration_4h
  ///
  /// In en, this message translates to:
  /// **'4 hours'**
  String get statusDuration4h;

  /// Product key mobile.status.duration_8h
  ///
  /// In en, this message translates to:
  /// **'8 hours'**
  String get statusDuration8h;

  /// Product key mobile.status.no_ring_detail
  ///
  /// In en, this message translates to:
  /// **'Calls do not ring on your devices'**
  String get statusNoRingDetail;

  /// Product key mobile.status.revert_to
  ///
  /// In en, this message translates to:
  /// **'Then switch back to'**
  String get statusRevertTo;

  /// Product key mobile.status.save
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get statusSave;

  /// Product key mobile.status.title
  ///
  /// In en, this message translates to:
  /// **'Your status'**
  String get statusTitle;

  /// Product key mobile.status.until_short
  ///
  /// In en, this message translates to:
  /// **'until {time}'**
  String statusUntilShort(String time);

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
