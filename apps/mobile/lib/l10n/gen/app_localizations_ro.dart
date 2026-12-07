// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Romanian Moldavian Moldovan (`ro`).
class AppLocalizationsRo extends AppLocalizations {
  AppLocalizationsRo([String locale = 'ro']) : super(locale);

  @override
  String get addAddress => 'Adresă';

  @override
  String get addChecking => 'Se verifică adresa';

  @override
  String get addErrorCertificate => 'Certificatul acestei adrese nu este valid, așa că aplicația nu se conectează.';

  @override
  String get addErrorEmpty => 'Scrie mai întâi adresa.';

  @override
  String get addErrorHttp => 'Aplicația se conectează doar prin https.';

  @override
  String get addErrorInvalid => 'Aceasta nu este o adresă. Scrie-o ca pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adresa nu poate fi accesată. Verifică adresa și conexiunea.';

  @override
  String get addErrorNotNeopbx => 'Niciun NeoPBX nu răspunde la această adresă.';

  @override
  String get addText => 'Scrie adresa centralei tale telefonice. Administratorul ți-o poate spune.';

  @override
  String get answer => 'Răspunde';

  @override
  String get askFirst => 'Întreabă întâi';

  @override
  String get audio => 'Audio';

  @override
  String get backToCall => 'Înapoi la apel';

  @override
  String get barSettings => 'Setări';

  @override
  String barSystem(String name) {
    return 'Centrală telefonică: $name. Schimbă';
  }

  @override
  String get call => 'Sună';

  @override
  String get callAddNow => 'Adaugă la apel';

  @override
  String get callAddPerson => 'Adaugă o persoană';

  @override
  String get callAddTitle => 'Adaugă o persoană la apel';

  @override
  String callCalledYou(String number) {
    return 'Te-a sunat de la $number';
  }

  @override
  String get callControls => 'Comenzile apelului';

  @override
  String get callFindColleague => 'Caută un coleg';

  @override
  String get callGood => 'Conexiune bună';

  @override
  String get callHangUp => 'Închide';

  @override
  String callHeldRow(String name) {
    return '$name, în așteptare. Treci la acest apel';
  }

  @override
  String get callHereNow => 'Acest apel este acum aici';

  @override
  String get callHoldAnswer => 'Pune în așteptare și răspunde';

  @override
  String callIncomingFrom(String name) {
    return 'Apel de intrare de la $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Intrare pe $line';
  }

  @override
  String get callJoin => 'Unește';

  @override
  String get callMicOpen => 'Deschide setările telefonului';

  @override
  String get callMicText =>
      'NeoPBX are nevoie de microfon ca să facă și să primească apeluri. Activează Microfon pentru NeoPBX în setările telefonului, apoi revino.';

  @override
  String get callMicTitle => 'Permite microfonul';

  @override
  String get callMove => 'Mută acest apel';

  @override
  String get callMoveBack => 'Mută înapoi pe acest telefon';

  @override
  String get callMoveCall => 'Mută apelul';

  @override
  String get callNoise => 'Reducerea zgomotului';

  @override
  String callNowOn(String device) {
    return 'Acum pe $device';
  }

  @override
  String callOnHold(String time) {
    return 'În așteptare $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Pe $line de la $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Se reconectează, $seconds s';
  }

  @override
  String get callReply => 'Răspunde cu un mesaj';

  @override
  String get callReplyBusy => 'Sunt în alt apel. Te rog lasă un mesaj.';

  @override
  String get callReplyChat => 'Îmi poți trimite un mesaj pe chat?';

  @override
  String get callReplyLater => 'Te sun înapoi în câteva minute.';

  @override
  String get callReplyOwn => 'Sau scrie propriul mesaj';

  @override
  String get callReplySend => 'Trimite și respinge';

  @override
  String callReplyTitle(String name) {
    return 'Răspunde lui $name';
  }

  @override
  String get callResume => 'Reia';

  @override
  String get callSecondCall => 'Al doilea apel';

  @override
  String get callSendNow => 'Transferă acum';

  @override
  String get callSendVoicemail => 'Trimite la mesageria vocală';

