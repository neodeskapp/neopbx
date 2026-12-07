// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Finnish (`fi`).
class AppLocalizationsFi extends AppLocalizations {
  AppLocalizationsFi([String locale = 'fi']) : super(locale);

  @override
  String get addAddress => 'Osoite';

  @override
  String get addChecking => 'Osoitetta tarkistetaan';

  @override
  String get addErrorCertificate => 'Tämän osoitteen varmenne ei ole kelvollinen, joten sovellus ei muodosta yhteyttä.';

  @override
  String get addErrorEmpty => 'Kirjoita ensin osoite.';

  @override
  String get addErrorHttp => 'Sovellus muodostaa yhteyden vain https:n kautta.';

  @override
  String get addErrorInvalid => 'Tämä ei ole osoite. Kirjoita se muodossa pbx.example.com.';

  @override
  String get addErrorNetwork => 'Osoitteeseen ei saada yhteyttä. Tarkista osoite ja yhteys.';

  @override
  String get addErrorNotNeopbx => 'Tässä osoitteessa ei vastaa NeoPBX.';

  @override
  String get addText => 'Kirjoita puhelinjärjestelmäsi osoite. Ylläpitäjäsi voi kertoa sen.';

  @override
  String get answer => 'Vastaa';

  @override
  String get askFirst => 'Kysy ensin';

  @override
  String get audio => 'Ääni';

  @override
  String get backToCall => 'Takaisin puheluun';

  @override
  String get barSettings => 'Asetukset';

  @override
  String barSystem(String name) {
    return 'Puhelinjärjestelmä: $name. Vaihda';
  }

  @override
  String get call => 'Soita';

  @override
  String get callAddNow => 'Lisää puheluun';

  @override
  String get callAddPerson => 'Lisää henkilö';

  @override
  String get callAddTitle => 'Lisää henkilö puheluun';

  @override
  String callCalledYou(String number) {
    return 'Soitti sinulle numerosta $number';
  }

  @override
  String get callControls => 'Puhelun painikkeet';

  @override
  String get callFindColleague => 'Etsi kollega';

  @override
  String get callGood => 'Hyvä yhteys';

  @override
  String get callHangUp => 'Lopeta puhelu';

  @override
  String callHeldRow(String name) {
    return '$name, pidossa. Vaihda tähän puheluun';
  }

  @override
  String get callHereNow => 'Tämä puhelu on nyt täällä';

  @override
  String get callHoldAnswer => 'Pito ja vastaa';

  @override
  String callIncomingFrom(String name) {
    return 'Saapuva puhelu: $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Saapuva: $line';
  }

  @override
  String get callJoin => 'Yhdistä';

  @override
  String get callMicOpen => 'Avaa puhelimen asetukset';

  @override
  String get callMicText =>
      'NeoPBX tarvitsee mikrofonin puheluiden soittamiseen ja vastaanottamiseen. Ota NeoPBX:n Mikrofoni käyttöön puhelimen asetuksista ja palaa sitten.';

  @override
  String get callMicTitle => 'Salli mikrofoni';

  @override
  String get callMove => 'Siirrä tämä puhelu';

  @override
  String get callMoveBack => 'Siirrä takaisin tähän puhelimeen';

  @override
  String get callMoveCall => 'Siirrä puhelu';

  @override
  String get callNoise => 'Kohinanvaimennus';

  @override
  String callNowOn(String device) {
    return 'Nyt laitteella $device';
  }

  @override
  String callOnHold(String time) {
    return 'Pidossa $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Linjalla $line numerosta $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Yhdistetään uudelleen, $seconds s';
  }

  @override
  String get callReply => 'Vastaa viestillä';

  @override
  String get callReplyBusy => 'Olen toisessa puhelussa. Jätä viesti.';

  @override
  String get callReplyChat => 'Voitko lähettää minulle chat-viestin?';

  @override
  String get callReplyLater => 'Soitan sinulle takaisin muutaman minuutin päästä.';

  @override
  String get callReplyOwn => 'Tai kirjoita oma';

