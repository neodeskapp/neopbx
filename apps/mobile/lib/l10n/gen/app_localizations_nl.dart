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
  String get callControls => 'Gespreksknoppen';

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
  String get callWeakDelay => 'Zwakke verbinding: je stem komt te laat aan';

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
  String get chatActionFailed => 'Dat is niet gelukt. Probeer het opnieuw.';

  @override
  String get chatAddMember => 'Toevoegen';

  @override
  String get chatAddPeople => 'Mensen toevoegen';

  @override
  String get chatAttach => 'Bestanden bijvoegen';

  @override
  String get chatAttachedFiles => 'Bijgevoegde bestanden';

  @override
  String get chatBackToList => 'Terug naar de gesprekken';

  @override
  String get chatCameraUnavailable => 'Op dit apparaat is geen camera beschikbaar.';

  @override
  String get chatCancelEdit => 'Stoppen met bewerken';

  @override
  String get chatCancelReply => 'Stoppen met antwoorden';

  @override
  String get chatChooseFile => 'Kies een bestand';

  @override
  String get chatChooseMembers => 'Kies de leden';

  @override
  String get chatChoosePerson => 'Kies een persoon';

  @override
  String get chatChoosePhoto => 'Kies een foto';

  @override
  String get chatClose => 'Als afgehandeld markeren';

  @override
  String get chatCloseText =>
      'Het gesprek verdwijnt uit de open lijsten. Een nieuw bericht van de persoon start een nieuw gesprek.';

  @override
  String chatCloseTitle(String title) {
    return '$title als afgehandeld markeren?';
  }

  @override
  String get chatClosedDone => 'Het gesprek is als afgehandeld gemarkeerd.';

  @override
  String get chatClosedNotice => 'Dit gesprek is afgehandeld. Open het opnieuw om te antwoorden.';

  @override
  String get chatContactOptedOut => 'Wil geen berichten (STOP)';

  @override
  String get chatConversationActions => 'Gespreksacties';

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
  String get chatDeleteMessage => 'Bericht verwijderen';

  @override
  String get chatDeleteMessageText =>
      'Iedereen in het gesprek ziet dat er een bericht is verwijderd. De tekst en bestanden zijn weg.';

  @override
  String get chatDeleteMessageTitle => 'Dit bericht verwijderen?';

  @override
  String get chatDeleteText => 'Alle berichten en bestanden van het gesprek worden voor iedereen verwijderd.';

  @override
  String chatDeleteTitle(String title) {
    return '$title verwijderen?';
  }

  @override
  String get chatDeliveryDelivered => 'Afgeleverd';

  @override
  String get chatDeliveryFailed => 'Niet afgeleverd';

  @override
  String get chatDeliveryQueued => 'Wacht op verzending';

  @override
  String get chatDeliverySent => 'Verstuurd';

  @override
  String get chatDepartment => 'Afdeling';

  @override
  String get chatDepartmentConversation => 'Iedereen op de afdeling';

  @override
  String chatDraftPrefix(String text) {
    return 'Concept: $text';
  }

  @override
  String get chatEdit => 'Bewerken';

  @override
  String get chatEdited => 'bewerkt';

  @override
  String get chatEditing => 'Je bericht bewerken';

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
    return 'Bestanden: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Maximaal $max bestanden per bericht.';
  }

  @override
  String get chatForbidden => 'Je hebt hier geen toestemming voor.';

  @override
  String get chatGroupTitle => 'Naam van de groep';

  @override
  String get chatLeave => 'Verlaten';

  @override
  String get chatLeaveText => 'Je ziet de groep en de berichten erin niet meer.';

  @override
  String chatLeaveTitle(String title) {
    return '$title verlaten?';
  }

  @override
  String get chatLinkOpenFailed => 'De link kon niet worden geopend.';

  @override
  String get chatLoadFailed => 'De chat kon niet worden geladen.';

  @override
  String get chatLoadOlder => 'Oudere berichten laden';

  @override
  String get chatLoadingConversations => 'Gesprekken laden.';

  @override
  String get chatLoadingMembers => 'Leden laden.';

  @override
  String get chatLoadingMessages => 'Berichten laden.';

  @override
  String get chatLoadingPeople => 'Mensen laden.';

  @override
  String chatLost(String title) {
    return 'Je ziet het gesprek $title niet meer.';
  }

  @override
  String get chatMakeAdmin => 'Beheerder maken';

  @override
  String get chatMakeMember => 'Lid maken';

  @override
  String get chatMakeOwner => 'Groep overdragen';

  @override
  String chatMemberActions(String name) {
    return 'Acties voor $name';
  }

  @override
  String get chatMembers => 'Leden';

  @override
  String chatMembersCount(String count) {
    return 'Leden: $count';
  }

  @override
  String get chatMembersFailed => 'De leden konden niet worden geladen.';

  @override
  String chatMembersTitle(String title) {
    return 'Leden van $title';
  }

  @override
  String get chatMessageActions => 'Berichtacties';

  @override
  String get chatMessageDeleted => 'Dit bericht is verwijderd.';

  @override
  String chatMessageTo(String title) {
    return 'Bericht aan $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Berichten met $title';
  }

  @override
  String get chatMessagesMatching => 'Berichten';

  @override
  String get chatMute => 'Dempen';

  @override
  String get chatMuted => 'Gedempt. Je hoort er alleen van als een bericht jou noemt.';

  @override
  String get chatNew => 'Nieuw gesprek';

  @override
  String get chatNewDirect => 'Eén persoon';

  @override
  String get chatNewGroup => 'Een groep';

  @override
  String get chatNewKind => 'Gesprek met';

  @override
  String get chatNewMessage => 'Nieuw bericht';

  @override
  String chatNewMessageFrom(String name) {
    return 'Nieuw bericht van $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nieuw gesprek';

  @override
  String get chatNoConversation => 'Geen gesprek geopend';

  @override
  String get chatNoConversationsFiltered => 'Geen gesprek komt overeen.';

  @override
  String get chatNoMembers => 'Geen leden.';

  @override
  String get chatNoMessages => 'Nog geen berichten. Schrijf het eerste.';

  @override
  String get chatNoPeople => 'Er is nog niemand met wie je kunt chatten.';

  @override
  String get chatNoPeopleFound => 'Niemand komt overeen.';

  @override
  String get chatNoPermission => 'U hebt geen toestemming om dit te doen. Vraag het een beheerder.';

  @override
  String get chatNoSmsNumbers => 'Geen van je nummers ontvangt nog sms.';

  @override
  String get chatNotificationChannel => 'Chatberichten';

  @override
  String get chatNotificationReply => 'Beantwoorden';

  @override
  String get chatNotificationReplyHint => 'Schrijf een antwoord';

  @override
  String get chatNumbersFailed => 'De sms-nummers konden niet worden geladen.';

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
  String get chatPeopleFailed => 'De mensen konden niet worden geladen.';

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
  String get chatReadOnlyNotice => 'Neem het gesprek aan om te antwoorden.';

  @override
  String chatRemoveFile(String name) {
    return '$name verwijderen';
  }

  @override
  String get chatRemoveMember => 'Verwijderen';

  @override
  String get chatRemoveMemberText => 'Die persoon ziet de groep en de berichten erin niet meer.';

  @override
  String chatRemoveMemberTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get chatRename => 'Hernoemen';

  @override
  String get chatRenameTitle => 'Groep hernoemen';

  @override
  String get chatReopen => 'Heropenen';

  @override
  String get chatReply => 'Beantwoorden';

  @override
  String chatReplyingTo(String name) {
    return 'Antwoord op $name';
  }

  @override
  String get chatRetry => 'Opnieuw proberen';

  @override
  String get chatRoleAdmin => 'Beheerder';

  @override
  String get chatRoleMember => 'Lid';

  @override
  String get chatRoleOwner => 'Eigenaar';

  @override
  String get chatSaveEdit => 'Opslaan';

  @override
  String get chatSaveFile => 'Bestand opslaan';

  @override
  String get chatSearchConversations => 'Gesprekken zoeken';

  @override
  String get chatSearchPeople => 'Mensen zoeken';

  @override
  String get chatSeen => 'Gezien';

  @override
  String get chatSend => 'Versturen';

  @override
  String get chatSendFailed => 'Het bericht kon niet worden verstuurd.';

  @override
  String get chatSending => 'Versturen';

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
  String get chatSmsFirstMessage => 'Eerste bericht';

  @override
  String get chatSmsFrom => 'Verzenden vanaf';

  @override
  String get chatSmsTo => 'Naar nummer';

  @override
  String get chatSmsToHint => 'Zoals je het kiest, bijvoorbeeld 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'Sms naar $number';
  }

  @override
  String get chatSomeone => 'Iemand';

  @override
  String get chatStart => 'Starten';

  @override
  String get chatStartFailed => 'Het gesprek kon niet worden gestart.';

  @override
  String get chatStateActive => 'Overgenomen';

  @override
  String get chatStateClosed => 'Afgehandeld';

  @override
  String get chatStateWaiting => 'Wacht';

  @override
  String chatSystemClosed(String name) {
    return '$name heeft het gesprek als afgehandeld gemarkeerd.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Gesloten na $days dagen zonder bericht.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name wil weer berichten ontvangen.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name wil geen berichten meer ontvangen.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name heeft de groep $title gestart.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name heeft de groep hernoemd naar $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name heeft $member toegevoegd.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name heeft de groep verlaten.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name heeft $member verwijderd.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name heeft $member beheerder gemaakt.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name heeft $member lid gemaakt.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name heeft de groep overgedragen aan $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name heeft het gesprek weer geopend.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name heeft het gesprek overgenomen.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name heeft het gesprek teruggestuurd naar $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name heeft het gesprek overgedragen aan $to.';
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
    return 'bij $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Het bericht is langer dan $max tekens.';
  }

  @override
  String get chatTranscriptHint => 'Laat dit leeg om geen mail te sturen.';

  @override
  String get chatTranscriptTo => 'Transcript mailen naar';

  @override
  String get chatTransfer => 'Overdragen';

  @override
  String chatTransferBack(String name) {
    return 'Terug naar $name, waar de eerste die antwoordt het overneemt';
  }

  @override
  String get chatTransferFailed => 'Het gesprek kon niet worden overgedragen.';

  @override
  String chatTransferTitle(String title) {
    return '$title overdragen';
  }

  @override
  String chatTypingMany(String count) {
    return 'Mensen aan het typen: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name is aan het typen.';
  }

  @override
  String get chatUnmute => 'Dempen opheffen';

  @override
  String get chatUploadFailed => 'Het bestand kon niet worden geüpload.';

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
    return '$name (jij)';
  }

  @override
  String get close => 'Sluiten';

  @override
  String get commonBack => 'Terug';

  @override
  String get commonContinue => 'Doorgaan';

  @override
  String get commonCopied => 'Gekopieerd naar klembord';

  @override
  String get commonDone => 'Klaar';

  @override
  String get commonNobodyMatches => 'Niemand komt overeen.';

  @override
  String get commonRefresh => 'Vernieuwen';

  @override
  String get commonRetry => 'Opnieuw proberen';

  @override
  String get commonToday => 'Vandaag';

  @override
  String get commonYesterday => 'Gisteren';

  @override
  String get contactKindFax => 'Fax';

  @override
  String get contactKindHome => 'Thuis';

  @override
  String get contactKindMobile => 'Mobiel';

  @override
  String get contactKindOther => 'Overig';

  @override
  String get contactKindWork => 'Werk';

  @override
  String get decline => 'Weigeren';

  @override
  String get deleteLabel => 'Verwijderen';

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
  String get dialPad => 'Kiesblok';

  @override
  String get dialPlaceholder => 'Typ een naam of nummer';

  @override
  String get dialPlus => 'Plusteken toevoegen';

  @override
  String get dialStar => 'Ster';

  @override
  String get hold => 'In de wacht';

  @override
  String get keypad => 'Toetsenblok';

  @override
  String get microphone => 'Microfoon';

  @override
  String get mute => 'Dempen';

  @override
  String get password => 'Wachtwoord';

  @override
  String get queuesActionFailed => 'Dat lukte niet. Probeer het opnieuw.';

  @override
  String get queuesEndBreak => 'Pauze beëindigen';

  @override
  String get queuesLogInAll => 'Overal aanmelden';

  @override
  String get queuesLogOutAll => 'Overal afmelden';

  @override
  String get queuesLoggedIn => 'Aangemeld';

  @override
  String queuesLoggedInTo(String name) {
    return 'Aangemeld bij $name';
  }

  @override
  String get queuesMineFailed => 'Je wachtrijen konden niet worden geladen.';

  @override
  String get queuesOnBreakSince => 'Pauze sinds';

  @override
  String get queuesStateAvailable => 'Vrij';

  @override
  String get queuesStateBusy => 'In gesprek';

  @override
  String get queuesStateLoggedOut => 'Afgemeld';

  @override
  String get queuesStateOnBreak => 'Pauze';

  @override
  String get queuesStateRinging => 'Gaat over';

  @override
  String get queuesStateWrapUp => 'Nawerk';

  @override
  String get queuesTakeBreak => 'Pauze nemen';

  @override
  String get queuesTitle => 'Mijn wachtrijen';

  @override
  String get readOnlyPage => 'U kunt deze pagina bekijken, maar niet wijzigen.';

  @override
  String get recentAddContact => 'Toevoegen aan contacten';

  @override
  String get recentAll => 'Alle';

  @override
  String get recentCallBack => 'Terugbellen';

  @override
  String get recentContactsDenied => 'Geef toegang tot contacten in de telefooninstellingen om dit nummer op te slaan.';

  @override
  String get recentCopyNumber => 'Nummer kopiëren';

  @override
  String get recentDetailFailed => 'De details van het gesprek konden niet worden geladen.';

  @override
  String get recentEarpiece => 'Oorstuk';

  @override
  String get recentElsewhere => 'Door iemand anders aangenomen';

  @override
  String get recentEmptyIncoming => 'Geen inkomende gesprekken.';

  @override
  String get recentEmptyMissed => 'Geen gemiste gesprekken.';

  @override
  String get recentEmptyOutgoing => 'Geen uitgaande gesprekken.';

  @override
  String get recentEmptyText => 'Gesprekken die je op een van je apparaten voert en aanneemt, verschijnen hier.';

  @override
  String get recentEmptyTitle => 'Nog geen gesprekken';

  @override
  String get recentFactCall => 'Gesprek';

  @override
  String get recentFactDevice => 'Apparaat';

  @override
  String get recentFactLength => 'Duur';

  @override
  String get recentFactLine => 'Lijn';

  @override
  String get recentFactQuality => 'Kwaliteit';

  @override
  String get recentFactQueue => 'Wachtrij';

  @override
  String get recentFactWhen => 'Wanneer';

  @override
  String get recentHiddenNumber => 'Verborgen nummer';

  @override
  String get recentIncoming => 'Inkomend';

  @override
  String recentKindIncoming(String number) {
    return 'Inkomend, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Inkomend op $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Gemist, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Uitgaand, $number';
  }

  @override
  String get recentLoadFailed => 'De gesprekken konden niet worden geladen.';

  @override
  String get recentLoadMore => 'Meer laden';

  @override
  String get recentMissed => 'Gemist';

  @override
  String get recentNoExtension => 'Je account heeft nog geen toestelnummer.';

  @override
  String get recentOpenDialPad => 'Toetsenblok openen';

  @override
  String get recentOutgoing => 'Uitgaand';

  @override
  String get recentPause => 'Pauzeren';

  @override
  String get recentPlay => 'Afspelen';

  @override
  String get recentPlayerFailed => 'Het geluid kon niet worden afgespeeld.';

  @override
  String get recentPosition => 'Positie';

  @override
  String get recentRecordingForbidden => 'Je kunt op deze server geen opnamen beluisteren.';

  @override
  String get recentRecordingProcessing => 'De opname wordt voorbereid.';

  @override
  String get recentRecordingTitle => 'Opname';

  @override
  String get recentSavedContact => 'Opgeslagen in contacten';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Spreker $channel';
  }

  @override
  String get recentSummaryTitle => 'Samenvatting';

  @override
  String get recentTranscribe => 'Transcriberen';

  @override
  String get recentTranscriptLoadFailed => 'De transcriptie kon niet worden geladen.';

  @override
  String get recentTranscriptNone => 'Er is geen transcriptie.';

  @override
  String get recentTranscriptPending => 'De transcriptie wordt gemaakt.';

  @override
  String get recentTranscriptSilent => 'Er werd niets in gezegd.';

  @override
  String get recentTranscriptTitle => 'Transcriptie';

  @override
  String get record => 'Opnemen';

  @override
  String get recoveryCode => 'Herstelcode';

  @override
  String get refresh => 'Vernieuwen';

  @override
  String get retry => 'Opnieuw';

  @override
  String get save => 'Opslaan';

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
  String get speechMakeTranscript => 'Transcriberen';

  @override
  String get speechMakeTranscriptAgain => 'Opnieuw transcriberen';

  @override
  String get speechSummaryPending => 'De samenvatting wordt geschreven.';

  @override
  String get speechSummaryTitle => 'Samenvatting';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Geen transcriptie: $reason';
  }

  @override
  String get speechTranscriptPending => 'De transcriptie wordt gemaakt.';

  @override
  String get speechTranscriptSilent => 'Er werd niets in gezegd.';

  @override
  String get speechTranscriptTitle => 'Transcriptie';

  @override
  String get statusActive => 'Actief';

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
  String get stop => 'Stoppen';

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
  String tabsRecentCount(String count) {
    return 'Recent ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Recent, $count gemist';
  }

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Voicemail';

  @override
  String get teamAllDepartments => 'Alle afdelingen';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Afdeling';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, toestel $number';
  }

  @override
  String get teamEmptyText => 'Je collega’s en hun status verschijnen hier.';

  @override
  String get teamEmptyTitle => 'Geen collega’s om te tonen';

  @override
  String get teamEveryone => 'Iedereen';

  @override
  String teamExtensionLine(String number) {
    return 'Toestel $number';
  }

  @override
  String get teamFavourite => 'Favoriet';

  @override
  String get teamFavouriteFailed => 'De favoriet kon niet worden opgeslagen. Probeer het opnieuw.';

  @override
  String get teamFavourites => 'Favorieten';

  @override
  String get teamFavouritesOnly => 'Alleen favorieten tonen';

  @override
  String get teamLoadFailed => 'De collega\'s konden niet worden geladen.';

  @override
  String get teamNobodyMatches => 'Niemand in het team komt overeen.';

  @override
  String get teamNumbers => 'Nummers';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'In gesprek';

  @override
  String get teamPresenceOnHold => 'In de wacht';

  @override
  String get teamPresenceRinging => 'Gaat over';

  @override
  String get teamQueueBreak => 'Op pauze';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, niemand in de wacht';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count in de wacht';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active van $total actief';
  }

  @override
  String get teamSearch => 'Team doorzoeken';

  @override
  String get teamStatusCustom1 => 'Lunch';

  @override
  String get teamStatusCustom2 => 'Zakenreis';

  @override
  String get teamStatusNote => 'Status';

  @override
  String get themeDark => 'Donker';

  @override
  String get themeLight => 'Licht';

  @override
  String get today => 'Vandaag';

  @override
  String get undo => 'Ongedaan maken';

  @override
  String get username => 'Gebruikersnaam';

  @override
  String get voicemailAccessDenied => 'Je hebt geen rechten om deze voicemailbox te bekijken of te wijzigen.';

  @override
  String get voicemailActionFailed => 'Dat is niet gelukt. Probeer het opnieuw.';

  @override
  String get voicemailActiveGreeting => 'Actieve begroeting';

  @override
  String get voicemailAudioFailed => 'De opname kon niet worden afgespeeld. Probeer het opnieuw.';

  @override
  String get voicemailAudioOutput => 'Audio-uitvoer';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Audio-uitvoer: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Uit: bellers kunnen geen bericht achterlaten';

  @override
  String get voicemailBoxPicker => 'Voicemailbox';

  @override
  String get voicemailCallBack => 'Terugbellen';

  @override
  String get voicemailChatUnavailable => 'De chat met deze collega kon niet worden geopend.';

  @override
  String get voicemailColCaller => 'Beller';

  @override
  String get voicemailColLength => 'Duur';

  @override
  String get voicemailColReceived => 'Ontvangen';

  @override
  String get voicemailDelete => 'Bericht verwijderen';

  @override
  String get voicemailDeletedDone => 'Het bericht is verwijderd.';

  @override
  String get voicemailDeliveryAttach => 'Een mail met de opname';

  @override
  String get voicemailDeliveryAttachDelete => 'Een mail met de opname, daarna verwijderen';

  @override
  String get voicemailDeliveryNone => 'Geen mail';

  @override
  String get voicemailDeliveryNotify => 'Een mail met een link';

  @override
  String get voicemailEarpiece => 'Oorspeaker';

  @override
  String get voicemailEmptyFiltered => 'Geen bericht past bij het filter.';

  @override
  String get voicemailEmptyText => 'Berichten voor jou en de voicemailboxen die je mag beluisteren, verschijnen hier.';

  @override
  String get voicemailEmptyTitle => 'Geen berichten';

  @override
  String get voicemailFilterAll => 'Alle';

  @override
  String get voicemailFilterHeard => 'Beluisterd';

  @override
  String get voicemailFilterNew => 'Nieuw';

  @override
  String get voicemailForward => 'Doorsturen';

  @override
  String get voicemailForwardHint => 'De voicemailbox krijgt een kopie; deze houdt het bericht.';

  @override
  String get voicemailForwardPick => 'Kies een voicemailbox';

  @override
  String get voicemailForwardTitle => 'Het bericht doorsturen';

  @override
  String voicemailForwardedDone(String box) {
    return 'Er is een kopie naar $box gegaan.';
  }

  @override
  String get voicemailGreetingBusy => 'In gesprek';

  @override
  String get voicemailGreetingBusyHint => 'Speelt terwijl je in een ander gesprek bent.';

  @override
  String get voicemailGreetingByPhone => 'Via de telefoon opgenomen';

  @override
  String get voicemailGreetingDefault => 'Standaardmelding';

  @override
  String get voicemailGreetingDelete => 'Begroeting verwijderen';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'De begroeting $greeting verwijderen? De standaardmelding speelt weer.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Deze begroeting verwijderen?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'De begroeting $greeting is verwijderd.';
  }

  @override
  String get voicemailGreetingName => 'Je naam';

  @override
  String get voicemailGreetingNameHint => 'Wordt in de standaardmelding gezegd in plaats van het nummer.';

  @override
  String get voicemailGreetingTemporary => 'Tijdelijk';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Speelt in plaats van de andere zolang hij aan staat, bijvoorbeeld tijdens vakantie.';

  @override
  String get voicemailGreetingUnavailable => 'Niet bereikbaar';

  @override
  String get voicemailGreetingUnavailableHint => 'Speelt als niemand opneemt of geen telefoon online is.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'De begroeting $greeting is opgeslagen.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Geüpload';

  @override
  String get voicemailGreetingsFailed => 'De begroetingen konden niet worden geladen.';

  @override
  String get voicemailGreetingsIntro =>
      'Bellers horen een begroeting voor de toon. Zonder eigen begroeting speelt de standaardmelding.';

  @override
  String get voicemailGroupAdmin => 'Voicemailbox';

  @override
  String get voicemailGroupMenu => 'Inbelmenu';

  @override
  String get voicemailGroupMenuDesc =>
      'Kies *97 op een telefoon, of bel van buiten in en voer de voicemailbox en de pincode in.';

  @override
  String get voicemailGroupTemporary => 'Tijdelijke begroeting';

  @override
  String get voicemailHeadphones => 'Koptelefoon';

  @override
  String get voicemailLanguageDe => 'Duits';

  @override
  String get voicemailLanguageDefault => 'Zoals de afdeling';

  @override
  String get voicemailLanguageEn => 'Engels';

  @override
  String get voicemailListFailed => 'De berichten konden niet worden geladen.';

  @override
  String get voicemailListen => 'Beluisteren';

  @override
  String get voicemailLoadFailed => 'Je voicemailboxen konden niet worden geladen.';

  @override
  String get voicemailLoadMore => 'Meer tonen';

  @override
  String get voicemailLockedUntil => 'Geblokkeerd na verkeerde pincodes tot';

  @override
  String get voicemailMailAddressInvalid => 'Vul een geldig e-mailadres in of laat het veld leeg.';

  @override
  String get voicemailMarkHeard => 'Markeren als beluisterd';

  @override
  String get voicemailMarkNew => 'Markeren als nieuw';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX heeft de microfoon nodig om een begroeting op te nemen. Zet Microfoon aan voor NeoPBX in de telefooninstellingen en probeer het opnieuw.';

  @override
  String voicemailNewCount(String count) {
    return '$count nieuw';
  }

  @override
  String get voicemailNoBox => 'Je account heeft geen toestel en dus geen voicemailbox.';

  @override
  String get voicemailNoForwardTargets => 'Er is geen andere voicemailbox beschikbaar om naar door te sturen.';

  @override
  String get voicemailPause => 'Pauzeren';

  @override
  String get voicemailPinAgain => 'Dezelfde pincode nog een keer';

  @override
  String get voicemailPinChange => 'Pincode wijzigen…';

  @override
  String get voicemailPinChoose => 'Een pincode kiezen…';

  @override
  String get voicemailPinInvalid => 'Vul 4 tot 12 cijfers in.';

  @override
  String get voicemailPinMismatch => 'De twee pincodes zijn niet gelijk.';

  @override
  String get voicemailPinNew => 'Nieuwe pincode';

  @override
  String get voicemailPinRules =>
      'Alleen cijfers, minstens vier. Herhaalde cijfers, reeksen als 1234 en het nummer van het toestel worden geweigerd.';

  @override
  String get voicemailPinSave => 'Pincode opslaan';

  @override
  String get voicemailPinSaved => 'De pincode is opgeslagen.';

  @override
  String get voicemailPinSetHelp => 'De voicemailbox heeft een pincode.';

  @override
  String get voicemailPinUnsetHelp => 'Zonder pincode opent de voicemailbox alleen vanaf de eigen telefoons.';

  @override
  String get voicemailPlay => 'Afspelen';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Afspeelsnelheid: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Opnieuw opnemen';

  @override
  String voicemailRecordGreeting(String greeting) {
    return '$greeting opnemen';
  }

  @override
  String get voicemailRecording => 'Bezig met opnemen';

  @override
  String get voicemailScrubPosition => 'Positie in bericht';

  @override
  String get voicemailSelectMessage => 'Kies een bericht om te luisteren en het transcript te lezen.';

  @override
  String get voicemailSetDelivery => 'Mail over nieuwe berichten';

  @override
  String get voicemailSetDeliveryHelp => 'Gaat naar het adres hieronder, anders naar het adres van het account.';

  @override
  String get voicemailSetEnabled => 'Bellers kunnen berichten achterlaten';

  @override
  String get voicemailSetEnabledHelp => 'Uit: niemand bereikt de voicemailbox en het berichtlampje blijft uit.';

  @override
  String get voicemailSetLanguage => 'Taal van de meldingen';

  @override
  String get voicemailSetLanguageHelp => 'Wat bellers en het inbelmenu horen.';

  @override
  String get voicemailSetLocked => 'Blokkering';

  @override
  String get voicemailSetMailAddress => 'Mailadres';

  @override
  String get voicemailSetMailAddressHelp => 'Leeg: het adres van je account.';

  @override
  String get voicemailSetPin => 'Pincode';

  @override
  String get voicemailSetPlayCallerId => 'Zeggen wie er belde voor een bericht';

  @override
  String get voicemailSetPlayReceivedAt => 'Zeggen wanneer een bericht binnenkwam';

  @override
  String get voicemailSetSkipPin => 'Geen pincode vanaf mijn eigen telefoons';

  @override
  String get voicemailSetSkipPinHelp => '*97 op een van je apparaten opent de voicemailbox meteen.';

  @override
  String get voicemailSetTakeUnanswered => 'Onbeantwoorde gesprekken aannemen';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Als geen doorschakelregel een gesprek aanneemt dat niet wordt opgenomen, in gesprek is of geen telefoon vindt, eindigt het hier.';

  @override
  String get voicemailSetTemporary => 'De tijdelijke begroeting afspelen';

  @override
  String get voicemailSetTemporaryHelp => 'Bellers horen hem in plaats van de andere begroetingen.';

  @override
  String get voicemailSetTemporaryMissing => 'Neem eerst een tijdelijke begroeting op of upload er een.';

  @override
  String get voicemailSettingsSaved => 'Instellingen van de voicemailbox opgeslagen.';

  @override
  String get voicemailStateHeard => 'Beluisterd';

  @override
  String get voicemailStateNew => 'Nieuw';

  @override
  String get voicemailTabGreetings => 'Begroetingen';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Voicemail, $count nieuw';
  }

  @override
  String get voicemailTabSettings => 'Instellingen';

  @override
  String get voicemailUnknownCaller => 'Onbekende beller';

  @override
  String get voicemailUnlock => 'Blokkering beëindigen';

  @override
  String get voicemailUnlocked => 'De blokkering is beëindigd.';

  @override
  String get yesterday => 'Gisteren';
}
