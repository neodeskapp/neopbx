// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Danish (`da`).
class AppLocalizationsDa extends AppLocalizations {
  AppLocalizationsDa([String locale = 'da']) : super(locale);

  @override
  String get addAddress => 'Adresse';

  @override
  String get addChecking => 'Tjekker adressen';

  @override
  String get addErrorCertificate => 'Certifikatet for denne adresse er ikke gyldigt, så appen forbinder ikke.';

  @override
  String get addErrorEmpty => 'Skriv adressen først.';

  @override
  String get addErrorHttp => 'Appen forbinder kun via https.';

  @override
  String get addErrorInvalid => 'Det er ikke en adresse. Skriv den som pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adressen kan ikke nås. Tjek den og forbindelsen.';

  @override
  String get addErrorNotNeopbx => 'Ingen NeoPBX svarer på denne adresse.';

  @override
  String get addText => 'Skriv adressen på dit telefonsystem. Din administrator kan fortælle dig den.';

  @override
  String get answer => 'Besvar';

  @override
  String get askFirst => 'Spørg først';

  @override
  String get audio => 'Lyd';

  @override
  String get backToCall => 'Tilbage til opkaldet';

  @override
  String get barSettings => 'Indstillinger';

  @override
  String barSystem(String name) {
    return 'Telefonsystem: $name. Skift';
  }

  @override
  String get call => 'Ring op';

  @override
  String get callAddNow => 'Tilføj til opkaldet';

  @override
  String get callAddPerson => 'Tilføj person';

  @override
  String get callAddTitle => 'Tilføj en person til opkaldet';

  @override
  String callCalledYou(String number) {
    return 'Ringede til dig fra $number';
  }

  @override
  String get callControls => 'Opkaldsknapper';

  @override
  String get callFindColleague => 'Find en kollega';

  @override
  String get callGood => 'God forbindelse';

  @override
  String get callHangUp => 'Læg på';

  @override
  String callHeldRow(String name) {
    return '$name, parkeret. Skift til dette opkald';
  }

  @override
  String get callHereNow => 'Dette opkald er her nu';

  @override
  String get callHoldAnswer => 'Parkér og besvar';

  @override
  String callIncomingFrom(String name) {
    return 'Indgående opkald fra $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Indgående på $line';
  }

  @override
  String get callJoin => 'Saml';

  @override
  String get callMicOpen => 'Åbn telefonens indstillinger';

  @override
  String get callMicText =>
      'NeoPBX skal bruge mikrofonen for at foretage og tage opkald. Slå Mikrofon til for NeoPBX i telefonens indstillinger, og kom så tilbage.';

  @override
  String get callMicTitle => 'Tillad mikrofonen';

  @override
  String get callMove => 'Flyt dette opkald';

  @override
  String get callMoveBack => 'Flyt tilbage til denne telefon';

  @override
  String get callMoveCall => 'Flyt opkald';

  @override
  String get callNoise => 'Støjdæmpning';

  @override
  String callNowOn(String device) {
    return 'Nu på $device';
  }

  @override
  String callOnHold(String time) {
    return 'Parkeret $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'På $line fra $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Genforbinder, $seconds s';
  }

  @override
  String get callReply => 'Svar med en besked';

  @override
  String get callReplyBusy => 'Jeg er i et andet opkald. Læg venligst en besked.';

  @override
  String get callReplyChat => 'Kan du sende mig en chatbesked?';

  @override
  String get callReplyLater => 'Jeg ringer tilbage om et par minutter.';

  @override
  String get callReplyOwn => 'Eller skriv din egen';

  @override
  String get callReplySend => 'Send og afvis';

  @override
  String callReplyTitle(String name) {
    return 'Svar $name';
  }

  @override
  String get callResume => 'Genoptag';

  @override
  String get callSecondCall => 'Andet opkald';

  @override
  String get callSendNow => 'Viderestil nu';

  @override
  String get callSendVoicemail => 'Send til telefonsvarer';

  @override
  String get callSwap => 'Skift';

  @override
  String get callTonesSent => 'Sendte toner';

  @override
  String get callTransfer => 'Viderestil';

