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
  String get addErrorCertificate =>
      'Certifikatet for denne adresse er ikke gyldigt, så appen forbinder ikke.';

  @override
  String get addErrorEmpty => 'Skriv adressen først.';

  @override
  String get addErrorHttp => 'Appen forbinder kun via https.';

  @override
  String get addErrorInvalid =>
      'Det er ikke en adresse. Skriv den som pbx.example.com.';

  @override
  String get addErrorNetwork =>
      'Adressen kan ikke nås. Tjek den og forbindelsen.';

  @override
  String get addErrorNotNeopbx => 'Ingen NeoPBX svarer på denne adresse.';

  @override
  String get addText =>
      'Skriv adressen på dit telefonsystem. Din administrator kan fortælle dig den.';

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
  String get callReplyBusy =>
      'Jeg er i et andet opkald. Læg venligst en besked.';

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
  String get chatEmptyText =>
      'Chats med dine kolleger og beskeder udefra vises her.';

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
  String get recentEmptyText =>
      'Opkald, du foretager og tager på dine enheder, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen opkald endnu';

  @override
  String get recentOpenDialPad => 'Åbn tastaturet';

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
  String get settingsRemoveText =>
      'Appen logger ud og glemmer dette telefonsystem. Du kan tilføje det igen senere.';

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
  String get signInCodeText =>
      'Åbn din godkendelsesapp, og indtast de seks cifre, den viser for dette telefonsystem.';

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
  String get statusAwayDetail =>
      'Opkald ringer stadig, teamet ser, at du er væk';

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
  String get voicemailEmptyText =>
      'Beskeder til dig og de postkasser, du må lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen beskeder';
}