  @override
  String get callSwap => 'Comută';

  @override
  String get callTonesSent => 'Tonuri trimise';

  @override
  String get callTransfer => 'Transferă';

  @override
  String callTransferTitle(String name) {
    return 'Transferă pe $name';
  }

  @override
  String get callVideo => 'Video';

  @override
  String get callWeak => 'Conexiune slabă';

  @override
  String get callWeakNote => 'Conexiune slabă: rețeaua ta pierde sunet';

  @override
  String callWith(String name) {
    return 'Apel cu $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Ai sunat la $number';
  }

  @override
  String get cancel => 'Anulează';

  @override
  String get chatEmptyText => 'Chaturile cu colegii și mesajele din afară apar aici.';

  @override
  String get chatEmptyTitle => 'Încă nu sunt conversații';

  @override
  String get close => 'Închide';

  @override
  String get commonBack => 'Înapoi';

  @override
  String get commonContinue => 'Continuă';

  @override
  String get commonDone => 'Gata';

  @override
  String get commonLoading => 'Se încarcă...';

  @override
  String get commonNobodyMatches => 'Nu se potrivește nimeni.';

  @override
  String get commonNone => 'Niciunul';

  @override
  String get commonOff => 'Oprit';

  @override
  String get commonOn => 'Pornit';

  @override
  String get commonReadOnlyPage => 'Puteți vedea această pagină, dar nu o puteți modifica.';

  @override
  String get commonRefresh => 'Reîmprospătează';

  @override
  String get commonRetry => 'Reîncearcă';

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
  String get decline => 'Respinge';

  @override
  String dialCallAgain(String name, String number) {
    return 'Sună din nou pe $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Sună pe $name';
  }

  @override
  String get dialErase => 'Șterge ultimul caracter';

  @override
  String dialExtension(String number) {
    return 'Interior $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Sună, completează $name';
  }

  @override
  String get dialHash => 'Diez';

  @override
  String get dialNothingTyped => 'Nimic scris';

  @override
  String get dialPad => 'Tastatură de formare';

  @override
  String get dialPlaceholder => 'Scrie un nume sau un număr';

  @override
  String get dialPlus => 'Adaugă semnul plus';

  @override
  String get dialStar => 'Stea';

  @override
  String get errorNetwork => 'Serverul nu poate fi accesat. Verifică conexiunea și încearcă din nou.';

  @override
  String get errorNoPermission => 'Nu aveți permisiunea să faceți acest lucru. Cereți-o unui administrator.';

  @override
  String get errorTryAgain => 'Încercați din nou';

  @override
  String forwardingAllCallers(String when) {
    return '$when: toți apelanții';
  }

  @override
  String get forwardingAllCallersShort => 'Toți apelanții';

  @override
  String get forwardingBoxUnknown => 'O căsuță pe care nu o poți vedea';

  @override
  String get forwardingBusyNow => 'Ocupat';

  @override
  String get forwardingCallerPattern => 'Apelanți';

  @override
  String get forwardingCallerPatternHint =>
      'Un număr, un interior, anonymous sau cifre cu * la început sau la sfârșit. Gol pentru toți apelanții.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Apelanți: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Alege o căsuță';

  @override
  String get forwardingChooseExtension => 'Alege un interior';

  @override
  String get forwardingColDays => 'Zile';

