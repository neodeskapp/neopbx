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
  String get callControls => 'Hívásvezérlők';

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
  String get callWeakDelay => 'Gyenge kapcsolat: a hangod késve érkezik';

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
  String get chatActionFailed => 'Ez nem sikerült. Próbáld meg újra.';

  @override
  String get chatAddMember => 'Hozzáadás';

  @override
  String get chatAddPeople => 'Személyek hozzáadása';

  @override
  String get chatAttach => 'Fájlok csatolása';

  @override
  String get chatAttachedFiles => 'Csatolt fájlok';

  @override
  String get chatBackToList => 'Vissza a beszélgetésekhez';

  @override
  String get chatCameraUnavailable => 'Ezen az eszközön nem érhető el kamera.';

  @override
  String get chatCancelEdit => 'Szerkesztés megszakítása';

  @override
  String get chatCancelReply => 'Válasz megszakítása';

  @override
  String get chatChooseFile => 'Fájl kiválasztása';

  @override
  String get chatChooseMembers => 'Tagok kiválasztása';

  @override
  String get chatChoosePerson => 'Személy kiválasztása';

  @override
  String get chatChoosePhoto => 'Fotó kiválasztása';

  @override
  String get chatClose => 'Megjelölés elintézettként';

  @override
  String get chatCloseText => 'Kikerül a nyitott listákból. Az illető új üzenete új beszélgetést indít.';

  @override
  String chatCloseTitle(String title) {
    return 'Elintézettnek jelölöd: $title?';
  }

  @override
  String get chatClosedDone => 'A beszélgetés elintézettnek lett jelölve.';

  @override
  String get chatClosedNotice => 'Ez a beszélgetés el van intézve. A válaszhoz nyisd meg újra.';

  @override
  String get chatContactOptedOut => 'Nem kér üzeneteket (STOP)';

  @override
  String get chatConversationActions => 'Beszélgetés műveletei';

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
  String get chatDeleteMessage => 'Üzenet törlése';

  @override
  String get chatDeleteMessageText =>
      'A beszélgetésben mindenki látja, hogy egy üzenet törölve lett. A szövege és a fájljai eltűnnek.';

  @override
  String get chatDeleteMessageTitle => 'Törlöd ezt az üzenetet?';

  @override
  String get chatDeleteText => 'A beszélgetés minden üzenete és fájlja mindenkinél törlődik.';

  @override
  String chatDeleteTitle(String title) {
    return 'Törlöd: $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Kézbesítve';

  @override
  String get chatDeliveryFailed => 'Nem kézbesítve';

  @override
  String get chatDeliveryQueued => 'Küldésre vár';

  @override
  String get chatDeliverySent => 'Elküldve';

  @override
  String get chatDepartment => 'Részleg';

  @override
  String get chatDepartmentConversation => 'Mindenki a részlegben';

  @override
  String chatDraftPrefix(String text) {
    return 'Piszkozat: $text';
  }

  @override
  String get chatEdit => 'Szerkesztés';

  @override
  String get chatEdited => 'módosítva';

  @override
  String get chatEditing => 'Üzenet szerkesztése';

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
    return 'Fájlok: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Üzenetenként legfeljebb $max fájl.';
  }

  @override
  String get chatForbidden => 'Ehhez nincs jogosultságod.';

  @override
  String get chatGroupTitle => 'Csoport neve';

  @override
  String get chatLeave => 'Kilépés';

  @override
  String get chatLeaveText => 'Többé nem látod a csoportot és az üzeneteit.';

  @override
  String chatLeaveTitle(String title) {
    return 'Kilépsz innen: $title?';
  }

  @override
  String get chatLinkOpenFailed => 'A hivatkozást nem sikerült megnyitni.';

  @override
  String get chatLoadFailed => 'A csevegést nem sikerült betölteni.';

  @override
  String get chatLoadOlder => 'Régebbi üzenetek betöltése';

  @override
  String get chatLoadingConversations => 'Beszélgetések betöltése.';

  @override
  String get chatLoadingMembers => 'Tagok betöltése.';

  @override
  String get chatLoadingMessages => 'Üzenetek betöltése.';

  @override
  String get chatLoadingPeople => 'Személyek betöltése.';

  @override
  String chatLost(String title) {
    return 'Többé nem látod a(z) $title beszélgetést.';
  }

  @override
  String get chatMakeAdmin => 'Kinevezés adminisztrátorrá';

  @override
  String get chatMakeMember => 'Átállítás taggá';

  @override
  String get chatMakeOwner => 'Csoport átadása';

  @override
  String chatMemberActions(String name) {
    return 'Műveletek: $name';
  }

  @override
  String get chatMembers => 'Tagok';

  @override
  String chatMembersCount(String count) {
    return 'Tagok: $count';
  }

  @override
  String get chatMembersFailed => 'A tagokat nem sikerült betölteni.';

  @override
  String chatMembersTitle(String title) {
    return '$title tagjai';
  }

  @override
  String get chatMessageActions => 'Üzenet műveletei';

  @override
  String get chatMessageDeleted => 'Ez az üzenet törölve lett.';

  @override
  String chatMessageTo(String title) {
    return 'Üzenet ide: $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Üzenetek vele: $title';
  }

  @override
  String get chatMessagesMatching => 'Üzenetek';

  @override
  String get chatMute => 'Némítás';

  @override
  String get chatMuted => 'Némítva. Csak akkor kapsz értesítést, ha egy üzenet megemlít.';

  @override
  String get chatNew => 'Új beszélgetés';

  @override
  String get chatNewDirect => 'Egy személy';

  @override
  String get chatNewGroup => 'Csoport';

  @override
  String get chatNewKind => 'Beszélgetés vele';

  @override
  String get chatNewMessage => 'Új üzenet';

  @override
  String chatNewMessageFrom(String name) {
    return 'Új üzenet tőle: $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Új beszélgetés';

  @override
  String get chatNoConversation => 'Nincs nyitott beszélgetés';

  @override
  String get chatNoConversationsFiltered => 'Egyetlen beszélgetés sem egyezik.';

  @override
  String get chatNoMembers => 'Nincsenek tagok.';

  @override
  String get chatNoMessages => 'Még nincsenek üzenetek. Írd meg az elsőt.';

  @override
  String get chatNoPeople => 'Még nincs senki, akivel cseveghetnél.';

  @override
  String get chatNoPeopleFound => 'Senki sem egyezik.';

  @override
  String get chatNoPermission => 'Ehhez nincs jogosultsága. Forduljon egy rendszergazdához.';

  @override
  String get chatNoSmsNumbers => 'Egyetlen számod sem fogad még SMS-t.';

  @override
  String get chatNotificationChannel => 'Csevegési üzenetek';

  @override
  String get chatNotificationReply => 'Válasz';

  @override
  String get chatNotificationReplyHint => 'Válasz írása';

  @override
  String get chatNumbersFailed => 'Az SMS-számokat nem sikerült betölteni.';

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
  String get chatPeopleFailed => 'A személyeket nem sikerült betölteni.';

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
  String get chatReadOnlyNotice => 'A válaszhoz vedd át a beszélgetést.';

  @override
  String chatRemoveFile(String name) {
    return '$name eltávolítása';
  }

  @override
  String get chatRemoveMember => 'Eltávolítás';

  @override
  String get chatRemoveMemberText => 'Többé nem látja a csoportot és az üzeneteit.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Eltávolítod: $name?';
  }

  @override
  String get chatRename => 'Átnevezés';

  @override
  String get chatRenameTitle => 'Csoport átnevezése';

  @override
  String get chatReopen => 'Újranyitás';

  @override
  String get chatReply => 'Válasz';

  @override
  String chatReplyingTo(String name) {
    return 'Válasz neki: $name';
  }

  @override
  String get chatRetry => 'Próbáld újra';

  @override
  String get chatRoleAdmin => 'Adminisztrátor';

  @override
  String get chatRoleMember => 'Tag';

  @override
  String get chatRoleOwner => 'Tulajdonos';

  @override
  String get chatSaveEdit => 'Mentés';

  @override
  String get chatSaveFile => 'Fájl mentése';

  @override
  String get chatSearchConversations => 'Beszélgetések keresése';

  @override
  String get chatSearchPeople => 'Személyek keresése';

  @override
  String get chatSeen => 'Látta';

  @override
  String get chatSend => 'Küldés';

  @override
  String get chatSendFailed => 'Az üzenetet nem sikerült elküldeni.';

  @override
  String get chatSending => 'Küldés';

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
  String get chatSmsFirstMessage => 'Első üzenet';

  @override
  String get chatSmsFrom => 'Küldés erről';

  @override
  String get chatSmsTo => 'Címzett szám';

  @override
  String get chatSmsToHint => 'Ahogy tárcsázod, például 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS ide: $number';
  }

  @override
  String get chatSomeone => 'Valaki';

  @override
  String get chatStart => 'Indítás';

  @override
  String get chatStartFailed => 'A beszélgetést nem sikerült elindítani.';

  @override
  String get chatStateActive => 'Átvéve';

  @override
  String get chatStateClosed => 'Lezárva';

  @override
  String get chatStateWaiting => 'Várakozik';

  @override
  String chatSystemClosed(String name) {
    return '$name elintézettnek jelölte a beszélgetést.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Lezárva $days nap üzenet nélküliség után.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name újra kér üzeneteket.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name kérte, hogy ne kapjon több üzenetet.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name létrehozta a(z) $title csoportot.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name átnevezte a csoportot erre: $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name hozzáadta: $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name kilépett a csoportból.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name eltávolította: $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name adminisztrátorrá tette: $member.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name taggá tette: $member.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name átadta a csoportot: $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name újra megnyitotta a beszélgetést.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name átvette a beszélgetést.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name visszaküldte a beszélgetést ide: $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name átadta a beszélgetést neki: $to.';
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
    return 'kezelő: $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Az üzenet hosszabb, mint $max karakter.';
  }

  @override
  String get chatTranscriptHint => 'Hagyd üresen, ha nem szeretnél e-mailt küldeni.';

  @override
  String get chatTranscriptTo => 'Átirat küldése e-mailben ide';

  @override
  String get chatTransfer => 'Átadás';

  @override
  String chatTransferBack(String name) {
    return 'Vissza ide: $name, ahol az első válaszoló átveszi';
  }

  @override
  String get chatTransferFailed => 'A beszélgetést nem sikerült átadni.';

  @override
  String chatTransferTitle(String title) {
    return '$title átadása';
  }

  @override
  String chatTypingMany(String count) {
    return 'Gépelők száma: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name gépel.';
  }

  @override
  String get chatUnmute => 'Némítás feloldása';

  @override
  String get chatUploadFailed => 'A fájlt nem sikerült feltölteni.';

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
    return '$name (te)';
  }

  @override
  String get close => 'Bezárás';

  @override
  String get commonBack => 'Vissza';

  @override
  String get commonContinue => 'Tovább';

  @override
  String get commonCopied => 'Vágólapra másolva';

  @override
  String get commonDone => 'Kész';

  @override
  String get commonNobodyMatches => 'Senki sem egyezik.';

  @override
  String get commonRefresh => 'Frissítés';

  @override
  String get commonRetry => 'Újrapróbálás';

  @override
  String get commonToday => 'Ma';

  @override
  String get commonYesterday => 'Tegnap';

  @override
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Otthoni';

  @override
  String get contactKindMobile => 'Mobil';

  @override
  String get contactKindOther => 'Egyéb';

  @override
  String get contactKindWork => 'Munkahelyi';

  @override
  String get decline => 'Elutasítás';

  @override
  String get deleteLabel => 'Törlés';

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
  String get queuesActionFailed => 'Ez nem sikerült. Próbáld újra.';

  @override
  String get queuesEndBreak => 'Szünet vége';

  @override
  String get queuesLogInAll => 'Bejelentkezés mindenhova';

  @override
  String get queuesLogOutAll => 'Kijelentkezés mindenhonnan';

  @override
  String get queuesLoggedIn => 'Bejelentkezve';

  @override
  String queuesLoggedInTo(String name) {
    return 'Bejelentkezve ide: $name';
  }

  @override
  String get queuesMineFailed => 'A várólistáid nem tölthetők be.';

  @override
  String get queuesOnBreakSince => 'Szüneten ekkor óta:';

  @override
  String get queuesStateAvailable => 'Szabad';

  @override
  String get queuesStateBusy => 'Hívásban';

  @override
  String get queuesStateLoggedOut => 'Kijelentkezve';

  @override
  String get queuesStateOnBreak => 'Szüneten';

  @override
  String get queuesStateRinging => 'Cseng';

  @override
  String get queuesStateWrapUp => 'Utómunka';

  @override
  String get queuesTakeBreak => 'Szünet tartása';

  @override
  String get queuesTitle => 'Saját várólistáim';

  @override
  String get readOnlyPage => 'Ezt az oldalt megtekintheti, de nem módosíthatja.';

  @override
  String get recentAddContact => 'Hozzáadás a névjegyekhez';

  @override
  String get recentAll => 'Mind';

  @override
  String get recentCallBack => 'Visszahívás';

  @override
  String get recentContactsDenied => 'Engedélyezd a névjegyeket a telefon beállításaiban a szám mentéséhez.';

  @override
  String get recentCopyNumber => 'Szám másolása';

  @override
  String get recentDetailFailed => 'A hívás részleteit nem sikerült betölteni.';

  @override
  String get recentEarpiece => 'Hallgató';

  @override
  String get recentElsewhere => 'Valaki más vette fel';

  @override
  String get recentEmptyIncoming => 'Nincs bejövő hívás.';

  @override
  String get recentEmptyMissed => 'Nincs nem fogadott hívás.';

  @override
  String get recentEmptyOutgoing => 'Nincs kimenő hívás.';

  @override
  String get recentEmptyText => 'Az eszközeiden indított és fogadott hívások itt jelennek meg.';

  @override
  String get recentEmptyTitle => 'Még nincsenek hívások';

  @override
  String get recentFactCall => 'Hívás';

  @override
  String get recentFactDevice => 'Eszköz';

  @override
  String get recentFactLength => 'Hossz';

  @override
  String get recentFactLine => 'Vonal';

  @override
  String get recentFactQuality => 'Minőség';

  @override
  String get recentFactQueue => 'Sor';

  @override
  String get recentFactWhen => 'Mikor';

  @override
  String get recentHiddenNumber => 'Rejtett szám';

  @override
  String get recentIncoming => 'Bejövő';

  @override
  String recentKindIncoming(String number) {
    return 'Bejövő, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Bejövő itt: $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Nem fogadott, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Kimenő, $number';
  }

  @override
  String get recentLoadFailed => 'A hívásokat nem sikerült betölteni.';

  @override
  String get recentLoadMore => 'Továbbiak betöltése';

  @override
  String get recentMissed => 'Nem fogadott';

  @override
  String get recentNoExtension => 'A fiókodhoz még nincs mellék rendelve.';

  @override
  String get recentOpenDialPad => 'Billentyűzet megnyitása';

  @override
  String get recentOutgoing => 'Kimenő';

  @override
  String get recentPause => 'Szünet';

  @override
  String get recentPlay => 'Lejátszás';

  @override
  String get recentPlayerFailed => 'A hangot nem lehetett lejátszani.';

  @override
  String get recentPosition => 'Pozíció';

  @override
  String get recentRecordingForbidden => 'Ezen a szerveren nem hallgathatsz meg felvételeket.';

  @override
  String get recentRecordingProcessing => 'A felvétel előkészítés alatt áll.';

  @override
  String get recentRecordingTitle => 'Felvétel';

  @override
  String get recentSavedContact => 'Mentve a névjegyekhez';

  @override
  String recentSpeakerChannel(String channel) {
    return '$channel. beszélő';
  }

  @override
  String get recentSummaryTitle => 'Összefoglaló';

  @override
  String get recentTranscribe => 'Átírás';

  @override
  String get recentTranscriptLoadFailed => 'Az átiratot nem sikerült betölteni.';

  @override
  String get recentTranscriptNone => 'Nincs átirat.';

  @override
  String get recentTranscriptPending => 'Az átirat készül.';

  @override
  String get recentTranscriptSilent => 'Senki sem beszélt benne.';

  @override
  String get recentTranscriptTitle => 'Átirat';

  @override
  String get record => 'Felvétel';

  @override
  String get recoveryCode => 'Helyreállító kód';

  @override
  String get refresh => 'Frissítés';

  @override
  String get retry => 'Újra';

  @override
  String get save => 'Mentés';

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
  String get speechMakeTranscript => 'Átírás';

  @override
  String get speechMakeTranscriptAgain => 'Újbóli átírás';

  @override
  String get speechSummaryPending => 'Az összefoglaló készül.';

  @override
  String get speechSummaryTitle => 'Összefoglaló';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Nincs átirat: $reason';
  }

  @override
  String get speechTranscriptPending => 'Az átirat készül.';

  @override
  String get speechTranscriptSilent => 'Senki sem beszélt benne.';

  @override
  String get speechTranscriptTitle => 'Átirat';

  @override
  String get statusActive => 'Aktív';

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
  String get stop => 'Leállítás';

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
  String tabsRecentCount(String count) {
    return 'Legutóbbi ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Legutóbbi, $count nem fogadott';
  }

  @override
  String get tabsTeam => 'Csapat';

  @override
  String get tabsVoicemail => 'Hangposta';

  @override
  String get teamAllDepartments => 'Minden osztály';

  @override
  String get teamChatAction => 'Csevegés';

  @override
  String get teamDepartment => 'Osztály';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, $number mellék';
  }

  @override
  String get teamEmptyText => 'A kollégáid és az állapotuk itt jelennek meg.';

  @override
  String get teamEmptyTitle => 'Nincs megjeleníthető kolléga';

  @override
  String get teamEveryone => 'Mindenki';

  @override
  String teamExtensionLine(String number) {
    return '$number mellék';
  }

  @override
  String get teamFavourite => 'Kedvenc';

  @override
  String get teamFavouriteFailed => 'A kedvenc mentése nem sikerült. Próbáld újra.';

  @override
  String get teamFavourites => 'Kedvencek';

  @override
  String get teamFavouritesOnly => 'Csak a kedvencek megjelenítése';

  @override
  String get teamLoadFailed => 'A kollégákat nem sikerült betölteni.';

  @override
  String get teamNobodyMatches => 'Senki sem felel meg a csapatból.';

  @override
  String get teamNumbers => 'Számok';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'Hívásban';

  @override
  String get teamPresenceOnHold => 'Tartva';

  @override
  String get teamPresenceRinging => 'Csörög';

  @override
  String get teamQueueBreak => 'Szüneten';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, senki sem várakozik';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count várakozik';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active / $total aktív';
  }

  @override
  String get teamSearch => 'Keresés a csapatban';

  @override
  String get teamStatusCustom1 => 'Ebéd';

  @override
  String get teamStatusCustom2 => 'Üzleti út';

  @override
  String get teamStatusNote => 'Állapot';

  @override
  String get themeDark => 'Sötét';

  @override
  String get themeLight => 'Világos';

  @override
  String get today => 'Ma';

  @override
  String get undo => 'Visszavonás';

  @override
  String get username => 'Felhasználónév';

  @override
  String get voicemailAccessDenied =>
      'Nincs jogosultságod ennek a hangpostafióknak a megtekintéséhez vagy módosításához.';

  @override
  String get voicemailActionFailed => 'Ez nem sikerült. Próbáld újra.';

  @override
  String get voicemailActiveGreeting => 'Aktív üdvözlés';

  @override
  String get voicemailAudioFailed => 'A felvételt nem sikerült lejátszani. Próbáld újra.';

  @override
  String get voicemailAudioOutput => 'Hangkimenet';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Hangkimenet: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Ki: a hívók nem hagyhatnak üzenetet';

  @override
  String get voicemailBoxPicker => 'Hangposta';

  @override
  String get voicemailCallBack => 'Visszahívás';

  @override
  String get voicemailChatUnavailable => 'Nem sikerült megnyitni a csevegést ezzel a kollégával.';

  @override
  String get voicemailColCaller => 'Hívó';

  @override
  String get voicemailColLength => 'Hossz';

  @override
  String get voicemailColReceived => 'Érkezett';

  @override
  String get voicemailDelete => 'Üzenet törlése';

  @override
  String get voicemailDeletedDone => 'Az üzenet törölve.';

  @override
  String get voicemailDeliveryAttach => 'E-mail a felvétellel';

  @override
  String get voicemailDeliveryAttachDelete => 'E-mail a felvétellel, utána törlés';

  @override
  String get voicemailDeliveryNone => 'Nincs e-mail';

  @override
  String get voicemailDeliveryNotify => 'E-mail egy hivatkozással';

  @override
  String get voicemailEarpiece => 'Beszédhangszóró';

  @override
  String get voicemailEmptyFiltered => 'Egy üzenet sem felel meg a szűrőnek.';

  @override
  String get voicemailEmptyText => 'A neked szóló üzenetek és a meghallgatható postafiókok itt jelennek meg.';

  @override
  String get voicemailEmptyTitle => 'Nincsenek üzenetek';

  @override
  String get voicemailFilterAll => 'Mind';

  @override
  String get voicemailFilterHeard => 'Meghallgatott';

  @override
  String get voicemailFilterNew => 'Új';

  @override
  String get voicemailForward => 'Továbbítás';

  @override
  String get voicemailForwardHint => 'A hangposta másolatot kap; ez megtartja az üzenetet.';

  @override
  String get voicemailForwardPick => 'Válassz hangpostát';

  @override
  String get voicemailForwardTitle => 'Az üzenet továbbítása';

  @override
  String voicemailForwardedDone(String box) {
    return 'Egy másolat ment ide: $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Hívásban';

  @override
  String get voicemailGreetingBusyHint => 'Akkor szól, amikor másik hívásban vagy.';

  @override
  String get voicemailGreetingByPhone => 'Telefonon felvéve';

  @override
  String get voicemailGreetingDefault => 'Alapértelmezett bemondás';

  @override
  String get voicemailGreetingDelete => 'Köszöntés törlése';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Törlöd a(z) $greeting köszöntést? Újra az alapértelmezett bemondás szól.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Törlöd ezt a köszöntést?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'A(z) $greeting köszöntés törölve.';
  }

  @override
  String get voicemailGreetingName => 'A neved';

  @override
  String get voicemailGreetingNameHint => 'Az alapértelmezett bemondásban hangzik el a szám helyett.';

  @override
  String get voicemailGreetingTemporary => 'Ideiglenes';

  @override
  String get voicemailGreetingTemporaryHint => 'A többi helyett szól, amíg be van kapcsolva, például szabadság idején.';

  @override
  String get voicemailGreetingUnavailable => 'Nem elérhető';

  @override
  String get voicemailGreetingUnavailableHint => 'Akkor szól, ha senki nem veszi fel, vagy egy telefon sincs online.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'A(z) $greeting köszöntés mentve.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Feltöltve';

  @override
  String get voicemailGreetingsFailed => 'A köszöntések betöltése nem sikerült.';

  @override
  String get voicemailGreetingsIntro =>
      'A hívók köszöntést hallanak a hangjelzés előtt. Saját köszöntés nélkül az alapértelmezett bemondás szól.';

  @override
  String get voicemailGroupAdmin => 'Hangposta';

  @override
  String get voicemailGroupMenu => 'Behívási menü';

  @override
  String get voicemailGroupMenuDesc =>
      'Tárcsázd a *97-et egy telefonon, vagy hívj be kívülről, és add meg a hangpostát és a PIN-jét.';

  @override
  String get voicemailGroupTemporary => 'Ideiglenes köszöntés';

  @override
  String get voicemailHeadphones => 'Fejhallgató';

  @override
  String get voicemailLanguageDe => 'Német';

  @override
  String get voicemailLanguageDefault => 'Mint az osztályé';

  @override
  String get voicemailLanguageEn => 'Angol';

  @override
  String get voicemailListFailed => 'Az üzenetek betöltése nem sikerült.';

  @override
  String get voicemailListen => 'Meghallgatás';

  @override
  String get voicemailLoadFailed => 'A hangpostáid betöltése nem sikerült.';

  @override
  String get voicemailLoadMore => 'Több megjelenítése';

  @override
  String get voicemailLockedUntil => 'Hibás PIN-ek miatt zárolva eddig:';

  @override
  String get voicemailMailAddressInvalid => 'Adj meg egy érvényes e-mail-címet, vagy hagyd üresen.';

  @override
  String get voicemailMarkHeard => 'Megjelölés meghallgatottként';

  @override
  String get voicemailMarkNew => 'Megjelölés újként';

  @override
  String get voicemailMicDeniedText =>
      'A NeoPBX-nek szüksége van a mikrofonra az üdvözlés felvételéhez. Kapcsold be a mikrofont a NeoPBX számára a telefon beállításaiban, majd próbáld újra.';

  @override
  String voicemailNewCount(String count) {
    return '$count új';
  }

  @override
  String get voicemailNoBox => 'A fiókodnak nincs melléke, ezért hangpostája sincs.';

  @override
  String get voicemailNoForwardTargets => 'Nincs más elérhető hangpostafiók a továbbításhoz.';

  @override
  String get voicemailPause => 'Szünet';

  @override
  String get voicemailPinAgain => 'Ugyanaz a PIN még egyszer';

  @override
  String get voicemailPinChange => 'PIN módosítása…';

  @override
  String get voicemailPinChoose => 'PIN megadása…';

  @override
  String get voicemailPinInvalid => 'Adj meg 4–12 számjegyet.';

  @override
  String get voicemailPinMismatch => 'A két PIN nem egyezik.';

  @override
  String get voicemailPinNew => 'Új PIN';

  @override
  String get voicemailPinRules =>
      'Csak számjegyek, legalább négy. Az ismétlődő számjegyeket, az 1234-hez hasonló sorokat és a mellék számát elutasítjuk.';

  @override
  String get voicemailPinSave => 'PIN mentése';

  @override
  String get voicemailPinSaved => 'A PIN mentve.';

  @override
  String get voicemailPinSetHelp => 'A hangpostának van PIN-je.';

  @override
  String get voicemailPinUnsetHelp => 'PIN nélkül a hangposta csak a saját telefonjairól nyílik meg.';

  @override
  String get voicemailPlay => 'Lejátszás';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Lejátszási sebesség: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Felvétel újra';

  @override
  String voicemailRecordGreeting(String greeting) {
    return '$greeting felvétele';
  }

  @override
  String get voicemailRecording => 'Felvétel folyamatban';

  @override
  String get voicemailScrubPosition => 'Pozíció az üzenetben';

  @override
  String get voicemailSelectMessage => 'Válassz egy üzenetet a meghallgatáshoz és az átirat elolvasásához.';

  @override
  String get voicemailSetDelivery => 'E-mail az új üzenetekről';

  @override
  String get voicemailSetDeliveryHelp => 'Az alábbi címre megy, különben a fiók címére.';

  @override
  String get voicemailSetEnabled => 'A hívók hagyhatnak üzenetet';

  @override
  String get voicemailSetEnabledHelp => 'Ki: senki nem éri el a hangpostát, és az üzenetjelző lámpa sötét marad.';

  @override
  String get voicemailSetLanguage => 'A bemondások nyelve';

  @override
  String get voicemailSetLanguageHelp => 'Amit a hívók és a behívási menü hallanak.';

  @override
  String get voicemailSetLocked => 'Zárolás';

  @override
  String get voicemailSetMailAddress => 'E-mail-cím';

  @override
  String get voicemailSetMailAddressHelp => 'Üres: a fiókod címe.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Az üzenet előtt mondja be, ki hívott';

  @override
  String get voicemailSetPlayReceivedAt => 'Mondja be, mikor érkezett az üzenet';

  @override
  String get voicemailSetSkipPin => 'Nincs PIN a saját telefonjaimról';

  @override
  String get voicemailSetSkipPinHelp => 'A *97 valamelyik eszközödön azonnal megnyitja a hangpostát.';

  @override
  String get voicemailSetTakeUnanswered => 'A fel nem vett hívások fogadása';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Ha egyik átirányítási szabály sem veszi át a fel nem vett, foglalt vagy telefont nem találó hívást, ide kerül.';

  @override
  String get voicemailSetTemporary => 'Az ideiglenes köszöntés lejátszása';

  @override
  String get voicemailSetTemporaryHelp => 'A hívók ezt hallják a többi köszöntés helyett.';

  @override
  String get voicemailSetTemporaryMissing => 'Előbb vegyél fel vagy tölts fel egy ideiglenes köszöntést.';

  @override
  String get voicemailSettingsSaved => 'A hangpostafiók beállításai mentve.';

  @override
  String get voicemailStateHeard => 'Meghallgatott';

  @override
  String get voicemailStateNew => 'Új';

  @override
  String get voicemailTabGreetings => 'Köszöntések';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Hangposta, $count új';
  }

  @override
  String get voicemailTabSettings => 'Beállítások';

  @override
  String get voicemailUnknownCaller => 'Ismeretlen hívó';

  @override
  String get voicemailUnlock => 'Zárolás feloldása';

  @override
  String get voicemailUnlocked => 'A zárolás feloldva.';

  @override
  String get yesterday => 'Tegnap';
}
