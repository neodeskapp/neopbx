// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get addAddress => 'Adres';

  @override
  String get addChecking => 'Adres controleren';

  @override
  String get addErrorCertificate => 'Het certificaat van dit adres is niet geldig, dus de app maakt geen verbinding.';

  @override
  String get addErrorEmpty => 'Typ eerst het adres.';

  @override
  String get addErrorHttp => 'De app maakt alleen verbinding via https.';

  @override
  String get addErrorInvalid => 'Dit is geen adres. Typ het zoals pbx.example.com.';

  @override
  String get addErrorNetwork => 'Het adres is niet bereikbaar. Controleer het adres en de verbinding.';

  @override
  String get addErrorNotNeopbx => 'Op dit adres antwoordt geen NeoPBX.';

  @override
  String get addText => 'Typ het adres van je telefooncentrale. Je beheerder kan je zeggen wat het is.';

  @override
  String get answer => 'Aannemen';

  @override
  String get askFirst => 'Eerst vragen';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Terug naar het gesprek';

  @override
  String get barSettings => 'Instellingen';

  @override
  String barSystem(String name) {
    return 'Telefooncentrale: $name. Wisselen';
  }

  @override
  String get call => 'Bellen';

  @override
  String get callAddNow => 'Aan gesprek toevoegen';

  @override
  String get callAddPerson => 'Persoon toevoegen';

  @override
  String get callAddTitle => 'Een persoon aan het gesprek toevoegen';

  @override
  String callCalledYou(String number) {
    return 'Belde je vanaf $number';
  }

  @override
  String get callControls => 'Gespreksbediening';

  @override
  String get callFindColleague => 'Collega zoeken';

  @override
  String get callGood => 'Goede verbinding';

  @override
  String get callHangUp => 'Ophangen';

  @override
  String callHeldRow(String name) {
    return '$name, in de wacht. Naar dit gesprek wisselen';
  }

  @override
  String get callHereNow => 'Dit gesprek is nu hier';

  @override
  String get callHoldAnswer => 'In de wacht zetten en opnemen';

  @override
  String callIncomingFrom(String name) {
    return 'Inkomend gesprek van $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Inkomend op $line';
  }

  @override
  String get callJoin => 'Samenvoegen';

  @override
  String get callMicOpen => 'Instellingen van de telefoon openen';

  @override
  String get callMicText =>
      'NeoPBX heeft de microfoon nodig om te bellen en gesprekken aan te nemen. Zet Microfoon voor NeoPBX aan in de instellingen van de telefoon en kom dan terug.';

  @override
  String get callMicTitle => 'Microfoon toestaan';

  @override
  String get callMove => 'Dit gesprek verplaatsen';

  @override
  String get callMoveBack => 'Terug naar deze telefoon';

  @override
  String get callMoveCall => 'Gesprek verplaatsen';

  @override
  String get callNoise => 'Ruisonderdrukking';

  @override
  String callNowOn(String device) {
    return 'Nu op $device';
  }

  @override
  String callOnHold(String time) {
    return 'In de wacht $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Op $line van $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Opnieuw verbinden, $seconds s';
  }

  @override
  String get callReply => 'Antwoorden met een bericht';

  @override
  String get callReplyBusy => 'Ik zit in een ander gesprek. Laat een bericht achter.';

  @override
  String get callReplyChat => 'Kun je me een chatbericht sturen?';

  @override
  String get callReplyLater => 'Ik bel je over een paar minuten terug.';

  @override
  String get callReplyOwn => 'Of schrijf zelf iets';

  @override
  String get callReplySend => 'Versturen en weigeren';

  @override
  String callReplyTitle(String name) {
    return '$name antwoorden';
  }

  @override
  String get callResume => 'Hervatten';

  @override
  String get callSecondCall => 'Tweede gesprek';

  @override
  String get callSendNow => 'Nu doorverbinden';

  @override
  String get callSendVoicemail => 'Naar voicemail';

  @override
  String get callSwap => 'Wisselen';

  @override
  String get callTonesSent => 'Verstuurde tonen';

  @override
  String get callTransfer => 'Doorverbinden';

  @override
  String callTransferTitle(String name) {
    return '$name doorverbinden';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Zwakke verbinding';

  @override
  String get callWeakNote => 'Zwakke verbinding: je netwerk verliest geluid';

  @override
  String callWith(String name) {
    return 'Gesprek met $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Je belde $number';
  }

  @override
  String get cancel => 'Annuleren';

  @override
  String get chatActionFailed => 'That did not work. Try again.';

  @override
  String get chatAddMember => 'Add';

  @override
  String get chatAddPeople => 'Add people';

  @override
  String get chatAttach => 'Bestanden bijvoegen';

  @override
  String get chatAttachedFiles => 'Attached files';

  @override
  String get chatBackToList => 'Back to the conversations';

  @override
  String get chatCameraUnavailable => 'Op dit apparaat is geen camera beschikbaar.';

  @override
  String get chatCancelEdit => 'Stop editing';

  @override
  String get chatCancelReply => 'Stop replying';

  @override
  String get chatChooseFile => 'Kies een bestand';

  @override
  String get chatChooseMembers => 'Choose the members';

  @override
  String get chatChoosePerson => 'Choose a person';

  @override
  String get chatChoosePhoto => 'Kies een foto';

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
  String get chatConversations => 'Gesprekken';

  @override
  String get chatCopied => 'Gekopieerd naar klembord';

  @override
  String get chatCopy => 'Kopiëren';

  @override
  String get chatDayToday => 'Vandaag';

  @override
  String get chatDayYesterday => 'Gisteren';

  @override
  String get chatDelete => 'Verwijderen';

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
  String get chatDeliveryDelivered => 'Afgeleverd';

  @override
  String get chatDeliveryFailed => 'Niet afgeleverd';

  @override
  String get chatDeliveryQueued => 'Waiting to go out';

  @override
  String get chatDeliverySent => 'Verstuurd';

  @override
  String get chatDepartment => 'Afdeling';

  @override
  String get chatDepartmentConversation => 'Everyone in the department';

  @override
  String chatDraftPrefix(String text) {
    return 'Concept: $text';
  }

  @override
  String get chatEdit => 'Bewerken';

  @override
  String get chatEdited => 'bewerkt';

  @override
  String get chatEditing => 'Editing your message';

  @override
  String get chatEmptyText => 'Chats met je collega’s en berichten van buiten verschijnen hier.';

  @override
  String get chatEmptyTitle => 'Nog geen gesprekken in de chat';

  @override
  String get chatExtension => 'Toestelnummer';

  @override
  String get chatFileOpenFailed => 'Het bestand kon niet worden geopend.';

  @override
  String chatFileTooLarge(String max) {
    return 'Het bestand is groter dan $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Dit bestandstype is niet toegestaan.';

  @override
  String chatFilesCount(String count) {
    return 'Files: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Maximaal $max bestanden per bericht.';
  }

  @override
  String get chatForbidden => 'Je hebt hier geen toestemming voor.';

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
  String get chatLinkOpenFailed => 'De link kon niet worden geopend.';

  @override
  String get chatLoadFailed => 'The chat could not be loaded.';

  @override
  String get chatLoadOlder => 'Oudere berichten laden';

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
  String get chatMembers => 'Leden';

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
  String get chatMessageDeleted => 'Dit bericht is verwijderd.';

  @override
  String chatMessageTo(String title) {
    return 'Message to $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Messages with $title';
  }

  @override
  String get chatMessagesMatching => 'Berichten';

  @override
  String get chatMute => 'Dempen';

  @override
  String get chatMuted => 'Muted. You hear of it only when a message names you.';

  @override
  String get chatNew => 'Nieuw gesprek';

  @override
  String get chatNewDirect => 'One person';

  @override
  String get chatNewGroup => 'A group';

  @override
  String get chatNewKind => 'Conversation with';

  @override
  String get chatNewMessage => 'Nieuw bericht';

  @override
  String chatNewMessageFrom(String name) {
    return 'New message from $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nieuw gesprek';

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
  String get chatNotificationChannel => 'Chatberichten';

  @override
  String get chatNotificationReply => 'Beantwoorden';

  @override
  String get chatNotificationReplyHint => 'Schrijf een antwoord';

  @override
  String get chatNumbersFailed => 'The SMS numbers could not be loaded.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Wacht op verbinding';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Openen';

  @override
  String get chatOpenFile => 'Bestand openen';

  @override
  String get chatPeopleFailed => 'The people could not be loaded.';

  @override
  String chatPersonInfo(String name) {
    return 'Details voor $name';
  }

  @override
  String get chatPick => 'Kies een gesprek uit de lijst.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Snelle antwoorden';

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
  String get chatReopen => 'Heropenen';

  @override
  String get chatReply => 'Beantwoorden';

  @override
  String chatReplyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String get chatRetry => 'Opnieuw proberen';

  @override
  String get chatRoleAdmin => 'Admin';

  @override
  String get chatRoleMember => 'Member';

  @override
  String get chatRoleOwner => 'Owner';

  @override
  String get chatSaveEdit => 'Save';

  @override
  String get chatSaveFile => 'Bestand opslaan';

  @override
  String get chatSearchConversations => 'Gesprekken zoeken';

  @override
  String get chatSearchPeople => 'Search people';

  @override
  String get chatSeen => 'Gezien';

  @override
  String get chatSend => 'Versturen';

  @override
  String get chatSendFailed => 'The message could not be sent.';

  @override
  String get chatSending => 'Sending';

  @override
  String get chatShowAll => 'Alle';

  @override
  String get chatShowClosed => 'Afgehandeld';

  @override
  String get chatShowExternal => 'Klanten';

  @override
  String get chatShowLabel => 'Tonen';

  @override
  String get chatShowMine => 'Mijn';

  @override
  String get chatShowTeam => 'Team';

  @override
  String get chatShowWaiting => 'Wachtend';

  @override
  String get chatSignedOut => 'Log opnieuw in om berichten te lezen en te versturen.';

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
  String get chatStart => 'Starten';

  @override
  String get chatStartFailed => 'The conversation could not be started.';

  @override
  String get chatStateActive => 'Overgenomen';

  @override
  String get chatStateClosed => 'Afgehandeld';

  @override
  String get chatStateWaiting => 'Wacht';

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
  String get chatTake => 'Overnemen';

  @override
  String get chatTakePhoto => 'Maak een foto';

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
  String get chatUnmute => 'Dempen opheffen';

  @override
  String get chatUploadFailed => 'The file could not be uploaded.';

  @override
  String chatUploading(String percent) {
    return 'Uploaden, $percent%';
  }

  @override
  String get chatWriteMessage => 'Schrijf een bericht';

  @override
  String get chatYou => 'Jij';

  @override
  String chatYouNamed(String name) {
    return '$name (you)';
  }

  @override
  String get close => 'Sluiten';

  @override
  String get commonBack => 'Terug';

  @override
  String get commonContinue => 'Doorgaan';

  @override
  String get commonDone => 'Klaar';

  @override
  String get commonNobodyMatches => 'Niemand komt overeen.';

  @override
  String get decline => 'Weigeren';

  @override
  String dialCallAgain(String name, String number) {
    return '$name opnieuw bellen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name bellen';
  }

  @override
  String get dialErase => 'Laatste teken wissen';

  @override
  String dialExtension(String number) {
    return 'Toestel $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Bellen, vult $name in';
  }

  @override
  String get dialHash => 'Hekje';

  @override
  String get dialNothingTyped => 'Niets getypt';

  @override
  String get dialPad => 'Kiestoetsen';

  @override
  String get dialPlaceholder => 'Typ een naam of nummer';

  @override
  String get dialPlus => 'Plusteken toevoegen';

  @override
  String get dialStar => 'Ster';

  @override
  String get hold => 'Wachtstand';

  @override
  String get keypad => 'Toetsenblok';

  @override
  String get microphone => 'Microfoon';

  @override
  String get mute => 'Dempen';

  @override
  String get password => 'Wachtwoord';

  @override
  String get recentEmptyText => 'Gesprekken die je op een van je apparaten voert en aanneemt, verschijnen hier.';

  @override
  String get recentEmptyTitle => 'Nog geen gesprekken';

  @override
  String get recentOpenDialPad => 'Toetsenblok openen';

  @override
  String get record => 'Opnemen';

  @override
  String get recoveryCode => 'Herstelcode';

  @override
  String get settingsAbout => 'Over';

  @override
  String get settingsAppearance => 'Weergave';

  @override
  String get settingsClose => 'Instellingen sluiten';

  @override
  String get settingsGallery => 'Componentengalerij';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsLicences => 'Licenties';

  @override
  String get settingsRemove => 'Van deze telefoon verwijderen';

  @override
  String get settingsRemoveText =>
      'De app meldt zich af en vergeet deze telefooncentrale. Je kunt hem later weer toevoegen.';

  @override
  String settingsRemoveTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get settingsSameAsPhone => 'Zoals de telefoon';

  @override
  String get settingsSignInAgain => 'Opnieuw aanmelden';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String settingsVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get signIn => 'Inloggen';

  @override
  String get signInCode => 'Code';

  @override
  String get signInCodeText =>
      'Open je authenticator-app en voer de zes cijfers in die hij voor deze telefooncentrale toont.';

  @override
  String get signInCodeTitle => 'Voer de code in';

  @override
  String get signInErrorUnknown => 'Er ging iets mis. Probeer het opnieuw.';

  @override
  String get signInMustEnrol =>
      'Je telefooncentrale vraagt eerst om een tweede factor. Stel die in de webconsole in en meld je dan hier aan.';

  @override
  String get signInOtherAddress => 'Ander adres gebruiken';

  @override
  String signInProvider(String name) {
    return 'Aanmelden met $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'De aanmelding via $name is niet afgerond.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Deze telefooncentrale kan de app nog niet aanmelden via $name. Meld je aan met je wachtwoord of vraag het je beheerder.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Aanmelden bij $name';
  }

  @override
  String get signInUseAppCode => 'Code uit de app gebruiken';

  @override
  String get signInUseRecovery => 'Herstelcode gebruiken';

  @override
  String get signOut => 'Afmelden';

  @override
  String get speaker => 'Luidspreker';

  @override
  String get statusAvailable => 'Beschikbaar';

  @override
  String get statusAvailableDetail => 'Gesprekken gaan over op al je apparaten';

  @override
  String get statusAway => 'Afwezig';

  @override
  String get statusAwayDetail => 'Gesprekken gaan nog over, het team ziet dat je afwezig bent';

  @override
  String statusChange(String status) {
    return 'Je status: $status. Status wijzigen';
  }

  @override
  String get statusDnd => 'Niet storen';

  @override
  String get statusDndDetail => 'Gesprekken gaan naar voicemail';

  @override
  String get statusTitle => 'Je status';

  @override
  String get systemsAdd => 'Telefooncentrale toevoegen';

  @override
  String systemsDetail(String name, String number) {
    return '$name, toestel $number';
  }

  @override
  String get systemsHeading => 'Telefooncentrales';

  @override
  String get systemsSignedOut => 'Afgemeld';

  @override
  String get systemsTitle => 'Telefooncentrale';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recent';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Voicemail';

  @override
  String get teamEmptyText => 'Je collega’s en hun status verschijnen hier.';

  @override
  String get teamEmptyTitle => 'Geen collega’s om te tonen';

  @override
  String get themeDark => 'Donker';

  @override
  String get themeLight => 'Licht';

  @override
  String get username => 'Gebruikersnaam';

  @override
  String get voicemailEmptyText => 'Berichten voor jou en de voicemailboxen die je mag beluisteren, verschijnen hier.';

  @override
  String get voicemailEmptyTitle => 'Geen berichten';
}
