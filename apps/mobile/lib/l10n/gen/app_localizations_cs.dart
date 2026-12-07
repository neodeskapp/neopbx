// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get addAddress => 'Adresa';

  @override
  String get addChecking => 'Kontrola adresy';

  @override
  String get addErrorCertificate => 'Certifikát této adresy není platný, proto se aplikace nepřipojí.';

  @override
  String get addErrorEmpty => 'Nejdřív zadej adresu.';

  @override
  String get addErrorHttp => 'Aplikace se připojuje jen přes https.';

  @override
  String get addErrorInvalid => 'Tohle není adresa. Zadej ji jako pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adresa není dostupná. Zkontroluj ji i připojení.';

  @override
  String get addErrorNotNeopbx => 'Na této adrese neodpovídá žádná NeoPBX.';

  @override
  String get addText => 'Zadej adresu své telefonní ústředny. Řekne ti ji tvůj správce.';

  @override
  String get answer => 'Přijmout';

  @override
  String get askFirst => 'Nejdřív se zeptat';

  @override
  String get audio => 'Zvuk';

  @override
  String get backToCall => 'Zpět k hovoru';

  @override
  String get barSettings => 'Nastavení';

  @override
  String barSystem(String name) {
    return 'Telefonní ústředna: $name. Přepnout';
  }

  @override
  String get call => 'Volat';

  @override
  String get callAddNow => 'Přidat do hovoru';

  @override
  String get callAddPerson => 'Přidat osobu';

  @override
  String get callAddTitle => 'Přidat osobu do hovoru';

  @override
  String callCalledYou(String number) {
    return 'Volal(a) ti z $number';
  }

  @override
  String get callControls => 'Ovládání hovoru';

  @override
  String get callFindColleague => 'Najít kolegu';

  @override
  String get callGood => 'Dobré připojení';

  @override
  String get callHangUp => 'Zavěsit';

  @override
  String callHeldRow(String name) {
    return '$name, podrženo. Přepnout na tento hovor';
  }

  @override
  String get callHereNow => 'Tento hovor je teď tady';

  @override
  String get callHoldAnswer => 'Podržet a přijmout';

  @override
  String callIncomingFrom(String name) {
    return 'Příchozí hovor od $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Příchozí na $line';
  }

  @override
  String get callJoin => 'Spojit';

  @override
  String get callMicOpen => 'Otevřít nastavení telefonu';

  @override
  String get callMicText =>
      'NeoPBX potřebuje mikrofon, aby mohl volat a přijímat hovory. Zapni Mikrofon pro NeoPBX v nastavení telefonu a vrať se.';

  @override
  String get callMicTitle => 'Povolit mikrofon';

  @override
  String get callMove => 'Přesunout tento hovor';

  @override
  String get callMoveBack => 'Přesunout zpět na tento telefon';

  @override
  String get callMoveCall => 'Přesunout hovor';

  @override
  String get callNoise => 'Potlačení šumu';

  @override
  String callNowOn(String device) {
    return 'Teď na $device';
  }

  @override
  String callOnHold(String time) {
    return 'Podrženo $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Na $line z $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Znovu připojuji, $seconds s';
  }

  @override
  String get callReply => 'Odpovědět zprávou';

  @override
  String get callReplyBusy => 'Mám jiný hovor. Nech mi prosím zprávu.';

  @override
  String get callReplyChat => 'Můžeš mi poslat zprávu v chatu?';

  @override
  String get callReplyLater => 'Zavolám ti zpátky za pár minut.';

  @override
  String get callReplyOwn => 'Nebo napiš vlastní';

  @override
  String get callReplySend => 'Odeslat a odmítnout';

  @override
  String callReplyTitle(String name) {
    return 'Odpovědět $name';
  }

  @override
  String get callResume => 'Pokračovat';

  @override
  String get callSecondCall => 'Druhý hovor';

  @override
  String get callSendNow => 'Přepojit hned';

  @override
  String get callSendVoicemail => 'Poslat do hlasové schránky';

  @override
  String get callSwap => 'Přepnout';

  @override
  String get callTonesSent => 'Odeslané tóny';

  @override
  String get callTransfer => 'Přepojit';

  @override
  String callTransferTitle(String name) {
    return 'Přepojit $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Slabé připojení';

  @override
  String get callWeakDelay => 'Slabé spojení: váš hlas přichází pozdě';

  @override
  String get callWeakNote => 'Slabé připojení: tvoje síť ztrácí zvuk';

  @override
  String callWith(String name) {
    return 'Hovor s $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Volal(a) jsi na $number';
  }

  @override
  String get cancel => 'Zrušit';

  @override
  String get chatActionFailed => 'To se nezdařilo. Zkuste to znovu.';

  @override
  String get chatAddMember => 'Přidat';

  @override
  String get chatAddPeople => 'Přidat lidi';

  @override
  String get chatAttach => 'Přiložit soubory';

  @override
  String get chatAttachedFiles => 'Přiložené soubory';

  @override
  String get chatBackToList => 'Zpět na konverzace';

  @override
  String get chatCameraUnavailable => 'Na tomto zařízení není dostupný fotoaparát.';

  @override
  String get chatCancelEdit => 'Zrušit úpravu';

  @override
  String get chatCancelReply => 'Zrušit odpověď';

  @override
  String get chatChooseFile => 'Vybrat soubor';

  @override
  String get chatChooseMembers => 'Vyberte členy';

  @override
  String get chatChoosePerson => 'Vyberte osobu';

  @override
  String get chatChoosePhoto => 'Vybrat fotku';

  @override
  String get chatClose => 'Označit jako vyřízené';

  @override
  String get chatCloseText => 'Zmizí z otevřených seznamů. Nová zpráva od této osoby založí novou konverzaci.';

  @override
  String chatCloseTitle(String title) {
    return 'Označit $title jako vyřízené?';
  }

  @override
  String get chatClosedDone => 'Konverzace byla označena jako vyřízená.';

  @override
  String get chatClosedNotice => 'Tato konverzace byla vyřízena. Pro odpověď ji znovu otevřete.';

  @override
  String get chatContactOptedOut => 'Nechce zprávy (STOP)';

  @override
  String get chatConversationActions => 'Akce konverzace';

  @override
  String get chatConversations => 'Konverzace';

  @override
  String get chatCopied => 'Zkopírováno do schránky';

  @override
  String get chatCopy => 'Kopírovat';

  @override
  String get chatDayToday => 'Dnes';

  @override
  String get chatDayYesterday => 'Včera';

  @override
  String get chatDelete => 'Smazat';

  @override
  String get chatDeleteMessage => 'Smazat zprávu';

  @override
  String get chatDeleteMessageText =>
      'Všichni v konverzaci uvidí, že zpráva byla smazána. Její text a soubory jsou pryč.';

  @override
  String get chatDeleteMessageTitle => 'Smazat tuto zprávu?';

  @override
  String get chatDeleteText => 'Všechny zprávy a soubory konverzace se smažou u všech.';

  @override
  String chatDeleteTitle(String title) {
    return 'Smazat $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Doručeno';

  @override
  String get chatDeliveryFailed => 'Nedoručeno';

  @override
  String get chatDeliveryQueued => 'Čeká na odeslání';

  @override
  String get chatDeliverySent => 'Odesláno';

  @override
  String get chatDepartment => 'Oddělení';

  @override
  String get chatDepartmentConversation => 'Všichni v oddělení';

  @override
  String chatDraftPrefix(String text) {
    return 'Koncept: $text';
  }

  @override
  String get chatEdit => 'Upravit';

  @override
  String get chatEdited => 'upraveno';

  @override
  String get chatEditing => 'Úprava vaší zprávy';

  @override
  String get chatEmptyText => 'Chaty s kolegy a zprávy zvenčí se zobrazí tady.';

  @override
  String get chatEmptyTitle => 'Zatím žádné konverzace';

  @override
  String get chatExtension => 'Linka';

  @override
  String get chatFileOpenFailed => 'Soubor se nepodařilo otevřít.';

  @override
  String chatFileTooLarge(String max) {
    return 'Soubor je větší než $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Tento typ souboru není povolen.';

  @override
  String chatFilesCount(String count) {
    return 'Soubory: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Nejvýše $max souborů na zprávu.';
  }

  @override
  String get chatForbidden => 'K tomu nemáš oprávnění.';

  @override
  String get chatGroupTitle => 'Název skupiny';

  @override
  String get chatLeave => 'Opustit';

  @override
  String get chatLeaveText => 'Skupinu ani její zprávy už neuvidíte.';

  @override
  String chatLeaveTitle(String title) {
    return 'Opustit $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Odkaz se nepodařilo otevřít.';

  @override
  String get chatLoadFailed => 'Chat se nepodařilo načíst.';

  @override
  String get chatLoadOlder => 'Načíst starší zprávy';

  @override
  String get chatLoadingConversations => 'Načítání konverzací.';

  @override
  String get chatLoadingMembers => 'Načítání členů.';

  @override
  String get chatLoadingMessages => 'Načítání zpráv.';

  @override
  String get chatLoadingPeople => 'Načítání lidí.';

  @override
  String chatLost(String title) {
    return 'Konverzaci $title už nevidíte.';
  }

  @override
  String get chatMakeAdmin => 'Nastavit jako správce';

  @override
  String get chatMakeMember => 'Nastavit jako člena';

  @override
  String get chatMakeOwner => 'Předat skupinu';

  @override
  String chatMemberActions(String name) {
    return 'Akce pro $name';
  }

  @override
  String get chatMembers => 'Členové';

  @override
  String chatMembersCount(String count) {
    return 'Členové: $count';
  }

  @override
  String get chatMembersFailed => 'Členy se nepodařilo načíst.';

  @override
  String chatMembersTitle(String title) {
    return 'Členové skupiny $title';
  }

  @override
  String get chatMessageActions => 'Akce zprávy';

  @override
  String get chatMessageDeleted => 'Tato zpráva byla smazána.';

  @override
  String chatMessageTo(String title) {
    return 'Zpráva pro $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Zprávy s $title';
  }

  @override
  String get chatMessagesMatching => 'Zprávy';

  @override
  String get chatMute => 'Ztlumit';

  @override
  String get chatMuted => 'Ztlumeno. Upozornění dostanete jen při zmínce ve zprávě.';

  @override
  String get chatNew => 'Nová konverzace';

  @override
  String get chatNewDirect => 'Jedna osoba';

  @override
  String get chatNewGroup => 'Skupina';

  @override
  String get chatNewKind => 'Konverzace s';

  @override
  String get chatNewMessage => 'Nová zpráva';

  @override
  String chatNewMessageFrom(String name) {
    return 'Nová zpráva od $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nová konverzace';

  @override
  String get chatNoConversation => 'Žádná otevřená konverzace';

  @override
  String get chatNoConversationsFiltered => 'Žádná konverzace neodpovídá.';

  @override
  String get chatNoMembers => 'Žádní členové.';

  @override
  String get chatNoMessages => 'Zatím žádné zprávy. Napište první.';

  @override
  String get chatNoPeople => 'Zatím není nikdo, s kým byste mohli chatovat.';

  @override
  String get chatNoPeopleFound => 'Nikdo neodpovídá.';

  @override
  String get chatNoPermission => 'K této akci nemáte oprávnění. Obraťte se na správce.';

  @override
  String get chatNoSmsNumbers => 'Žádné z vašich čísel zatím nepřijímá SMS.';

  @override
  String get chatNotificationChannel => 'Zprávy chatu';

  @override
  String get chatNotificationReply => 'Odpovědět';

  @override
  String get chatNotificationReplyHint => 'Napsat odpověď';

  @override
  String get chatNumbersFailed => 'Čísla SMS se nepodařilo načíst.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Čeká na připojení';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Otevřít';

  @override
  String get chatOpenFile => 'Otevřít soubor';

  @override
  String get chatPeopleFailed => 'Lidi se nepodařilo načíst.';

  @override
  String chatPersonInfo(String name) {
    return 'Podrobnosti o $name';
  }

  @override
  String get chatPick => 'Vyberte konverzaci ze seznamu.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Rychlé odpovědi';

  @override
  String get chatReadOnlyNotice => 'Chcete-li odpovědět, převezměte konverzaci.';

  @override
  String chatRemoveFile(String name) {
    return 'Odebrat $name';
  }

  @override
  String get chatRemoveMember => 'Odebrat';

  @override
  String get chatRemoveMemberText => 'Skupinu ani její zprávy už neuvidí.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Odebrat $name?';
  }

  @override
  String get chatRename => 'Přejmenovat';

  @override
  String get chatRenameTitle => 'Přejmenovat skupinu';

  @override
  String get chatReopen => 'Znovu otevřít';

  @override
  String get chatReply => 'Odpovědět';

  @override
  String chatReplyingTo(String name) {
    return 'Odpověď pro $name';
  }

  @override
  String get chatRetry => 'Zkusit znovu';

  @override
  String get chatRoleAdmin => 'Správce';

  @override
  String get chatRoleMember => 'Člen';

  @override
  String get chatRoleOwner => 'Vlastník';

  @override
  String get chatSaveEdit => 'Uložit';

  @override
  String get chatSaveFile => 'Uložit soubor';

  @override
  String get chatSearchConversations => 'Hledat konverzace';

  @override
  String get chatSearchPeople => 'Hledat lidi';

  @override
  String get chatSeen => 'Zobrazeno';

  @override
  String get chatSend => 'Odeslat';

  @override
  String get chatSendFailed => 'Zprávu se nepodařilo odeslat.';

  @override
  String get chatSending => 'Odesílání';

  @override
  String get chatShowAll => 'Vše';

  @override
  String get chatShowClosed => 'Vyřízené';

  @override
  String get chatShowExternal => 'Zákazníci';

  @override
  String get chatShowLabel => 'Zobrazit';

  @override
  String get chatShowMine => 'Moje';

  @override
  String get chatShowTeam => 'Tým';

  @override
  String get chatShowWaiting => 'Čekající';

  @override
  String get chatSignedOut => 'Pro čtení a posílání zpráv se znovu přihlas.';

  @override
  String get chatSmsFirstMessage => 'První zpráva';

  @override
  String get chatSmsFrom => 'Odeslat z';

  @override
  String get chatSmsTo => 'Na číslo';

  @override
  String get chatSmsToHint => 'Tak, jak ho vytáčíte, například 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS na $number';
  }

  @override
  String get chatSomeone => 'Někdo';

  @override
  String get chatStart => 'Zahájit';

  @override
  String get chatStartFailed => 'Konverzaci se nepodařilo založit.';

  @override
  String get chatStateActive => 'Převzato';

  @override
  String get chatStateClosed => 'Vyřízeno';

  @override
  String get chatStateWaiting => 'Čeká';

  @override
  String chatSystemClosed(String name) {
    return '$name označil konverzaci jako vyřízenou.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Uzavřeno po $days dnech bez zprávy.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name chce znovu dostávat zprávy.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name požádal o zastavení zpráv.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name založil skupinu $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name přejmenoval skupinu na $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name přidal uživatele $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name opustil skupinu.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name odebral uživatele $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name nastavil uživatele $member jako správce.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name nastavil uživatele $member jako člena.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name předal skupinu uživateli $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name znovu otevřel konverzaci.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name převzal konverzaci.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name vrátil konverzaci do $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name předal konverzaci uživateli $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Převzít';

  @override
  String get chatTakePhoto => 'Vyfotit';

  @override
  String chatTakenBy(String name) {
    return 'vyřizuje $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Zpráva je delší než $max znaků.';
  }

  @override
  String get chatTranscriptHint => 'Nechte prázdné, pokud nechcete e-mail posílat.';

  @override
  String get chatTranscriptTo => 'Poslat přepis e-mailem na';

  @override
  String get chatTransfer => 'Předat';

  @override
  String chatTransferBack(String name) {
    return 'Zpět na $name, kde ji převezme první, kdo odpoví';
  }

  @override
  String get chatTransferFailed => 'Konverzaci se nepodařilo předat.';

  @override
  String chatTransferTitle(String title) {
    return 'Předat $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Píše více lidí: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name píše.';
  }

  @override
  String get chatUnmute => 'Zrušit ztlumení';

  @override
  String get chatUploadFailed => 'Soubor se nepodařilo nahrát.';

  @override
  String chatUploading(String percent) {
    return 'Nahrávání, $percent %';
  }

  @override
  String get chatWriteMessage => 'Napsat zprávu';

  @override
  String get chatYou => 'Vy';

  @override
  String chatYouNamed(String name) {
    return '$name (vy)';
  }

  @override
  String get close => 'Zavřít';

  @override
  String get commonBack => 'Zpět';

  @override
  String get commonContinue => 'Pokračovat';

  @override
  String get commonCopied => 'Zkopírováno do schránky';

  @override
  String get commonDone => 'Hotovo';

  @override
  String get commonNobodyMatches => 'Nikdo neodpovídá.';

  @override
  String get commonRefresh => 'Obnovit';

  @override
  String get commonRetry => 'Zkusit znovu';

  @override
  String get commonToday => 'Dnes';

  @override
  String get commonYesterday => 'Včera';

  @override
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Domů';

  @override
  String get contactKindMobile => 'Mobil';

  @override
  String get contactKindOther => 'Jiné';

  @override
  String get contactKindWork => 'Práce';

  @override
  String get decline => 'Odmítnout';

  @override
  String get deleteLabel => 'Smazat';

  @override
  String dialCallAgain(String name, String number) {
    return 'Znovu zavolat $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Zavolat $name';
  }

  @override
  String get dialErase => 'Smazat poslední znak';

  @override
  String dialExtension(String number) {
    return 'Linka $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Zavolat, doplní $name';
  }

  @override
  String get dialHash => 'Mřížka';

  @override
  String get dialNothingTyped => 'Nic nezadáno';

  @override
  String get dialPad => 'Číselník';

  @override
  String get dialPlaceholder => 'Zadej jméno nebo číslo';

  @override
  String get dialPlus => 'Přidat znaménko plus';

  @override
  String get dialStar => 'Hvězdička';

  @override
  String get hold => 'Podržet';

  @override
  String get keypad => 'Klávesnice';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Ztlumit';

  @override
  String get password => 'Heslo';

  @override
  String get queuesActionFailed => 'To se nepovedlo. Zkuste to znovu.';

  @override
  String get queuesEndBreak => 'Ukončit přestávku';

  @override
  String get queuesLogInAll => 'Přihlásit všude';

  @override
  String get queuesLogOutAll => 'Odhlásit všude';

  @override
  String get queuesLoggedIn => 'Přihlášen';

  @override
  String queuesLoggedInTo(String name) {
    return 'Přihlášen do $name';
  }

  @override
  String get queuesMineFailed => 'Vaše fronty se nepodařilo načíst.';

  @override
  String get queuesOnBreakSince => 'Přestávka od';

  @override
  String get queuesStateAvailable => 'Volný';

  @override
  String get queuesStateBusy => 'V hovoru';

  @override
  String get queuesStateLoggedOut => 'Odhlášen';

  @override
  String get queuesStateOnBreak => 'Přestávka';

  @override
  String get queuesStateRinging => 'Vyzvání';

  @override
  String get queuesStateWrapUp => 'Dokončování';

  @override
  String get queuesTakeBreak => 'Dát si přestávku';

  @override
  String get queuesTitle => 'Moje fronty';

  @override
  String get readOnlyPage => 'Tuto stránku můžete zobrazit, ale ne měnit.';

  @override
  String get recentAddContact => 'Přidat do kontaktů';

  @override
  String get recentAll => 'Vše';

  @override
  String get recentCallBack => 'Zavolat zpět';

  @override
  String get recentContactsDenied => 'Povolte přístup ke kontaktům v nastavení telefonu pro uložení tohoto čísla.';

  @override
  String get recentCopyNumber => 'Kopírovat číslo';

  @override
  String get recentDetailFailed => 'Podrobnosti hovoru se nepodařilo načíst.';

  @override
  String get recentEarpiece => 'Sluchátko';

  @override
  String get recentElsewhere => 'Přijal někdo jiný';

  @override
  String get recentEmptyIncoming => 'Žádné příchozí hovory.';

  @override
  String get recentEmptyMissed => 'Žádné zmeškané hovory.';

  @override
  String get recentEmptyOutgoing => 'Žádné odchozí hovory.';

  @override
  String get recentEmptyText => 'Hovory, které vedeš a přijímáš na svých zařízeních, se zobrazí tady.';

  @override
  String get recentEmptyTitle => 'Zatím žádné hovory';

  @override
  String get recentFactCall => 'Hovor';

  @override
  String get recentFactDevice => 'Zařízení';

  @override
  String get recentFactLength => 'Délka';

  @override
  String get recentFactLine => 'Linka';

  @override
  String get recentFactQuality => 'Kvalita';

  @override
  String get recentFactQueue => 'Fronta';

  @override
  String get recentFactWhen => 'Kdy';

  @override
  String get recentHiddenNumber => 'Skryté číslo';

  @override
  String get recentIncoming => 'Příchozí';

  @override
  String recentKindIncoming(String number) {
    return 'Příchozí, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Příchozí na $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Zmeškaný, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Odchozí, $number';
  }

  @override
  String get recentLoadFailed => 'Hovory se nepodařilo načíst.';

  @override
  String get recentLoadMore => 'Načíst další';

  @override
  String get recentMissed => 'Zmeškaný';

  @override
  String get recentNoExtension => 'Váš účet zatím nemá klapku.';

  @override
  String get recentOpenDialPad => 'Otevřít klávesnici';

  @override
  String get recentOutgoing => 'Odchozí';

  @override
  String get recentPause => 'Pozastavit';

  @override
  String get recentPlay => 'Přehrát';

  @override
  String get recentPlayerFailed => 'Zvuk nešlo přehrát.';

  @override
  String get recentPosition => 'Pozice';

  @override
  String get recentRecordingForbidden => 'Na tomto serveru nemůžete poslouchat nahrávky.';

  @override
  String get recentRecordingProcessing => 'Nahrávka se připravuje.';

  @override
  String get recentRecordingTitle => 'Nahrávka';

  @override
  String get recentSavedContact => 'Uloženo do kontaktů';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Mluvčí $channel';
  }

  @override
  String get recentSummaryTitle => 'Shrnutí';

  @override
  String get recentTranscribe => 'Přepsat';

  @override
  String get recentTranscriptLoadFailed => 'Přepis se nepodařilo načíst.';

  @override
  String get recentTranscriptNone => 'Žádný přepis není.';

  @override
  String get recentTranscriptPending => 'Přepis se vytváří.';

  @override
  String get recentTranscriptSilent => 'Nikdo v ní nemluvil.';

  @override
  String get recentTranscriptTitle => 'Přepis';

  @override
  String get record => 'Nahrávat';

  @override
  String get recoveryCode => 'Obnovovací kód';

  @override
  String get refresh => 'Obnovit';

  @override
  String get retry => 'Zkusit znovu';

  @override
  String get save => 'Uložit';

  @override
  String get settingsAbout => 'O aplikaci';

  @override
  String get settingsAppearance => 'Vzhled';

  @override
  String get settingsClose => 'Zavřít nastavení';

  @override
  String get settingsGallery => 'Galerie komponent';

  @override
  String get settingsLanguage => 'Jazyk';

  @override
  String get settingsLicences => 'Licence';

  @override
  String get settingsRemove => 'Odebrat z tohoto telefonu';

  @override
  String get settingsRemoveText => 'Aplikace se odhlásí a zapomene tuto ústřednu. Později ji můžeš přidat znovu.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Odebrat $name?';
  }

  @override
  String get settingsSameAsPhone => 'Stejně jako telefon';

  @override
  String get settingsSignInAgain => 'Znovu se přihlásit';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String settingsVersion(String version) {
    return 'Verze $version';
  }

  @override
  String get signIn => 'Přihlásit se';

  @override
  String get signInCode => 'Kód';

  @override
  String get signInCodeText => 'Otevři ověřovací aplikaci a zadej šest číslic, které ukazuje pro tuto ústřednu.';

  @override
  String get signInCodeTitle => 'Zadej kód';

  @override
  String get signInErrorUnknown => 'Něco se pokazilo. Zkus to znovu.';

  @override
  String get signInMustEnrol =>
      'Tvoje ústředna nejdřív vyžaduje druhý faktor. Nastav ho ve webové konzoli a pak se přihlas tady.';

  @override
  String get signInOtherAddress => 'Použít jinou adresu';

  @override
  String signInProvider(String name) {
    return 'Přihlásit se přes $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Přihlášení přes $name nebylo dokončeno.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Tato ústředna zatím nemůže přihlásit aplikaci přes $name. Přihlas se heslem nebo se zeptej správce.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Přihlásit se k $name';
  }

  @override
  String get signInUseAppCode => 'Použít kód z aplikace';

  @override
  String get signInUseRecovery => 'Použít obnovovací kód';

  @override
  String get signOut => 'Odhlásit se';

  @override
  String get speaker => 'Reproduktor';

  @override
  String get speechMakeTranscript => 'Přepsat';

  @override
  String get speechMakeTranscriptAgain => 'Přepsat znovu';

  @override
  String get speechSummaryPending => 'Shrnutí se píše.';

  @override
  String get speechSummaryTitle => 'Shrnutí';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Žádný přepis: $reason';
  }

  @override
  String get speechTranscriptPending => 'Přepis se vytváří.';

  @override
  String get speechTranscriptSilent => 'Nikdo v ní nemluvil.';

  @override
  String get speechTranscriptTitle => 'Přepis';

  @override
  String get statusActive => 'Aktivní';

  @override
  String get statusAvailable => 'Dostupný';

  @override
  String get statusAvailableDetail => 'Hovory zvoní na všech tvých zařízeních';

  @override
  String get statusAway => 'Pryč';

  @override
  String get statusAwayDetail => 'Hovory dál zvoní, tým vidí, že jsi pryč';

  @override
  String statusChange(String status) {
    return 'Tvůj stav: $status. Změnit stav';
  }

  @override
  String get statusDnd => 'Nerušit';

  @override
  String get statusDndDetail => 'Hovory jdou do hlasové schránky';

  @override
  String get statusTitle => 'Tvůj stav';

  @override
  String get stop => 'Zastavit';

  @override
  String get systemsAdd => 'Přidat telefonní ústřednu';

  @override
  String systemsDetail(String name, String number) {
    return '$name, linka $number';
  }

  @override
  String get systemsHeading => 'Telefonní ústředny';

  @override
  String get systemsSignedOut => 'Odhlášeno';

  @override
  String get systemsTitle => 'Telefonní ústředna';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Nedávné';

  @override
  String tabsRecentCount(String count) {
    return 'Poslední ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Poslední, $count zmeškaných';
  }

  @override
  String get tabsTeam => 'Tým';

  @override
  String get tabsVoicemail => 'Hlasová schránka';

  @override
  String get teamAllDepartments => 'Všechna oddělení';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Oddělení';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, klapka $number';
  }

  @override
  String get teamEmptyText => 'Tví kolegové a jejich stav se zobrazí tady.';

  @override
  String get teamEmptyTitle => 'Žádní kolegové k zobrazení';

  @override
  String get teamEveryone => 'Všichni';

  @override
  String teamExtensionLine(String number) {
    return 'Klapka $number';
  }

  @override
  String get teamFavourite => 'Oblíbený';

  @override
  String get teamFavouriteFailed => 'Oblíbeného se nepodařilo uložit. Zkuste to znovu.';

  @override
  String get teamFavourites => 'Oblíbené';

  @override
  String get teamFavouritesOnly => 'Zobrazit jen oblíbené';

  @override
  String get teamLoadFailed => 'Kolegy se nepodařilo načíst.';

  @override
  String get teamNobodyMatches => 'Nikdo z týmu neodpovídá.';

  @override
  String get teamNumbers => 'Čísla';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'Telefonuje';

  @override
  String get teamPresenceOnHold => 'Podržen';

  @override
  String get teamPresenceRinging => 'Zvoní';

  @override
  String get teamQueueBreak => 'Na přestávce';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, nikdo nečeká';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count čeká';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active z $total aktivních';
  }

  @override
  String get teamSearch => 'Hledat v týmu';

  @override
  String get teamStatusCustom1 => 'Oběd';

  @override
  String get teamStatusCustom2 => 'Služební cesta';

  @override
  String get teamStatusNote => 'Stav';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get themeLight => 'Světlý';

  @override
  String get today => 'Dnes';

  @override
  String get undo => 'Zpět';

  @override
  String get username => 'Uživatelské jméno';

  @override
  String get voicemailAccessDenied => 'Nemáš oprávnění zobrazit nebo měnit tuto schránku.';

  @override
  String get voicemailActionFailed => 'Nepovedlo se to. Zkus to znovu.';

  @override
  String get voicemailActiveGreeting => 'Aktivní uvítání';

  @override
  String get voicemailAudioFailed => 'Nahrávku se nepodařilo přehrát. Zkus to znovu.';

  @override
  String get voicemailAudioOutput => 'Zvukový výstup';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Zvukový výstup: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Vypnuto: volající nemohou zanechat zprávy';

  @override
  String get voicemailBoxPicker => 'Schránka';

  @override
  String get voicemailCallBack => 'Zavolat zpět';

  @override
  String get voicemailChatUnavailable => 'Chat s tímto kolegou se nepodařilo otevřít.';

  @override
  String get voicemailColCaller => 'Volající';

  @override
  String get voicemailColLength => 'Délka';

  @override
  String get voicemailColReceived => 'Přijato';

  @override
  String get voicemailDelete => 'Smazat zprávu';

  @override
  String get voicemailDeletedDone => 'Zpráva byla smazána.';

  @override
  String get voicemailDeliveryAttach => 'E-mail s nahrávkou';

  @override
  String get voicemailDeliveryAttachDelete => 'E-mail s nahrávkou, potom ji smazat';

  @override
  String get voicemailDeliveryNone => 'Žádný e-mail';

  @override
  String get voicemailDeliveryNotify => 'E-mail s odkazem';

  @override
  String get voicemailEarpiece => 'Sluchátko';

  @override
  String get voicemailEmptyFiltered => 'Filtru neodpovídá žádná zpráva.';

  @override
  String get voicemailEmptyText => 'Zprávy pro tebe a schránky, které smíš poslouchat, se zobrazí tady.';

  @override
  String get voicemailEmptyTitle => 'Žádné zprávy';

  @override
  String get voicemailFilterAll => 'Vše';

  @override
  String get voicemailFilterHeard => 'Poslechnuté';

  @override
  String get voicemailFilterNew => 'Nové';

  @override
  String get voicemailForward => 'Přeposlat';

  @override
  String get voicemailForwardHint => 'Schránka dostane kopii; tato si zprávu ponechá.';

  @override
  String get voicemailForwardPick => 'Vyber schránku';

  @override
  String get voicemailForwardTitle => 'Přeposlat zprávu';

  @override
  String voicemailForwardedDone(String box) {
    return 'Kopie odešla do $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Při hovoru';

  @override
  String get voicemailGreetingBusyHint => 'Hraje, když máš jiný hovor.';

  @override
  String get voicemailGreetingByPhone => 'Namluveno telefonem';

  @override
  String get voicemailGreetingDefault => 'Výchozí hlášení';

  @override
  String get voicemailGreetingDelete => 'Smazat pozdrav';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Smazat pozdrav $greeting? Znovu bude hrát výchozí hlášení.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Smazat tento pozdrav?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Pozdrav $greeting byl smazán.';
  }

  @override
  String get voicemailGreetingName => 'Tvoje jméno';

  @override
  String get voicemailGreetingNameHint => 'Řekne se ve výchozím hlášení místo čísla.';

  @override
  String get voicemailGreetingTemporary => 'Dočasný';

  @override
  String get voicemailGreetingTemporaryHint => 'Hraje místo ostatních, dokud je zapnutý, třeba o dovolené.';

  @override
  String get voicemailGreetingUnavailable => 'Nedostupný';

  @override
  String get voicemailGreetingUnavailableHint => 'Hraje, když nikdo nezvedá nebo není online žádný telefon.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Pozdrav $greeting byl uložen.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Nahráno';

  @override
  String get voicemailGreetingsFailed => 'Pozdravy se nepodařilo načíst.';

  @override
  String get voicemailGreetingsIntro => 'Volající uslyší pozdrav před tónem. Bez vlastního hraje výchozí hlášení.';

  @override
  String get voicemailGroupAdmin => 'Schránka';

  @override
  String get voicemailGroupMenu => 'Přístupové menu';

  @override
  String get voicemailGroupMenuDesc => 'Vytoč na telefonu *97 nebo zavolej zvenku a zadej schránku a její PIN.';

  @override
  String get voicemailGroupTemporary => 'Dočasný pozdrav';

  @override
  String get voicemailHeadphones => 'Sluchátka';

  @override
  String get voicemailLanguageDe => 'Němčina';

  @override
  String get voicemailLanguageDefault => 'Jako oddělení';

  @override
  String get voicemailLanguageEn => 'Angličtina';

  @override
  String get voicemailListFailed => 'Zprávy se nepodařilo načíst.';

  @override
  String get voicemailListen => 'Poslechnout';

  @override
  String get voicemailLoadFailed => 'Tvoje schránky se nepodařilo načíst.';

  @override
  String get voicemailLoadMore => 'Zobrazit další';

  @override
  String get voicemailLockedUntil => 'Zamčeno po chybných PIN až do';

  @override
  String get voicemailMailAddressInvalid => 'Zadej platnou e-mailovou adresu, nebo pole nech prázdné.';

  @override
  String get voicemailMarkHeard => 'Označit jako poslechnuté';

  @override
  String get voicemailMarkNew => 'Označit jako nové';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX potřebuje mikrofon k nahrání uvítání. Povol mikrofon pro NeoPBX v nastavení telefonu a zkus to znovu.';

  @override
  String voicemailNewCount(String count) {
    return '$count nové';
  }

  @override
  String get voicemailNoBox => 'Tvůj účet nemá pobočku, a proto nemá schránku.';

  @override
  String get voicemailNoForwardTargets => 'K přeposlání není dostupná žádná jiná schránka.';

  @override
  String get voicemailPause => 'Pozastavit';

  @override
  String get voicemailPinAgain => 'Stejný PIN ještě jednou';

  @override
  String get voicemailPinChange => 'Změnit PIN…';

  @override
  String get voicemailPinChoose => 'Zvolit PIN…';

  @override
  String get voicemailPinInvalid => 'Zadej 4 až 12 číslic.';

  @override
  String get voicemailPinMismatch => 'Oba PIN nejsou stejné.';

  @override
  String get voicemailPinNew => 'Nový PIN';

  @override
  String get voicemailPinRules =>
      'Jen číslice, aspoň čtyři. Opakované číslice, řady jako 1234 a číslo pobočky jsou odmítnuty.';

  @override
  String get voicemailPinSave => 'Uložit PIN';

  @override
  String get voicemailPinSaved => 'PIN byl uložen.';

  @override
  String get voicemailPinSetHelp => 'Schránka má PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Bez PIN se schránka otevře jen z vlastních telefonů.';

  @override
  String get voicemailPlay => 'Přehrát';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Rychlost přehrávání: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Nahrát znovu';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Nahrát $greeting';
  }

  @override
  String get voicemailRecording => 'Nahrávání';

  @override
  String get voicemailScrubPosition => 'Pozice ve zprávě';

  @override
  String get voicemailSelectMessage => 'Vyber zprávu pro poslech a čtení přepisu.';

  @override
  String get voicemailSetDelivery => 'E-mail o nových zprávách';

  @override
  String get voicemailSetDeliveryHelp => 'Jde na adresu níže, jinak na adresu účtu.';

  @override
  String get voicemailSetEnabled => 'Volající mohou zanechat zprávy';

  @override
  String get voicemailSetEnabledHelp => 'Vypnuto: nikdo se do schránky nedostane a kontrolka zpráv zůstane zhasnutá.';

  @override
  String get voicemailSetLanguage => 'Jazyk hlášení';

  @override
  String get voicemailSetLanguageHelp => 'Co slyší volající a přístupové menu.';

  @override
  String get voicemailSetLocked => 'Zámek';

  @override
  String get voicemailSetMailAddress => 'E-mailová adresa';

  @override
  String get voicemailSetMailAddressHelp => 'Prázdné: adresa tvého účtu.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Říct před zprávou, kdo volal';

  @override
  String get voicemailSetPlayReceivedAt => 'Říct, kdy zpráva přišla';

  @override
  String get voicemailSetSkipPin => 'Bez PIN z mých telefonů';

  @override
  String get voicemailSetSkipPinHelp => '*97 na některém z tvých zařízení otevře schránku hned.';

  @override
  String get voicemailSetTakeUnanswered => 'Přijímat nepřijaté hovory';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Když žádné pravidlo přesměrování nepřevezme hovor, který není přijat, je obsazeno nebo nenajde telefon, skončí tady.';

  @override
  String get voicemailSetTemporary => 'Přehrávat dočasný pozdrav';

  @override
  String get voicemailSetTemporaryHelp => 'Volající ho uslyší místo ostatních pozdravů.';

  @override
  String get voicemailSetTemporaryMissing => 'Nejdřív namluv nebo nahraj dočasný pozdrav.';

  @override
  String get voicemailSettingsSaved => 'Nastavení schránky bylo uloženo.';

  @override
  String get voicemailStateHeard => 'Poslechnuto';

  @override
  String get voicemailStateNew => 'Nové';

  @override
  String get voicemailTabGreetings => 'Pozdravy';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Hlasová schránka, $count nové';
  }

  @override
  String get voicemailTabSettings => 'Nastavení';

  @override
  String get voicemailUnknownCaller => 'Neznámý volající';

  @override
  String get voicemailUnlock => 'Ukončit zámek';

  @override
  String get voicemailUnlocked => 'Zámek byl ukončen.';

  @override
  String get yesterday => 'Včera';
}
