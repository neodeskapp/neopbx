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
  String get callWeakDelay => 'Svak tilkobling: stemmen din kommer fram sent';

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
  String get commonCopied => 'Kopiert til utklippstavlen';

  @override
  String get commonDone => 'Ferdig';

  @override
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get commonRefresh => 'Oppdater';

  @override
  String get commonRetry => 'Prøv igjen';

  @override
  String get commonToday => 'I dag';

  @override
  String get commonYesterday => 'I går';

  @override
  String get contactKindFax => 'Faks';

  @override
  String get contactKindHome => 'Privat';

  @override
  String get contactKindMobile => 'Mobil';

  @override
  String get contactKindOther => 'Annet';

  @override
  String get contactKindWork => 'Arbeid';

  @override
  String get decline => 'Avvis';

  @override
  String get deleteLabel => 'Slett';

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
  String get dialPad => 'Talltastatur';

  @override
  String get dialPlaceholder => 'Skriv et navn eller nummer';

  @override
  String get dialPlus => 'Legg til et plusstegn';

  @override
  String get dialStar => 'Stjerne';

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
  String get queuesActionFailed => 'Det fungerte ikke. Prøv igjen.';

  @override
  String get queuesEndBreak => 'Avslutt pause';

  @override
  String get queuesLogInAll => 'Logg inn i alle';

  @override
  String get queuesLogOutAll => 'Logg ut av alle';

  @override
  String get queuesLoggedIn => 'Logget inn';

  @override
  String queuesLoggedInTo(String name) {
    return 'Logget inn i $name';
  }

  @override
  String get queuesMineFailed => 'Køene dine kunne ikke lastes inn.';

  @override
  String get queuesOnBreakSince => 'Pause siden';

  @override
  String get queuesStateAvailable => 'Ledig';

  @override
  String get queuesStateBusy => 'I samtale';

  @override
  String get queuesStateLoggedOut => 'Logget ut';

  @override
  String get queuesStateOnBreak => 'Pause';

  @override
  String get queuesStateRinging => 'Ringer';

  @override
  String get queuesStateWrapUp => 'Etterarbeid';

  @override
  String get queuesTakeBreak => 'Ta pause';

  @override
  String get queuesTitle => 'Mine køer';

  @override
  String get readOnlyPage => 'Du kan se denne siden, men ikke endre den.';

  @override
  String get recentAddContact => 'Legg til i kontakter';

  @override
  String get recentAll => 'Alle';

  @override
  String get recentCallBack => 'Ring tilbake';

  @override
  String get recentContactsDenied => 'Tillat kontakter i telefonens innstillinger for å lagre dette nummeret.';

  @override
  String get recentCopyNumber => 'Kopier nummer';

  @override
  String get recentDetailFailed => 'Detaljene for samtalen kunne ikke lastes.';

  @override
  String get recentEarpiece => 'Ørestykke';

  @override
  String get recentElsewhere => 'Besvart av en annen';

  @override
  String get recentEmptyIncoming => 'Ingen innkommende samtaler.';

  @override
  String get recentEmptyMissed => 'Ingen tapte samtaler.';

  @override
  String get recentEmptyOutgoing => 'Ingen utgående samtaler.';

  @override
  String get recentEmptyText => 'Anrop du ringer og tar imot på enhetene dine, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen anrop ennå';

  @override
  String get recentFactCall => 'Samtale';

  @override
  String get recentFactDevice => 'Enhet';

  @override
  String get recentFactLength => 'Lengde';

  @override
  String get recentFactLine => 'Linje';

  @override
  String get recentFactQuality => 'Kvalitet';

  @override
  String get recentFactQueue => 'Kø';

  @override
  String get recentFactWhen => 'Når';

  @override
  String get recentHiddenNumber => 'Skjult nummer';

  @override
  String get recentIncoming => 'Innkommende';

  @override
  String recentKindIncoming(String number) {
    return 'Innkommende, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Innkommende på $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Tapt, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Utgående, $number';
  }

  @override
  String get recentLoadFailed => 'Samtalene kunne ikke lastes inn.';

  @override
  String get recentLoadMore => 'Last flere';

  @override
  String get recentMissed => 'Tapt';

  @override
  String get recentNoExtension => 'Kontoen din har ikke noe internnummer ennå.';

  @override
  String get recentOpenDialPad => 'Åpne tastaturet';

  @override
  String get recentOutgoing => 'Utgående';

  @override
  String get recentPause => 'Pause';

  @override
  String get recentPlay => 'Spill av';

  @override
  String get recentPlayerFailed => 'Lyden kunne ikke spilles av.';

  @override
  String get recentPosition => 'Posisjon';

  @override
  String get recentRecordingForbidden => 'Du kan ikke høre på opptak på denne serveren.';

  @override
  String get recentRecordingProcessing => 'Opptaket klargjøres.';

  @override
  String get recentRecordingTitle => 'Opptak';

  @override
  String get recentSavedContact => 'Lagret i kontakter';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Taler $channel';
  }

  @override
  String get recentSummaryTitle => 'Sammendrag';

  @override
  String get recentTranscribe => 'Transkriber';

  @override
  String get recentTranscriptLoadFailed => 'Transkripsjonen kunne ikke lastes inn.';

  @override
  String get recentTranscriptNone => 'Det finnes ingen transkripsjon.';

  @override
  String get recentTranscriptPending => 'Transkripsjonen lages.';

  @override
  String get recentTranscriptSilent => 'Ingen snakket i den.';

  @override
  String get recentTranscriptTitle => 'Transkripsjon';

  @override
  String get record => 'Ta opp';

  @override
  String get recoveryCode => 'Gjenopprettingskode';

  @override
  String get refresh => 'Oppdater';

  @override
  String get retry => 'Prøv igjen';

  @override
  String get save => 'Lagre';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsClose => 'Lukk innstillinger';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLicences => 'Lisenser';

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
  String get settingsSameAsPhone => 'Samme som telefonen';

  @override
  String get settingsSignInAgain => 'Logg inn igjen';

  @override
  String get settingsTitle => 'Innstillinger';

  @override
  String settingsVersion(String version) {
    return 'Versjon $version';
  }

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
  String get speechMakeTranscript => 'Transkriber';

  @override
  String get speechMakeTranscriptAgain => 'Transkriber på nytt';

  @override
  String get speechSummaryPending => 'Sammendraget skrives.';

  @override
  String get speechSummaryTitle => 'Sammendrag';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Ingen transkripsjon: $reason';
  }

  @override
  String get speechTranscriptPending => 'Transkripsjonen lages.';

  @override
  String get speechTranscriptSilent => 'Ingen snakket i den.';

  @override
  String get speechTranscriptTitle => 'Transkripsjon';

  @override
  String get statusActive => 'Aktiv';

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
  String get statusDnd => 'Ikke forstyrr';

  @override
  String get statusDndDetail => 'Anrop går til talepost';

  @override
  String get statusTitle => 'Din status';

  @override
  String get stop => 'Stopp';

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
  String tabsRecentCount(String count) {
    return 'Nylige ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Nylige, $count tapte';
  }

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Talepost';

  @override
  String get teamAllDepartments => 'Alle avdelinger';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Avdeling';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, internnummer $number';
  }

  @override
  String get teamEmptyText => 'Kollegene dine og statusen deres vises her.';

  @override
  String get teamEmptyTitle => 'Ingen kolleger å vise';

  @override
  String get teamEveryone => 'Alle';

  @override
  String teamExtensionLine(String number) {
    return 'Internnummer $number';
  }

  @override
  String get teamFavourite => 'Favoritt';

  @override
  String get teamFavouriteFailed => 'Kunne ikke lagre favoritten. Prøv igjen.';

  @override
  String get teamFavourites => 'Favoritter';

  @override
  String get teamFavouritesOnly => 'Vis bare favoritter';

  @override
  String get teamLoadFailed => 'Kollegene kunne ikke lastes inn.';

  @override
  String get teamNobodyMatches => 'Ingen i teamet samsvarer.';

  @override
  String get teamNumbers => 'Numre';

  @override
  String get teamPresenceOffline => 'Frakoblet';

  @override
  String get teamPresenceOnCall => 'I samtale';

  @override
  String get teamPresenceOnHold => 'På vent';

  @override
  String get teamPresenceRinging => 'Ringer';

  @override
  String get teamQueueBreak => 'På pause';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, ingen venter';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count venter';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active av $total aktive';
  }

  @override
  String get teamSearch => 'Søk i teamet';

  @override
  String get teamStatusCustom1 => 'Lunsj';

  @override
  String get teamStatusCustom2 => 'Forretningsreise';

  @override
  String get teamStatusNote => 'Status';

  @override
  String get themeDark => 'Mørk';

  @override
  String get themeLight => 'Lys';

  @override
  String get today => 'I dag';

  @override
  String get undo => 'Angre';

  @override
  String get username => 'Brukernavn';

  @override
  String get voicemailAccessDenied => 'Du har ikke tilgang til å se eller endre denne talepostkassen.';

  @override
  String get voicemailActionFailed => 'Det gikk ikke. Prøv igjen.';

  @override
  String get voicemailActiveGreeting => 'Aktiv hilsen';

  @override
  String get voicemailAudioFailed => 'Opptaket kunne ikke spilles av. Prøv igjen.';

  @override
  String get voicemailAudioOutput => 'Lydutgang';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Lydutgang: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Av: innringere kan ikke legge igjen meldinger';

  @override
  String get voicemailBoxPicker => 'Talepostkasse';

  @override
  String get voicemailCallBack => 'Ring tilbake';

  @override
  String get voicemailChatUnavailable => 'Kunne ikke åpne chat med denne kollegaen.';

  @override
  String get voicemailColCaller => 'Innringer';

  @override
  String get voicemailColLength => 'Lengde';

  @override
  String get voicemailColReceived => 'Mottatt';

  @override
  String get voicemailDelete => 'Slett meldingen';

  @override
  String get voicemailDeletedDone => 'Meldingen ble slettet.';

  @override
  String get voicemailDeliveryAttach => 'En e-post med opptaket';

  @override
  String get voicemailDeliveryAttachDelete => 'En e-post med opptaket, og slett det etterpå';

  @override
  String get voicemailDeliveryNone => 'Ingen e-post';

  @override
  String get voicemailDeliveryNotify => 'En e-post med en lenke';

  @override
  String get voicemailEarpiece => 'Ørehøyttaler';

  @override
  String get voicemailEmptyFiltered => 'Ingen melding passer til filteret.';

  @override
  String get voicemailEmptyText => 'Meldinger til deg og postkassene du kan lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen meldinger';

  @override
  String get voicemailFilterAll => 'Alle';

  @override
  String get voicemailFilterHeard => 'Avlyttet';

  @override
  String get voicemailFilterNew => 'Nye';

  @override
  String get voicemailForward => 'Videresend';

  @override
  String get voicemailForwardHint => 'Talepostkassen får en kopi; denne beholder meldingen.';

  @override
  String get voicemailForwardPick => 'Velg en talepostkasse';

  @override
  String get voicemailForwardTitle => 'Videresend meldingen';

  @override
  String voicemailForwardedDone(String box) {
    return 'En kopi ble sendt til $box.';
  }

  @override
  String get voicemailGreetingBusy => 'I en samtale';

  @override
  String get voicemailGreetingBusyHint => 'Spilles mens du er i en annen samtale.';

  @override
  String get voicemailGreetingByPhone => 'Spilt inn på telefonen';

  @override
  String get voicemailGreetingDefault => 'Standardmelding';

  @override
  String get voicemailGreetingDelete => 'Slett hilsenen';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Slette hilsenen $greeting? Standardmeldingen spilles igjen.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Slette denne hilsenen?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Hilsenen $greeting ble slettet.';
  }

  @override
  String get voicemailGreetingName => 'Navnet ditt';

  @override
  String get voicemailGreetingNameHint => 'Sies i standardmeldingen i stedet for nummeret.';

  @override
  String get voicemailGreetingTemporary => 'Midlertidig';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Spilles i stedet for de andre så lenge den er slått på, for eksempel i ferien.';

  @override
  String get voicemailGreetingUnavailable => 'Ikke tilgjengelig';

  @override
  String get voicemailGreetingUnavailableHint => 'Spilles når ingen svarer eller ingen telefon er pålogget.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Hilsenen $greeting ble lagret.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Lastet opp';

  @override
  String get voicemailGreetingsFailed => 'Hilsenene kunne ikke lastes inn.';

  @override
  String get voicemailGreetingsIntro =>
      'Innringere hører en hilsen før tonen. Uten din egen spilles standardmeldingen.';

  @override
  String get voicemailGroupAdmin => 'Talepostkasse';

  @override
  String get voicemailGroupMenu => 'Innringingsmeny';

  @override
  String get voicemailGroupMenuDesc =>
      'Slå *97 på en telefon, eller ring inn utenfra og tast talepostkassen og PIN-koden.';

  @override
  String get voicemailGroupTemporary => 'Midlertidig hilsen';

  @override
  String get voicemailHeadphones => 'Hodetelefoner';

  @override
  String get voicemailLanguageDe => 'Tysk';

  @override
  String get voicemailLanguageDefault => 'Som avdelingen';

  @override
  String get voicemailLanguageEn => 'Engelsk';

  @override
  String get voicemailListFailed => 'Meldingene kunne ikke lastes inn.';

  @override
  String get voicemailListen => 'Lytt';

  @override
  String get voicemailLoadFailed => 'Talepostkassene dine kunne ikke lastes inn.';

  @override
  String get voicemailLoadMore => 'Vis flere';

  @override
  String get voicemailLockedUntil => 'Sperret etter feil PIN-koder til';

  @override
  String get voicemailMailAddressInvalid => 'Skriv inn en gyldig e-postadresse, eller la feltet stå tomt.';

  @override
  String get voicemailMarkHeard => 'Merk som avlyttet';

  @override
  String get voicemailMarkNew => 'Merk som ny';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX trenger mikrofonen for å spille inn en hilsen. Slå på Mikrofon for NeoPBX i telefoninnstillingene og prøv igjen.';

  @override
  String voicemailNewCount(String count) {
    return '$count nye';
  }

  @override
  String get voicemailNoBox => 'Kontoen din har ikke noe internnummer og derfor ingen talepostkasse.';

  @override
  String get voicemailNoForwardTargets => 'Ingen annen talepostkasse er tilgjengelig å videresende til.';

  @override
  String get voicemailPause => 'Pause';

  @override
  String get voicemailPinAgain => 'Den samme PIN-koden igjen';

  @override
  String get voicemailPinChange => 'Endre PIN-kode…';

  @override
  String get voicemailPinChoose => 'Velg en PIN-kode…';

  @override
  String get voicemailPinInvalid => 'Skriv inn 4 til 12 sifre.';

  @override
  String get voicemailPinMismatch => 'De to PIN-kodene er ikke like.';

  @override
  String get voicemailPinNew => 'Ny PIN-kode';

  @override
  String get voicemailPinRules => 'Bare sifre, minst fire. Gjentatte sifre, rekker som 1234 og internnummeret avvises.';

  @override
  String get voicemailPinSave => 'Lagre PIN-kode';

  @override
  String get voicemailPinSaved => 'PIN-koden ble lagret.';

  @override
  String get voicemailPinSetHelp => 'Talepostkassen har en PIN-kode.';

  @override
  String get voicemailPinUnsetHelp => 'Uten PIN-kode åpner talepostkassen bare fra sine egne telefoner.';

  @override
  String get voicemailPlay => 'Spill av';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Avspillingshastighet: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Spill inn på nytt';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Spill inn $greeting';
  }

  @override
  String get voicemailRecording => 'Tar opp';

  @override
  String get voicemailScrubPosition => 'Posisjon i meldingen';

  @override
  String get voicemailSelectMessage => 'Velg en melding for å lytte og lese utskriften.';

  @override
  String get voicemailSetDelivery => 'E-post om nye meldinger';

  @override
  String get voicemailSetDeliveryHelp => 'Går til adressen nedenfor, ellers til kontoens adresse.';

  @override
  String get voicemailSetEnabled => 'Innringere kan legge igjen meldinger';

  @override
  String get voicemailSetEnabledHelp => 'Av: ingen når talepostkassen, og meldingslampen forblir slukket.';

  @override
  String get voicemailSetLanguage => 'Språk for meldingene';

  @override
  String get voicemailSetLanguageHelp => 'Det innringere og innringingsmenyen hører.';

  @override
  String get voicemailSetLocked => 'Sperring';

  @override
  String get voicemailSetMailAddress => 'E-postadresse';

  @override
  String get voicemailSetMailAddressHelp => 'Tom: adressen til kontoen din.';

  @override
  String get voicemailSetPin => 'PIN-kode';

  @override
  String get voicemailSetPlayCallerId => 'Si hvem som ringte før en melding';

  @override
  String get voicemailSetPlayReceivedAt => 'Si når en melding kom';

  @override
  String get voicemailSetSkipPin => 'Ingen PIN-kode fra mine egne telefoner';

  @override
  String get voicemailSetSkipPinHelp => '*97 på en av enhetene dine åpner talepostkassen med en gang.';

  @override
  String get voicemailSetTakeUnanswered => 'Ta anrop ingen svarer på';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Når ingen viderekoblingsregel tar et anrop som ikke besvares, er opptatt eller ikke finner noen telefon, havner det her.';

  @override
  String get voicemailSetTemporary => 'Spill av den midlertidige hilsenen';

  @override
  String get voicemailSetTemporaryHelp => 'Innringere hører den i stedet for de andre hilsenene.';

  @override
  String get voicemailSetTemporaryMissing => 'Spill inn eller last opp en midlertidig hilsen først.';

  @override
  String get voicemailSettingsSaved => 'Innstillinger for talepostkassen er lagret.';

  @override
  String get voicemailStateHeard => 'Avlyttet';

  @override
  String get voicemailStateNew => 'Ny';

  @override
  String get voicemailTabGreetings => 'Hilsener';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Talepost, $count nye';
  }

  @override
  String get voicemailTabSettings => 'Innstillinger';

  @override
  String get voicemailUnknownCaller => 'Ukjent innringer';

  @override
  String get voicemailUnlock => 'Avslutt sperringen';

  @override
  String get voicemailUnlocked => 'Sperringen ble avsluttet.';

  @override
  String get yesterday => 'I går';
}
