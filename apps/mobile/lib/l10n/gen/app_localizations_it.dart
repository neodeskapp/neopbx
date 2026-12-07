// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get addAddress => 'Indirizzo';

  @override
  String get addChecking => 'Verifica dell’indirizzo';

  @override
  String get addErrorCertificate => 'Il certificato di questo indirizzo non è valido, quindi l’app non si collega.';

  @override
  String get addErrorEmpty => 'Digita prima l’indirizzo.';

  @override
  String get addErrorHttp => 'L’app si collega solo tramite https.';

  @override
  String get addErrorInvalid => 'Questo non è un indirizzo. Scrivilo come pbx.example.com.';

  @override
  String get addErrorNetwork => 'L’indirizzo non è raggiungibile. Controllalo e controlla la connessione.';

  @override
  String get addErrorNotNeopbx => 'Nessun NeoPBX risponde a questo indirizzo.';

  @override
  String get addText => 'Digita l’indirizzo del tuo centralino. Il tuo amministratore può dirtelo.';

  @override
  String get answer => 'Rispondi';

  @override
  String get askFirst => 'Chiedi prima';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Torna alla chiamata';

  @override
  String get barSettings => 'Impostazioni';

  @override
  String barSystem(String name) {
    return 'Centralino: $name. Cambia';
  }

  @override
  String get call => 'Chiama';

  @override
  String get callAddNow => 'Aggiungi alla chiamata';

  @override
  String get callAddPerson => 'Aggiungi persona';

  @override
  String get callAddTitle => 'Aggiungi una persona alla chiamata';

  @override
  String callCalledYou(String number) {
    return 'Ti ha chiamato da $number';
  }

  @override
  String get callControls => 'Comandi della chiamata';

  @override
  String get callFindColleague => 'Cerca un collega';

  @override
  String get callGood => 'Buona connessione';

  @override
  String get callHangUp => 'Riaggancia';

  @override
  String callHeldRow(String name) {
    return '$name, in attesa. Passa a questa chiamata';
  }

  @override
  String get callHereNow => 'Questa chiamata ora è qui';

  @override
  String get callHoldAnswer => 'Metti in attesa e rispondi';

  @override
  String callIncomingFrom(String name) {
    return 'Chiamata in arrivo da $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'In arrivo su $line';
  }

  @override
  String get callJoin => 'Unisci';

  @override
  String get callMicOpen => 'Apri le impostazioni del telefono';

  @override
  String get callMicText =>
      'NeoPBX ha bisogno del microfono per fare e ricevere chiamate. Attiva Microfono per NeoPBX nelle impostazioni del telefono, poi torna qui.';

  @override
  String get callMicTitle => 'Consenti il microfono';

  @override
  String get callMove => 'Sposta questa chiamata';

  @override
  String get callMoveBack => 'Riporta su questo telefono';

  @override
  String get callMoveCall => 'Sposta la chiamata';

  @override
  String get callNoise => 'Riduzione del rumore';

  @override
  String callNowOn(String device) {
    return 'Ora su $device';
  }

  @override
  String callOnHold(String time) {
    return 'In attesa $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Su $line da $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Riconnessione, $seconds s';
  }

  @override
  String get callReply => 'Rispondi con un messaggio';

  @override
  String get callReplyBusy => 'Sono in un’altra chiamata. Lascia un messaggio, per favore.';

  @override
  String get callReplyChat => 'Puoi mandarmi un messaggio in chat?';

  @override
  String get callReplyLater => 'Ti richiamo tra qualche minuto.';

  @override
  String get callReplyOwn => 'Oppure scrivi tu';

  @override
  String get callReplySend => 'Invia e rifiuta';

  @override
  String callReplyTitle(String name) {
    return 'Rispondi a $name';
  }

  @override
  String get callResume => 'Riprendi';

  @override
  String get callSecondCall => 'Seconda chiamata';

  @override
  String get callSendNow => 'Trasferisci ora';

  @override
  String get callSendVoicemail => 'Invia in segreteria';

  @override
  String get callSwap => 'Alterna';

  @override
  String get callTonesSent => 'Toni inviati';

  @override
  String get callTransfer => 'Trasferisci';

  @override
  String callTransferTitle(String name) {
    return 'Trasferisci $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Connessione debole';

  @override
  String get callWeakNote => 'Connessione debole: la tua rete sta perdendo audio';

  @override
  String callWith(String name) {
    return 'Chiamata con $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Hai chiamato $number';
  }

  @override
  String get cancel => 'Annulla';

  @override
  String get chatEmptyText => 'Qui compaiono le chat con i colleghi e i messaggi dall’esterno.';

  @override
  String get chatEmptyTitle => 'Ancora nessuna conversazione';

  @override
  String get close => 'Chiudi';

  @override
  String get commonBack => 'Indietro';

  @override
  String get commonContinue => 'Continua';

  @override
  String get commonDone => 'Fatto';

  @override
  String get commonLoading => 'Caricamento...';

  @override
  String get commonNobodyMatches => 'Nessuno corrisponde.';

  @override
  String get commonNone => 'Nessuno';

  @override
  String get commonOff => 'Disattivo';

  @override
  String get commonOn => 'Attivo';

  @override
  String get commonReadOnlyPage => 'Puoi vedere questa pagina, ma non modificarla.';

  @override
  String get commonRefresh => 'Aggiorna';

  @override
  String get commonRetry => 'Riprova';

  @override
  String get dayFriday => 'Venerdì';

  @override
  String get dayMonday => 'Lunedì';

  @override
  String get daySaturday => 'Sabato';

  @override
  String get daySunday => 'Domenica';

  @override
  String get dayThursday => 'Giovedì';

  @override
  String get dayTuesday => 'Martedì';

  @override
  String get dayWednesday => 'Mercoledì';

  @override
  String get decline => 'Rifiuta';

  @override
  String dialCallAgain(String name, String number) {
    return 'Richiama $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Chiama $name';
  }

  @override
  String get dialErase => 'Cancella l’ultimo carattere';

  @override
  String dialExtension(String number) {
    return 'Interno $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Chiama, inserisce $name';
  }

  @override
  String get dialHash => 'Cancelletto';

  @override
  String get dialNothingTyped => 'Niente digitato';

  @override
  String get dialPad => 'Tastierino';

  @override
  String get dialPlaceholder => 'Digita un nome o un numero';

  @override
  String get dialPlus => 'Aggiungi un segno più';

  @override
  String get dialStar => 'Asterisco';

  @override
  String get errorNetwork => 'Impossibile raggiungere il server. Controlla la connessione e riprova.';

  @override
  String get errorNoPermission => 'Non hai i permessi per farlo. Chiedi a un amministratore.';

  @override
  String get errorTryAgain => 'Riprova';

  @override
  String forwardingAllCallers(String when) {
    return '$when: tutti i chiamanti';
  }

  @override
  String get forwardingAllCallersShort => 'Tutti i chiamanti';

  @override
  String get forwardingBoxUnknown => 'Una casella che non puoi vedere';

  @override
  String get forwardingBusyNow => 'Occupato';

  @override
  String get forwardingCallerPattern => 'Chiamanti';

  @override
  String get forwardingCallerPatternHint =>
      'Un numero, un interno, anonymous, o cifre con * all\'inizio o alla fine. Vuoto per tutti i chiamanti.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Chiamanti: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Scegli una casella';

  @override
  String get forwardingChooseExtension => 'Scegli un interno';

  @override
  String get forwardingColDays => 'Giorni';

  @override
  String get forwardingDaysEvery => 'Ogni giorno';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, dalle $from alle $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Da lunedì a venerdì';

  @override
  String get forwardingDaysWeekend => 'Fine settimana';

  @override
  String get forwardingDid => 'Numero chiamato';

  @override
  String get forwardingDidHint => 'Solo le chiamate a questo numero. Vuoto per tutte le chiamate.';

  @override
  String forwardingDidLine(String number) {
    return 'A $number';
  }

  @override
  String get forwardingDndNote =>
      'Non disturbare non fa squillare nessun dispositivo. Le chiamate vanno dove dicono le regole qui sotto, o terminano.';

  @override
  String get forwardingDuration => 'Per quanto tempo';

  @override
  String get forwardingDurationHint => 'Dopo questo tempo lo stato torna a quello precedente.';

  @override
  String get forwardingDurationNone => 'Finché non lo cambio';

  @override
  String get forwardingExceptionAdd => 'Aggiungi eccezione';

  @override
  String get forwardingExceptionAddTitle => 'Aggiungi eccezione';

  @override
  String get forwardingExceptionDelete => 'Elimina';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Eliminare l\'eccezione $name? Le sue chiamate seguono di nuovo le regole dello stato.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Elimina eccezione';

  @override
  String get forwardingExceptionDeleted => 'Eccezione eliminata.';

  @override
  String get forwardingExceptionDestination => 'Dove vanno le chiamate';

  @override
  String get forwardingExceptionEdit => 'Modifica';

  @override
  String get forwardingExceptionEditTitle => 'Modifica eccezione';

  @override
  String get forwardingExceptionName => 'Nome';

  @override
  String get forwardingExceptionNameHint => 'Per ritrovarla, ad esempio Ufficio di Amburgo.';

  @override
  String get forwardingExceptionSave => 'Salva eccezione';

  @override
  String get forwardingExceptionSaved => 'Eccezione salvata.';

  @override
  String get forwardingExceptionUnnamed => 'Senza nome';

  @override
  String get forwardingExceptionsEmpty => 'Nessuna eccezione. Ogni chiamata segue le regole dello stato.';

  @override
  String get forwardingExceptionsNote =>
      'Le eccezioni vengono prima delle regole dello stato, in questo ordine. La prima che corrisponde a chiamante, numero e ora prende la chiamata.';

  @override
  String get forwardingExceptionsTitle => 'Eccezioni';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: chiamanti esterni';
  }

  @override
  String get forwardingFrom => 'Dalle';

  @override
  String get forwardingHoursInvalid => 'Inserisci entrambi gli orari, o nessuno, e due orari diversi.';

  @override
  String get forwardingHoursNote =>
      'Senza giorni vale ogni giorno. Senza orari vale l\'intera giornata. Gli orari sono nel fuso del reparto.';

  @override
  String get forwardingHoursTitle => 'Giorni e orari';

  @override
  String get forwardingIgnoreRingGroups => 'Escludimi dalle chiamate ai gruppi di squillo';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: chiamanti di questo centralino';
  }

  @override
  String get forwardingLoadFailed => 'Non è stato possibile caricare.';

  @override
  String get forwardingMessage => 'Messaggio';

  @override
  String get forwardingMessageHint => 'Gli altri lo vedono accanto al tuo stato, ad esempio Di ritorno alle 14.';

  @override
  String get forwardingMobileConfirm => 'Accetta le chiamate sul cellulare con 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Il cellulare sente un tono e prende la chiamata con 1. Se risponde la segreteria del cellulare, la chiamata conta come senza risposta.';

  @override
  String get forwardingMobileNumber => 'Numero di cellulare';

  @override
  String get forwardingMobileNumberHint =>
      'Il numero che chiama Il mio cellulare. La chiamata esce come una che fai tu, con il tuo blocco chiamate.';

  @override
  String get forwardingMobileTitle => 'Il mio cellulare';

  @override
  String get forwardingMultipleCalls => 'Accetta altre chiamate durante una chiamata';

  @override
  String get forwardingMultipleCallsHint =>
      'Disattivato: mentre sei in chiamata, le nuove chiamate seguono la regola di occupato.';

  @override
  String get forwardingNameCustom1 => 'Nome del primo stato personale';

  @override
  String get forwardingNameCustom2 => 'Nome del secondo stato personale';

  @override
  String get forwardingNamesNote => 'I tuoi nomi per i due stati personali. Vuoto usa il nome del centralino.';

  @override
  String get forwardingNamesTitle => 'Nomi degli stati';

  @override
  String get forwardingNoExtension =>
      'Il tuo account non ha un interno, quindi né stato né inoltro. Chiedine uno a un amministratore.';

  @override
  String get forwardingPush => 'Avvisa le app delle chiamate in arrivo';

  @override
  String get forwardingQueues => 'Code';

  @override
  String get forwardingQueuesHint => 'Cosa fa questo stato con i tuoi accessi alle code.';

  @override
  String get forwardingQueuesKeep => 'Lasciali come sono';

  @override
  String get forwardingQueuesLogIn => 'Accedi alle mie code';

  @override
  String get forwardingQueuesLogOut => 'Esci dalle mie code';

  @override
  String get forwardingRingDevices => 'Fai squillare i miei dispositivi';

  @override
  String get forwardingRingDevicesHint => 'Disattivato, ogni chiamata va subito alla regola senza risposta.';

  @override
  String get forwardingRingMobile => 'Fai squillare anche il mio cellulare';

  @override
  String get forwardingRingMobileHint => 'Serve un numero di cellulare qui sotto.';

  @override
  String get forwardingRingSeconds => 'Tempo di squillo in secondi';

  @override
  String get forwardingRingSecondsHint =>
      'Quanto squillano i dispositivi prima che una chiamata conti come senza risposta. 0 usa il tempo dell\'interno.';

  @override
  String get forwardingRingSecondsInvalid => 'Il tempo di squillo è 0 o da 5 a 600 secondi.';

  @override
  String get forwardingRulesNote =>
      'Scegli uno stato e indica dove vanno le sue chiamate. I chiamanti di questo centralino e quelli esterni possono andare in posti diversi.';

  @override
  String get forwardingRulesTitle => 'Inoltro per stato';

  @override
  String get forwardingSameForAll => 'Uguale per tutti i chiamanti';

  @override
  String get forwardingSave => 'Salva inoltro';

  @override
  String get forwardingSaveFailed => 'Non è stato possibile salvare l\'inoltro.';

  @override
  String get forwardingSaved => 'Inoltro salvato.';

  @override
  String get forwardingSendTo => 'Invia le chiamate a';

  @override
  String get forwardingStatusCustom1 => 'Pausa pranzo';

  @override
  String get forwardingStatusCustom2 => 'Trasferta';

  @override
  String get forwardingTargetBusy => 'Segnale di occupato';

  @override
  String get forwardingTargetExtension => 'Un altro interno';

  @override
  String get forwardingTargetExternal => 'Numero esterno';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'A una regola di $status manca l\'interno o il numero.';
  }

  @override
  String get forwardingTargetMissing => 'Scegli un interno o inserisci un numero.';

  @override
  String get forwardingTargetMyMobile => 'Il mio cellulare';

  @override
  String get forwardingTargetNone => 'Da nessuna parte, termina la chiamata';

  @override
  String get forwardingTargetVoicemail => 'Segreteria';

  @override
  String get forwardingTo => 'Alle';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Fino al $at, poi $status';
  }

  @override
  String get forwardingWhenBusy => 'Se occupato';

  @override
  String get forwardingWhenBusyHint => 'Quando non accetti altre chiamate o ne rifiuti una.';

  @override
  String get forwardingWhenNoAnswer => 'Se nessuno risponde';

  @override
  String get forwardingWhenNoAnswerHint => 'Dopo il tempo di squillo, o subito se nessun dispositivo squilla.';

  @override
  String get forwardingWhenUnregistered => 'Se nessun dispositivo è connesso';

  @override
  String get forwardingWhenUnregisteredHint => 'Quando nessuno dei tuoi telefoni, app o telefoni web è connesso.';

  @override
  String get hold => 'Attesa';

  @override
  String get keypad => 'Tastiera';

  @override
  String get microphone => 'Microfono';

  @override
  String get mute => 'Muto';

  @override
  String get password => 'Password';

  @override
  String get recentEmptyText => 'Qui compaiono le chiamate che fai e ricevi su qualsiasi tuo dispositivo.';

  @override
  String get recentEmptyTitle => 'Ancora nessuna chiamata';

  @override
  String get recentOpenDialPad => 'Apri il tastierino';

  @override
  String get record => 'Registra';

  @override
  String get recoveryCode => 'Codice di recupero';

  @override
  String get sessionsEmpty => 'Nessuna sessione.';

  @override
  String get sessionsEnd => 'Chiudi';

  @override
  String get sessionsEndFailed => 'Impossibile chiudere la sessione.';

  @override
  String sessionsLastSeen(String time) {
    return 'Ultima attività: $time';
  }

  @override
  String get sessionsLoadFailed => 'Impossibile caricare le sessioni.';

  @override
  String get sessionsOwnNote => 'Dove il tuo account ha ora un accesso attivo.';

  @override
  String get sessionsSignOutEverywhere => 'Esci ovunque…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Ogni sessione del tuo account termina, anche questa. Poi accedi di nuovo.';

  @override
  String sessionsStartedAt(String date) {
    return 'Accesso $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Accesso $date da $ip';
  }

  @override
  String get sessionsTitle => 'Sessioni';

  @override
  String get sessionsUnknownDevice => 'Browser sconosciuto';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get settingsAllowNotifications => 'Consenti le notifiche';

  @override
  String get settingsAppLock => 'Blocco app';

  @override
  String get settingsAppLock15m => '15 minuti';

  @override
  String get settingsAppLock1m => '1 minuto';

  @override
  String get settingsAppLock30m => '30 minuti';

  @override
  String get settingsAppLock5m => '5 minuti';

  @override
  String get settingsAppLockAfter => 'Blocca dopo';

  @override
  String get settingsAppLockHint =>
      'Blocca l’apertura dell’app con impronta digitale, riconoscimento facciale o blocco schermo del telefono e nasconde i contenuti nel selettore app. Le chiamate in arrivo e le notifiche continuano a essere mostrate.';

  @override
  String get settingsAppLockImmediately => 'Subito';

  @override
  String get settingsAppLockUnavailable =>
      'Configura prima impronta digitale, riconoscimento facciale o blocco schermo nelle impostazioni del telefono.';

  @override
  String get settingsAppLockedReason => 'Sblocca NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX è bloccato';

  @override
  String get settingsAppUnlock => 'Sblocca';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsCallWaiting => 'Avviso di chiamata';

  @override
  String get settingsCallWaitingHint => 'Consenti a una seconda chiamata di squillare durante una chiamata.';

  @override
  String get settingsCalls => 'Chiamate';

  @override
  String get settingsClose => 'Chiudi le impostazioni';

  @override
  String get settingsDefaultRoute => 'Uscita audio predefinita';

  @override
  String get settingsDeviceOffline => 'Non in linea';

  @override
  String get settingsDeviceOnline => 'In linea';

  @override
  String get settingsDevicesEmpty => 'Nessun dispositivo registrato.';

  @override
  String get settingsDevicesHeading => 'Dispositivi registrati';

  @override
  String get settingsDevicesNoPermission =>
      'Solo gli amministratori possono visualizzare i dispositivi di questo centralino.';

  @override
  String get settingsDiagnostics => 'Salva diagnostica';

  @override
  String get settingsDiagnosticsFailed => 'Impossibile salvare il file di diagnostica.';

  @override
  String get settingsDiagnosticsHint => 'Scrive un file senza token, numeri di telefono o nomi.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostica salvata in $path.';
  }

  @override
  String get settingsForwarding => 'Deviazione chiamate';

  @override
  String get settingsForwardingTitle => 'Stato e deviazione';

  @override
  String get settingsGallery => 'Galleria dei componenti';

  @override
  String get settingsInputLevel => 'Livello di ingresso';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLicences => 'Licenze';

  @override
  String get settingsLicencesNotices => 'Avvisi di terze parti';

  @override
  String get settingsLicencesPackages => 'Pacchetti';

  @override
  String get settingsMoveDown => 'Sposta in basso';

  @override
  String get settingsMoveUp => 'Sposta in alto';

  @override
  String get settingsNoiseDefault => 'Riduzione del rumore predefinita';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsNotifyCalls => 'Chiamate in arrivo';

  @override
  String get settingsNotifyCallsHint => 'Sempre attivo per non perdere nessuna chiamata.';

  @override
  String get settingsNotifyMessages => 'Messaggi';

  @override
  String get settingsNotifyMissed => 'Chiamate perse';

  @override
  String get settingsNotifyPermissionOff => 'Le notifiche sono disattivate nelle impostazioni del telefono.';

  @override
  String get settingsNotifyVoicemail => 'Segreteria';

  @override
  String get settingsOpenPhoneSettings => 'Apri impostazioni del telefono';

  @override
  String get settingsPermissionDefault => 'Non ancora chiesto';

  @override
  String get settingsPermissionDenied => 'Bloccate';

  @override
  String get settingsPermissionGranted => 'Consentite';

  @override
  String get settingsPhoneCallList => 'Mostra le chiamate nella cronologia del telefono';

  @override
  String get settingsPhoneSystemActive => 'Il tastierino chiama da qui';

  @override
  String get settingsPhoneSystemName => 'Nome su questo telefono';

  @override
  String get settingsPhoneSystemRename => 'Rinomina';

  @override
  String get settingsPhoneSystemRenameTitle => 'Rinomina centralino';

  @override
  String get settingsPlayTone => 'Riproduci la suoneria';

  @override
  String get settingsRemove => 'Rimuovi da questo telefono';

  @override
  String get settingsRemoveText =>
      'L’app si disconnette e dimentica questo centralino. Puoi aggiungerlo di nuovo più tardi.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get settingsRingTone => 'Suoneria';

  @override
  String get settingsRingToneSystem => 'Predefinita del telefono';

  @override
  String get settingsRouteBluetooth => 'Bluetooth o auricolare';

  @override
  String get settingsRouteEarpiece => 'Telefono';

  @override
  String get settingsRouteSpeaker => 'Altoparlante';

  @override
  String get settingsRunSetup => 'Esegui di nuovo la configurazione';

  @override
  String get settingsSameAsPhone => 'Come il telefono';

  @override
  String get settingsSecurity => 'Sicurezza';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versione non disponibile';
  }

  @override
  String get settingsSessionsAndDevices => 'Sessioni e dispositivi';

  @override
  String get settingsSessionsThisPhone => 'Questo telefono';

  @override
  String get settingsSignInAgain => 'Accedi di nuovo';

  @override
  String get settingsSignOutPhone => 'Disconnetti da questo telefono';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Non riceverai più chiamate da $name su questo telefono finché non accedi di nuovo.';
  }

  @override
  String get settingsStopTest => 'Ferma';

  @override
  String get settingsTestMic => 'Prova il microfono';

  @override
  String get settingsTestSpeaker => 'Riproduci un tono di prova';

  @override
  String get settingsTextSize => 'Dimensione testo';

  @override
  String get settingsTextSizeHint => 'Segue l’impostazione della dimensione del testo del telefono.';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsToneBright => 'Vivace';

  @override
  String get settingsToneChord => 'Accordo';

  @override
  String get settingsToneClassic => 'Classica';

  @override
  String get settingsToneSoft => 'Morbida';

  @override
  String settingsVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get settingsVibration => 'Vibrazione';

  @override
  String get setupAudioText => 'Di’ qualcosa. La barra si muove quando il microfono ti sente.';

  @override
  String get setupAudioTitle => 'Prova l’audio';

  @override
  String get setupMicAllow => 'Consenti microfono';

  @override
  String get setupMicAllowed => 'Microfono consentito.';

  @override
  String get setupMicText =>
      'NeoPBX ha bisogno del microfono per fare e ricevere chiamate. L’audio viene inviato solo durante una chiamata.';

  @override
  String get setupNotificationsAllowed => 'Notifiche consentite.';

  @override
  String get setupNotificationsText =>
      'NeoPBX usa le notifiche per avvisarti di chiamate in arrivo, messaggi e segreteria.';

  @override
  String get setupPlayTestSound => 'Riproduci un suono di prova';

  @override
  String get setupSkip => 'Salta';

  @override
  String get setupStart => 'Inizia';

  @override
  String setupStep(String current, String total) {
    return 'Passaggio $current di $total';
  }

  @override
  String get setupSystemText =>
      'Le chiamate dal tastierino passano da questo centralino. Puoi aggiungerne un altro più tardi nelle Impostazioni.';

  @override
  String get setupSystemTitle => 'Scegli il tuo centralino';

  @override
  String get signIn => 'Accedi';

  @override
  String get signInCode => 'Codice';

  @override
  String get signInCodeText =>
      'Apri l’app di autenticazione e inserisci le sei cifre che mostra per questo centralino.';

  @override
  String get signInCodeTitle => 'Inserisci il codice';

  @override
  String get signInErrorUnknown => 'Qualcosa è andato storto. Riprova.';

  @override
  String get signInMustEnrol =>
      'Il tuo centralino chiede prima un secondo fattore. Configuralo nella console web, poi accedi qui.';

  @override
  String get signInOtherAddress => 'Usa un altro indirizzo';

  @override
  String signInProvider(String name) {
    return 'Accedi con $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'L’accesso tramite $name non si è concluso.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Questo centralino non può ancora far accedere l’app tramite $name. Accedi con la password o chiedi al tuo amministratore.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Accedi a $name';
  }

  @override
  String get signInUseAppCode => 'Usa il codice dell’app';

  @override
  String get signInUseRecovery => 'Usa un codice di recupero';

  @override
  String get signOut => 'Esci';

  @override
  String get speaker => 'Altoparlante';

  @override
  String get statusAvailable => 'Disponibile';

  @override
  String get statusAvailableDetail => 'Le chiamate squillano su tutti i tuoi dispositivi';

  @override
  String get statusAway => 'Assente';

  @override
  String get statusAwayDetail => 'Le chiamate squillano ancora, il team vede che sei assente';

  @override
  String statusChange(String status) {
    return 'Il tuo stato: $status. Cambia stato';
  }

  @override
  String get statusClear => 'Cancella stato';

  @override
  String get statusCustomTime => 'Scegli un orario';

  @override
  String get statusDnd => 'Non disturbare';

  @override
  String get statusDndDetail => 'Le chiamate vanno in segreteria';

  @override
  String get statusDuration1h => '1 ora';

  @override
  String get statusDuration2h => '2 ore';

  @override
  String get statusDuration30m => '30 minuti';

  @override
  String get statusDuration4h => '4 ore';

  @override
  String get statusDuration8h => '8 ore';

  @override
  String get statusNoRingDetail => 'Le chiamate non squillano sui tuoi dispositivi';

  @override
  String get statusRevertTo => 'Poi torna a';

  @override
  String get statusSave => 'Salva';

  @override
  String get statusTitle => 'Il tuo stato';

  @override
  String statusUntilShort(String time) {
    return 'fino alle $time';
  }

  @override
  String get systemsAdd => 'Aggiungi un centralino';

  @override
  String systemsDetail(String name, String number) {
    return '$name, interno $number';
  }

  @override
  String get systemsHeading => 'Centralini';

  @override
  String get systemsSignedOut => 'Disconnesso';

  @override
  String get systemsTitle => 'Centralino';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recenti';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Segreteria';

  @override
  String get teamEmptyText => 'Qui compaiono i tuoi colleghi e il loro stato.';

  @override
  String get teamEmptyTitle => 'Nessun collega da mostrare';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get username => 'Nome utente';

  @override
  String get voicemailEmptyText => 'Qui compaiono i messaggi per te e le caselle che puoi ascoltare.';

  @override
  String get voicemailEmptyTitle => 'Nessun messaggio';
}
