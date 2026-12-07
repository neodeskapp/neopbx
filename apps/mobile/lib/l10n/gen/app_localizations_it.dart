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
  String get chatActionFailed => 'Non ha funzionato. Riprova.';

  @override
  String get chatAddMember => 'Aggiungi';

  @override
  String get chatAddPeople => 'Aggiungi persone';

  @override
  String get chatAttach => 'Allega file';

  @override
  String get chatAttachedFiles => 'File allegati';

  @override
  String get chatBackToList => 'Torna alle conversazioni';

  @override
  String get chatCameraUnavailable => 'Nessuna fotocamera disponibile su questo dispositivo.';

  @override
  String get chatCancelEdit => 'Annulla modifica';

  @override
  String get chatCancelReply => 'Annulla risposta';

  @override
  String get chatChooseFile => 'Scegli un file';

  @override
  String get chatChooseMembers => 'Scegli i membri';

  @override
  String get chatChoosePerson => 'Scegli una persona';

  @override
  String get chatChoosePhoto => 'Scegli una foto';

  @override
  String get chatClose => 'Segna come gestita';

  @override
  String get chatCloseText =>
      'Esce dagli elenchi aperti. Un nuovo messaggio della persona apre una nuova conversazione.';

  @override
  String chatCloseTitle(String title) {
    return 'Segnare $title come gestita?';
  }

  @override
  String get chatClosedDone => 'Conversazione segnata come gestita.';

  @override
  String get chatClosedNotice => 'Questa conversazione è stata gestita. Riaprila per rispondere.';

  @override
  String get chatContactOptedOut => 'Non vuole messaggi (STOP)';

  @override
  String get chatConversationActions => 'Azioni conversazione';

  @override
  String get chatConversations => 'Conversazioni';

  @override
  String get chatCopied => 'Copiato negli appunti';

  @override
  String get chatCopy => 'Copia';

  @override
  String get chatDayToday => 'Oggi';

  @override
  String get chatDayYesterday => 'Ieri';

  @override
  String get chatDelete => 'Elimina';

  @override
  String get chatDeleteMessage => 'Elimina messaggio';

  @override
  String get chatDeleteMessageText =>
      'Tutti nella conversazione vedono che un messaggio è stato eliminato. Il testo e i file vengono rimossi.';

  @override
  String get chatDeleteMessageTitle => 'Eliminare questo messaggio?';

  @override
  String get chatDeleteText => 'Tutti i messaggi e i file della conversazione vengono eliminati per tutti.';

  @override
  String chatDeleteTitle(String title) {
    return 'Eliminare $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Consegnato';

  @override
  String get chatDeliveryFailed => 'Non consegnato';

  @override
  String get chatDeliveryQueued => 'In attesa di invio';

  @override
  String get chatDeliverySent => 'Inviato';

  @override
  String get chatDepartment => 'Reparto';

  @override
  String get chatDepartmentConversation => 'Tutti nel reparto';

  @override
  String chatDraftPrefix(String text) {
    return 'Bozza: $text';
  }

  @override
  String get chatEdit => 'Modifica';

  @override
  String get chatEdited => 'modificato';

  @override
  String get chatEditing => 'Modifica del messaggio';

  @override
  String get chatEmptyText => 'Qui compaiono le chat con i colleghi e i messaggi dall’esterno.';

  @override
  String get chatEmptyTitle => 'Ancora nessuna conversazione';

  @override
  String get chatExtension => 'Interno';

  @override
  String get chatFileOpenFailed => 'Impossibile aprire il file.';

  @override
  String chatFileTooLarge(String max) {
    return 'Il file supera $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Questo tipo di file non è consentito.';

  @override
  String chatFilesCount(String count) {
    return 'File: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Al massimo $max file per messaggio.';
  }

  @override
  String get chatForbidden => 'Non hai il permesso per farlo.';

  @override
  String get chatGroupTitle => 'Nome del gruppo';

  @override
  String get chatLeave => 'Esci';

  @override
  String get chatLeaveText => 'Non vedrai più il gruppo e i suoi messaggi.';

  @override
  String chatLeaveTitle(String title) {
    return 'Uscire da $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Impossibile aprire il link.';

  @override
  String get chatLoadFailed => 'Impossibile caricare la chat.';

  @override
  String get chatLoadOlder => 'Carica messaggi precedenti';

  @override
  String get chatLoadingConversations => 'Caricamento conversazioni.';

  @override
  String get chatLoadingMembers => 'Caricamento membri.';

  @override
  String get chatLoadingMessages => 'Caricamento messaggi.';

  @override
  String get chatLoadingPeople => 'Caricamento persone.';

  @override
  String chatLost(String title) {
    return 'Non puoi più vedere la conversazione $title.';
  }

  @override
  String get chatMakeAdmin => 'Nomina amministratore';

  @override
  String get chatMakeMember => 'Imposta come membro';

  @override
  String get chatMakeOwner => 'Cedi il gruppo';

  @override
  String chatMemberActions(String name) {
    return 'Azioni per $name';
  }

  @override
  String get chatMembers => 'Membri';

  @override
  String chatMembersCount(String count) {
    return 'Membri: $count';
  }

  @override
  String get chatMembersFailed => 'Impossibile caricare i membri.';

  @override
  String chatMembersTitle(String title) {
    return 'Membri di $title';
  }

  @override
  String get chatMessageActions => 'Azioni messaggio';

  @override
  String get chatMessageDeleted => 'Questo messaggio è stato eliminato.';

  @override
  String chatMessageTo(String title) {
    return 'Messaggio a $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messaggi con $title';
  }

  @override
  String get chatMessagesMatching => 'Messaggi';

  @override
  String get chatMute => 'Silenzia';

  @override
  String get chatMuted => 'Silenziata. Ricevi avvisi solo quando un messaggio ti nomina.';

  @override
  String get chatNew => 'Nuova conversazione';

  @override
  String get chatNewDirect => 'Una persona';

  @override
  String get chatNewGroup => 'Un gruppo';

  @override
  String get chatNewKind => 'Conversazione con';

  @override
  String get chatNewMessage => 'Nuovo messaggio';

  @override
  String chatNewMessageFrom(String name) {
    return 'Nuovo messaggio da $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nuova conversazione';

  @override
  String get chatNoConversation => 'Nessuna conversazione aperta';

  @override
  String get chatNoConversationsFiltered => 'Nessuna conversazione corrisponde.';

  @override
  String get chatNoMembers => 'Nessun membro.';

  @override
  String get chatNoMessages => 'Nessun messaggio ancora. Scrivi il primo.';

  @override
  String get chatNoPeople => 'Non c\'è ancora nessuno con cui chattare.';

  @override
  String get chatNoPeopleFound => 'Nessuno corrisponde.';

  @override
  String get chatNoPermission => 'Non hai i permessi per farlo. Chiedi a un amministratore.';

  @override
  String get chatNoSmsNumbers => 'Nessuno dei tuoi numeri riceve ancora SMS.';

  @override
  String get chatNotificationChannel => 'Messaggi chat';

  @override
  String get chatNotificationReply => 'Rispondi';

  @override
  String get chatNotificationReplyHint => 'Scrivi una risposta';

  @override
  String get chatNumbersFailed => 'Impossibile caricare i numeri SMS.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'In attesa di connessione';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Apri';

  @override
  String get chatOpenFile => 'Apri file';

  @override
  String get chatPeopleFailed => 'Impossibile caricare le persone.';

  @override
  String chatPersonInfo(String name) {
    return 'Dettagli di $name';
  }

  @override
  String get chatPick => 'Scegli una conversazione dall’elenco.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Risposte rapide';

  @override
  String get chatReadOnlyNotice => 'Prendi in carico la conversazione per rispondere.';

  @override
  String chatRemoveFile(String name) {
    return 'Rimuovi $name';
  }

  @override
  String get chatRemoveMember => 'Rimuovi';

  @override
  String get chatRemoveMemberText => 'Non vedrà più il gruppo e i suoi messaggi.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get chatRename => 'Rinomina';

  @override
  String get chatRenameTitle => 'Rinomina il gruppo';

  @override
  String get chatReopen => 'Riapri';

  @override
  String get chatReply => 'Rispondi';

  @override
  String chatReplyingTo(String name) {
    return 'Risposta a $name';
  }

  @override
  String get chatRetry => 'Riprova';

  @override
  String get chatRoleAdmin => 'Amministratore';

  @override
  String get chatRoleMember => 'Membro';

  @override
  String get chatRoleOwner => 'Proprietario';

  @override
  String get chatSaveEdit => 'Salva';

  @override
  String get chatSaveFile => 'Salva file';

  @override
  String get chatSearchConversations => 'Cerca conversazioni';

  @override
  String get chatSearchPeople => 'Cerca persone';

  @override
  String get chatSeen => 'Visto';

  @override
  String get chatSend => 'Invia';

  @override
  String get chatSendFailed => 'Impossibile inviare il messaggio.';

  @override
  String get chatSending => 'Invio';

  @override
  String get chatShowAll => 'Tutte';

  @override
  String get chatShowClosed => 'Chiuse';

  @override
  String get chatShowExternal => 'Clienti';

  @override
  String get chatShowLabel => 'Mostra';

  @override
  String get chatShowMine => 'Mie';

  @override
  String get chatShowTeam => 'Team';

  @override
  String get chatShowWaiting => 'In attesa';

  @override
  String get chatSignedOut => 'Accedi di nuovo per leggere e inviare messaggi.';

  @override
  String get chatSmsFirstMessage => 'Primo messaggio';

  @override
  String get chatSmsFrom => 'Invia da';

  @override
  String get chatSmsTo => 'Al numero';

  @override
  String get chatSmsToHint => 'Come lo componi, ad esempio 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS a $number';
  }

  @override
  String get chatSomeone => 'Qualcuno';

  @override
  String get chatStart => 'Avvia';

  @override
  String get chatStartFailed => 'Impossibile avviare la conversazione.';

  @override
  String get chatStateActive => 'Presa in carico';

  @override
  String get chatStateClosed => 'Chiusa';

  @override
  String get chatStateWaiting => 'In attesa';

  @override
  String chatSystemClosed(String name) {
    return '$name ha segnato la conversazione come gestita.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Chiusa dopo $days giorni senza messaggi.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name vuole di nuovo ricevere messaggi.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name ha chiesto di non ricevere più messaggi.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name ha creato il gruppo $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name ha rinominato il gruppo in $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name ha aggiunto $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name ha lasciato il gruppo.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name ha rimosso $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name ha nominato $member amministratore.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name ha impostato $member come membro.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name ha ceduto il gruppo a $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name ha riaperto la conversazione.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name ha preso in carico la conversazione.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name ha rimandato la conversazione a $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name ha ceduto la conversazione a $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Prendi in carico';

  @override
  String get chatTakePhoto => 'Scatta una foto';

  @override
  String chatTakenBy(String name) {
    return 'con $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Il messaggio supera $max caratteri.';
  }

  @override
  String get chatTranscriptHint => 'Lascia vuoto per non inviare email.';

  @override
  String get chatTranscriptTo => 'Invia trascrizione via email a';

  @override
  String get chatTransfer => 'Cedi';

  @override
  String chatTransferBack(String name) {
    return 'Torna a $name, dove la prende il primo che risponde';
  }

  @override
  String get chatTransferFailed => 'Impossibile cedere la conversazione.';

  @override
  String chatTransferTitle(String title) {
    return 'Cedi $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Persone che scrivono: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name sta scrivendo.';
  }

  @override
  String get chatUnmute => 'Riattiva notifiche';

  @override
  String get chatUploadFailed => 'Impossibile caricare il file.';

  @override
  String chatUploading(String percent) {
    return 'Caricamento, $percent%';
  }

  @override
  String get chatWriteMessage => 'Scrivi un messaggio';

  @override
  String get chatYou => 'Tu';

  @override
  String chatYouNamed(String name) {
    return '$name (tu)';
  }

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
  String get voicemailEmptyText => 'Qui compaiono i messaggi per te e le caselle che puoi ascoltare.';

  @override
  String get voicemailEmptyTitle => 'Nessun messaggio';
}
