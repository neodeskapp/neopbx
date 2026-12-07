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
  String get commonDone => 'Kész';

  @override
  String get commonLoading => 'Betöltés...';

  @override
  String get commonNobodyMatches => 'Senki sem egyezik.';

  @override
  String get commonNone => 'Nincs';

  @override
  String get commonOff => 'Ki';

  @override
  String get commonOn => 'Be';

  @override
  String get commonReadOnlyPage => 'Ezt az oldalt megtekintheti, de nem módosíthatja.';

  @override
  String get commonRefresh => 'Frissítés';

  @override
  String get commonRetry => 'Újra';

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
  String get errorNetwork => 'A szerver nem érhető el. Ellenőrizze a kapcsolatot, és próbálja újra.';

  @override
  String get errorNoPermission => 'Ehhez nincs jogosultsága. Forduljon egy rendszergazdához.';

  @override
  String get errorTryAgain => 'Újrapróbálás';

  @override
  String forwardingAllCallers(String when) {
    return '$when: minden hívó';
  }

  @override
  String get forwardingAllCallersShort => 'Minden hívó';

  @override
  String get forwardingBoxUnknown => 'Egy hangposta, amelyet nem látsz';

  @override
  String get forwardingBusyNow => 'Foglalt';

  @override
  String get forwardingCallerPattern => 'Hívók';

  @override
  String get forwardingCallerPatternHint =>
      'Egy szám, egy mellékállomás, anonymous, vagy számjegyek *-gal az elején vagy a végén. Üresen minden hívó.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Hívók: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Válassz hangpostát';

  @override
  String get forwardingChooseExtension => 'Válassz mellékállomást';

  @override
  String get forwardingColDays => 'Napok';

  @override
  String get forwardingDaysEvery => 'Minden nap';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, $from és $to között';
  }

  @override
  String get forwardingDaysWeekdays => 'Hétfőtől péntekig';

  @override
  String get forwardingDaysWeekend => 'Hétvége';

  @override
  String get forwardingDid => 'Hívott szám';

  @override
  String get forwardingDidHint => 'Csak az erre a számra érkező hívások. Üresen minden hívás.';

  @override
  String forwardingDidLine(String number) {
    return 'Ide: $number';
  }

  @override
  String get forwardingDndNote =>
      'A Ne zavarj egyik eszközt sem csengeti. A hívások oda mennek, ahová az alábbi szabályok mondják, vagy véget érnek.';

  @override
  String get forwardingDuration => 'Meddig';

  @override
  String get forwardingDurationHint => 'Utána az állapot visszaáll az előzőre.';

  @override
  String get forwardingDurationNone => 'Amíg meg nem változtatom';

  @override
  String get forwardingExceptionAdd => 'Kivétel hozzáadása';

  @override
  String get forwardingExceptionAddTitle => 'Kivétel hozzáadása';

  @override
  String get forwardingExceptionDelete => 'Törlés';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Törlöd a(z) $name kivételt? A hívásai ismét az állapot szabályait követik.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Kivétel törlése';

  @override
  String get forwardingExceptionDeleted => 'A kivétel törölve.';

  @override
  String get forwardingExceptionDestination => 'Hová mennek a hívások';

  @override
  String get forwardingExceptionEdit => 'Szerkesztés';

  @override
  String get forwardingExceptionEditTitle => 'Kivétel szerkesztése';

  @override
  String get forwardingExceptionName => 'Név';

  @override
  String get forwardingExceptionNameHint => 'Hogy újra megtaláld, például Hamburgi iroda.';

  @override
  String get forwardingExceptionSave => 'Kivétel mentése';

  @override
  String get forwardingExceptionSaved => 'A kivétel mentve.';

  @override
  String get forwardingExceptionUnnamed => 'Név nélkül';

  @override
  String get forwardingExceptionsEmpty => 'Nincsenek kivételek. Minden hívás az állapot szabályait követi.';

  @override
  String get forwardingExceptionsNote =>
      'A kivételek az állapot szabályai előtt jönnek, ebben a sorrendben. Az első, amely illik a hívóra, a számra és az időre, viszi a hívást.';

  @override
  String get forwardingExceptionsTitle => 'Kivételek';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: külső hívók';
  }

  @override
  String get forwardingFrom => 'Ettől';

  @override
  String get forwardingHoursInvalid => 'Add meg mindkét időpontot, vagy egyiket sem, és két különbözőt.';

  @override
  String get forwardingHoursNote =>
      'Napok nélkül minden nap számít. Időpontok nélkül az egész nap számít. Az időpontok az osztály időzónájában értendők.';

  @override
  String get forwardingHoursTitle => 'Napok és időpontok';

  @override
  String get forwardingIgnoreRingGroups => 'Hagyj ki a csengetési csoportok hívásaiból';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: e telefonrendszer hívói';
  }

  @override
  String get forwardingLoadFailed => 'Ezt nem sikerült betölteni.';

  @override
  String get forwardingMessage => 'Üzenet';

  @override
  String get forwardingMessageHint => 'Mások az állapotod mellett látják, például 14 órától újra itt.';

  @override
  String get forwardingMobileConfirm => 'Hívások fogadása a mobilon az 1-es gombbal';

  @override
  String get forwardingMobileConfirmHint =>
      'A mobil hangjelzést hall, és az 1-gyel veszi fel a hívást. Ha a mobil hangpostája veszi fel, a hívás fogadatlannak számít.';

  @override
  String get forwardingMobileNumber => 'Mobilszám';

  @override
  String get forwardingMobileNumberHint =>
      'A szám, amelyet a Saját mobil hív. A hívás úgy megy ki, mint egy általad indított hívás, a híváskorlátozásoddal.';

  @override
  String get forwardingMobileTitle => 'Saját mobil';

  @override
  String get forwardingMultipleCalls => 'További hívások fogadása hívás közben';

  @override
  String get forwardingMultipleCallsHint => 'Ki: amíg hívásban vagy, az új hívások a foglalt szabályt követik.';

  @override
  String get forwardingNameCustom1 => 'Az első saját állapot neve';

  @override
  String get forwardingNameCustom2 => 'A második saját állapot neve';

  @override
  String get forwardingNamesNote => 'A két saját állapot általad adott neve. Üresen a telefonrendszer nevét kapja.';

  @override
  String get forwardingNamesTitle => 'Állapotok nevei';

  @override
  String get forwardingNoExtension =>
      'A fiókodnak nincs mellékállomása, így állapota és átirányítása sincs. Kérj egyet egy rendszergazdától.';

  @override
  String get forwardingPush => 'Értesítsd az alkalmazásokat a bejövő hívásokról';

  @override
  String get forwardingQueues => 'Várólisták';

  @override
  String get forwardingQueuesHint => 'Mit tesz ez az állapot a várólistás bejelentkezéseiddel.';

  @override
  String get forwardingQueuesKeep => 'Maradjanak, ahogy vannak';

  @override
  String get forwardingQueuesLogIn => 'Bejelentkezés a várólistáimba';

  @override
  String get forwardingQueuesLogOut => 'Kijelentkezés a várólistáimból';

  @override
  String get forwardingRingDevices => 'Csengessenek az eszközeim';

  @override
  String get forwardingRingDevicesHint => 'Kikapcsolva minden hívás azonnal a nincs válasz szabályhoz kerül.';

  @override
  String get forwardingRingMobile => 'Egyszerre csengessen a mobilom is';

  @override
  String get forwardingRingMobileHint => 'Ehhez lent egy mobilszám kell.';

  @override
  String get forwardingRingSeconds => 'Csengetési idő másodpercben';

  @override
  String get forwardingRingSecondsHint =>
      'Meddig csengenek az eszközök, mielőtt a hívás fogadatlannak számít. A 0 a mellékállomás csengetési idejét használja.';

  @override
  String get forwardingRingSecondsInvalid => 'A csengetési idő 0 vagy 5–600 másodperc.';

  @override
  String get forwardingRulesNote =>
      'Válassz egy állapotot, és add meg, hová mennek a hívásai. E telefonrendszer hívói és a külső hívók különböző helyre mehetnek.';

  @override
  String get forwardingRulesTitle => 'Átirányítás állapot szerint';

  @override
  String get forwardingSameForAll => 'Minden hívónak ugyanaz';

  @override
  String get forwardingSave => 'Átirányítás mentése';

  @override
  String get forwardingSaveFailed => 'Az átirányítást nem sikerült menteni.';

  @override
  String get forwardingSaved => 'Az átirányítás mentve.';

  @override
  String get forwardingSendTo => 'A hívások küldése ide';

  @override
  String get forwardingStatusCustom1 => 'Ebéd';

  @override
  String get forwardingStatusCustom2 => 'Üzleti út';

  @override
  String get forwardingTargetBusy => 'Foglaltjelzés';

  @override
  String get forwardingTargetExtension => 'Másik mellékállomás';

  @override
  String get forwardingTargetExternal => 'Külső szám';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'A(z) $status egyik szabályából hiányzik a mellékállomás vagy a szám.';
  }

  @override
  String get forwardingTargetMissing => 'Válassz mellékállomást, vagy adj meg egy számot.';

  @override
  String get forwardingTargetMyMobile => 'Saját mobil';

  @override
  String get forwardingTargetNone => 'Sehová, a hívás vége';

  @override
  String get forwardingTargetVoicemail => 'Hangposta';

  @override
  String get forwardingTo => 'Eddig';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Eddig: $at, utána $status';
  }

  @override
  String get forwardingWhenBusy => 'Ha foglalt';

  @override
  String get forwardingWhenBusyHint => 'Ha nem fogadsz több hívást, vagy elutasítasz egyet.';

  @override
  String get forwardingWhenNoAnswer => 'Ha senki nem veszi fel';

  @override
  String get forwardingWhenNoAnswerHint => 'A csengetési idő után, vagy azonnal, ha egy eszköz sem csenget.';

  @override
  String get forwardingWhenUnregistered => 'Ha egy eszköz sincs online';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Ha egyik telefonod, alkalmazásod vagy webes telefonod sincs bejelentkezve.';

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
  String get recentEmptyText => 'Az eszközeiden indított és fogadott hívások itt jelennek meg.';

  @override
  String get recentEmptyTitle => 'Még nincsenek hívások';

  @override
  String get recentOpenDialPad => 'Billentyűzet megnyitása';

  @override
  String get record => 'Rögzítés';

  @override
  String get recoveryCode => 'Helyreállító kód';

  @override
  String get sessionsEmpty => 'Nincsenek munkamenetek.';

  @override
  String get sessionsEnd => 'Befejezés';

  @override
  String get sessionsEndFailed => 'A munkamenetet nem sikerült befejezni.';

  @override
  String sessionsLastSeen(String time) {
    return 'Utoljára aktív: $time';
  }

  @override
  String get sessionsLoadFailed => 'A munkameneteket nem sikerült betölteni.';

  @override
  String get sessionsOwnNote => 'Hol van most bejelentkezve a fiókod.';

  @override
  String get sessionsSignOutEverywhere => 'Kijelentkezés mindenhol…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'A fiókod minden munkamenete véget ér, ez is. Utána újra bejelentkezel.';

  @override
  String sessionsStartedAt(String date) {
    return 'Bejelentkezve: $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Bejelentkezve: $date, innen: $ip';
  }

  @override
  String get sessionsTitle => 'Munkamenetek';

  @override
  String get sessionsUnknownDevice => 'Ismeretlen böngésző';

  @override
  String get settingsAbout => 'Névjegy';

  @override
  String get settingsAllowNotifications => 'Értesítések engedélyezése';

  @override
  String get settingsAppLock => 'Alkalmazászár';

  @override
  String get settingsAppLock15m => '15 perc';

  @override
  String get settingsAppLock1m => '1 perc';

  @override
  String get settingsAppLock30m => '30 perc';

  @override
  String get settingsAppLock5m => '5 perc';

  @override
  String get settingsAppLockAfter => 'Zárolás ennyi idő után';

  @override
  String get settingsAppLockHint =>
      'Ujjlenyomattal, arcfelismeréssel vagy a telefon képernyőzárával zárolja az alkalmazás megnyitását, és elrejti a tartalmat az alkalmazásváltóban. A bejövő hívások és az értesítések továbbra is megjelennek.';

  @override
  String get settingsAppLockImmediately => 'Azonnal';

  @override
  String get settingsAppLockUnavailable =>
      'Először állíts be ujjlenyomatot, arcfelismerést vagy képernyőzárat a telefon beállításaiban.';

  @override
  String get settingsAppLockedReason => 'NeoPBX feloldása';

  @override
  String get settingsAppLockedTitle => 'A NeoPBX zárolva van';

  @override
  String get settingsAppUnlock => 'Feloldás';

  @override
  String get settingsAppearance => 'Megjelenés';

  @override
  String get settingsCallWaiting => 'Hívásvárakoztatás';

  @override
  String get settingsCallWaitingHint => 'Második hívás csörgésének engedélyezése hívás közben.';

  @override
  String get settingsCalls => 'Hívások';

  @override
  String get settingsClose => 'Beállítások bezárása';

  @override
  String get settingsDefaultRoute => 'Alapértelmezett hangút';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Nincs regisztrált eszköz.';

  @override
  String get settingsDevicesHeading => 'Regisztrált eszközök';

  @override
  String get settingsDevicesNoPermission => 'Csak rendszergazdák láthatják a telefonrendszer eszközeit.';

  @override
  String get settingsDiagnostics => 'Diagnosztika mentése';

  @override
  String get settingsDiagnosticsFailed => 'A diagnosztikai fájl mentése nem sikerült.';

  @override
  String get settingsDiagnosticsHint => 'Tokenek, telefonszámok és nevek nélküli fájlt ír.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'A diagnosztika mentve ide: $path.';
  }

  @override
  String get settingsForwarding => 'Átirányítás';

  @override
  String get settingsForwardingTitle => 'Állapot és átirányítás';

  @override
  String get settingsGallery => 'Komponensgaléria';

  @override
  String get settingsInputLevel => 'Bemeneti szint';

  @override
  String get settingsLanguage => 'Nyelv';

  @override
  String get settingsLicences => 'Licencek';

  @override
  String get settingsLicencesNotices => 'Harmadik féltől származó közlemények';

  @override
  String get settingsLicencesPackages => 'Csomagok';

  @override
  String get settingsMoveDown => 'Mozgatás lefelé';

  @override
  String get settingsMoveUp => 'Mozgatás felfelé';

  @override
  String get settingsNoiseDefault => 'Zajcsökkentés alapértelmezés szerint';

  @override
  String get settingsNotifications => 'Értesítések';

  @override
  String get settingsNotifyCalls => 'Bejövő hívások';

  @override
  String get settingsNotifyCallsHint => 'Mindig be van kapcsolva, hogy ne maradj le egy hívásról sem.';

  @override
  String get settingsNotifyMessages => 'Üzenetek';

  @override
  String get settingsNotifyMissed => 'Nem fogadott hívások';

  @override
  String get settingsNotifyPermissionOff => 'Az értesítések ki vannak kapcsolva a telefon beállításaiban.';

  @override
  String get settingsNotifyVoicemail => 'Hangposta';

  @override
  String get settingsOpenPhoneSettings => 'Telefonbeállítások megnyitása';

  @override
  String get settingsPermissionDefault => 'Még nem kérdezte';

  @override
  String get settingsPermissionDenied => 'Letiltva';

  @override
  String get settingsPermissionGranted => 'Engedélyezve';

  @override
  String get settingsPhoneCallList => 'Hívások megjelenítése a telefon híváslistájában';

  @override
  String get settingsPhoneSystemActive => 'A tárcsázó innen hív';

  @override
  String get settingsPhoneSystemName => 'Név ezen a telefonon';

  @override
  String get settingsPhoneSystemRename => 'Átnevezés';

  @override
  String get settingsPhoneSystemRenameTitle => 'Telefonrendszer átnevezése';

  @override
  String get settingsPlayTone => 'Csengőhang lejátszása';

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
  String get settingsRingTone => 'Csengőhang';

  @override
  String get settingsRingToneSystem => 'A telefon alapértelmezése';

  @override
  String get settingsRouteBluetooth => 'Bluetooth vagy headset';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Hangszóró';

  @override
  String get settingsRunSetup => 'Beállítás újraindítása';

  @override
  String get settingsSameAsPhone => 'Mint a telefonon';

  @override
  String get settingsSecurity => 'Biztonság';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: szerver $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: a verzió nem érhető el';
  }

  @override
  String get settingsSessionsAndDevices => 'Munkamenetek és eszközök';

  @override
  String get settingsSessionsThisPhone => 'Ez a telefon';

  @override
  String get settingsSignInAgain => 'Bejelentkezés újra';

  @override
  String get settingsSignOutPhone => 'Kijelentkezés ezen a telefonon';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Amíg újra be nem jelentkezel, nem kapsz hívásokat innen: $name.';
  }

  @override
  String get settingsStopTest => 'Leállítás';

  @override
  String get settingsTestMic => 'Mikrofon tesztelése';

  @override
  String get settingsTestSpeaker => 'Teszthang lejátszása';

  @override
  String get settingsTextSize => 'Szövegméret';

  @override
  String get settingsTextSizeHint => 'A telefon szövegméret-beállítását követi.';

  @override
  String get settingsTitle => 'Beállítások';

  @override
  String get settingsToneBright => 'Élénk';

  @override
  String get settingsToneChord => 'Akkord';

  @override
  String get settingsToneClassic => 'Klasszikus';

  @override
  String get settingsToneSoft => 'Lágy';

  @override
  String settingsVersion(String version) {
    return 'Verzió: $version';
  }

  @override
  String get settingsVibration => 'Rezgés';

  @override
  String get setupAudioText => 'Mondj valamit. A sáv mozog, amikor a mikrofon hall téged.';

  @override
  String get setupAudioTitle => 'Teszteld a hangot';

  @override
  String get setupMicAllow => 'Mikrofon engedélyezése';

  @override
  String get setupMicAllowed => 'A mikrofon engedélyezve van.';

  @override
  String get setupMicText =>
      'A NeoPBX-nek a mikrofonra van szüksége hívások indításához és fogadásához. Hang csak hívás közben továbbítódik.';

  @override
  String get setupNotificationsAllowed => 'Az értesítések engedélyezve vannak.';

  @override
  String get setupNotificationsText => 'A NeoPBX értesítésekkel jelzi a bejövő hívásokat, üzeneteket és hangpostát.';

  @override
  String get setupPlayTestSound => 'Teszt hang lejátszása';

  @override
  String get setupSkip => 'Kihagyás';

  @override
  String get setupStart => 'Kezdés';

  @override
  String setupStep(String current, String total) {
    return '$current. lépés / $total';
  }

  @override
  String get setupSystemText =>
      'A tárcsázóról indított hívások ezen a telefonrendszeren mennek át. Később a Beállításokban adhatsz hozzá másikat.';

  @override
  String get setupSystemTitle => 'Válaszd ki a telefonrendszered';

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
  String get statusClear => 'Állapot törlése';

  @override
  String get statusCustomTime => 'Időpont választása';

  @override
  String get statusDnd => 'Ne zavarj';

  @override
  String get statusDndDetail => 'A hívások a hangpostára mennek';

  @override
  String get statusDuration1h => '1 óra';

  @override
  String get statusDuration2h => '2 óra';

  @override
  String get statusDuration30m => '30 perc';

  @override
  String get statusDuration4h => '4 óra';

  @override
  String get statusDuration8h => '8 óra';

  @override
  String get statusNoRingDetail => 'A hívások nem csörögnek az eszközeiden';

  @override
  String get statusRevertTo => 'Utána visszaállítás erre';

  @override
  String get statusSave => 'Mentés';

  @override
  String get statusTitle => 'Állapotod';

  @override
  String statusUntilShort(String time) {
    return '$time-ig';
  }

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
  String get tabsTeam => 'Csapat';

  @override
  String get tabsVoicemail => 'Hangposta';

  @override
  String get teamEmptyText => 'A kollégáid és az állapotuk itt jelennek meg.';

  @override
  String get teamEmptyTitle => 'Nincs megjeleníthető kolléga';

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