  @override
  String callTransferTitle(String name) {
    return 'Viderestil $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Svag forbindelse';

  @override
  String get callWeakDelay => 'Svag forbindelse: din stemme kommer for sent frem';

  @override
  String get callWeakNote => 'Svag forbindelse: dit netværk mister lyd';

  @override
  String callWith(String name) {
    return 'Opkald med $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Du ringede til $number';
  }

  @override
  String get cancel => 'Annuller';

  @override
  String get chatActionFailed => 'Det lykkedes ikke. Prøv igen.';

  @override
  String get chatAddMember => 'Tilføj';

  @override
  String get chatAddPeople => 'Tilføj personer';

  @override
  String get chatAttach => 'Vedhæft filer';

  @override
  String get chatAttachedFiles => 'Vedhæftede filer';

  @override
  String get chatBackToList => 'Tilbage til samtalerne';

  @override
  String get chatCameraUnavailable => 'Der er intet kamera på denne enhed.';

  @override
  String get chatCancelEdit => 'Stop redigering';

  @override
  String get chatCancelReply => 'Stop svar';

  @override
  String get chatChooseFile => 'Vælg en fil';

  @override
  String get chatChooseMembers => 'Vælg medlemmerne';

  @override
  String get chatChoosePerson => 'Vælg en person';

  @override
  String get chatChoosePhoto => 'Vælg et foto';

  @override
  String get chatClose => 'Markér som afsluttet';

  @override
  String get chatCloseText => 'Den fjernes fra de åbne lister. En ny besked fra personen starter en ny samtale.';

  @override
  String chatCloseTitle(String title) {
    return 'Markér $title som afsluttet?';
  }

  @override
  String get chatClosedDone => 'Samtalen blev markeret som afsluttet.';

  @override
  String get chatClosedNotice => 'Denne samtale er afsluttet. Åbn den igen for at svare.';

  @override
  String get chatContactOptedOut => 'Ønsker ikke beskeder (STOP)';

  @override
  String get chatConversationActions => 'Samtalehandlinger';

  @override
  String get chatConversations => 'Samtaler';

  @override
  String get chatCopied => 'Kopieret til udklipsholder';

  @override
  String get chatCopy => 'Kopiér';

  @override
  String get chatDayToday => 'I dag';

  @override
  String get chatDayYesterday => 'I går';

  @override
  String get chatDelete => 'Slet';

  @override
  String get chatDeleteMessage => 'Slet besked';

  @override
  String get chatDeleteMessageText => 'Alle i samtalen ser, at en besked blev slettet. Teksten og filerne er væk.';

  @override
  String get chatDeleteMessageTitle => 'Slet denne besked?';

  @override
  String get chatDeleteText => 'Alle beskeder og filer i samtalen slettes for alle.';

  @override
  String chatDeleteTitle(String title) {
    return 'Slet $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Leveret';

  @override
  String get chatDeliveryFailed => 'Ikke leveret';

  @override
  String get chatDeliveryQueued => 'Venter på at blive sendt';

  @override
  String get chatDeliverySent => 'Sendt';

  @override
  String get chatDepartment => 'Afdeling';

  @override
  String get chatDepartmentConversation => 'Alle i afdelingen';

  @override
  String chatDraftPrefix(String text) {
    return 'Kladde: $text';
  }

  @override
  String get chatEdit => 'Rediger';

  @override
  String get chatEdited => 'ændret';

  @override
  String get chatEditing => 'Redigerer din besked';

  @override
  String get chatEmptyText => 'Chats med dine kolleger og beskeder udefra vises her.';

  @override
  String get chatEmptyTitle => 'Ingen samtaler endnu';

  @override
  String get chatExtension => 'Lokalnummer';

  @override
  String get chatFileOpenFailed => 'Filen kunne ikke åbnes.';

  @override
  String chatFileTooLarge(String max) {
    return 'Filen er større end $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Denne filtype er ikke tilladt.';

  @override
  String chatFilesCount(String count) {
    return 'Filer: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Højst $max filer pr. besked.';
  }

  @override
  String get chatForbidden => 'Du har ikke tilladelse til dette.';

  @override
  String get chatGroupTitle => 'Gruppens navn';

  @override
  String get chatLeave => 'Forlad';

  @override
  String get chatLeaveText => 'Du kan ikke længere se gruppen og dens beskeder.';

  @override
  String chatLeaveTitle(String title) {
    return 'Forlad $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Linket kunne ikke åbnes.';

  @override
  String get chatLoadFailed => 'Chatten kunne ikke indlæses.';

  @override
  String get chatLoadOlder => 'Indlæs ældre beskeder';

  @override
  String get chatLoadingConversations => 'Indlæser samtaler.';

  @override
  String get chatLoadingMembers => 'Indlæser medlemmer.';

  @override
  String get chatLoadingMessages => 'Indlæser beskeder.';

  @override
  String get chatLoadingPeople => 'Indlæser personer.';

  @override
  String chatLost(String title) {
    return 'Du kan ikke længere se samtalen $title.';
  }

  @override
  String get chatMakeAdmin => 'Gør til administrator';

  @override
  String get chatMakeMember => 'Gør til medlem';

  @override
  String get chatMakeOwner => 'Overdrag gruppen';

  @override
  String chatMemberActions(String name) {
    return 'Handlinger for $name';
  }

  @override
  String get chatMembers => 'Medlemmer';

  @override
  String chatMembersCount(String count) {
    return 'Medlemmer: $count';
  }

  @override
  String get chatMembersFailed => 'Medlemmerne kunne ikke indlæses.';

  @override
  String chatMembersTitle(String title) {
    return 'Medlemmer af $title';
  }

  @override
  String get chatMessageActions => 'Beskedhandlinger';

  @override
  String get chatMessageDeleted => 'Denne besked blev slettet.';

  @override
  String chatMessageTo(String title) {
    return 'Besked til $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Beskeder med $title';
  }

  @override
  String get chatMessagesMatching => 'Beskeder';

  @override
  String get chatMute => 'Slå lyd fra';

  @override
  String get chatMuted => 'Lydløs. Du hører kun om den, når en besked nævner dig.';

  @override
  String get chatNew => 'Ny samtale';

  @override
  String get chatNewDirect => 'Én person';

  @override
  String get chatNewGroup => 'En gruppe';

  @override
  String get chatNewKind => 'Samtale med';

  @override
  String get chatNewMessage => 'Ny besked';

  @override
  String chatNewMessageFrom(String name) {
    return 'Ny besked fra $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Ny samtale';

  @override
  String get chatNoConversation => 'Ingen åben samtale';

  @override
  String get chatNoConversationsFiltered => 'Ingen samtale passer.';

  @override
  String get chatNoMembers => 'Ingen medlemmer.';

  @override
  String get chatNoMessages => 'Ingen beskeder endnu. Skriv den første.';

  @override
  String get chatNoPeople => 'Der er endnu ingen, du kan chatte med.';

  @override
  String get chatNoPeopleFound => 'Ingen passer.';

  @override
  String get chatNoPermission => 'Du har ikke tilladelse til dette. Spørg en administrator.';

  @override
  String get chatNoSmsNumbers => 'Ingen af dine numre modtager SMS endnu.';

  @override
  String get chatNotificationChannel => 'Chatbeskeder';

  @override
  String get chatNotificationReply => 'Svar';

  @override
  String get chatNotificationReplyHint => 'Skriv et svar';

  @override
  String get chatNumbersFailed => 'SMS-numrene kunne ikke indlæses.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Venter på forbindelse';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Åbn';

  @override
  String get chatOpenFile => 'Åbn fil';

  @override
  String get chatPeopleFailed => 'Personerne kunne ikke indlæses.';

  @override
  String chatPersonInfo(String name) {
    return 'Detaljer for $name';
  }

  @override
  String get chatPick => 'Vælg en samtale på listen.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Hurtige svar';

  @override
  String get chatReadOnlyNotice => 'Overtag samtalen for at svare.';

  @override
  String chatRemoveFile(String name) {
    return 'Fjern $name';
  }

  @override
  String get chatRemoveMember => 'Fjern';

  @override
  String get chatRemoveMemberText => 'Vedkommende kan ikke længere se gruppen og dens beskeder.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Fjern $name?';
  }

  @override
  String get chatRename => 'Omdøb';

  @override
  String get chatRenameTitle => 'Omdøb gruppen';

  @override
  String get chatReopen => 'Genåbn';

  @override
  String get chatReply => 'Svar';

  @override
  String chatReplyingTo(String name) {
    return 'Svarer $name';
  }

  @override
  String get chatRetry => 'Prøv igen';

  @override
  String get chatRoleAdmin => 'Administrator';

  @override
  String get chatRoleMember => 'Medlem';

  @override
  String get chatRoleOwner => 'Ejer';

  @override
  String get chatSaveEdit => 'Gem';

  @override
  String get chatSaveFile => 'Gem fil';

  @override
  String get chatSearchConversations => 'Søg i samtaler';

  @override
  String get chatSearchPeople => 'Søg efter personer';

  @override
  String get chatSeen => 'Set';

  @override
  String get chatSend => 'Send';

  @override
  String get chatSendFailed => 'Beskeden kunne ikke sendes.';

  @override
  String get chatSending => 'Sender';

  @override
  String get chatShowAll => 'Alle';

  @override
  String get chatShowClosed => 'Afsluttede';

  @override
  String get chatShowExternal => 'Kunder';

  @override
  String get chatShowLabel => 'Vis';

  @override
  String get chatShowMine => 'Mine';

  @override
  String get chatShowTeam => 'Team';

  @override
  String get chatShowWaiting => 'Venter';

  @override
  String get chatSignedOut => 'Log ind igen for at læse og sende beskeder.';

  @override
  String get chatSmsFirstMessage => 'Første besked';

  @override
  String get chatSmsFrom => 'Send fra';

  @override
  String get chatSmsTo => 'Til nummer';

  @override
  String get chatSmsToHint => 'Som du ringer det op, fx 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS til $number';
  }

  @override
  String get chatSomeone => 'Nogen';

  @override
  String get chatStart => 'Start';

  @override
  String get chatStartFailed => 'Samtalen kunne ikke startes.';

  @override
  String get chatStateActive => 'Overtaget';

  @override
  String get chatStateClosed => 'Afsluttet';

  @override
  String get chatStateWaiting => 'Venter';

  @override
  String chatSystemClosed(String name) {
    return '$name markerede samtalen som afsluttet.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Afsluttet efter $days dage uden besked.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name vil gerne have beskeder igen.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name bad om ikke at få flere beskeder.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name oprettede gruppen $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name omdøbte gruppen til $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name tilføjede $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name forlod gruppen.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name fjernede $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name gjorde $member til administrator.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name gjorde $member til medlem.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name overdrog gruppen til $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name åbnede samtalen igen.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name overtog samtalen.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name sendte samtalen tilbage til $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name overdrog samtalen til $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Overtag';

  @override
  String get chatTakePhoto => 'Tag et foto';

  @override
  String chatTakenBy(String name) {
    return 'hos $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Beskeden er længere end $max tegn.';
  }

  @override
  String get chatTranscriptHint => 'Lad feltet være tomt for ikke at sende mail.';

  @override
  String get chatTranscriptTo => 'Send udskriften pr. mail til';

  @override
  String get chatTransfer => 'Overdrag';

  @override
  String chatTransferBack(String name) {
    return 'Tilbage til $name, hvor den første, der svarer, tager den';
  }

  @override
  String get chatTransferFailed => 'Samtalen kunne ikke overdrages.';

  @override
  String chatTransferTitle(String title) {
    return 'Overdrag $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Personer der skriver: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name skriver.';
  }

  @override
  String get chatUnmute => 'Slå lyd til';

  @override
  String get chatUploadFailed => 'Filen kunne ikke uploades.';

  @override
  String chatUploading(String percent) {
    return 'Uploader, $percent %';
  }

  @override
  String get chatWriteMessage => 'Skriv en besked';

  @override
  String get chatYou => 'Dig';

  @override
  String chatYouNamed(String name) {
    return '$name (dig)';
  }

  @override
  String get close => 'Luk';

  @override
  String get commonBack => 'Tilbage';

  @override
  String get commonContinue => 'Fortsæt';

  @override
  String get commonCopied => 'Kopieret til udklipsholder';

  @override
  String get commonDone => 'Færdig';

  @override
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get commonRefresh => 'Opdater';

  @override
  String get commonRetry => 'Prøv igen';

  @override
  String get commonToday => 'I dag';

  @override
  String get commonYesterday => 'I går';

  @override
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Privat';

  @override
  String get contactKindMobile => 'Mobil';

  @override
  String get contactKindOther => 'Andet';

  @override
  String get contactKindWork => 'Arbejde';

  @override
  String get decline => 'Afvis';

  @override
  String get deleteLabel => 'Slet';

  @override
  String dialCallAgain(String name, String number) {
    return 'Ring til $name igen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Ring til $name';
  }

  @override
  String get dialErase => 'Slet det sidste tegn';

  @override
  String dialExtension(String number) {
    return 'Lokalnummer $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ring, udfylder $name';
  }

  @override
  String get dialHash => 'Firkant';

  @override
  String get dialNothingTyped => 'Intet skrevet';

  @override
  String get dialPad => 'Taltastatur';

  @override
  String get dialPlaceholder => 'Skriv et navn eller nummer';

  @override
  String get dialPlus => 'Tilføj et plustegn';

  @override
  String get dialStar => 'Stjerne';

  @override
  String get hold => 'Parkér';

  @override
  String get keypad => 'Tastatur';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Slå lyd fra';

  @override
  String get password => 'Adgangskode';

  @override
  String get queuesActionFailed => 'Det lykkedes ikke. Prøv igen.';

  @override
  String get queuesEndBreak => 'Afslut pause';

  @override
  String get queuesLogInAll => 'Log ind i alle';

  @override
  String get queuesLogOutAll => 'Log ud af alle';

  @override
  String get queuesLoggedIn => 'Logget ind';

  @override
  String queuesLoggedInTo(String name) {
    return 'Logget ind i $name';
  }

  @override
  String get queuesMineFailed => 'Dine køer kunne ikke indlæses.';

  @override
  String get queuesOnBreakSince => 'På pause siden';

  @override
  String get queuesStateAvailable => 'Ledig';

  @override
  String get queuesStateBusy => 'I samtale';

  @override
  String get queuesStateLoggedOut => 'Logget ud';

  @override
  String get queuesStateOnBreak => 'På pause';

  @override
  String get queuesStateRinging => 'Ringer';

  @override
  String get queuesStateWrapUp => 'Efterbehandling';

  @override
  String get queuesTakeBreak => 'Hold pause';

  @override
  String get queuesTitle => 'Mine køer';

  @override
  String get readOnlyPage => 'Du kan se denne side, men ikke ændre den.';

  @override
  String get recentAddContact => 'Tilføj til kontakter';

  @override
  String get recentAll => 'Alle';

  @override
  String get recentCallBack => 'Ring tilbage';

  @override
  String get recentContactsDenied => 'Tillad kontakter i telefonens indstillinger for at gemme dette nummer.';

  @override
  String get recentCopyNumber => 'Kopiér nummer';

  @override
  String get recentDetailFailed => 'Opkaldets detaljer kunne ikke hentes.';

  @override
  String get recentEarpiece => 'Ørestykke';

  @override
  String get recentElsewhere => 'Besvaret af en anden';

  @override
  String get recentEmptyIncoming => 'Ingen indgående opkald.';

  @override
  String get recentEmptyMissed => 'Ingen ubesvarede opkald.';

  @override
  String get recentEmptyOutgoing => 'Ingen udgående opkald.';

  @override
  String get recentEmptyText => 'Opkald, du foretager og tager på dine enheder, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen opkald endnu';

  @override
  String get recentFactCall => 'Opkald';

  @override
  String get recentFactDevice => 'Enhed';

  @override
  String get recentFactLength => 'Længde';

  @override
  String get recentFactLine => 'Linje';

  @override
  String get recentFactQuality => 'Kvalitet';

  @override
  String get recentFactQueue => 'Kø';

  @override
  String get recentFactWhen => 'Hvornår';

  @override
  String get recentHiddenNumber => 'Skjult nummer';

  @override
  String get recentIncoming => 'Indgående';

  @override
  String recentKindIncoming(String number) {
    return 'Indgående, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Indgående på $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Ubesvaret, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Udgående, $number';
  }

  @override
  String get recentLoadFailed => 'Opkaldene kunne ikke indlæses.';

  @override
  String get recentLoadMore => 'Indlæs flere';

  @override
  String get recentMissed => 'Ubesvaret';

  @override
  String get recentNoExtension => 'Din konto har ikke noget lokalnummer endnu.';

  @override
  String get recentOpenDialPad => 'Åbn tastaturet';

  @override
  String get recentOutgoing => 'Udgående';

  @override
  String get recentPause => 'Pause';

  @override
  String get recentPlay => 'Afspil';

  @override
  String get recentPlayerFailed => 'Lyden kunne ikke afspilles.';

  @override
  String get recentPosition => 'Position';

  @override
  String get recentRecordingForbidden => 'Du kan ikke lytte til optagelser på denne server.';

  @override
  String get recentRecordingProcessing => 'Optagelsen gøres klar.';

  @override
  String get recentRecordingTitle => 'Optagelse';

  @override
  String get recentSavedContact => 'Gemt i kontakter';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Taler $channel';
  }

  @override
  String get recentSummaryTitle => 'Resumé';

  @override
  String get recentTranscribe => 'Transskriber';

  @override
  String get recentTranscriptLoadFailed => 'Transskriptionen kunne ikke indlæses.';

  @override
  String get recentTranscriptNone => 'Der er ingen transskription.';

  @override
  String get recentTranscriptPending => 'Transskriptionen laves.';

  @override
  String get recentTranscriptSilent => 'Ingen talte i den.';

  @override
  String get recentTranscriptTitle => 'Transskription';

  @override
  String get record => 'Optag';

  @override
  String get recoveryCode => 'Gendannelseskode';

  @override
  String get refresh => 'Opdater';

  @override
  String get retry => 'Prøv igen';

  @override
  String get save => 'Gem';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAppearance => 'Udseende';

  @override
  String get settingsClose => 'Luk indstillinger';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsLanguage => 'Sprog';

  @override
  String get settingsLicences => 'Licenser';

  @override
  String get settingsRemove => 'Fjern fra denne telefon';

  @override
  String get settingsRemoveText => 'Appen logger ud og glemmer dette telefonsystem. Du kan tilføje det igen senere.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Fjern $name?';
  }

  @override
  String get settingsSameAsPhone => 'Som telefonen';

  @override
  String get settingsSignInAgain => 'Log ind igen';

  @override
  String get settingsTitle => 'Indstillinger';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get signIn => 'Log ind';

  @override
  String get signInCode => 'Kode';

  @override
  String get signInCodeText => 'Åbn din godkendelsesapp, og indtast de seks cifre, den viser for dette telefonsystem.';

  @override
  String get signInCodeTitle => 'Indtast koden';

  @override
  String get signInErrorUnknown => 'Noget gik galt. Prøv igen.';

  @override
  String get signInMustEnrol =>
      'Dit telefonsystem kræver først en anden faktor. Opsæt den i webkonsollen, og log så ind her.';

  @override
  String get signInOtherAddress => 'Brug en anden adresse';

  @override
  String signInProvider(String name) {
    return 'Log ind med $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Login via $name blev ikke fuldført.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Dette telefonsystem kan endnu ikke logge appen ind via $name. Log ind med din adgangskode, eller spørg din administrator.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Log ind på $name';
  }

  @override
  String get signInUseAppCode => 'Brug koden fra appen';

  @override
  String get signInUseRecovery => 'Brug en gendannelseskode';

  @override
  String get signOut => 'Log ud';

  @override
  String get speaker => 'Højttaler';

  @override
  String get speechMakeTranscript => 'Transskriber';

  @override
  String get speechMakeTranscriptAgain => 'Transskriber igen';

  @override
  String get speechSummaryPending => 'Resuméet skrives.';

  @override
  String get speechSummaryTitle => 'Resumé';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Ingen transskription: $reason';
  }

  @override
  String get speechTranscriptPending => 'Transskriptionen laves.';

  @override
  String get speechTranscriptSilent => 'Ingen talte i den.';

  @override
  String get speechTranscriptTitle => 'Transskription';

  @override
  String get statusActive => 'Aktiv';

  @override
  String get statusAvailable => 'Tilgængelig';

  @override
  String get statusAvailableDetail => 'Opkald ringer på alle dine enheder';

  @override
  String get statusAway => 'Væk';

  @override
  String get statusAwayDetail => 'Opkald ringer stadig, teamet ser, at du er væk';

  @override
  String statusChange(String status) {
    return 'Din status: $status. Skift status';
  }

  @override
  String get statusDnd => 'Forstyr ikke';

  @override
  String get statusDndDetail => 'Opkald går til telefonsvareren';

  @override
  String get statusTitle => 'Din status';

  @override
  String get stop => 'Stop';

  @override
  String get systemsAdd => 'Tilføj et telefonsystem';

  @override
  String systemsDetail(String name, String number) {
    return '$name, lokalnummer $number';
  }

  @override
  String get systemsHeading => 'Telefonsystemer';

  @override
  String get systemsSignedOut => 'Logget ud';

  @override
  String get systemsTitle => 'Telefonsystem';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Seneste';

  @override
  String tabsRecentCount(String count) {
    return 'Seneste ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Seneste, $count ubesvarede';
  }

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Telefonsvarer';

  @override
  String get teamAllDepartments => 'Alle afdelinger';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Afdeling';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, lokalnummer $number';
  }