  @override
  String get callReplySend => 'Lähetä ja hylkää';

  @override
  String callReplyTitle(String name) {
    return 'Vastaa: $name';
  }

  @override
  String get callResume => 'Jatka';

  @override
  String get callSecondCall => 'Toinen puhelu';

  @override
  String get callSendNow => 'Siirrä nyt';

  @override
  String get callSendVoicemail => 'Lähetä vastaajaan';

  @override
  String get callSwap => 'Vaihda';

  @override
  String get callTonesSent => 'Lähetetyt äänet';

  @override
  String get callTransfer => 'Siirrä';

  @override
  String callTransferTitle(String name) {
    return 'Siirrä: $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Heikko yhteys';

  @override
  String get callWeakNote => 'Heikko yhteys: verkkosi menettää ääntä';

  @override
  String callWith(String name) {
    return 'Puhelu: $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Soitit numeroon $number';
  }

  @override
  String get cancel => 'Peruuta';

  @override
  String get chatActionFailed => 'Toiminto ei onnistunut. Yritä uudelleen.';

  @override
  String get chatAddMember => 'Lisää';

  @override
  String get chatAddPeople => 'Lisää henkilöitä';

  @override
  String get chatAttach => 'Liitä tiedostoja';

  @override
  String get chatAttachedFiles => 'Liitetiedostot';

  @override
  String get chatBackToList => 'Takaisin keskusteluihin';

  @override
  String get chatCameraUnavailable => 'Tässä laitteessa ei ole kameraa.';

  @override
  String get chatCancelEdit => 'Lopeta muokkaus';

  @override
  String get chatCancelReply => 'Lopeta vastaaminen';

  @override
  String get chatChooseFile => 'Valitse tiedosto';

  @override
  String get chatChooseMembers => 'Valitse jäsenet';

  @override
  String get chatChoosePerson => 'Valitse henkilö';

  @override
  String get chatChoosePhoto => 'Valitse kuva';

  @override
  String get chatClose => 'Merkitse hoidetuksi';

  @override
  String get chatCloseText => 'Se poistuu avoimista luetteloista. Uusi viesti henkilöltä aloittaa uuden keskustelun.';

  @override
  String chatCloseTitle(String title) {
    return 'Merkitäänkö $title hoidetuksi?';
  }

  @override
  String get chatClosedDone => 'Keskustelu merkittiin hoidetuksi.';

  @override
  String get chatClosedNotice => 'Tämä keskustelu on merkitty hoidetuksi. Avaa se uudelleen vastataksesi.';

  @override
  String get chatContactOptedOut => 'Ei halua viestejä (STOP)';

  @override
  String get chatConversationActions => 'Keskustelun toiminnot';

  @override
  String get chatConversations => 'Keskustelut';

  @override
  String get chatCopied => 'Kopioitu leikepöydälle';

  @override
  String get chatCopy => 'Kopioi';

  @override
  String get chatDayToday => 'Tänään';

  @override
  String get chatDayYesterday => 'Eilen';

  @override
  String get chatDelete => 'Poista';

  @override
  String get chatDeleteMessage => 'Poista viesti';

  @override
  String get chatDeleteMessageText =>
      'Kaikki keskustelussa näkevät, että viesti poistettiin. Sen teksti ja tiedostot katoavat.';

  @override
  String get chatDeleteMessageTitle => 'Poistetaanko tämä viesti?';

  @override
  String get chatDeleteText => 'Kaikki keskustelun viestit ja tiedostot poistetaan kaikilta.';

  @override
  String chatDeleteTitle(String title) {
    return 'Poistetaanko $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Toimitettu';

  @override
  String get chatDeliveryFailed => 'Ei toimitettu';

  @override
  String get chatDeliveryQueued => 'Odottaa lähetystä';

  @override
  String get chatDeliverySent => 'Lähetetty';

  @override
  String get chatDepartment => 'Osasto';

  @override
  String get chatDepartmentConversation => 'Kaikki osastolla';

  @override
  String chatDraftPrefix(String text) {
    return 'Luonnos: $text';
  }

  @override
  String get chatEdit => 'Muokkaa';

  @override
  String get chatEdited => 'muokattu';

  @override
  String get chatEditing => 'Muokataan viestiäsi';

  @override
  String get chatEmptyText => 'Chatit kollegoiden kanssa ja viestit ulkopuolelta näkyvät tässä.';

  @override
  String get chatEmptyTitle => 'Ei vielä keskusteluja';

  @override
  String get chatExtension => 'Alanumero';

  @override
  String get chatFileOpenFailed => 'Tiedostoa ei voitu avata.';

  @override
  String chatFileTooLarge(String max) {
    return 'Tiedosto on suurempi kuin $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Tämä tiedostotyyppi ei ole sallittu.';

  @override
  String chatFilesCount(String count) {
    return 'Tiedostot: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Enintään $max tiedostoa viestiä kohden.';
  }

  @override
  String get chatForbidden => 'Sinulla ei ole lupaa tähän.';

  @override
  String get chatGroupTitle => 'Ryhmän nimi';

  @override
  String get chatLeave => 'Poistu';

  @override
  String get chatLeaveText => 'Et enää näe ryhmää etkä sen viestejä.';

  @override
  String chatLeaveTitle(String title) {
    return 'Poistutaanko ryhmästä $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Linkkiä ei voitu avata.';

  @override
  String get chatLoadFailed => 'Chatia ei voitu ladata.';

  @override
  String get chatLoadOlder => 'Lataa vanhemmat viestit';

  @override
  String get chatLoadingConversations => 'Ladataan keskusteluja.';

  @override
  String get chatLoadingMembers => 'Ladataan jäseniä.';

  @override
  String get chatLoadingMessages => 'Ladataan viestejä.';

  @override
  String get chatLoadingPeople => 'Ladataan henkilöitä.';

  @override
  String chatLost(String title) {
    return 'Et enää näe keskustelua $title.';
  }

  @override
  String get chatMakeAdmin => 'Tee ylläpitäjäksi';

  @override
  String get chatMakeMember => 'Tee jäseneksi';

  @override
  String get chatMakeOwner => 'Luovuta ryhmä';

  @override
  String chatMemberActions(String name) {
    return 'Toiminnot kohteelle $name';
  }

  @override
  String get chatMembers => 'Jäsenet';

  @override
  String chatMembersCount(String count) {
    return 'Jäsenet: $count';
  }

  @override
  String get chatMembersFailed => 'Jäseniä ei voitu ladata.';

  @override
  String chatMembersTitle(String title) {
    return 'Ryhmän $title jäsenet';
  }

  @override
  String get chatMessageActions => 'Viestin toiminnot';

  @override
  String get chatMessageDeleted => 'Tämä viesti poistettiin.';

  @override
  String chatMessageTo(String title) {
    return 'Viesti kohteelle $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Viestit kohteessa $title';
  }

  @override
  String get chatMessagesMatching => 'Viestit';

  @override
  String get chatMute => 'Mykistä';

  @override
  String get chatMuted => 'Mykistetty. Saat ilmoituksen vain, kun viesti mainitsee sinut.';

  @override
  String get chatNew => 'Uusi keskustelu';

  @override
  String get chatNewDirect => 'Yksi henkilö';

  @override
  String get chatNewGroup => 'Ryhmä';

  @override
  String get chatNewKind => 'Keskustelu';

  @override
  String get chatNewMessage => 'Uusi viesti';

  @override
  String chatNewMessageFrom(String name) {
    return 'Uusi viesti henkilöltä $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Uusi keskustelu';

  @override
  String get chatNoConversation => 'Ei avointa keskustelua';

  @override
  String get chatNoConversationsFiltered => 'Yhtään keskustelua ei löytynyt.';

  @override
  String get chatNoMembers => 'Ei jäseniä.';

  @override
  String get chatNoMessages => 'Ei viestejä vielä. Kirjoita ensimmäinen.';

  @override
  String get chatNoPeople => 'Ei ole vielä ketään, jonka kanssa keskustella.';

  @override
  String get chatNoPeopleFound => 'Ketään ei löytynyt.';

  @override
  String get chatNoPermission => 'Sinulla ei ole oikeutta tähän. Pyydä ylläpitäjää.';

  @override
  String get chatNoSmsNumbers => 'Mikään numeroistasi ei vielä vastaanota tekstiviestejä.';

  @override
  String get chatNotificationChannel => 'Chat-viestit';

  @override
  String get chatNotificationReply => 'Vastaa';

  @override
  String get chatNotificationReplyHint => 'Kirjoita vastaus';

  @override
  String get chatNumbersFailed => 'SMS-numeroita ei voitu ladata.';

  @override
  String get chatOffline => 'Ei verkossa';

  @override
  String get chatOfflineQueued => 'Odottaa yhteyttä';

  @override
  String get chatOnline => 'Paikalla';

  @override
  String get chatOpen => 'Avaa';

  @override
  String get chatOpenFile => 'Avaa tiedosto';

  @override
  String get chatPeopleFailed => 'Henkilöitä ei voitu ladata.';

  @override
  String chatPersonInfo(String name) {
    return 'Henkilön $name tiedot';
  }

  @override
  String get chatPick => 'Valitse keskustelu luettelosta.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Pikavastaukset';

  @override
  String get chatReadOnlyNotice => 'Ota keskustelu hoitaaksesi vastataksesi.';

  @override
  String chatRemoveFile(String name) {
    return 'Poista $name';
  }

  @override
  String get chatRemoveMember => 'Poista';

  @override
  String get chatRemoveMemberText => 'Hän ei enää näe ryhmää eikä sen viestejä.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Poistetaanko $name?';
  }

  @override
  String get chatRename => 'Nimeä uudelleen';

  @override
  String get chatRenameTitle => 'Nimeä ryhmä uudelleen';

  @override
  String get chatReopen => 'Avaa uudelleen';

  @override
  String get chatReply => 'Vastaa';

  @override
  String chatReplyingTo(String name) {
    return 'Vastataan henkilölle $name';
  }

  @override
  String get chatRetry => 'Yritä uudelleen';

  @override
  String get chatRoleAdmin => 'Ylläpitäjä';

  @override
  String get chatRoleMember => 'Jäsen';

  @override
  String get chatRoleOwner => 'Omistaja';

  @override
  String get chatSaveEdit => 'Tallenna';

  @override
  String get chatSaveFile => 'Tallenna tiedosto';

  @override
  String get chatSearchConversations => 'Hae keskusteluja';

  @override
  String get chatSearchPeople => 'Hae henkilöitä';

  @override
  String get chatSeen => 'Nähty';

  @override
  String get chatSend => 'Lähetä';

  @override
  String get chatSendFailed => 'Viestiä ei voitu lähettää.';

  @override
  String get chatSending => 'Lähetetään';

  @override
  String get chatShowAll => 'Kaikki';

  @override
  String get chatShowClosed => 'Hoidetut';

  @override
  String get chatShowExternal => 'Asiakkaat';

  @override
  String get chatShowLabel => 'Näytä';

  @override
  String get chatShowMine => 'Omat';

  @override
  String get chatShowTeam => 'Tiimi';

  @override
  String get chatShowWaiting => 'Odottavat';

  @override
  String get chatSignedOut => 'Kirjaudu sisään uudelleen lukeaksesi ja lähettääksesi viestejä.';

  @override
  String get chatSmsFirstMessage => 'Ensimmäinen viesti';

  @override
  String get chatSmsFrom => 'Lähetä numerosta';

  @override
  String get chatSmsTo => 'Numeroon';

  @override
  String get chatSmsToHint => 'Kuten soitat siihen, esimerkiksi 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS numeroon $number';
  }

  @override
  String get chatSomeone => 'Joku';

  @override
  String get chatStart => 'Aloita';

  @override
  String get chatStartFailed => 'Keskustelua ei voitu aloittaa.';

  @override
  String get chatStateActive => 'Hoidossa';

  @override
  String get chatStateClosed => 'Hoidettu';

  @override
  String get chatStateWaiting => 'Odottaa';

  @override
  String chatSystemClosed(String name) {
    return '$name merkitsi keskustelun hoidetuksi.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Suljettu $days päivän hiljaisuuden jälkeen.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name haluaa taas viestejä.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name pyysi, ettei viestejä enää lähetetä.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name perusti ryhmän $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name nimesi ryhmän uudelleen: $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name lisäsi henkilön $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name poistui ryhmästä.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name poisti henkilön $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name teki henkilöstä $member ylläpitäjän.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name teki henkilöstä $member jäsenen.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name luovutti ryhmän henkilölle $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name avasi keskustelun uudelleen.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name otti keskustelun hoitaakseen.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name palautti keskustelun kohteeseen $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name siirsi keskustelun henkilölle $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Ota hoitoon';

  @override
  String get chatTakePhoto => 'Ota kuva';

  @override
  String chatTakenBy(String name) {
    return 'hoitaa $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Viesti on pidempi kuin $max merkkiä.';
  }

  @override
  String get chatTranscriptHint => 'Jätä tyhjäksi, jos et halua lähettää sähköpostia.';

  @override
  String get chatTranscriptTo => 'Lähetä loki sähköpostilla osoitteeseen';

  @override
  String get chatTransfer => 'Siirrä';

  @override
  String chatTransferBack(String name) {
    return 'Takaisin kohteeseen $name, jossa ensimmäinen vastaaja ottaa sen';
  }

  @override
  String get chatTransferFailed => 'Keskustelua ei voitu siirtää.';

  @override
  String chatTransferTitle(String title) {
    return 'Siirrä $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Kirjoittamassa: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name kirjoittaa.';
  }

  @override
  String get chatUnmute => 'Poista mykistys';

  @override
  String get chatUploadFailed => 'Tiedostoa ei voitu lähettää.';

  @override
  String chatUploading(String percent) {
    return 'Ladataan, $percent %';
  }

  @override
  String get chatWriteMessage => 'Kirjoita viesti';

  @override
  String get chatYou => 'Sinä';

  @override
  String chatYouNamed(String name) {
    return '$name (sinä)';
  }

  @override
  String get close => 'Sulje';

  @override
  String get commonBack => 'Takaisin';

  @override
  String get commonContinue => 'Jatka';

  @override
  String get commonDone => 'Valmis';

  @override
  String get commonNobodyMatches => 'Kukaan ei vastaa hakua.';

  @override
  String get decline => 'Hylkää';

  @override
  String dialCallAgain(String name, String number) {
    return 'Soita uudelleen: $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Soita: $name';
  }

  @override
  String get dialErase => 'Poista viimeinen merkki';

  @override
  String dialExtension(String number) {
    return 'Alanumero $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Soita, täyttää: $name';
  }

  @override
  String get dialHash => 'Risuaita';

  @override
  String get dialNothingTyped => 'Ei mitään kirjoitettu';

  @override
  String get dialPad => 'Valintanäppäimistö';

  @override
  String get dialPlaceholder => 'Kirjoita nimi tai numero';

  @override
  String get dialPlus => 'Lisää plusmerkki';

  @override
  String get dialStar => 'Tähti';

  @override
  String get hold => 'Pito';

  @override
  String get keypad => 'Näppäimistö';

  @override
  String get microphone => 'Mikrofoni';

  @override
  String get mute => 'Mykistä';

  @override
  String get password => 'Salasana';

  @override
  String get recentEmptyText => 'Puhelut, jotka soitat ja vastaanotat millä tahansa laitteellasi, näkyvät tässä.';

  @override
  String get recentEmptyTitle => 'Ei vielä puheluita';

  @override
  String get recentOpenDialPad => 'Avaa näppäimistö';

  @override
  String get record => 'Tallenna';

  @override
  String get recoveryCode => 'Palautuskoodi';

  @override
  String get settingsAbout => 'Tietoja';

  @override
  String get settingsAppearance => 'Ulkoasu';

  @override
  String get settingsClose => 'Sulje asetukset';

  @override
  String get settingsGallery => 'Komponenttigalleria';

  @override
  String get settingsLanguage => 'Kieli';

  @override
  String get settingsLicences => 'Lisenssit';

  @override
  String get settingsRemove => 'Poista tästä puhelimesta';

  @override
  String get settingsRemoveText =>
      'Sovellus kirjautuu ulos ja unohtaa tämän puhelinjärjestelmän. Voit lisätä sen myöhemmin uudelleen.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Poistetaanko $name?';
  }

  @override
  String get settingsSameAsPhone => 'Sama kuin puhelimessa';

  @override
  String get settingsSignInAgain => 'Kirjaudu uudelleen';

  @override
  String get settingsTitle => 'Asetukset';

  @override
  String settingsVersion(String version) {
    return 'Versio $version';
  }

  @override
  String get signIn => 'Kirjaudu sisään';

  @override
  String get signInCode => 'Koodi';

  @override
  String get signInCodeText =>
      'Avaa todennussovellus ja anna kuusi numeroa, jotka se näyttää tälle puhelinjärjestelmälle.';

  @override
  String get signInCodeTitle => 'Anna koodi';

  @override
  String get signInErrorUnknown => 'Jokin meni pieleen. Yritä uudelleen.';

  @override
  String get signInMustEnrol =>
      'Puhelinjärjestelmäsi vaatii ensin toisen tekijän. Ota se käyttöön verkkokonsolissa ja kirjaudu sitten tässä.';

  @override
  String get signInOtherAddress => 'Käytä toista osoitetta';

  @override
  String signInProvider(String name) {
    return 'Kirjaudu palvelulla $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Kirjautuminen palvelun $name kautta ei päättynyt.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Tämä puhelinjärjestelmä ei vielä voi kirjata sovellusta sisään palvelun $name kautta. Kirjaudu salasanallasi tai kysy ylläpitäjältäsi.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Kirjaudu: $name';
  }

  @override
  String get signInUseAppCode => 'Käytä sovelluksen koodia';

  @override
  String get signInUseRecovery => 'Käytä palautuskoodia';

  @override
  String get signOut => 'Kirjaudu ulos';

  @override
  String get speaker => 'Kaiutin';

  @override
  String get statusAvailable => 'Tavoitettavissa';

  @override
  String get statusAvailableDetail => 'Puhelut soivat kaikilla laitteillasi';

  @override
  String get statusAway => 'Poissa';

  @override
  String get statusAwayDetail => 'Puhelut soivat yhä, tiimi näkee, että olet poissa';

  @override
  String statusChange(String status) {
    return 'Tilasi: $status. Vaihda tila';
  }

  @override
  String get statusDnd => 'Älä häiritse';

  @override
  String get statusDndDetail => 'Puhelut menevät vastaajaan';

  @override
  String get statusTitle => 'Tilasi';

  @override
  String get systemsAdd => 'Lisää puhelinjärjestelmä';

  @override
  String systemsDetail(String name, String number) {
    return '$name, alanumero $number';
  }

  @override
  String get systemsHeading => 'Puhelinjärjestelmät';

  @override
  String get systemsSignedOut => 'Kirjautunut ulos';

  @override
  String get systemsTitle => 'Puhelinjärjestelmä';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Viimeisimmät';

  @override
  String get tabsTeam => 'Tiimi';

  @override
  String get tabsVoicemail => 'Vastaaja';

  @override
  String get teamEmptyText => 'Kollegasi ja heidän tilansa näkyvät tässä.';

  @override
  String get teamEmptyTitle => 'Ei näytettäviä kollegoita';

  @override
  String get themeDark => 'Tumma';

  @override
  String get themeLight => 'Vaalea';

  @override
  String get username => 'Käyttäjätunnus';

  @override
  String get voicemailEmptyText => 'Viestit sinulle ja vastaajat, joita saat kuunnella, näkyvät tässä.';

  @override
  String get voicemailEmptyTitle => 'Ei viestejä';
}
