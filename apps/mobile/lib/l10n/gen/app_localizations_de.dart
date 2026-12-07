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
  String get addErrorInvalid => 'Das ist keine Adresse. Gib sie so ein: pbx.example.com.';

  @override
  String get addErrorNetwork => 'Die Adresse ist nicht erreichbar. Prüfe sie und die Verbindung.';

  @override
  String get addErrorNotNeopbx => 'Unter dieser Adresse antwortet keine NeoPBX.';

  @override
  String get addText => 'Gib die Adresse deiner Telefonanlage ein. Dein Administrator kann sie dir sagen.';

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
  String get callReplyBusy => 'Ich bin in einem anderen Gespräch. Bitte hinterlass eine Nachricht.';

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
  String get callWeakDelay => 'Schwache Verbindung: deine Stimme kommt verspätet an';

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
  String get chatEmptyText => 'Chats mit deinen Kollegen und Nachrichten von außen erscheinen hier.';

  @override
  String get chatEmptyTitle => 'Noch keine Unterhaltungen';

  @override
  String get close => 'Schließen';

  @override
  String get commonBack => 'Zurück';

  @override
  String get commonContinue => 'Weiter';

  @override
  String get commonCopied => 'In die Zwischenablage kopiert';

  @override
  String get commonDone => 'Fertig';

  @override
  String get commonNobodyMatches => 'Niemand passt.';

  @override
  String get commonRefresh => 'Aktualisieren';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get commonToday => 'Heute';

  @override
  String get commonYesterday => 'Gestern';

  @override
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Privat';

  @override
  String get contactKindMobile => 'Mobil';

  @override
  String get contactKindOther => 'Andere';

  @override
  String get contactKindWork => 'Arbeit';

  @override
  String get decline => 'Ablehnen';

  @override
  String get deleteLabel => 'Löschen';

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
  String get queuesActionFailed => 'Das hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get queuesEndBreak => 'Pause beenden';

  @override
  String get queuesLogInAll => 'Überall anmelden';

  @override
  String get queuesLogOutAll => 'Überall abmelden';

  @override
  String get queuesLoggedIn => 'Angemeldet';

  @override
  String queuesLoggedInTo(String name) {
    return 'In $name angemeldet';
  }

  @override
  String get queuesMineFailed => 'Deine Warteschlangen konnten nicht geladen werden.';

  @override
  String get queuesOnBreakSince => 'In Pause seit';

  @override
  String get queuesStateAvailable => 'Frei';

  @override
  String get queuesStateBusy => 'Im Gespräch';

  @override
  String get queuesStateLoggedOut => 'Abgemeldet';

  @override
  String get queuesStateOnBreak => 'In Pause';

  @override
  String get queuesStateRinging => 'Klingelt';

  @override
  String get queuesStateWrapUp => 'Nachbearbeitung';

  @override
  String get queuesTakeBreak => 'Pause machen';

  @override
  String get queuesTitle => 'Meine Warteschlangen';

  @override
  String get readOnlyPage => 'Du kannst diese Seite ansehen, aber nicht ändern.';

  @override
  String get recentAddContact => 'Zu Kontakten hinzufügen';

  @override
  String get recentAll => 'Alle';

  @override
  String get recentCallBack => 'Zurückrufen';

  @override
  String get recentContactsDenied =>
      'Erlaube Kontakte in den Einstellungen des Telefons, um diese Nummer zu speichern.';

  @override
  String get recentCopyNumber => 'Nummer kopieren';

  @override
  String get recentDetailFailed => 'Die Details des Anrufs konnten nicht geladen werden.';

  @override
  String get recentEarpiece => 'Hörer';

  @override
  String get recentElsewhere => 'Von jemand anderem angenommen';

  @override
  String get recentEmptyIncoming => 'Keine eingehenden Anrufe.';

  @override
  String get recentEmptyMissed => 'Keine verpassten Anrufe.';

  @override
  String get recentEmptyOutgoing => 'Keine ausgehenden Anrufe.';

  @override
  String get recentEmptyText => 'Anrufe, die du auf einem deiner Geräte führst oder annimmst, erscheinen hier.';

  @override
  String get recentEmptyTitle => 'Noch keine Anrufe';

  @override
  String get recentFactCall => 'Anruf';

  @override
  String get recentFactDevice => 'Gerät';

  @override
  String get recentFactLength => 'Länge';

  @override
  String get recentFactLine => 'Leitung';

  @override
  String get recentFactQuality => 'Qualität';

  @override
  String get recentFactQueue => 'Warteschlange';

  @override
  String get recentFactWhen => 'Wann';

  @override
  String get recentHiddenNumber => 'Unterdrückte Nummer';

  @override
  String get recentIncoming => 'Eingehend';

  @override
  String recentKindIncoming(String number) {
    return 'Eingehend, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Eingehend auf $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Verpasst, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Ausgehend, $number';
  }

  @override
  String get recentLoadFailed => 'Die Anrufe konnten nicht geladen werden.';

  @override
  String get recentLoadMore => 'Mehr laden';

  @override
  String get recentMissed => 'Verpasst';

  @override
  String get recentNoExtension => 'Dein Konto hat noch keine Nebenstelle.';

  @override
  String get recentOpenDialPad => 'Wähltastatur öffnen';

  @override
  String get recentOutgoing => 'Ausgehend';

  @override
  String get recentPause => 'Pause';

  @override
  String get recentPlay => 'Abspielen';

  @override
  String get recentPlayerFailed => 'Der Ton ließ sich nicht abspielen.';

  @override
  String get recentPosition => 'Position';

  @override
  String get recentRecordingForbidden => 'Du darfst auf diesem Server keine Aufnahmen anhören.';

  @override
  String get recentRecordingProcessing => 'Die Aufnahme wird vorbereitet.';

  @override
  String get recentRecordingTitle => 'Aufzeichnung';

  @override
  String get recentSavedContact => 'In Kontakten gespeichert';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Sprecher $channel';
  }

  @override
  String get recentSummaryTitle => 'Zusammenfassung';

  @override
  String get recentTranscribe => 'Transkribieren';

  @override
  String get recentTranscriptLoadFailed => 'Das Transkript konnte nicht geladen werden.';

  @override
  String get recentTranscriptNone => 'Es gibt kein Transkript.';

  @override
  String get recentTranscriptPending => 'Das Transkript wird erstellt.';

  @override
  String get recentTranscriptSilent => 'Darin hat niemand gesprochen.';

  @override
  String get recentTranscriptTitle => 'Transkript';

  @override
  String get record => 'Aufnehmen';

  @override
  String get recoveryCode => 'Wiederherstellungscode';

  @override
  String get refresh => 'Aktualisieren';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get save => 'Speichern';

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
  String get signInErrorUnknown => 'Etwas ist schiefgegangen. Versuch es noch einmal.';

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
  String get speechMakeTranscript => 'Transkribieren';

  @override
  String get speechMakeTranscriptAgain => 'Erneut transkribieren';

  @override
  String get speechSummaryPending => 'Die Zusammenfassung wird geschrieben.';

  @override
  String get speechSummaryTitle => 'Zusammenfassung';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Kein Transkript: $reason';
  }

  @override
  String get speechTranscriptPending => 'Das Transkript wird erstellt.';

  @override
  String get speechTranscriptSilent => 'Darin hat niemand gesprochen.';

  @override
  String get speechTranscriptTitle => 'Transkript';

  @override
  String get statusActive => 'Aktiv';

  @override
  String get statusAvailable => 'Verfügbar';

  @override
  String get statusAvailableDetail => 'Anrufe klingeln auf all deinen Geräten';

  @override
  String get statusAway => 'Abwesend';

  @override
  String get statusAwayDetail => 'Anrufe klingeln weiter, das Team sieht, dass du abwesend bist';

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
  String get stop => 'Stopp';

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
  String tabsRecentCount(String count) {
    return 'Letzte ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Letzte, $count verpasst';
  }

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Mailbox';

  @override
  String get teamAllDepartments => 'Alle Abteilungen';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Abteilung';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, Nebenstelle $number';
  }

  @override
  String get teamEmptyText => 'Deine Kollegen und ihr Status erscheinen hier.';

  @override
  String get teamEmptyTitle => 'Keine Kollegen da';

  @override
  String get teamEveryone => 'Alle';

  @override
  String teamExtensionLine(String number) {
    return 'Nebenstelle $number';
  }

  @override
  String get teamFavourite => 'Favorit';

  @override
  String get teamFavouriteFailed => 'Der Favorit konnte nicht gespeichert werden. Versuche es erneut.';

  @override
  String get teamFavourites => 'Favoriten';

  @override
  String get teamFavouritesOnly => 'Nur Favoriten anzeigen';

  @override
  String get teamLoadFailed => 'Die Kollegen konnten nicht geladen werden.';

  @override
  String get teamNobodyMatches => 'Niemand im Team passt dazu.';

  @override
  String get teamNumbers => 'Nummern';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'Im Gespräch';

  @override
  String get teamPresenceOnHold => 'Gehalten';

  @override
  String get teamPresenceRinging => 'Klingelt';

  @override
  String get teamQueueBreak => 'In Pause';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, niemand wartet';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count wartend';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active von $total aktiv';
  }

  @override
  String get teamSearch => 'Team durchsuchen';

  @override
  String get teamStatusCustom1 => 'Mittagspause';

  @override
  String get teamStatusCustom2 => 'Dienstreise';

  @override
  String get teamStatusNote => 'Status';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get today => 'Heute';

  @override
  String get undo => 'Rückgängig';

  @override
  String get username => 'Benutzername';

  @override
  String get voicemailAccessDenied => 'Du darfst diese Mailbox nicht ansehen oder ändern.';

  @override
  String get voicemailActionFailed => 'Das hat nicht geklappt. Versuch es noch einmal.';

  @override
  String get voicemailActiveGreeting => 'Aktive Ansage';

  @override
  String get voicemailAudioFailed => 'Die Aufnahme konnte nicht abgespielt werden. Versuche es erneut.';

  @override
  String get voicemailAudioOutput => 'Audioausgabe';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Audioausgabe: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Aus: Anrufer können keine Nachrichten hinterlassen';

  @override
  String get voicemailBoxPicker => 'Mailbox';

  @override
  String get voicemailCallBack => 'Zurückrufen';

  @override
  String get voicemailChatUnavailable => 'Der Chat mit dieser Person konnte nicht geöffnet werden.';

  @override
  String get voicemailColCaller => 'Anrufer';

  @override
  String get voicemailColLength => 'Länge';

  @override
  String get voicemailColReceived => 'Empfangen';

  @override
  String get voicemailDelete => 'Nachricht löschen';

  @override
  String get voicemailDeletedDone => 'Die Nachricht wurde gelöscht.';

  @override
  String get voicemailDeliveryAttach => 'Eine Mail mit der Aufnahme';

  @override
  String get voicemailDeliveryAttachDelete => 'Eine Mail mit der Aufnahme, danach löschen';

  @override
  String get voicemailDeliveryNone => 'Keine Mail';

  @override
  String get voicemailDeliveryNotify => 'Eine Mail mit Link';

  @override
  String get voicemailEarpiece => 'Hörer';

  @override
  String get voicemailEmptyFiltered => 'Keine Nachricht passt zum Filter.';

  @override
  String get voicemailEmptyText => 'Nachrichten für dich und die Mailboxen, die du abhören darfst, erscheinen hier.';

  @override
  String get voicemailEmptyTitle => 'Keine Nachrichten';

  @override
  String get voicemailFilterAll => 'Alle';

  @override
  String get voicemailFilterHeard => 'Abgehört';

  @override
  String get voicemailFilterNew => 'Neu';

  @override
  String get voicemailForward => 'Weiterleiten';

  @override
  String get voicemailForwardHint => 'Die Mailbox bekommt eine Kopie; diese hier behält die Nachricht.';

  @override
  String get voicemailForwardPick => 'Wähl eine Mailbox';

  @override
  String get voicemailForwardTitle => 'Nachricht weiterleiten';

  @override
  String voicemailForwardedDone(String box) {
    return 'Eine Kopie ging an $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Im Gespräch';

  @override
  String get voicemailGreetingBusyHint => 'Läuft, während du in einem anderen Gespräch bist.';

  @override
  String get voicemailGreetingByPhone => 'Am Telefon aufgenommen';

  @override
  String get voicemailGreetingDefault => 'Standardansage';

  @override
  String get voicemailGreetingDelete => 'Ansage löschen';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Die Ansage $greeting löschen? Dann läuft wieder die Standardansage.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Diese Ansage löschen?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Die Ansage $greeting wurde gelöscht.';
  }

  @override
  String get voicemailGreetingName => 'Dein Name';

  @override
  String get voicemailGreetingNameHint => 'Wird in der Standardansage statt der Nummer gesagt.';

  @override
  String get voicemailGreetingTemporary => 'Vorübergehend';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Läuft statt der anderen, solange sie eingeschaltet ist, etwa im Urlaub.';

  @override
  String get voicemailGreetingUnavailable => 'Nicht erreichbar';

  @override
  String get voicemailGreetingUnavailableHint => 'Läuft, wenn niemand abhebt oder kein Telefon online ist.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Die Ansage $greeting wurde gespeichert.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Hochgeladen';

  @override
  String get voicemailGreetingsFailed => 'Die Ansagen konnten nicht geladen werden.';

  @override
  String get voicemailGreetingsIntro => 'Anrufer hören vor dem Ton eine Ansage. Ohne eigene läuft die Standardansage.';

  @override
  String get voicemailGroupAdmin => 'Mailbox';

  @override
  String get voicemailGroupMenu => 'Abhörmenü';

  @override
  String get voicemailGroupMenuDesc => 'Wähl *97 an einem Telefon oder ruf von außen an und gib Mailbox und PIN ein.';

  @override
  String get voicemailGroupTemporary => 'Vorübergehende Ansage';

  @override
  String get voicemailHeadphones => 'Kopfhörer';

  @override
  String get voicemailLanguageDe => 'Deutsch';

  @override
  String get voicemailLanguageDefault => 'Wie die Abteilung';

  @override
  String get voicemailLanguageEn => 'Englisch';

  @override
  String get voicemailListFailed => 'Die Nachrichten konnten nicht geladen werden.';

  @override
  String get voicemailListen => 'Anhören';

  @override
  String get voicemailLoadFailed => 'Deine Mailboxen konnten nicht geladen werden.';

  @override
  String get voicemailLoadMore => 'Mehr anzeigen';

  @override
  String get voicemailLockedUntil => 'Nach falschen PINs gesperrt bis';

  @override
  String get voicemailMailAddressInvalid => 'Gib eine gültige Mailadresse ein oder lass das Feld leer.';

  @override
  String get voicemailMarkHeard => 'Als abgehört markieren';

  @override
  String get voicemailMarkNew => 'Als neu markieren';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX braucht das Mikrofon, um eine Ansage aufzunehmen. Erlaube das Mikrofon für NeoPBX in den Einstellungen des Telefons und versuche es erneut.';

  @override
  String voicemailNewCount(String count) {
    return '$count neu';
  }

  @override
  String get voicemailNoBox => 'Dein Konto hat keine Nebenstelle und damit keine Mailbox.';

  @override
  String get voicemailNoForwardTargets => 'Keine andere Mailbox zum Weiterleiten verfügbar.';

  @override
  String get voicemailPause => 'Pause';

  @override
  String get voicemailPinAgain => 'Dieselbe PIN noch einmal';

  @override
  String get voicemailPinChange => 'PIN ändern…';

  @override
  String get voicemailPinChoose => 'PIN festlegen…';

  @override
  String get voicemailPinInvalid => 'Gib 4 bis 12 Ziffern ein.';

  @override
  String get voicemailPinMismatch => 'Die beiden PINs stimmen nicht überein.';

  @override
  String get voicemailPinNew => 'Neue PIN';

  @override
  String get voicemailPinRules =>
      'Nur Ziffern, mindestens vier. Wiederholte Ziffern, Folgen wie 1234 und die Nummer der Nebenstelle werden abgelehnt.';

  @override
  String get voicemailPinSave => 'PIN speichern';

  @override
  String get voicemailPinSaved => 'Die PIN wurde gespeichert.';

  @override
  String get voicemailPinSetHelp => 'Die Mailbox hat eine PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Ohne PIN öffnet sich die Mailbox nur an ihren eigenen Telefonen.';

  @override
  String get voicemailPlay => 'Abspielen';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Wiedergabegeschwindigkeit: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Neu aufnehmen';

  @override
  String voicemailRecordGreeting(String greeting) {
    return '$greeting aufnehmen';
  }

  @override
  String get voicemailRecording => 'Aufnahme läuft';

  @override
  String get voicemailScrubPosition => 'Position in der Nachricht';

  @override
  String get voicemailSelectMessage => 'Wähle eine Nachricht aus, um zuzuhören und die Abschrift zu lesen.';

  @override
  String get voicemailSetDelivery => 'Mail bei neuen Nachrichten';

  @override
  String get voicemailSetDeliveryHelp => 'Geht an die Adresse unten, sonst an die Adresse des Kontos.';

  @override
  String get voicemailSetEnabled => 'Anrufer können Nachrichten hinterlassen';

  @override
  String get voicemailSetEnabledHelp => 'Aus: Niemand erreicht die Mailbox und die Nachrichtenlampe bleibt dunkel.';

  @override
  String get voicemailSetLanguage => 'Sprache der Ansagen';

  @override
  String get voicemailSetLanguageHelp => 'Was Anrufer und das Abhörmenü hören.';

  @override
  String get voicemailSetLocked => 'Sperre';

  @override
  String get voicemailSetMailAddress => 'Mail-Adresse';

  @override
  String get voicemailSetMailAddressHelp => 'Leer: die Adresse deines Kontos.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Vor einer Nachricht sagen, wer angerufen hat';

  @override
  String get voicemailSetPlayReceivedAt => 'Sagen, wann eine Nachricht kam';

  @override
  String get voicemailSetSkipPin => 'Keine PIN an meinen eigenen Telefonen';

  @override
  String get voicemailSetSkipPinHelp => '*97 an einem deiner Geräte öffnet die Mailbox sofort.';

  @override
  String get voicemailSetTakeUnanswered => 'Unbeantwortete Anrufe annehmen';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Wenn keine Weiterleitungsregel einen Anruf übernimmt, der nicht angenommen wird, besetzt ist oder kein Telefon findet, landet er hier.';

  @override
  String get voicemailSetTemporary => 'Vorübergehende Ansage abspielen';

  @override
  String get voicemailSetTemporaryHelp => 'Anrufer hören sie statt der anderen Ansagen.';

  @override
  String get voicemailSetTemporaryMissing => 'Nimm zuerst eine vorübergehende Ansage auf oder lade sie hoch.';

  @override
  String get voicemailSettingsSaved => 'Einstellungen der Mailbox gespeichert.';

  @override
  String get voicemailStateHeard => 'Abgehört';

  @override
  String get voicemailStateNew => 'Neu';

  @override
  String get voicemailTabGreetings => 'Ansagen';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Mailbox, $count neu';
  }

  @override
  String get voicemailTabSettings => 'Einstellungen';

  @override
  String get voicemailUnknownCaller => 'Unbekannter Anrufer';

  @override
  String get voicemailUnlock => 'Sperre aufheben';

  @override
  String get voicemailUnlocked => 'Die Sperre wurde aufgehoben.';

  @override
  String get yesterday => 'Gestern';
}
