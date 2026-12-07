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
  String get addErrorCertificate =>
      'Il certificato di questo indirizzo non è valido, quindi l’app non si collega.';

  @override
  String get addErrorEmpty => 'Digita prima l’indirizzo.';

  @override
  String get addErrorHttp => 'L’app si collega solo tramite https.';

  @override
  String get addErrorInvalid =>
      'Questo non è un indirizzo. Scrivilo come pbx.example.com.';

  @override
  String get addErrorNetwork =>
      'L’indirizzo non è raggiungibile. Controllalo e controlla la connessione.';

  @override
  String get addErrorNotNeopbx => 'Nessun NeoPBX risponde a questo indirizzo.';

  @override
  String get addText =>
      'Digita l’indirizzo del tuo centralino. Il tuo amministratore può dirtelo.';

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
  String get callReplyBusy =>
      'Sono in un’altra chiamata. Lascia un messaggio, per favore.';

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
  String get callWeakNote =>
      'Connessione debole: la tua rete sta perdendo audio';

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
  String get chatEmptyText =>
      'Qui compaiono le chat con i colleghi e i messaggi dall’esterno.';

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
  String get commonNobodyMatches => 'Nessuno corrisponde.';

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
  String get recentEmptyText =>
      'Qui compaiono le chiamate che fai e ricevi su qualsiasi tuo dispositivo.';

  @override
  String get recentEmptyTitle => 'Ancora nessuna chiamata';

  @override
  String get recentOpenDialPad => 'Apri il tastierino';

  @override
  String get record => 'Registra';

  @override
  String get recoveryCode => 'Codice di recupero';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsClose => 'Chiudi le impostazioni';

  @override
  String get settingsGallery => 'Galleria dei componenti';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsLicences => 'Licenze';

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
  String get settingsSameAsPhone => 'Come il telefono';

  @override
  String get settingsSignInAgain => 'Accedi di nuovo';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String settingsVersion(String version) {
    return 'Versione $version';
  }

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
  String get statusAvailableDetail =>
      'Le chiamate squillano su tutti i tuoi dispositivi';

  @override
  String get statusAway => 'Assente';

  @override
  String get statusAwayDetail =>
      'Le chiamate squillano ancora, il team vede che sei assente';

  @override
  String statusChange(String status) {
    return 'Il tuo stato: $status. Cambia stato';
  }

  @override
  String get statusDnd => 'Non disturbare';

  @override
  String get statusDndDetail => 'Le chiamate vanno in segreteria';

  @override
  String get statusTitle => 'Il tuo stato';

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
  String get voicemailEmptyText =>
      'Qui compaiono i messaggi per te e le caselle che puoi ascoltare.';

  @override
  String get voicemailEmptyTitle => 'Nessun messaggio';
}
