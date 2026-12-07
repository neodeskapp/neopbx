// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get addAddress => 'Cím';

  @override
  String get addChecking => 'A cím ellenőrzése';

  @override
  String get addErrorCertificate => 'Ennek a címnek a tanúsítványa nem érvényes, ezért az alkalmazás nem csatlakozik.';

  @override
  String get addErrorEmpty => 'Előbb írd be a címet.';

  @override
  String get addErrorHttp => 'Az alkalmazás csak https-en keresztül csatlakozik.';

  @override
  String get addErrorInvalid => 'Ez nem cím. Így írd be: pbx.example.com.';

  @override
  String get addErrorNetwork => 'A cím nem érhető el. Ellenőrizd a címet és a kapcsolatot.';

  @override
  String get addErrorNotNeopbx => 'Ezen a címen nem válaszol NeoPBX.';

  @override
  String get addText => 'Írd be a telefonrendszered címét. A rendszergazdád meg tudja mondani.';

  @override
  String get answer => 'Felvétel';

  @override
  String get askFirst => 'Előbb kérdezz';

  @override
  String get audio => 'Hang';

  @override
  String get backToCall => 'Vissza a híváshoz';

  @override
  String get barSettings => 'Beállítások';

  @override
  String barSystem(String name) {
    return 'Telefonrendszer: $name. Váltás';
  }

  @override
  String get call => 'Hívás';

  @override
  String get callAddNow => 'Hozzáadás a híváshoz';

  @override
  String get callAddPerson => 'Személy hozzáadása';

  @override
  String get callAddTitle => 'Személy hozzáadása a híváshoz';

  @override
  String callCalledYou(String number) {
    return 'Hívott téged innen: $number';
  }

  @override
  String get callControls => 'Hívásvezérlés';

  @override
  String get callFindColleague => 'Kolléga keresése';

  @override
  String get callGood => 'Jó kapcsolat';

  @override
  String get callHangUp => 'Hívás bontása';

  @override
  String callHeldRow(String name) {
    return '$name, tartásban. Váltás erre a hívásra';
  }

  @override
  String get callHereNow => 'Ez a hívás most itt van';

  @override
  String get callHoldAnswer => 'Tartás és fogadás';

  @override
  String callIncomingFrom(String name) {
    return 'Bejövő hívás tőle: $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Bejövő itt: $line';
  }

  @override
  String get callJoin => 'Összevonás';

  @override
  String get callMicOpen => 'Telefon beállításainak megnyitása';

  @override
  String get callMicText =>
      'A NeoPBX-nek mikrofon kell a hívások indításához és fogadásához. Kapcsold be a NeoPBX Mikrofon engedélyét a telefon beállításaiban, majd térj vissza.';

  @override
  String get callMicTitle => 'Mikrofon engedélyezése';

  @override
  String get callMove => 'Hívás áthelyezése';

  @override
  String get callMoveBack => 'Vissza erre a telefonra';

  @override
  String get callMoveCall => 'Hívás áthelyezése';

  @override
  String get callNoise => 'Zajszűrés';

  @override
  String callNowOn(String device) {
    return 'Most itt: $device';
  }

  @override
  String callOnHold(String time) {
    return 'Tartásban $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Itt: $line, innen: $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Újracsatlakozás, $seconds mp';
  }

  @override
  String get callReply => 'Válasz üzenettel';

  @override
  String get callReplyBusy => 'Másik hívásban vagyok. Kérlek, hagyj üzenetet.';

  @override
  String get callReplyChat => 'Tudnál küldeni egy csevegőüzenetet?';

  @override
  String get callReplyLater => 'Pár perc múlva visszahívlak.';

  @override
  String get callReplyOwn => 'Vagy írj sajátot';

  @override
  String get callReplySend => 'Küldés és elutasítás';

  @override
  String callReplyTitle(String name) {
    return 'Válasz neki: $name';
  }

  @override
  String get callResume => 'Folytatás';

  @override
  String get callSecondCall => 'Második hívás';

  @override
  String get callSendNow => 'Átadás most';

  @override
  String get callSendVoicemail => 'Küldés hangpostára';

  @override
  String get callSwap => 'Váltás';

  @override
  String get callTonesSent => 'Elküldött hangok';

  @override
  String get callTransfer => 'Átadás';

  @override
  String callTransferTitle(String name) {
    return 'Átadás: $name';
  }

  @override
  String get callVideo => 'Videó';

  @override
  String get callWeak => 'Gyenge kapcsolat';

  @override
  String get callWeakNote => 'Gyenge kapcsolat: a hálózatod hangot veszít';

  @override
  String callWith(String name) {
    return 'Hívás vele: $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Hívtad: $number';
  }

  @override
  String get cancel => 'Mégse';

  @override
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'Fájlok csatolása';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'Ezen az eszközön nem érhető el kamera.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'Fájl kiválasztása';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'Fotó kiválasztása';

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
  String get chatConversations => 'Beszélgetések';

  @override
  String get chatCopied => 'Vágólapra másolva';

  @override
  String get chatCopy => 'Másolás';

  @override
  String get chatDayToday => 'Ma';

  @override
  String get chatDayYesterday => 'Tegnap';

  @override
  String get chatDelete => 'Törlés';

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
  String get chatDeliveryDelivered => 'Kézbesítve';

  @override
  String get chatDeliveryFailed => 'Nem kézbesítve';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'Elküldve';

  @override
  String get chatDepartment => 'Részleg';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'Piszkozat: $text';
  }

  @override
  String get chatEdit => 'Szerkesztés';

  @override
  String get chatEdited => 'módosítva';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => 'A kollégákkal folytatott csevegések és a kívülről érkező üzenetek itt jelennek meg.';

  @override
  String get chatEmptyTitle => 'Még nincsenek beszélgetések';

  @override
  String get chatExtension => 'Mellék';

  @override
  String get chatFileOpenFailed => 'A fájlt nem sikerült megnyitni.';

  @override
  String chatFileTooLarge(String max) {
    return 'A fájl nagyobb mint $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Ez a fájltípus nem engedélyezett.';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Üzenetenként legfeljebb $max fájl.';
  }

  @override
  String get chatForbidden => 'Ehhez nincs jogosultságod.';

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
  String get chatLinkOpenFailed => 'A hivatkozást nem sikerült megnyitni.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'Régebbi üzenetek betöltése';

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
  String get chatMembers => 'Tagok';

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
  String get chatMessageDeleted => 'Ez az üzenet törölve lett.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'Üzenetek';

  @override
  String get chatMute => 'Némítás';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'Új beszélgetés';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'Új üzenet';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Új beszélgetés';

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
  String get chatNotificationChannel => 'Csevegési üzenetek';

  @override
  String get chatNotificationReply => 'Válasz';

  @override
  String get chatNotificationReplyHint => 'Válasz írása';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => 'Nem elérhető';

  @override
  String get chatOfflineQueued => 'Kapcsolatra vár';

  @override
  String get chatOnline => 'Elérhető';

  @override
  String get chatOpen => 'Megnyitás';

  @override
  String get chatOpenFile => 'Fájl megnyitása';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return '$name adatai';
  }

  @override
  String get chatPick => 'Válassz egy beszélgetést a listából.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Gyors válaszok';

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
  String get chatReopen => 'Újranyitás';

  @override
  String get chatReply => 'Válasz';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'Próbáld újra';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'Fájl mentése';

  @override
  String get chatSearchConversations => 'Beszélgetések keresése';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'Látta';

  @override
  String get chatSend => 'Küldés';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => 'Mind';

  @override
  String get chatShowClosed => 'Lezárt';

  @override
  String get chatShowExternal => 'Ügyfelek';

  @override
  String get chatShowLabel => 'Megjelenítés';

  @override
  String get chatShowMine => 'Saját';

  @override
  String get chatShowTeam => 'Csapat';

  @override
  String get chatShowWaiting => 'Várakozó';

  @override
  String get chatSignedOut => 'Jelentkezz be újra az üzenetek olvasásához és küldéséhez.';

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
  String get chatStart => 'Indítás';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'Átvéve';

  @override
  String get chatStateClosed => 'Lezárva';

  @override
  String get chatStateWaiting => 'Várakozik';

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
  String get chatTake => 'Átvétel';

  @override
  String get chatTakePhoto => 'Fotó készítése';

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
  String get chatUnmute => 'Némítás feloldása';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return 'Feltöltés, $percent%';
  }

  @override
  String get chatWriteMessage => 'Üzenet írása';

  @override
  String get chatYou => 'Te';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => 'Bezárás';

  @override
  String get commonBack => 'Vissza';

  @override
  String get commonContinue => 'Tovább';

  @override
  String get commonDone => 'Kész';

  @override
  String get commonNobodyMatches => 'Senki sem egyezik.';

  @override
  String get decline => 'Elutasítás';

  @override
  String dialCallAgain(String name, String number) {
    return '$name újrahívása, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name hívása';
  }

  @override
  String get dialErase => 'Utolsó karakter törlése';

  @override
  String dialExtension(String number) {
    return 'Mellék: $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Hívás, kitölti: $name';
  }

  @override
  String get dialHash => 'Kettőskereszt';

  @override
  String get dialNothingTyped => 'Nincs beírva semmi';

  @override
  String get dialPad => 'Tárcsázó';

  @override
  String get dialPlaceholder => 'Írj be egy nevet vagy számot';

  @override
  String get dialPlus => 'Pluszjel hozzáadása';

  @override
  String get dialStar => 'Csillag';

  @override
  String get hold => 'Tartás';

  @override
  String get keypad => 'Billentyűzet';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Némítás';

  @override
  String get password => 'Jelszó';

  @override
  String get recentEmptyText => 'Az eszközeiden indított és fogadott hívások itt jelennek meg.';

  @override
  String get recentEmptyTitle => 'Még nincsenek hívások';

  @override
  String get recentOpenDialPad => 'Billentyűzet megnyitása';

  @override
  String get record => 'Rögzítés';

  @override
  String get recoveryCode => 'Helyreállító kód';

  @override
  String get settingsAbout => 'Névjegy';

  @override
  String get settingsAppearance => 'Megjelenés';

  @override
  String get settingsClose => 'Beállítások bezárása';

  @override
  String get settingsGallery => 'Komponensgaléria';

  @override
  String get settingsLanguage => 'Nyelv';

  @override
  String get settingsLicences => 'Licencek';

  @override
  String get settingsRemove => 'Eltávolítás erről a telefonról';

  @override
  String get settingsRemoveText =>
      'Az alkalmazás kijelentkezik, és elfelejti ezt a telefonrendszert. Később újra hozzáadhatod.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Eltávolítod: $name?';
  }

  @override
  String get settingsSameAsPhone => 'Mint a telefonon';

  @override
  String get settingsSignInAgain => 'Bejelentkezés újra';

  @override
  String get settingsTitle => 'Beállítások';

  @override
  String settingsVersion(String version) {
    return 'Verzió: $version';
  }

  @override
  String get signIn => 'Bejelentkezés';

  @override
  String get signInCode => 'Kód';

  @override
  String get signInCodeText =>
      'Nyisd meg a hitelesítő alkalmazást, és írd be a hat számjegyet, amelyet ehhez a telefonrendszerhez mutat.';

  @override
  String get signInCodeTitle => 'Add meg a kódot';

  @override
  String get signInErrorUnknown => 'Valami hiba történt. Próbáld újra.';

  @override
  String get signInMustEnrol =>
      'A telefonrendszered először második faktort kér. Állítsd be a webes konzolon, majd jelentkezz be itt.';

  @override
  String get signInOtherAddress => 'Másik cím használata';

  @override
  String signInProvider(String name) {
    return 'Bejelentkezés ezzel: $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'A bejelentkezés ezen keresztül nem fejeződött be: $name.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Ez a telefonrendszer még nem tudja beléptetni az alkalmazást ezen keresztül: $name. Jelentkezz be a jelszavaddal, vagy kérdezd a rendszergazdát.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Bejelentkezés: $name';
  }

  @override
  String get signInUseAppCode => 'Az alkalmazás kódjának használata';

  @override
  String get signInUseRecovery => 'Helyreállító kód használata';

  @override
  String get signOut => 'Kijelentkezés';

  @override
  String get speaker => 'Hangszóró';

  @override
  String get statusAvailable => 'Elérhető';

  @override
  String get statusAvailableDetail => 'A hívások minden eszközödön csengenek';

  @override
  String get statusAway => 'Távol';

  @override
  String get statusAwayDetail => 'A hívások továbbra is csengenek, a csapat látja, hogy távol vagy';

  @override
  String statusChange(String status) {
    return 'Állapotod: $status. Állapot módosítása';
  }

  @override
  String get statusDnd => 'Ne zavarj';

  @override
  String get statusDndDetail => 'A hívások a hangpostára mennek';

  @override
  String get statusTitle => 'Állapotod';

  @override
  String get systemsAdd => 'Telefonrendszer hozzáadása';

  @override
  String systemsDetail(String name, String number) {
    return '$name, mellék: $number';
  }

  @override
  String get systemsHeading => 'Telefonrendszerek';

  @override
  String get systemsSignedOut => 'Kijelentkezve';

  @override
  String get systemsTitle => 'Telefonrendszer';

  @override
  String get tabsChat => 'Csevegés';

  @override
  String get tabsRecent => 'Legutóbbi';

  @override
  String get tabsTeam => 'Csapat';

  @override
  String get tabsVoicemail => 'Hangposta';

  @override
  String get teamEmptyText => 'A kollégáid és az állapotuk itt jelennek meg.';

  @override
  String get teamEmptyTitle => 'Nincs megjeleníthető kolléga';

  @override
  String get themeDark => 'Sötét';

  @override
  String get themeLight => 'Világos';

  @override
  String get username => 'Felhasználónév';

  @override
  String get voicemailEmptyText => 'A neked szóló üzenetek és a meghallgatható postafiókok itt jelennek meg.';

  @override
  String get voicemailEmptyTitle => 'Nincsenek üzenetek';
}
