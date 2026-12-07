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
  String get commonDone => 'Færdig';

  @override
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get decline => 'Afvis';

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
  String get dialPad => 'Opkaldstastatur';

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
  String get recentEmptyText => 'Opkald, du foretager og tager på dine enheder, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen opkald endnu';

  @override
  String get recentOpenDialPad => 'Åbn tastaturet';

  @override
  String get record => 'Optag';

  @override
  String get recoveryCode => 'Gendannelseskode';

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
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Telefonsvarer';

  @override
  String get teamEmptyText => 'Dine kolleger og deres status vises her.';

  @override
  String get teamEmptyTitle => 'Ingen kolleger at vise';

  @override
  String get themeDark => 'Mørk';

  @override
  String get themeLight => 'Lys';

  @override
  String get username => 'Brugernavn';

  @override
  String get voicemailEmptyText => 'Beskeder til dig og de postkasser, du må lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen beskeder';
}
