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
  String get commonDone => 'Valmis';

  @override
  String get commonLoading => 'Ladataan...';

  @override
  String get commonNobodyMatches => 'Kukaan ei vastaa hakua.';

  @override
  String get commonNone => 'Ei mitään';

  @override
  String get commonOff => 'Pois';

  @override
  String get commonOn => 'Päällä';

  @override
  String get commonReadOnlyPage => 'Voit katsoa tätä sivua, mutta et muuttaa sitä.';

  @override
  String get commonRefresh => 'Päivitä';

  @override
  String get commonRetry => 'Yritä uudelleen';

  @override
  String get dayFriday => 'Friday';

  @override
  String get dayMonday => 'Monday';

  @override
  String get daySaturday => 'Saturday';

  @override
  String get daySunday => 'Sunday';

  @override
  String get dayThursday => 'Thursday';

  @override
  String get dayTuesday => 'Tuesday';

  @override
  String get dayWednesday => 'Wednesday';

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
  String get errorNetwork => 'Palvelimeen ei saatu yhteyttä. Tarkista yhteys ja yritä uudelleen.';

  @override
  String get errorNoPermission => 'Sinulla ei ole oikeutta tähän. Pyydä ylläpitäjää.';

  @override
  String get errorTryAgain => 'Yritä uudelleen';

  @override
  String forwardingAllCallers(String when) {
    return '$when: kaikki soittajat';
  }

  @override
  String get forwardingAllCallersShort => 'Kaikki soittajat';

  @override
  String get forwardingBoxUnknown => 'Vastaaja, jota et näe';

  @override
  String get forwardingBusyNow => 'Varattu';

  @override
  String get forwardingCallerPattern => 'Soittajat';

  @override
  String get forwardingCallerPatternHint =>
      'Numero, alanumero, anonymous tai numeroita, joiden alussa tai lopussa on *. Tyhjä kaikille soittajille.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Soittajat: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Valitse vastaaja';

  @override
  String get forwardingChooseExtension => 'Valitse alanumero';

  @override
  String get forwardingColDays => 'Päivät';

  @override
  String get forwardingDaysEvery => 'Joka päivä';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from–$to';
  }

  @override
  String get forwardingDaysWeekdays => 'Maanantaista perjantaihin';

  @override
  String get forwardingDaysWeekend => 'Viikonloppu';

  @override
  String get forwardingDid => 'Soitettu numero';

  @override
  String get forwardingDidHint => 'Vain tähän numeroon tulevat puhelut. Tyhjä kaikille puheluille.';

  @override
  String forwardingDidLine(String number) {
    return 'Numeroon $number';
  }

  @override
  String get forwardingDndNote =>
      'Älä häiritse ei soita mitään laitetta. Puhelut menevät sinne, minne alla olevat säännöt sanovat, tai päättyvät.';

  @override
  String get forwardingDuration => 'Kuinka kauan';

  @override
  String get forwardingDurationHint => 'Sen jälkeen tila palaa edelliseen.';

  @override
  String get forwardingDurationNone => 'Kunnes muutan sen';

  @override
  String get forwardingExceptionAdd => 'Lisää poikkeus';

  @override
  String get forwardingExceptionAddTitle => 'Lisää poikkeus';

  @override
  String get forwardingExceptionDelete => 'Poista';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Poistetaanko poikkeus $name? Sen puhelut noudattavat taas tilan sääntöjä.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Poista poikkeus';

  @override
  String get forwardingExceptionDeleted => 'Poikkeus poistettu.';

  @override
  String get forwardingExceptionDestination => 'Minne puhelut menevät';

  @override
  String get forwardingExceptionEdit => 'Muokkaa';

  @override
  String get forwardingExceptionEditTitle => 'Muokkaa poikkeusta';

  @override
  String get forwardingExceptionName => 'Nimi';

  @override
  String get forwardingExceptionNameHint => 'Jotta löydät sen taas, esimerkiksi Hampurin toimisto.';

  @override
  String get forwardingExceptionSave => 'Tallenna poikkeus';

  @override
  String get forwardingExceptionSaved => 'Poikkeus tallennettu.';

  @override
  String get forwardingExceptionUnnamed => 'Nimetön';

  @override
  String get forwardingExceptionsEmpty => 'Ei poikkeuksia. Jokainen puhelu noudattaa tilan sääntöjä.';

  @override
  String get forwardingExceptionsNote =>
      'Poikkeukset tulevat ennen tilan sääntöjä tässä järjestyksessä. Ensimmäinen, joka sopii soittajaan, numeroon ja aikaan, ottaa puhelun.';

  @override
  String get forwardingExceptionsTitle => 'Poikkeukset';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: ulkopuoliset soittajat';
  }

  @override
  String get forwardingFrom => 'Alkaen';

  @override
  String get forwardingHoursInvalid => 'Anna kumpikin aika tai ei kumpaakaan, ja kaksi eri aikaa.';

  @override
  String get forwardingHoursNote =>
      'Ilman päiviä pätee joka päivä. Ilman kellonaikoja pätee koko päivä. Ajat ovat osaston aikavyöhykkeellä.';

  @override
  String get forwardingHoursTitle => 'Päivät ja kellonajat';

  @override
  String get forwardingIgnoreRingGroups => 'Jätä minut pois soittoryhmien puheluista';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: tämän puhelinjärjestelmän soittajat';
  }

  @override
  String get forwardingLoadFailed => 'Tätä ei voitu ladata.';

  @override
  String get forwardingMessage => 'Viesti';

  @override
  String get forwardingMessageHint => 'Muut näkevät sen tilasi vieressä, esimerkiksi Takaisin klo 14.';

  @override
  String get forwardingMobileConfirm => 'Ota puhelut matkapuhelimessa vastaan numerolla 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Matkapuhelin kuulee äänen ja ottaa puhelun numerolla 1. Jos matkapuhelimen vastaaja vastaa, puhelu lasketaan vastaamattomaksi.';

  @override
  String get forwardingMobileNumber => 'Matkapuhelinnumero';

  @override
  String get forwardingMobileNumberHint =>
      'Numero, johon Oma matkapuhelin soittaa. Puhelu lähtee kuin itse soittamasi puhelu, puhelunestosi mukaan.';

  @override
  String get forwardingMobileTitle => 'Oma matkapuhelin';

  @override
  String get forwardingMultipleCalls => 'Ota vastaan muita puheluita puhelun aikana';

  @override
  String get forwardingMultipleCallsHint => 'Pois: kun olet puhelussa, uudet puhelut noudattavat varattu-sääntöä.';

  @override
  String get forwardingNameCustom1 => 'Ensimmäisen oman tilan nimi';

  @override
  String get forwardingNameCustom2 => 'Toisen oman tilan nimi';

  @override
  String get forwardingNamesNote => 'Omat nimesi kahdelle omalle tilalle. Tyhjä käyttää puhelinjärjestelmän nimeä.';

  @override
  String get forwardingNamesTitle => 'Tilojen nimet';

  @override
  String get forwardingNoExtension =>
      'Tililläsi ei ole alanumeroa, joten sillä ei ole tilaa eikä siirtoja. Pyydä sellaista ylläpitäjältä.';

  @override
  String get forwardingPush => 'Ilmoita sovelluksille saapuvista puheluista';

  @override
  String get forwardingQueues => 'Jonot';

  @override
  String get forwardingQueuesHint => 'Mitä tämä tila tekee jonokirjautumisillesi.';

  @override
  String get forwardingQueuesKeep => 'Pidä ennallaan';

  @override
  String get forwardingQueuesLogIn => 'Kirjaa minut jonoihini';

  @override
  String get forwardingQueuesLogOut => 'Kirjaa minut ulos jonoistani';

  @override
  String get forwardingRingDevices => 'Soita laitteisiini';

  @override
  String get forwardingRingDevicesHint => 'Pois lähettää jokaisen puhelun heti ei vastausta -sääntöön.';

  @override
  String get forwardingRingMobile => 'Soita samalla matkapuhelimeeni';

  @override
  String get forwardingRingMobileHint => 'Tarvitsee alla matkapuhelinnumeron.';

  @override
  String get forwardingRingSeconds => 'Soittoaika sekunteina';

  @override
  String get forwardingRingSecondsHint =>
      'Kuinka kauan laitteet soivat, ennen kuin puhelu lasketaan vastaamattomaksi. 0 käyttää alanumeron soittoaikaa.';

  @override
  String get forwardingRingSecondsInvalid => 'Soittoaika on 0 tai 5–600 sekuntia.';

  @override
  String get forwardingRulesNote =>
      'Valitse tila ja kerro, minne sen puhelut menevät. Tämän puhelinjärjestelmän ja ulkopuoliset soittajat voivat mennä eri paikkoihin.';

  @override
  String get forwardingRulesTitle => 'Siirrot tilan mukaan';

  @override
  String get forwardingSameForAll => 'Sama kaikille soittajille';

  @override
  String get forwardingSave => 'Tallenna siirrot';

  @override
  String get forwardingSaveFailed => 'Siirtoja ei voitu tallentaa.';

  @override
  String get forwardingSaved => 'Siirrot tallennettu.';

  @override
  String get forwardingSendTo => 'Lähetä puhelut';

  @override
  String get forwardingStatusCustom1 => 'Lounas';

  @override
  String get forwardingStatusCustom2 => 'Työmatka';

  @override
  String get forwardingTargetBusy => 'Varattu-ääni';

  @override
  String get forwardingTargetExtension => 'Toinen alanumero';

  @override
  String get forwardingTargetExternal => 'Ulkoinen numero';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Tilan $status säännöstä puuttuu alanumero tai numero.';
  }

  @override
  String get forwardingTargetMissing => 'Valitse alanumero tai anna numero.';

  @override
  String get forwardingTargetMyMobile => 'Oma matkapuhelin';

  @override
  String get forwardingTargetNone => 'Ei minnekään, lopeta puhelu';

  @override
  String get forwardingTargetVoicemail => 'Vastaaja';

  @override
  String get forwardingTo => 'Asti';

  @override
  String forwardingUntilLine(String at, String status) {
    return '$at asti, sitten $status';
  }

  @override
  String get forwardingWhenBusy => 'Kun varattu';

  @override
  String get forwardingWhenBusyHint => 'Kun et ota enempää puheluita tai hylkäät puhelun.';

  @override
  String get forwardingWhenNoAnswer => 'Kun kukaan ei vastaa';

  @override
  String get forwardingWhenNoAnswerHint => 'Soittoajan jälkeen tai heti, jos mikään laite ei soi.';

  @override
  String get forwardingWhenUnregistered => 'Kun mikään laite ei ole verkossa';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Kun mikään puhelimistasi, sovelluksistasi tai verkkopuhelimistasi ei ole kirjautunut.';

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
  String get sessionsEmpty => 'Ei istuntoja.';

  @override
  String get sessionsEnd => 'Lopeta';

  @override
  String get sessionsEndFailed => 'Istuntoa ei voitu lopettaa.';

  @override
  String sessionsLastSeen(String time) {
    return 'Viimeksi aktiivinen: $time';
  }

  @override
  String get sessionsLoadFailed => 'Istuntoja ei voitu ladata.';

  @override
  String get sessionsOwnNote => 'Missä tilisi on nyt kirjautuneena.';

  @override
  String get sessionsSignOutEverywhere => 'Kirjaudu ulos kaikkialta…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Tilisi jokainen istunto päättyy, myös tämä. Sen jälkeen kirjaudut uudelleen.';

  @override
  String sessionsStartedAt(String date) {
    return 'Kirjautunut $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Kirjautunut $date osoitteesta $ip';
  }

  @override
  String get sessionsTitle => 'Istunnot';

  @override
  String get sessionsUnknownDevice => 'Tuntematon selain';

  @override
  String get settingsAbout => 'Tietoja';

  @override
  String get settingsAllowNotifications => 'Salli ilmoitukset';

  @override
  String get settingsAppLock => 'Sovelluslukitus';

  @override
  String get settingsAppLock15m => '15 minuuttia';

  @override
  String get settingsAppLock1m => '1 minuutti';

  @override
  String get settingsAppLock30m => '30 minuuttia';

  @override
  String get settingsAppLock5m => '5 minuuttia';

  @override
  String get settingsAppLockAfter => 'Lukitse ajan kuluttua';

  @override
  String get settingsAppLockHint =>
      'Lukitsee sovelluksen avaamisen sormenjäljellä, kasvojentunnistuksella tai puhelimen näytön lukituksella ja piilottaa sisällön sovellusvaihtajassa. Saapuvat puhelut ja ilmoitukset näkyvät edelleen.';

  @override
  String get settingsAppLockImmediately => 'Heti';

  @override
  String get settingsAppLockUnavailable =>
      'Ota ensin sormenjälki, kasvojentunnistus tai näytön lukitus käyttöön puhelimen asetuksissa.';

  @override
  String get settingsAppLockedReason => 'Avaa NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX on lukittu';

  @override
  String get settingsAppUnlock => 'Avaa lukitus';

  @override
  String get settingsAppearance => 'Ulkoasu';

  @override
  String get settingsCallWaiting => 'Koputus';

  @override
  String get settingsCallWaitingHint => 'Salli toisen puhelun hälyttää puhelun aikana.';

  @override
  String get settingsCalls => 'Puhelut';

  @override
  String get settingsClose => 'Sulje asetukset';

  @override
  String get settingsDefaultRoute => 'Oletusäänireitti';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Ei rekisteröityjä laitteita.';

  @override
  String get settingsDevicesHeading => 'Rekisteröidyt laitteet';

  @override
  String get settingsDevicesNoPermission =>
      'Vain järjestelmänvalvojat voivat nähdä tämän puhelinjärjestelmän laitteet.';

  @override
  String get settingsDiagnostics => 'Tallenna diagnostiikka';

  @override
  String get settingsDiagnosticsFailed => 'Diagnostiikkatiedostoa ei voitu tallentaa.';

  @override
  String get settingsDiagnosticsHint => 'Kirjoittaa tiedoston ilman tunnisteita, puhelinnumeroita tai nimiä.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostiikka tallennettu polkuun $path.';
  }

  @override
  String get settingsForwarding => 'Soitonsiirto';

  @override
  String get settingsForwardingTitle => 'Tila ja soitonsiirto';

  @override
  String get settingsGallery => 'Komponenttigalleria';

  @override
  String get settingsInputLevel => 'Tulotaso';

  @override
  String get settingsLanguage => 'Kieli';

  @override
  String get settingsLicences => 'Lisenssit';

  @override
  String get settingsLicencesNotices => 'Kolmansien osapuolten ilmoitukset';

  @override
  String get settingsLicencesPackages => 'Paketit';

  @override
  String get settingsMoveDown => 'Siirrä alas';

  @override
  String get settingsMoveUp => 'Siirrä ylös';

  @override
  String get settingsNoiseDefault => 'Melunvaimennus oletuksena';

  @override
  String get settingsNotifications => 'Ilmoitukset';

  @override
  String get settingsNotifyCalls => 'Saapuvat puhelut';

  @override
  String get settingsNotifyCallsHint => 'Aina päällä, jotta et menetä puheluita.';

  @override
  String get settingsNotifyMessages => 'Viestit';

  @override
  String get settingsNotifyMissed => 'Vastaamattomat puhelut';

  @override
  String get settingsNotifyPermissionOff => 'Ilmoitukset ovat pois päältä puhelimen asetuksissa.';

  @override
  String get settingsNotifyVoicemail => 'Vastaaja';

  @override
  String get settingsOpenPhoneSettings => 'Avaa puhelimen asetukset';

  @override
  String get settingsPermissionDefault => 'Ei vielä kysytty';

  @override
  String get settingsPermissionDenied => 'Estetty';

  @override
  String get settingsPermissionGranted => 'Sallittu';

  @override
  String get settingsPhoneCallList => 'Näytä puhelut puhelimen omassa puhelulokissa';

  @override
  String get settingsPhoneSystemActive => 'Numeronäppäimistö soittaa tästä';

  @override
  String get settingsPhoneSystemName => 'Nimi tässä puhelimessa';

  @override
  String get settingsPhoneSystemRename => 'Nimeä uudelleen';

  @override
  String get settingsPhoneSystemRenameTitle => 'Nimeä puhelinjärjestelmä uudelleen';

  @override
  String get settingsPlayTone => 'Toista soittoääni';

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
  String get settingsRingTone => 'Soittoääni';

  @override
  String get settingsRingToneSystem => 'Puhelimen oletus';

  @override
  String get settingsRouteBluetooth => 'Bluetooth tai kuulokkeet';

  @override
  String get settingsRouteEarpiece => 'Puhelin';

  @override
  String get settingsRouteSpeaker => 'Kaiutin';

  @override
  String get settingsRunSetup => 'Suorita käyttöönotto uudelleen';

  @override
  String get settingsSameAsPhone => 'Sama kuin puhelimessa';

  @override
  String get settingsSecurity => 'Suojaus';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: palvelin $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versio ei saatavilla';
  }

  @override
  String get settingsSessionsAndDevices => 'Istunnot ja laitteet';

  @override
  String get settingsSessionsThisPhone => 'Tämä puhelin';

  @override
  String get settingsSignInAgain => 'Kirjaudu uudelleen';

  @override
  String get settingsSignOutPhone => 'Kirjaudu ulos tästä puhelimesta';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Et saa enää puheluita järjestelmästä $name tähän puhelimeen ennen kuin kirjaudut uudelleen sisään.';
  }

  @override
  String get settingsStopTest => 'Lopeta';

  @override
  String get settingsTestMic => 'Testaa mikrofonia';

  @override
  String get settingsTestSpeaker => 'Toista testiääni';

  @override
  String get settingsTextSize => 'Tekstin koko';

  @override
  String get settingsTextSizeHint => 'Noudattaa puhelimen tekstikoon asetusta.';

  @override
  String get settingsTitle => 'Asetukset';

  @override
  String get settingsToneBright => 'Kirkas';

  @override
  String get settingsToneChord => 'Sointu';

  @override
  String get settingsToneClassic => 'Klassinen';

  @override
  String get settingsToneSoft => 'Pehmeä';

  @override
  String settingsVersion(String version) {
    return 'Versio $version';
  }

  @override
  String get settingsVibration => 'Värinä';

  @override
  String get setupAudioText => 'Sano jotain. Palkki liikkuu, kun mikrofoni kuulee sinut.';

  @override
  String get setupAudioTitle => 'Testaa ääni';

  @override
  String get setupMicAllow => 'Salli mikrofoni';

  @override
  String get setupMicAllowed => 'Mikrofoni sallittu.';

  @override
  String get setupMicText =>
      'NeoPBX tarvitsee mikrofonin puheluiden soittamiseen ja vastaanottamiseen. Ääntä lähetetään vain puhelun aikana.';

  @override
  String get setupNotificationsAllowed => 'Ilmoitukset sallittu.';

  @override
  String get setupNotificationsText => 'NeoPBX käyttää ilmoituksia saapuvista puheluista, viesteistä ja vastaajasta.';

  @override
  String get setupPlayTestSound => 'Toista testiääni';

  @override
  String get setupSkip => 'Ohita';

  @override
  String get setupStart => 'Aloita';

  @override
  String setupStep(String current, String total) {
    return 'Vaihe $current/$total';
  }

  @override
  String get setupSystemText =>
      'Numeronäppäimistön puhelut kulkevat tämän puhelinjärjestelmän kautta. Voit lisätä toisen myöhemmin Asetuksista.';

  @override
  String get setupSystemTitle => 'Valitse puhelinjärjestelmäsi';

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
  String get statusClear => 'Tyhjennä tila';

  @override
  String get statusCustomTime => 'Valitse aika';

  @override
  String get statusDnd => 'Älä häiritse';

  @override
  String get statusDndDetail => 'Puhelut menevät vastaajaan';

  @override
  String get statusDuration1h => '1 tunti';

  @override
  String get statusDuration2h => '2 tuntia';

  @override
  String get statusDuration30m => '30 minuuttia';

  @override
  String get statusDuration4h => '4 tuntia';

  @override
  String get statusDuration8h => '8 tuntia';

  @override
  String get statusNoRingDetail => 'Puhelut eivät soi laitteillasi';

  @override
  String get statusRevertTo => 'Vaihda sitten takaisin tilaan';

  @override
  String get statusSave => 'Tallenna';

  @override
  String get statusTitle => 'Tilasi';

  @override
  String statusUntilShort(String time) {
    return 'klo $time asti';
  }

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
