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
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'Atașează fișiere';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'Nu există o cameră disponibilă pe acest dispozitiv.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'Alege un fișier';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'Alege o fotografie';

  @override
  String get chatClose => 'Mark dealt with';

  @override
  String get chatCloseText => 'It leaves the open lists. A new message of the person starts a new conversation.';

  @override
  String chatCloseTitle(String title) {
    return 'Mark $title dealt with?';
  }

  @override
  String get chatClosedDone => 'The conversation was marked dealt with.';

  @override
  String get chatClosedNotice => 'This conversation was dealt with. Open it again to answer.';

  @override
  String get chatContactOptedOut => 'Does not want messages (STOP)';

  @override
  String get chatConversationActions => 'Conversation actions';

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
  String get chatDeleteMessage => 'Delete message';

  @override
  String get chatDeleteMessageText =>
      'Everyone in the conversation sees that a message was deleted. Its text and files are gone.';

  @override
  String get chatDeleteMessageTitle => 'Delete this message?';

  @override
  String get chatDeleteText => 'Every message and file of the conversation is deleted for everyone.';

  @override
  String chatDeleteTitle(String title) {
    return 'Delete $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Livrat';

  @override
  String get chatDeliveryFailed => 'Nelivrat';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'Trimis';

  @override
  String get chatDepartment => 'Departament';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'Ciornă: $text';
  }

  @override
  String get chatEdit => 'Editează';

  @override
  String get chatEdited => 'modificat';

  @override
  String get chatEditing => 'Editing your message';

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
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Cel mult $max fișiere per mesaj.';
  }

  @override
  String get chatForbidden => 'Nu ai permisiunea pentru aceasta.';

  @override
  String get chatGroupTitle => 'Name of the group';

  @override
  String get chatLeave => 'Leave';

  @override
  String get chatLeaveText => 'You no longer see the group and its messages.';

  @override
  String chatLeaveTitle(String title) {
    return 'Leave $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Linkul nu a putut fi deschis.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'Încarcă mesaje mai vechi';

  @override
  String get chatLoadingConversations => 'Loading conversations.';

  @override
  String get chatLoadingMembers => 'Loading members.';

  @override
  String get chatLoadingMessages => 'Loading messages.';

  @override
  String get chatLoadingPeople => 'Loading people.';

  @override
  String chatLost(String title) {
    return 'You no longer see the conversation $title.';
  }

  @override
  String get chatMakeAdmin => 'Make admin';

  @override
  String get chatMakeMember => 'Make member';

  @override
  String get chatMakeOwner => 'Hand the group on';

  @override
  String chatMemberActions(String name) {
    return 'Actions for $name';
  }

  @override
  String get chatMembers => 'Membri';

  @override
  String chatMembersCount(String count) {
    return 'Members: $count';
  }

  @override
  String get chatMembersFailed => 'The members could not be loaded.';

  @override
  String chatMembersTitle(String title) {
    return 'Members of $title';
  }

  @override
  String get chatMessageActions => 'Message actions';

  @override
  String get chatMessageDeleted => 'Acest mesaj a fost șters.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'Mesaje';

  @override
  String get chatMute => 'Dezactivează sunetul';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'Conversație nouă';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'Mesaj nou';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Conversație nouă';

  @override
  String get chatNoConversation => 'No conversation open';

  @override
  String get chatNoConversationsFiltered => 'No conversation matches.';

  @override
  String get chatNoMembers => 'No members.';

  @override
  String get chatNoMessages => 'No messages yet. Write the first one.';

  @override
  String get chatNoPeople => 'There is nobody you can chat with yet.';

  @override
  String get chatNoPeopleFound => 'Nobody matches.';

  @override
  String get chatNoSmsNumbers => 'No number of yours takes SMS yet.';

  @override
  String get chatNotificationChannel => 'Mesaje de chat';

  @override
  String get chatNotificationReply => 'Răspunde';

  @override
  String get chatNotificationReplyHint => 'Scrie un răspuns';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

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
  String get chatPeopleFailed => 'The people could not be loaded.';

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
  String get chatReadOnlyNotice => 'Take the conversation to answer.';

  @override
  String chatRemoveFile(String name) {
    return 'Remove $name';
  }

  @override
  String get chatRemoveMember => 'Remove';

  @override
  String get chatRemoveMemberText => 'They no longer see the group and its messages.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get chatRename => 'Rename';

  @override
  String get chatRenameTitle => 'Rename the group';

  @override
  String get chatReopen => 'Redeschide';

  @override
  String get chatReply => 'Răspunde';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'Încearcă din nou';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'Salvează fișierul';

  @override
  String get chatSearchConversations => 'Caută conversații';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'Văzut';

  @override
  String get chatSend => 'Trimite';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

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
  String get chatSmsFirstMessage => 'First message';

  @override
  String get chatSmsFrom => 'Send from';

  @override
  String get chatSmsTo => 'To number';

  @override
  String get chatSmsToHint => 'As you dial it, such as 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS to $number';
  }

  @override
  String get chatSomeone => 'Someone';

  @override
  String get chatStart => 'Pornește';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'Preluată';

  @override
  String get chatStateClosed => 'Încheiată';

  @override
  String get chatStateWaiting => 'În așteptare';

  @override
  String chatSystemClosed(String name) {
    return '$name marked the conversation dealt with.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Closed after $days days without a message.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name wants messages again.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name asked for no more messages.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name started the group $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name renamed the group to $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name added $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name left the group.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name removed $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name made $member an admin.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name made $member a member.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name handed the group to $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name opened the conversation again.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name took the conversation.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name sent the conversation back to $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name handed the conversation to $to.';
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
    return 'with $name';
  }

  @override
  String chatTooLong(String max) {
    return 'The message is longer than $max characters.';
  }

  @override
  String get chatTranscriptHint => 'Leave it empty to send no mail.';

  @override
  String get chatTranscriptTo => 'Mail the transcript to';

  @override
  String get chatTransfer => 'Hand on';

  @override
  String chatTransferBack(String name) {
    return 'Back to $name, where the first who answers takes it';
  }

  @override
  String get chatTransferFailed => 'The conversation could not be handed on.';

  @override
  String chatTransferTitle(String title) {
    return 'Hand on $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'People typing: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name is typing.';
  }

  @override
  String get chatUnmute => 'Activează sunetul';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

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
    return '$name (you)';
  }

  @override
  String get close => 'Închide';

  @override
  String get commonBack => 'Înapoi';

  @override
  String get commonContinue => 'Continuă';

  @override
  String get commonDone => 'Gata';

  @override
  String get commonNobodyMatches => 'Nu se potrivește nimeni.';

  @override
  String get decline => 'Respinge';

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
  String get dialPad => 'Tastatură de formare';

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
  String get recentEmptyText =>
      'Apelurile pe care le faci și le primești pe oricare dintre dispozitivele tale apar aici.';

  @override
  String get recentEmptyTitle => 'Încă nu sunt apeluri';

  @override
  String get recentOpenDialPad => 'Deschide tastatura';

  @override
  String get record => 'Înregistrează';

  @override
  String get recoveryCode => 'Cod de recuperare';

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
  String get tabsTeam => 'Echipă';

  @override
  String get tabsVoicemail => 'Mesagerie vocală';

  @override
  String get teamEmptyText => 'Colegii tăi și starea lor apar aici.';

  @override
  String get teamEmptyTitle => 'Niciun coleg de afișat';

  @override
  String get themeDark => 'Întunecat';

  @override
  String get themeLight => 'Luminos';

  @override
  String get username => 'Nume de utilizator';

  @override
  String get voicemailEmptyText => 'Mesajele pentru tine și căsuțele pe care le poți asculta apar aici.';

  @override
  String get voicemailEmptyTitle => 'Niciun mesaj';
}
