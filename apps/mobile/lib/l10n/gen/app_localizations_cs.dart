// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Czech (`cs`).
class AppLocalizationsCs extends AppLocalizations {
  AppLocalizationsCs([String locale = 'cs']) : super(locale);

  @override
  String get addAddress => 'Adresa';

  @override
  String get addChecking => 'Kontrola adresy';

  @override
  String get addErrorCertificate => 'Certifikát této adresy není platný, proto se aplikace nepřipojí.';

  @override
  String get addErrorEmpty => 'Nejdřív zadej adresu.';

  @override
  String get addErrorHttp => 'Aplikace se připojuje jen přes https.';

  @override
  String get addErrorInvalid => 'Tohle není adresa. Zadej ji jako pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adresa není dostupná. Zkontroluj ji i připojení.';

  @override
  String get addErrorNotNeopbx => 'Na této adrese neodpovídá žádná NeoPBX.';

  @override
  String get addText => 'Zadej adresu své telefonní ústředny. Řekne ti ji tvůj správce.';

  @override
  String get answer => 'Přijmout';

  @override
  String get askFirst => 'Nejdřív se zeptat';

  @override
  String get audio => 'Zvuk';

  @override
  String get backToCall => 'Zpět k hovoru';

  @override
  String get barSettings => 'Nastavení';

  @override
  String barSystem(String name) {
    return 'Telefonní ústředna: $name. Přepnout';
  }

  @override
  String get call => 'Volat';

  @override
  String get callAddNow => 'Přidat do hovoru';

  @override
  String get callAddPerson => 'Přidat osobu';

  @override
  String get callAddTitle => 'Přidat osobu do hovoru';

  @override
  String callCalledYou(String number) {
    return 'Volal(a) ti z $number';
  }

  @override
  String get callControls => 'Ovládání hovoru';

  @override
  String get callFindColleague => 'Najít kolegu';

  @override
  String get callGood => 'Dobré připojení';

  @override
  String get callHangUp => 'Zavěsit';

  @override
  String callHeldRow(String name) {
    return '$name, podrženo. Přepnout na tento hovor';
  }

  @override
  String get callHereNow => 'Tento hovor je teď tady';

  @override
  String get callHoldAnswer => 'Podržet a přijmout';

  @override
  String callIncomingFrom(String name) {
    return 'Příchozí hovor od $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Příchozí na $line';
  }

  @override
  String get callJoin => 'Spojit';

  @override
  String get callMicOpen => 'Otevřít nastavení telefonu';

  @override
  String get callMicText =>
      'NeoPBX potřebuje mikrofon, aby mohl volat a přijímat hovory. Zapni Mikrofon pro NeoPBX v nastavení telefonu a vrať se.';

  @override
  String get callMicTitle => 'Povolit mikrofon';

  @override
  String get callMove => 'Přesunout tento hovor';

  @override
  String get callMoveBack => 'Přesunout zpět na tento telefon';

  @override
  String get callMoveCall => 'Přesunout hovor';

  @override
  String get callNoise => 'Potlačení šumu';

  @override
  String callNowOn(String device) {
    return 'Teď na $device';
  }

  @override
  String callOnHold(String time) {
    return 'Podrženo $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Na $line z $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Znovu připojuji, $seconds s';
  }

  @override
  String get callReply => 'Odpovědět zprávou';

  @override
  String get callReplyBusy => 'Mám jiný hovor. Nech mi prosím zprávu.';

  @override
  String get callReplyChat => 'Můžeš mi poslat zprávu v chatu?';

  @override
  String get callReplyLater => 'Zavolám ti zpátky za pár minut.';

  @override
  String get callReplyOwn => 'Nebo napiš vlastní';

  @override
  String get callReplySend => 'Odeslat a odmítnout';

  @override
  String callReplyTitle(String name) {
    return 'Odpovědět $name';
  }

  @override
  String get callResume => 'Pokračovat';

  @override
  String get callSecondCall => 'Druhý hovor';

  @override
  String get callSendNow => 'Přepojit hned';

