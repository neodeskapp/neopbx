// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get addAddress => 'Adres';

  @override
  String get addChecking => 'Adres controleren';

  @override
  String get addErrorCertificate => 'Het certificaat van dit adres is niet geldig, dus de app maakt geen verbinding.';

  @override
  String get addErrorEmpty => 'Typ eerst het adres.';

  @override
  String get addErrorHttp => 'De app maakt alleen verbinding via https.';

  @override
  String get addErrorInvalid => 'Dit is geen adres. Typ het zoals pbx.example.com.';

  @override
  String get addErrorNetwork => 'Het adres is niet bereikbaar. Controleer het adres en de verbinding.';

  @override
  String get addErrorNotNeopbx => 'Op dit adres antwoordt geen NeoPBX.';

  @override
  String get addText => 'Typ het adres van je telefooncentrale. Je beheerder kan je zeggen wat het is.';

  @override
  String get answer => 'Aannemen';

  @override
  String get askFirst => 'Eerst vragen';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Terug naar het gesprek';

  @override
  String get barSettings => 'Instellingen';

  @override
  String barSystem(String name) {
    return 'Telefooncentrale: $name. Wisselen';
  }

  @override
  String get call => 'Bellen';

  @override
  String get callAddNow => 'Aan gesprek toevoegen';

  @override
  String get callAddPerson => 'Persoon toevoegen';

  @override
  String get callAddTitle => 'Een persoon aan het gesprek toevoegen';

  @override
  String callCalledYou(String number) {
    return 'Belde je vanaf $number';
  }

  @override
  String get callControls => 'Gespreksbediening';

  @override
  String get callFindColleague => 'Collega zoeken';

  @override
  String get callGood => 'Goede verbinding';

  @override
  String get callHangUp => 'Ophangen';

  @override
  String callHeldRow(String name) {
    return '$name, in de wacht. Naar dit gesprek wisselen';
  }

  @override
  String get callHereNow => 'Dit gesprek is nu hier';

  @override
  String get callHoldAnswer => 'In de wacht zetten en opnemen';

  @override
  String callIncomingFrom(String name) {
    return 'Inkomend gesprek van $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Inkomend op $line';
  }

  @override
  String get callJoin => 'Samenvoegen';

  @override
  String get callMicOpen => 'Instellingen van de telefoon openen';

  @override
  String get callMicText =>
      'NeoPBX heeft de microfoon nodig om te bellen en gesprekken aan te nemen. Zet Microfoon voor NeoPBX aan in de instellingen van de telefoon en kom dan terug.';

  @override
  String get callMicTitle => 'Microfoon toestaan';

  @override
  String get callMove => 'Dit gesprek verplaatsen';

  @override
  String get callMoveBack => 'Terug naar deze telefoon';

  @override
  String get callMoveCall => 'Gesprek verplaatsen';

  @override
  String get callNoise => 'Ruisonderdrukking';

  @override
  String callNowOn(String device) {
    return 'Nu op $device';
  }

  @override
  String callOnHold(String time) {
    return 'In de wacht $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Op $line van $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Opnieuw verbinden, $seconds s';
  }

  @override
  String get callReply => 'Antwoorden met een bericht';

  @override
  String get callReplyBusy => 'Ik zit in een ander gesprek. Laat een bericht achter.';

  @override
  String get callReplyChat => 'Kun je me een chatbericht sturen?';

  @override
  String get callReplyLater => 'Ik bel je over een paar minuten terug.';

  @override
  String get callReplyOwn => 'Of schrijf zelf iets';

  @override
  String get callReplySend => 'Versturen en weigeren';

  @override
  String callReplyTitle(String name) {
    return '$name antwoorden';
  }

  @override
  String get callResume => 'Hervatten';

  @override
  String get callSecondCall => 'Tweede gesprek';

  @override
  String get callSendNow => 'Nu doorverbinden';

  @override
  String get callSendVoicemail => 'Naar voicemail';

  @override
  String get callSwap => 'Wisselen';

  @override
  String get callTonesSent => 'Verstuurde tonen';

  @override
  String get callTransfer => 'Doorverbinden';

  @override
  String callTransferTitle(String name) {
    return '$name doorverbinden';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Zwakke verbinding';

  @override
  String get callWeakNote => 'Zwakke verbinding: je netwerk verliest geluid';

  @override
  String callWith(String name) {
    return 'Gesprek met $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Je belde $number';
  }

  @override
  String get cancel => 'Annuleren';

  @override
  String get chatEmptyText => 'Chats met je collega’s en berichten van buiten verschijnen hier.';

  @override
  String get chatEmptyTitle => 'Nog geen gesprekken in de chat';

  @override
  String get close => 'Sluiten';

  @override
  String get commonBack => 'Terug';

  @override
  String get commonContinue => 'Doorgaan';

  @override
  String get commonDone => 'Klaar';

  @override
  String get commonLoading => 'Laden...';

  @override
  String get commonNobodyMatches => 'Niemand komt overeen.';

  @override
  String get commonNone => 'Geen';

  @override
  String get commonOff => 'Uit';

  @override
  String get commonOn => 'Aan';

  @override
  String get commonReadOnlyPage => 'U kunt deze pagina bekijken, maar niet wijzigen.';

  @override
  String get commonRefresh => 'Vernieuwen';

  @override
  String get commonRetry => 'Opnieuw';

  @override
  String get dayFriday => 'Vrijdag';

  @override
  String get dayMonday => 'Maandag';

  @override
  String get daySaturday => 'Zaterdag';

  @override
  String get daySunday => 'Zondag';

  @override
  String get dayThursday => 'Donderdag';

  @override
  String get dayTuesday => 'Dinsdag';

  @override
  String get dayWednesday => 'Woensdag';

  @override
  String get decline => 'Weigeren';

  @override
  String dialCallAgain(String name, String number) {
    return '$name opnieuw bellen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name bellen';
  }

  @override
  String get dialErase => 'Laatste teken wissen';

  @override
  String dialExtension(String number) {
    return 'Toestel $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Bellen, vult $name in';
  }

  @override
  String get dialHash => 'Hekje';

  @override
  String get dialNothingTyped => 'Niets getypt';

  @override
  String get dialPad => 'Kiestoetsen';

  @override
  String get dialPlaceholder => 'Typ een naam of nummer';

  @override
  String get dialPlus => 'Plusteken toevoegen';

  @override
  String get dialStar => 'Ster';

  @override
  String get errorNetwork => 'De server is niet bereikbaar. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get errorNoPermission => 'U hebt geen toestemming om dit te doen. Vraag het een beheerder.';

  @override
  String get errorTryAgain => 'Opnieuw proberen';

  @override
  String forwardingAllCallers(String when) {
    return '$when: alle bellers';
  }

  @override
  String get forwardingAllCallersShort => 'Alle bellers';

  @override
  String get forwardingBoxUnknown => 'Een voicemailbox die je niet kunt zien';

  @override
  String get forwardingBusyNow => 'In gesprek';

  @override
  String get forwardingCallerPattern => 'Bellers';

  @override
  String get forwardingCallerPatternHint =>
      'Een nummer, een toestel, anonymous, of cijfers met * aan het begin of eind. Leeg voor alle bellers.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Bellers: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Kies een voicemailbox';

  @override
  String get forwardingChooseExtension => 'Kies een toestel';

  @override
  String get forwardingColDays => 'Dagen';

  @override
  String get forwardingDaysEvery => 'Elke dag';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from tot $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Maandag tot vrijdag';

  @override
  String get forwardingDaysWeekend => 'Weekend';

  @override
  String get forwardingDid => 'Gebeld nummer';

  @override
  String get forwardingDidHint => 'Alleen gesprekken naar dit nummer. Leeg voor elk gesprek.';

  @override
  String forwardingDidLine(String number) {
    return 'Naar $number';
  }

  @override
  String get forwardingDndNote =>
      'Niet storen laat geen enkel apparaat bellen. Gesprekken gaan waar de regels hieronder zeggen, of eindigen.';

  @override
  String get forwardingDuration => 'Hoe lang';

  @override
  String get forwardingDurationHint => 'Daarna gaat de status terug naar de vorige.';

  @override
  String get forwardingDurationNone => 'Tot ik hem verander';

  @override
  String get forwardingExceptionAdd => 'Uitzondering toevoegen';

  @override
  String get forwardingExceptionAddTitle => 'Uitzondering toevoegen';

  @override
  String get forwardingExceptionDelete => 'Verwijderen';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'De uitzondering $name verwijderen? Haar gesprekken volgen dan weer de statusregels.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Uitzondering verwijderen';

  @override
  String get forwardingExceptionDeleted => 'Uitzondering verwijderd.';

  @override
  String get forwardingExceptionDestination => 'Waar de gesprekken heen gaan';

  @override
  String get forwardingExceptionEdit => 'Bewerken';

  @override
  String get forwardingExceptionEditTitle => 'Uitzondering bewerken';

  @override
  String get forwardingExceptionName => 'Naam';

  @override
  String get forwardingExceptionNameHint => 'Om haar terug te vinden, bijvoorbeeld Kantoor Hamburg.';

  @override
  String get forwardingExceptionSave => 'Uitzondering opslaan';

  @override
  String get forwardingExceptionSaved => 'Uitzondering opgeslagen.';

  @override
  String get forwardingExceptionUnnamed => 'Zonder naam';

  @override
  String get forwardingExceptionsEmpty => 'Geen uitzonderingen. Elk gesprek volgt de statusregels.';

  @override
  String get forwardingExceptionsNote =>
      'Uitzonderingen komen voor de statusregels, in deze volgorde. De eerste die past bij beller, nummer en tijd neemt het gesprek.';

  @override
  String get forwardingExceptionsTitle => 'Uitzonderingen';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: bellers van buiten';
  }

  @override
  String get forwardingFrom => 'Van';

  @override
  String get forwardingHoursInvalid => 'Vul beide tijden in, of geen, en twee verschillende tijden.';

  @override
  String get forwardingHoursNote =>
      'Zonder dagen geldt elke dag. Zonder tijden geldt de hele dag. De tijden gelden in de tijdzone van de afdeling.';

  @override
  String get forwardingHoursTitle => 'Dagen en tijden';

  @override
  String get forwardingIgnoreRingGroups => 'Laat mij buiten gesprekken naar belgroepen';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: bellers van deze telefooncentrale';
  }

  @override
  String get forwardingLoadFailed => 'Dit kon niet worden geladen.';

  @override
  String get forwardingMessage => 'Bericht';

  @override
  String get forwardingMessageHint => 'Anderen zien het naast je status, bijvoorbeeld Terug om 14.00 uur.';

  @override
  String get forwardingMobileConfirm => 'Gesprekken op de mobiel met 1 aannemen';

  @override
  String get forwardingMobileConfirmHint =>
      'De mobiel hoort een toon en neemt het gesprek aan met 1. Neemt de voicemail van de mobiel op, dan telt het gesprek als niet beantwoord.';

  @override
  String get forwardingMobileNumber => 'Mobiel nummer';

  @override
  String get forwardingMobileNumberHint =>
      'Het nummer dat Mijn mobiel belt. Het gesprek gaat uit als een gesprek dat jij voert, met je belbeperking.';

  @override
  String get forwardingMobileTitle => 'Mijn mobiel';

  @override
  String get forwardingMultipleCalls => 'Meer gesprekken aannemen tijdens een gesprek';

  @override
  String get forwardingMultipleCallsHint =>
      'Uit: zolang je in gesprek bent, volgen nieuwe gesprekken de regel voor in gesprek.';

  @override
  String get forwardingNameCustom1 => 'Naam van de eerste eigen status';

  @override
  String get forwardingNameCustom2 => 'Naam van de tweede eigen status';

  @override
  String get forwardingNamesNote =>
      'Jouw namen voor de twee eigen statussen. Leeg neemt de naam van de telefooncentrale.';

  @override
  String get forwardingNamesTitle => 'Namen van statussen';

  @override
  String get forwardingNoExtension =>
      'Je account heeft geen toestel, dus geen status en geen doorschakeling. Vraag een beheerder erom.';

  @override
  String get forwardingPush => 'De apps melden dat er een gesprek binnenkomt';

  @override
  String get forwardingQueues => 'Wachtrijen';

  @override
  String get forwardingQueuesHint => 'Wat deze status doet met je aanmeldingen in wachtrijen.';

  @override
  String get forwardingQueuesKeep => 'Laten zoals ze zijn';

  @override
  String get forwardingQueuesLogIn => 'Aanmelden bij mijn wachtrijen';

  @override
  String get forwardingQueuesLogOut => 'Afmelden bij mijn wachtrijen';

  @override
  String get forwardingRingDevices => 'Mijn apparaten laten bellen';

  @override
  String get forwardingRingDevicesHint => 'Uit stuurt elk gesprek meteen naar de regel voor geen antwoord.';

  @override
  String get forwardingRingMobile => 'Mijn mobiel tegelijk laten bellen';

  @override
  String get forwardingRingMobileHint => 'Hiervoor is hieronder een mobiel nummer nodig.';

  @override
  String get forwardingRingSeconds => 'Beltijd in seconden';

  @override
  String get forwardingRingSecondsHint =>
      'Hoe lang de apparaten bellen voordat een gesprek als niet beantwoord telt. 0 neemt de beltijd van het toestel.';

  @override
  String get forwardingRingSecondsInvalid => 'De beltijd is 0 of 5 tot 600 seconden.';

  @override
  String get forwardingRulesNote =>
      'Kies een status en geef aan waar de gesprekken heen gaan. Bellers van deze telefooncentrale en bellers van buiten kunnen naar verschillende plekken gaan.';

  @override
  String get forwardingRulesTitle => 'Doorschakelen per status';

  @override
  String get forwardingSameForAll => 'Hetzelfde voor alle bellers';

  @override
  String get forwardingSave => 'Doorschakeling opslaan';

  @override
  String get forwardingSaveFailed => 'De doorschakeling kon niet worden opgeslagen.';

  @override
  String get forwardingSaved => 'Doorschakeling opgeslagen.';

  @override
  String get forwardingSendTo => 'Gesprekken sturen naar';

  @override
  String get forwardingStatusCustom1 => 'Lunch';

  @override
  String get forwardingStatusCustom2 => 'Zakenreis';

  @override
  String get forwardingTargetBusy => 'Bezettoon';

  @override
  String get forwardingTargetExtension => 'Ander toestel';

  @override
  String get forwardingTargetExternal => 'Extern nummer';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Bij een regel van $status ontbreekt het toestel of het nummer.';
  }

  @override
  String get forwardingTargetMissing => 'Kies een toestel of vul een nummer in.';

  @override
  String get forwardingTargetMyMobile => 'Mijn mobiel';

  @override
  String get forwardingTargetNone => 'Nergens heen, gesprek beëindigen';

  @override
  String get forwardingTargetVoicemail => 'Voicemail';

  @override
  String get forwardingTo => 'Tot';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Tot $at, daarna $status';
  }

  @override
  String get forwardingWhenBusy => 'Bij in gesprek';

  @override
  String get forwardingWhenBusyHint => 'Als je geen gesprekken meer aanneemt of er een weigert.';

  @override
  String get forwardingWhenNoAnswer => 'Als niemand opneemt';

  @override
  String get forwardingWhenNoAnswerHint => 'Na de beltijd, of meteen als geen apparaat belt.';

  @override
  String get forwardingWhenUnregistered => 'Als geen apparaat online is';

  @override
  String get forwardingWhenUnregisteredHint => 'Als geen van je telefoons, apps of webtelefoons is aangemeld.';

  @override
  String get hold => 'Wachtstand';

  @override
  String get keypad => 'Toetsenblok';

  @override
  String get microphone => 'Microfoon';

  @override
  String get mute => 'Dempen';

  @override
  String get password => 'Wachtwoord';

  @override
  String get recentEmptyText => 'Gesprekken die je op een van je apparaten voert en aanneemt, verschijnen hier.';

  @override
  String get recentEmptyTitle => 'Nog geen gesprekken';

  @override
  String get recentOpenDialPad => 'Toetsenblok openen';

  @override
  String get record => 'Opnemen';

  @override
  String get recoveryCode => 'Herstelcode';

  @override
  String get sessionsEmpty => 'Geen sessies.';

  @override
  String get sessionsEnd => 'Beëindigen';

  @override
  String get sessionsEndFailed => 'De sessie kon niet worden beëindigd.';

  @override
  String sessionsLastSeen(String time) {
    return 'Laatst actief: $time';
  }

  @override
  String get sessionsLoadFailed => 'De sessies konden niet worden geladen.';

  @override
  String get sessionsOwnNote => 'Waar je account nu is aangemeld.';

  @override
  String get sessionsSignOutEverywhere => 'Overal afmelden…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Elke sessie van je account eindigt, ook deze. Daarna meld je je opnieuw aan.';

  @override
  String sessionsStartedAt(String date) {
    return 'Aangemeld $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Aangemeld $date vanaf $ip';
  }

  @override
  String get sessionsTitle => 'Sessies';

  @override
  String get sessionsUnknownDevice => 'Onbekende browser';

  @override
  String get settingsAbout => 'Over';

  @override
  String get settingsAllowNotifications => 'Meldingen toestaan';

  @override
  String get settingsAppLock => 'App-vergrendeling';

  @override
  String get settingsAppLock15m => '15 minuten';

  @override
  String get settingsAppLock1m => '1 minuut';

  @override
  String get settingsAppLock30m => '30 minuten';

  @override
  String get settingsAppLock5m => '5 minuten';

  @override
  String get settingsAppLockAfter => 'Vergrendelen na';

  @override
  String get settingsAppLockHint =>
      'Vergrendelt het openen van de app met vingerafdruk, gezichtsherkenning of de schermvergrendeling van de telefoon en verbergt inhoud in de app-wisselaar. Inkomende oproepen en meldingen blijven zichtbaar.';

  @override
  String get settingsAppLockImmediately => 'Direct';

  @override
  String get settingsAppLockUnavailable =>
      'Stel eerst vingerafdruk, gezichtsherkenning of schermvergrendeling in via de telefooninstellingen.';

  @override
  String get settingsAppLockedReason => 'NeoPBX ontgrendelen';

  @override
  String get settingsAppLockedTitle => 'NeoPBX is vergrendeld';

  @override
  String get settingsAppUnlock => 'Ontgrendelen';

  @override
  String get settingsAppearance => 'Weergave';

  @override
  String get settingsCallWaiting => 'Wisselgesprek';

  @override
  String get settingsCallWaitingHint => 'Sta toe dat een tweede oproep overgaat tijdens een gesprek.';

  @override
  String get settingsCalls => 'Oproepen';

  @override
  String get settingsClose => 'Instellingen sluiten';

  @override
  String get settingsDefaultRoute => 'Standaard audioroute';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Geen geregistreerde apparaten.';

  @override
  String get settingsDevicesHeading => 'Geregistreerde apparaten';

  @override
  String get settingsDevicesNoPermission => 'Alleen beheerders kunnen de apparaten van deze telefooncentrale bekijken.';

  @override
  String get settingsDiagnostics => 'Diagnostiek opslaan';

  @override
  String get settingsDiagnosticsFailed => 'Het diagnostiekbestand kon niet worden opgeslagen.';

  @override
  String get settingsDiagnosticsHint => 'Schrijft een bestand zonder tokens, telefoonnummers of namen.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostiek opgeslagen in $path.';
  }

  @override
  String get settingsForwarding => 'Doorschakelen';

  @override
  String get settingsForwardingTitle => 'Status en doorschakelen';

  @override
  String get settingsGallery => 'Componentengalerij';

  @override
  String get settingsInputLevel => 'Ingangsniveau';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsLicences => 'Licenties';

  @override
  String get settingsLicencesNotices => 'Meldingen van derden';

  @override
  String get settingsLicencesPackages => 'Pakketten';

  @override
  String get settingsMoveDown => 'Omlaag verplaatsen';

  @override
  String get settingsMoveUp => 'Omhoog verplaatsen';

  @override
  String get settingsNoiseDefault => 'Ruisonderdrukking standaard aan';

  @override
  String get settingsNotifications => 'Meldingen';

  @override
  String get settingsNotifyCalls => 'Inkomende oproepen';

  @override
  String get settingsNotifyCallsHint => 'Altijd aan zodat je geen oproep mist.';

  @override
  String get settingsNotifyMessages => 'Berichten';

  @override
  String get settingsNotifyMissed => 'Gemiste oproepen';

  @override
  String get settingsNotifyPermissionOff => 'Meldingen staan uit in de telefooninstellingen.';

  @override
  String get settingsNotifyVoicemail => 'Voicemail';

  @override
  String get settingsOpenPhoneSettings => 'Telefooninstellingen openen';

  @override
  String get settingsPermissionDefault => 'Nog niet gevraagd';

  @override
  String get settingsPermissionDenied => 'Geblokkeerd';

  @override
  String get settingsPermissionGranted => 'Toegestaan';

  @override
  String get settingsPhoneCallList => 'Oproepen tonen in de bellijst van de telefoon';

  @override
  String get settingsPhoneSystemActive => 'Toetsenblok belt vanaf hier';

  @override
  String get settingsPhoneSystemName => 'Naam op deze telefoon';

  @override
  String get settingsPhoneSystemRename => 'Hernoemen';

  @override
  String get settingsPhoneSystemRenameTitle => 'Telefooncentrale hernoemen';

  @override
  String get settingsPlayTone => 'Beltoon afspelen';

  @override
  String get settingsRemove => 'Van deze telefoon verwijderen';

  @override
  String get settingsRemoveText =>
      'De app meldt zich af en vergeet deze telefooncentrale. Je kunt hem later weer toevoegen.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get settingsRingTone => 'Beltoon';

  @override
  String get settingsRingToneSystem => 'Standaard van de telefoon';

  @override
  String get settingsRouteBluetooth => 'Bluetooth of headset';

  @override
  String get settingsRouteEarpiece => 'Telefoon';

  @override
  String get settingsRouteSpeaker => 'Luidspreker';

  @override
  String get settingsRunSetup => 'Instellen opnieuw uitvoeren';

  @override
  String get settingsSameAsPhone => 'Zoals de telefoon';

  @override
  String get settingsSecurity => 'Beveiliging';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versie niet beschikbaar';
  }

  @override
  String get settingsSessionsAndDevices => 'Sessies en apparaten';

  @override
  String get settingsSessionsThisPhone => 'Deze telefoon';

  @override
  String get settingsSignInAgain => 'Opnieuw aanmelden';

  @override
  String get settingsSignOutPhone => 'Uitloggen op deze telefoon';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Je ontvangt geen oproepen meer van $name op deze telefoon totdat je weer inlogt.';
  }

  @override
  String get settingsStopTest => 'Stoppen';

  @override
  String get settingsTestMic => 'De microfoon testen';

  @override
  String get settingsTestSpeaker => 'Testtoon afspelen';

  @override
  String get settingsTextSize => 'Tekstgrootte';

  @override
  String get settingsTextSizeHint => 'Volgt de tekstgrootte van de telefoon.';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get settingsToneBright => 'Helder';

  @override
  String get settingsToneChord => 'Akkoord';

  @override
  String get settingsToneClassic => 'Klassiek';

  @override
  String get settingsToneSoft => 'Zacht';

  @override
  String settingsVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get settingsVibration => 'Trillen';

  @override
  String get setupAudioText => 'Zeg iets. De balk beweegt wanneer de microfoon je hoort.';

  @override
  String get setupAudioTitle => 'Test je audio';

  @override
  String get setupMicAllow => 'Microfoon toestaan';

  @override
  String get setupMicAllowed => 'Microfoon is toegestaan.';

  @override
  String get setupMicText =>
      'NeoPBX heeft de microfoon nodig om te bellen en gebeld te worden. Geluid wordt alleen tijdens een gesprek verzonden.';

  @override
  String get setupNotificationsAllowed => 'Meldingen zijn toegestaan.';

  @override
  String get setupNotificationsText => 'NeoPBX gebruikt meldingen voor inkomende oproepen, berichten en voicemail.';

  @override
  String get setupPlayTestSound => 'Testgeluid afspelen';

  @override
  String get setupSkip => 'Overslaan';

  @override
  String get setupStart => 'Starten';

  @override
  String setupStep(String current, String total) {
    return 'Stap $current van $total';
  }

  @override
  String get setupSystemText =>
      'Oproepen vanaf het toetsenblok gaan via deze telefooncentrale. Je kunt er later nog een toevoegen in Instellingen.';

  @override
  String get setupSystemTitle => 'Kies je telefooncentrale';

  @override
  String get signIn => 'Inloggen';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeText =>
      'Open je authenticator-app en voer de zes cijfers in die hij voor deze telefooncentrale toont.';

  @override
  String get signInCodeTitle => 'Voer de code in';

  @override
  String get signInErrorUnknown => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get signInMustEnrol =>
      'Je telefooncentrale vraagt eerst om een tweede factor. Stel die in de webconsole in en meld je dan hier aan.';

  @override
  String get signInOtherAddress => 'Ander adres gebruiken';

  @override
  String signInProvider(String name) {
    return 'Aanmelden met $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'De aanmelding via $name is niet afgerond.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Deze telefooncentrale kan de app nog niet aanmelden via $name. Meld je aan met je wachtwoord of vraag het je beheerder.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Aanmelden bij $name';
  }

  @override
  String get signInUseAppCode => 'Code uit de app gebruiken';

  @override
  String get signInUseRecovery => 'Herstelcode gebruiken';

  @override
  String get signOut => 'Afmelden';

  @override
  String get speaker => 'Luidspreker';

  @override
  String get statusAvailable => 'Beschikbaar';

  @override
  String get statusAvailableDetail => 'Gesprekken gaan over op al je apparaten';

  @override
  String get statusAway => 'Afwezig';

  @override
  String get statusAwayDetail => 'Gesprekken gaan nog over, het team ziet dat je afwezig bent';

  @override
  String statusChange(String status) {
    return 'Je status: $status. Status wijzigen';
  }

  @override
  String get statusClear => 'Status wissen';

  @override
  String get statusCustomTime => 'Tijd kiezen';

  @override
  String get statusDnd => 'Niet storen';

  @override
  String get statusDndDetail => 'Gesprekken gaan naar voicemail';

  @override
  String get statusDuration1h => '1 uur';

  @override
  String get statusDuration2h => '2 uur';

  @override
  String get statusDuration30m => '30 minuten';

  @override
  String get statusDuration4h => '4 uur';

  @override
  String get statusDuration8h => '8 uur';

  @override
  String get statusNoRingDetail => 'Oproepen gaan niet over op je apparaten';

  @override
  String get statusRevertTo => 'Daarna terug naar';

  @override
  String get statusSave => 'Opslaan';

  @override
  String get statusTitle => 'Je status';

  @override
  String statusUntilShort(String time) {
    return 'tot $time';
  }

  @override
  String get systemsAdd => 'Telefooncentrale toevoegen';

  @override
  String systemsDetail(String name, String number) {
    return '$name, toestel $number';
  }

  @override
  String get systemsHeading => 'Telefooncentrales';

  @override
  String get systemsSignedOut => 'Afgemeld';

  @override
  String get systemsTitle => 'Telefooncentrale';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recent';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Voicemail';

  @override
  String get teamEmptyText => 'Je collega’s en hun status verschijnen hier.';

  @override
  String get teamEmptyTitle => 'Geen collega’s om te tonen';

  @override
  String get themeDark => 'Donker';

  @override
  String get themeLight => 'Licht';

  @override
  String get username => 'Gebruikersnaam';

  @override
  String get voicemailEmptyText => 'Berichten voor jou en de voicemailboxen die je mag beluisteren, verschijnen hier.';

  @override
  String get voicemailEmptyTitle => 'Geen berichten';
}
