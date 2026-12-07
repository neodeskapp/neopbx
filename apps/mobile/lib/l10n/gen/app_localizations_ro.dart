// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get addAddress => 'Adresă';

  @override
  String get addChecking => 'Se verifică adresa';

  @override
  String get addErrorCertificate => 'Certificatul acestei adrese nu este valid, așa că aplicația nu se conectează.';

  @override
  String get addErrorEmpty => 'Scrie mai întâi adresa.';

  @override
  String get addErrorHttp => 'Aplicația se conectează doar prin https.';

  @override
  String get addErrorInvalid => 'Aceasta nu este o adresă. Scrie-o ca pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adresa nu poate fi accesată. Verifică adresa și conexiunea.';

  @override
  String get addErrorNotNeopbx => 'Niciun NeoPBX nu răspunde la această adresă.';

  @override
  String get addText => 'Scrie adresa centralei tale telefonice. Administratorul ți-o poate spune.';

  @override
  String get answer => 'Răspunde';

  @override
  String get askFirst => 'Întreabă întâi';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Înapoi la apel';

  @override
  String get barSettings => 'Setări';

  @override
  String barSystem(String name) {
    return 'Centrală telefonică: $name. Schimbă';
  }

  @override
  String get call => 'Sună';

  @override
  String get callAddNow => 'Adaugă la apel';

  @override
  String get callAddPerson => 'Adaugă o persoană';

  @override
  String get callAddTitle => 'Adaugă o persoană la apel';

  @override
  String callCalledYou(String number) {
    return 'Te-a sunat de la $number';
  }

  @override
  String get callControls => 'Comenzile apelului';

  @override
  String get callFindColleague => 'Caută un coleg';

  @override
  String get callGood => 'Conexiune bună';

  @override
  String get callHangUp => 'Închide';

  @override
  String callHeldRow(String name) {
    return '$name, în așteptare. Treci la acest apel';
  }

  @override
  String get callHereNow => 'Acest apel este acum aici';

  @override
  String get callHoldAnswer => 'Pune în așteptare și răspunde';

  @override
  String callIncomingFrom(String name) {
    return 'Apel de intrare de la $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Intrare pe $line';
  }

  @override
  String get callJoin => 'Unește';

  @override
  String get callMicOpen => 'Deschide setările telefonului';

  @override
  String get callMicText =>
      'NeoPBX are nevoie de microfon ca să facă și să primească apeluri. Activează Microfon pentru NeoPBX în setările telefonului, apoi revino.';

  @override
  String get callMicTitle => 'Permite microfonul';

  @override
  String get callMove => 'Mută acest apel';

  @override
  String get callMoveBack => 'Mută înapoi pe acest telefon';

  @override
  String get callMoveCall => 'Mută apelul';

  @override
  String get callNoise => 'Reducerea zgomotului';

  @override
  String callNowOn(String device) {
    return 'Acum pe $device';
  }

  @override
  String callOnHold(String time) {
    return 'În așteptare $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Pe $line de la $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Se reconectează, $seconds s';
  }

  @override
  String get callReply => 'Răspunde cu un mesaj';

  @override
  String get callReplyBusy => 'Sunt în alt apel. Te rog lasă un mesaj.';

  @override
  String get callReplyChat => 'Îmi poți trimite un mesaj pe chat?';

  @override
  String get callReplyLater => 'Te sun înapoi în câteva minute.';

  @override
  String get callReplyOwn => 'Sau scrie propriul mesaj';

  @override
  String get callReplySend => 'Trimite și respinge';

  @override
  String callReplyTitle(String name) {
    return 'Răspunde lui $name';
  }

  @override
  String get callResume => 'Reia';

  @override
  String get callSecondCall => 'Al doilea apel';

  @override
  String get callSendNow => 'Transferă acum';

  @override
  String get callSendVoicemail => 'Trimite la mesageria vocală';

  @override
  String get callSwap => 'Comută';

  @override
  String get callTonesSent => 'Tonuri trimise';

  @override
  String get callTransfer => 'Transferă';

  @override
  String callTransferTitle(String name) {
    return 'Transferă pe $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Conexiune slabă';

  @override
  String get callWeakDelay => 'Conexiune slabă: vocea ta ajunge cu întârziere';

  @override
  String get callWeakNote => 'Conexiune slabă: rețeaua ta pierde sunet';

  @override
  String callWith(String name) {
    return 'Apel cu $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Ai sunat la $number';
  }

  @override
  String get cancel => 'Anulează';

  @override
  String get chatActionFailed => 'Nu a funcționat. Încearcă din nou.';

  @override
  String get chatAddMember => 'Adaugă';

  @override
  String get chatAddPeople => 'Adaugă persoane';

  @override
  String get chatAttach => 'Atașează fișiere';

  @override
  String get chatAttachedFiles => 'Fișiere atașate';

  @override
  String get chatBackToList => 'Înapoi la conversații';

  @override
  String get chatCameraUnavailable => 'Nu există o cameră disponibilă pe acest dispozitiv.';

  @override
  String get chatCancelEdit => 'Oprește editarea';

  @override
  String get chatCancelReply => 'Anulează răspunsul';

  @override
  String get chatChooseFile => 'Alege un fișier';

  @override
  String get chatChooseMembers => 'Alege membrii';

  @override
  String get chatChoosePerson => 'Alege o persoană';

  @override
  String get chatChoosePhoto => 'Alege o fotografie';

  @override
  String get chatClose => 'Marchează ca rezolvată';

  @override
  String get chatCloseText => 'Dispare din listele deschise. Un mesaj nou de la persoană pornește o conversație nouă.';

  @override
  String chatCloseTitle(String title) {
    return 'Marchezi $title ca rezolvată?';
  }

  @override
  String get chatClosedDone => 'Conversația a fost marcată ca rezolvată.';

  @override
  String get chatClosedNotice => 'Această conversație este rezolvată. Redeschide-o pentru a răspunde.';

  @override
  String get chatContactOptedOut => 'Nu dorește mesaje (STOP)';

  @override
  String get chatConversationActions => 'Acțiuni conversație';

  @override
  String get chatConversations => 'Conversații';

  @override
  String get chatCopied => 'Copiat în clipboard';

  @override
  String get chatCopy => 'Copiază';

  @override
  String get chatDayToday => 'Astăzi';

  @override
  String get chatDayYesterday => 'Ieri';

  @override
  String get chatDelete => 'Șterge';

  @override
  String get chatDeleteMessage => 'Șterge mesajul';

  @override
  String get chatDeleteMessageText =>
      'Toți din conversație văd că un mesaj a fost șters. Textul și fișierele lui dispar.';

  @override
  String get chatDeleteMessageTitle => 'Ștergi acest mesaj?';

  @override
  String get chatDeleteText => 'Toate mesajele și fișierele conversației sunt șterse pentru toată lumea.';

  @override
  String chatDeleteTitle(String title) {
    return 'Ștergi $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Livrat';

  @override
  String get chatDeliveryFailed => 'Nelivrat';

  @override
  String get chatDeliveryQueued => 'În așteptare pentru trimitere';

  @override
  String get chatDeliverySent => 'Trimis';

  @override
  String get chatDepartment => 'Departament';

  @override
  String get chatDepartmentConversation => 'Toți din departament';

  @override
  String chatDraftPrefix(String text) {
    return 'Ciornă: $text';
  }

  @override
  String get chatEdit => 'Editează';

  @override
  String get chatEdited => 'modificat';

  @override
  String get chatEditing => 'Editezi mesajul tău';

  @override
  String get chatEmptyText => 'Chaturile cu colegii și mesajele din afară apar aici.';

  @override
  String get chatEmptyTitle => 'Încă nu sunt conversații';

  @override
  String get chatExtension => 'Interior';

  @override
  String get chatFileOpenFailed => 'Fișierul nu a putut fi deschis.';

  @override
  String chatFileTooLarge(String max) {
    return 'Fișierul depășește $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Acest tip de fișier nu este permis.';

  @override
  String chatFilesCount(String count) {
    return 'Fișiere: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Cel mult $max fișiere per mesaj.';
  }

  @override
  String get chatForbidden => 'Nu ai permisiunea pentru aceasta.';

  @override
  String get chatGroupTitle => 'Numele grupului';

  @override
  String get chatLeave => 'Părăsește';

  @override
  String get chatLeaveText => 'Nu vei mai vedea grupul și mesajele lui.';

  @override
  String chatLeaveTitle(String title) {
    return 'Părăsești $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Linkul nu a putut fi deschis.';

  @override
  String get chatLoadFailed => 'Chatul nu a putut fi încărcat.';

  @override
  String get chatLoadOlder => 'Încarcă mesaje mai vechi';

  @override
  String get chatLoadingConversations => 'Se încarcă conversațiile.';

  @override
  String get chatLoadingMembers => 'Se încarcă membrii.';

  @override
  String get chatLoadingMessages => 'Se încarcă mesajele.';

  @override
  String get chatLoadingPeople => 'Se încarcă persoanele.';

  @override
  String chatLost(String title) {
    return 'Nu mai vezi conversația $title.';
  }

  @override
  String get chatMakeAdmin => 'Fă administrator';

  @override
  String get chatMakeMember => 'Fă membru';

  @override
  String get chatMakeOwner => 'Predă grupul';

  @override
  String chatMemberActions(String name) {
    return 'Acțiuni pentru $name';
  }

  @override
  String get chatMembers => 'Membri';

  @override
  String chatMembersCount(String count) {
    return 'Membri: $count';
  }

  @override
  String get chatMembersFailed => 'Membrii nu au putut fi încărcați.';

  @override
  String chatMembersTitle(String title) {
    return 'Membrii grupului $title';
  }

  @override
  String get chatMessageActions => 'Acțiuni mesaj';

  @override
  String get chatMessageDeleted => 'Acest mesaj a fost șters.';

  @override
  String chatMessageTo(String title) {
    return 'Mesaj către $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Mesaje cu $title';
  }

  @override
  String get chatMessagesMatching => 'Mesaje';

  @override
  String get chatMute => 'Dezactivează sunetul';

  @override
  String get chatMuted => 'Sunet oprit. Primești notificare doar când un mesaj te menționează.';

  @override
  String get chatNew => 'Conversație nouă';

  @override
  String get chatNewDirect => 'O persoană';

  @override
  String get chatNewGroup => 'Un grup';

  @override
  String get chatNewKind => 'Conversație cu';

  @override
  String get chatNewMessage => 'Mesaj nou';

  @override
  String chatNewMessageFrom(String name) {
    return 'Mesaj nou de la $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Conversație nouă';

  @override
  String get chatNoConversation => 'Nicio conversație deschisă';

  @override
  String get chatNoConversationsFiltered => 'Nicio conversație nu se potrivește.';

  @override
  String get chatNoMembers => 'Fără membri.';

  @override
  String get chatNoMessages => 'Nu există mesaje încă. Scrie primul mesaj.';

  @override
  String get chatNoPeople => 'Nu există încă nimeni cu care poți discuta.';

  @override
  String get chatNoPeopleFound => 'Nimeni nu se potrivește.';

  @override
  String get chatNoPermission => 'Nu aveți permisiunea să faceți acest lucru. Cereți-o unui administrator.';

  @override
  String get chatNoSmsNumbers => 'Niciunul dintre numerele tale nu primește încă SMS.';

  @override
  String get chatNotificationChannel => 'Mesaje de chat';

  @override
  String get chatNotificationReply => 'Răspunde';

  @override
  String get chatNotificationReplyHint => 'Scrie un răspuns';

  @override
  String get chatNumbersFailed => 'Numerele SMS nu au putut fi încărcate.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Se așteaptă conexiunea';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Deschide';

  @override
  String get chatOpenFile => 'Deschide fișierul';

  @override
  String get chatPeopleFailed => 'Persoanele nu au putut fi încărcate.';

  @override
  String chatPersonInfo(String name) {
    return 'Detalii pentru $name';
  }

  @override
  String get chatPick => 'Alege o conversație din listă.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Răspunsuri rapide';

  @override
  String get chatReadOnlyNotice => 'Preia conversația pentru a răspunde.';

  @override
  String chatRemoveFile(String name) {
    return 'Elimină $name';
  }

  @override
  String get chatRemoveMember => 'Elimină';

  @override
  String get chatRemoveMemberText => 'Nu va mai vedea grupul și mesajele lui.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Elimini $name?';
  }

  @override
  String get chatRename => 'Redenumește';

  @override
  String get chatRenameTitle => 'Redenumește grupul';

  @override
  String get chatReopen => 'Redeschide';

  @override
  String get chatReply => 'Răspunde';

  @override
  String chatReplyingTo(String name) {
    return 'Răspuns la $name';
  }

  @override
  String get chatRetry => 'Încearcă din nou';

  @override
  String get chatRoleAdmin => 'Administrator';

  @override
  String get chatRoleMember => 'Membru';

  @override
  String get chatRoleOwner => 'Proprietar';

  @override
  String get chatSaveEdit => 'Salvează';

  @override
  String get chatSaveFile => 'Salvează fișierul';

  @override
  String get chatSearchConversations => 'Caută conversații';

  @override
  String get chatSearchPeople => 'Caută persoane';

  @override
  String get chatSeen => 'Văzut';

  @override
  String get chatSend => 'Trimite';

  @override
  String get chatSendFailed => 'Mesajul nu a putut fi trimis.';

  @override
  String get chatSending => 'Se trimite';

  @override
  String get chatShowAll => 'Toate';

  @override
  String get chatShowClosed => 'Încheiate';

  @override
  String get chatShowExternal => 'Clienți';

  @override
  String get chatShowLabel => 'Afișează';

  @override
  String get chatShowMine => 'Ale mele';

  @override
  String get chatShowTeam => 'Echipă';

  @override
  String get chatShowWaiting => 'În așteptare';

  @override
  String get chatSignedOut => 'Autentifică-te din nou pentru a citi și trimite mesaje.';

  @override
  String get chatSmsFirstMessage => 'Primul mesaj';

  @override
  String get chatSmsFrom => 'Trimite de pe';

  @override
  String get chatSmsTo => 'Către numărul';

  @override
  String get chatSmsToHint => 'Așa cum îl formezi, de exemplu 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS către $number';
  }

  @override
  String get chatSomeone => 'Cineva';

  @override
  String get chatStart => 'Pornește';

  @override
  String get chatStartFailed => 'Conversația nu a putut fi pornită.';

  @override
  String get chatStateActive => 'Preluată';

  @override
  String get chatStateClosed => 'Încheiată';

  @override
  String get chatStateWaiting => 'În așteptare';

  @override
  String chatSystemClosed(String name) {
    return '$name a marcat conversația ca rezolvată.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Închisă după $days zile fără mesaj.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name dorește din nou mesaje.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name a cerut să nu mai primească mesaje.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name a creat grupul $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name a redenumit grupul în $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name l-a adăugat pe $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name a părăsit grupul.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name l-a eliminat pe $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name l-a făcut administrator pe $member.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name l-a făcut membru pe $member.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name a predat grupul lui $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name a redeschis conversația.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name a preluat conversația.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name a trimis conversația înapoi la $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name a predat conversația lui $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Preia';

  @override
  String get chatTakePhoto => 'Fă o fotografie';

  @override
  String chatTakenBy(String name) {
    return 'la $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Mesajul are mai mult de $max caractere.';
  }

  @override
  String get chatTranscriptHint => 'Lasă gol pentru a nu trimite e-mail.';

  @override
  String get chatTranscriptTo => 'Trimite transcrierea prin e-mail la';

  @override
  String get chatTransfer => 'Predă';

  @override
  String chatTransferBack(String name) {
    return 'Înapoi la $name, unde primul care răspunde o preia';
  }

  @override
  String get chatTransferFailed => 'Conversația nu a putut fi predată.';

  @override
  String chatTransferTitle(String title) {
    return 'Predă $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Persoane care scriu: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name scrie.';
  }

  @override
  String get chatUnmute => 'Activează sunetul';

  @override
  String get chatUploadFailed => 'Fișierul nu a putut fi încărcat.';

  @override
  String chatUploading(String percent) {
    return 'Se încarcă, $percent%';
  }

  @override
  String get chatWriteMessage => 'Scrie un mesaj';

  @override
  String get chatYou => 'Tu';

  @override
  String chatYouNamed(String name) {
    return '$name (tu)';
  }

  @override
  String get close => 'Închide';

  @override
  String get commonBack => 'Înapoi';

  @override
  String get commonContinue => 'Continuă';

  @override
  String get commonCopied => 'Copiat în clipboard';

  @override
  String get commonDone => 'Gata';

  @override
  String get commonNobodyMatches => 'Nu se potrivește nimeni.';

  @override
  String get commonRefresh => 'Reîmprospătează';

  @override
  String get commonRetry => 'Încercați din nou';

  @override
  String get commonToday => 'Azi';

  @override
  String get commonYesterday => 'Ieri';

  @override
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Acasă';

  @override
  String get contactKindMobile => 'Mobil';

  @override
  String get contactKindOther => 'Altul';

  @override
  String get contactKindWork => 'Serviciu';

  @override
  String get decline => 'Respinge';

  @override
  String get deleteLabel => 'Șterge';

  @override
  String dialCallAgain(String name, String number) {
    return 'Sună din nou pe $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Sună pe $name';
  }

  @override
  String get dialErase => 'Șterge ultimul caracter';

  @override
  String dialExtension(String number) {
    return 'Interior $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Sună, completează $name';
  }

  @override
  String get dialHash => 'Diez';

  @override
  String get dialNothingTyped => 'Nimic scris';

  @override
  String get dialPad => 'Tastatură de apelare';

  @override
  String get dialPlaceholder => 'Scrie un nume sau un număr';

  @override
  String get dialPlus => 'Adaugă semnul plus';

  @override
  String get dialStar => 'Stea';

  @override
  String get hold => 'Așteptare';

  @override
  String get keypad => 'Tastatură';

  @override
  String get microphone => 'Microfon';

  @override
  String get mute => 'Fără sunet';

  @override
  String get password => 'Parolă';

  @override
  String get queuesActionFailed => 'Nu a funcționat. Încearcă din nou.';

  @override
  String get queuesEndBreak => 'Încheie pauza';

  @override
  String get queuesLogInAll => 'Conectează peste tot';

  @override
  String get queuesLogOutAll => 'Deconectează peste tot';

  @override
  String get queuesLoggedIn => 'Conectat';

  @override
  String queuesLoggedInTo(String name) {
    return 'Conectat la $name';
  }

  @override
  String get queuesMineFailed => 'Cozile tale nu au putut fi încărcate.';

  @override
  String get queuesOnBreakSince => 'În pauză din';

  @override
  String get queuesStateAvailable => 'Liber';

  @override
  String get queuesStateBusy => 'În apel';

  @override
  String get queuesStateLoggedOut => 'Deconectat';

  @override
  String get queuesStateOnBreak => 'În pauză';

  @override
  String get queuesStateRinging => 'Sună';

  @override
  String get queuesStateWrapUp => 'Post-apel';

  @override
  String get queuesTakeBreak => 'Ia o pauză';

  @override
  String get queuesTitle => 'Cozile mele';

  @override
  String get readOnlyPage => 'Puteți vedea această pagină, dar nu o puteți modifica.';

  @override
  String get recentAddContact => 'Adaugă la contacte';

  @override
  String get recentAll => 'Toate';

  @override
  String get recentCallBack => 'Sună înapoi';

  @override
  String get recentContactsDenied => 'Permite accesul la contacte în setările telefonului pentru a salva acest număr.';

  @override
  String get recentCopyNumber => 'Copiază numărul';

  @override
  String get recentDetailFailed => 'Detaliile apelului nu au putut fi încărcate.';

  @override
  String get recentEarpiece => 'Cască';

  @override
  String get recentElsewhere => 'Preluat de altcineva';

  @override
  String get recentEmptyIncoming => 'Niciun apel primit.';

  @override
  String get recentEmptyMissed => 'Niciun apel pierdut.';

  @override
  String get recentEmptyOutgoing => 'Niciun apel efectuat.';

  @override
  String get recentEmptyText =>
      'Apelurile pe care le faci și le primești pe oricare dintre dispozitivele tale apar aici.';

  @override
  String get recentEmptyTitle => 'Încă nu sunt apeluri';

  @override
  String get recentFactCall => 'Apel';

  @override
  String get recentFactDevice => 'Dispozitiv';

  @override
  String get recentFactLength => 'Durată';

  @override
  String get recentFactLine => 'Linie';

  @override
  String get recentFactQuality => 'Calitate';

  @override
  String get recentFactQueue => 'Coadă';

  @override
  String get recentFactWhen => 'Când';

  @override
  String get recentHiddenNumber => 'Număr ascuns';

  @override
  String get recentIncoming => 'Primit';

  @override
  String recentKindIncoming(String number) {
    return 'Primit, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Primit pe $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Pierdut, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Efectuat, $number';
  }

  @override
  String get recentLoadFailed => 'Apelurile nu au putut fi încărcate.';

  @override
  String get recentLoadMore => 'Încarcă mai multe';

  @override
  String get recentMissed => 'Pierdut';

  @override
  String get recentNoExtension => 'Contul tău nu are încă o extensie.';

  @override
  String get recentOpenDialPad => 'Deschide tastatura';

  @override
  String get recentOutgoing => 'Efectuat';

  @override
  String get recentPause => 'Pauză';

  @override
  String get recentPlay => 'Redă';

  @override
  String get recentPlayerFailed => 'Sunetul nu a putut fi redat.';

  @override
  String get recentPosition => 'Poziție';

  @override
  String get recentRecordingForbidden => 'Nu poți asculta înregistrări pe acest server.';

  @override
  String get recentRecordingProcessing => 'Înregistrarea este în curs de pregătire.';

  @override
  String get recentRecordingTitle => 'Înregistrare';

  @override
  String get recentSavedContact => 'Salvat în contacte';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Vorbitor $channel';
  }

  @override
  String get recentSummaryTitle => 'Rezumat';

  @override
  String get recentTranscribe => 'Transcrie';

  @override
  String get recentTranscriptLoadFailed => 'Transcrierea nu a putut fi încărcată.';

  @override
  String get recentTranscriptNone => 'Nu există transcriere.';

  @override
  String get recentTranscriptPending => 'Transcrierea se face acum.';

  @override
  String get recentTranscriptSilent => 'Nimeni nu a vorbit.';

  @override
  String get recentTranscriptTitle => 'Transcriere';

  @override
  String get record => 'Înregistrează';

  @override
  String get recoveryCode => 'Cod de recuperare';

  @override
  String get refresh => 'Reîmprospătează';

  @override
  String get retry => 'Reîncearcă';

  @override
  String get save => 'Salvează';

  @override
  String get settingsAbout => 'Despre';

  @override
  String get settingsAppearance => 'Aspect';

  @override
  String get settingsClose => 'Închide setările';

  @override
  String get settingsGallery => 'Galeria de componente';

  @override
  String get settingsLanguage => 'Limbă';

  @override
  String get settingsLicences => 'Licențe';

  @override
  String get settingsRemove => 'Elimină de pe acest telefon';

  @override
  String get settingsRemoveText =>
      'Aplicația se deconectează și uită această centrală. O poți adăuga din nou mai târziu.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Elimini $name?';
  }

  @override
  String get settingsSameAsPhone => 'La fel ca telefonul';

  @override
  String get settingsSignInAgain => 'Conectează-te din nou';

  @override
  String get settingsTitle => 'Setări';

  @override
  String settingsVersion(String version) {
    return 'Versiunea $version';
  }

  @override
  String get signIn => 'Conectare';

  @override
  String get signInCode => 'Cod';

  @override
  String get signInCodeText =>
      'Deschide aplicația de autentificare și introdu cele șase cifre pe care le arată pentru această centrală.';

  @override
  String get signInCodeTitle => 'Introdu codul';

  @override
  String get signInErrorUnknown => 'Ceva nu a mers. Încearcă din nou.';

  @override
  String get signInMustEnrol =>
      'Centrala ta cere mai întâi un al doilea factor. Configurează-l în consola web, apoi conectează-te aici.';

  @override
  String get signInOtherAddress => 'Folosește altă adresă';

  @override
  String signInProvider(String name) {
    return 'Conectează-te cu $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Conectarea prin $name nu s-a încheiat.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Această centrală nu poate încă conecta aplicația prin $name. Conectează-te cu parola sau întreabă administratorul.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Conectează-te la $name';
  }

  @override
  String get signInUseAppCode => 'Folosește codul din aplicație';

  @override
  String get signInUseRecovery => 'Folosește un cod de recuperare';

  @override
  String get signOut => 'Deconectare';

  @override
  String get speaker => 'Difuzor';

  @override
  String get speechMakeTranscript => 'Transcrie';

  @override
  String get speechMakeTranscriptAgain => 'Transcrie din nou';

  @override
  String get speechSummaryPending => 'Rezumatul se scrie acum.';

  @override
  String get speechSummaryTitle => 'Rezumat';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Nicio transcriere: $reason';
  }

  @override
  String get speechTranscriptPending => 'Transcrierea se face acum.';

  @override
  String get speechTranscriptSilent => 'Nimeni nu a vorbit.';

  @override
  String get speechTranscriptTitle => 'Transcriere';

  @override
  String get statusActive => 'Activ';

  @override
  String get statusAvailable => 'Disponibil';

  @override
  String get statusAvailableDetail => 'Apelurile sună pe toate dispozitivele tale';

  @override
  String get statusAway => 'Plecat';

  @override
  String get statusAwayDetail => 'Apelurile încă sună, echipa vede că ești plecat';

  @override
  String statusChange(String status) {
    return 'Starea ta: $status. Schimbă starea';
  }

  @override
  String get statusDnd => 'Nu deranja';

  @override
  String get statusDndDetail => 'Apelurile merg la mesageria vocală';

  @override
  String get statusTitle => 'Starea ta';

  @override
  String get stop => 'Oprește';

  @override
  String get systemsAdd => 'Adaugă o centrală telefonică';

  @override
  String systemsDetail(String name, String number) {
    return '$name, interior $number';
  }

  @override
  String get systemsHeading => 'Centrale telefonice';

  @override
  String get systemsSignedOut => 'Deconectat';

  @override
  String get systemsTitle => 'Centrală telefonică';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recente';

  @override
  String tabsRecentCount(String count) {
    return 'Recente ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Recente, $count pierdute';
  }

  @override
  String get tabsTeam => 'Echipă';

  @override
  String get tabsVoicemail => 'Mesagerie vocală';

  @override
  String get teamAllDepartments => 'Toate departamentele';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Departament';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, extensia $number';
  }

  @override
  String get teamEmptyText => 'Colegii tăi și starea lor apar aici.';

  @override
  String get teamEmptyTitle => 'Niciun coleg de afișat';

  @override
  String get teamEveryone => 'Toți';

  @override
  String teamExtensionLine(String number) {
    return 'Extensia $number';
  }

  @override
  String get teamFavourite => 'Favorit';

  @override
  String get teamFavouriteFailed => 'Favoritul nu a putut fi salvat. Încearcă din nou.';

  @override
  String get teamFavourites => 'Favorite';

  @override
  String get teamFavouritesOnly => 'Arată doar favoritele';

  @override
  String get teamLoadFailed => 'Colegii nu au putut fi încărcați.';

  @override
  String get teamNobodyMatches => 'Nimeni din echipă nu se potrivește.';

  @override
  String get teamNumbers => 'Numere';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'În apel';

  @override
  String get teamPresenceOnHold => 'În așteptare';

  @override
  String get teamPresenceRinging => 'Sună';

  @override
  String get teamQueueBreak => 'În pauză';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, nimeni nu așteaptă';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count în așteptare';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active din $total active';
  }

  @override
  String get teamSearch => 'Caută în echipă';

  @override
  String get teamStatusCustom1 => 'Prânz';

  @override
  String get teamStatusCustom2 => 'Deplasare';

  @override
  String get teamStatusNote => 'Stare';

  @override
  String get themeDark => 'Întunecat';

  @override
  String get themeLight => 'Luminos';

  @override
  String get today => 'Azi';

  @override
  String get undo => 'Anulați';

  @override
  String get username => 'Nume de utilizator';

  @override
  String get voicemailAccessDenied => 'Nu ai permisiunea să vezi sau să modifici această căsuță vocală.';

  @override
  String get voicemailActionFailed => 'Nu a mers. Încearcă din nou.';

  @override
  String get voicemailActiveGreeting => 'Mesaj de întâmpinare activ';

  @override
  String get voicemailAudioFailed => 'Înregistrarea nu a putut fi redată. Încearcă din nou.';

  @override
  String get voicemailAudioOutput => 'Ieșire audio';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Ieșire audio: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Oprită: apelanții nu pot lăsa mesaje';

  @override
  String get voicemailBoxPicker => 'Căsuță';

  @override
  String get voicemailCallBack => 'Sună înapoi';

  @override
  String get voicemailChatUnavailable => 'Nu s-a putut deschide chatul cu acest coleg.';

  @override
  String get voicemailColCaller => 'Apelant';

  @override
  String get voicemailColLength => 'Durată';

  @override
  String get voicemailColReceived => 'Primit';

  @override
  String get voicemailDelete => 'Șterge mesajul';

  @override
  String get voicemailDeletedDone => 'Mesajul a fost șters.';

  @override
  String get voicemailDeliveryAttach => 'Un e-mail cu înregistrarea';

  @override
  String get voicemailDeliveryAttachDelete => 'Un e-mail cu înregistrarea, apoi ștergerea ei';

  @override
  String get voicemailDeliveryNone => 'Fără e-mail';

  @override
  String get voicemailDeliveryNotify => 'Un e-mail cu un link';

  @override
  String get voicemailEarpiece => 'Difuzor ureche';

  @override
  String get voicemailEmptyFiltered => 'Niciun mesaj nu se potrivește filtrului.';

  @override
  String get voicemailEmptyText => 'Mesajele pentru tine și căsuțele pe care le poți asculta apar aici.';

  @override
  String get voicemailEmptyTitle => 'Niciun mesaj';

  @override
  String get voicemailFilterAll => 'Toate';

  @override
  String get voicemailFilterHeard => 'Ascultate';

  @override
  String get voicemailFilterNew => 'Noi';

  @override
  String get voicemailForward => 'Redirecționează';

  @override
  String get voicemailForwardHint => 'Căsuța primește o copie; aceasta păstrează mesajul.';

  @override
  String get voicemailForwardPick => 'Alege o căsuță';

  @override
  String get voicemailForwardTitle => 'Redirecționează mesajul';

  @override
  String voicemailForwardedDone(String box) {
    return 'O copie a ajuns la $box.';
  }

  @override
  String get voicemailGreetingBusy => 'În apel';

  @override
  String get voicemailGreetingBusyHint => 'Se aude cât ești într-un alt apel.';

  @override
  String get voicemailGreetingByPhone => 'Înregistrat la telefon';

  @override
  String get voicemailGreetingDefault => 'Mesaj implicit';

  @override
  String get voicemailGreetingDelete => 'Șterge salutul';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Ștergi salutul $greeting? Se aude din nou mesajul implicit.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Ștergi acest salut?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Salutul $greeting a fost șters.';
  }

  @override
  String get voicemailGreetingName => 'Numele tău';

  @override
  String get voicemailGreetingNameHint => 'Spus în mesajul implicit în locul numărului.';

  @override
  String get voicemailGreetingTemporary => 'Temporar';

  @override
  String get voicemailGreetingTemporaryHint => 'Se aude în locul celorlalte cât este pornit, de exemplu în concediu.';

  @override
  String get voicemailGreetingUnavailable => 'Indisponibil';

  @override
  String get voicemailGreetingUnavailableHint => 'Se aude când nimeni nu răspunde sau niciun telefon nu este online.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Salutul $greeting a fost salvat.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Încărcat';

  @override
  String get voicemailGreetingsFailed => 'Saluturile nu au putut fi încărcate.';

  @override
  String get voicemailGreetingsIntro =>
      'Apelanții aud un salut înainte de ton. Fără unul al tău se aude mesajul implicit.';

  @override
  String get voicemailGroupAdmin => 'Căsuță';

  @override
  String get voicemailGroupMenu => 'Meniu de acces';

  @override
  String get voicemailGroupMenuDesc =>
      'Formează *97 pe un telefon sau sună din exterior și introdu căsuța și PIN-ul ei.';

  @override
  String get voicemailGroupTemporary => 'Salut temporar';

  @override
  String get voicemailHeadphones => 'Căști';

  @override
  String get voicemailLanguageDe => 'Germană';

  @override
  String get voicemailLanguageDefault => 'Ca departamentul';

  @override
  String get voicemailLanguageEn => 'Engleză';

  @override
  String get voicemailListFailed => 'Mesajele nu au putut fi încărcate.';

  @override
  String get voicemailListen => 'Ascultă';

  @override
  String get voicemailLoadFailed => 'Căsuțele tale nu au putut fi încărcate.';

  @override
  String get voicemailLoadMore => 'Arată mai multe';

  @override
  String get voicemailLockedUntil => 'Blocată după PIN-uri greșite până la';

  @override
  String get voicemailMailAddressInvalid => 'Introdu o adresă de e-mail validă sau lasă câmpul gol.';

  @override
  String get voicemailMarkHeard => 'Marchează ca ascultat';

  @override
  String get voicemailMarkNew => 'Marchează ca nou';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX are nevoie de microfon pentru a înregistra un mesaj de întâmpinare. Activează microfonul pentru NeoPBX în setările telefonului, apoi încearcă din nou.';

  @override
  String voicemailNewCount(String count) {
    return '$count noi';
  }

  @override
  String get voicemailNoBox => 'Contul tău nu are interior, deci nu are căsuță.';

  @override
  String get voicemailNoForwardTargets => 'Nu există altă căsuță vocală disponibilă pentru redirecționare.';

  @override
  String get voicemailPause => 'Pauză';

  @override
  String get voicemailPinAgain => 'Același PIN încă o dată';

  @override
  String get voicemailPinChange => 'Schimbă PIN-ul…';

  @override
  String get voicemailPinChoose => 'Alege un PIN…';

  @override
  String get voicemailPinInvalid => 'Introdu între 4 și 12 cifre.';

  @override
  String get voicemailPinMismatch => 'Cele două PIN-uri nu sunt la fel.';

  @override
  String get voicemailPinNew => 'PIN nou';

  @override
  String get voicemailPinRules =>
      'Doar cifre, cel puțin patru. Cifrele repetate, șirurile ca 1234 și numărul interiorului sunt refuzate.';

  @override
  String get voicemailPinSave => 'Salvează PIN-ul';

  @override
  String get voicemailPinSaved => 'PIN-ul a fost salvat.';

  @override
  String get voicemailPinSetHelp => 'Căsuța are un PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Fără PIN căsuța se deschide doar de pe telefoanele ei.';

  @override
  String get voicemailPlay => 'Redă';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Viteză de redare: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Înregistrează din nou';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Înregistrează $greeting';
  }

  @override
  String get voicemailRecording => 'Se înregistrează';

  @override
  String get voicemailScrubPosition => 'Poziție în mesaj';

  @override
  String get voicemailSelectMessage => 'Selectează un mesaj pentru a-l asculta și a citi transcrierea.';

  @override
  String get voicemailSetDelivery => 'E-mail despre mesaje noi';

  @override
  String get voicemailSetDeliveryHelp => 'Merge la adresa de mai jos, altfel la adresa contului.';

  @override
  String get voicemailSetEnabled => 'Apelanții pot lăsa mesaje';

  @override
  String get voicemailSetEnabledHelp => 'Oprit: nimeni nu ajunge la căsuță și indicatorul de mesaje rămâne stins.';

  @override
  String get voicemailSetLanguage => 'Limba mesajelor vocale';

  @override
  String get voicemailSetLanguageHelp => 'Ce aud apelanții și meniul de acces.';

  @override
  String get voicemailSetLocked => 'Blocare';

  @override
  String get voicemailSetMailAddress => 'Adresă de e-mail';

  @override
  String get voicemailSetMailAddressHelp => 'Gol: adresa contului tău.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Spune cine a sunat înainte de mesaj';

  @override
  String get voicemailSetPlayReceivedAt => 'Spune când a sosit mesajul';

  @override
  String get voicemailSetSkipPin => 'Fără PIN de pe telefoanele mele';

  @override
  String get voicemailSetSkipPinHelp => '*97 pe unul dintre dispozitivele tale deschide căsuța imediat.';

  @override
  String get voicemailSetTakeUnanswered => 'Preia apelurile la care nu răspunde nimeni';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Când nicio regulă de redirecționare nu preia un apel nepreluat, ocupat sau fără telefon, ajunge aici.';

  @override
  String get voicemailSetTemporary => 'Redă salutul temporar';

  @override
  String get voicemailSetTemporaryHelp => 'Apelanții îl aud în locul celorlalte saluturi.';

  @override
  String get voicemailSetTemporaryMissing => 'Înregistrează sau încarcă mai întâi un salut temporar.';

  @override
  String get voicemailSettingsSaved => 'Setările căsuței vocale au fost salvate.';

  @override
  String get voicemailStateHeard => 'Ascultat';

  @override
  String get voicemailStateNew => 'Nou';

  @override
  String get voicemailTabGreetings => 'Saluturi';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Mesagerie vocală, $count noi';
  }

  @override
  String get voicemailTabSettings => 'Setări';

  @override
  String get voicemailUnknownCaller => 'Apelant necunoscut';

  @override
  String get voicemailUnlock => 'Încheie blocarea';

  @override
  String get voicemailUnlocked => 'Blocarea s-a încheiat.';

  @override
  String get yesterday => 'Ieri';
}
