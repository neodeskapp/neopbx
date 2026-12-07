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
  String get recentQualityFair => 'Kohtalainen';

  @override
  String get recentQualityGood => 'Hyvä';

  @override
  String get recentQualityPoor => 'Heikko';

  @override
  String get recentQualityReasonJitter => 'Epävakaa yhteys';

  @override
  String get recentQualityReasonLatency => 'Suuri viive';

  @override
  String get recentQualityReasonNoAudio => 'Ääni katkesi';

  @override
  String get recentQualityReasonPacketLoss => 'Pakettihäviö';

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
  String get teamQueueNoneWaiting => 'Kukaan ei jonota';

  @override
  String teamQueueWaiting(String count) {
    return '$count jonossa';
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
  String get username => 'Käyttäjätunnus';

  @override
  String get voicemailEmptyText => 'Viestit sinulle ja vastaajat, joita saat kuunnella, näkyvät tässä.';

  @override
  String get voicemailEmptyTitle => 'Ei viestejä';
}
