// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get addAddress => 'Adresse';

  @override
  String get addChecking => 'Sjekker adressen';

  @override
  String get addErrorCertificate => 'Sertifikatet for denne adressen er ikke gyldig, så appen kobler ikke til.';

  @override
  String get addErrorEmpty => 'Skriv adressen først.';

  @override
  String get addErrorHttp => 'Appen kobler til bare over https.';

  @override
  String get addErrorInvalid => 'Dette er ikke en adresse. Skriv den som pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adressen kan ikke nås. Sjekk den og tilkoblingen.';

  @override
  String get addErrorNotNeopbx => 'Ingen NeoPBX svarer på denne adressen.';

  @override
  String get addText => 'Skriv adressen til telefonsystemet ditt. Administratoren din kan fortelle deg hva den er.';

  @override
  String get answer => 'Svar';

  @override
  String get askFirst => 'Spør først';

  @override
  String get audio => 'Lyd';

  @override
  String get backToCall => 'Tilbake til samtalen';

  @override
  String get barSettings => 'Innstillinger';

  @override
  String barSystem(String name) {
    return 'Telefonsystem: $name. Bytt';
  }

  @override
  String get call => 'Ring';

  @override
  String get callAddNow => 'Legg til i anropet';

  @override
  String get callAddPerson => 'Legg til person';

  @override
  String get callAddTitle => 'Legg til en person i anropet';

  @override
  String callCalledYou(String number) {
    return 'Ringte deg fra $number';
  }

  @override
  String get callControls => 'Samtaleknapper';

  @override
  String get callFindColleague => 'Finn en kollega';

  @override
  String get callGood => 'God forbindelse';

  @override
  String get callHangUp => 'Legg på';

  @override
  String callHeldRow(String name) {
    return '$name, parkert. Bytt til dette anropet';
  }

  @override
  String get callHereNow => 'Dette anropet er her nå';

  @override
  String get callHoldAnswer => 'Parker og svar';

  @override
  String callIncomingFrom(String name) {
    return 'Innkommende anrop fra $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Innkommende på $line';
  }

  @override
  String get callJoin => 'Slå sammen';

  @override
  String get callMicOpen => 'Åpne telefonens innstillinger';

  @override
  String get callMicText =>
      'NeoPBX trenger mikrofonen for å ringe og ta imot anrop. Slå på Mikrofon for NeoPBX i telefonens innstillinger, og kom så tilbake.';

  @override
  String get callMicTitle => 'Tillat mikrofonen';

  @override
  String get callMove => 'Flytt dette anropet';

  @override
  String get callMoveBack => 'Flytt tilbake til denne telefonen';

  @override
  String get callMoveCall => 'Flytt anropet';

  @override
  String get callNoise => 'Støydemping';

  @override
  String callNowOn(String device) {
    return 'Nå på $device';
  }

  @override
  String callOnHold(String time) {
    return 'Parkert $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'På $line fra $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Kobler til igjen, $seconds s';
  }

  @override
  String get callReply => 'Svar med en melding';

  @override
  String get callReplyBusy => 'Jeg er i et annet anrop. Legg gjerne igjen en melding.';

  @override
  String get callReplyChat => 'Kan du sende meg en chatmelding?';

  @override
  String get callReplyLater => 'Jeg ringer deg tilbake om noen minutter.';

  @override
  String get callReplyOwn => 'Eller skriv din egen';

  @override
  String get callReplySend => 'Send og avvis';

  @override
  String callReplyTitle(String name) {
    return 'Svar $name';
  }

  @override
  String get callResume => 'Gjenoppta';

  @override
  String get callSecondCall => 'Andre anrop';

  @override
  String get callSendNow => 'Sett over nå';

  @override
  String get callSendVoicemail => 'Send til talepost';

  @override
  String get callSwap => 'Bytt';

  @override
  String get callTonesSent => 'Sendte toner';

  @override
  String get callTransfer => 'Sett over';

  @override
  String callTransferTitle(String name) {
    return 'Sett over $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Svak forbindelse';

  @override
  String get callWeakNote => 'Svak forbindelse: nettverket ditt mister lyd';

  @override
  String callWith(String name) {
    return 'Anrop med $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Du ringte $number';
  }

  @override
  String get cancel => 'Avbryt';

  @override
  String get chatActionFailed => 'Det gikk ikke. Prøv igjen.';

  @override
  String get chatAddMember => 'Legg til';

  @override
  String get chatAddPeople => 'Legg til personer';

  @override
  String get chatAttach => 'Legg ved filer';

  @override
  String get chatAttachedFiles => 'Vedlagte filer';

  @override
  String get chatBackToList => 'Tilbake til samtalene';

  @override
  String get chatCameraUnavailable => 'Ingen kamera er tilgjengelig på denne enheten.';

  @override
  String get chatCancelEdit => 'Avslutt redigering';

  @override
  String get chatCancelReply => 'Avslutt svar';

  @override
  String get chatChooseFile => 'Velg en fil';

  @override
  String get chatChooseMembers => 'Velg medlemmene';

  @override
  String get chatChoosePerson => 'Velg en person';

  @override
  String get chatChoosePhoto => 'Velg et bilde';

  @override
  String get chatClose => 'Merk som behandlet';

  @override
  String get chatCloseText => 'Den forsvinner fra de åpne listene. En ny melding fra personen starter en ny samtale.';

  @override
  String chatCloseTitle(String title) {
    return 'Merke $title som behandlet?';
  }

  @override
  String get chatClosedDone => 'Samtalen ble merket som behandlet.';

  @override
  String get chatClosedNotice => 'Denne samtalen er behandlet. Åpne den igjen for å svare.';

  @override
  String get chatContactOptedOut => 'Vil ikke ha meldinger (STOP)';

  @override
  String get chatConversationActions => 'Samtalehandlinger';

  @override
  String get chatConversations => 'Samtaler';

  @override
  String get chatCopied => 'Kopiert til utklippstavlen';

  @override
  String get chatCopy => 'Kopier';

  @override
  String get chatDayToday => 'I dag';

  @override
  String get chatDayYesterday => 'I går';

  @override
  String get chatDelete => 'Slett';

  @override
  String get chatDeleteMessage => 'Slett melding';

  @override
  String get chatDeleteMessageText => 'Alle i samtalen ser at en melding ble slettet. Teksten og filene er borte.';

  @override
  String get chatDeleteMessageTitle => 'Slette denne meldingen?';

  @override
  String get chatDeleteText => 'Alle meldinger og filer i samtalen slettes for alle.';

  @override
  String chatDeleteTitle(String title) {
    return 'Slette $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Levert';

  @override
  String get chatDeliveryFailed => 'Ikke levert';

  @override
  String get chatDeliveryQueued => 'Venter på utsending';

  @override
  String get chatDeliverySent => 'Sendt';

  @override
  String get chatDepartment => 'Avdeling';

  @override
  String get chatDepartmentConversation => 'Alle i avdelingen';

  @override
  String chatDraftPrefix(String text) {
    return 'Utkast: $text';
  }

  @override
  String get chatEdit => 'Rediger';

  @override
  String get chatEdited => 'endret';

  @override
  String get chatEditing => 'Redigerer meldingen din';

  @override
  String get chatEmptyText => 'Chatter med kollegene dine og meldinger utenfra vises her.';

  @override
  String get chatEmptyTitle => 'Ingen samtaler ennå';

  @override
  String get chatExtension => 'Internnummer';

  @override
  String get chatFileOpenFailed => 'Filen kunne ikke åpnes.';

  @override
  String chatFileTooLarge(String max) {
    return 'Filen er større enn $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Denne filtypen er ikke tillatt.';

  @override
  String chatFilesCount(String count) {
    return 'Filer: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Høyst $max filer per melding.';
  }

  @override
  String get chatForbidden => 'Du har ikke tillatelse til dette.';

  @override
  String get chatGroupTitle => 'Navn på gruppen';

  @override
  String get chatLeave => 'Forlat';

  @override
  String get chatLeaveText => 'Du ser ikke lenger gruppen og meldingene i den.';

  @override
  String chatLeaveTitle(String title) {
    return 'Forlate $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Lenken kunne ikke åpnes.';

  @override
  String get chatLoadFailed => 'Chatten kunne ikke lastes inn.';

  @override
  String get chatLoadOlder => 'Last inn eldre meldinger';

  @override
  String get chatLoadingConversations => 'Laster samtaler.';

  @override
  String get chatLoadingMembers => 'Laster medlemmer.';

  @override
  String get chatLoadingMessages => 'Laster meldinger.';

  @override
  String get chatLoadingPeople => 'Laster personer.';

  @override
  String chatLost(String title) {
    return 'Du ser ikke lenger samtalen $title.';
  }

  @override
  String get chatMakeAdmin => 'Gjør til administrator';

  @override
  String get chatMakeMember => 'Gjør til medlem';

  @override
  String get chatMakeOwner => 'Overfør gruppen';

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
  String get chatMembersFailed => 'Medlemmene kunne ikke lastes inn.';

  @override
  String chatMembersTitle(String title) {
    return 'Medlemmer i $title';
  }

  @override
  String get chatMessageActions => 'Meldingshandlinger';

  @override
  String get chatMessageDeleted => 'Denne meldingen ble slettet.';

  @override
  String chatMessageTo(String title) {
    return 'Melding til $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Meldinger med $title';
  }

  @override
  String get chatMessagesMatching => 'Meldinger';

  @override
  String get chatMute => 'Demp';

  @override
  String get chatMuted => 'Dempet. Du hører bare fra den når en melding nevner deg.';

  @override
  String get chatNew => 'Ny samtale';

  @override
  String get chatNewDirect => 'Én person';

  @override
  String get chatNewGroup => 'En gruppe';

  @override
  String get chatNewKind => 'Samtale med';

  @override
  String get chatNewMessage => 'Ny melding';

  @override
  String chatNewMessageFrom(String name) {
    return 'Ny melding fra $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Ny samtale';

  @override
  String get chatNoConversation => 'Ingen samtale åpen';

  @override
  String get chatNoConversationsFiltered => 'Ingen samtaler passer.';

  @override
  String get chatNoMembers => 'Ingen medlemmer.';

  @override
  String get chatNoMessages => 'Ingen meldinger ennå. Skriv den første.';

  @override
  String get chatNoPeople => 'Det er ingen du kan chatte med ennå.';

  @override
  String get chatNoPeopleFound => 'Ingen passer.';

  @override
  String get chatNoPermission => 'Du har ikke tillatelse til dette. Spør en administrator.';

  @override
  String get chatNoSmsNumbers => 'Ingen av numrene dine mottar SMS ennå.';

  @override
  String get chatNotificationChannel => 'Chatmeldinger';

  @override
  String get chatNotificationReply => 'Svar';

  @override
  String get chatNotificationReplyHint => 'Skriv et svar';

  @override
  String get chatNumbersFailed => 'SMS-numrene kunne ikke lastes inn.';

  @override
  String get chatOffline => 'Offline';

  @override
  String get chatOfflineQueued => 'Venter på tilkobling';

  @override
  String get chatOnline => 'Online';

  @override
  String get chatOpen => 'Åpne';

  @override
  String get chatOpenFile => 'Åpne fil';

  @override
  String get chatPeopleFailed => 'Personene kunne ikke lastes inn.';

  @override
  String chatPersonInfo(String name) {
    return 'Detaljer for $name';
  }

  @override
  String get chatPick => 'Velg en samtale i listen.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Hurtigsvar';

  @override
  String get chatReadOnlyNotice => 'Ta over samtalen for å svare.';

  @override
  String chatRemoveFile(String name) {
    return 'Fjern $name';
  }

  @override
  String get chatRemoveMember => 'Fjern';

  @override
  String get chatRemoveMemberText => 'Vedkommende ser ikke lenger gruppen og meldingene i den.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Fjerne $name?';
  }

  @override
  String get chatRename => 'Gi nytt navn';

  @override
  String get chatRenameTitle => 'Gi gruppen nytt navn';

  @override
  String get chatReopen => 'Åpne igjen';

  @override
  String get chatReply => 'Svar';

  @override
  String chatReplyingTo(String name) {
    return 'Svarer til $name';
  }

  @override
  String get chatRetry => 'Prøv igjen';

  @override
  String get chatRoleAdmin => 'Administrator';

  @override
  String get chatRoleMember => 'Medlem';

  @override
  String get chatRoleOwner => 'Eier';

  @override
  String get chatSaveEdit => 'Lagre';

  @override
  String get chatSaveFile => 'Lagre fil';

  @override
  String get chatSearchConversations => 'Søk i samtaler';

  @override
  String get chatSearchPeople => 'Søk etter personer';

  @override
  String get chatSeen => 'Sett';

  @override
  String get chatSend => 'Send';

  @override
  String get chatSendFailed => 'Meldingen kunne ikke sendes.';

  @override
  String get chatSending => 'Sender';

  @override
  String get chatShowAll => 'Alle';

  @override
  String get chatShowClosed => 'Avsluttet';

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
  String get chatSignedOut => 'Logg inn igjen for å lese og sende meldinger.';

  @override
  String get chatSmsFirstMessage => 'Første melding';

  @override
  String get chatSmsFrom => 'Send fra';

  @override
  String get chatSmsTo => 'Til nummer';

  @override
  String get chatSmsToHint => 'Slik du slår det, for eksempel 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS til $number';
  }

  @override
  String get chatSomeone => 'Noen';

  @override
  String get chatStart => 'Start';

  @override
  String get chatStartFailed => 'Samtalen kunne ikke startes.';

  @override
  String get chatStateActive => 'Overtatt';

  @override
  String get chatStateClosed => 'Avsluttet';

  @override
  String get chatStateWaiting => 'Venter';

  @override
  String chatSystemClosed(String name) {
    return '$name merket samtalen som behandlet.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Lukket etter $days dager uten melding.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name vil ha meldinger igjen.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name ba om å ikke få flere meldinger.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name startet gruppen $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name ga gruppen nytt navn: $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name la til $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name forlot gruppen.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name fjernet $member.';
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
    return '$name overførte gruppen til $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name åpnet samtalen igjen.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name tok over samtalen.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name sendte samtalen tilbake til $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name sendte samtalen videre til $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Ta over';

  @override
  String get chatTakePhoto => 'Ta et bilde';

  @override
  String chatTakenBy(String name) {
    return 'hos $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Meldingen er lengre enn $max tegn.';
  }

  @override
  String get chatTranscriptHint => 'La feltet stå tomt for å ikke sende e-post.';

  @override
  String get chatTranscriptTo => 'Send samtaleloggen på e-post til';

  @override
  String get chatTransfer => 'Send videre';

  @override
  String chatTransferBack(String name) {
    return 'Tilbake til $name, der den første som svarer tar den';
  }

  @override
  String get chatTransferFailed => 'Samtalen kunne ikke sendes videre.';

  @override
  String chatTransferTitle(String title) {
    return 'Send $title videre';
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
  String get chatUnmute => 'Opphev demping';

  @override
  String get chatUploadFailed => 'Filen kunne ikke lastes opp.';

  @override
  String chatUploading(String percent) {
    return 'Laster opp, $percent %';
  }

  @override
  String get chatWriteMessage => 'Skriv en melding';

  @override
  String get chatYou => 'Du';

  @override
  String chatYouNamed(String name) {
    return '$name (deg)';
  }

  @override
  String get close => 'Lukk';

  @override
  String get commonBack => 'Tilbake';

  @override
  String get commonContinue => 'Fortsett';

  @override
  String get commonDone => 'Ferdig';

  @override
  String get commonNobodyMatches => 'Ingen passer.';

  @override
  String get decline => 'Avvis';

  @override
  String dialCallAgain(String name, String number) {
    return 'Ring $name igjen, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Ring $name';
  }

  @override
  String get dialErase => 'Slett siste tegn';

  @override
  String dialExtension(String number) {
    return 'Internnummer $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Ring, fyller inn $name';
  }

  @override
  String get dialHash => 'Firkant';

  @override
  String get dialNothingTyped => 'Ingenting skrevet';

  @override
  String get dialPad => 'Tastatur for oppringing';

  @override
  String get dialPlaceholder => 'Skriv et navn eller nummer';

  @override
  String get dialPlus => 'Legg til et plusstegn';

  @override
  String get dialStar => 'Stjerne';

  @override
  String get hold => 'Sett på vent';

  @override
  String get keypad => 'Tastatur';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Demp';

  @override
  String get password => 'Passord';

  @override
  String get recentEmptyText => 'Anrop du ringer og tar imot på enhetene dine, vises her.';

  @override
  String get recentEmptyTitle => 'Ingen anrop ennå';

  @override
  String get recentOpenDialPad => 'Åpne tastaturet';

  @override
  String get record => 'Ta opp';

  @override
  String get recoveryCode => 'Gjenopprettingskode';

  @override
  String get settingsAbout => 'Om';

  @override
  String get settingsAppearance => 'Utseende';

  @override
  String get settingsClose => 'Lukk innstillinger';

  @override
  String get settingsGallery => 'Komponentgalleri';

  @override
  String get settingsLanguage => 'Språk';

  @override
  String get settingsLicences => 'Lisenser';

  @override
  String get settingsRemove => 'Fjern fra denne telefonen';

  @override
  String get settingsRemoveText =>
      'Appen logger ut og glemmer dette telefonsystemet. Du kan legge det til igjen senere.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Fjerne $name?';
  }

  @override
  String get settingsSameAsPhone => 'Samme som telefonen';

  @override
  String get settingsSignInAgain => 'Logg inn igjen';

  @override
  String get settingsTitle => 'Innstillinger';

  @override
  String settingsVersion(String version) {
    return 'Versjon $version';
  }

  @override
  String get signIn => 'Logg inn';

  @override
  String get signInCode => 'Kode';

  @override
  String get signInCodeText =>
      'Åpne autentiseringsappen din og skriv inn de seks sifrene den viser for dette telefonsystemet.';

  @override
  String get signInCodeTitle => 'Skriv inn koden';

  @override
  String get signInErrorUnknown => 'Noe gikk galt. Prøv igjen.';

  @override
  String get signInMustEnrol =>
      'Telefonsystemet ditt krever først en annen faktor. Sett den opp i nettkonsollen, og logg deretter inn her.';

  @override
  String get signInOtherAddress => 'Bruk en annen adresse';

  @override
  String signInProvider(String name) {
    return 'Logg inn med $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Påloggingen via $name ble ikke fullført.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Dette telefonsystemet kan ennå ikke logge appen inn via $name. Logg inn med passordet ditt, eller spør administratoren din.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Logg inn på $name';
  }

  @override
  String get signInUseAppCode => 'Bruk koden fra appen';

  @override
  String get signInUseRecovery => 'Bruk en gjenopprettingskode';

  @override
  String get signOut => 'Logg ut';

  @override
  String get speaker => 'Høyttaler';

  @override
  String get statusAvailable => 'Tilgjengelig';

  @override
  String get statusAvailableDetail => 'Anrop ringer på alle enhetene dine';

  @override
  String get statusAway => 'Borte';

  @override
  String get statusAwayDetail => 'Anrop ringer fortsatt, teamet ser at du er borte';

  @override
  String statusChange(String status) {
    return 'Din status: $status. Endre status';
  }

  @override
  String get statusDnd => 'Ikke forstyrr';

  @override
  String get statusDndDetail => 'Anrop går til talepost';

  @override
  String get statusTitle => 'Din status';

  @override
  String get systemsAdd => 'Legg til et telefonsystem';

  @override
  String systemsDetail(String name, String number) {
    return '$name, internnummer $number';
  }

  @override
  String get systemsHeading => 'Telefonsystemer';

  @override
  String get systemsSignedOut => 'Logget ut';

  @override
  String get systemsTitle => 'Telefonsystem';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Siste';

  @override
  String get tabsTeam => 'Team';

  @override
  String get tabsVoicemail => 'Talepost';

  @override
  String get teamEmptyText => 'Kollegene dine og statusen deres vises her.';

  @override
  String get teamEmptyTitle => 'Ingen kolleger å vise';

  @override
  String get themeDark => 'Mørk';

  @override
  String get themeLight => 'Lys';

  @override
  String get username => 'Brukernavn';

  @override
  String get voicemailEmptyText => 'Meldinger til deg og postkassene du kan lytte til, vises her.';

  @override
  String get voicemailEmptyTitle => 'Ingen meldinger';
}
