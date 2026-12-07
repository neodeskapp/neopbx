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
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'Přiložit soubory';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'Na tomto zařízení není dostupný fotoaparát.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'Vybrat soubor';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'Vybrat fotku';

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
  String get chatDeliveryDelivered => 'Doručeno';

  @override
  String get chatDeliveryFailed => 'Nedoručeno';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'Odesláno';

  @override
  String get chatDepartment => 'Oddělení';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'Koncept: $text';
  }

  @override
  String get chatEdit => 'Upravit';

  @override
  String get chatEdited => 'upraveno';

  @override
  String get chatEditing => 'Editing your message';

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
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Nejvýše $max souborů na zprávu.';
  }

  @override
  String get chatForbidden => 'K tomu nemáš oprávnění.';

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
  String get chatLinkOpenFailed => 'Odkaz se nepodařilo otevřít.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'Načíst starší zprávy';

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
  String get chatMembers => 'Členové';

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
  String get chatMessageDeleted => 'Tato zpráva byla smazána.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'Zprávy';

  @override
  String get chatMute => 'Ztlumit';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'Nová konverzace';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'Nová zpráva';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nová konverzace';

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
  String get chatNotificationChannel => 'Zprávy chatu';

  @override
  String get chatNotificationReply => 'Odpovědět';

  @override
  String get chatNotificationReplyHint => 'Napsat odpověď';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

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
  String get chatPeopleFailed => 'The people could not be loaded.';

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
  String get chatReopen => 'Znovu otevřít';

  @override
  String get chatReply => 'Odpovědět';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'Zkusit znovu';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'Uložit soubor';

  @override
  String get chatSearchConversations => 'Hledat konverzace';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'Zobrazeno';

  @override
  String get chatSend => 'Odeslat';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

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
  String get chatStart => 'Zahájit';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'Převzato';

  @override
  String get chatStateClosed => 'Vyřízeno';

  @override
  String get chatStateWaiting => 'Čeká';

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
  String get chatTake => 'Převzít';

  @override
  String get chatTakePhoto => 'Vyfotit';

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
  String get chatUnmute => 'Zrušit ztlumení';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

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
    return '$name (you)';
  }

  @override
  String get close => 'Zavřít';

  @override
  String get commonBack => 'Zpět';

  @override
  String get commonContinue => 'Pokračovat';

  @override
  String get commonDone => 'Hotovo';

  @override
  String get commonNobodyMatches => 'Nikdo neodpovídá.';

  @override
  String get decline => 'Odmítnout';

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
  String get recentEmptyText => 'Hovory, které vedeš a přijímáš na svých zařízeních, se zobrazí tady.';

  @override
  String get recentEmptyTitle => 'Zatím žádné hovory';

  @override
  String get recentOpenDialPad => 'Otevřít klávesnici';

  @override
  String get record => 'Nahrávat';

  @override
  String get recoveryCode => 'Obnovovací kód';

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
  String get tabsTeam => 'Tým';

  @override
  String get tabsVoicemail => 'Hlasová schránka';

  @override
  String get teamEmptyText => 'Tví kolegové a jejich stav se zobrazí tady.';

  @override
  String get teamEmptyTitle => 'Žádní kolegové k zobrazení';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get themeLight => 'Světlý';

  @override
  String get username => 'Uživatelské jméno';

  @override
  String get voicemailEmptyText => 'Zprávy pro tebe a schránky, které smíš poslouchat, se zobrazí tady.';

  @override
  String get voicemailEmptyTitle => 'Žádné zprávy';
}
