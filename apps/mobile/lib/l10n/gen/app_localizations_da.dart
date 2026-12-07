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
  String get commonCopied => 'Kopieret til udklipsholder';

  @override
  String get commonDone => 'Færdig';

  @override
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get commonRefresh => 'Opdater';

  @override
  String get commonRetry => 'Prøv igen';

  @override
  String get commonToday => 'I dag';

  @override
  String get commonYesterday => 'I går';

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
  String get queuesActionFailed => 'Det lykkedes ikke. Prøv igen.';

  @override
  String get queuesEndBreak => 'Afslut pause';

  @override
  String get queuesLogInAll => 'Log ind i alle';

  @override
  String get queuesLogOutAll => 'Log ud af alle';

  @override
  String get queuesLoggedIn => 'Logget ind';

  @override
  String queuesLoggedInTo(String name) {
    return 'Logget ind i $name';
  }

  @override
  String get queuesMineFailed => 'Dine køer kunne ikke indlæses.';

  @override
  String get queuesOnBreakSince => 'På pause siden';

  @override
  String get queuesStateAvailable => 'Ledig';

  @override
  String get queuesStateBusy => 'I samtale';

  @override
  String get queuesStateLoggedOut => 'Logget ud';

  @override
  String get queuesStateOnBreak => 'På pause';

  @override
  String get queuesStateRinging => 'Ringer';

  @override
  String get queuesStateWrapUp => 'Efterbehandling';

  @override
  String get queuesTakeBreak => 'Hold pause';

  @override
  String get queuesTitle => 'Mine køer';

  @override
  String get recentAddContact => 'Tilføj til kontakter';

  @override
  String get recentAll => 'Alle';

  @override
  String get recentCallBack => 'Ring tilbage';

  @override
  String get recentContactsDenied => 'Tillad kontakter i telefonens indstillinger for at gemme dette nummer.';

  @override
  String get recentCopyNumber => 'Kopiér nummer';

  @override
  String get recentDetailFailed => 'Opkaldets detaljer kunne ikke hentes.';

  @override
  String get recentEarpiece => 'Ørestykke';

  @override
  String get recentElsewhere => 'Besvaret af en anden';

  @override
  String get recentEmptyIncoming => 'Ingen indgående opkald.';

  @override
  String get recentEmptyMissed => 'Ingen ubesvarede opkald.';

  @override
  String get recentEmptyOutgoing => 'Ingen udgående opkald.';

  @override
  String get recentEmptyText => 'Opkald, du foretager og tager på dine enheder, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen opkald endnu';

  @override
  String get recentFactCall => 'Opkald';

  @override
  String get recentFactDevice => 'Enhed';

  @override
  String get recentFactLength => 'Længde';

  @override
  String get recentFactLine => 'Linje';

  @override
  String get recentFactQuality => 'Kvalitet';

  @override
  String get recentFactQueue => 'Kø';

  @override
  String get recentFactWhen => 'Hvornår';

  @override
  String get recentHiddenNumber => 'Skjult nummer';

  @override
  String get recentIncoming => 'Indgående';

  @override
  String recentKindIncoming(String number) {
    return 'Indgående, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Indgående på $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Ubesvaret, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Udgående, $number';
  }

  @override
  String get recentLoadFailed => 'Opkaldene kunne ikke indlæses.';

  @override
  String get recentLoadMore => 'Indlæs flere';

  @override
  String get recentMissed => 'Ubesvaret';

  @override
  String get recentNoExtension => 'Din konto har ikke noget lokalnummer endnu.';

  @override
  String get recentOpenDialPad => 'Åbn tastaturet';

  @override
  String get recentOutgoing => 'Udgående';

  @override
  String get recentPause => 'Pause';

  @override
  String get recentPlay => 'Afspil';

  @override
  String get recentPlayerFailed => 'Lyden kunne ikke afspilles.';

  @override
  String get recentPosition => 'Position';

  @override
  String get recentQualityFair => 'Rimelig';

  @override
  String get recentQualityGood => 'God';

  @override
  String get recentQualityPoor => 'Svag';

  @override
  String get recentQualityReasonJitter => 'Ustabil forbindelse';

  @override
  String get recentQualityReasonLatency => 'Høj forsinkelse';

  @override
  String get recentQualityReasonNoAudio => 'Mistet lyd';

  @override
  String get recentQualityReasonPacketLoss => 'Pakketab';

  @override
  String get recentRecordingForbidden => 'Du kan ikke lytte til optagelser på denne server.';

  @override
  String get recentRecordingProcessing => 'Optagelsen gøres klar.';

  @override
  String get recentRecordingTitle => 'Optagelse';

  @override
  String get recentSavedContact => 'Gemt i kontakter';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Taler $channel';
  }

  @override
  String get recentSummaryTitle => 'Resumé';

  @override
  String get recentTranscribe => 'Transskriber';

  @override
  String get recentTranscriptLoadFailed => 'Transskriptionen kunne ikke indlæses.';

  @override
  String get recentTranscriptNone => 'Der er ingen transskription.';

  @override
  String get recentTranscriptPending => 'Transskriptionen laves.';

  @override
  String get recentTranscriptSilent => 'Ingen talte i den.';

  @override
  String get recentTranscriptTitle => 'Transskription';

  @override
  String get record => 'Optag';

  @override
  String get recoveryCode => 'Gendannelseskode';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAppearance => 'Udseende';

  @override
  String get settingsClose => 'Luk indstillinger';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get settingsLicences => 'Licenser';

  @override
  String get settingsRemove => 'Fjern fra denne telefon';

  @override
  String get settingsRemoveText => 'Appen logger ud og glemmer dette telefonsystem. Du kan tilføje det igen senere.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Fjern $name?';
  }

  @override
  String get settingsSameAsPhone => 'Som telefonen';

  @override
  String get settingsSignInAgain => 'Log ind igen';

  @override
  String get settingsTitle => 'Indstillinger';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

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
  String get statusDnd => 'Forstyr ikke';

  @override
  String get statusDndDetail => 'Opkald går til telefonsvareren';

  @override
  String get statusTitle => 'Din status';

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
  String tabsRecentCount(String count) {
    return 'Seneste ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Seneste, $count ubesvarede';
  }

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Telefonsvarer';

  @override
  String get teamAllDepartments => 'Alle afdelinger';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Afdeling';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, lokalnummer $number';
  }

  @override
  String get teamEmptyText => 'Dine kolleger og deres status vises her.';

  @override
  String get teamEmptyTitle => 'Ingen kolleger at vise';

  @override
  String get teamEveryone => 'Alle';

  @override
  String teamExtensionLine(String number) {
    return 'Lokalnummer $number';
  }

  @override
  String get teamFavourite => 'Favorit';

  @override
  String get teamFavouriteFailed => 'Kunne ikke gemme favoritten. Prøv igen.';

  @override
  String get teamFavourites => 'Favoritter';

  @override
  String get teamFavouritesOnly => 'Vis kun favoritter';

  @override
  String get teamLoadFailed => 'Kollegerne kunne ikke indlæses.';

  @override
  String get teamNobodyMatches => 'Ingen på holdet matcher.';

  @override
  String get teamNumbers => 'Numre';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'I et opkald';

  @override
  String get teamPresenceOnHold => 'Parkeret';

  @override
  String get teamPresenceRinging => 'Ringer';

  @override
  String get teamQueueBreak => 'På pause';

  @override
  String get teamQueueNoneWaiting => 'Ingen venter';

  @override
  String teamQueueWaiting(String count) {
    return '$count venter';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active af $total aktive';
  }

  @override
  String get teamSearch => 'Søg i holdet';

  @override
  String get teamStatusCustom1 => 'Frokost';

  @override
  String get teamStatusCustom2 => 'Forretningsrejse';

  @override
  String get teamStatusNote => 'Status';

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
