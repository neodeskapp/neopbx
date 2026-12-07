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
  String get recentQualityFair => 'Middels';

  @override
  String get recentQualityGood => 'God';

  @override
  String get recentQualityPoor => 'Svak';

  @override
  String get recentQualityReasonJitter => 'Ustabil tilkobling';

  @override
  String get recentQualityReasonLatency => 'Høy forsinkelse';

  @override
  String get recentQualityReasonNoAudio => 'Mistet lyd';

  @override
  String get recentQualityReasonPacketLoss => 'Pakketap';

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
  String get teamQueueNoneWaiting => 'Ingen venter';

  @override
  String teamQueueWaiting(String count) {
    return '$count venter';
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
  String get username => 'Brukernavn';

  @override
  String get voicemailEmptyText => 'Meldinger til deg og postkassene du kan lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen meldinger';
}
