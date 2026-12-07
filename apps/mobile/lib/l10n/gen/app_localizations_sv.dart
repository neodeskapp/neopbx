// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get addAddress => 'Adress';

  @override
  String get addChecking => 'Kontrollerar adressen';

  @override
  String get addErrorCertificate => 'Certifikatet för den här adressen är inte giltigt, så appen ansluter inte.';

  @override
  String get addErrorEmpty => 'Skriv adressen först.';

  @override
  String get addErrorHttp => 'Appen ansluter bara via https.';

  @override
  String get addErrorInvalid => 'Det här är ingen adress. Skriv den som pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adressen går inte att nå. Kontrollera den och anslutningen.';

  @override
  String get addErrorNotNeopbx => 'Ingen NeoPBX svarar på den här adressen.';

  @override
  String get addText => 'Skriv adressen till ditt telefonsystem. Din administratör kan säga vad den är.';

  @override
  String get answer => 'Svara';

  @override
  String get askFirst => 'Fråga först';

  @override
  String get audio => 'Ljud';

  @override
  String get backToCall => 'Tillbaka till samtalet';

  @override
  String get barSettings => 'Inställningar';

  @override
  String barSystem(String name) {
    return 'Telefonsystem: $name. Byt';
  }

  @override
  String get call => 'Ring';

  @override
  String get callAddNow => 'Lägg till i samtalet';

  @override
  String get callAddPerson => 'Lägg till person';

  @override
  String get callAddTitle => 'Lägg till en person i samtalet';

  @override
  String callCalledYou(String number) {
    return 'Ringde dig från $number';
  }

  @override
  String get callControls => 'Samtalsknappar';

  @override
  String get callFindColleague => 'Hitta en kollega';

  @override
  String get callGood => 'Bra anslutning';

  @override
  String get callHangUp => 'Lägg på';

  @override
  String callHeldRow(String name) {
    return '$name, parkerat. Byt till det här samtalet';
  }

  @override
  String get callHereNow => 'Det här samtalet är här nu';

  @override
  String get callHoldAnswer => 'Parkera och svara';

  @override
  String callIncomingFrom(String name) {
    return 'Inkommande samtal från $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Inkommande på $line';
  }

  @override
  String get callJoin => 'Slå ihop';

  @override
  String get callMicOpen => 'Öppna telefonens inställningar';

  @override
  String get callMicText =>
      'NeoPBX behöver mikrofonen för att ringa och ta emot samtal. Slå på Mikrofon för NeoPBX i telefonens inställningar och kom sedan tillbaka.';

  @override
  String get callMicTitle => 'Tillåt mikrofonen';

  @override
  String get callMove => 'Flytta det här samtalet';

  @override
  String get callMoveBack => 'Flytta tillbaka till den här telefonen';

  @override
  String get callMoveCall => 'Flytta samtalet';

  @override
  String get callNoise => 'Brusreducering';

  @override
  String callNowOn(String device) {
    return 'Nu på $device';
  }

  @override
  String callOnHold(String time) {
    return 'Parkerat $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'På $line från $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Återansluter, $seconds s';
  }

  @override
  String get callReply => 'Svara med ett meddelande';

  @override
  String get callReplyBusy => 'Jag sitter i ett annat samtal. Lämna gärna ett meddelande.';

  @override
  String get callReplyChat => 'Kan du skicka ett chattmeddelande till mig?';

  @override
  String get callReplyLater => 'Jag ringer tillbaka om några minuter.';

  @override
  String get callReplyOwn => 'Eller skriv ett eget';

  @override
  String get callReplySend => 'Skicka och avvisa';

  @override
  String callReplyTitle(String name) {
    return 'Svara $name';
  }

  @override
  String get callResume => 'Återuppta';

  @override
  String get callSecondCall => 'Andra samtalet';

  @override
  String get callSendNow => 'Koppla vidare nu';

  @override
  String get callSendVoicemail => 'Skicka till röstbrevlådan';

  @override
  String get callSwap => 'Växla';

  @override
  String get callTonesSent => 'Skickade toner';

  @override
  String get callTransfer => 'Koppla vidare';

  @override
  String callTransferTitle(String name) {
    return 'Koppla vidare $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Svag anslutning';

  @override
  String get callWeakNote => 'Svag anslutning: ditt nätverk tappar ljud';

  @override
  String callWith(String name) {
    return 'Samtal med $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Du ringde $number';
  }

  @override
  String get cancel => 'Avbryt';

  @override
  String get chatEmptyText => 'Chattar med dina kollegor och meddelanden utifrån visas här.';

  @override
  String get chatEmptyTitle => 'Inga konversationer än';

  @override
  String get close => 'Stäng';

  @override
  String get commonBack => 'Tillbaka';

  @override
  String get commonContinue => 'Fortsätt';

  @override
  String get commonDone => 'Klar';

  @override
  String get commonLoading => 'Laddar...';

  @override
  String get commonNobodyMatches => 'Ingen matchar.';

  @override
  String get commonNone => 'Ingen';

  @override
  String get commonOff => 'Av';

  @override
  String get commonOn => 'På';

  @override
  String get commonReadOnlyPage => 'Du kan visa den här sidan men inte ändra den.';

  @override
  String get commonRefresh => 'Uppdatera';

  @override
  String get commonRetry => 'Försök igen';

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
  String get decline => 'Avvisa';

  @override
  String dialCallAgain(String name, String number) {
    return 'Ring $name igen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Ring $name';
  }

  @override
  String get dialErase => 'Radera sista tecknet';

  @override
  String dialExtension(String number) {
    return 'Anknytning $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ring, fyller i $name';
  }

  @override
  String get dialHash => 'Fyrkant';

  @override
  String get dialNothingTyped => 'Inget skrivet';

  @override
  String get dialPad => 'Knappsats för uppringning';

  @override
  String get dialPlaceholder => 'Skriv ett namn eller nummer';

  @override
  String get dialPlus => 'Lägg till ett plustecken';

  @override
  String get dialStar => 'Stjärna';

  @override
  String get errorNetwork => 'Det gick inte att nå servern. Kontrollera anslutningen och försök igen.';

  @override
  String get errorNoPermission => 'Du har inte behörighet att göra detta. Fråga en administratör.';

  @override
  String get errorTryAgain => 'Försök igen';

  @override
  String forwardingAllCallers(String when) {
    return '$when: alla som ringer';
  }

  @override
  String get forwardingAllCallersShort => 'Alla som ringer';

  @override
  String get forwardingBoxUnknown => 'En röstbrevlåda du inte kan se';

  @override
  String get forwardingBusyNow => 'Upptagen';

  @override
  String get forwardingCallerPattern => 'Uppringare';

  @override
  String get forwardingCallerPatternHint =>
      'Ett nummer, en anknytning, anonymous, eller siffror med * i början eller slutet. Tomt för alla som ringer.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Uppringare: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Välj en röstbrevlåda';

  @override
  String get forwardingChooseExtension => 'Välj en anknytning';

  @override
  String get forwardingColDays => 'Dagar';

  @override
  String get forwardingDaysEvery => 'Varje dag';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from till $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Måndag till fredag';

  @override
  String get forwardingDaysWeekend => 'Helg';

  @override
  String get forwardingDid => 'Uppringt nummer';

  @override
  String get forwardingDidHint => 'Bara samtal till det här numret. Tomt för alla samtal.';

  @override
  String forwardingDidLine(String number) {
    return 'Till $number';
  }

  @override
  String get forwardingDndNote =>
      'Stör ej låter ingen enhet ringa. Samtal går dit reglerna nedan säger, eller avslutas.';

  @override
  String get forwardingDuration => 'Hur länge';

  @override
  String get forwardingDurationHint => 'Efter den tiden går statusen tillbaka till den förra.';

  @override
  String get forwardingDurationNone => 'Tills jag ändrar den';

  @override
  String get forwardingExceptionAdd => 'Lägg till undantag';

  @override
  String get forwardingExceptionAddTitle => 'Lägg till undantag';

  @override
  String get forwardingExceptionDelete => 'Ta bort';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Ta bort undantaget $name? Dess samtal följer då statusreglerna igen.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Ta bort undantag';

  @override
  String get forwardingExceptionDeleted => 'Undantaget är borttaget.';

  @override
  String get forwardingExceptionDestination => 'Vart samtalen går';

  @override
  String get forwardingExceptionEdit => 'Redigera';

  @override
  String get forwardingExceptionEditTitle => 'Redigera undantag';

  @override
  String get forwardingExceptionName => 'Namn';

  @override
  String get forwardingExceptionNameHint => 'Så att du hittar det igen, till exempel Kontoret i Hamburg.';

  @override
  String get forwardingExceptionSave => 'Spara undantag';

  @override
  String get forwardingExceptionSaved => 'Undantaget är sparat.';

  @override
  String get forwardingExceptionUnnamed => 'Utan namn';

  @override
  String get forwardingExceptionsEmpty => 'Inga undantag. Varje samtal följer statusreglerna.';

  @override
  String get forwardingExceptionsNote =>
      'Undantag kommer före statusreglerna, i den här ordningen. Det första som passar uppringaren, numret och tiden tar samtalet.';

  @override
  String get forwardingExceptionsTitle => 'Undantag';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: uppringare utifrån';
  }

  @override
  String get forwardingFrom => 'Från';

  @override
  String get forwardingHoursInvalid => 'Ange båda tiderna, eller ingen, och två olika tider.';

  @override
  String get forwardingHoursNote =>
      'Utan dagar gäller varje dag. Utan tider gäller hela dagen. Tiderna gäller i avdelningens tidszon.';

  @override
  String get forwardingHoursTitle => 'Dagar och tider';

  @override
  String get forwardingIgnoreRingGroups => 'Lämna mig utanför samtal till ringgrupper';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: uppringare i det här telefonsystemet';
  }

  @override
  String get forwardingLoadFailed => 'Det gick inte att läsa in.';

  @override
  String get forwardingMessage => 'Meddelande';

  @override
  String get forwardingMessageHint => 'Andra ser det vid din status, till exempel Tillbaka kl. 14.';

  @override
  String get forwardingMobileConfirm => 'Ta emot samtal på mobilen med 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Mobilen hör en ton och tar samtalet med 1. Svarar mobilens röstbrevlåda räknas samtalet som obesvarat.';

  @override
  String get forwardingMobileNumber => 'Mobilnummer';

  @override
  String get forwardingMobileNumberHint =>
      'Numret som Min mobil ringer. Samtalet går ut som ett du själv ringer, med din samtalsspärr.';

  @override
  String get forwardingMobileTitle => 'Min mobil';

  @override
  String get forwardingMultipleCalls => 'Ta emot fler samtal under ett samtal';

  @override
  String get forwardingMultipleCallsHint => 'Av: medan du är i ett samtal följer nya samtal regeln för upptagen.';

  @override
  String get forwardingNameCustom1 => 'Namn på den första egna statusen';

  @override
  String get forwardingNameCustom2 => 'Namn på den andra egna statusen';

  @override
  String get forwardingNamesNote => 'Dina namn på de två egna statusarna. Tomt använder telefonsystemets namn.';

  @override
  String get forwardingNamesTitle => 'Namn på statusar';

  @override
  String get forwardingNoExtension =>
      'Ditt konto har ingen anknytning och därför ingen status eller vidarekoppling. Be en administratör om en.';

  @override
  String get forwardingPush => 'Meddela apparna om inkommande samtal';

  @override
  String get forwardingQueues => 'Köer';

  @override
  String get forwardingQueuesHint => 'Vad den här statusen gör med dina inloggningar i köer.';

  @override
  String get forwardingQueuesKeep => 'Låt dem vara';

  @override
  String get forwardingQueuesLogIn => 'Logga in mig i mina köer';

  @override
  String get forwardingQueuesLogOut => 'Logga ut mig ur mina köer';

  @override
  String get forwardingRingDevices => 'Låt mina enheter ringa';

  @override
  String get forwardingRingDevicesHint => 'Av skickar varje samtal direkt till regeln för inget svar.';

  @override
  String get forwardingRingMobile => 'Låt min mobil ringa samtidigt';

  @override
  String get forwardingRingMobileHint => 'Kräver ett mobilnummer nedan.';

  @override
  String get forwardingRingSeconds => 'Ringtid i sekunder';

  @override
  String get forwardingRingSecondsHint =>
      'Hur länge enheterna ringer innan ett samtal räknas som obesvarat. 0 använder anknytningens ringtid.';

  @override
  String get forwardingRingSecondsInvalid => 'Ringtiden är 0 eller 5 till 600 sekunder.';

  @override
  String get forwardingRulesNote =>
      'Välj en status och ange vart dess samtal går. Uppringare i det här telefonsystemet och utifrån kan gå till olika ställen.';

  @override
  String get forwardingRulesTitle => 'Vidarekoppling per status';

  @override
  String get forwardingSameForAll => 'Samma för alla som ringer';

  @override
  String get forwardingSave => 'Spara vidarekoppling';

  @override
  String get forwardingSaveFailed => 'Vidarekopplingen kunde inte sparas.';

  @override
  String get forwardingSaved => 'Vidarekopplingen är sparad.';

  @override
  String get forwardingSendTo => 'Skicka samtalen till';

  @override
  String get forwardingStatusCustom1 => 'Lunch';

  @override
  String get forwardingStatusCustom2 => 'Tjänsteresa';

  @override
  String get forwardingTargetBusy => 'Upptagetton';

  @override
  String get forwardingTargetExtension => 'En annan anknytning';

  @override
  String get forwardingTargetExternal => 'Externt nummer';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'En regel för $status saknar anknytning eller nummer.';
  }

  @override
  String get forwardingTargetMissing => 'Välj en anknytning eller ange ett nummer.';

  @override
  String get forwardingTargetMyMobile => 'Min mobil';

  @override
  String get forwardingTargetNone => 'Ingenstans, avsluta samtalet';

  @override
  String get forwardingTargetVoicemail => 'Röstbrevlåda';

  @override
  String get forwardingTo => 'Till';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Till $at, sedan $status';
  }

  @override
  String get forwardingWhenBusy => 'Vid upptaget';

  @override
  String get forwardingWhenBusyHint => 'När du inte tar fler samtal eller avvisar ett.';

  @override
  String get forwardingWhenNoAnswer => 'När ingen svarar';

  @override
  String get forwardingWhenNoAnswerHint => 'Efter ringtiden, eller direkt när ingen enhet ringer.';

  @override
  String get forwardingWhenUnregistered => 'När ingen enhet är online';

  @override
  String get forwardingWhenUnregisteredHint => 'När ingen av dina telefoner, appar eller webbtelefoner är inloggad.';

  @override
  String get hold => 'Parkera';

  @override
  String get keypad => 'Knappsats';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Ljud av';

  @override
  String get password => 'Lösenord';

  @override
  String get recentEmptyText => 'Samtal du ringer och tar emot på någon av dina enheter visas här.';

  @override
  String get recentEmptyTitle => 'Inga samtal än';

  @override
  String get recentOpenDialPad => 'Öppna knappsatsen';

  @override
  String get record => 'Spela in';

  @override
  String get recoveryCode => 'Återställningskod';

  @override
  String get sessionsEmpty => 'Inga sessioner.';

  @override
  String get sessionsEnd => 'Avsluta';

  @override
  String get sessionsEndFailed => 'Sessionen kunde inte avslutas.';

  @override
  String sessionsLastSeen(String time) {
    return 'Senast aktiv: $time';
  }

  @override
  String get sessionsLoadFailed => 'Sessionerna kunde inte läsas in.';

  @override
  String get sessionsOwnNote => 'Var ditt konto är inloggat just nu.';

  @override
  String get sessionsSignOutEverywhere => 'Logga ut överallt…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Varje session för ditt konto avslutas, även den här. Sedan loggar du in igen.';

  @override
  String sessionsStartedAt(String date) {
    return 'Inloggad $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Inloggad $date från $ip';
  }

  @override
  String get sessionsTitle => 'Sessioner';

  @override
  String get sessionsUnknownDevice => 'Okänd webbläsare';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAllowNotifications => 'Tillåt aviseringar';

  @override
  String get settingsAppLock => 'Applås';

  @override
  String get settingsAppLock15m => '15 minuter';

  @override
  String get settingsAppLock1m => '1 minut';

  @override
  String get settingsAppLock30m => '30 minuter';

  @override
  String get settingsAppLock5m => '5 minuter';

  @override
  String get settingsAppLockAfter => 'Lås efter';

  @override
  String get settingsAppLockHint =>
      'Låser öppning av appen med fingeravtryck, ansiktsigenkänning eller telefonens skärmlås och döljer innehåll i appväxlaren. Inkommande samtal och aviseringar visas fortfarande.';

  @override
  String get settingsAppLockImmediately => 'Direkt';

  @override
  String get settingsAppLockUnavailable =>
      'Ställ först in fingeravtryck, ansiktsigenkänning eller skärmlås i telefonens inställningar.';

  @override
  String get settingsAppLockedReason => 'Lås upp NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX är låst';

  @override
  String get settingsAppUnlock => 'Lås upp';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsCallWaiting => 'Samtal väntar';

  @override
  String get settingsCallWaitingHint => 'Tillåt ett andra samtal att ringa medan du är i ett samtal.';

  @override
  String get settingsCalls => 'Samtal';

  @override
  String get settingsClose => 'Stäng inställningar';

  @override
  String get settingsDefaultRoute => 'Standardljudväg';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Inga registrerade enheter.';

  @override
  String get settingsDevicesHeading => 'Registrerade enheter';

  @override
  String get settingsDevicesNoPermission => 'Endast administratörer kan se enheterna i detta telefonsystem.';

  @override
  String get settingsDiagnostics => 'Spara diagnostik';

  @override
  String get settingsDiagnosticsFailed => 'Det gick inte att spara diagnostikfilen.';

  @override
  String get settingsDiagnosticsHint => 'Skriver en fil utan token, telefonnummer eller namn.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostik sparad till $path.';
  }

  @override
  String get settingsForwarding => 'Vidarekoppling';

  @override
  String get settingsForwardingTitle => 'Status och vidarekoppling';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsInputLevel => 'Ingångsnivå';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLicences => 'Licenser';

  @override
  String get settingsLicencesNotices => 'Meddelanden från tredje part';

  @override
  String get settingsLicencesPackages => 'Paket';

  @override
  String get settingsMoveDown => 'Flytta nedåt';

  @override
  String get settingsMoveUp => 'Flytta uppåt';

  @override
  String get settingsNoiseDefault => 'Brusreducering som standard';

  @override
  String get settingsNotifications => 'Aviseringar';

  @override
  String get settingsNotifyCalls => 'Inkommande samtal';

  @override
  String get settingsNotifyCallsHint => 'Alltid på så att du inte missar något samtal.';

  @override
  String get settingsNotifyMessages => 'Meddelanden';

  @override
  String get settingsNotifyMissed => 'Missade samtal';

  @override
  String get settingsNotifyPermissionOff => 'Aviseringar är avstängda i telefonens inställningar.';

  @override
  String get settingsNotifyVoicemail => 'Röstbrevlåda';

  @override
  String get settingsOpenPhoneSettings => 'Öppna telefoninställningar';

  @override
  String get settingsPermissionDefault => 'Inte frågat än';

  @override
  String get settingsPermissionDenied => 'Blockerade';

  @override
  String get settingsPermissionGranted => 'Tillåtna';

  @override
  String get settingsPhoneCallList => 'Visa samtal i telefonens egen samtalslista';

  @override
  String get settingsPhoneSystemActive => 'Knappsatsen ringer härifrån';

  @override
  String get settingsPhoneSystemName => 'Namn på den här telefonen';

  @override
  String get settingsPhoneSystemRename => 'Byt namn';

  @override
  String get settingsPhoneSystemRenameTitle => 'Byt namn på telefonsystem';

  @override
  String get settingsPlayTone => 'Spela upp ringsignalen';

  @override
  String get settingsRemove => 'Ta bort från den här telefonen';

  @override
  String get settingsRemoveText =>
      'Appen loggar ut och glömmer det här telefonsystemet. Du kan lägga till det igen senare.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get settingsRingTone => 'Ringsignal';

  @override
  String get settingsRingToneSystem => 'Telefonens standard';

  @override
  String get settingsRouteBluetooth => 'Bluetooth eller headset';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Högtalare';

  @override
  String get settingsRunSetup => 'Kör konfigurationen igen';

  @override
  String get settingsSameAsPhone => 'Samma som telefonen';

  @override
  String get settingsSecurity => 'Säkerhet';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: version inte tillgänglig';
  }

  @override
  String get settingsSessionsAndDevices => 'Sessioner och enheter';

  @override
  String get settingsSessionsThisPhone => 'Den här telefonen';

  @override
  String get settingsSignInAgain => 'Logga in igen';

  @override
  String get settingsSignOutPhone => 'Logga ut från den här telefonen';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Du får inga fler samtal från $name på den här telefonen förrän du loggar in igen.';
  }

  @override
  String get settingsStopTest => 'Stoppa';

  @override
  String get settingsTestMic => 'Testa mikrofonen';

  @override
  String get settingsTestSpeaker => 'Spela en testton';

  @override
  String get settingsTextSize => 'Textstorlek';

  @override
  String get settingsTextSizeHint => 'Följer telefonens inställning för textstorlek.';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String get settingsToneBright => 'Ljus';

  @override
  String get settingsToneChord => 'Ackord';

  @override
  String get settingsToneClassic => 'Klassisk';

  @override
  String get settingsToneSoft => 'Mjuk';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get setupAudioText => 'Säg något. Stapeln rör sig när mikrofonen hör dig.';

  @override
  String get setupAudioTitle => 'Testa ditt ljud';

  @override
  String get setupMicAllow => 'Tillåt mikrofon';

  @override
  String get setupMicAllowed => 'Mikrofon är tillåten.';

  @override
  String get setupMicText =>
      'NeoPBX behöver mikrofonen för att ringa och ta emot samtal. Ljud skickas bara under ett samtal.';

  @override
  String get setupNotificationsAllowed => 'Aviseringar är tillåtna.';

  @override
  String get setupNotificationsText =>
      'NeoPBX använder aviseringar för att meddela dig om inkommande samtal, meddelanden och röstbrevlåda.';

  @override
  String get setupPlayTestSound => 'Spela ett testljud';

  @override
  String get setupSkip => 'Hoppa över';

  @override
  String get setupStart => 'Starta';

  @override
  String setupStep(String current, String total) {
    return 'Steg $current av $total';
  }

  @override
  String get setupSystemText =>
      'Samtal från knappsatsen går via det här telefonsystemet. Du kan lägga till ett annat senare i Inställningar.';

  @override
  String get setupSystemTitle => 'Välj ditt telefonsystem';

  @override
  String get signIn => 'Logga in';

  @override
  String get signInCode => 'Kod';

  @override
  String get signInCodeText =>
      'Öppna din autentiseringsapp och ange de sex siffror den visar för det här telefonsystemet.';

  @override
  String get signInCodeTitle => 'Ange koden';

  @override
  String get signInErrorUnknown => 'Något gick fel. Försök igen.';

  @override
  String get signInMustEnrol =>
      'Ditt telefonsystem kräver först en andra faktor. Ställ in den i webbkonsolen och logga sedan in här.';

  @override
  String get signInOtherAddress => 'Använd en annan adress';

  @override
  String signInProvider(String name) {
    return 'Logga in med $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Inloggningen via $name slutfördes inte.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Det här telefonsystemet kan ännu inte logga in appen via $name. Logga in med ditt lösenord eller fråga din administratör.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Logga in på $name';
  }

  @override
  String get signInUseAppCode => 'Använd koden från appen';

  @override
  String get signInUseRecovery => 'Använd en återställningskod';

  @override
  String get signOut => 'Logga ut';

  @override
  String get speaker => 'Högtalare';

  @override
  String get statusAvailable => 'Tillgänglig';

  @override
  String get statusAvailableDetail => 'Samtal ringer på alla dina enheter';

  @override
  String get statusAway => 'Borta';

  @override
  String get statusAwayDetail => 'Samtal ringer fortfarande, teamet ser att du är borta';

  @override
  String statusChange(String status) {
    return 'Din status: $status. Ändra status';
  }

  @override
  String get statusClear => 'Rensa status';

  @override
  String get statusCustomTime => 'Välj en tid';

  @override
  String get statusDnd => 'Stör ej';

  @override
  String get statusDndDetail => 'Samtal går till röstbrevlådan';

  @override
  String get statusDuration1h => '1 timme';

  @override
  String get statusDuration2h => '2 timmar';

  @override
  String get statusDuration30m => '30 minuter';

  @override
  String get statusDuration4h => '4 timmar';

  @override
  String get statusDuration8h => '8 timmar';

  @override
  String get statusNoRingDetail => 'Samtal ringer inte på dina enheter';

  @override
  String get statusRevertTo => 'Byt sedan tillbaka till';

  @override
  String get statusSave => 'Spara';

  @override
  String get statusTitle => 'Din status';

  @override
  String statusUntilShort(String time) {
    return 'till $time';
  }

  @override
  String get systemsAdd => 'Lägg till ett telefonsystem';

  @override
  String systemsDetail(String name, String number) {
    return '$name, anknytning $number';
  }

  @override
  String get systemsHeading => 'Telefonsystem';

  @override
  String get systemsSignedOut => 'Utloggad';

  @override
  String get systemsTitle => 'Telefonsystem';

  @override
  String get tabsChat => 'Chatt';

  @override
  String get tabsRecent => 'Senaste';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Röstbrevlåda';

  @override
  String get teamEmptyText => 'Dina kollegor och deras status visas här.';

  @override
  String get teamEmptyTitle => 'Inga kollegor att visa';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get themeLight => 'Ljust';

  @override
  String get username => 'Användarnamn';

  @override
  String get voicemailEmptyText => 'Meddelanden till dig och de brevlådor du får lyssna på visas här.';

  @override
  String get voicemailEmptyTitle => 'Inga meddelanden';
}
