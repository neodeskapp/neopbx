// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get addAddress => 'Adress';

  @override
  String get addChecking => 'Kontrollerar adressen';

  @override
  String get addErrorCertificate => 'Certifikatet för den här adressen är inte giltigt, så appen ansluter inte.';

  @override
  String get addErrorEmpty => 'Skriv adressen först.';

  @override
  String get addErrorHttp => 'Appen ansluter bara via https.';

  @override
  String get addErrorInvalid => 'Det här är ingen adress. Skriv den som pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adressen går inte att nå. Kontrollera den och anslutningen.';

  @override
  String get addErrorNotNeopbx => 'Ingen NeoPBX svarar på den här adressen.';

  @override
  String get addText => 'Skriv adressen till ditt telefonsystem. Din administratör kan säga vad den är.';

  @override
  String get answer => 'Svara';

  @override
  String get askFirst => 'Fråga först';

  @override
  String get audio => 'Ljud';

  @override
  String get backToCall => 'Tillbaka till samtalet';

  @override
  String get barSettings => 'Inställningar';

  @override
  String barSystem(String name) {
    return 'Telefonsystem: $name. Byt';
  }

  @override
  String get call => 'Ring';

  @override
  String get callAddNow => 'Lägg till i samtalet';

  @override
  String get callAddPerson => 'Lägg till person';

  @override
  String get callAddTitle => 'Lägg till en person i samtalet';

  @override
  String callCalledYou(String number) {
    return 'Ringde dig från $number';
  }

  @override
  String get callControls => 'Samtalsknappar';

  @override
  String get callFindColleague => 'Hitta en kollega';

  @override
  String get callGood => 'Bra anslutning';

  @override
  String get callHangUp => 'Lägg på';

  @override
  String callHeldRow(String name) {
    return '$name, parkerat. Byt till det här samtalet';
  }

  @override
  String get callHereNow => 'Det här samtalet är här nu';

  @override
  String get callHoldAnswer => 'Parkera och svara';

  @override
  String callIncomingFrom(String name) {
    return 'Inkommande samtal från $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Inkommande på $line';
  }

  @override
  String get callJoin => 'Slå ihop';

  @override
  String get callMicOpen => 'Öppna telefonens inställningar';

  @override
  String get callMicText =>
      'NeoPBX behöver mikrofonen för att ringa och ta emot samtal. Slå på Mikrofon för NeoPBX i telefonens inställningar och kom sedan tillbaka.';

  @override
  String get callMicTitle => 'Tillåt mikrofonen';

  @override
  String get callMove => 'Flytta det här samtalet';

  @override
  String get callMoveBack => 'Flytta tillbaka till den här telefonen';

  @override
  String get callMoveCall => 'Flytta samtalet';

  @override
  String get callNoise => 'Brusreducering';

  @override
  String callNowOn(String device) {
    return 'Nu på $device';
  }

  @override
  String callOnHold(String time) {
    return 'Parkerat $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'På $line från $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Återansluter, $seconds s';
  }

  @override
  String get callReply => 'Svara med ett meddelande';

  @override
  String get callReplyBusy => 'Jag sitter i ett annat samtal. Lämna gärna ett meddelande.';

  @override
  String get callReplyChat => 'Kan du skicka ett chattmeddelande till mig?';

  @override
  String get callReplyLater => 'Jag ringer tillbaka om några minuter.';

  @override
  String get callReplyOwn => 'Eller skriv ett eget';

  @override
  String get callReplySend => 'Skicka och avvisa';

  @override
  String callReplyTitle(String name) {
    return 'Svara $name';
  }

  @override
  String get callResume => 'Återuppta';

  @override
  String get callSecondCall => 'Andra samtalet';

  @override
  String get callSendNow => 'Koppla vidare nu';

  @override
  String get callSendVoicemail => 'Skicka till röstbrevlådan';

  @override
  String get callSwap => 'Växla';

  @override
  String get callTonesSent => 'Skickade toner';

  @override
  String get callTransfer => 'Koppla vidare';

  @override
  String callTransferTitle(String name) {
    return 'Koppla vidare $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Svag anslutning';

  @override
  String get callWeakNote => 'Svag anslutning: ditt nätverk tappar ljud';

  @override
  String callWith(String name) {
    return 'Samtal med $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Du ringde $number';
  }

  @override
  String get cancel => 'Avbryt';

  @override
  String get chatActionFailed => 'Det gick inte. Försök igen.';

  @override
  String get chatAddMember => 'Lägg till';

  @override
  String get chatAddPeople => 'Lägg till personer';

  @override
  String get chatAttach => 'Bifoga filer';

  @override
  String get chatAttachedFiles => 'Bifogade filer';

  @override
  String get chatBackToList => 'Tillbaka till konversationerna';

  @override
  String get chatCameraUnavailable => 'Ingen kamera finns tillgänglig på den här enheten.';

  @override
  String get chatCancelEdit => 'Avbryt redigering';

  @override
  String get chatCancelReply => 'Avbryt svar';

  @override
  String get chatChooseFile => 'Välj en fil';

  @override
  String get chatChooseMembers => 'Välj medlemmarna';

  @override
  String get chatChoosePerson => 'Välj en person';

  @override
  String get chatChoosePhoto => 'Välj ett foto';

  @override
  String get chatClose => 'Markera som klar';

  @override
  String get chatCloseText =>
      'Den försvinner från de öppna listorna. Ett nytt meddelande från personen startar en ny konversation.';

  @override
  String chatCloseTitle(String title) {
    return 'Markera $title som klar?';
  }

  @override
  String get chatClosedDone => 'Konversationen markerades som klar.';

  @override
  String get chatClosedNotice => 'Den här konversationen är klar. Öppna den igen för att svara.';

  @override
  String get chatContactOptedOut => 'Vill inte ha meddelanden (STOP)';

  @override
  String get chatConversationActions => 'Konversationsåtgärder';

  @override
  String get chatConversations => 'Konversationer';

  @override
  String get chatCopied => 'Kopierade till urklipp';

  @override
  String get chatCopy => 'Kopiera';

  @override
  String get chatDayToday => 'Idag';

  @override
  String get chatDayYesterday => 'Igår';

  @override
  String get chatDelete => 'Ta bort';

  @override
  String get chatDeleteMessage => 'Ta bort meddelande';

  @override
  String get chatDeleteMessageText =>
      'Alla i konversationen ser att ett meddelande togs bort. Texten och filerna är borta.';

  @override
  String get chatDeleteMessageTitle => 'Ta bort det här meddelandet?';

  @override
  String get chatDeleteText => 'Alla meddelanden och filer i konversationen tas bort för alla.';

  @override
  String chatDeleteTitle(String title) {
    return 'Ta bort $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Levererat';

  @override
  String get chatDeliveryFailed => 'Inte levererat';

  @override
  String get chatDeliveryQueued => 'Väntar på att skickas';

  @override
  String get chatDeliverySent => 'Skickat';

  @override
  String get chatDepartment => 'Avdelning';

  @override
  String get chatDepartmentConversation => 'Alla på avdelningen';

  @override
  String chatDraftPrefix(String text) {
    return 'Utkast: $text';
  }

  @override
  String get chatEdit => 'Redigera';

  @override
  String get chatEdited => 'ändrat';

  @override
  String get chatEditing => 'Redigerar ditt meddelande';

  @override
  String get chatEmptyText => 'Chattar med dina kollegor och meddelanden utifrån visas här.';

  @override
  String get chatEmptyTitle => 'Inga konversationer än';

  @override
  String get chatExtension => 'Anknytning';

  @override
  String get chatFileOpenFailed => 'Filen kunde inte öppnas.';

  @override
  String chatFileTooLarge(String max) {
    return 'Filen är större än $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Den här filtypen är inte tillåten.';

  @override
  String chatFilesCount(String count) {
    return 'Filer: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Högst $max filer per meddelande.';
  }

  @override
  String get chatForbidden => 'Du har inte behörighet till detta.';

  @override
  String get chatGroupTitle => 'Gruppens namn';

  @override
  String get chatLeave => 'Lämna';

  @override
  String get chatLeaveText => 'Du ser inte längre gruppen och dess meddelanden.';

  @override
  String chatLeaveTitle(String title) {
    return 'Lämna $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Länken kunde inte öppnas.';

  @override
  String get chatLoadFailed => 'Chatten kunde inte läsas in.';

  @override
  String get chatLoadOlder => 'Läs in äldre meddelanden';

  @override
  String get chatLoadingConversations => 'Läser in konversationer.';

  @override
  String get chatLoadingMembers => 'Läser in medlemmar.';

  @override
  String get chatLoadingMessages => 'Läser in meddelanden.';

  @override
  String get chatLoadingPeople => 'Läser in personer.';

  @override
  String chatLost(String title) {
    return 'Du ser inte längre konversationen $title.';
  }

  @override
  String get chatMakeAdmin => 'Gör till administratör';

  @override
  String get chatMakeMember => 'Gör till medlem';

  @override
  String get chatMakeOwner => 'Överlåt gruppen';

  @override
  String chatMemberActions(String name) {
    return 'Åtgärder för $name';
  }

  @override
  String get chatMembers => 'Medlemmar';

  @override
  String chatMembersCount(String count) {
    return 'Medlemmar: $count';
  }

  @override
  String get chatMembersFailed => 'Medlemmarna kunde inte läsas in.';

  @override
  String chatMembersTitle(String title) {
    return 'Medlemmar i $title';
  }

  @override
  String get chatMessageActions => 'Meddelandeåtgärder';

  @override
  String get chatMessageDeleted => 'Det här meddelandet togs bort.';

  @override
  String chatMessageTo(String title) {
    return 'Meddelande till $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Meddelanden med $title';
  }

  @override
  String get chatMessagesMatching => 'Meddelanden';

  @override
  String get chatMute => 'Stäng av ljud';

  @override
  String get chatMuted => 'Ljud av. Du hör bara av den när ett meddelande nämner dig.';

  @override
  String get chatNew => 'Ny konversation';

  @override
  String get chatNewDirect => 'En person';

  @override
  String get chatNewGroup => 'En grupp';

  @override
  String get chatNewKind => 'Konversation med';

  @override
  String get chatNewMessage => 'Nytt meddelande';

  @override
  String chatNewMessageFrom(String name) {
    return 'Nytt meddelande från $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Ny konversation';

  @override
  String get chatNoConversation => 'Ingen konversation öppen';

  @override
  String get chatNoConversationsFiltered => 'Ingen konversation matchar.';

  @override
  String get chatNoMembers => 'Inga medlemmar.';

  @override
  String get chatNoMessages => 'Inga meddelanden ännu. Skriv det första.';

  @override
  String get chatNoPeople => 'Det finns ingen du kan chatta med ännu.';

  @override
  String get chatNoPeopleFound => 'Ingen matchar.';

  @override
  String get chatNoPermission => 'Du har inte behörighet att göra detta. Fråga en administratör.';

  @override
  String get chatNoSmsNumbers => 'Inget av dina nummer tar emot SMS ännu.';

  @override
  String get chatNotificationChannel => 'Chattmeddelanden';

  @override
  String get chatNotificationReply => 'Svara';

  @override
  String get chatNotificationReplyHint => 'Skriv ett svar';

  @override
  String get chatNumbersFailed => 'SMS-numren kunde inte läsas in.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Väntar på anslutning';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Öppna';

  @override
  String get chatOpenFile => 'Öppna fil';

  @override
  String get chatPeopleFailed => 'Personerna kunde inte läsas in.';

  @override
  String chatPersonInfo(String name) {
    return 'Uppgifter för $name';
  }

  @override
  String get chatPick => 'Välj en konversation i listan.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Snabbsvar';

  @override
  String get chatReadOnlyNotice => 'Ta konversationen för att svara.';

  @override
  String chatRemoveFile(String name) {
    return 'Ta bort $name';
  }

  @override
  String get chatRemoveMember => 'Ta bort';

  @override
  String get chatRemoveMemberText => 'De ser inte längre gruppen och dess meddelanden.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get chatRename => 'Byt namn';

  @override
  String get chatRenameTitle => 'Byt namn på gruppen';

  @override
  String get chatReopen => 'Öppna igen';

  @override
  String get chatReply => 'Svara';

  @override
  String chatReplyingTo(String name) {
    return 'Svarar $name';
  }

  @override
  String get chatRetry => 'Försök igen';

  @override
  String get chatRoleAdmin => 'Administratör';

  @override
  String get chatRoleMember => 'Medlem';

  @override
  String get chatRoleOwner => 'Ägare';

  @override
  String get chatSaveEdit => 'Spara';

  @override
  String get chatSaveFile => 'Spara fil';

  @override
  String get chatSearchConversations => 'Sök konversationer';

  @override
  String get chatSearchPeople => 'Sök personer';

  @override
  String get chatSeen => 'Sett';

  @override
  String get chatSend => 'Skicka';

  @override
  String get chatSendFailed => 'Meddelandet kunde inte skickas.';

  @override
  String get chatSending => 'Skickar';

  @override
  String get chatShowAll => 'Alla';

  @override
  String get chatShowClosed => 'Avslutade';

  @override
  String get chatShowExternal => 'Kunder';

  @override
  String get chatShowLabel => 'Visa';

  @override
  String get chatShowMine => 'Mina';

  @override
  String get chatShowTeam => 'Team';

  @override
  String get chatShowWaiting => 'Väntar';

  @override
  String get chatSignedOut => 'Logga in igen för att läsa och skicka meddelanden.';

  @override
  String get chatSmsFirstMessage => 'Första meddelandet';

  @override
  String get chatSmsFrom => 'Skicka från';

  @override
  String get chatSmsTo => 'Till nummer';

  @override
  String get chatSmsToHint => 'Som du slår det, till exempel 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS till $number';
  }

  @override
  String get chatSomeone => 'Någon';

  @override
  String get chatStart => 'Starta';

  @override
  String get chatStartFailed => 'Konversationen kunde inte startas.';

  @override
  String get chatStateActive => 'Övertagen';

  @override
  String get chatStateClosed => 'Avslutad';

  @override
  String get chatStateWaiting => 'Väntar';

  @override
  String chatSystemClosed(String name) {
    return '$name markerade konversationen som klar.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Stängd efter $days dagar utan meddelande.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name vill ha meddelanden igen.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name bad om att inte få fler meddelanden.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name startade gruppen $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name bytte namn på gruppen till $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name lade till $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name lämnade gruppen.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name tog bort $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name gjorde $member till administratör.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name gjorde $member till medlem.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name överlät gruppen till $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name öppnade konversationen igen.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name tog konversationen.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name skickade tillbaka konversationen till $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name lämnade över konversationen till $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Ta över';

  @override
  String get chatTakePhoto => 'Ta ett foto';

  @override
  String chatTakenBy(String name) {
    return 'hos $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Meddelandet är längre än $max tecken.';
  }

  @override
  String get chatTranscriptHint => 'Lämna tomt för att inte skicka något mejl.';

  @override
  String get chatTranscriptTo => 'Mejla konversationsloggen till';

  @override
  String get chatTransfer => 'Lämna över';

  @override
  String chatTransferBack(String name) {
    return 'Tillbaka till $name, där den första som svarar tar den';
  }

  @override
  String get chatTransferFailed => 'Konversationen kunde inte lämnas över.';

  @override
  String chatTransferTitle(String title) {
    return 'Lämna över $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Personer som skriver: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name skriver.';
  }

  @override
  String get chatUnmute => 'Slå på ljud';

  @override
  String get chatUploadFailed => 'Filen kunde inte laddas upp.';

  @override
  String chatUploading(String percent) {
    return 'Laddar upp, $percent %';
  }

  @override
  String get chatWriteMessage => 'Skriv ett meddelande';

  @override
  String get chatYou => 'Du';

  @override
  String chatYouNamed(String name) {
    return '$name (du)';
  }

  @override
  String get close => 'Stäng';

  @override
  String get commonBack => 'Tillbaka';

  @override
  String get commonContinue => 'Fortsätt';

  @override
  String get commonDone => 'Klar';

  @override
  String get commonNobodyMatches => 'Ingen matchar.';

  @override
  String get decline => 'Avvisa';

  @override
  String dialCallAgain(String name, String number) {
    return 'Ring $name igen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Ring $name';
  }

  @override
  String get dialErase => 'Radera sista tecknet';

  @override
  String dialExtension(String number) {
    return 'Anknytning $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ring, fyller i $name';
  }

  @override
  String get dialHash => 'Fyrkant';

  @override
  String get dialNothingTyped => 'Inget skrivet';

  @override
  String get dialPad => 'Knappsats för uppringning';

  @override
  String get dialPlaceholder => 'Skriv ett namn eller nummer';

  @override
  String get dialPlus => 'Lägg till ett plustecken';

  @override
  String get dialStar => 'Stjärna';

  @override
  String get hold => 'Parkera';

  @override
  String get keypad => 'Knappsats';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Ljud av';

  @override
  String get password => 'Lösenord';

  @override
  String get recentEmptyText => 'Samtal du ringer och tar emot på någon av dina enheter visas här.';

  @override
  String get recentEmptyTitle => 'Inga samtal än';

  @override
  String get recentOpenDialPad => 'Öppna knappsatsen';

  @override
  String get record => 'Spela in';

  @override
  String get recoveryCode => 'Återställningskod';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsClose => 'Stäng inställningar';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLicences => 'Licenser';

  @override
  String get settingsRemove => 'Ta bort från den här telefonen';

  @override
  String get settingsRemoveText =>
      'Appen loggar ut och glömmer det här telefonsystemet. Du kan lägga till det igen senare.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String get settingsSameAsPhone => 'Samma som telefonen';

  @override
  String get settingsSignInAgain => 'Logga in igen';

  @override
  String get settingsTitle => 'Inställningar';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get signIn => 'Logga in';

  @override
  String get signInCode => 'Kod';

  @override
  String get signInCodeText =>
      'Öppna din autentiseringsapp och ange de sex siffror den visar för det här telefonsystemet.';

  @override
  String get signInCodeTitle => 'Ange koden';

  @override
  String get signInErrorUnknown => 'Något gick fel. Försök igen.';

  @override
  String get signInMustEnrol =>
      'Ditt telefonsystem kräver först en andra faktor. Ställ in den i webbkonsolen och logga sedan in här.';

  @override
  String get signInOtherAddress => 'Använd en annan adress';

  @override
  String signInProvider(String name) {
    return 'Logga in med $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Inloggningen via $name slutfördes inte.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Det här telefonsystemet kan ännu inte logga in appen via $name. Logga in med ditt lösenord eller fråga din administratör.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Logga in på $name';
  }

  @override
  String get signInUseAppCode => 'Använd koden från appen';

  @override
  String get signInUseRecovery => 'Använd en återställningskod';

  @override
  String get signOut => 'Logga ut';

  @override
  String get speaker => 'Högtalare';

  @override
  String get statusAvailable => 'Tillgänglig';

  @override
  String get statusAvailableDetail => 'Samtal ringer på alla dina enheter';

  @override
  String get statusAway => 'Borta';

  @override
  String get statusAwayDetail => 'Samtal ringer fortfarande, teamet ser att du är borta';

  @override
  String statusChange(String status) {
    return 'Din status: $status. Ändra status';
  }

  @override
  String get statusDnd => 'Stör ej';

  @override
  String get statusDndDetail => 'Samtal går till röstbrevlådan';

  @override
  String get statusTitle => 'Din status';

  @override
  String get systemsAdd => 'Lägg till ett telefonsystem';

  @override
  String systemsDetail(String name, String number) {
    return '$name, anknytning $number';
  }

  @override
  String get systemsHeading => 'Telefonsystem';

  @override
  String get systemsSignedOut => 'Utloggad';

  @override
  String get systemsTitle => 'Telefonsystem';

  @override
  String get tabsChat => 'Chatt';

  @override
  String get tabsRecent => 'Senaste';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Röstbrevlåda';

  @override
  String get teamEmptyText => 'Dina kollegor och deras status visas här.';

  @override
  String get teamEmptyTitle => 'Inga kollegor att visa';

  @override
  String get themeDark => 'Mörkt';

  @override
  String get themeLight => 'Ljust';

  @override
  String get username => 'Användarnamn';

  @override
  String get voicemailEmptyText => 'Meddelanden till dig och de brevlådor du får lyssna på visas här.';

  @override
  String get voicemailEmptyTitle => 'Inga meddelanden';
}