  @override
  String get callSendVoicemail => 'Poslat do hlasové schránky';

  @override
  String get callSwap => 'Přepnout';

  @override
  String get callTonesSent => 'Odeslané tóny';

  @override
  String get callTransfer => 'Přepojit';

  @override
  String callTransferTitle(String name) {
    return 'Přepojit $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Slabé připojení';

  @override
  String get callWeakNote => 'Slabé připojení: tvoje síť ztrácí zvuk';

  @override
  String callWith(String name) {
    return 'Hovor s $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Volal(a) jsi na $number';
  }

  @override
  String get cancel => 'Zrušit';

  @override
  String get chatEmptyText => 'Chaty s kolegy a zprávy zvenčí se zobrazí tady.';

  @override
  String get chatEmptyTitle => 'Zatím žádné konverzace';

  @override
  String get close => 'Zavřít';

  @override
  String get commonBack => 'Zpět';

  @override
  String get commonContinue => 'Pokračovat';

  @override
  String get commonDone => 'Hotovo';

  @override
  String get commonLoading => 'Načítání...';

  @override
  String get commonNobodyMatches => 'Nikdo neodpovídá.';

  @override
  String get commonNone => 'Žádné';

  @override
  String get commonOff => 'Vypnuto';

  @override
  String get commonOn => 'Zapnuto';

  @override
  String get commonReadOnlyPage => 'Tuto stránku můžete zobrazit, ale ne měnit.';

  @override
  String get commonRefresh => 'Obnovit';

  @override
  String get commonRetry => 'Zkusit znovu';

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
  String get decline => 'Odmítnout';

  @override
  String dialCallAgain(String name, String number) {
    return 'Znovu zavolat $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Zavolat $name';
  }

  @override
  String get dialErase => 'Smazat poslední znak';

  @override
  String dialExtension(String number) {
    return 'Linka $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Zavolat, doplní $name';
  }

  @override
  String get dialHash => 'Mřížka';

  @override
  String get dialNothingTyped => 'Nic nezadáno';

  @override
  String get dialPad => 'Číselník';

  @override
  String get dialPlaceholder => 'Zadej jméno nebo číslo';

  @override
  String get dialPlus => 'Přidat znaménko plus';

  @override
  String get dialStar => 'Hvězdička';

  @override
  String get errorNetwork => 'Server není dostupný. Zkontrolujte připojení a zkuste to znovu.';

  @override
  String get errorNoPermission => 'K této akci nemáte oprávnění. Obraťte se na správce.';

  @override
  String get errorTryAgain => 'Zkusit znovu';

  @override
  String forwardingAllCallers(String when) {
    return '$when: všichni volající';
  }

  @override
  String get forwardingAllCallersShort => 'Všichni volající';

  @override
  String get forwardingBoxUnknown => 'Schránka, kterou nevidíš';

  @override
  String get forwardingBusyNow => 'Obsazeno';

  @override
  String get forwardingCallerPattern => 'Volající';

  @override
  String get forwardingCallerPatternHint =>
      'Číslo, linka, anonymous nebo číslice s * na začátku či na konci. Prázdné pro všechny volající.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Volající: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Vyber schránku';

  @override
  String get forwardingChooseExtension => 'Vyberte linku';

  @override
  String get forwardingColDays => 'Dny';

  @override
  String get forwardingDaysEvery => 'Každý den';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, od $from do $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Pondělí až pátek';

  @override
  String get forwardingDaysWeekend => 'Víkend';

  @override
  String get forwardingDid => 'Volané číslo';

  @override
  String get forwardingDidHint => 'Jen hovory na toto číslo. Prázdné pro každý hovor.';

  @override
  String forwardingDidLine(String number) {
    return 'Na $number';
  }

  @override
  String get forwardingDndNote =>
      'Nerušit nenechá vyzvánět žádné zařízení. Hovory jdou tam, kam říkají pravidla níže, nebo skončí.';

  @override
  String get forwardingDuration => 'Na jak dlouho';

  @override
  String get forwardingDurationHint => 'Potom se stav vrátí na předchozí.';

  @override
  String get forwardingDurationNone => 'Dokud ho nezměním';

  @override
  String get forwardingExceptionAdd => 'Přidat výjimku';

  @override
  String get forwardingExceptionAddTitle => 'Přidat výjimku';

  @override
  String get forwardingExceptionDelete => 'Smazat';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Smazat výjimku $name? Její hovory se znovu řídí pravidly stavu.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Smazat výjimku';

  @override
  String get forwardingExceptionDeleted => 'Výjimka smazána.';

  @override
  String get forwardingExceptionDestination => 'Kam hovory jdou';

  @override
  String get forwardingExceptionEdit => 'Upravit';

  @override
  String get forwardingExceptionEditTitle => 'Upravit výjimku';

  @override
  String get forwardingExceptionName => 'Název';

  @override
  String get forwardingExceptionNameHint => 'Abyste ji znovu našli, například Kancelář Hamburk.';

  @override
  String get forwardingExceptionSave => 'Uložit výjimku';

  @override
  String get forwardingExceptionSaved => 'Výjimka uložena.';

  @override
  String get forwardingExceptionUnnamed => 'Bez názvu';

  @override
  String get forwardingExceptionsEmpty => 'Žádné výjimky. Každý hovor se řídí pravidly stavu.';

  @override
  String get forwardingExceptionsNote =>
      'Výjimky mají přednost před pravidly stavu, v tomto pořadí. Hovor převezme první, která odpovídá volajícímu, číslu a času.';

  @override
  String get forwardingExceptionsTitle => 'Výjimky';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: volající zvenku';
  }

