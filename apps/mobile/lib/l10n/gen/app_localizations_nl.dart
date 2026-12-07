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
  String get addErrorCertificate =>
      'Het certificaat van dit adres is niet geldig, dus de app maakt geen verbinding.';

  @override
  String get addErrorEmpty => 'Typ eerst het adres.';

  @override
  String get addErrorHttp => 'De app maakt alleen verbinding via https.';

  @override
  String get addErrorInvalid =>
      'Dit is geen adres. Typ het zoals pbx.example.com.';

  @override
  String get addErrorNetwork =>
      'Het adres is niet bereikbaar. Controleer het adres en de verbinding.';

  @override
  String get addErrorNotNeopbx => 'Op dit adres antwoordt geen NeoPBX.';

  @override
  String get addText =>
      'Typ het adres van je telefooncentrale. Je beheerder kan je zeggen wat het is.';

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
  String get callReplyBusy =>
      'Ik zit in een ander gesprek. Laat een bericht achter.';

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
  String get chatEmptyText =>
      'Chats met je collega’s en berichten van buiten verschijnen hier.';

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
  String get commonNobodyMatches => 'Niemand komt overeen.';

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
  String get recentEmptyText =>
      'Gesprekken die je op een van je apparaten voert en aanneemt, verschijnen hier.';

  @override
  String get recentEmptyTitle => 'Nog geen gesprekken';

  @override
  String get recentOpenDialPad => 'Toetsenblok openen';

  @override
  String get record => 'Opnemen';

  @override
  String get recoveryCode => 'Herstelcode';

  @override
  String get settingsAbout => 'Over';

  @override
  String get settingsAppearance => 'Weergave';

  @override
  String get settingsClose => 'Instellingen sluiten';

  @override
  String get settingsGallery => 'Componentengalerij';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsLicences => 'Licenties';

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
  String get settingsSameAsPhone => 'Zoals de telefoon';

  @override
  String get settingsSignInAgain => 'Opnieuw aanmelden';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String settingsVersion(String version) {
    return 'Versie $version';
  }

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
  String get statusAwayDetail =>
      'Gesprekken gaan nog over, het team ziet dat je afwezig bent';

  @override
  String statusChange(String status) {
    return 'Je status: $status. Status wijzigen';
  }

  @override
  String get statusDnd => 'Niet storen';

  @override
  String get statusDndDetail => 'Gesprekken gaan naar voicemail';

  @override
  String get statusTitle => 'Je status';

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
  String get voicemailEmptyText =>
      'Berichten voor jou en de voicemailboxen die je mag beluisteren, verschijnen hier.';

  @override
  String get voicemailEmptyTitle => 'Geen berichten';
}
