// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get addAddress => 'Adres';

  @override
  String get addChecking => 'Sprawdzanie adresu';

  @override
  String get addErrorCertificate => 'Certyfikat tego adresu jest nieważny, więc aplikacja się nie łączy.';

  @override
  String get addErrorEmpty => 'Najpierw wpisz adres.';

  @override
  String get addErrorHttp => 'Aplikacja łączy się tylko przez https.';

  @override
  String get addErrorInvalid => 'To nie jest adres. Wpisz go tak: pbx.example.com.';

  @override
  String get addErrorNetwork => 'Adres jest nieosiągalny. Sprawdź go i połączenie.';

  @override
  String get addErrorNotNeopbx => 'Pod tym adresem nie odpowiada żaden NeoPBX.';

  @override
  String get addText => 'Wpisz adres swojej centrali telefonicznej. Administrator może ci go podać.';

  @override
  String get answer => 'Odbierz';

  @override
  String get askFirst => 'Najpierw zapytaj';

  @override
  String get audio => 'Dźwięk';

  @override
  String get backToCall => 'Wróć do połączenia';

  @override
  String get barSettings => 'Ustawienia';

  @override
  String barSystem(String name) {
    return 'Centrala telefoniczna: $name. Zmień';
  }

  @override
  String get call => 'Zadzwoń';

  @override
  String get callAddNow => 'Dodaj do połączenia';

  @override
  String get callAddPerson => 'Dodaj osobę';

  @override
  String get callAddTitle => 'Dodaj osobę do połączenia';

  @override
  String callCalledYou(String number) {
    return 'Dzwonił(a) do ciebie z $number';
  }

  @override
  String get callControls => 'Sterowanie połączeniem';

  @override
  String get callFindColleague => 'Znajdź współpracownika';

  @override
  String get callGood => 'Dobre połączenie';

  @override
  String get callHangUp => 'Rozłącz';

  @override
  String callHeldRow(String name) {
    return '$name, wstrzymane. Przełącz na to połączenie';
  }

  @override
  String get callHereNow => 'To połączenie jest teraz tutaj';

  @override
  String get callHoldAnswer => 'Wstrzymaj i odbierz';

  @override
  String callIncomingFrom(String name) {
    return 'Połączenie przychodzące od $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Przychodzące na $line';
  }

  @override
  String get callJoin => 'Połącz';

  @override
  String get callMicOpen => 'Otwórz ustawienia telefonu';

  @override
  String get callMicText =>
      'NeoPBX potrzebuje mikrofonu, aby wykonywać i odbierać połączenia. Włącz Mikrofon dla NeoPBX w ustawieniach telefonu i wróć.';

  @override
  String get callMicTitle => 'Zezwól na mikrofon';

  @override
  String get callMove => 'Przenieś to połączenie';

  @override
  String get callMoveBack => 'Przenieś z powrotem na ten telefon';

  @override
  String get callMoveCall => 'Przenieś połączenie';

  @override
  String get callNoise => 'Tłumienie szumów';

  @override
  String callNowOn(String device) {
    return 'Teraz na $device';
  }

  @override
  String callOnHold(String time) {
    return 'Wstrzymane $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'Na $line z $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Ponowne łączenie, $seconds s';
  }

  @override
  String get callReply => 'Odpowiedz wiadomością';

  @override
  String get callReplyBusy => 'Rozmawiam teraz z kimś innym. Zostaw wiadomość.';

  @override
  String get callReplyChat => 'Możesz wysłać mi wiadomość na czacie?';

  @override
  String get callReplyLater => 'Oddzwonię za kilka minut.';

  @override
  String get callReplyOwn => 'Albo napisz własną';

  @override
  String get callReplySend => 'Wyślij i odrzuć';

  @override
  String callReplyTitle(String name) {
    return 'Odpowiedz $name';
  }

  @override
  String get callResume => 'Wznów';

  @override
  String get callSecondCall => 'Drugie połączenie';

  @override
  String get callSendNow => 'Przekaż teraz';

  @override
  String get callSendVoicemail => 'Wyślij na pocztę głosową';

  @override
  String get callSwap => 'Przełącz';

  @override
  String get callTonesSent => 'Wysłane tony';

  @override
  String get callTransfer => 'Przekaż';

  @override
  String callTransferTitle(String name) {
    return 'Przekaż $name';
  }

  @override
  String get callVideo => 'Wideo';

  @override
  String get callWeak => 'Słabe połączenie';

  @override
  String get callWeakNote => 'Słabe połączenie: twoja sieć gubi dźwięk';

  @override
  String callWith(String name) {
    return 'Połączenie z $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Dzwoniono do $number';
  }

  @override
  String get cancel => 'Anuluj';

  @override
  String get chatEmptyText => 'Tu pojawiają się czaty ze współpracownikami i wiadomości z zewnątrz.';

  @override
  String get chatEmptyTitle => 'Jeszcze brak rozmów';

  @override
  String get close => 'Zamknij';

  @override
  String get commonBack => 'Wstecz';

  @override
  String get commonContinue => 'Dalej';

  @override
  String get commonDone => 'Gotowe';

  @override
  String get commonLoading => 'Ładowanie...';

  @override
  String get commonNobodyMatches => 'Nikt nie pasuje.';

  @override
  String get commonNone => 'Brak';

  @override
  String get commonOff => 'Wyłączone';

  @override
  String get commonOn => 'Włączone';

  @override
  String get commonReadOnlyPage => 'Możesz wyświetlić tę stronę, ale nie możesz jej zmienić.';

  @override
  String get commonRefresh => 'Odśwież';

  @override
  String get commonRetry => 'Ponów';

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
  String get decline => 'Odrzuć';

  @override
  String dialCallAgain(String name, String number) {
    return 'Zadzwoń ponownie do $name, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Zadzwoń do $name';
  }

  @override
  String get dialErase => 'Usuń ostatni znak';

  @override
  String dialExtension(String number) {
    return 'Numer wewnętrzny $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Zadzwoń, wstawia $name';
  }

  @override
  String get dialHash => 'Krzyżyk';

  @override
  String get dialNothingTyped => 'Nic nie wpisano';

  @override
  String get dialPad => 'Klawiatura wybierania';

  @override
  String get dialPlaceholder => 'Wpisz nazwę lub numer';

  @override
  String get dialPlus => 'Dodaj znak plus';

  @override
  String get dialStar => 'Gwiazdka';

  @override
  String get errorNetwork => 'Nie można połączyć się z serwerem. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get errorNoPermission => 'Nie masz uprawnień do tej czynności. Poproś administratora.';

  @override
  String get errorTryAgain => 'Spróbuj ponownie';

  @override
  String forwardingAllCallers(String when) {
    return '$when: wszyscy dzwoniący';
  }

  @override
  String get forwardingAllCallersShort => 'Wszyscy dzwoniący';

  @override
  String get forwardingBoxUnknown => 'Skrzynka, której nie widzisz';

  @override
  String get forwardingBusyNow => 'Zajęty';

  @override
  String get forwardingCallerPattern => 'Dzwoniący';

  @override
  String get forwardingCallerPatternHint =>
      'Numer, numer wewnętrzny, anonymous lub cyfry z * na początku albo na końcu. Puste dla wszystkich dzwoniących.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Dzwoniący: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Wybierz skrzynkę';

  @override
  String get forwardingChooseExtension => 'Wybierz numer wewnętrzny';

  @override
  String get forwardingColDays => 'Dni';

  @override
  String get forwardingDaysEvery => 'Codziennie';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, od $from do $to';
  }

  @override
  String get forwardingDaysWeekdays => 'Od poniedziałku do piątku';

  @override
  String get forwardingDaysWeekend => 'Weekend';

  @override
  String get forwardingDid => 'Wybrany numer';

  @override
  String get forwardingDidHint => 'Tylko połączenia na ten numer. Puste dla wszystkich połączeń.';

  @override
  String forwardingDidLine(String number) {
    return 'Na $number';
  }

  @override
  String get forwardingDndNote =>
      'Nie przeszkadzać nie uruchamia dzwonienia żadnego urządzenia. Połączenia trafiają tam, gdzie mówią reguły poniżej, albo się kończą.';

  @override
  String get forwardingDuration => 'Na jak długo';

  @override
  String get forwardingDurationHint => 'Po tym czasie status wraca do poprzedniego.';

  @override
  String get forwardingDurationNone => 'Dopóki go nie zmienię';

  @override
  String get forwardingExceptionAdd => 'Dodaj wyjątek';

  @override
  String get forwardingExceptionAddTitle => 'Dodaj wyjątek';

  @override
  String get forwardingExceptionDelete => 'Usuń';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Usunąć wyjątek $name? Jego połączenia znowu będą podlegać regułom statusu.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Usuń wyjątek';

  @override
  String get forwardingExceptionDeleted => 'Wyjątek usunięty.';

  @override
  String get forwardingExceptionDestination => 'Dokąd trafiają połączenia';

  @override
  String get forwardingExceptionEdit => 'Edytuj';

  @override
  String get forwardingExceptionEditTitle => 'Edytuj wyjątek';

  @override
  String get forwardingExceptionName => 'Nazwa';

  @override
  String get forwardingExceptionNameHint => 'Aby go łatwo znaleźć, na przykład Biuro w Hamburgu.';

  @override
  String get forwardingExceptionSave => 'Zapisz wyjątek';

  @override
  String get forwardingExceptionSaved => 'Wyjątek zapisany.';

  @override
  String get forwardingExceptionUnnamed => 'Bez nazwy';

  @override
  String get forwardingExceptionsEmpty => 'Brak wyjątków. Każde połączenie podlega regułom statusu.';

  @override
  String get forwardingExceptionsNote =>
      'Wyjątki mają pierwszeństwo przed regułami statusu, w tej kolejności. Pierwszy pasujący do dzwoniącego, numeru i godziny przejmuje połączenie.';

  @override
  String get forwardingExceptionsTitle => 'Wyjątki';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: dzwoniący z zewnątrz';
  }

  @override
  String get forwardingFrom => 'Od';

  @override
  String get forwardingHoursInvalid => 'Wpisz obie godziny albo żadnej, i dwie różne godziny.';

  @override
  String get forwardingHoursNote =>
      'Bez dni liczy się każdy dzień. Bez godzin liczy się cały dzień. Godziny są w strefie czasowej działu.';

  @override
  String get forwardingHoursTitle => 'Dni i godziny';

  @override
  String get forwardingIgnoreRingGroups => 'Pomijaj mnie w połączeniach do grup dzwonienia';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: dzwoniący z tej centrali';
  }

  @override
  String get forwardingLoadFailed => 'Nie udało się tego wczytać.';

  @override
  String get forwardingMessage => 'Wiadomość';

  @override
  String get forwardingMessageHint => 'Inni widzą ją obok Twojego statusu, na przykład Wracam o 14:00.';

  @override
  String get forwardingMobileConfirm => 'Przyjmuj połączenia na komórce klawiszem 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Komórka słyszy sygnał i przyjmuje połączenie klawiszem 1. Gdy odbierze poczta głosowa komórki, połączenie liczy się jako nieodebrane.';

  @override
  String get forwardingMobileNumber => 'Numer komórki';

  @override
  String get forwardingMobileNumberHint =>
      'Numer, pod który dzwoni Moja komórka. Połączenie wychodzi jak połączenie wykonane przez Ciebie, z Twoją blokadą połączeń.';

  @override
  String get forwardingMobileTitle => 'Moja komórka';

  @override
  String get forwardingMultipleCalls => 'Przyjmuj kolejne połączenia w trakcie rozmowy';

  @override
  String get forwardingMultipleCallsHint =>
      'Wyłączone: w trakcie rozmowy nowe połączenia trafiają do reguły zajętości.';

  @override
  String get forwardingNameCustom1 => 'Nazwa pierwszego własnego statusu';

  @override
  String get forwardingNameCustom2 => 'Nazwa drugiego własnego statusu';

  @override
  String get forwardingNamesNote => 'Twoje nazwy dwóch własnych statusów. Puste przejmuje nazwę centrali.';

  @override
  String get forwardingNamesTitle => 'Nazwy statusów';

  @override
  String get forwardingNoExtension =>
      'Twoje konto nie ma numeru wewnętrznego, więc nie ma statusu ani przekierowań. Poproś o niego administratora.';

  @override
  String get forwardingPush => 'Powiadamiaj aplikacje o połączeniach przychodzących';

  @override
  String get forwardingQueues => 'Kolejki';

  @override
  String get forwardingQueuesHint => 'Co ten status robi z Twoimi logowaniami w kolejkach.';

  @override
  String get forwardingQueuesKeep => 'Bez zmian';

  @override
  String get forwardingQueuesLogIn => 'Zaloguj mnie do moich kolejek';

  @override
  String get forwardingQueuesLogOut => 'Wyloguj mnie z moich kolejek';

  @override
  String get forwardingRingDevices => 'Dzwoń na moje urządzenia';

  @override
  String get forwardingRingDevicesHint => 'Wyłączone wysyła każde połączenie od razu do reguły braku odpowiedzi.';

  @override
  String get forwardingRingMobile => 'Dzwoń jednocześnie na moją komórkę';

  @override
  String get forwardingRingMobileHint => 'Wymaga numeru komórki poniżej.';

  @override
  String get forwardingRingSeconds => 'Czas dzwonienia w sekundach';

  @override
  String get forwardingRingSecondsHint =>
      'Jak długo dzwonią urządzenia, zanim połączenie liczy się jako nieodebrane. 0 przejmuje czas numeru wewnętrznego.';

  @override
  String get forwardingRingSecondsInvalid => 'Czas dzwonienia to 0 lub od 5 do 600 sekund.';

  @override
  String get forwardingRulesNote =>
      'Wybierz status i wskaż, dokąd trafiają jego połączenia. Dzwoniący z tej centrali i z zewnątrz mogą trafiać w różne miejsca.';

  @override
  String get forwardingRulesTitle => 'Przekierowanie według statusu';

  @override
  String get forwardingSameForAll => 'Tak samo dla wszystkich dzwoniących';

  @override
  String get forwardingSave => 'Zapisz przekierowanie';

  @override
  String get forwardingSaveFailed => 'Nie udało się zapisać przekierowania.';

  @override
  String get forwardingSaved => 'Przekierowanie zapisane.';

  @override
  String get forwardingSendTo => 'Wysyłaj połączenia do';

  @override
  String get forwardingStatusCustom1 => 'Przerwa obiadowa';

  @override
  String get forwardingStatusCustom2 => 'Podróż służbowa';

  @override
  String get forwardingTargetBusy => 'Sygnał zajętości';

  @override
  String get forwardingTargetExtension => 'Inny numer wewnętrzny';

  @override
  String get forwardingTargetExternal => 'Numer zewnętrzny';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'W regule statusu $status brakuje numeru wewnętrznego lub numeru.';
  }

  @override
  String get forwardingTargetMissing => 'Wybierz numer wewnętrzny lub wpisz numer.';

  @override
  String get forwardingTargetMyMobile => 'Moja komórka';

  @override
  String get forwardingTargetNone => 'Nigdzie, zakończ połączenie';

  @override
  String get forwardingTargetVoicemail => 'Poczta głosowa';

  @override
  String get forwardingTo => 'Do';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'Do $at, potem $status';
  }

  @override
  String get forwardingWhenBusy => 'Gdy zajęty';

  @override
  String get forwardingWhenBusyHint => 'Gdy nie przyjmujesz kolejnych połączeń lub jedno odrzucisz.';

  @override
  String get forwardingWhenNoAnswer => 'Gdy nikt nie odbiera';

  @override
  String get forwardingWhenNoAnswerHint => 'Po czasie dzwonienia albo od razu, gdy żadne urządzenie nie dzwoni.';

  @override
  String get forwardingWhenUnregistered => 'Gdy żadne urządzenie nie jest online';

  @override
  String get forwardingWhenUnregisteredHint =>
      'Gdy żaden z Twoich telefonów, aplikacji ani telefonów w przeglądarce nie jest zalogowany.';

  @override
  String get hold => 'Zawieś';

  @override
  String get keypad => 'Klawiatura';

  @override
  String get microphone => 'Mikrofon';

  @override
  String get mute => 'Wycisz';

  @override
  String get password => 'Hasło';

  @override
  String get recentEmptyText => 'Tu pojawiają się połączenia wykonane i odebrane na dowolnym z twoich urządzeń.';

  @override
  String get recentEmptyTitle => 'Jeszcze brak połączeń';

  @override
  String get recentOpenDialPad => 'Otwórz klawiaturę';

  @override
  String get record => 'Nagraj';

  @override
  String get recoveryCode => 'Kod odzyskiwania';

  @override
  String get sessionsEmpty => 'Brak sesji.';

  @override
  String get sessionsEnd => 'Zakończ';

  @override
  String get sessionsEndFailed => 'Nie udało się zakończyć sesji.';

  @override
  String sessionsLastSeen(String time) {
    return 'Ostatnia aktywność: $time';
  }

  @override
  String get sessionsLoadFailed => 'Nie udało się wczytać sesji.';

  @override
  String get sessionsOwnNote => 'Gdzie twoje konto jest teraz zalogowane.';

  @override
  String get sessionsSignOutEverywhere => 'Wyloguj wszędzie…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Każda sesja twojego konta się kończy, również ta. Potem logujesz się ponownie.';

  @override
  String sessionsStartedAt(String date) {
    return 'Zalogowano $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Zalogowano $date z $ip';
  }

  @override
  String get sessionsTitle => 'Sesje';

  @override
  String get sessionsUnknownDevice => 'Nieznana przeglądarka';

  @override
  String get settingsAbout => 'Informacje';

  @override
  String get settingsAllowNotifications => 'Zezwól na powiadomienia';

  @override
  String get settingsAppLock => 'Blokada aplikacji';

  @override
  String get settingsAppLock15m => '15 minut';

  @override
  String get settingsAppLock1m => '1 minuta';

  @override
  String get settingsAppLock30m => '30 minut';

  @override
  String get settingsAppLock5m => '5 minut';

  @override
  String get settingsAppLockAfter => 'Zablokuj po';

  @override
  String get settingsAppLockHint =>
      'Blokuje otwieranie aplikacji odciskiem palca, rozpoznawaniem twarzy lub blokadą ekranu telefonu i ukrywa zawartość w przełączniku aplikacji. Połączenia przychodzące i powiadomienia są nadal wyświetlane.';

  @override
  String get settingsAppLockImmediately => 'Natychmiast';

  @override
  String get settingsAppLockUnavailable =>
      'Najpierw skonfiguruj odcisk palca, rozpoznawanie twarzy lub blokadę ekranu w ustawieniach telefonu.';

  @override
  String get settingsAppLockedReason => 'Odblokuj NeoPBX';

  @override
  String get settingsAppLockedTitle => 'Aplikacja NeoPBX jest zablokowana';

  @override
  String get settingsAppUnlock => 'Odblokuj';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsCallWaiting => 'Połączenie oczekujące';

  @override
  String get settingsCallWaitingHint => 'Zezwalaj na dzwonienie drugiego połączenia w trakcie rozmowy.';

  @override
  String get settingsCalls => 'Połączenia';

  @override
  String get settingsClose => 'Zamknij ustawienia';

  @override
  String get settingsDefaultRoute => 'Domyślna ścieżka dźwięku';

  @override
  String get settingsDeviceOffline => 'Offline';

  @override
  String get settingsDeviceOnline => 'Online';

  @override
  String get settingsDevicesEmpty => 'Brak zarejestrowanych urządzeń.';

  @override
  String get settingsDevicesHeading => 'Zarejestrowane urządzenia';

  @override
  String get settingsDevicesNoPermission => 'Tylko administratorzy mogą wyświetlać urządzenia w tej centrali.';

  @override
  String get settingsDiagnostics => 'Zapisz diagnostykę';

  @override
  String get settingsDiagnosticsFailed => 'Nie udało się zapisać pliku diagnostycznego.';

  @override
  String get settingsDiagnosticsHint => 'Zapisuje plik bez tokenów, numerów telefonów i nazw.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Diagnostyka zapisana w $path.';
  }

  @override
  String get settingsForwarding => 'Przekierowanie';

  @override
  String get settingsForwardingTitle => 'Status i przekierowanie';

  @override
  String get settingsGallery => 'Galeria komponentów';

  @override
  String get settingsInputLevel => 'Poziom wejściowy';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLicences => 'Licencje';

  @override
  String get settingsLicencesNotices => 'Informacje o licencjach podmiotów trzecich';

  @override
  String get settingsLicencesPackages => 'Pakiety';

  @override
  String get settingsMoveDown => 'Przesuń w dół';

  @override
  String get settingsMoveUp => 'Przesuń w górę';

  @override
  String get settingsNoiseDefault => 'Domyślna redukcja szumów';

  @override
  String get settingsNotifications => 'Powiadomienia';

  @override
  String get settingsNotifyCalls => 'Połączenia przychodzące';

  @override
  String get settingsNotifyCallsHint => 'Zawsze włączone, aby nie przegapić połączenia.';

  @override
  String get settingsNotifyMessages => 'Wiadomości';

  @override
  String get settingsNotifyMissed => 'Nieodebrane połączenia';

  @override
  String get settingsNotifyPermissionOff => 'Powiadomienia są wyłączone w ustawieniach telefonu.';

  @override
  String get settingsNotifyVoicemail => 'Poczta głosowa';

  @override
  String get settingsOpenPhoneSettings => 'Otwórz ustawienia telefonu';

  @override
  String get settingsPermissionDefault => 'Jeszcze nie pytano';

  @override
  String get settingsPermissionDenied => 'Zablokowane';

  @override
  String get settingsPermissionGranted => 'Dozwolone';

  @override
  String get settingsPhoneCallList => 'Pokazuj połączenia na liście połączeń telefonu';

  @override
  String get settingsPhoneSystemActive => 'Klawiatura dzwoni stąd';

  @override
  String get settingsPhoneSystemName => 'Nazwa na tym telefonie';

  @override
  String get settingsPhoneSystemRename => 'Zmień nazwę';

  @override
  String get settingsPhoneSystemRenameTitle => 'Zmień nazwę centrali';

  @override
  String get settingsPlayTone => 'Odtwórz dzwonek';

  @override
  String get settingsRemove => 'Usuń z tego telefonu';

  @override
  String get settingsRemoveText => 'Aplikacja wyloguje się i zapomni tę centralę. Możesz ją później dodać ponownie.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get settingsRingTone => 'Dzwonek';

  @override
  String get settingsRingToneSystem => 'Domyślny telefonu';

  @override
  String get settingsRouteBluetooth => 'Bluetooth lub słuchawki';

  @override
  String get settingsRouteEarpiece => 'Telefon';

  @override
  String get settingsRouteSpeaker => 'Głośnik';

  @override
  String get settingsRunSetup => 'Uruchom konfigurację ponownie';

  @override
  String get settingsSameAsPhone => 'Jak w telefonie';

  @override
  String get settingsSecurity => 'Bezpieczeństwo';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: serwer $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: wersja niedostępna';
  }

  @override
  String get settingsSessionsAndDevices => 'Sesje i urządzenia';

  @override
  String get settingsSessionsThisPhone => 'Ten telefon';

  @override
  String get settingsSignInAgain => 'Zaloguj się ponownie';

  @override
  String get settingsSignOutPhone => 'Wyloguj z tego telefonu';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Nie będziesz odbierać połączeń z $name na tym telefonie do ponownego zalogowania.';
  }

  @override
  String get settingsStopTest => 'Zatrzymaj';

  @override
  String get settingsTestMic => 'Przetestuj mikrofon';

  @override
  String get settingsTestSpeaker => 'Odtwórz dźwięk testowy';

  @override
  String get settingsTextSize => 'Rozmiar tekstu';

  @override
  String get settingsTextSizeHint => 'Dostosowuje się do ustawienia rozmiaru tekstu telefonu.';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsToneBright => 'Jasny';

  @override
  String get settingsToneChord => 'Akord';

  @override
  String get settingsToneClassic => 'Klasyczny';

  @override
  String get settingsToneSoft => 'Łagodny';

  @override
  String settingsVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get settingsVibration => 'Wibracje';

  @override
  String get setupAudioText => 'Powiedz coś. Pasek porusza się, gdy mikrofon cię słyszy.';

  @override
  String get setupAudioTitle => 'Przetestuj dźwięk';

  @override
  String get setupMicAllow => 'Zezwól na mikrofon';

  @override
  String get setupMicAllowed => 'Mikrofon jest dozwolony.';

  @override
  String get setupMicText =>
      'NeoPBX potrzebuje mikrofonu do wykonywania i odbierania połączeń. Dźwięk jest przesyłany tylko w trakcie rozmowy.';

  @override
  String get setupNotificationsAllowed => 'Powiadomienia są dozwolone.';

  @override
  String get setupNotificationsText =>
      'NeoPBX używa powiadomień, aby informować o połączeniach przychodzących, wiadomościach i poczcie głosowej.';

  @override
  String get setupPlayTestSound => 'Odtwórz dźwięk testowy';

  @override
  String get setupSkip => 'Pomiń';

  @override
  String get setupStart => 'Rozpocznij';

  @override
  String setupStep(String current, String total) {
    return 'Krok $current z $total';
  }

  @override
  String get setupSystemText =>
      'Połączenia z klawiatury przechodzą przez tę centralę. Kolejną możesz dodać później w Ustawieniach.';

  @override
  String get setupSystemTitle => 'Wybierz swoją centralę telefoniczną';

  @override
  String get signIn => 'Zaloguj się';

  @override
  String get signInCode => 'Kod';

  @override
  String get signInCodeText =>
      'Otwórz aplikację uwierzytelniającą i wpisz sześć cyfr, które pokazuje dla tej centrali.';

  @override
  String get signInCodeTitle => 'Wpisz kod';

  @override
  String get signInErrorUnknown => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get signInMustEnrol =>
      'Twoja centrala najpierw wymaga drugiego składnika. Skonfiguruj go w konsoli internetowej, a potem zaloguj się tutaj.';

  @override
  String get signInOtherAddress => 'Użyj innego adresu';

  @override
  String signInProvider(String name) {
    return 'Zaloguj się przez $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Logowanie przez $name nie zostało dokończone.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Ta centrala nie może jeszcze zalogować aplikacji przez $name. Zaloguj się hasłem albo zapytaj administratora.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Zaloguj się do $name';
  }

  @override
  String get signInUseAppCode => 'Użyj kodu z aplikacji';

  @override
  String get signInUseRecovery => 'Użyj kodu odzyskiwania';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String get speaker => 'Głośnik';

  @override
  String get statusAvailable => 'Dostępny';

  @override
  String get statusAvailableDetail => 'Połączenia dzwonią na wszystkich twoich urządzeniach';

  @override
  String get statusAway => 'Nieobecny';

  @override
  String get statusAwayDetail => 'Połączenia nadal dzwonią, zespół widzi, że cię nie ma';

  @override
  String statusChange(String status) {
    return 'Twój status: $status. Zmień status';
  }

  @override
  String get statusClear => 'Wyczyść status';

  @override
  String get statusCustomTime => 'Wybierz godzinę';

  @override
  String get statusDnd => 'Nie przeszkadzać';

  @override
  String get statusDndDetail => 'Połączenia trafiają na pocztę głosową';

  @override
  String get statusDuration1h => '1 godzina';

  @override
  String get statusDuration2h => '2 godziny';

  @override
  String get statusDuration30m => '30 minut';

  @override
  String get statusDuration4h => '4 godziny';

  @override
  String get statusDuration8h => '8 godzin';

  @override
  String get statusNoRingDetail => 'Połączenia nie dzwonią na twoich urządzeniach';

  @override
  String get statusRevertTo => 'Potem wróć do';

  @override
  String get statusSave => 'Zapisz';

  @override
  String get statusTitle => 'Twój status';

  @override
  String statusUntilShort(String time) {
    return 'do $time';
  }

  @override
  String get systemsAdd => 'Dodaj centralę telefoniczną';

  @override
  String systemsDetail(String name, String number) {
    return '$name, numer wewnętrzny $number';
  }

  @override
  String get systemsHeading => 'Centrale telefoniczne';

  @override
  String get systemsSignedOut => 'Wylogowano';

  @override
  String get systemsTitle => 'Centrala telefoniczna';

  @override
  String get tabsChat => 'Czat';

  @override
  String get tabsRecent => 'Ostatnie';

  @override
  String get tabsTeam => 'Zespół';

  @override
  String get tabsVoicemail => 'Poczta głosowa';

  @override
  String get teamEmptyText => 'Tu pojawiają się twoi współpracownicy i ich status.';

  @override
  String get teamEmptyTitle => 'Brak współpracowników do pokazania';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeLight => 'Jasny';

  @override
  String get username => 'Nazwa użytkownika';

  @override
  String get voicemailEmptyText => 'Tu pojawiają się wiadomości dla ciebie i skrzynek, których możesz słuchać.';

  @override
  String get voicemailEmptyTitle => 'Brak wiadomości';
}