  @override
  String get teamEmptyText => 'Dine kolleger og deres status vises her.';

  @override
  String get teamEmptyTitle => 'Ingen kolleger at vise';

  @override
  String get teamEveryone => 'Alle';

  @override
  String teamExtensionLine(String number) {
    return 'Lokalnummer $number';
  }

  @override
  String get teamFavourite => 'Favorit';

  @override
  String get teamFavouriteFailed => 'Kunne ikke gemme favoritten. Prøv igen.';

  @override
  String get teamFavourites => 'Favoritter';

  @override
  String get teamFavouritesOnly => 'Vis kun favoritter';

  @override
  String get teamLoadFailed => 'Kollegerne kunne ikke indlæses.';

  @override
  String get teamNobodyMatches => 'Ingen på holdet matcher.';

  @override
  String get teamNumbers => 'Numre';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'I et opkald';

  @override
  String get teamPresenceOnHold => 'Parkeret';

  @override
  String get teamPresenceRinging => 'Ringer';

  @override
  String get teamQueueBreak => 'På pause';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, ingen venter';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count venter';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active af $total aktive';
  }

  @override
  String get teamSearch => 'Søg i holdet';

  @override
  String get teamStatusCustom1 => 'Frokost';

  @override
  String get teamStatusCustom2 => 'Forretningsrejse';

  @override
  String get teamStatusNote => 'Status';

  @override
  String get themeDark => 'Mørk';

  @override
  String get themeLight => 'Lys';

  @override
  String get today => 'I dag';

  @override
  String get undo => 'Fortryd';

  @override
  String get username => 'Brugernavn';

  @override
  String get voicemailAccessDenied => 'Du har ikke tilladelse til at se eller ændre denne telefonsvarer.';

  @override
  String get voicemailActionFailed => 'Det lykkedes ikke. Prøv igen.';

  @override
  String get voicemailActiveGreeting => 'Aktiv hilsen';

  @override
  String get voicemailAudioFailed => 'Optagelsen kunne ikke afspilles. Prøv igen.';

  @override
  String get voicemailAudioOutput => 'Lydudgang';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Lydudgang: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Fra: opkaldere kan ikke lægge beskeder';

  @override
  String get voicemailBoxPicker => 'Telefonsvarer';

  @override
  String get voicemailCallBack => 'Ring tilbage';

  @override
  String get voicemailChatUnavailable => 'Kunne ikke åbne chat med denne kollega.';

  @override
  String get voicemailColCaller => 'Opkalder';

  @override
  String get voicemailColLength => 'Længde';

  @override
  String get voicemailColReceived => 'Modtaget';

  @override
  String get voicemailDelete => 'Slet besked';

  @override
  String get voicemailDeletedDone => 'Beskeden blev slettet.';

  @override
  String get voicemailDeliveryAttach => 'En mail med optagelsen';

  @override
  String get voicemailDeliveryAttachDelete => 'En mail med optagelsen, og slet den bagefter';

  @override
  String get voicemailDeliveryNone => 'Ingen mail';

  @override
  String get voicemailDeliveryNotify => 'En mail med et link';

  @override
  String get voicemailEarpiece => 'Ørestykke';

  @override
  String get voicemailEmptyFiltered => 'Ingen besked passer til filteret.';

  @override
  String get voicemailEmptyText => 'Beskeder til dig og de postkasser, du må lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen beskeder';

  @override
  String get voicemailFilterAll => 'Alle';

  @override
  String get voicemailFilterHeard => 'Aflyttet';

  @override
  String get voicemailFilterNew => 'Nye';

  @override
  String get voicemailForward => 'Videresend';

  @override
  String get voicemailForwardHint => 'Telefonsvareren får en kopi; denne beholder beskeden.';

  @override
  String get voicemailForwardPick => 'Vælg en telefonsvarer';

  @override
  String get voicemailForwardTitle => 'Videresend beskeden';

  @override
  String voicemailForwardedDone(String box) {
    return 'En kopi blev sendt til $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Optaget';

  @override
  String get voicemailGreetingBusyHint => 'Afspilles, mens du taler i et andet opkald.';

  @override
  String get voicemailGreetingByPhone => 'Indtalt på telefonen';

  @override
  String get voicemailGreetingDefault => 'Standardbesked';

  @override
  String get voicemailGreetingDelete => 'Slet hilsen';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Slet hilsenen $greeting? Standardbeskeden afspilles igen.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Slet denne hilsen?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Hilsenen $greeting blev slettet.';
  }

  @override
  String get voicemailGreetingName => 'Dit navn';

  @override
  String get voicemailGreetingNameHint => 'Siges i standardbeskeden i stedet for nummeret.';

  @override
  String get voicemailGreetingTemporary => 'Midlertidig';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Afspilles i stedet for de andre, så længe den er slået til, fx i ferien.';

  @override
  String get voicemailGreetingUnavailable => 'Ikke tilgængelig';

  @override
  String get voicemailGreetingUnavailableHint => 'Afspilles, når ingen svarer, eller ingen telefon er online.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Hilsenen $greeting blev gemt.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Uploadet';

  @override
  String get voicemailGreetingsFailed => 'Hilsnerne kunne ikke indlæses.';

  @override
  String get voicemailGreetingsIntro =>
      'Opkaldere hører en hilsen før tonen. Uden din egen afspilles standardbeskeden.';

  @override
  String get voicemailGroupAdmin => 'Telefonsvarer';

  @override
  String get voicemailGroupMenu => 'Opkaldsmenu';

  @override
  String get voicemailGroupMenuDesc =>
      'Tast *97 på en telefon, eller ring ind udefra og indtast telefonsvareren og dens PIN-kode.';

  @override
  String get voicemailGroupTemporary => 'Midlertidig hilsen';

  @override
  String get voicemailHeadphones => 'Hovedtelefoner';

  @override
  String get voicemailLanguageDe => 'Tysk';

  @override
  String get voicemailLanguageDefault => 'Som afdelingen';

  @override
  String get voicemailLanguageEn => 'Engelsk';

  @override
  String get voicemailListFailed => 'Beskederne kunne ikke indlæses.';

  @override
  String get voicemailListen => 'Lyt';

  @override
  String get voicemailLoadFailed => 'Dine telefonsvarere kunne ikke indlæses.';

  @override
  String get voicemailLoadMore => 'Vis flere';

  @override
  String get voicemailLockedUntil => 'Spærret efter forkerte PIN-koder indtil';

  @override
  String get voicemailMailAddressInvalid => 'Indtast en gyldig mailadresse, eller lad feltet være tomt.';

  @override
  String get voicemailMarkHeard => 'Markér som aflyttet';

  @override
  String get voicemailMarkNew => 'Markér som ny';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX skal bruge mikrofonen til at optage en hilsen. Slå Mikrofon til for NeoPBX i telefonens indstillinger, og prøv igen.';

  @override
  String voicemailNewCount(String count) {
    return '$count nye';
  }

  @override
  String get voicemailNoBox => 'Din konto har intet lokalnummer og derfor ingen telefonsvarer.';

  @override
  String get voicemailNoForwardTargets => 'Ingen anden telefonsvarer er tilgængelig at videresende til.';

  @override
  String get voicemailPause => 'Pause';

  @override
  String get voicemailPinAgain => 'Den samme PIN-kode igen';

  @override
  String get voicemailPinChange => 'Skift PIN-kode…';

  @override
  String get voicemailPinChoose => 'Vælg en PIN-kode…';

  @override
  String get voicemailPinInvalid => 'Indtast 4 til 12 cifre.';

  @override
  String get voicemailPinMismatch => 'De to PIN-koder er ikke ens.';

  @override
  String get voicemailPinNew => 'Ny PIN-kode';

  @override
  String get voicemailPinRules =>
      'Kun cifre, mindst fire. Gentagne cifre, rækker som 1234 og lokalnummerets nummer afvises.';

  @override
  String get voicemailPinSave => 'Gem PIN-kode';

  @override
  String get voicemailPinSaved => 'PIN-koden blev gemt.';

  @override
  String get voicemailPinSetHelp => 'Telefonsvareren har en PIN-kode.';

  @override
  String get voicemailPinUnsetHelp => 'Uden PIN-kode åbner telefonsvareren kun fra sine egne telefoner.';

  @override
  String get voicemailPlay => 'Afspil';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Afspilningshastighed: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Optag igen';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Optag $greeting';
  }

  @override
  String get voicemailRecording => 'Optager';

  @override
  String get voicemailScrubPosition => 'Position i beskeden';

  @override
  String get voicemailSelectMessage => 'Vælg en besked for at lytte og læse udskriften.';

  @override
  String get voicemailSetDelivery => 'Mail om nye beskeder';

  @override
  String get voicemailSetDeliveryHelp => 'Går til adressen nedenfor, ellers til kontoens adresse.';

  @override
  String get voicemailSetEnabled => 'Opkaldere kan lægge beskeder';

  @override
  String get voicemailSetEnabledHelp => 'Fra: ingen når telefonsvareren, og beskedlampen forbliver slukket.';

  @override
  String get voicemailSetLanguage => 'Sprog for beskederne';

  @override
  String get voicemailSetLanguageHelp => 'Hvad opkaldere og opkaldsmenuen hører.';

  @override
  String get voicemailSetLocked => 'Spærring';

  @override
  String get voicemailSetMailAddress => 'Mailadresse';

  @override
  String get voicemailSetMailAddressHelp => 'Tom: din kontos adresse.';

  @override
  String get voicemailSetPin => 'PIN-kode';

  @override
  String get voicemailSetPlayCallerId => 'Sig, hvem der ringede, før en besked';

  @override
  String get voicemailSetPlayReceivedAt => 'Sig, hvornår en besked kom';

  @override
  String get voicemailSetSkipPin => 'Ingen PIN-kode fra mine egne telefoner';

  @override
  String get voicemailSetSkipPinHelp => '*97 på en af dine enheder åbner telefonsvareren med det samme.';

  @override
  String get voicemailSetTakeUnanswered => 'Tag opkald, som ingen besvarer';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Når ingen viderestillingsregel tager et opkald, der ikke besvares, er optaget eller ikke finder en telefon, ender det her.';

  @override
  String get voicemailSetTemporary => 'Afspil den midlertidige hilsen';

  @override
  String get voicemailSetTemporaryHelp => 'Opkaldere hører den i stedet for de andre hilsner.';

  @override
  String get voicemailSetTemporaryMissing => 'Indtal eller upload først en midlertidig hilsen.';

  @override
  String get voicemailSettingsSaved => 'Indstillinger for telefonsvareren er gemt.';

  @override
  String get voicemailStateHeard => 'Aflyttet';

  @override
  String get voicemailStateNew => 'Ny';

  @override
  String get voicemailTabGreetings => 'Hilsner';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Telefonsvarer, $count nye';
  }

  @override
  String get voicemailTabSettings => 'Indstillinger';

  @override
  String get voicemailUnknownCaller => 'Ukendt opkalder';

  @override
  String get voicemailUnlock => 'Afslut spærring';

  @override
  String get voicemailUnlocked => 'Spærringen blev afsluttet.';

  @override
  String get yesterday => 'I går';
}
