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
  String get commonDone => 'Fertig';

  @override
  String get commonLoading => 'Laden...';

  @override
  String get commonNobodyMatches => 'Niemand passt.';

  @override
  String get commonNone => 'Keine Angabe';

  @override
  String get commonOff => 'Aus';

  @override
  String get commonOn => 'Ein';

  @override
  String get commonReadOnlyPage => 'Du kannst diese Seite ansehen, aber nicht ändern.';

  @override
  String get commonRefresh => 'Aktualisieren';

  @override
  String get commonRetry => 'Erneut versuchen';

  @override
  String get dayFriday => 'Freitag';

  @override
  String get dayMonday => 'Montag';

  @override
  String get daySaturday => 'Samstag';

  @override
  String get daySunday => 'Sonntag';

  @override
  String get dayThursday => 'Donnerstag';

  @override
  String get dayTuesday => 'Dienstag';

  @override
  String get dayWednesday => 'Mittwoch';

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
  String get errorNetwork => 'Der Server ist nicht erreichbar. Prüf deine Verbindung und versuch es noch einmal.';

  @override
  String get errorNoPermission => 'Du hast keine Berechtigung dafür. Wende dich an einen Administrator.';

  @override
  String get errorTryAgain => 'Erneut versuchen';

  @override
  String forwardingAllCallers(String when) {
    return '$when: alle Anrufer';
  }

  @override
  String get forwardingAllCallersShort => 'Alle Anrufer';

  @override
  String get forwardingBoxUnknown => 'Eine Mailbox, die du nicht siehst';

  @override
  String get forwardingBusyNow => 'Besetzt';

  @override
  String get forwardingCallerPattern => 'Anrufer';

  @override
  String get forwardingCallerPatternHint =>
      'Eine Rufnummer, eine Nebenstelle, anonymous, oder Ziffern mit * am Anfang oder Ende. Leer für alle Anrufer.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Anrufer: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Mailbox wählen';

  @override
  String get forwardingChooseExtension => 'Nebenstelle wählen';

  @override
  String get forwardingColDays => 'Tage';

  @override
  String get forwardingDaysEvery => 'Jeden Tag';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from bis $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Montag bis Freitag';

  @override
  String get forwardingDaysWeekend => 'Wochenende';

  @override
  String get forwardingDid => 'Angerufene Nummer';

  @override
  String get forwardingDidHint => 'Nur Anrufe an diese Nummer. Leer für jeden Anruf.';

  @override
  String forwardingDidLine(String number) {
    return 'An $number';
  }

  @override
  String get forwardingDndNote =>
      'Bitte nicht stören lässt kein Gerät klingeln. Anrufe gehen dorthin, wo die Regeln unten es sagen, oder enden.';

  @override
  String get forwardingDuration => 'Wie lange';

  @override
  String get forwardingDurationHint => 'Danach geht der Status zurück auf den vorherigen.';

  @override
  String get forwardingDurationNone => 'Bis ich ihn ändere';

  @override
  String get forwardingExceptionAdd => 'Ausnahme hinzufügen';

  @override
  String get forwardingExceptionAddTitle => 'Ausnahme hinzufügen';

  @override
  String get forwardingExceptionDelete => 'Löschen';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Die Ausnahme $name löschen? Die Anrufe, die sie traf, folgen dann wieder den Statusregeln.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Ausnahme löschen';

  @override
  String get forwardingExceptionDeleted => 'Ausnahme gelöscht.';

  @override
  String get forwardingExceptionDestination => 'Wohin die Anrufe gehen';

  @override
  String get forwardingExceptionEdit => 'Bearbeiten';

  @override
  String get forwardingExceptionEditTitle => 'Ausnahme bearbeiten';

  @override
  String get forwardingExceptionName => 'Name';

  @override
  String get forwardingExceptionNameHint => 'Damit du sie wiederfindest, etwa Büro Hamburg.';

  @override
  String get forwardingExceptionSave => 'Ausnahme speichern';

  @override
  String get forwardingExceptionSaved => 'Ausnahme gespeichert.';

  @override
  String get forwardingExceptionUnnamed => 'Ohne Namen';

  @override
  String get forwardingExceptionsEmpty => 'Keine Ausnahmen. Jeder Anruf folgt den Statusregeln.';

  @override
  String get forwardingExceptionsNote =>
      'Ausnahmen kommen vor den Statusregeln, in dieser Reihenfolge. Die erste, die zu Anrufer, Nummer und Uhrzeit passt, nimmt den Anruf.';

  @override
  String get forwardingExceptionsTitle => 'Ausnahmen';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: Anrufer von außen';
  }

  @override
  String get forwardingFrom => 'Von';

  @override
  String get forwardingHoursInvalid => 'Gib beide Uhrzeiten ein oder keine, und zwei verschiedene.';

  @override
  String get forwardingHoursNote =>
      'Ohne Tage gilt jeder Tag. Ohne Uhrzeiten gilt der ganze Tag. Die Uhrzeiten gelten in der Zeitzone der Abteilung.';

  @override
  String get forwardingHoursTitle => 'Tage und Uhrzeiten';

  @override
  String get forwardingIgnoreRingGroups => 'Mich bei Anrufen an Gruppen auslassen';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: Anrufer dieser Telefonanlage';
  }

  @override
  String get forwardingLoadFailed => 'Das konnte nicht geladen werden.';

  @override
  String get forwardingMessage => 'Nachricht';

  @override
  String get forwardingMessageHint => 'Andere sehen sie neben deinem Status, etwa Ab 14 Uhr wieder da.';

  @override
  String get forwardingMobileConfirm => 'Anrufe auf dem Handy mit 1 annehmen';

  @override
  String get forwardingMobileConfirmHint =>
      'Das Handy hört einen Ton und nimmt den Anruf mit 1 an. Nimmt die Mailbox des Handys ab, zählt der Anruf als nicht angenommen.';

  @override
  String get forwardingMobileNumber => 'Handynummer';

  @override
  String get forwardingMobileNumberHint =>
      'Die Nummer, die Mein Handy anruft. Der Anruf geht hinaus wie einer, den du wählst, mit deiner Anrufsperre.';

  @override
  String get forwardingMobileTitle => 'Mein Handy';

  @override
  String get forwardingMultipleCalls => 'Weitere Anrufe während eines Gesprächs annehmen';

  @override
  String get forwardingMultipleCallsHint => 'Aus: Während du telefonierst, nehmen neue Anrufe die Regel für besetzt.';

  @override
  String get forwardingNameCustom1 => 'Name des ersten eigenen Status';

  @override
  String get forwardingNameCustom2 => 'Name des zweiten eigenen Status';

  @override
  String get forwardingNamesNote => 'Deine Namen für die zwei eigenen Status. Leer nimmt den Namen der Telefonanlage.';

  @override
  String get forwardingNamesTitle => 'Namen der Status';

  @override
  String get forwardingNoExtension =>
      'Dein Konto hat keine Nebenstelle, also keinen Status und keine Weiterleitung. Frag eine Administratorin oder einen Administrator danach.';

  @override
  String get forwardingPush => 'Die Apps über eingehende Anrufe benachrichtigen';

  @override
  String get forwardingQueues => 'Warteschlangen';

  @override
  String get forwardingQueuesHint => 'Was dieser Status mit deinen Anmeldungen in Warteschlangen macht.';

  @override
  String get forwardingQueuesKeep => 'So lassen';

  @override
  String get forwardingQueuesLogIn => 'In meinen Warteschlangen anmelden';

  @override
  String get forwardingQueuesLogOut => 'Aus meinen Warteschlangen abmelden';

  @override
  String get forwardingRingDevices => 'Meine Geräte klingeln lassen';

  @override
  String get forwardingRingDevicesHint => 'Aus schickt jeden Anruf sofort zur Regel für keine Antwort.';

  @override
  String get forwardingRingMobile => 'Mein Handy gleichzeitig klingeln lassen';

  @override
  String get forwardingRingMobileHint => 'Braucht unten eine Handynummer.';

  @override
  String get forwardingRingSeconds => 'Klingelzeit in Sekunden';

  @override
  String get forwardingRingSecondsHint =>
      'Wie lange die Geräte klingeln, bevor ein Anruf als nicht angenommen zählt. 0 nimmt die Klingelzeit der Nebenstelle.';

  @override
  String get forwardingRingSecondsInvalid => 'Die Klingelzeit ist 0 oder 5 bis 600 Sekunden.';

  @override
  String get forwardingRulesNote =>
      'Wähle einen Status und lege fest, wohin seine Anrufe gehen. Anrufer dieser Telefonanlage und Anrufer von außen können an verschiedene Ziele gehen.';

  @override
  String get forwardingRulesTitle => 'Weiterleitung nach Status';

  @override
  String get forwardingSameForAll => 'Gleich für alle Anrufer';

  @override
  String get forwardingSave => 'Weiterleitung speichern';

  @override
  String get forwardingSaveFailed => 'Die Weiterleitung konnte nicht gespeichert werden.';

  @override
  String get forwardingSaved => 'Weiterleitung gespeichert.';

  @override
  String get forwardingSendTo => 'Anrufe senden an';

  @override
  String get forwardingStatusCustom1 => 'Mittagspause';

  @override
  String get forwardingStatusCustom2 => 'Dienstreise';

  @override
  String get forwardingTargetBusy => 'Besetztzeichen';

  @override
  String get forwardingTargetExtension => 'Andere Nebenstelle';

  @override
  String get forwardingTargetExternal => 'Externe Rufnummer';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Einer Regel von $status fehlt die Nebenstelle oder die Nummer.';
  }

  @override
  String get forwardingTargetMissing => 'Wähle eine Nebenstelle oder gib eine Nummer ein.';

  @override
  String get forwardingTargetMyMobile => 'Mein Handy';

  @override
  String get forwardingTargetNone => 'Nirgendwohin, Anruf beenden';

  @override
  String get forwardingTargetVoicemail => 'Mailbox';

  @override
  String get forwardingTo => 'Bis';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Bis $at, dann $status';
  }

  @override
  String get forwardingWhenBusy => 'Bei besetzt';

  @override
  String get forwardingWhenBusyHint => 'Wenn du keine weiteren Anrufe annimmst oder einen ablehnst.';

  @override
  String get forwardingWhenNoAnswer => 'Wenn niemand antwortet';

  @override
  String get forwardingWhenNoAnswerHint => 'Nach der Klingelzeit, oder sofort, wenn kein Gerät klingelt.';

  @override
  String get forwardingWhenUnregistered => 'Wenn kein Gerät angemeldet ist';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Wenn keines deiner Telefone, keine App und kein Web-Telefon angemeldet ist.';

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
  String get recentEmptyText => 'Anrufe, die du auf einem deiner Geräte führst oder annimmst, erscheinen hier.';

  @override
  String get recentEmptyTitle => 'Noch keine Anrufe';

  @override
  String get recentOpenDialPad => 'Wähltastatur öffnen';

  @override
  String get record => 'Aufnehmen';

  @override
  String get recoveryCode => 'Wiederherstellungscode';

  @override
  String get sessionsEmpty => 'Keine Sitzungen.';

  @override
  String get sessionsEnd => 'Beenden';

  @override
  String get sessionsEndFailed => 'Die Sitzung konnte nicht beendet werden.';

  @override
  String sessionsLastSeen(String time) {
    return 'Zuletzt aktiv: $time';
  }

  @override
  String get sessionsLoadFailed => 'Die Sitzungen konnten nicht geladen werden.';

  @override
  String get sessionsOwnNote => 'Wo dein Konto gerade angemeldet ist.';

  @override
  String get sessionsSignOutEverywhere => 'Überall abmelden…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Jede Sitzung deines Kontos endet, auch diese. Danach meldest du dich neu an.';

  @override
  String sessionsStartedAt(String date) {
    return 'Angemeldet $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Angemeldet $date von $ip';
  }

  @override
  String get sessionsTitle => 'Sitzungen';

  @override
  String get sessionsUnknownDevice => 'Unbekannter Browser';

  @override
  String get settingsAbout => 'Über die App';

  @override
  String get settingsAllowNotifications => 'Benachrichtigungen erlauben';

  @override
  String get settingsAppLock => 'App-Sperre';

  @override
  String get settingsAppLock15m => '15 Minuten';

  @override
  String get settingsAppLock1m => '1 Minute';

  @override
  String get settingsAppLock30m => '30 Minuten';

  @override
  String get settingsAppLock5m => '5 Minuten';

  @override
  String get settingsAppLockAfter => 'Sperren nach';

  @override
  String get settingsAppLockHint =>
      'Sperrt das Öffnen der App mit Fingerabdruck, Gesichtserkennung oder der Displaysperre des Telefons und verbirgt Inhalte im App-Umschalter. Eingehende Anrufe und Benachrichtigungen erscheinen weiter.';

  @override
  String get settingsAppLockImmediately => 'Sofort';

  @override
  String get settingsAppLockUnavailable =>
      'Richte zuerst Fingerabdruck, Gesichtserkennung oder eine Displaysperre in den Telefoneinstellungen ein.';

  @override
  String get settingsAppLockedReason => 'NeoPBX entsperren';

  @override
  String get settingsAppLockedTitle => 'NeoPBX ist gesperrt';

  @override
  String get settingsAppUnlock => 'Entsperren';

  @override
  String get settingsAppearance => 'Darstellung';

  @override
  String get settingsCallWaiting => 'Anklopfen';

  @override
  String get settingsCallWaitingHint => 'Erlaubt einen zweiten Anruf, während du telefonierst.';

  @override
  String get settingsCalls => 'Anrufe';

  @override
  String get settingsClose => 'Einstellungen schließen';

  @override
  String get settingsDefaultRoute => 'Standard-Audioweg';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Keine registrierten Geräte.';

  @override
  String get settingsDevicesHeading => 'Registrierte Geräte';

  @override
  String get settingsDevicesNoPermission => 'Nur Administratoren können die Geräte dieser Telefonanlage anzeigen.';

  @override
  String get settingsDiagnostics => 'Diagnosedaten speichern';

  @override
  String get settingsDiagnosticsFailed => 'Die Diagnosedatei konnte nicht gespeichert werden.';

  @override
  String get settingsDiagnosticsHint => 'Schreibt eine Datei ohne Token, Rufnummern oder Namen.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnosedaten unter $path gespeichert.';
  }

  @override
  String get settingsForwarding => 'Weiterleitung';

  @override
  String get settingsForwardingTitle => 'Status und Weiterleitung';

  @override
  String get settingsGallery => 'Komponentengalerie';

  @override
  String get settingsInputLevel => 'Eingangspegel';

  @override
  String get settingsLanguage => 'Sprache';

  @override
  String get settingsLicences => 'Lizenzen';

  @override
  String get settingsLicencesNotices => 'Hinweise zu Drittanbietern';

  @override
  String get settingsLicencesPackages => 'Pakete';

  @override
  String get settingsMoveDown => 'Nach unten';

  @override
  String get settingsMoveUp => 'Nach oben';

  @override
  String get settingsNoiseDefault => 'Rauschunterdrückung standardmäßig an';

  @override
  String get settingsNotifications => 'Benachrichtigungen';

  @override
  String get settingsNotifyCalls => 'Eingehende Anrufe';

  @override
  String get settingsNotifyCallsHint => 'Immer an, damit du keinen Anruf verpasst.';

  @override
  String get settingsNotifyMessages => 'Nachrichten';

  @override
  String get settingsNotifyMissed => 'Verpasste Anrufe';

  @override
  String get settingsNotifyPermissionOff => 'Benachrichtigungen sind in den Telefoneinstellungen aus.';

  @override
  String get settingsNotifyVoicemail => 'Mailbox';

  @override
  String get settingsOpenPhoneSettings => 'Telefoneinstellungen öffnen';

  @override
  String get settingsPermissionDefault => 'Noch nicht gefragt';

  @override
  String get settingsPermissionDenied => 'Blockiert';

  @override
  String get settingsPermissionGranted => 'Erlaubt';

  @override
  String get settingsPhoneCallList => 'Anrufe in der Anrufliste des Telefons zeigen';

  @override
  String get settingsPhoneSystemActive => 'Wählfeld ruft über diese Anlage an';

  @override
  String get settingsPhoneSystemName => 'Name auf diesem Telefon';

  @override
  String get settingsPhoneSystemRename => 'Umbenennen';

  @override
  String get settingsPhoneSystemRenameTitle => 'Telefonanlage umbenennen';

  @override
  String get settingsPlayTone => 'Klingelton abspielen';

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
  String get settingsRingTone => 'Klingelton';

  @override
  String get settingsRingToneSystem => 'Standard des Telefons';

  @override
  String get settingsRouteBluetooth => 'Bluetooth oder Headset';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Lautsprecher';

  @override
  String get settingsRunSetup => 'Einrichtung erneut starten';

  @override
  String get settingsSameAsPhone => 'Wie das Telefon';

  @override
  String get settingsSecurity => 'Sicherheit';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: Server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: Version nicht verfügbar';
  }

  @override
  String get settingsSessionsAndDevices => 'Sitzungen und Geräte';

  @override
  String get settingsSessionsThisPhone => 'Dieses Telefon';

  @override
  String get settingsSignInAgain => 'Erneut anmelden';

  @override
  String get settingsSignOutPhone => 'Auf diesem Telefon abmelden';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Du erhältst auf diesem Telefon keine Anrufe von $name mehr, bis du dich wieder anmeldest.';
  }

  @override
  String get settingsStopTest => 'Stopp';

  @override
  String get settingsTestMic => 'Mikrofon testen';

  @override
  String get settingsTestSpeaker => 'Testton abspielen';

  @override
  String get settingsTextSize => 'Textgröße';

  @override
  String get settingsTextSizeHint => 'Folgt der Textgröße des Telefons.';

  @override
  String get settingsTitle => 'Einstellungen';

  @override
  String get settingsToneBright => 'Hell';

  @override
  String get settingsToneChord => 'Akkord';

  @override
  String get settingsToneClassic => 'Klassisch';

  @override
  String get settingsToneSoft => 'Sanft';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get setupAudioText => 'Sag etwas. Der Balken bewegt sich, wenn dich das Mikrofon hört.';

  @override
  String get setupAudioTitle => 'Teste dein Audio';

  @override
  String get setupMicAllow => 'Mikrofon erlauben';

  @override
  String get setupMicAllowed => 'Mikrofon ist erlaubt.';

  @override
  String get setupMicText => 'NeoPBX braucht das Mikrofon für Anrufe. Ton wird nur während eines Anrufs gesendet.';

  @override
  String get setupNotificationsAllowed => 'Benachrichtigungen sind erlaubt.';

  @override
  String get setupNotificationsText =>
      'NeoPBX nutzt Benachrichtigungen für eingehende Anrufe, Nachrichten und Mailbox.';

  @override
  String get setupPlayTestSound => 'Testton abspielen';

  @override
  String get setupSkip => 'Überspringen';

  @override
  String get setupStart => 'Starten';

  @override
  String setupStep(String current, String total) {
    return 'Schritt $current von $total';
  }

  @override
  String get setupSystemText =>
      'Anrufe vom Wählfeld gehen über diese Telefonanlage. Weitere kannst du später in den Einstellungen hinzufügen.';

  @override
  String get setupSystemTitle => 'Wähle deine Telefonanlage';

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
  String get statusClear => 'Status zurücksetzen';

  @override
  String get statusCustomTime => 'Zeit wählen';

  @override
  String get statusDnd => 'Bitte nicht stören';

  @override
  String get statusDndDetail => 'Anrufe gehen auf die Mailbox';

  @override
  String get statusDuration1h => '1 Stunde';

  @override
  String get statusDuration2h => '2 Stunden';

  @override
  String get statusDuration30m => '30 Minuten';

  @override
  String get statusDuration4h => '4 Stunden';

  @override
  String get statusDuration8h => '8 Stunden';

  @override
  String get statusNoRingDetail => 'Anrufe klingeln nicht auf deinen Geräten';

  @override
  String get statusRevertTo => 'Danach zurück zu';

  @override
  String get statusSave => 'Speichern';

  @override
  String get statusTitle => 'Dein Status';

  @override
  String statusUntilShort(String time) {
    return 'bis $time';
  }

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
  String get voicemailEmptyText => 'Nachrichten für dich und die Mailboxen, die du abhören darfst, erscheinen hier.';

  @override
  String get voicemailEmptyTitle => 'Keine Nachrichten';
}
