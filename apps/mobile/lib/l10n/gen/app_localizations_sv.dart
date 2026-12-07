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
  String get commonCopied => 'Kopierade till urklipp';

  @override
  String get commonDone => 'Klar';

  @override
  String get commonNobodyMatches => 'Ingen matchar.';

  @override
  String get commonRefresh => 'Uppdatera';

  @override
  String get commonRetry => 'Försök igen';

  @override
  String get commonToday => 'I dag';

  @override
  String get commonYesterday => 'I går';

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
  String get queuesActionFailed => 'Det fungerade inte. Försök igen.';

  @override
  String get queuesEndBreak => 'Avsluta paus';

  @override
  String get queuesLogInAll => 'Logga in i alla';

  @override
  String get queuesLogOutAll => 'Logga ut från alla';

  @override
  String get queuesLoggedIn => 'Inloggad';

  @override
  String queuesLoggedInTo(String name) {
    return 'Inloggad i $name';
  }

  @override
  String get queuesMineFailed => 'Dina köer kunde inte läsas in.';

  @override
  String get queuesOnBreakSince => 'Paus sedan';

  @override
  String get queuesStateAvailable => 'Ledig';

  @override
  String get queuesStateBusy => 'I samtal';

  @override
  String get queuesStateLoggedOut => 'Utloggad';

  @override
  String get queuesStateOnBreak => 'Paus';

  @override
  String get queuesStateRinging => 'Ringer';

  @override
  String get queuesStateWrapUp => 'Efterarbete';

  @override
  String get queuesTakeBreak => 'Ta paus';

  @override
  String get queuesTitle => 'Mina köer';

  @override
  String get recentAddContact => 'Lägg till i kontakter';

  @override
  String get recentAll => 'Alla';

  @override
  String get recentCallBack => 'Ring tillbaka';

  @override
  String get recentContactsDenied => 'Tillåt kontakter i telefonens inställningar för att spara numret.';

  @override
  String get recentCopyNumber => 'Kopiera nummer';

  @override
  String get recentDetailFailed => 'Samtalets detaljer kunde inte läsas in.';

  @override
  String get recentEarpiece => 'Hörlur';

  @override
  String get recentElsewhere => 'Besvarat av någon annan';

  @override
  String get recentEmptyIncoming => 'Inga inkommande samtal.';

  @override
  String get recentEmptyMissed => 'Inga missade samtal.';

  @override
  String get recentEmptyOutgoing => 'Inga utgående samtal.';

  @override
  String get recentEmptyText => 'Samtal du ringer och tar emot på någon av dina enheter visas här.';

  @override
  String get recentEmptyTitle => 'Inga samtal än';

  @override
  String get recentFactCall => 'Samtal';

  @override
  String get recentFactDevice => 'Enhet';

  @override
  String get recentFactLength => 'Längd';

  @override
  String get recentFactLine => 'Linje';

  @override
  String get recentFactQuality => 'Kvalitet';

  @override
  String get recentFactQueue => 'Kö';

  @override
  String get recentFactWhen => 'När';

  @override
  String get recentHiddenNumber => 'Dolt nummer';

  @override
  String get recentIncoming => 'Inkommande';

  @override
  String recentKindIncoming(String number) {
    return 'Inkommande, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Inkommande på $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Missat, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Utgående, $number';
  }

  @override
  String get recentLoadFailed => 'Samtalen kunde inte läsas in.';

  @override
  String get recentLoadMore => 'Ladda fler';

  @override
  String get recentMissed => 'Missat';

  @override
  String get recentNoExtension => 'Ditt konto har ingen anknytning ännu.';

  @override
  String get recentOpenDialPad => 'Öppna knappsatsen';

  @override
  String get recentOutgoing => 'Utgående';

  @override
  String get recentPause => 'Pausa';

  @override
  String get recentPlay => 'Spela upp';

  @override
  String get recentPlayerFailed => 'Ljudet gick inte att spela.';

  @override
  String get recentPosition => 'Position';

  @override
  String get recentQualityFair => 'Okej';

  @override
  String get recentQualityGood => 'Bra';

  @override
  String get recentQualityPoor => 'Svag';

  @override
  String get recentQualityReasonJitter => 'Instabil anslutning';

  @override
  String get recentQualityReasonLatency => 'Hög fördröjning';

  @override
  String get recentQualityReasonNoAudio => 'Tappat ljud';

  @override
  String get recentQualityReasonPacketLoss => 'Paketförlust';

  @override
  String get recentRecordingForbidden => 'Du kan inte lyssna på inspelningar på den här servern.';

  @override
  String get recentRecordingProcessing => 'Inspelningen förbereds.';

  @override
  String get recentRecordingTitle => 'Inspelning';

  @override
  String get recentSavedContact => 'Sparad i kontakter';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Talare $channel';
  }

  @override
  String get recentSummaryTitle => 'Sammanfattning';

  @override
  String get recentTranscribe => 'Transkribera';

  @override
  String get recentTranscriptLoadFailed => 'Transkriptionen kunde inte läsas in.';

  @override
  String get recentTranscriptNone => 'Det finns ingen transkription.';

  @override
  String get recentTranscriptPending => 'Transkriptionen görs.';

  @override
  String get recentTranscriptSilent => 'Ingen talade i den.';

  @override
  String get recentTranscriptTitle => 'Transkription';

  @override
  String get record => 'Spela in';

  @override
  String get recoveryCode => 'Återställningskod';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsClose => 'Stäng inställningar';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLicences => 'Licenser';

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
  String get settingsSameAsPhone => 'Samma som telefonen';

  @override
  String get settingsSignInAgain => 'Logga in igen';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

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
  String get statusDnd => 'Stör ej';

  @override
  String get statusDndDetail => 'Samtal går till röstbrevlådan';

  @override
  String get statusTitle => 'Din status';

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
  String tabsRecentCount(String count) {
    return 'Senaste ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Senaste, $count missade';
  }

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Röstbrevlåda';

  @override
  String get teamAllDepartments => 'Alla avdelningar';

  @override
  String get teamChatAction => 'Chatt';

  @override
  String get teamDepartment => 'Avdelning';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, anknytning $number';
  }

  @override
  String get teamEmptyText => 'Dina kollegor och deras status visas här.';

  @override
  String get teamEmptyTitle => 'Inga kollegor att visa';

  @override
  String get teamEveryone => 'Alla';

  @override
  String teamExtensionLine(String number) {
    return 'Anknytning $number';
  }

  @override
  String get teamFavourite => 'Favorit';

  @override
  String get teamFavouriteFailed => 'Det gick inte att spara favoriten. Försök igen.';

  @override
  String get teamFavourites => 'Favoriter';

  @override
  String get teamFavouritesOnly => 'Visa bara favoriter';

  @override
  String get teamLoadFailed => 'Kollegorna kunde inte läsas in.';

  @override
  String get teamNobodyMatches => 'Ingen i teamet matchar.';

  @override
  String get teamNumbers => 'Nummer';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'I samtal';

  @override
  String get teamPresenceOnHold => 'Parkerat';

  @override
  String get teamPresenceRinging => 'Ringer';

  @override
  String get teamQueueBreak => 'På rast';

  @override
  String get teamQueueNoneWaiting => 'Ingen väntar';

  @override
  String teamQueueWaiting(String count) {
    return '$count väntar';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active av $total aktiva';
  }

  @override
  String get teamSearch => 'Sök i teamet';

  @override
  String get teamStatusCustom1 => 'Lunch';

  @override
  String get teamStatusCustom2 => 'Tjänsteresa';

  @override
  String get teamStatusNote => 'Status';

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
