// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get addAddress => 'Adresse';

  @override
  String get addChecking => 'Sjekker adressen';

  @override
  String get addErrorCertificate => 'Sertifikatet for denne adressen er ikke gyldig, så appen kobler ikke til.';

  @override
  String get addErrorEmpty => 'Skriv adressen først.';

  @override
  String get addErrorHttp => 'Appen kobler til bare over https.';

  @override
  String get addErrorInvalid => 'Dette er ikke en adresse. Skriv den som pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adressen kan ikke nås. Sjekk den og tilkoblingen.';

  @override
  String get addErrorNotNeopbx => 'Ingen NeoPBX svarer på denne adressen.';

  @override
  String get addText => 'Skriv adressen til telefonsystemet ditt. Administratoren din kan fortelle deg hva den er.';

  @override
  String get answer => 'Svar';

  @override
  String get askFirst => 'Spør først';

  @override
  String get audio => 'Lyd';

  @override
  String get backToCall => 'Tilbake til samtalen';

  @override
  String get barSettings => 'Innstillinger';

  @override
  String barSystem(String name) {
    return 'Telefonsystem: $name. Bytt';
  }

  @override
  String get call => 'Ring';

  @override
  String get callAddNow => 'Legg til i anropet';

  @override
  String get callAddPerson => 'Legg til person';

  @override
  String get callAddTitle => 'Legg til en person i anropet';

  @override
  String callCalledYou(String number) {
    return 'Ringte deg fra $number';
  }

  @override
  String get callControls => 'Samtaleknapper';

  @override
  String get callFindColleague => 'Finn en kollega';

  @override
  String get callGood => 'God forbindelse';

  @override
  String get callHangUp => 'Legg på';

  @override
  String callHeldRow(String name) {
    return '$name, parkert. Bytt til dette anropet';
  }

  @override
  String get callHereNow => 'Dette anropet er her nå';

  @override
  String get callHoldAnswer => 'Parker og svar';

  @override
  String callIncomingFrom(String name) {
    return 'Innkommende anrop fra $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Innkommende på $line';
  }

  @override
  String get callJoin => 'Slå sammen';

  @override
  String get callMicOpen => 'Åpne telefonens innstillinger';

  @override
  String get callMicText =>
      'NeoPBX trenger mikrofonen for å ringe og ta imot anrop. Slå på Mikrofon for NeoPBX i telefonens innstillinger, og kom så tilbake.';

  @override
  String get callMicTitle => 'Tillat mikrofonen';

  @override
  String get callMove => 'Flytt dette anropet';

  @override
  String get callMoveBack => 'Flytt tilbake til denne telefonen';

  @override
  String get callMoveCall => 'Flytt anropet';

  @override
  String get callNoise => 'Støydemping';

  @override
  String callNowOn(String device) {
    return 'Nå på $device';
  }

  @override
  String callOnHold(String time) {
    return 'Parkert $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'På $line fra $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Kobler til igjen, $seconds s';
  }

  @override
  String get callReply => 'Svar med en melding';

  @override
  String get callReplyBusy => 'Jeg er i et annet anrop. Legg gjerne igjen en melding.';

  @override
  String get callReplyChat => 'Kan du sende meg en chatmelding?';

  @override
  String get callReplyLater => 'Jeg ringer deg tilbake om noen minutter.';

  @override
  String get callReplyOwn => 'Eller skriv din egen';

  @override
  String get callReplySend => 'Send og avvis';

  @override
  String callReplyTitle(String name) {
    return 'Svar $name';
  }

  @override
  String get callResume => 'Gjenoppta';

  @override
  String get callSecondCall => 'Andre anrop';

  @override
  String get callSendNow => 'Sett over nå';

  @override
  String get callSendVoicemail => 'Send til talepost';

  @override
  String get callSwap => 'Bytt';

  @override
  String get callTonesSent => 'Sendte toner';

  @override
  String get callTransfer => 'Sett over';

  @override
  String callTransferTitle(String name) {
    return 'Sett over $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Svak forbindelse';

  @override
  String get callWeakNote => 'Svak forbindelse: nettverket ditt mister lyd';

  @override
  String callWith(String name) {
    return 'Anrop med $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Du ringte $number';
  }

  @override
  String get cancel => 'Avbryt';

  @override
  String get chatEmptyText => 'Chatter med kollegene dine og meldinger utenfra vises her.';

  @override
  String get chatEmptyTitle => 'Ingen samtaler ennå';

  @override
  String get close => 'Lukk';

  @override
  String get commonBack => 'Tilbake';

  @override
  String get commonContinue => 'Fortsett';

  @override
  String get commonDone => 'Ferdig';

  @override
  String get commonLoading => 'Laster inn...';

  @override
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get commonNone => 'Ingen';

  @override
  String get commonOff => 'Av';

  @override
  String get commonOn => 'På';

  @override
  String get commonReadOnlyPage => 'Du kan se denne siden, men ikke endre den.';

  @override
  String get commonRefresh => 'Oppdater';

  @override
  String get commonRetry => 'Prøv igjen';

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
  String get decline => 'Avvis';

  @override
  String dialCallAgain(String name, String number) {
    return 'Ring $name igjen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Ring $name';
  }

  @override
  String get dialErase => 'Slett siste tegn';

  @override
  String dialExtension(String number) {
    return 'Internnummer $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ring, fyller inn $name';
  }

  @override
  String get dialHash => 'Firkant';

  @override
  String get dialNothingTyped => 'Ingenting skrevet';

  @override
  String get dialPad => 'Tastatur for oppringing';

  @override
  String get dialPlaceholder => 'Skriv et navn eller nummer';

  @override
  String get dialPlus => 'Legg til et plusstegn';

  @override
  String get dialStar => 'Stjerne';

  @override
  String get errorNetwork => 'Får ikke kontakt med serveren. Sjekk tilkoblingen og prøv igjen.';

  @override
  String get errorNoPermission => 'Du har ikke tillatelse til dette. Spør en administrator.';

  @override
  String get errorTryAgain => 'Prøv igjen';

  @override
  String forwardingAllCallers(String when) {
    return '$when: alle som ringer';
  }

  @override
  String get forwardingAllCallersShort => 'Alle som ringer';

  @override
  String get forwardingBoxUnknown => 'En talepostkasse du ikke kan se';

  @override
  String get forwardingBusyNow => 'Opptatt';

  @override
  String get forwardingCallerPattern => 'Innringere';

  @override
  String get forwardingCallerPatternHint =>
      'Et nummer, et internnummer, anonymous, eller sifre med * i starten eller slutten. Tomt for alle som ringer.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Innringere: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Velg en talepostkasse';

  @override
  String get forwardingChooseExtension => 'Velg et internnummer';

  @override
  String get forwardingColDays => 'Dager';

  @override
  String get forwardingDaysEvery => 'Hver dag';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from til $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Mandag til fredag';

  @override
  String get forwardingDaysWeekend => 'Helg';

  @override
  String get forwardingDid => 'Oppringt nummer';

  @override
  String get forwardingDidHint => 'Bare samtaler til dette nummeret. Tomt for alle samtaler.';

  @override
  String forwardingDidLine(String number) {
    return 'Til $number';
  }

  @override
  String get forwardingDndNote =>
      'Ikke forstyrr lar ingen enheter ringe. Samtaler går dit reglene nedenfor sier, eller avsluttes.';

  @override
  String get forwardingDuration => 'Hvor lenge';

  @override
  String get forwardingDurationHint => 'Etterpå går statusen tilbake til den forrige.';

  @override
  String get forwardingDurationNone => 'Til jeg endrer den';

  @override
  String get forwardingExceptionAdd => 'Legg til unntak';

  @override
  String get forwardingExceptionAddTitle => 'Legg til unntak';

  @override
  String get forwardingExceptionDelete => 'Slett';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Slette unntaket $name? Samtalene følger da statusreglene igjen.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Slett unntak';

  @override
  String get forwardingExceptionDeleted => 'Unntaket er slettet.';

  @override
  String get forwardingExceptionDestination => 'Hvor samtalene går';

  @override
  String get forwardingExceptionEdit => 'Rediger';

  @override
  String get forwardingExceptionEditTitle => 'Rediger unntak';

  @override
  String get forwardingExceptionName => 'Navn';

  @override
  String get forwardingExceptionNameHint => 'Så du finner det igjen, for eksempel Kontor Hamburg.';

  @override
  String get forwardingExceptionSave => 'Lagre unntak';

  @override
  String get forwardingExceptionSaved => 'Unntaket er lagret.';

  @override
  String get forwardingExceptionUnnamed => 'Uten navn';

  @override
  String get forwardingExceptionsEmpty => 'Ingen unntak. Hver samtale følger statusreglene.';

  @override
  String get forwardingExceptionsNote =>
      'Unntak kommer før statusreglene, i denne rekkefølgen. Det første som passer innringer, nummer og tid, tar samtalen.';

  @override
  String get forwardingExceptionsTitle => 'Unntak';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: innringere utenfra';
  }

  @override
  String get forwardingFrom => 'Fra';

  @override
  String get forwardingHoursInvalid => 'Skriv inn begge klokkeslett, eller ingen, og to forskjellige.';

  @override
  String get forwardingHoursNote =>
      'Uten dager gjelder hver dag. Uten klokkeslett gjelder hele dagen. Klokkeslettene gjelder i avdelingens tidssone.';

  @override
  String get forwardingHoursTitle => 'Dager og klokkeslett';

  @override
  String get forwardingIgnoreRingGroups => 'Hold meg utenfor samtaler til ringegrupper';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: innringere fra dette telefonsystemet';
  }

  @override
  String get forwardingLoadFailed => 'Dette kunne ikke lastes inn.';

  @override
  String get forwardingMessage => 'Melding';

  @override
  String get forwardingMessageHint => 'Andre ser den ved statusen din, for eksempel Tilbake kl. 14.';

  @override
  String get forwardingMobileConfirm => 'Ta imot samtaler på mobilen med 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Mobilen hører en tone og tar samtalen med 1. Svarer mobilsvareren, teller samtalen som ubesvart.';

  @override
  String get forwardingMobileNumber => 'Mobilnummer';

  @override
  String get forwardingMobileNumberHint =>
      'Nummeret Min mobil ringer. Samtalen går ut som en du ringer selv, med din anropssperre.';

  @override
  String get forwardingMobileTitle => 'Min mobil';

  @override
  String get forwardingMultipleCalls => 'Ta imot flere samtaler under en samtale';

  @override
  String get forwardingMultipleCallsHint => 'Av: mens du er i en samtale, følger nye samtaler regelen for opptatt.';

  @override
  String get forwardingNameCustom1 => 'Navn på den første egne statusen';

  @override
  String get forwardingNameCustom2 => 'Navn på den andre egne statusen';

  @override
  String get forwardingNamesNote => 'Dine navn på de to egne statusene. Tomt bruker telefonsystemets navn.';

  @override
  String get forwardingNamesTitle => 'Navn på statuser';

  @override
  String get forwardingNoExtension =>
      'Kontoen din har ikke noe internnummer, og dermed ingen status eller viderekobling. Be en administrator om et.';

  @override
  String get forwardingPush => 'Varsle appene om innkommende samtaler';

  @override
  String get forwardingQueues => 'Køer';

  @override
  String get forwardingQueuesHint => 'Hva denne statusen gjør med innloggingene dine i køer.';

  @override
  String get forwardingQueuesKeep => 'La dem være';

  @override
  String get forwardingQueuesLogIn => 'Logg meg inn i køene mine';

  @override
  String get forwardingQueuesLogOut => 'Logg meg ut av køene mine';

  @override
  String get forwardingRingDevices => 'La enhetene mine ringe';

  @override
  String get forwardingRingDevicesHint => 'Av sender hver samtale straks til regelen for ikke svar.';

  @override
  String get forwardingRingMobile => 'La mobilen min ringe samtidig';

  @override
  String get forwardingRingMobileHint => 'Krever et mobilnummer nedenfor.';

  @override
  String get forwardingRingSeconds => 'Ringetid i sekunder';

  @override
  String get forwardingRingSecondsHint =>
      'Hvor lenge enhetene ringer før en samtale teller som ubesvart. 0 bruker internnummerets ringetid.';

  @override
  String get forwardingRingSecondsInvalid => 'Ringetiden er 0 eller 5 til 600 sekunder.';

  @override
  String get forwardingRulesNote =>
      'Velg en status og angi hvor samtalene går. Innringere fra dette telefonsystemet og utenfra kan gå til ulike steder.';

  @override
  String get forwardingRulesTitle => 'Viderekobling etter status';

  @override
  String get forwardingSameForAll => 'Likt for alle som ringer';

  @override
  String get forwardingSave => 'Lagre viderekobling';

  @override
  String get forwardingSaveFailed => 'Viderekoblingen kunne ikke lagres.';

  @override
  String get forwardingSaved => 'Viderekoblingen er lagret.';

  @override
  String get forwardingSendTo => 'Send samtalene til';

  @override
  String get forwardingStatusCustom1 => 'Lunsj';

  @override
  String get forwardingStatusCustom2 => 'Forretningsreise';

  @override
  String get forwardingTargetBusy => 'Opptattsignal';

  @override
  String get forwardingTargetExtension => 'Et annet internnummer';

  @override
  String get forwardingTargetExternal => 'Eksternt nummer';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'En regel for $status mangler internnummer eller nummer.';
  }

  @override
  String get forwardingTargetMissing => 'Velg et internnummer eller skriv inn et nummer.';

  @override
  String get forwardingTargetMyMobile => 'Min mobil';

  @override
  String get forwardingTargetNone => 'Ingen steder, avslutt samtalen';

  @override
  String get forwardingTargetVoicemail => 'Talepost';

  @override
  String get forwardingTo => 'Til';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Til $at, deretter $status';
  }

  @override
  String get forwardingWhenBusy => 'Ved opptatt';

  @override
  String get forwardingWhenBusyHint => 'Når du ikke tar flere samtaler eller avviser en.';

  @override
  String get forwardingWhenNoAnswer => 'Når ingen svarer';

  @override
  String get forwardingWhenNoAnswerHint => 'Etter ringetiden, eller straks når ingen enhet ringer.';

  @override
  String get forwardingWhenUnregistered => 'Når ingen enhet er pålogget';

  @override
  String get forwardingWhenUnregisteredHint => 'Når ingen av telefonene, appene eller nettelefonene dine er pålogget.';

  @override
  String get hold => 'Sett på vent';

  @override
  String get keypad => 'Tastatur';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Demp';

  @override
  String get password => 'Passord';

  @override
  String get recentEmptyText => 'Anrop du ringer og tar imot på enhetene dine, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen anrop ennå';

  @override
  String get recentOpenDialPad => 'Åpne tastaturet';

  @override
  String get record => 'Ta opp';

  @override
  String get recoveryCode => 'Gjenopprettingskode';

  @override
  String get sessionsEmpty => 'Ingen økter.';

  @override
  String get sessionsEnd => 'Avslutt';

  @override
  String get sessionsEndFailed => 'Kunne ikke avslutte økten.';

  @override
  String sessionsLastSeen(String time) {
    return 'Sist aktiv: $time';
  }

  @override
  String get sessionsLoadFailed => 'Kunne ikke laste øktene.';

  @override
  String get sessionsOwnNote => 'Hvor kontoen din er innlogget nå.';

  @override
  String get sessionsSignOutEverywhere => 'Logg ut overalt…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Hver økt for kontoen din avsluttes, også denne. Deretter logger du inn igjen.';

  @override
  String sessionsStartedAt(String date) {
    return 'Logget inn $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Logget inn $date fra $ip';
  }

  @override
  String get sessionsTitle => 'Økter';

  @override
  String get sessionsUnknownDevice => 'Ukjent nettleser';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAllowNotifications => 'Tillat varsler';

  @override
  String get settingsAppLock => 'Applås';

  @override
  String get settingsAppLock15m => '15 minutter';

  @override
  String get settingsAppLock1m => '1 minutt';

  @override
  String get settingsAppLock30m => '30 minutter';

  @override
  String get settingsAppLock5m => '5 minutter';

  @override
  String get settingsAppLockAfter => 'Lås etter';

  @override
  String get settingsAppLockHint =>
      'Låser åpning av appen med fingeravtrykk, ansiktsgjenkjenning eller telefonens skjermlås og skjuler innhold i appbytteren. Innkommende anrop og varsler vises fortsatt.';

  @override
  String get settingsAppLockImmediately => 'Umiddelbart';

  @override
  String get settingsAppLockUnavailable =>
      'Sett opp fingeravtrykk, ansiktsgjenkjenning eller skjermlås i telefonens innstillinger først.';

  @override
  String get settingsAppLockedReason => 'Lås opp NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX er låst';

  @override
  String get settingsAppUnlock => 'Lås opp';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsCallWaiting => 'Samtale venter';

  @override
  String get settingsCallWaitingHint => 'Tillat at et nytt anrop ringer mens du er i en samtale.';

  @override
  String get settingsCalls => 'Samtaler';

  @override
  String get settingsClose => 'Lukk innstillinger';

  @override
  String get settingsDefaultRoute => 'Standard lydrute';

  @override
  String get settingsDeviceOffline => 'Frakoblet';

  @override
  String get settingsDeviceOnline => 'Tilkoblet';

  @override
  String get settingsDevicesEmpty => 'Ingen registrerte enheter.';

  @override
  String get settingsDevicesHeading => 'Registrerte enheter';

  @override
  String get settingsDevicesNoPermission => 'Bare administratorer kan se enhetene på dette telefonsystemet.';

  @override
  String get settingsDiagnostics => 'Lagre diagnostikk';

  @override
  String get settingsDiagnosticsFailed => 'Kunne ikke lagre diagnostikkfilen.';

  @override
  String get settingsDiagnosticsHint => 'Skriver en fil uten tokener, telefonnumre eller navn.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostikk lagret i $path.';
  }

  @override
  String get settingsForwarding => 'Viderekobling';

  @override
  String get settingsForwardingTitle => 'Status og viderekobling';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsInputLevel => 'Inngangsnivå';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLicences => 'Lisenser';

  @override
  String get settingsLicencesNotices => 'Tredjepartsmeldinger';

  @override
  String get settingsLicencesPackages => 'Pakker';

  @override
  String get settingsMoveDown => 'Flytt ned';

  @override
  String get settingsMoveUp => 'Flytt opp';

  @override
  String get settingsNoiseDefault => 'Støyreduksjon som standard';

  @override
  String get settingsNotifications => 'Varsler';

  @override
  String get settingsNotifyCalls => 'Innkommende anrop';

  @override
  String get settingsNotifyCallsHint => 'Alltid på så du ikke går glip av et anrop.';

  @override
  String get settingsNotifyMessages => 'Meldinger';

  @override
  String get settingsNotifyMissed => 'Tapte anrop';

  @override
  String get settingsNotifyPermissionOff => 'Varsler er slått av i telefonens innstillinger.';

  @override
  String get settingsNotifyVoicemail => 'Telefonsvarer';

  @override
  String get settingsOpenPhoneSettings => 'Åpne telefoninnstillinger';

  @override
  String get settingsPermissionDefault => 'Ikke spurt ennå';

  @override
  String get settingsPermissionDenied => 'Blokkert';

  @override
  String get settingsPermissionGranted => 'Tillatt';

  @override
  String get settingsPhoneCallList => 'Vis samtaler i telefonens egen anropsliste';

  @override
  String get settingsPhoneSystemActive => 'Tastaturet ringer herfra';

  @override
  String get settingsPhoneSystemName => 'Navn på denne telefonen';

  @override
  String get settingsPhoneSystemRename => 'Gi nytt navn';

  @override
  String get settingsPhoneSystemRenameTitle => 'Gi telefonsystemet nytt navn';

  @override
  String get settingsPlayTone => 'Spill av ringetonen';

  @override
  String get settingsRemove => 'Fjern fra denne telefonen';

  @override
  String get settingsRemoveText =>
      'Appen logger ut og glemmer dette telefonsystemet. Du kan legge det til igjen senere.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Fjerne $name?';
  }

  @override
  String get settingsRingTone => 'Ringetone';

  @override
  String get settingsRingToneSystem => 'Telefonens standard';

  @override
  String get settingsRouteBluetooth => 'Bluetooth eller hodesett';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Høyttaler';

  @override
  String get settingsRunSetup => 'Kjør oppsettet på nytt';

  @override
  String get settingsSameAsPhone => 'Samme som telefonen';

  @override
  String get settingsSecurity => 'Sikkerhet';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versjon ikke tilgjengelig';
  }

  @override
  String get settingsSessionsAndDevices => 'Økter og enheter';

  @override
  String get settingsSessionsThisPhone => 'Denne telefonen';

  @override
  String get settingsSignInAgain => 'Logg inn igjen';

  @override
  String get settingsSignOutPhone => 'Logg ut på denne telefonen';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Du vil ikke lenger motta anrop fra $name på denne telefonen før du logger inn igjen.';
  }

  @override
  String get settingsStopTest => 'Stopp';

  @override
  String get settingsTestMic => 'Test mikrofonen';

  @override
  String get settingsTestSpeaker => 'Spill av en testtone';

  @override
  String get settingsTextSize => 'Tekststørrelse';

  @override
  String get settingsTextSizeHint => 'Følger telefonens innstilling for tekststørrelse.';

  @override
  String get settingsTitle => 'Innstillinger';

  @override
  String get settingsToneBright => 'Lys';

  @override
  String get settingsToneChord => 'Akkord';

  @override
  String get settingsToneClassic => 'Klassisk';

  @override
  String get settingsToneSoft => 'Myk';

  @override
  String settingsVersion(String version) {
    return 'Versjon $version';
  }

  @override
  String get settingsVibration => 'Vibrasjon';

  @override
  String get setupAudioText => 'Si noe. Linjen beveger seg når mikrofonen hører deg.';

  @override
  String get setupAudioTitle => 'Test lyden';

  @override
  String get setupMicAllow => 'Tillat mikrofon';

  @override
  String get setupMicAllowed => 'Mikrofon er tillatt.';

  @override
  String get setupMicText =>
      'NeoPBX trenger mikrofonen for å ringe og svare på anrop. Lyd sendes bare under en samtale.';

  @override
  String get setupNotificationsAllowed => 'Varsler er tillatt.';

  @override
  String get setupNotificationsText =>
      'NeoPBX bruker varsler for å gi beskjed om innkommende anrop, meldinger og telefonsvarer.';

  @override
  String get setupPlayTestSound => 'Spill av en testlyd';

  @override
  String get setupSkip => 'Hopp over';

  @override
  String get setupStart => 'Start';

  @override
  String setupStep(String current, String total) {
    return 'Steg $current av $total';
  }

  @override
  String get setupSystemText =>
      'Anrop fra tastaturet går gjennom dette telefonsystemet. Du kan legge til et annet senere i Innstillinger.';

  @override
  String get setupSystemTitle => 'Velg ditt telefonsystem';

  @override
  String get signIn => 'Logg inn';

  @override
  String get signInCode => 'Kode';

  @override
  String get signInCodeText =>
      'Åpne autentiseringsappen din og skriv inn de seks sifrene den viser for dette telefonsystemet.';

  @override
  String get signInCodeTitle => 'Skriv inn koden';

  @override
  String get signInErrorUnknown => 'Noe gikk galt. Prøv igjen.';

  @override
  String get signInMustEnrol =>
      'Telefonsystemet ditt krever først en annen faktor. Sett den opp i nettkonsollen, og logg deretter inn her.';

  @override
  String get signInOtherAddress => 'Bruk en annen adresse';

  @override
  String signInProvider(String name) {
    return 'Logg inn med $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Påloggingen via $name ble ikke fullført.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Dette telefonsystemet kan ennå ikke logge appen inn via $name. Logg inn med passordet ditt, eller spør administratoren din.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Logg inn på $name';
  }

  @override
  String get signInUseAppCode => 'Bruk koden fra appen';

  @override
  String get signInUseRecovery => 'Bruk en gjenopprettingskode';

  @override
  String get signOut => 'Logg ut';

  @override
  String get speaker => 'Høyttaler';

  @override
  String get statusAvailable => 'Tilgjengelig';

  @override
  String get statusAvailableDetail => 'Anrop ringer på alle enhetene dine';

  @override
  String get statusAway => 'Borte';

  @override
  String get statusAwayDetail => 'Anrop ringer fortsatt, teamet ser at du er borte';

  @override
  String statusChange(String status) {
    return 'Din status: $status. Endre status';
  }

  @override
  String get statusClear => 'Fjern status';

  @override
  String get statusCustomTime => 'Velg et tidspunkt';

  @override
  String get statusDnd => 'Ikke forstyrr';

  @override
  String get statusDndDetail => 'Anrop går til talepost';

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
  String get statusNoRingDetail => 'Anrop ringer ikke på enhetene dine';

  @override
  String get statusRevertTo => 'Bytt deretter tilbake til';

  @override
  String get statusSave => 'Lagre';

  @override
  String get statusTitle => 'Din status';

  @override
  String statusUntilShort(String time) {
    return 'til $time';
  }

  @override
  String get systemsAdd => 'Legg til et telefonsystem';

  @override
  String systemsDetail(String name, String number) {
    return '$name, internnummer $number';
  }

  @override
  String get systemsHeading => 'Telefonsystemer';

  @override
  String get systemsSignedOut => 'Logget ut';

  @override
  String get systemsTitle => 'Telefonsystem';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Siste';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Talepost';

  @override
  String get teamEmptyText => 'Kollegene dine og statusen deres vises her.';

  @override
  String get teamEmptyTitle => 'Ingen kolleger å vise';

  @override
  String get themeDark => 'Mørk';

  @override
  String get themeLight => 'Lys';

  @override
  String get username => 'Brukernavn';

  @override
  String get voicemailEmptyText => 'Meldinger til deg og postkassene du kan lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen meldinger';
}
