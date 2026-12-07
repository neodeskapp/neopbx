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
  String get callWeakDelay => 'Heikko yhteys: äänesi tulee perille myöhässä';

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
  String get chatEmptyText => 'Chatit kollegoiden kanssa ja viestit ulkopuolelta näkyvät tässä.';

  @override
  String get chatEmptyTitle => 'Ei vielä keskusteluja';

  @override
  String get close => 'Sulje';

  @override
  String get commonBack => 'Takaisin';

  @override
  String get commonContinue => 'Jatka';

  @override
  String get commonCopied => 'Kopioitu leikepöydälle';

  @override
  String get commonDone => 'Valmis';

  @override
  String get commonNobodyMatches => 'Kukaan ei vastaa hakua.';

  @override
  String get commonRefresh => 'Päivitä';

  @override
  String get commonRetry => 'Yritä uudelleen';

  @override
  String get commonToday => 'Tänään';

  @override
  String get commonYesterday => 'Eilen';

  @override
  String get contactKindFax => 'Faksi';

  @override
  String get contactKindHome => 'Koti';

  @override
  String get contactKindMobile => 'Matkapuhelin';

  @override
  String get contactKindOther => 'Muu';

  @override
  String get contactKindWork => 'Työ';

  @override
  String get decline => 'Hylkää';

  @override
  String get deleteLabel => 'Poista';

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
  String get dialPad => 'Numeronäppäimistö';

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
  String get queuesActionFailed => 'Se ei onnistunut. Yritä uudelleen.';

  @override
  String get queuesEndBreak => 'Lopeta tauko';

  @override
  String get queuesLogInAll => 'Kirjaa kaikkiin';

  @override
  String get queuesLogOutAll => 'Kirjaa ulos kaikista';

  @override
  String get queuesLoggedIn => 'Kirjautunut';

  @override
  String queuesLoggedInTo(String name) {
    return 'Kirjautunut jonoon $name';
  }

  @override
  String get queuesMineFailed => 'Jonojasi ei voitu ladata.';

  @override
  String get queuesOnBreakSince => 'Tauolla alkaen';

  @override
  String get queuesStateAvailable => 'Vapaa';

  @override
  String get queuesStateBusy => 'Puhelussa';

  @override
  String get queuesStateLoggedOut => 'Kirjautunut ulos';

  @override
  String get queuesStateOnBreak => 'Tauolla';

  @override
  String get queuesStateRinging => 'Soi';

  @override
  String get queuesStateWrapUp => 'Jälkikäsittely';

  @override
  String get queuesTakeBreak => 'Pidä tauko';

  @override
  String get queuesTitle => 'Omat jononi';

  @override
  String get readOnlyPage => 'Voit katsoa tätä sivua, mutta et muuttaa sitä.';

  @override
  String get recentAddContact => 'Lisää yhteystietoihin';

  @override
  String get recentAll => 'Kaikki';

  @override
  String get recentCallBack => 'Soita takaisin';

  @override
  String get recentContactsDenied => 'Salli yhteystiedot puhelimen asetuksissa tallentaaksesi tämän numeron.';

  @override
  String get recentCopyNumber => 'Kopioi numero';

  @override
  String get recentDetailFailed => 'Puhelun tietoja ei voitu ladata.';

  @override
  String get recentEarpiece => 'Kuuloke';

  @override
  String get recentElsewhere => 'Joku muu vastasi';

  @override
  String get recentEmptyIncoming => 'Ei saapuneita puheluita.';

  @override
  String get recentEmptyMissed => 'Ei vastaamattomia puheluita.';

  @override
  String get recentEmptyOutgoing => 'Ei soitettuja puheluita.';

  @override
  String get recentEmptyText => 'Puhelut, jotka soitat ja vastaanotat millä tahansa laitteellasi, näkyvät tässä.';

  @override
  String get recentEmptyTitle => 'Ei vielä puheluita';

  @override
  String get recentFactCall => 'Puhelu';

  @override
  String get recentFactDevice => 'Laite';

  @override
  String get recentFactLength => 'Kesto';

  @override
  String get recentFactLine => 'Linja';

  @override
  String get recentFactQuality => 'Laatu';

  @override
  String get recentFactQueue => 'Jono';

  @override
  String get recentFactWhen => 'Milloin';

  @override
  String get recentHiddenNumber => 'Salainen numero';

  @override
  String get recentIncoming => 'Saapuva';

  @override
  String recentKindIncoming(String number) {
    return 'Saapunut, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Saapunut linjalla $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Vastaamaton, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Soitettu, $number';
  }

  @override
  String get recentLoadFailed => 'Puheluita ei voitu ladata.';

  @override
  String get recentLoadMore => 'Lataa lisää';

  @override
  String get recentMissed => 'Vastaamaton';

  @override
  String get recentNoExtension => 'Tililläsi ei ole vielä alanumeroa.';

  @override
  String get recentOpenDialPad => 'Avaa näppäimistö';

  @override
  String get recentOutgoing => 'Lähtevä';

  @override
  String get recentPause => 'Keskeytä';

  @override
  String get recentPlay => 'Toista';

  @override
  String get recentPlayerFailed => 'Ääntä ei voitu toistaa.';

  @override
  String get recentPosition => 'Kohta';

  @override
  String get recentRecordingForbidden => 'Et voi kuunnella tallenteita tällä palvelimella.';

  @override
  String get recentRecordingProcessing => 'Tallennetta valmistellaan.';

  @override
  String get recentRecordingTitle => 'Tallenne';

  @override
  String get recentSavedContact => 'Tallennettu yhteystietoihin';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Puhuja $channel';
  }

  @override
  String get recentSummaryTitle => 'Tiivistelmä';

  @override
  String get recentTranscribe => 'Litteroi';

  @override
  String get recentTranscriptLoadFailed => 'Litterointia ei voitu ladata.';

  @override
  String get recentTranscriptNone => 'Litterointia ei ole.';

  @override
  String get recentTranscriptPending => 'Litterointia tehdään.';

  @override
  String get recentTranscriptSilent => 'Siinä ei puhunut kukaan.';

  @override
  String get recentTranscriptTitle => 'Litterointi';

  @override
  String get record => 'Nauhoita';

  @override
  String get recoveryCode => 'Palautuskoodi';

  @override
  String get refresh => 'Päivitä';

  @override
  String get retry => 'Yritä uudelleen';

  @override
  String get save => 'Tallenna';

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
  String get speechMakeTranscript => 'Litteroi';

  @override
  String get speechMakeTranscriptAgain => 'Litteroi uudelleen';

  @override
  String get speechSummaryPending => 'Tiivistelmää kirjoitetaan.';

  @override
  String get speechSummaryTitle => 'Tiivistelmä';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Ei litterointia: $reason';
  }

  @override
  String get speechTranscriptPending => 'Litterointia tehdään.';

  @override
  String get speechTranscriptSilent => 'Siinä ei puhunut kukaan.';

  @override
  String get speechTranscriptTitle => 'Litterointi';

  @override
  String get statusActive => 'Aktiivinen';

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
  String get stop => 'Lopeta';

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
  String tabsRecentCount(String count) {
    return 'Viimeisimmät ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Viimeisimmät, $count vastaamatonta';
  }

  @override
  String get tabsTeam => 'Tiimi';

  @override
  String get tabsVoicemail => 'Vastaaja';

  @override
  String get teamAllDepartments => 'Kaikki osastot';

  @override
  String get teamChatAction => 'Chat';

  @override
  String get teamDepartment => 'Osasto';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, alanumero $number';
  }

  @override
  String get teamEmptyText => 'Kollegasi ja heidän tilansa näkyvät tässä.';

  @override
  String get teamEmptyTitle => 'Ei näytettäviä kollegoita';

  @override
  String get teamEveryone => 'Kaikki';

  @override
  String teamExtensionLine(String number) {
    return 'Alanumero $number';
  }

  @override
  String get teamFavourite => 'Suosikki';

  @override
  String get teamFavouriteFailed => 'Suosikkia ei voitu tallentaa. Yritä uudelleen.';

  @override
  String get teamFavourites => 'Suosikit';

  @override
  String get teamFavouritesOnly => 'Näytä vain suosikit';

  @override
  String get teamLoadFailed => 'Kollegoita ei voitu ladata.';

  @override
  String get teamNobodyMatches => 'Kukaan tiimissä ei vastaa hakua.';

  @override
  String get teamNumbers => 'Numerot';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'Puhelussa';

  @override
  String get teamPresenceOnHold => 'Pidossa';

  @override
  String get teamPresenceRinging => 'Soi';

  @override
  String get teamQueueBreak => 'Tauolla';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, kukaan ei jonota';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count jonossa';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active / $total aktiivisena';
  }

  @override
  String get teamSearch => 'Hae tiimistä';

  @override
  String get teamStatusCustom1 => 'Lounas';

  @override
  String get teamStatusCustom2 => 'Työmatka';

  @override
  String get teamStatusNote => 'Tila';

  @override
  String get themeDark => 'Tumma';

  @override
  String get themeLight => 'Vaalea';

  @override
  String get today => 'Tänään';

  @override
  String get undo => 'Kumoa';

  @override
  String get username => 'Käyttäjätunnus';

  @override
  String get voicemailAccessDenied => 'Sinulla ei ole oikeutta nähdä tai muuttaa tätä vastaajaa.';

  @override
  String get voicemailActionFailed => 'Se ei onnistunut. Yritä uudelleen.';

  @override
  String get voicemailActiveGreeting => 'Käytössä oleva tervehdys';

  @override
  String get voicemailAudioFailed => 'Tallennetta ei voitu toistaa. Yritä uudelleen.';

  @override
  String get voicemailAudioOutput => 'Äänilähtö';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Äänilähtö: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Pois: soittajat eivät voi jättää viestejä';

  @override
  String get voicemailBoxPicker => 'Vastaaja';

  @override
  String get voicemailCallBack => 'Soita takaisin';

  @override
  String get voicemailChatUnavailable => 'Keskustelua tämän kollegan kanssa ei voitu avata.';

  @override
  String get voicemailColCaller => 'Soittaja';

  @override
  String get voicemailColLength => 'Kesto';

  @override
  String get voicemailColReceived => 'Vastaanotettu';

  @override
  String get voicemailDelete => 'Poista viesti';

  @override
  String get voicemailDeletedDone => 'Viesti poistettiin.';

  @override
  String get voicemailDeliveryAttach => 'Sähköposti, jossa tallenne';

  @override
  String get voicemailDeliveryAttachDelete => 'Sähköposti, jossa tallenne, ja sen jälkeen poisto';

  @override
  String get voicemailDeliveryNone => 'Ei sähköpostia';

  @override
  String get voicemailDeliveryNotify => 'Sähköposti, jossa linkki';

  @override
  String get voicemailEarpiece => 'Kuuloke';

  @override
  String get voicemailEmptyFiltered => 'Mikään viesti ei vastaa suodatinta.';

  @override
  String get voicemailEmptyText => 'Viestit sinulle ja vastaajat, joita saat kuunnella, näkyvät tässä.';

  @override
  String get voicemailEmptyTitle => 'Ei viestejä';

  @override
  String get voicemailFilterAll => 'Kaikki';

  @override
  String get voicemailFilterHeard => 'Kuunnellut';

  @override
  String get voicemailFilterNew => 'Uudet';

  @override
  String get voicemailForward => 'Välitä';

  @override
  String get voicemailForwardHint => 'Vastaaja saa kopion; tämä säilyttää viestin.';

  @override
  String get voicemailForwardPick => 'Valitse vastaaja';

  @override
  String get voicemailForwardTitle => 'Välitä viesti';

  @override
  String voicemailForwardedDone(String box) {
    return 'Kopio lähti kohteeseen $box.';
  }

  @override
  String get voicemailGreetingBusy => 'Puhelussa';

  @override
  String get voicemailGreetingBusyHint => 'Soi, kun olet toisessa puhelussa.';

  @override
  String get voicemailGreetingByPhone => 'Nauhoitettu puhelimella';

  @override
  String get voicemailGreetingDefault => 'Oletustiedote';

  @override
  String get voicemailGreetingDelete => 'Poista tervehdys';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Poistetaanko tervehdys $greeting? Oletustiedote soi taas.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Poistetaanko tämä tervehdys?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Tervehdys $greeting poistettiin.';
  }

  @override
  String get voicemailGreetingName => 'Nimesi';

  @override
  String get voicemailGreetingNameHint => 'Sanotaan oletustiedotteessa numeron sijaan.';

  @override
  String get voicemailGreetingTemporary => 'Tilapäinen';

  @override
  String get voicemailGreetingTemporaryHint => 'Soi muiden sijaan niin kauan kuin se on päällä, esimerkiksi lomalla.';

  @override
  String get voicemailGreetingUnavailable => 'Ei tavoitettavissa';

  @override
  String get voicemailGreetingUnavailableHint => 'Soi, kun kukaan ei vastaa tai yksikään puhelin ei ole verkossa.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Tervehdys $greeting tallennettiin.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Ladattu';

  @override
  String get voicemailGreetingsFailed => 'Tervehdyksiä ei voitu ladata.';

  @override
  String get voicemailGreetingsIntro =>
      'Soittajat kuulevat tervehdyksen ennen äänimerkkiä. Ilman omaa tervehdystä soi oletustiedote.';

  @override
  String get voicemailGroupAdmin => 'Vastaaja';

  @override
  String get voicemailGroupMenu => 'Soittovalikko';

  @override
  String get voicemailGroupMenuDesc => 'Valitse puhelimessa *97 tai soita ulkoa ja anna vastaaja ja sen PIN-koodi.';

  @override
  String get voicemailGroupTemporary => 'Tilapäinen tervehdys';

  @override
  String get voicemailHeadphones => 'Kuulokkeet';

  @override
  String get voicemailLanguageDe => 'Saksa';

  @override
  String get voicemailLanguageDefault => 'Kuten osastolla';

  @override
  String get voicemailLanguageEn => 'Englanti';

  @override
  String get voicemailListFailed => 'Viestejä ei voitu ladata.';

  @override
  String get voicemailListen => 'Kuuntele';

  @override
  String get voicemailLoadFailed => 'Vastaajiasi ei voitu ladata.';

  @override
  String get voicemailLoadMore => 'Näytä lisää';

  @override
  String get voicemailLockedUntil => 'Lukittu väärien PIN-koodien jälkeen asti';

  @override
  String get voicemailMailAddressInvalid => 'Anna kelvollinen sähköpostiosoite tai jätä kenttä tyhjäksi.';

  @override
  String get voicemailMarkHeard => 'Merkitse kuunnelluksi';

  @override
  String get voicemailMarkNew => 'Merkitse uudeksi';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX tarvitsee mikrofonin tervehdyksen äänittämiseen. Ota mikrofoni käyttöön NeoPBX-sovellukselle puhelimen asetuksissa ja yritä uudelleen.';

  @override
  String voicemailNewCount(String count) {
    return '$count uutta';
  }

  @override
  String get voicemailNoBox => 'Tililläsi ei ole alanumeroa, joten sillä ei ole vastaajaa.';

  @override
  String get voicemailNoForwardTargets => 'Muita vastaajia ei ole saatavilla edelleenlähetystä varten.';

  @override
  String get voicemailPause => 'Keskeytä';

  @override
  String get voicemailPinAgain => 'Sama PIN-koodi uudelleen';

  @override
  String get voicemailPinChange => 'Vaihda PIN-koodi…';

  @override
  String get voicemailPinChoose => 'Valitse PIN-koodi…';

  @override
  String get voicemailPinInvalid => 'Anna 4–12 numeroa.';

  @override
  String get voicemailPinMismatch => 'PIN-koodit eivät ole samat.';

  @override
  String get voicemailPinNew => 'Uusi PIN-koodi';

  @override
  String get voicemailPinRules =>
      'Vain numeroita, vähintään neljä. Toistuvat numerot, sarjat kuten 1234 ja alanumero hylätään.';

  @override
  String get voicemailPinSave => 'Tallenna PIN-koodi';

  @override
  String get voicemailPinSaved => 'PIN-koodi tallennettiin.';

  @override
  String get voicemailPinSetHelp => 'Vastaajalla on PIN-koodi.';

  @override
  String get voicemailPinUnsetHelp => 'Ilman PIN-koodia vastaaja aukeaa vain omista puhelimistaan.';

  @override
  String get voicemailPlay => 'Toista';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Toistonopeus: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Äänitä uudelleen';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Äänitä $greeting';
  }

  @override
  String get voicemailRecording => 'Äänitetään';

  @override
  String get voicemailScrubPosition => 'Sijainti viestissä';

  @override
  String get voicemailSelectMessage => 'Valitse viesti kuunnellaksesi sen ja lukeaksesi tekstityksen.';

  @override
  String get voicemailSetDelivery => 'Sähköposti uusista viesteistä';

  @override
  String get voicemailSetDeliveryHelp => 'Menee alla olevaan osoitteeseen, muuten tilin osoitteeseen.';

  @override
  String get voicemailSetEnabled => 'Soittajat voivat jättää viestejä';

  @override
  String get voicemailSetEnabledHelp => 'Pois: kukaan ei tavoita vastaajaa ja viestivalo pysyy pimeänä.';

  @override
  String get voicemailSetLanguage => 'Tiedotteiden kieli';

  @override
  String get voicemailSetLanguageHelp => 'Mitä soittajat ja soittovalikko kuulevat.';

  @override
  String get voicemailSetLocked => 'Lukitus';

  @override
  String get voicemailSetMailAddress => 'Sähköpostiosoite';

  @override
  String get voicemailSetMailAddressHelp => 'Tyhjä: tilisi osoite.';

  @override
  String get voicemailSetPin => 'PIN-koodi';

  @override
  String get voicemailSetPlayCallerId => 'Kerro soittaja ennen viestiä';

  @override
  String get voicemailSetPlayReceivedAt => 'Kerro, milloin viesti tuli';

  @override
  String get voicemailSetSkipPin => 'Ei PIN-koodia omista puhelimistani';

  @override
  String get voicemailSetSkipPinHelp => '*97 jollakin laitteellasi avaa vastaajan heti.';

  @override
  String get voicemailSetTakeUnanswered => 'Ota puhelut, joihin kukaan ei vastaa';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Kun mikään siirtosääntö ei ota puhelua, johon ei vastata, joka on varattu tai joka ei löydä puhelinta, se päätyy tänne.';

  @override
  String get voicemailSetTemporary => 'Toista tilapäinen tervehdys';

  @override
  String get voicemailSetTemporaryHelp => 'Soittajat kuulevat sen muiden tervehdysten sijaan.';

  @override
  String get voicemailSetTemporaryMissing => 'Nauhoita tai lataa ensin tilapäinen tervehdys.';

  @override
  String get voicemailSettingsSaved => 'Vastaajan asetukset tallennettu.';

  @override
  String get voicemailStateHeard => 'Kuunneltu';

  @override
  String get voicemailStateNew => 'Uusi';

  @override
  String get voicemailTabGreetings => 'Tervehdykset';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Vastaaja, $count uutta';
  }

  @override
  String get voicemailTabSettings => 'Asetukset';

  @override
  String get voicemailUnknownCaller => 'Tuntematon soittaja';

  @override
  String get voicemailUnlock => 'Lopeta lukitus';

  @override
  String get voicemailUnlocked => 'Lukitus lopetettiin.';

  @override
  String get yesterday => 'Eilen';
}
