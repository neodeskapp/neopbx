// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get addAddress => 'Adresse';

  @override
  String get addChecking => 'Tjekker adressen';

  @override
  String get addErrorCertificate => 'Certifikatet for denne adresse er ikke gyldigt, så appen forbinder ikke.';

  @override
  String get addErrorEmpty => 'Skriv adressen først.';

  @override
  String get addErrorHttp => 'Appen forbinder kun via https.';

  @override
  String get addErrorInvalid => 'Det er ikke en adresse. Skriv den som pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adressen kan ikke nås. Tjek den og forbindelsen.';

  @override
  String get addErrorNotNeopbx => 'Ingen NeoPBX svarer på denne adresse.';

  @override
  String get addText => 'Skriv adressen på dit telefonsystem. Din administrator kan fortælle dig den.';

  @override
  String get answer => 'Besvar';

  @override
  String get askFirst => 'Spørg først';

  @override
  String get audio => 'Lyd';

  @override
  String get backToCall => 'Tilbage til opkaldet';

  @override
  String get barSettings => 'Indstillinger';

  @override
  String barSystem(String name) {
    return 'Telefonsystem: $name. Skift';
  }

  @override
  String get call => 'Ring op';

  @override
  String get callAddNow => 'Tilføj til opkaldet';

  @override
  String get callAddPerson => 'Tilføj person';

  @override
  String get callAddTitle => 'Tilføj en person til opkaldet';

  @override
  String callCalledYou(String number) {
    return 'Ringede til dig fra $number';
  }

  @override
  String get callControls => 'Opkaldsknapper';

  @override
  String get callFindColleague => 'Find en kollega';

  @override
  String get callGood => 'God forbindelse';

  @override
  String get callHangUp => 'Læg på';

  @override
  String callHeldRow(String name) {
    return '$name, parkeret. Skift til dette opkald';
  }

  @override
  String get callHereNow => 'Dette opkald er her nu';

  @override
  String get callHoldAnswer => 'Parkér og besvar';

  @override
  String callIncomingFrom(String name) {
    return 'Indgående opkald fra $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Indgående på $line';
  }

  @override
  String get callJoin => 'Saml';

  @override
  String get callMicOpen => 'Åbn telefonens indstillinger';

  @override
  String get callMicText =>
      'NeoPBX skal bruge mikrofonen for at foretage og tage opkald. Slå Mikrofon til for NeoPBX i telefonens indstillinger, og kom så tilbage.';

  @override
  String get callMicTitle => 'Tillad mikrofonen';

  @override
  String get callMove => 'Flyt dette opkald';

  @override
  String get callMoveBack => 'Flyt tilbage til denne telefon';

  @override
  String get callMoveCall => 'Flyt opkald';

  @override
  String get callNoise => 'Støjdæmpning';

  @override
  String callNowOn(String device) {
    return 'Nu på $device';
  }

  @override
  String callOnHold(String time) {
    return 'Parkeret $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'På $line fra $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Genforbinder, $seconds s';
  }

  @override
  String get callReply => 'Svar med en besked';

  @override
  String get callReplyBusy => 'Jeg er i et andet opkald. Læg venligst en besked.';

  @override
  String get callReplyChat => 'Kan du sende mig en chatbesked?';

  @override
  String get callReplyLater => 'Jeg ringer tilbage om et par minutter.';

  @override
  String get callReplyOwn => 'Eller skriv din egen';

  @override
  String get callReplySend => 'Send og afvis';

  @override
  String callReplyTitle(String name) {
    return 'Svar $name';
  }

  @override
  String get callResume => 'Genoptag';

  @override
  String get callSecondCall => 'Andet opkald';

  @override
  String get callSendNow => 'Viderestil nu';

  @override
  String get callSendVoicemail => 'Send til telefonsvarer';

  @override
  String get callSwap => 'Skift';

  @override
  String get callTonesSent => 'Sendte toner';

  @override
  String get callTransfer => 'Viderestil';

  @override
  String callTransferTitle(String name) {
    return 'Viderestil $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Svag forbindelse';

  @override
  String get callWeakNote => 'Svag forbindelse: dit netværk mister lyd';

  @override
  String callWith(String name) {
    return 'Opkald med $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Du ringede til $number';
  }

  @override
  String get cancel => 'Annuller';

  @override
  String get chatEmptyText => 'Chats med dine kolleger og beskeder udefra vises her.';

  @override
  String get chatEmptyTitle => 'Ingen samtaler endnu';

  @override
  String get close => 'Luk';

  @override
  String get commonBack => 'Tilbage';

  @override
  String get commonContinue => 'Fortsæt';

  @override
  String get commonDone => 'Færdig';

  @override
  String get commonLoading => 'Indlæser...';

  @override
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get commonNone => 'Ingen';

  @override
  String get commonOff => 'Fra';

  @override
  String get commonOn => 'Til';

  @override
  String get commonReadOnlyPage => 'Du kan se denne side, men ikke ændre den.';

  @override
  String get commonRefresh => 'Opdater';

  @override
  String get commonRetry => 'Prøv igen';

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
  String get decline => 'Afvis';

  @override
  String dialCallAgain(String name, String number) {
    return 'Ring til $name igen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Ring til $name';
  }

  @override
  String get dialErase => 'Slet det sidste tegn';

  @override
  String dialExtension(String number) {
    return 'Lokalnummer $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ring, udfylder $name';
  }

  @override
  String get dialHash => 'Firkant';

  @override
  String get dialNothingTyped => 'Intet skrevet';

  @override
  String get dialPad => 'Opkaldstastatur';

  @override
  String get dialPlaceholder => 'Skriv et navn eller nummer';

  @override
  String get dialPlus => 'Tilføj et plustegn';

  @override
  String get dialStar => 'Stjerne';

  @override
  String get errorNetwork => 'Serveren kunne ikke nås. Tjek din forbindelse, og prøv igen.';

  @override
  String get errorNoPermission => 'Du har ikke tilladelse til dette. Spørg en administrator.';

  @override
  String get errorTryAgain => 'Prøv igen';

  @override
  String forwardingAllCallers(String when) {
    return '$when: alle opkaldere';
  }

  @override
  String get forwardingAllCallersShort => 'Alle opkaldere';

  @override
  String get forwardingBoxUnknown => 'En telefonsvarer, du ikke kan se';

  @override
  String get forwardingBusyNow => 'Optaget';

  @override
  String get forwardingCallerPattern => 'Opkaldere';

  @override
  String get forwardingCallerPatternHint =>
      'Et nummer, et lokalnummer, anonymous eller cifre med * i starten eller slutningen. Tomt for alle opkaldere.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Opkaldere: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Vælg en telefonsvarer';

  @override
  String get forwardingChooseExtension => 'Vælg et lokalnummer';

  @override
  String get forwardingColDays => 'Dage';

  @override
  String get forwardingDaysEvery => 'Hver dag';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from til $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Mandag til fredag';

  @override
  String get forwardingDaysWeekend => 'Weekend';

  @override
  String get forwardingDid => 'Kaldt nummer';

  @override
  String get forwardingDidHint => 'Kun opkald til dette nummer. Tomt for alle opkald.';

  @override
  String forwardingDidLine(String number) {
    return 'Til $number';
  }

  @override
  String get forwardingDndNote =>
      'Forstyr ikke lader ingen enheder ringe. Opkald går derhen, hvor reglerne nedenfor siger, eller slutter.';

  @override
  String get forwardingDuration => 'Hvor længe';

  @override
  String get forwardingDurationHint => 'Derefter går status tilbage til den forrige.';

  @override
  String get forwardingDurationNone => 'Indtil jeg ændrer den';

  @override
  String get forwardingExceptionAdd => 'Tilføj undtagelse';

  @override
  String get forwardingExceptionAddTitle => 'Tilføj undtagelse';

  @override
  String get forwardingExceptionDelete => 'Slet';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Slet undtagelsen $name? Dens opkald følger igen statusreglerne.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Slet undtagelse';

  @override
  String get forwardingExceptionDeleted => 'Undtagelse slettet.';

  @override
  String get forwardingExceptionDestination => 'Hvor opkaldene går hen';

  @override
  String get forwardingExceptionEdit => 'Rediger';

  @override
  String get forwardingExceptionEditTitle => 'Rediger undtagelse';

  @override
  String get forwardingExceptionName => 'Navn';

  @override
  String get forwardingExceptionNameHint => 'Så du kan finde den igen, fx Kontor Hamborg.';

  @override
  String get forwardingExceptionSave => 'Gem undtagelse';

  @override
  String get forwardingExceptionSaved => 'Undtagelse gemt.';

  @override
  String get forwardingExceptionUnnamed => 'Uden navn';

  @override
  String get forwardingExceptionsEmpty => 'Ingen undtagelser. Alle opkald følger statusreglerne.';

  @override
  String get forwardingExceptionsNote =>
      'Undtagelser kommer før statusreglerne, i denne rækkefølge. Den første, der passer til opkalder, nummer og tid, tager opkaldet.';

  @override
  String get forwardingExceptionsTitle => 'Undtagelser';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: opkaldere udefra';
  }

  @override
  String get forwardingFrom => 'Fra';

  @override
  String get forwardingHoursInvalid => 'Indtast begge tidspunkter eller ingen, og to forskellige tidspunkter.';

  @override
  String get forwardingHoursNote =>
      'Uden dage gælder hver dag. Uden tidspunkter gælder hele dagen. Tidspunkterne gælder i afdelingens tidszone.';

  @override
  String get forwardingHoursTitle => 'Dage og tidspunkter';

  @override
  String get forwardingIgnoreRingGroups => 'Udelad mig fra opkald til ringegrupper';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: opkaldere fra dette telefonsystem';
  }

  @override
  String get forwardingLoadFailed => 'Det kunne ikke indlæses.';

  @override
  String get forwardingMessage => 'Besked';

  @override
  String get forwardingMessageHint => 'Andre ser den ved din status, fx Tilbage kl. 14.';

  @override
  String get forwardingMobileConfirm => 'Tag imod opkald på mobilen med 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Mobilen hører en tone og tager opkaldet med 1. Svarer mobilens telefonsvarer, tæller opkaldet som ubesvaret.';

  @override
  String get forwardingMobileNumber => 'Mobilnummer';

  @override
  String get forwardingMobileNumberHint =>
      'Nummeret, Min mobil ringer til. Opkaldet går ud som et opkald, du selv foretager, med din opkaldsspærring.';

  @override
  String get forwardingMobileTitle => 'Min mobil';

  @override
  String get forwardingMultipleCalls => 'Tag imod flere opkald under et opkald';

  @override
  String get forwardingMultipleCallsHint => 'Fra: mens du er i et opkald, følger nye opkald reglen for optaget.';

  @override
  String get forwardingNameCustom1 => 'Navn på den første egne status';

  @override
  String get forwardingNameCustom2 => 'Navn på den anden egne status';

  @override
  String get forwardingNamesNote => 'Dine navne til de to egne statusser. Tomt bruger telefonsystemets navn.';

  @override
  String get forwardingNamesTitle => 'Navne på statusser';

  @override
  String get forwardingNoExtension =>
      'Din konto har intet lokalnummer og derfor ingen status eller viderestilling. Bed en administrator om et.';

  @override
  String get forwardingPush => 'Giv apps besked om indgående opkald';

  @override
  String get forwardingQueues => 'Køer';

  @override
  String get forwardingQueuesHint => 'Hvad denne status gør med dine logins i køer.';

  @override
  String get forwardingQueuesKeep => 'Lad dem være';

  @override
  String get forwardingQueuesLogIn => 'Log mig på mine køer';

  @override
  String get forwardingQueuesLogOut => 'Log mig af mine køer';

  @override
  String get forwardingRingDevices => 'Lad mine enheder ringe';

  @override
  String get forwardingRingDevicesHint => 'Fra sender hvert opkald straks til reglen for intet svar.';

  @override
  String get forwardingRingMobile => 'Lad min mobil ringe samtidig';

  @override
  String get forwardingRingMobileHint => 'Kræver et mobilnummer nedenfor.';

  @override
  String get forwardingRingSeconds => 'Ringetid i sekunder';

  @override
  String get forwardingRingSecondsHint =>
      'Hvor længe enhederne ringer, før et opkald tæller som ubesvaret. 0 bruger lokalnummerets ringetid.';

  @override
  String get forwardingRingSecondsInvalid => 'Ringetiden er 0 eller 5 til 600 sekunder.';

  @override
  String get forwardingRulesNote =>
      'Vælg en status, og angiv hvor dens opkald går hen. Opkaldere fra dette telefonsystem og udefra kan gå forskellige steder hen.';

  @override
  String get forwardingRulesTitle => 'Viderestilling efter status';

  @override
  String get forwardingSameForAll => 'Det samme for alle opkaldere';

  @override
  String get forwardingSave => 'Gem viderestilling';

  @override
  String get forwardingSaveFailed => 'Viderestillingen kunne ikke gemmes.';

  @override
  String get forwardingSaved => 'Viderestilling gemt.';

  @override
  String get forwardingSendTo => 'Send opkaldene til';

  @override
  String get forwardingStatusCustom1 => 'Frokost';

  @override
  String get forwardingStatusCustom2 => 'Forretningsrejse';

  @override
  String get forwardingTargetBusy => 'Optagettone';

  @override
  String get forwardingTargetExtension => 'Et andet lokalnummer';

  @override
  String get forwardingTargetExternal => 'Eksternt nummer';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'En regel for $status mangler lokalnummer eller nummer.';
  }

  @override
  String get forwardingTargetMissing => 'Vælg et lokalnummer, eller indtast et nummer.';

  @override
  String get forwardingTargetMyMobile => 'Min mobil';

  @override
  String get forwardingTargetNone => 'Ingen steder, afslut opkaldet';

  @override
  String get forwardingTargetVoicemail => 'Telefonsvarer';

  @override
  String get forwardingTo => 'Til';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Indtil $at, derefter $status';
  }

  @override
  String get forwardingWhenBusy => 'Ved optaget';

  @override
  String get forwardingWhenBusyHint => 'Når du ikke tager flere opkald eller afviser et.';

  @override
  String get forwardingWhenNoAnswer => 'Når ingen svarer';

  @override
  String get forwardingWhenNoAnswerHint => 'Efter ringetiden, eller straks når ingen enhed ringer.';

  @override
  String get forwardingWhenUnregistered => 'Når ingen enhed er online';

  @override
  String get forwardingWhenUnregisteredHint => 'Når ingen af dine telefoner, apps eller webtelefoner er logget på.';

  @override
  String get hold => 'Parkér';

  @override
  String get keypad => 'Tastatur';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Slå lyd fra';

  @override
  String get password => 'Adgangskode';

  @override
  String get recentEmptyText => 'Opkald, du foretager og tager på dine enheder, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen opkald endnu';

  @override
  String get recentOpenDialPad => 'Åbn tastaturet';

  @override
  String get record => 'Optag';

  @override
  String get recoveryCode => 'Gendannelseskode';

  @override
  String get sessionsEmpty => 'Ingen sessioner.';

  @override
  String get sessionsEnd => 'Afslut';

  @override
  String get sessionsEndFailed => 'Sessionen kunne ikke afsluttes.';

  @override
  String sessionsLastSeen(String time) {
    return 'Sidst aktiv: $time';
  }

  @override
  String get sessionsLoadFailed => 'Sessionerne kunne ikke indlæses.';

  @override
  String get sessionsOwnNote => 'Hvor din konto er logget ind lige nu.';

  @override
  String get sessionsSignOutEverywhere => 'Log ud overalt…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Hver session for din konto slutter, også denne. Derefter logger du ind igen.';

  @override
  String sessionsStartedAt(String date) {
    return 'Logget ind $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Logget ind $date fra $ip';
  }

  @override
  String get sessionsTitle => 'Sessioner';

  @override
  String get sessionsUnknownDevice => 'Ukendt browser';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAllowNotifications => 'Tillad notifikationer';

  @override
  String get settingsAppLock => 'Applås';

  @override
  String get settingsAppLock15m => '15 minutter';

  @override
  String get settingsAppLock1m => '1 minut';

  @override
  String get settingsAppLock30m => '30 minutter';

  @override
  String get settingsAppLock5m => '5 minutter';

  @override
  String get settingsAppLockAfter => 'Lås efter';

  @override
  String get settingsAppLockHint =>
      'Låser åbning af appen med fingeraftryk, ansigtsgenkendelse eller telefonens skærmlås og skjuler indhold i app-skifteren. Indgående opkald og notifikationer vises fortsat.';

  @override
  String get settingsAppLockImmediately => 'Straks';

  @override
  String get settingsAppLockUnavailable =>
      'Indstil først fingeraftryk, ansigtsgenkendelse eller skærmlås i telefonens indstillinger.';

  @override
  String get settingsAppLockedReason => 'Lås NeoPBX op';

  @override
  String get settingsAppLockedTitle => 'NeoPBX er låst';

  @override
  String get settingsAppUnlock => 'Lås op';

  @override
  String get settingsAppearance => 'Udseende';

  @override
  String get settingsCallWaiting => 'Banke på';

  @override
  String get settingsCallWaitingHint => 'Tillad at et andet opkald ringer, mens du taler i telefon.';

  @override
  String get settingsCalls => 'Opkald';

  @override
  String get settingsClose => 'Luk indstillinger';

  @override
  String get settingsDefaultRoute => 'Standard lydudgang';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Ingen registrerede enheder.';

  @override
  String get settingsDevicesHeading => 'Registrerede enheder';

  @override
  String get settingsDevicesNoPermission => 'Kun administratorer kan se enhederne på dette telefonsystem.';

  @override
  String get settingsDiagnostics => 'Gem diagnostik';

  @override
  String get settingsDiagnosticsFailed => 'Kunne ikke gemme diagnostikfilen.';

  @override
  String get settingsDiagnosticsHint => 'Skriver en fil uden tokens, telefonnumre eller navne.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostik gemt i $path.';
  }

  @override
  String get settingsForwarding => 'Viderestilling';

  @override
  String get settingsForwardingTitle => 'Status og viderestilling';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsInputLevel => 'Indgangsniveau';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get settingsLicences => 'Licenser';

  @override
  String get settingsLicencesNotices => 'Tredjepartsmeddelelser';

  @override
  String get settingsLicencesPackages => 'Pakker';

  @override
  String get settingsMoveDown => 'Flyt ned';

  @override
  String get settingsMoveUp => 'Flyt op';

  @override
  String get settingsNoiseDefault => 'Støjreduktion som standard';

  @override
  String get settingsNotifications => 'Notifikationer';

  @override
  String get settingsNotifyCalls => 'Indgående opkald';

  @override
  String get settingsNotifyCallsHint => 'Altid slået til, så du ikke går glip af et opkald.';

  @override
  String get settingsNotifyMessages => 'Beskeder';

  @override
  String get settingsNotifyMissed => 'Ubesvarede opkald';

  @override
  String get settingsNotifyPermissionOff => 'Notifikationer er slået fra i telefonens indstillinger.';

  @override
  String get settingsNotifyVoicemail => 'Telefonsvarer';

  @override
  String get settingsOpenPhoneSettings => 'Åbn telefonindstillinger';

  @override
  String get settingsPermissionDefault => 'Ikke spurgt endnu';

  @override
  String get settingsPermissionDenied => 'Blokeret';

  @override
  String get settingsPermissionGranted => 'Tilladt';

  @override
  String get settingsPhoneCallList => 'Vis opkald i telefonens egen opkaldsliste';

  @override
  String get settingsPhoneSystemActive => 'Tastaturet ringer herfra';

  @override
  String get settingsPhoneSystemName => 'Navn på denne telefon';

  @override
  String get settingsPhoneSystemRename => 'Omdøb';

  @override
  String get settingsPhoneSystemRenameTitle => 'Omdøb telefonsystem';

  @override
  String get settingsPlayTone => 'Afspil ringetonen';

  @override
  String get settingsRemove => 'Fjern fra denne telefon';

  @override
  String get settingsRemoveText => 'Appen logger ud og glemmer dette telefonsystem. Du kan tilføje det igen senere.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Fjern $name?';
  }

  @override
  String get settingsRingTone => 'Ringetone';

  @override
  String get settingsRingToneSystem => 'Telefonens standard';

  @override
  String get settingsRouteBluetooth => 'Bluetooth eller headset';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Højttaler';

  @override
  String get settingsRunSetup => 'Kør opsætning igen';

  @override
  String get settingsSameAsPhone => 'Som telefonen';

  @override
  String get settingsSecurity => 'Sikkerhed';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: version ikke tilgængelig';
  }

  @override
  String get settingsSessionsAndDevices => 'Sessioner og enheder';

  @override
  String get settingsSessionsThisPhone => 'Denne telefon';

  @override
  String get settingsSignInAgain => 'Log ind igen';

  @override
  String get settingsSignOutPhone => 'Log ud på denne telefon';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Du modtager ikke flere opkald fra $name på denne telefon, før du logger ind igen.';
  }

  @override
  String get settingsStopTest => 'Stop';

  @override
  String get settingsTestMic => 'Test mikrofonen';

  @override
  String get settingsTestSpeaker => 'Afspil en testtone';

  @override
  String get settingsTextSize => 'Tekststørrelse';

  @override
  String get settingsTextSizeHint => 'Følger telefonens indstilling for tekststørrelse.';

  @override
  String get settingsTitle => 'Indstillinger';

  @override
  String get settingsToneBright => 'Lys';

  @override
  String get settingsToneChord => 'Akkord';

  @override
  String get settingsToneClassic => 'Klassisk';

  @override
  String get settingsToneSoft => 'Blød';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get setupAudioText => 'Sig noget. Bjælken bevæger sig, når mikrofonen hører dig.';

  @override
  String get setupAudioTitle => 'Test din lyd';

  @override
  String get setupMicAllow => 'Tillad mikrofon';

  @override
  String get setupMicAllowed => 'Mikrofon er tilladt.';

  @override
  String get setupMicText =>
      'NeoPBX skal bruge mikrofonen til at foretage og modtage opkald. Lyd sendes kun under et opkald.';

  @override
  String get setupNotificationsAllowed => 'Notifikationer er tilladt.';

  @override
  String get setupNotificationsText =>
      'NeoPBX bruger notifikationer til at give dig besked om indgående opkald, beskeder og telefonsvarer.';

  @override
  String get setupPlayTestSound => 'Afspil en testlyd';

  @override
  String get setupSkip => 'Spring over';

  @override
  String get setupStart => 'Start';

  @override
  String setupStep(String current, String total) {
    return 'Trin $current af $total';
  }

  @override
  String get setupSystemText =>
      'Opkald fra tastaturet går gennem dette telefonsystem. Du kan tilføje et andet senere i Indstillinger.';

  @override
  String get setupSystemTitle => 'Vælg dit telefonsystem';

  @override
  String get signIn => 'Log ind';

  @override
  String get signInCode => 'Kode';

  @override
  String get signInCodeText => 'Åbn din godkendelsesapp, og indtast de seks cifre, den viser for dette telefonsystem.';

  @override
  String get signInCodeTitle => 'Indtast koden';

  @override
  String get signInErrorUnknown => 'Noget gik galt. Prøv igen.';

  @override
  String get signInMustEnrol =>
      'Dit telefonsystem kræver først en anden faktor. Opsæt den i webkonsollen, og log så ind her.';

  @override
  String get signInOtherAddress => 'Brug en anden adresse';

  @override
  String signInProvider(String name) {
    return 'Log ind med $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Login via $name blev ikke fuldført.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Dette telefonsystem kan endnu ikke logge appen ind via $name. Log ind med din adgangskode, eller spørg din administrator.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Log ind på $name';
  }

  @override
  String get signInUseAppCode => 'Brug koden fra appen';

  @override
  String get signInUseRecovery => 'Brug en gendannelseskode';

  @override
  String get signOut => 'Log ud';

  @override
  String get speaker => 'Højttaler';

  @override
  String get statusAvailable => 'Tilgængelig';

  @override
  String get statusAvailableDetail => 'Opkald ringer på alle dine enheder';

  @override
  String get statusAway => 'Væk';

  @override
  String get statusAwayDetail => 'Opkald ringer stadig, teamet ser, at du er væk';

  @override
  String statusChange(String status) {
    return 'Din status: $status. Skift status';
  }

  @override
  String get statusClear => 'Ryd status';

  @override
  String get statusCustomTime => 'Vælg et tidspunkt';

  @override
  String get statusDnd => 'Forstyr ikke';

  @override
  String get statusDndDetail => 'Opkald går til telefonsvareren';

  @override
  String get statusDuration1h => '1 time';

  @override
  String get statusDuration2h => '2 timer';

  @override
  String get statusDuration30m => '30 minutter';

  @override
  String get statusDuration4h => '4 timer';

  @override
  String get statusDuration8h => '8 timer';

  @override
  String get statusNoRingDetail => 'Opkald ringer ikke på dine enheder';

  @override
  String get statusRevertTo => 'Skift derefter tilbage til';

  @override
  String get statusSave => 'Gem';

  @override
  String get statusTitle => 'Din status';

  @override
  String statusUntilShort(String time) {
    return 'indtil $time';
  }

  @override
  String get systemsAdd => 'Tilføj et telefonsystem';

  @override
  String systemsDetail(String name, String number) {
    return '$name, lokalnummer $number';
  }

  @override
  String get systemsHeading => 'Telefonsystemer';

  @override
  String get systemsSignedOut => 'Logget ud';

  @override
  String get systemsTitle => 'Telefonsystem';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Seneste';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Telefonsvarer';

  @override
  String get teamEmptyText => 'Dine kolleger og deres status vises her.';

  @override
  String get teamEmptyTitle => 'Ingen kolleger at vise';

  @override
  String get themeDark => 'Mørk';

  @override
  String get themeLight => 'Lys';

  @override
  String get username => 'Brugernavn';

  @override
  String get voicemailEmptyText => 'Beskeder til dig og de postkasser, du må lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen beskeder';
}