  @override
  String get forwardingDaysEvery => 'În fiecare zi';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, de la $from la $to';
  }

  @override
  String get forwardingDaysWeekdays => 'De luni până vineri';

  @override
  String get forwardingDaysWeekend => 'Weekend';

  @override
  String get forwardingDid => 'Număr apelat';

  @override
  String get forwardingDidHint => 'Doar apelurile către acest număr. Gol pentru orice apel.';

  @override
  String forwardingDidLine(String number) {
    return 'Către $number';
  }

  @override
  String get forwardingDndNote =>
      'Nu deranja nu face să sune niciun dispozitiv. Apelurile merg unde spun regulile de mai jos sau se încheie.';

  @override
  String get forwardingDuration => 'Pentru cât timp';

  @override
  String get forwardingDurationHint => 'După acest timp starea revine la cea de dinainte.';

  @override
  String get forwardingDurationNone => 'Până o schimb eu';

  @override
  String get forwardingExceptionAdd => 'Adaugă excepție';

  @override
  String get forwardingExceptionAddTitle => 'Adaugă excepție';

  @override
  String get forwardingExceptionDelete => 'Șterge';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Ștergi excepția $name? Apelurile ei urmează din nou regulile stării.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Șterge excepția';

  @override
  String get forwardingExceptionDeleted => 'Excepție ștearsă.';

  @override
  String get forwardingExceptionDestination => 'Unde merg apelurile';

  @override
  String get forwardingExceptionEdit => 'Editează';

  @override
  String get forwardingExceptionEditTitle => 'Editează excepția';

  @override
  String get forwardingExceptionName => 'Nume';

  @override
  String get forwardingExceptionNameHint => 'Ca s-o găsești din nou, de exemplu Biroul Hamburg.';

  @override
  String get forwardingExceptionSave => 'Salvează excepția';

  @override
  String get forwardingExceptionSaved => 'Excepție salvată.';

  @override
  String get forwardingExceptionUnnamed => 'Fără nume';

  @override
  String get forwardingExceptionsEmpty => 'Nicio excepție. Fiecare apel urmează regulile stării.';

  @override
  String get forwardingExceptionsNote =>
      'Excepțiile vin înaintea regulilor stării, în această ordine. Prima care se potrivește cu apelantul, numărul și ora preia apelul.';

  @override
  String get forwardingExceptionsTitle => 'Excepții';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: apelanți din exterior';
  }

  @override
  String get forwardingFrom => 'De la';

  @override
  String get forwardingHoursInvalid => 'Introdu ambele ore, sau niciuna, și două ore diferite.';

  @override
  String get forwardingHoursNote =>
      'Fără zile, contează fiecare zi. Fără ore, contează toată ziua. Orele sunt în fusul orar al departamentului.';

  @override
  String get forwardingHoursTitle => 'Zile și ore';

  @override
  String get forwardingIgnoreRingGroups => 'Lasă-mă în afara apelurilor către grupurile de sunare';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: apelanți din această centrală';
  }

  @override
  String get forwardingLoadFailed => 'Nu s-a putut încărca.';

  @override
  String get forwardingMessage => 'Mesaj';

  @override
  String get forwardingMessageHint => 'Ceilalți îl văd lângă starea ta, de exemplu Revin la ora 14.';

  @override
  String get forwardingMobileConfirm => 'Acceptă apelurile pe mobil cu 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Mobilul aude un ton și preia apelul cu 1. Dacă răspunde căsuța vocală a mobilului, apelul contează ca nepreluat.';

  @override
  String get forwardingMobileNumber => 'Număr de mobil';

  @override
  String get forwardingMobileNumberHint =>
      'Numărul pe care îl sună Mobilul meu. Apelul pleacă ca unul pe care îl faci tu, cu restricția ta de apeluri.';

  @override
  String get forwardingMobileTitle => 'Mobilul meu';

  @override
  String get forwardingMultipleCalls => 'Acceptă mai multe apeluri în timpul unui apel';

  @override
  String get forwardingMultipleCallsHint =>
      'Oprit: cât timp ești într-un apel, apelurile noi urmează regula pentru ocupat.';

  @override
  String get forwardingNameCustom1 => 'Numele primei stări proprii';

  @override
  String get forwardingNameCustom2 => 'Numele celei de-a doua stări proprii';

  @override
  String get forwardingNamesNote => 'Numele tale pentru cele două stări proprii. Gol preia numele centralei.';

  @override
  String get forwardingNamesTitle => 'Numele stărilor';

  @override
  String get forwardingNoExtension =>
      'Contul tău nu are interior, deci nici stare sau redirecționare. Cere unul unui administrator.';

  @override
  String get forwardingPush => 'Anunță aplicațiile despre apelurile primite';

  @override
  String get forwardingQueues => 'Cozi';

  @override
  String get forwardingQueuesHint => 'Ce face această stare cu autentificările tale în cozi.';

  @override
  String get forwardingQueuesKeep => 'Lasă-le cum sunt';

  @override
  String get forwardingQueuesLogIn => 'Conectează-mă la cozile mele';

  @override
  String get forwardingQueuesLogOut => 'Deconectează-mă din cozile mele';

  @override
  String get forwardingRingDevices => 'Fă să sune dispozitivele mele';

  @override
  String get forwardingRingDevicesHint => 'Oprit trimite fiecare apel imediat la regula fără răspuns.';

  @override
  String get forwardingRingMobile => 'Fă să sune și mobilul meu în același timp';

  @override
  String get forwardingRingMobileHint => 'Are nevoie de un număr de mobil mai jos.';

  @override
  String get forwardingRingSeconds => 'Timp de sunare în secunde';

  @override
  String get forwardingRingSecondsHint =>
      'Cât sună dispozitivele înainte ca un apel să conteze ca nepreluat. 0 preia timpul interiorului.';

  @override
  String get forwardingRingSecondsInvalid => 'Timpul de sunare este 0 sau între 5 și 600 de secunde.';

  @override
  String get forwardingRulesNote =>
      'Alege o stare și spune unde merg apelurile ei. Apelanții din această centrală și cei din exterior pot merge în locuri diferite.';

  @override
  String get forwardingRulesTitle => 'Redirecționare după stare';

  @override
  String get forwardingSameForAll => 'La fel pentru toți apelanții';

  @override
  String get forwardingSave => 'Salvează redirecționarea';

  @override
  String get forwardingSaveFailed => 'Redirecționarea nu a putut fi salvată.';

  @override
  String get forwardingSaved => 'Redirecționare salvată.';

  @override
  String get forwardingSendTo => 'Trimite apelurile către';

  @override
  String get forwardingStatusCustom1 => 'Prânz';

  @override
  String get forwardingStatusCustom2 => 'Deplasare';

  @override
  String get forwardingTargetBusy => 'Ton de ocupat';

  @override
  String get forwardingTargetExtension => 'Alt interior';

  @override
  String get forwardingTargetExternal => 'Număr extern';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'Unei reguli din $status îi lipsește interiorul sau numărul.';
  }

  @override
  String get forwardingTargetMissing => 'Alege un interior sau introdu un număr.';

  @override
  String get forwardingTargetMyMobile => 'Mobilul meu';

  @override
  String get forwardingTargetNone => 'Nicăieri, încheie apelul';

  @override
  String get forwardingTargetVoicemail => 'Mesagerie vocală';

  @override
  String get forwardingTo => 'Până la';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Până la $at, apoi $status';
  }

  @override
  String get forwardingWhenBusy => 'Când e ocupat';

  @override
  String get forwardingWhenBusyHint => 'Când nu mai accepți apeluri sau respingi unul.';

  @override
  String get forwardingWhenNoAnswer => 'Când nu răspunde nimeni';

  @override
  String get forwardingWhenNoAnswerHint => 'După timpul de sunare, sau imediat dacă nu sună niciun dispozitiv.';

  @override
  String get forwardingWhenUnregistered => 'Când niciun dispozitiv nu e conectat';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Când niciunul dintre telefoanele, aplicațiile sau telefoanele web ale tale nu e conectat.';

  @override
  String get hold => 'Așteptare';

  @override
  String get keypad => 'Tastatură';

  @override
  String get microphone => 'Microfon';

  @override
  String get mute => 'Fără sunet';

  @override
  String get password => 'Parolă';

  @override
  String get recentEmptyText =>
      'Apelurile pe care le faci și le primești pe oricare dintre dispozitivele tale apar aici.';

  @override
  String get recentEmptyTitle => 'Încă nu sunt apeluri';

  @override
  String get recentOpenDialPad => 'Deschide tastatura';

  @override
  String get record => 'Înregistrează';

  @override
  String get recoveryCode => 'Cod de recuperare';

  @override
  String get sessionsEmpty => 'Nu există sesiuni.';

  @override
  String get sessionsEnd => 'Încheie';

  @override
  String get sessionsEndFailed => 'Sesiunea nu a putut fi încheiată.';

  @override
  String sessionsLastSeen(String time) {
    return 'Ultima activitate: $time';
  }

  @override
  String get sessionsLoadFailed => 'Sesiunile nu au putut fi încărcate.';

  @override
  String get sessionsOwnNote => 'Unde este conectat acum contul tău.';

  @override
  String get sessionsSignOutEverywhere => 'Deconectează-te peste tot…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Fiecare sesiune a contului tău se încheie, inclusiv aceasta. Apoi te conectezi din nou.';

  @override
  String sessionsStartedAt(String date) {
    return 'Conectat $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Conectat $date de la $ip';
  }

  @override
  String get sessionsTitle => 'Sesiuni';

  @override
  String get sessionsUnknownDevice => 'Browser necunoscut';

  @override
  String get settingsAbout => 'Despre';

  @override
  String get settingsAllowNotifications => 'Permite notificările';

  @override
  String get settingsAppLock => 'Blocare aplicație';

  @override
  String get settingsAppLock15m => '15 minute';

  @override
  String get settingsAppLock1m => '1 minut';

  @override
  String get settingsAppLock30m => '30 de minute';

  @override
  String get settingsAppLock5m => '5 minute';

  @override
  String get settingsAppLockAfter => 'Blochează după';

  @override
  String get settingsAppLockHint =>
      'Blochează deschiderea aplicației cu amprentă, recunoaștere facială sau blocarea ecranului telefonului și ascunde conținutul în comutatorul de aplicații. Apelurile primite și notificările apar în continuare.';

  @override
  String get settingsAppLockImmediately => 'Imediat';

  @override
  String get settingsAppLockUnavailable =>
      'Configurează mai întâi amprenta, recunoașterea facială sau blocarea ecranului în setările telefonului.';

  @override
  String get settingsAppLockedReason => 'Deblochează NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX este blocat';

  @override
  String get settingsAppUnlock => 'Deblochează';

  @override
  String get settingsAppearance => 'Aspect';

  @override
  String get settingsCallWaiting => 'Apel în așteptare';

  @override
  String get settingsCallWaitingHint => 'Permite ca un al doilea apel să sune în timpul unui apel.';

  @override
  String get settingsCalls => 'Apeluri';

  @override
  String get settingsClose => 'Închide setările';

  @override
  String get settingsDefaultRoute => 'Rută audio implicită';

  @override
  String get settingsDeviceOffline => 'Deconectat';

  @override
  String get settingsDeviceOnline => 'Conectat';

  @override
  String get settingsDevicesEmpty => 'Niciun dispozitiv înregistrat.';

  @override
  String get settingsDevicesHeading => 'Dispozitive înregistrate';

  @override
  String get settingsDevicesNoPermission => 'Doar administratorii pot vedea dispozitivele din acest sistem telefonic.';

  @override
  String get settingsDiagnostics => 'Salvează diagnoza';

  @override
  String get settingsDiagnosticsFailed => 'Fișierul de diagnoză nu a putut fi salvat.';

  @override
  String get settingsDiagnosticsHint => 'Scrie un fișier fără tokenuri, numere de telefon sau nume.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnoza a fost salvată în $path.';
  }

  @override
  String get settingsForwarding => 'Redirecționare';

  @override
  String get settingsForwardingTitle => 'Stare și redirecționare';

  @override
  String get settingsGallery => 'Galeria de componente';

  @override
  String get settingsInputLevel => 'Nivel intrare';

  @override
  String get settingsLanguage => 'Limbă';

  @override
  String get settingsLicences => 'Licențe';

  @override
  String get settingsLicencesNotices => 'Mențiuni terți';

  @override
  String get settingsLicencesPackages => 'Pachete';

  @override
  String get settingsMoveDown => 'Mută în jos';

  @override
  String get settingsMoveUp => 'Mută în sus';

  @override
  String get settingsNoiseDefault => 'Reducere zgomot implicit';

  @override
  String get settingsNotifications => 'Notificări';

  @override
  String get settingsNotifyCalls => 'Apeluri primite';

  @override
  String get settingsNotifyCallsHint => 'Întotdeauna activat ca să nu pierzi niciun apel.';

  @override
  String get settingsNotifyMessages => 'Mesaje';

  @override
  String get settingsNotifyMissed => 'Apeluri pierdute';

  @override
  String get settingsNotifyPermissionOff => 'Notificările sunt dezactivate în setările telefonului.';

  @override
  String get settingsNotifyVoicemail => 'Mesagerie vocală';

  @override
  String get settingsOpenPhoneSettings => 'Deschide setările telefonului';

  @override
  String get settingsPermissionDefault => 'Încă nu s-a cerut';

  @override
  String get settingsPermissionDenied => 'Blocate';

  @override
  String get settingsPermissionGranted => 'Permise';

  @override
  String get settingsPhoneCallList => 'Afișează apelurile în lista de apeluri a telefonului';

  @override
  String get settingsPhoneSystemActive => 'Tastatura apelează de aici';

  @override
  String get settingsPhoneSystemName => 'Nume pe acest telefon';

  @override
  String get settingsPhoneSystemRename => 'Redenumește';

  @override
  String get settingsPhoneSystemRenameTitle => 'Redenumește sistemul telefonic';

  @override
  String get settingsPlayTone => 'Redă tonul de apel';

  @override
  String get settingsRemove => 'Elimină de pe acest telefon';

  @override
  String get settingsRemoveText =>
      'Aplicația se deconectează și uită această centrală. O poți adăuga din nou mai târziu.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Elimini $name?';
  }

  @override
  String get settingsRingTone => 'Ton de apel';

  @override
  String get settingsRingToneSystem => 'Implicit al telefonului';

  @override
  String get settingsRouteBluetooth => 'Bluetooth sau căști';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Difuzor';

  @override
  String get settingsRunSetup => 'Rulează configurarea din nou';

  @override
  String get settingsSameAsPhone => 'La fel ca telefonul';

  @override
  String get settingsSecurity => 'Securitate';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: server $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: versiune indisponibilă';
  }

  @override
  String get settingsSessionsAndDevices => 'Sesiuni și dispozitive';

  @override
  String get settingsSessionsThisPhone => 'Acest telefon';

  @override
  String get settingsSignInAgain => 'Conectează-te din nou';

  @override
  String get settingsSignOutPhone => 'Deconectează-te de pe acest telefon';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Nu vei mai primi apeluri de la $name pe acest telefon până nu te conectezi din nou.';
  }

  @override
  String get settingsStopTest => 'Oprește';

  @override
  String get settingsTestMic => 'Testează microfonul';

  @override
  String get settingsTestSpeaker => 'Redă un ton de test';

  @override
  String get settingsTextSize => 'Dimensiunea textului';

  @override
  String get settingsTextSizeHint => 'Urmează setarea dimensiunii textului din telefon.';

  @override
  String get settingsTitle => 'Setări';

  @override
  String get settingsToneBright => 'Luminos';

  @override
  String get settingsToneChord => 'Acord';

  @override
  String get settingsToneClassic => 'Clasic';

  @override
  String get settingsToneSoft => 'Blând';

  @override
  String settingsVersion(String version) {
    return 'Versiunea $version';
  }

  @override
  String get settingsVibration => 'Vibrații';

  @override
  String get setupAudioText => 'Spune ceva. Bara se mișcă atunci când microfonul te aude.';

  @override
  String get setupAudioTitle => 'Testează sunetul';

  @override
  String get setupMicAllow => 'Permite microfonul';

  @override
  String get setupMicAllowed => 'Microfonul este permis.';

  @override
  String get setupMicText =>
      'NeoPBX are nevoie de microfon pentru a efectua și primi apeluri. Sunetul este trimis doar în timpul unui apel.';

  @override
  String get setupNotificationsAllowed => 'Notificările sunt permise.';

  @override
  String get setupNotificationsText =>
      'NeoPBX folosește notificări pentru a te anunța despre apeluri primite, mesaje și mesagerie vocală.';

  @override
  String get setupPlayTestSound => 'Redă un sunet de test';

  @override
  String get setupSkip => 'Omite';

  @override
  String get setupStart => 'Începe';

  @override
  String setupStep(String current, String total) {
    return 'Pasul $current din $total';
  }

  @override
  String get setupSystemText =>
      'Apelurile de pe tastatură trec prin acest sistem telefonic. Poți adăuga altul mai târziu în Setări.';

  @override
  String get setupSystemTitle => 'Alege sistemul tău telefonic';

  @override
  String get signIn => 'Conectare';

  @override
  String get signInCode => 'Cod';

  @override
  String get signInCodeText =>
      'Deschide aplicația de autentificare și introdu cele șase cifre pe care le arată pentru această centrală.';

  @override
  String get signInCodeTitle => 'Introdu codul';

  @override
  String get signInErrorUnknown => 'Ceva nu a mers. Încearcă din nou.';

  @override
  String get signInMustEnrol =>
      'Centrala ta cere mai întâi un al doilea factor. Configurează-l în consola web, apoi conectează-te aici.';

  @override
  String get signInOtherAddress => 'Folosește altă adresă';

  @override
  String signInProvider(String name) {
    return 'Conectează-te cu $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Conectarea prin $name nu s-a încheiat.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Această centrală nu poate încă conecta aplicația prin $name. Conectează-te cu parola sau întreabă administratorul.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Conectează-te la $name';
  }

  @override
  String get signInUseAppCode => 'Folosește codul din aplicație';

  @override
  String get signInUseRecovery => 'Folosește un cod de recuperare';

  @override
  String get signOut => 'Deconectare';

  @override
  String get speaker => 'Difuzor';

  @override
  String get statusAvailable => 'Disponibil';

  @override
  String get statusAvailableDetail => 'Apelurile sună pe toate dispozitivele tale';

  @override
  String get statusAway => 'Plecat';

  @override
  String get statusAwayDetail => 'Apelurile încă sună, echipa vede că ești plecat';

  @override
  String statusChange(String status) {
    return 'Starea ta: $status. Schimbă starea';
  }

  @override
  String get statusClear => 'Șterge starea';

  @override
  String get statusCustomTime => 'Alege o oră';

  @override
  String get statusDnd => 'Nu deranja';

  @override
  String get statusDndDetail => 'Apelurile merg la mesageria vocală';

  @override
  String get statusDuration1h => '1 oră';

  @override
  String get statusDuration2h => '2 ore';

  @override
  String get statusDuration30m => '30 de minute';

  @override
  String get statusDuration4h => '4 ore';

  @override
  String get statusDuration8h => '8 ore';

  @override
  String get statusNoRingDetail => 'Apelurile nu sună pe dispozitivele tale';

  @override
  String get statusRevertTo => 'Apoi revino la';

  @override
  String get statusSave => 'Salvează';

  @override
  String get statusTitle => 'Starea ta';

  @override
  String statusUntilShort(String time) {
    return 'până la $time';
  }

  @override
  String get systemsAdd => 'Adaugă o centrală telefonică';

  @override
  String systemsDetail(String name, String number) {
    return '$name, interior $number';
  }

  @override
  String get systemsHeading => 'Centrale telefonice';

  @override
  String get systemsSignedOut => 'Deconectat';

  @override
  String get systemsTitle => 'Centrală telefonică';

  @override
  String get tabsChat => 'Chat';

  @override
  String get tabsRecent => 'Recente';

  @override
  String get tabsTeam => 'Echipă';

  @override
  String get tabsVoicemail => 'Mesagerie vocală';

  @override
  String get teamEmptyText => 'Colegii tăi și starea lor apar aici.';

  @override
  String get teamEmptyTitle => 'Niciun coleg de afișat';

  @override
  String get themeDark => 'Întunecat';

  @override
  String get themeLight => 'Luminos';

  @override
  String get username => 'Nume de utilizator';

  @override
  String get voicemailEmptyText => 'Mesajele pentru tine și căsuțele pe care le poți asculta apar aici.';

  @override
  String get voicemailEmptyTitle => 'Niciun mesaj';
}
