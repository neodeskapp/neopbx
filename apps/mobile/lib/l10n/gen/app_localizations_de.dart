// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get addAddress => 'Adresse';

  @override
  String get addChecking => 'Adresse wird geprüft';

  @override
  String get addErrorCertificate =>
      'Das Zertifikat dieser Adresse ist nicht gültig, deshalb verbindet sich die App nicht.';

  @override
  String get addErrorEmpty => 'Gib zuerst die Adresse ein.';

  @override
  String get addErrorHttp => 'Die App verbindet sich nur über https.';

  @override
  String get addErrorInvalid =>
      'Das ist keine Adresse. Gib sie so ein: pbx.example.com.';

  @override
  String get addErrorNetwork =>
      'Die Adresse ist nicht erreichbar. Prüfe sie und die Verbindung.';

  @override
  String get addErrorNotNeopbx =>
      'Unter dieser Adresse antwortet keine NeoPBX.';

  @override
  String get addText =>
      'Gib die Adresse deiner Telefonanlage ein. Dein Administrator kann sie dir sagen.';

  @override
  String get answer => 'Annehmen';

  @override
  String get askFirst => 'Erst nachfragen';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Zurück zum Anruf';

  @override
  String get barSettings => 'Einstellungen';

  @override
  String barSystem(String name) {
    return 'Telefonanlage: $name. Wechseln';
  }

  @override
  String get call => 'Anrufen';

  @override
  String get callAddNow => 'Zum Anruf hinzufügen';

  @override
  String get callAddPerson => 'Person hinzufügen';

  @override
  String get callAddTitle => 'Eine Person zum Anruf hinzufügen';

  @override
  String callCalledYou(String number) {
    return 'Hat dich angerufen von $number';
  }

  @override
  String get callControls => 'Anrufsteuerung';

  @override
  String get callFindColleague => 'Kollegen suchen';

  @override
  String get callGood => 'Gute Verbindung';

  @override
  String get callHangUp => 'Auflegen';

  @override
  String callHeldRow(String name) {
    return '$name, gehalten. Zu diesem Anruf wechseln';
  }

  @override
  String get callHereNow => 'Dieser Anruf ist jetzt hier';

  @override
  String get callHoldAnswer => 'Halten und annehmen';

  @override
  String callIncomingFrom(String name) {
    return 'Eingehender Anruf von $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Eingehend auf $line';
  }

  @override
  String get callJoin => 'Zusammenlegen';

  @override
  String get callMicOpen => 'Einstellungen des Telefons öffnen';

  @override
  String get callMicText =>
      'NeoPBX braucht das Mikrofon, um Anrufe zu führen und anzunehmen. Schalte in den Einstellungen des Telefons Mikrofon für NeoPBX ein und komm dann zurück.';

  @override
  String get callMicTitle => 'Mikrofon erlauben';

  @override
  String get callMove => 'Anruf verschieben';

  @override
  String get callMoveBack => 'Zurück auf dieses Telefon';

  @override
  String get callMoveCall => 'Anruf verschieben';

  @override
  String get callNoise => 'Rauschunterdrückung';

  @override
  String callNowOn(String device) {
    return 'Jetzt auf $device';
  }

  @override
  String callOnHold(String time) {
    return 'Gehalten $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Auf $line von $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Neu verbinden, $seconds s';
  }

  @override
  String get callReply => 'Mit Nachricht antworten';

  @override
  String get callReplyBusy =>
      'Ich bin in einem anderen Gespräch. Bitte hinterlass eine Nachricht.';

  @override
  String get callReplyChat => 'Kannst du mir eine Chatnachricht schicken?';

  @override
  String get callReplyLater => 'Ich rufe dich in ein paar Minuten zurück.';

  @override
  String get callReplyOwn => 'Oder schreib selbst etwas';

  @override
  String get callReplySend => 'Senden und ablehnen';

  @override
  String callReplyTitle(String name) {
    return '$name antworten';
  }

  @override
  String get callResume => 'Fortsetzen';

  @override
  String get callSecondCall => 'Zweiter Anruf';

  @override
  String get callSendNow => 'Jetzt weiterleiten';

  @override
  String get callSendVoicemail => 'Auf die Mailbox';

  @override
  String get callSwap => 'Wechseln';

  @override
  String get callTonesSent => 'Gesendete Töne';

  @override
  String get callTransfer => 'Weiterleiten';

  @override
  String callTransferTitle(String name) {
    return '$name weiterleiten';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Schwache Verbindung';

  @override
  String get callWeakNote => 'Schwache Verbindung: dein Netz verliert Ton';

  @override
  String callWith(String name) {
    return 'Anruf mit $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Du hast $number angerufen';
  }

  @override
  String get cancel => 'Abbrechen';

  @override
  String get chatEmptyText =>
      'Chats mit deinen Kollegen und Nachrichten von außen erscheinen hier.';

  @override
  String get chatEmptyTitle => 'Noch keine Unterhaltungen';

  @override
  String get close => 'Schließen';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonNobodyMatches => 'Niemand passt.';

  @override
  String get decline => 'Ablehnen';

  @override
  String dialCallAgain(String name, String number) {
    return '$name noch einmal anrufen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name anrufen';
  }

  @override
  String get dialErase => 'Letztes Zeichen löschen';

  @override
  String dialExtension(String number) {
    return 'Nebenstelle $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Anrufen, setzt $name ein';
  }

  @override
  String get dialHash => 'Raute';

  @override
  String get dialNothingTyped => 'Nichts eingegeben';

  @override
  String get dialPad => 'Wähltastatur';

  @override
  String get dialPlaceholder => 'Name oder Nummer eingeben';

  @override
  String get dialPlus => 'Pluszeichen einfügen';

  @override
  String get dialStar => 'Stern';

  @override
  String get hold => 'Halten';

  @override
  String get keypad => 'Tastenfeld';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Stumm';

  @override
  String get password => 'Passwort';

  @override
  String get recentEmptyText =>
      'Anrufe, die du auf einem deiner Geräte führst oder annimmst, erscheinen hier.';

  @override
  String get recentEmptyTitle => 'Noch keine Anrufe';

  @override
  String get recentOpenDialPad => 'Wähltastatur öffnen';

  @override
  String get record => 'Aufnehmen';

  @override
  String get recoveryCode => 'Wiederherstellungscode';

  @override
  String get settingsAbout => 'Über die App';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsClose => 'Einstellungen schließen';

  @override
  String get settingsGallery => 'Komponentengalerie';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLicences => 'Lizenzen';

  @override
  String get settingsRemove => 'Von diesem Telefon entfernen';

  @override
  String get settingsRemoveText =>
      'Die App meldet sich ab und vergisst diese Telefonanlage. Du kannst sie später wieder hinzufügen.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name entfernen?';
  }

  @override
  String get settingsSameAsPhone => 'Wie das Telefon';

  @override
  String get settingsSignInAgain => 'Erneut anmelden';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get signIn => 'Anmelden';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeText =>
      'Öffne deine Authenticator-App und gib die sechs Ziffern ein, die sie für diese Telefonanlage zeigt.';

  @override
  String get signInCodeTitle => 'Code eingeben';

  @override
  String get signInErrorUnknown =>
      'Etwas ist schiefgegangen. Versuch es noch einmal.';

  @override
  String get signInMustEnrol =>
      'Deine Telefonanlage verlangt zuerst einen zweiten Faktor. Richte ihn in der Webkonsole ein und melde dich dann hier an.';

  @override
  String get signInOtherAddress => 'Andere Adresse verwenden';

  @override
  String signInProvider(String name) {
    return 'Mit $name anmelden';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Die Anmeldung über $name wurde nicht abgeschlossen.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Diese Telefonanlage kann die App noch nicht über $name anmelden. Melde dich mit deinem Passwort an oder frag deinen Administrator.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Bei $name anmelden';
  }

  @override
  String get signInUseAppCode => 'Code aus der App verwenden';

  @override
  String get signInUseRecovery => 'Wiederherstellungscode verwenden';

  @override
  String get signOut => 'Abmelden';

  @override
  String get speaker => 'Lautsprecher';

  @override
  String get statusAvailable => 'Verfügbar';

  @override
  String get statusAvailableDetail => 'Anrufe klingeln auf all deinen Geräten';

  @override
  String get statusAway => 'Abwesend';

  @override
  String get statusAwayDetail =>
      'Anrufe klingeln weiter, das Team sieht, dass du abwesend bist';

  @override
  String statusChange(String status) {
    return 'Dein Status: $status. Status ändern';
  }

  @override
  String get statusDnd => 'Bitte nicht stören';

  @override
  String get statusDndDetail => 'Anrufe gehen auf die Mailbox';

  @override
  String get statusTitle => 'Dein Status';

  @override
  String get systemsAdd => 'Telefonanlage hinzufügen';

  @override
  String systemsDetail(String name, String number) {
    return '$name, Nebenstelle $number';
  }

  @override
  String get systemsHeading => 'Telefonanlagen';

  @override
  String get systemsSignedOut => 'Abgemeldet';

  @override
  String get systemsTitle => 'Telefonanlage';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Letzte';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Mailbox';

  @override
  String get teamEmptyText => 'Deine Kollegen und ihr Status erscheinen hier.';

  @override
  String get teamEmptyTitle => 'Keine Kollegen da';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get username => 'Benutzername';

  @override
  String get voicemailEmptyText =>
      'Nachrichten für dich und die Mailboxen, die du abhören darfst, erscheinen hier.';

  @override
  String get voicemailEmptyTitle => 'Keine Nachrichten';
}