  @override
  String get forwardingFrom => 'Od';

  @override
  String get forwardingHoursInvalid => 'Zadejte oba časy, nebo žádný, a dva různé časy.';

  @override
  String get forwardingHoursNote =>
      'Bez dnů platí každý den. Bez časů platí celý den. Časy jsou v časovém pásmu oddělení.';

  @override
  String get forwardingHoursTitle => 'Dny a časy';

  @override
  String get forwardingIgnoreRingGroups => 'Vynechat mě z hovorů na vyzváněcí skupiny';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: volající z této ústředny';
  }

  @override
  String get forwardingLoadFailed => 'Načtení se nepodařilo.';

  @override
  String get forwardingMessage => 'Zpráva';

  @override
  String get forwardingMessageHint => 'Ostatní ji vidí u vašeho stavu, například Zpět ve 14:00.';

  @override
  String get forwardingMobileConfirm => 'Přijímat hovory na mobilu klávesou 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Mobil uslyší tón a přijme hovor klávesou 1. Když hovor přijme hlasová schránka mobilu, počítá se jako nepřijatý.';

  @override
  String get forwardingMobileNumber => 'Číslo mobilu';

  @override
  String get forwardingMobileNumberHint =>
      'Číslo, které volá Můj mobil. Hovor odchází jako hovor, který voláte vy, s vaším blokováním hovorů.';

  @override
  String get forwardingMobileTitle => 'Můj mobil';

  @override
  String get forwardingMultipleCalls => 'Přijímat další hovory během hovoru';

  @override
  String get forwardingMultipleCallsHint => 'Vypnuto: během hovoru jdou nové hovory podle pravidla pro obsazeno.';

  @override
  String get forwardingNameCustom1 => 'Název prvního vlastního stavu';

  @override
  String get forwardingNameCustom2 => 'Název druhého vlastního stavu';

  @override
  String get forwardingNamesNote => 'Vaše názvy dvou vlastních stavů. Prázdné převezme název ústředny.';

  @override
  String get forwardingNamesTitle => 'Názvy stavů';

  @override
  String get forwardingNoExtension => 'Váš účet nemá linku, a tedy ani stav a přesměrování. Požádejte o ni správce.';

  @override
  String get forwardingPush => 'Upozorňovat aplikace na příchozí hovory';

  @override
  String get forwardingQueues => 'Fronty';

  @override
  String get forwardingQueuesHint => 'Co tento stav udělá s vašimi přihlášeními do front.';

  @override
  String get forwardingQueuesKeep => 'Nechat beze změny';

  @override
  String get forwardingQueuesLogIn => 'Přihlásit do mých front';

  @override
  String get forwardingQueuesLogOut => 'Odhlásit z mých front';

  @override
  String get forwardingRingDevices => 'Vyzvánět na mých zařízeních';

  @override
  String get forwardingRingDevicesHint => 'Vypnuto pošle každý hovor hned na pravidlo pro nepřijatý hovor.';

  @override
  String get forwardingRingMobile => 'Vyzvánět zároveň na mém mobilu';

  @override
  String get forwardingRingMobileHint => 'Potřebuje číslo mobilu níže.';

  @override
  String get forwardingRingSeconds => 'Doba vyzvánění v sekundách';

  @override
  String get forwardingRingSecondsHint =>
      'Jak dlouho zařízení vyzvánějí, než se hovor počítá jako nepřijatý. 0 převezme dobu linky.';

  @override
  String get forwardingRingSecondsInvalid => 'Doba vyzvánění je 0 nebo 5 až 600 sekund.';

  @override
  String get forwardingRulesNote =>
      'Vyberte stav a určete, kam jdou jeho hovory. Volající z této ústředny a zvenku mohou jít na různá místa.';

  @override
  String get forwardingRulesTitle => 'Přesměrování podle stavu';

  @override
  String get forwardingSameForAll => 'Stejně pro všechny volající';

  @override
  String get forwardingSave => 'Uložit přesměrování';

  @override
  String get forwardingSaveFailed => 'Přesměrování se nepodařilo uložit.';

  @override
  String get forwardingSaved => 'Přesměrování uloženo.';

  @override
  String get forwardingSendTo => 'Posílat hovory na';

  @override
  String get forwardingStatusCustom1 => 'Oběd';

  @override
  String get forwardingStatusCustom2 => 'Služební cesta';

  @override
  String get forwardingTargetBusy => 'Obsazovací tón';

  @override
  String get forwardingTargetExtension => 'Jiná linka';

  @override
  String get forwardingTargetExternal => 'Externí číslo';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Pravidlu stavu $status chybí linka nebo číslo.';
  }

  @override
  String get forwardingTargetMissing => 'Vyberte linku nebo zadejte číslo.';

  @override
  String get forwardingTargetMyMobile => 'Můj mobil';

  @override
  String get forwardingTargetNone => 'Nikam, ukončit hovor';

  @override
  String get forwardingTargetVoicemail => 'Hlasová schránka';

  @override
  String get forwardingTo => 'Do';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Do $at, potom $status';
  }

  @override
  String get forwardingWhenBusy => 'Při obsazení';

  @override
  String get forwardingWhenBusyHint => 'Když už nepřijímáte další hovory nebo jeden odmítnete.';

  @override
  String get forwardingWhenNoAnswer => 'Když nikdo nepřijme';

  @override
  String get forwardingWhenNoAnswerHint => 'Po době vyzvánění, nebo hned, když nevyzvání žádné zařízení.';

  @override
  String get forwardingWhenUnregistered => 'Když žádné zařízení není online';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Když není přihlášený žádný z vašich telefonů, aplikací ani webových telefonů.';

  @override
  String get hold => 'Podržet';

  @override
  String get keypad => 'Klávesnice';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Ztlumit';

  @override
  String get password => 'Heslo';

  @override
  String get recentEmptyText => 'Hovory, které vedeš a přijímáš na svých zařízeních, se zobrazí tady.';

  @override
  String get recentEmptyTitle => 'Zatím žádné hovory';

  @override
  String get recentOpenDialPad => 'Otevřít klávesnici';

  @override
  String get record => 'Nahrávat';

  @override
  String get recoveryCode => 'Obnovovací kód';

  @override
  String get sessionsEmpty => 'Žádné relace.';

  @override
  String get sessionsEnd => 'Ukončit';

  @override
  String get sessionsEndFailed => 'Relaci se nepodařilo ukončit.';

  @override
  String sessionsLastSeen(String time) {
    return 'Naposledy aktivní: $time';
  }

  @override
  String get sessionsLoadFailed => 'Relace se nepodařilo načíst.';

  @override
  String get sessionsOwnNote => 'Kde je tvůj účet právě přihlášený.';

  @override
  String get sessionsSignOutEverywhere => 'Odhlásit všude…';

  @override
  String get sessionsSignOutEverywhereConfirm => 'Každá relace tvého účtu skončí, i tato. Pak se znovu přihlásíš.';

  @override
  String sessionsStartedAt(String date) {
    return 'Přihlášeno $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Přihlášeno $date z $ip';
  }

  @override
  String get sessionsTitle => 'Relace';

  @override
  String get sessionsUnknownDevice => 'Neznámý prohlížeč';

  @override
  String get settingsAbout => 'O aplikaci';

  @override
  String get settingsAllowNotifications => 'Povolit oznámení';

  @override
  String get settingsAppLock => 'Zámek aplikace';

  @override
  String get settingsAppLock15m => '15 minut';

  @override
  String get settingsAppLock1m => '1 minuta';

  @override
  String get settingsAppLock30m => '30 minut';

  @override
  String get settingsAppLock5m => '5 minut';

  @override
  String get settingsAppLockAfter => 'Zamknout po';

  @override
  String get settingsAppLockHint =>
      'Zamkne otevření aplikace otiskem prstu, obličejem nebo zámkem obrazovky telefonu a skryje obsah v přepínači aplikací. Příchozí hovory a oznámení se zobrazují dál.';

  @override
  String get settingsAppLockImmediately => 'Okamžitě';

  @override
  String get settingsAppLockUnavailable =>
      'Nejprve nastavte otisk prstu, obličej nebo zámek obrazovky v nastavení telefonu.';

  @override
  String get settingsAppLockedReason => 'Odemknout NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX je zamčený';

  @override
  String get settingsAppUnlock => 'Odemknout';

  @override
  String get settingsAppearance => 'Vzhled';

  @override
  String get settingsCallWaiting => 'Čekající hovor';

  @override
  String get settingsCallWaitingHint => 'Povolit vyzvánění druhého hovoru během probíhajícího hovoru.';

  @override
  String get settingsCalls => 'Hovory';

  @override
  String get settingsClose => 'Zavřít nastavení';

  @override
  String get settingsDefaultRoute => 'Výchozí zvukový výstup';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Žádná registrovaná zařízení.';

  @override
  String get settingsDevicesHeading => 'Registrovaná zařízení';

  @override
  String get settingsDevicesNoPermission => 'Seznam zařízení v této telefonní ústředně mohou zobrazit jen správci.';

  @override
  String get settingsDiagnostics => 'Uložit diagnostiku';

  @override
  String get settingsDiagnosticsFailed => 'Diagnostický soubor se nepodařilo uložit.';

  @override
  String get settingsDiagnosticsHint => 'Zapíše soubor bez tokenů, telefonních čísel a jmen.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostika uložena do $path.';
  }

  @override
  String get settingsForwarding => 'Přesměrování';

  @override
  String get settingsForwardingTitle => 'Stav a přesměrování';

  @override
  String get settingsGallery => 'Galerie komponent';

  @override
  String get settingsInputLevel => 'Vstupní úroveň';

  @override
  String get settingsLanguage => 'Jazyk';

  @override
  String get settingsLicences => 'Licence';

  @override
  String get settingsLicencesNotices => 'Oznámení třetích stran';

  @override
  String get settingsLicencesPackages => 'Balíčky';

  @override
  String get settingsMoveDown => 'Posunout dolů';

  @override
  String get settingsMoveUp => 'Posunout nahoru';

  @override
  String get settingsNoiseDefault => 'Potlačení hluku ve výchozím nastavení';

  @override
  String get settingsNotifications => 'Oznámení';

  @override
  String get settingsNotifyCalls => 'Příchozí hovory';

  @override
  String get settingsNotifyCallsHint => 'Vždy zapnuto, aby vám neunikl žádný hovor.';

  @override
  String get settingsNotifyMessages => 'Zprávy';

  @override
  String get settingsNotifyMissed => 'Zmeškané hovory';

  @override
  String get settingsNotifyPermissionOff => 'Oznámení jsou v nastavení telefonu vypnutá.';

  @override
  String get settingsNotifyVoicemail => 'Hlasová schránka';

  @override
  String get settingsOpenPhoneSettings => 'Otevřít nastavení telefonu';

  @override
  String get settingsPermissionDefault => 'Zatím nedotázáno';

  @override
  String get settingsPermissionDenied => 'Blokováno';

  @override
  String get settingsPermissionGranted => 'Povoleno';

  @override
  String get settingsPhoneCallList => 'Zobrazovat hovory v seznamu hovorů telefonu';

  @override
  String get settingsPhoneSystemActive => 'Číselník volá z této ústředny';

  @override
  String get settingsPhoneSystemName => 'Název v tomto telefonu';

  @override
  String get settingsPhoneSystemRename => 'Přejmenovat';

  @override
  String get settingsPhoneSystemRenameTitle => 'Přejmenovat telefonní ústřednu';

  @override
  String get settingsPlayTone => 'Přehrát vyzvánění';

  @override
  String get settingsRemove => 'Odebrat z tohoto telefonu';

  @override
  String get settingsRemoveText => 'Aplikace se odhlásí a zapomene tuto ústřednu. Později ji můžeš přidat znovu.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Odebrat $name?';
  }

  @override
  String get settingsRingTone => 'Vyzvánění';

  @override
  String get settingsRingToneSystem => 'Výchozí v telefonu';

  @override
  String get settingsRouteBluetooth => 'Bluetooth nebo sluchátka';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Reproduktor';

  @override
  String get settingsRunSetup => 'Spustit nastavení znovu';

  @override
  String get settingsSameAsPhone => 'Stejně jako telefon';

  @override
  String get settingsSecurity => 'Zabezpečení';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: verze není dostupná';
  }

  @override
  String get settingsSessionsAndDevices => 'Relace a zařízení';

  @override
  String get settingsSessionsThisPhone => 'Tento telefon';

  @override
  String get settingsSignInAgain => 'Znovu se přihlásit';

  @override
  String get settingsSignOutPhone => 'Odhlásit se v tomto telefonu';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Na tomto telefonu nebudete dostávat hovory z $name, dokud se znovu nepřihlásíte.';
  }

  @override
  String get settingsStopTest => 'Zastavit';

  @override
  String get settingsTestMic => 'Vyzkoušet mikrofon';

  @override
  String get settingsTestSpeaker => 'Přehrát zkušební tón';

  @override
  String get settingsTextSize => 'Velikost textu';

  @override
  String get settingsTextSizeHint => 'Řídí se nastavením velikosti textu v telefonu.';

  @override
  String get settingsTitle => 'Nastavení';

  @override
  String get settingsToneBright => 'Jasné';

  @override
  String get settingsToneChord => 'Akord';

  @override
  String get settingsToneClassic => 'Klasické';

  @override
  String get settingsToneSoft => 'Jemné';

  @override
  String settingsVersion(String version) {
    return 'Verze $version';
  }

  @override
  String get settingsVibration => 'Vibrace';

  @override
  String get setupAudioText => 'Řekněte něco. Pruhem se pohne, jakmile vás mikrofon uslyší.';

  @override
  String get setupAudioTitle => 'Otestujte zvuk';

  @override
  String get setupMicAllow => 'Povolit mikrofon';

  @override
  String get setupMicAllowed => 'Mikrofon je povolený.';

  @override
  String get setupMicText => 'NeoPBX potřebuje mikrofon k volání a přijímání hovorů. Zvuk se přenáší jen během hovoru.';

  @override
  String get setupNotificationsAllowed => 'Oznámení jsou povolená.';

  @override
  String get setupNotificationsText => 'NeoPBX používá oznámení pro příchozí hovory, zprávy a hlasovou schránku.';

  @override
  String get setupPlayTestSound => 'Přehrát zkušební zvuk';

  @override
  String get setupSkip => 'Přeskočit';

  @override
  String get setupStart => 'Spustit';

  @override
  String setupStep(String current, String total) {
    return 'Krok $current z $total';
  }

  @override
  String get setupSystemText =>
      'Hovory z číselníku jdou přes tuto telefonní ústřednu. Další můžete přidat později v Nastavení.';

  @override
  String get setupSystemTitle => 'Vyberte svou telefonní ústřednu';

  @override
  String get signIn => 'Přihlásit se';

  @override
  String get signInCode => 'Kód';

  @override
  String get signInCodeText => 'Otevři ověřovací aplikaci a zadej šest číslic, které ukazuje pro tuto ústřednu.';

  @override
  String get signInCodeTitle => 'Zadej kód';

  @override
  String get signInErrorUnknown => 'Něco se pokazilo. Zkus to znovu.';

  @override
  String get signInMustEnrol =>
      'Tvoje ústředna nejdřív vyžaduje druhý faktor. Nastav ho ve webové konzoli a pak se přihlas tady.';

  @override
  String get signInOtherAddress => 'Použít jinou adresu';

  @override
  String signInProvider(String name) {
    return 'Přihlásit se přes $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Přihlášení přes $name nebylo dokončeno.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Tato ústředna zatím nemůže přihlásit aplikaci přes $name. Přihlas se heslem nebo se zeptej správce.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Přihlásit se k $name';
  }

  @override
  String get signInUseAppCode => 'Použít kód z aplikace';

  @override
  String get signInUseRecovery => 'Použít obnovovací kód';

  @override
  String get signOut => 'Odhlásit se';

  @override
  String get speaker => 'Reproduktor';

  @override
  String get statusAvailable => 'Dostupný';

  @override
  String get statusAvailableDetail => 'Hovory zvoní na všech tvých zařízeních';

  @override
  String get statusAway => 'Pryč';

  @override
  String get statusAwayDetail => 'Hovory dál zvoní, tým vidí, že jsi pryč';

  @override
  String statusChange(String status) {
    return 'Tvůj stav: $status. Změnit stav';
  }

  @override
  String get statusClear => 'Vymazat stav';

  @override
  String get statusCustomTime => 'Vybrat čas';

  @override
  String get statusDnd => 'Nerušit';

  @override
  String get statusDndDetail => 'Hovory jdou do hlasové schránky';

  @override
  String get statusDuration1h => '1 hodina';

  @override
  String get statusDuration2h => '2 hodiny';

  @override
  String get statusDuration30m => '30 minut';

  @override
  String get statusDuration4h => '4 hodiny';

  @override
  String get statusDuration8h => '8 hodin';

  @override
  String get statusNoRingDetail => 'Hovory nevyzvánějí na vašich zařízeních';

  @override
  String get statusRevertTo => 'Poté přepnout zpět na';

  @override
  String get statusSave => 'Uložit';

  @override
  String get statusTitle => 'Tvůj stav';

  @override
  String statusUntilShort(String time) {
    return 'do $time';
  }

  @override
  String get systemsAdd => 'Přidat telefonní ústřednu';

  @override
  String systemsDetail(String name, String number) {
    return '$name, linka $number';
  }

  @override
  String get systemsHeading => 'Telefonní ústředny';

  @override
  String get systemsSignedOut => 'Odhlášeno';

  @override
  String get systemsTitle => 'Telefonní ústředna';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Nedávné';

  @override
  String get tabsTeam => 'Tým';

  @override
  String get tabsVoicemail => 'Hlasová schránka';

  @override
  String get teamEmptyText => 'Tví kolegové a jejich stav se zobrazí tady.';

  @override
  String get teamEmptyTitle => 'Žádní kolegové k zobrazení';

  @override
  String get themeDark => 'Tmavý';

  @override
  String get themeLight => 'Světlý';

  @override
  String get username => 'Uživatelské jméno';

  @override
  String get voicemailEmptyText => 'Zprávy pro tebe a schránky, které smíš poslouchat, se zobrazí tady.';

  @override
  String get voicemailEmptyTitle => 'Žádné zprávy';
}
