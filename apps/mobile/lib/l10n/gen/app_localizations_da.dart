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
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get decline => 'Afvis';

  @override
  String get deleteLabel => 'Slet';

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
  String get readOnlyPage => 'Du kan se denne side, men ikke ændre den.';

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
  String get refresh => 'Opdater';

  @override
  String get retry => 'Prøv igen';

  @override
  String get save => 'Gem';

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
  String get speechMakeTranscript => 'Transskriber';

  @override
  String get speechMakeTranscriptAgain => 'Transskriber igen';

  @override
  String get speechSummaryPending => 'Resuméet skrives.';

  @override
  String get speechSummaryTitle => 'Resumé';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Ingen transskription: $reason';
  }

  @override
  String get speechTranscriptPending => 'Transskriptionen laves.';

  @override
  String get speechTranscriptSilent => 'Ingen talte i den.';

  @override
  String get speechTranscriptTitle => 'Transskription';

  @override
  String get statusActive => 'Aktiv';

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
  String get stop => 'Stop';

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
  String get today => 'I dag';

  @override
  String get undo => 'Fortryd';

  @override
  String get username => 'Brugernavn';

  @override
  String get voicemailAccessDenied => 'Du har ikke tilladelse til at se eller ændre denne telefonsvarer.';

  @override
  String get voicemailActionFailed => 'Det lykkedes ikke. Prøv igen.';

  @override
  String get voicemailActiveGreeting => 'Aktiv hilsen';

  @override
  String get voicemailAudioFailed => 'Optagelsen kunne ikke afspilles. Prøv igen.';

  @override
  String get voicemailAudioOutput => 'Lydudgang';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Lydudgang: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Fra: opkaldere kan ikke lægge beskeder';

  @override
  String get voicemailBoxPicker => 'Telefonsvarer';

  @override
  String get voicemailCallBack => 'Ring tilbage';

  @override
  String get voicemailChatUnavailable => 'Kunne ikke åbne chat med denne kollega.';

  @override
  String get voicemailColCaller => 'Opkalder';

  @override
  String get voicemailColLength => 'Længde';

  @override
  String get voicemailColReceived => 'Modtaget';

  @override
  String get voicemailDelete => 'Slet besked';

  @override
  String get voicemailDeletedDone => 'Beskeden blev slettet.';

  @override
  String get voicemailDeliveryAttach => 'En mail med optagelsen';

  @override
  String get voicemailDeliveryAttachDelete => 'En mail med optagelsen, og slet den bagefter';

  @override
  String get voicemailDeliveryNone => 'Ingen mail';

  @override
  String get voicemailDeliveryNotify => 'En mail med et link';

  @override
  String get voicemailEarpiece => 'Ørestykke';

  @override
  String get voicemailEmptyFiltered => 'Ingen besked passer til filteret.';

  @override
  String get voicemailEmptyText => 'Beskeder til dig og de postkasser, du må lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen beskeder';

  @override
  String get voicemailFilterAll => 'Alle';

  @override
  String get voicemailFilterHeard => 'Aflyttet';

  @override
  String get voicemailFilterNew => 'Nye';

  @override
  String get voicemailForward => 'Videresend';

  @override
  String get voicemailForwardHint => 'Telefonsvareren får en kopi; denne beholder beskeden.';

  @override
  String get voicemailForwardPick => 'Vælg en telefonsvarer';

  @override
  String get voicemailForwardTitle => 'Videresend beskeden';

  @override
  String voicemailForwardedDone(String box) {
    return 'En kopi blev sendt til $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Optaget';

  @override
  String get voicemailGreetingBusyHint => 'Afspilles, mens du taler i et andet opkald.';

  @override
  String get voicemailGreetingByPhone => 'Indtalt på telefonen';

  @override
  String get voicemailGreetingDefault => 'Standardbesked';

  @override
  String get voicemailGreetingDelete => 'Slet hilsen';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Slet hilsenen $greeting? Standardbeskeden afspilles igen.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Slet denne hilsen?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Hilsenen $greeting blev slettet.';
  }

  @override
  String get voicemailGreetingName => 'Dit navn';

  @override
  String get voicemailGreetingNameHint => 'Siges i standardbeskeden i stedet for nummeret.';

  @override
  String get voicemailGreetingTemporary => 'Midlertidig';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Afspilles i stedet for de andre, så længe den er slået til, fx i ferien.';

  @override
  String get voicemailGreetingUnavailable => 'Ikke tilgængelig';

  @override
  String get voicemailGreetingUnavailableHint => 'Afspilles, når ingen svarer, eller ingen telefon er online.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Hilsenen $greeting blev gemt.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Uploadet';

  @override
  String get voicemailGreetingsFailed => 'Hilsnerne kunne ikke indlæses.';

  @override
  String get voicemailGreetingsIntro =>
      'Opkaldere hører en hilsen før tonen. Uden din egen afspilles standardbeskeden.';

  @override
  String get voicemailGroupAdmin => 'Telefonsvarer';

  @override
  String get voicemailGroupMenu => 'Opkaldsmenu';

  @override
  String get voicemailGroupMenuDesc =>
      'Tast *97 på en telefon, eller ring ind udefra og indtast telefonsvareren og dens PIN-kode.';

  @override
  String get voicemailGroupTemporary => 'Midlertidig hilsen';

  @override
  String get voicemailHeadphones => 'Hovedtelefoner';

  @override
  String get voicemailLanguageDe => 'Tysk';

  @override
  String get voicemailLanguageDefault => 'Som afdelingen';

  @override
  String get voicemailLanguageEn => 'Engelsk';

  @override
  String get voicemailListFailed => 'Beskederne kunne ikke indlæses.';

  @override
  String get voicemailListen => 'Lyt';

  @override
  String get voicemailLoadFailed => 'Dine telefonsvarere kunne ikke indlæses.';

  @override
  String get voicemailLoadMore => 'Vis flere';

  @override
  String get voicemailLockedUntil => 'Spærret efter forkerte PIN-koder indtil';

  @override
  String get voicemailMailAddressInvalid => 'Indtast en gyldig mailadresse, eller lad feltet være tomt.';

  @override
  String get voicemailMarkHeard => 'Markér som aflyttet';

  @override
  String get voicemailMarkNew => 'Markér som ny';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX skal bruge mikrofonen til at optage en hilsen. Slå Mikrofon til for NeoPBX i telefonens indstillinger, og prøv igen.';

  @override
  String voicemailNewCount(String count) {
    return '$count nye';
  }

  @override
  String get voicemailNoBox => 'Din konto har intet lokalnummer og derfor ingen telefonsvarer.';

  @override
  String get voicemailNoForwardTargets => 'Ingen anden telefonsvarer er tilgængelig at videresende til.';

  @override
  String get voicemailPause => 'Pause';

  @override
  String get voicemailPinAgain => 'Den samme PIN-kode igen';

  @override
  String get voicemailPinChange => 'Skift PIN-kode…';

  @override
  String get voicemailPinChoose => 'Vælg en PIN-kode…';

  @override
  String get voicemailPinInvalid => 'Indtast 4 til 12 cifre.';

  @override
  String get voicemailPinMismatch => 'De to PIN-koder er ikke ens.';

  @override
  String get voicemailPinNew => 'Ny PIN-kode';

  @override
  String get voicemailPinRules =>
      'Kun cifre, mindst fire. Gentagne cifre, rækker som 1234 og lokalnummerets nummer afvises.';

  @override
  String get voicemailPinSave => 'Gem PIN-kode';

  @override
  String get voicemailPinSaved => 'PIN-koden blev gemt.';

  @override
  String get voicemailPinSetHelp => 'Telefonsvareren har en PIN-kode.';

  @override
  String get voicemailPinUnsetHelp => 'Uden PIN-kode åbner telefonsvareren kun fra sine egne telefoner.';

  @override
  String get voicemailPlay => 'Afspil';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Afspilningshastighed: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Optag igen';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Optag $greeting';
  }

  @override
  String get voicemailRecording => 'Optager';

  @override
  String get voicemailScrubPosition => 'Position i beskeden';

  @override
  String get voicemailSelectMessage => 'Vælg en besked for at lytte og læse udskriften.';

  @override
  String get voicemailSetDelivery => 'Mail om nye beskeder';

  @override
  String get voicemailSetDeliveryHelp => 'Går til adressen nedenfor, ellers til kontoens adresse.';

  @override
  String get voicemailSetEnabled => 'Opkaldere kan lægge beskeder';

  @override
  String get voicemailSetEnabledHelp => 'Fra: ingen når telefonsvareren, og beskedlampen forbliver slukket.';

  @override
  String get voicemailSetLanguage => 'Sprog for beskederne';

  @override
  String get voicemailSetLanguageHelp => 'Hvad opkaldere og opkaldsmenuen hører.';

  @override
  String get voicemailSetLocked => 'Spærring';

  @override
  String get voicemailSetMailAddress => 'Mailadresse';

  @override
  String get voicemailSetMailAddressHelp => 'Tom: din kontos adresse.';

  @override
  String get voicemailSetPin => 'PIN-kode';

  @override
  String get voicemailSetPlayCallerId => 'Sig, hvem der ringede, før en besked';

  @override
  String get voicemailSetPlayReceivedAt => 'Sig, hvornår en besked kom';

  @override
  String get voicemailSetSkipPin => 'Ingen PIN-kode fra mine egne telefoner';

  @override
  String get voicemailSetSkipPinHelp => '*97 på en af dine enheder åbner telefonsvareren med det samme.';

  @override
  String get voicemailSetTakeUnanswered => 'Tag opkald, som ingen besvarer';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Når ingen viderestillingsregel tager et opkald, der ikke besvares, er optaget eller ikke finder en telefon, ender det her.';

  @override
  String get voicemailSetTemporary => 'Afspil den midlertidige hilsen';

  @override
  String get voicemailSetTemporaryHelp => 'Opkaldere hører den i stedet for de andre hilsner.';

  @override
  String get voicemailSetTemporaryMissing => 'Indtal eller upload først en midlertidig hilsen.';

  @override
  String get voicemailSettingsSaved => 'Indstillinger for telefonsvareren er gemt.';

  @override
  String get voicemailStateHeard => 'Aflyttet';

  @override
  String get voicemailStateNew => 'Ny';

  @override
  String get voicemailTabGreetings => 'Hilsner';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Telefonsvarer, $count nye';
  }

  @override
  String get voicemailTabSettings => 'Indstillinger';

  @override
  String get voicemailUnknownCaller => 'Ukendt opkalder';

  @override
  String get voicemailUnlock => 'Afslut spærring';

  @override
  String get voicemailUnlocked => 'Spærringen blev afsluttet.';

  @override
  String get yesterday => 'I går';
}
