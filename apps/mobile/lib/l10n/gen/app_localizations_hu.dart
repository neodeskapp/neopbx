// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get addAddress => 'Cím';

  @override
  String get addChecking => 'A cím ellenőrzése';

  @override
  String get addErrorCertificate => 'Ennek a címnek a tanúsítványa nem érvényes, ezért az alkalmazás nem csatlakozik.';

  @override
  String get addErrorEmpty => 'Előbb írd be a címet.';

  @override
  String get addErrorHttp => 'Az alkalmazás csak https-en keresztül csatlakozik.';

  @override
  String get addErrorInvalid => 'Ez nem cím. Így írd be: pbx.example.com.';

  @override
  String get addErrorNetwork => 'A cím nem érhető el. Ellenőrizd a címet és a kapcsolatot.';

  @override
  String get addErrorNotNeopbx => 'Ezen a címen nem válaszol NeoPBX.';

  @override
  String get addText => 'Írd be a telefonrendszered címét. A rendszergazdád meg tudja mondani.';

  @override
  String get answer => 'Felvétel';

  @override
  String get askFirst => 'Előbb kérdezz';

  @override
  String get audio => 'Hang';

  @override
  String get backToCall => 'Vissza a híváshoz';

  @override
  String get barSettings => 'Beállítások';

  @override
  String barSystem(String name) {
    return 'Telefonrendszer: $name. Váltás';
  }

  @override
  String get call => 'Hívás';

  @override
  String get callAddNow => 'Hozzáadás a híváshoz';

  @override
  String get callAddPerson => 'Személy hozzáadása';

  @override
  String get callAddTitle => 'Személy hozzáadása a híváshoz';

  @override
  String callCalledYou(String number) {
    return 'Hívott téged innen: $number';
  }

  @override
  String get callControls => 'Hívásvezérlés';

  @override
  String get callFindColleague => 'Kolléga keresése';

  @override
  String get callGood => 'Jó kapcsolat';

  @override
  String get callHangUp => 'Hívás bontása';

  @override
  String callHeldRow(String name) {
    return '$name, tartásban. Váltás erre a hívásra';
  }

  @override
  String get callHereNow => 'Ez a hívás most itt van';

  @override
  String get callHoldAnswer => 'Tartás és fogadás';

  @override
  String callIncomingFrom(String name) {
    return 'Bejövő hívás tőle: $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Bejövő itt: $line';
  }

  @override
  String get callJoin => 'Összevonás';

  @override
  String get callMicOpen => 'Telefon beállításainak megnyitása';

  @override
  String get callMicText =>
      'A NeoPBX-nek mikrofon kell a hívások indításához és fogadásához. Kapcsold be a NeoPBX Mikrofon engedélyét a telefon beállításaiban, majd térj vissza.';

  @override
  String get callMicTitle => 'Mikrofon engedélyezése';

  @override
  String get callMove => 'Hívás áthelyezése';

  @override
  String get callMoveBack => 'Vissza erre a telefonra';

  @override
  String get callMoveCall => 'Hívás áthelyezése';

  @override
  String get callNoise => 'Zajszűrés';

  @override
  String callNowOn(String device) {
    return 'Most itt: $device';
  }

  @override
  String callOnHold(String time) {
    return 'Tartásban $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Itt: $line, innen: $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Újracsatlakozás, $seconds mp';
  }

  @override
  String get callReply => 'Válasz üzenettel';

  @override
  String get callReplyBusy => 'Másik hívásban vagyok. Kérlek, hagyj üzenetet.';

  @override
  String get callReplyChat => 'Tudnál küldeni egy csevegőüzenetet?';

  @override
  String get callReplyLater => 'Pár perc múlva visszahívlak.';

  @override
  String get callReplyOwn => 'Vagy írj sajátot';

  @override
  String get callReplySend => 'Küldés és elutasítás';

  @override
  String callReplyTitle(String name) {
    return 'Válasz neki: $name';
  }

  @override
  String get callResume => 'Folytatás';

  @override
  String get callSecondCall => 'Második hívás';

  @override
  String get callSendNow => 'Átadás most';

  @override
  String get callSendVoicemail => 'Küldés hangpostára';

  @override
  String get callSwap => 'Váltás';

  @override
  String get callTonesSent => 'Elküldött hangok';

  @override
  String get callTransfer => 'Átadás';

  @override
  String callTransferTitle(String name) {
    return 'Átadás: $name';
  }

  @override
  String get callVideo => 'Videó';

  @override
  String get callWeak => 'Gyenge kapcsolat';

  @override
  String get callWeakNote => 'Gyenge kapcsolat: a hálózatod hangot veszít';

  @override
  String callWith(String name) {
    return 'Hívás vele: $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Hívtad: $number';
  }

  @override
  String get cancel => 'Mégse';

  @override
  String get chatEmptyText => 'A kollégákkal folytatott csevegések és a kívülről érkező üzenetek itt jelennek meg.';

  @override
  String get chatEmptyTitle => 'Még nincsenek beszélgetések';

  @override
  String get close => 'Bezárás';

  @override
  String get commonBack => 'Vissza';

  @override
  String get commonContinue => 'Tovább';

  @override
  String get commonCopied => 'Vágólapra másolva';

  @override
  String get commonDone => 'Kész';

  @override
  String get commonNobodyMatches => 'Senki sem egyezik.';

  @override
  String get commonRefresh => 'Frissítés';

  @override
  String get commonRetry => 'Újrapróbálás';

  @override
  String get commonToday => 'Ma';

  @override
  String get commonYesterday => 'Tegnap';

  @override
  String get decline => 'Elutasítás';

  @override
  String dialCallAgain(String name, String number) {
    return '$name újrahívása, $number';
  }

  @override
  String dialCallTarget(String name) {
    return '$name hívása';
  }

  @override
  String get dialErase => 'Utolsó karakter törlése';

  @override
  String dialExtension(String number) {
    return 'Mellék: $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Hívás, kitölti: $name';
  }

  @override
  String get dialHash => 'Kettőskereszt';

  @override
  String get dialNothingTyped => 'Nincs beírva semmi';

  @override
  String get dialPad => 'Tárcsázó';

  @override
  String get dialPlaceholder => 'Írj be egy nevet vagy számot';

  @override
  String get dialPlus => 'Pluszjel hozzáadása';

  @override
  String get dialStar => 'Csillag';

  @override
  String get hold => 'Tartás';

  @override
  String get keypad => 'Billentyűzet';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Némítás';

  @override
  String get password => 'Jelszó';

  @override
  String get queuesActionFailed => 'Ez nem sikerült. Próbáld újra.';

  @override
  String get queuesEndBreak => 'Szünet vége';

  @override
  String get queuesLogInAll => 'Bejelentkezés mindenhova';

  @override
  String get queuesLogOutAll => 'Kijelentkezés mindenhonnan';

  @override
  String get queuesLoggedIn => 'Bejelentkezve';

  @override
  String queuesLoggedInTo(String name) {
    return 'Bejelentkezve ide: $name';
  }

  @override
  String get queuesMineFailed => 'A várólistáid nem tölthetők be.';

  @override
  String get queuesOnBreakSince => 'Szüneten ekkor óta:';

  @override
  String get queuesStateAvailable => 'Szabad';

  @override
  String get queuesStateBusy => 'Hívásban';

  @override
  String get queuesStateLoggedOut => 'Kijelentkezve';

  @override
  String get queuesStateOnBreak => 'Szüneten';

  @override
  String get queuesStateRinging => 'Cseng';

  @override
  String get queuesStateWrapUp => 'Utómunka';

  @override
  String get queuesTakeBreak => 'Szünet tartása';

  @override
  String get queuesTitle => 'Saját várólistáim';

  @override
  String get recentAddContact => 'Hozzáadás a névjegyekhez';

  @override
  String get recentAll => 'Mind';

  @override
  String get recentCallBack => 'Visszahívás';

  @override
  String get recentContactsDenied => 'Engedélyezd a névjegyeket a telefon beállításaiban a szám mentéséhez.';

  @override
  String get recentCopyNumber => 'Szám másolása';

  @override
  String get recentDetailFailed => 'A hívás részleteit nem sikerült betölteni.';

  @override
  String get recentEarpiece => 'Hallgató';

  @override
  String get recentElsewhere => 'Valaki más vette fel';

  @override
  String get recentEmptyIncoming => 'Nincs bejövő hívás.';

  @override
  String get recentEmptyMissed => 'Nincs nem fogadott hívás.';

  @override
  String get recentEmptyOutgoing => 'Nincs kimenő hívás.';

  @override
  String get recentEmptyText => 'Az eszközeiden indított és fogadott hívások itt jelennek meg.';

  @override
  String get recentEmptyTitle => 'Még nincsenek hívások';

  @override
  String get recentFactCall => 'Hívás';

  @override
  String get recentFactDevice => 'Eszköz';

  @override
  String get recentFactLength => 'Hossz';

  @override
  String get recentFactLine => 'Vonal';

  @override
  String get recentFactQuality => 'Minőség';

  @override
  String get recentFactQueue => 'Sor';

  @override
  String get recentFactWhen => 'Mikor';

  @override
  String get recentHiddenNumber => 'Rejtett szám';

  @override
  String get recentIncoming => 'Bejövő';

  @override
  String recentKindIncoming(String number) {
    return 'Bejövő, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Bejövő itt: $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Nem fogadott, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Kimenő, $number';
  }

  @override
  String get recentLoadFailed => 'A hívásokat nem sikerült betölteni.';

  @override
  String get recentLoadMore => 'Továbbiak betöltése';

  @override
  String get recentMissed => 'Nem fogadott';

  @override
  String get recentNoExtension => 'A fiókodhoz még nincs mellék rendelve.';

  @override
  String get recentOpenDialPad => 'Billentyűzet megnyitása';

  @override
  String get recentOutgoing => 'Kimenő';

  @override
  String get recentPause => 'Szünet';

  @override
  String get recentPlay => 'Lejátszás';

  @override
  String get recentPlayerFailed => 'A hangot nem lehetett lejátszani.';

  @override
  String get recentPosition => 'Pozíció';

  @override
  String get recentQualityFair => 'Közepes';

  @override
  String get recentQualityGood => 'Jó';

  @override
  String get recentQualityPoor => 'Gyenge';

  @override
  String get recentQualityReasonJitter => 'Ingadozó kapcsolat';

  @override
  String get recentQualityReasonLatency => 'Nagy késleltetés';

  @override
  String get recentQualityReasonNoAudio => 'Megszakadt hang';

  @override
  String get recentQualityReasonPacketLoss => 'Csomagvesztés';

  @override
  String get recentRecordingForbidden => 'Ezen a szerveren nem hallgathatsz meg felvételeket.';

  @override
  String get recentRecordingProcessing => 'A felvétel előkészítés alatt áll.';

  @override
  String get recentRecordingTitle => 'Felvétel';

  @override
  String get recentSavedContact => 'Mentve a névjegyekhez';

  @override
  String recentSpeakerChannel(String channel) {
    return '$channel. beszélő';
  }

  @override
  String get recentSummaryTitle => 'Összefoglaló';

  @override
  String get recentTranscribe => 'Átírás';

  @override
  String get recentTranscriptLoadFailed => 'Az átiratot nem sikerült betölteni.';

  @override
  String get recentTranscriptNone => 'Nincs átirat.';

  @override
  String get recentTranscriptPending => 'Az átirat készül.';

  @override
  String get recentTranscriptSilent => 'Senki sem beszélt benne.';

  @override
  String get recentTranscriptTitle => 'Átirat';

  @override
  String get record => 'Rögzítés';

  @override
  String get recoveryCode => 'Helyreállító kód';

  @override
  String get settingsAbout => 'Névjegy';

  @override
  String get settingsAppearance => 'Megjelenés';

  @override
  String get settingsClose => 'Beállítások bezárása';

  @override
  String get settingsGallery => 'Komponensgaléria';

  @override
  String get settingsLanguage => 'Nyelv';

  @override
  String get settingsLicences => 'Licencek';

  @override
  String get settingsRemove => 'Eltávolítás erről a telefonról';

  @override
  String get settingsRemoveText =>
      'Az alkalmazás kijelentkezik, és elfelejti ezt a telefonrendszert. Később újra hozzáadhatod.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Eltávolítod: $name?';
  }

  @override
  String get settingsSameAsPhone => 'Mint a telefonon';

  @override
  String get settingsSignInAgain => 'Bejelentkezés újra';

  @override
  String get settingsTitle => 'Beállítások';

  @override
  String settingsVersion(String version) {
    return 'Verzió: $version';
  }

  @override
  String get signIn => 'Bejelentkezés';

  @override
  String get signInCode => 'Kód';

  @override
  String get signInCodeText =>
      'Nyisd meg a hitelesítő alkalmazást, és írd be a hat számjegyet, amelyet ehhez a telefonrendszerhez mutat.';

  @override
  String get signInCodeTitle => 'Add meg a kódot';

  @override
  String get signInErrorUnknown => 'Valami hiba történt. Próbáld újra.';

  @override
  String get signInMustEnrol =>
      'A telefonrendszered először második faktort kér. Állítsd be a webes konzolon, majd jelentkezz be itt.';

  @override
  String get signInOtherAddress => 'Másik cím használata';

  @override
  String signInProvider(String name) {
    return 'Bejelentkezés ezzel: $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'A bejelentkezés ezen keresztül nem fejeződött be: $name.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Ez a telefonrendszer még nem tudja beléptetni az alkalmazást ezen keresztül: $name. Jelentkezz be a jelszavaddal, vagy kérdezd a rendszergazdát.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Bejelentkezés: $name';
  }

  @override
  String get signInUseAppCode => 'Az alkalmazás kódjának használata';

  @override
  String get signInUseRecovery => 'Helyreállító kód használata';

  @override
  String get signOut => 'Kijelentkezés';

  @override
  String get speaker => 'Hangszóró';

  @override
  String get statusAvailable => 'Elérhető';

  @override
  String get statusAvailableDetail => 'A hívások minden eszközödön csengenek';

  @override
  String get statusAway => 'Távol';

  @override
  String get statusAwayDetail => 'A hívások továbbra is csengenek, a csapat látja, hogy távol vagy';

  @override
  String statusChange(String status) {
    return 'Állapotod: $status. Állapot módosítása';
  }

  @override
  String get statusDnd => 'Ne zavarj';

  @override
  String get statusDndDetail => 'A hívások a hangpostára mennek';

  @override
  String get statusTitle => 'Állapotod';

  @override
  String get systemsAdd => 'Telefonrendszer hozzáadása';

  @override
  String systemsDetail(String name, String number) {
    return '$name, mellék: $number';
  }

  @override
  String get systemsHeading => 'Telefonrendszerek';

  @override
  String get systemsSignedOut => 'Kijelentkezve';

  @override
  String get systemsTitle => 'Telefonrendszer';

  @override
  String get tabsChat => 'Csevegés';

  @override
  String get tabsRecent => 'Legutóbbi';

  @override
  String tabsRecentCount(String count) {
    return 'Legutóbbi ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Legutóbbi, $count nem fogadott';
  }

  @override
  String get tabsTeam => 'Csapat';

  @override
  String get tabsVoicemail => 'Hangposta';

  @override
  String get teamAllDepartments => 'Minden osztály';

  @override
  String get teamChatAction => 'Csevegés';

  @override
  String get teamDepartment => 'Osztály';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, $number mellék';
  }

  @override
  String get teamEmptyText => 'A kollégáid és az állapotuk itt jelennek meg.';

  @override
  String get teamEmptyTitle => 'Nincs megjeleníthető kolléga';

  @override
  String get teamEveryone => 'Mindenki';

  @override
  String teamExtensionLine(String number) {
    return '$number mellék';
  }

  @override
  String get teamFavourite => 'Kedvenc';

  @override
  String get teamFavouriteFailed => 'A kedvenc mentése nem sikerült. Próbáld újra.';

  @override
  String get teamFavourites => 'Kedvencek';

  @override
  String get teamFavouritesOnly => 'Csak a kedvencek megjelenítése';

  @override
  String get teamLoadFailed => 'A kollégákat nem sikerült betölteni.';

  @override
  String get teamNobodyMatches => 'Senki sem felel meg a csapatból.';

  @override
  String get teamNumbers => 'Számok';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'Hívásban';

  @override
  String get teamPresenceOnHold => 'Tartva';

  @override
  String get teamPresenceRinging => 'Csörög';

  @override
  String get teamQueueBreak => 'Szüneten';

  @override
  String get teamQueueNoneWaiting => 'Senki sem várakozik';

  @override
  String teamQueueWaiting(String count) {
    return '$count várakozik';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active / $total aktív';
  }

  @override
  String get teamSearch => 'Keresés a csapatban';

  @override
  String get teamStatusCustom1 => 'Ebéd';

  @override
  String get teamStatusCustom2 => 'Üzleti út';

  @override
  String get teamStatusNote => 'Állapot';

  @override
  String get themeDark => 'Sötét';

  @override
  String get themeLight => 'Világos';

  @override
  String get username => 'Felhasználónév';

  @override
  String get voicemailEmptyText => 'A neked szóló üzenetek és a meghallgatható postafiókok itt jelennek meg.';

  @override
  String get voicemailEmptyTitle => 'Nincsenek üzenetek';
}
