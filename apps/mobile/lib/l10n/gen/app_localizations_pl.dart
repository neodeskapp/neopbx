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
  String get callControls => 'Przyciski rozmowy';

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
  String get callWeakDelay => 'Słabe połączenie: twój głos dociera z opóźnieniem';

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
  String get commonCopied => 'Skopiowano do schowka';

  @override
  String get commonDone => 'Gotowe';

  @override
  String get commonNobodyMatches => 'Nikt nie pasuje.';

  @override
  String get commonRefresh => 'Odśwież';

  @override
  String get commonRetry => 'Spróbuj ponownie';

  @override
  String get commonToday => 'Dziś';

  @override
  String get commonYesterday => 'Wczoraj';

  @override
  String get contactKindFax => 'Faks';

  @override
  String get contactKindHome => 'Dom';

  @override
  String get contactKindMobile => 'Komórka';

  @override
  String get contactKindOther => 'Inny';

  @override
  String get contactKindWork => 'Praca';

  @override
  String get decline => 'Odrzuć';

  @override
  String get deleteLabel => 'Usuń';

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
  String get dialPad => 'Klawiatura numeryczna';

  @override
  String get dialPlaceholder => 'Wpisz nazwę lub numer';

  @override
  String get dialPlus => 'Dodaj znak plus';

  @override
  String get dialStar => 'Gwiazdka';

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
  String get queuesActionFailed => 'To się nie udało. Spróbuj ponownie.';

  @override
  String get queuesEndBreak => 'Zakończ przerwę';

  @override
  String get queuesLogInAll => 'Zaloguj wszędzie';

  @override
  String get queuesLogOutAll => 'Wyloguj wszędzie';

  @override
  String get queuesLoggedIn => 'Zalogowany';

  @override
  String queuesLoggedInTo(String name) {
    return 'Zalogowany w $name';
  }

  @override
  String get queuesMineFailed => 'Nie udało się wczytać twoich kolejek.';

  @override
  String get queuesOnBreakSince => 'Przerwa od';

  @override
  String get queuesStateAvailable => 'Wolny';

  @override
  String get queuesStateBusy => 'W rozmowie';

  @override
  String get queuesStateLoggedOut => 'Wylogowany';

  @override
  String get queuesStateOnBreak => 'Na przerwie';

  @override
  String get queuesStateRinging => 'Dzwoni';

  @override
  String get queuesStateWrapUp => 'Obsługa po rozmowie';

  @override
  String get queuesTakeBreak => 'Zrób przerwę';

  @override
  String get queuesTitle => 'Moje kolejki';

  @override
  String get readOnlyPage => 'Możesz wyświetlić tę stronę, ale nie możesz jej zmienić.';

  @override
  String get recentAddContact => 'Dodaj do kontaktów';

  @override
  String get recentAll => 'Wszystkie';

  @override
  String get recentCallBack => 'Oddzwoń';

  @override
  String get recentContactsDenied => 'Zezwól na dostęp do kontaktów w ustawieniach telefonu, aby zapisać ten numer.';

  @override
  String get recentCopyNumber => 'Kopiuj numer';

  @override
  String get recentDetailFailed => 'Nie udało się wczytać szczegółów połączenia.';

  @override
  String get recentEarpiece => 'Słuchawka';

  @override
  String get recentElsewhere => 'Odebrane przez kogoś innego';

  @override
  String get recentEmptyIncoming => 'Brak połączeń przychodzących.';

  @override
  String get recentEmptyMissed => 'Brak nieodebranych połączeń.';

  @override
  String get recentEmptyOutgoing => 'Brak połączeń wychodzących.';

  @override
  String get recentEmptyText => 'Tu pojawiają się połączenia wykonane i odebrane na dowolnym z twoich urządzeń.';

  @override
  String get recentEmptyTitle => 'Jeszcze brak połączeń';

  @override
  String get recentFactCall => 'Połączenie';

  @override
  String get recentFactDevice => 'Urządzenie';

  @override
  String get recentFactLength => 'Długość';

  @override
  String get recentFactLine => 'Linia';

  @override
  String get recentFactQuality => 'Jakość';

  @override
  String get recentFactQueue => 'Kolejka';

  @override
  String get recentFactWhen => 'Kiedy';

  @override
  String get recentHiddenNumber => 'Numer ukryty';

  @override
  String get recentIncoming => 'Przychodzące';

  @override
  String recentKindIncoming(String number) {
    return 'Przychodzące, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Przychodzące na $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Nieodebrane, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Wychodzące, $number';
  }

  @override
  String get recentLoadFailed => 'Nie udało się wczytać połączeń.';

  @override
  String get recentLoadMore => 'Załaduj więcej';

  @override
  String get recentMissed => 'Nieodebrane';

  @override
  String get recentNoExtension => 'Twoje konto nie ma jeszcze numeru wewnętrznego.';

  @override
  String get recentOpenDialPad => 'Otwórz klawiaturę';

  @override
  String get recentOutgoing => 'Wychodzące';

  @override
  String get recentPause => 'Wstrzymaj';

  @override
  String get recentPlay => 'Odtwórz';

  @override
  String get recentPlayerFailed => 'Nie udało się odtworzyć dźwięku.';

  @override
  String get recentPosition => 'Pozycja';

  @override
  String get recentRecordingForbidden => 'Nie możesz odsłuchiwać nagrań na tym serwerze.';

  @override
  String get recentRecordingProcessing => 'Nagranie jest przygotowywane.';

  @override
  String get recentRecordingTitle => 'Nagranie';

  @override
  String get recentSavedContact => 'Zapisano w kontaktach';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Rozmówca $channel';
  }

  @override
  String get recentSummaryTitle => 'Podsumowanie';

  @override
  String get recentTranscribe => 'Transkrybuj';

  @override
  String get recentTranscriptLoadFailed => 'Nie udało się wczytać transkrypcji.';

  @override
  String get recentTranscriptNone => 'Brak transkrypcji.';

  @override
  String get recentTranscriptPending => 'Transkrypcja jest tworzona.';

  @override
  String get recentTranscriptSilent => 'Nikt w nim nie mówił.';

  @override
  String get recentTranscriptTitle => 'Transkrypcja';

  @override
  String get record => 'Nagrywaj';

  @override
  String get recoveryCode => 'Kod odzyskiwania';

  @override
  String get refresh => 'Odśwież';

  @override
  String get retry => 'Ponów';

  @override
  String get save => 'Zapisz';

  @override
  String get settingsAbout => 'Informacje';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsClose => 'Zamknij ustawienia';

  @override
  String get settingsGallery => 'Galeria komponentów';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsLicences => 'Licencje';

  @override
  String get settingsRemove => 'Usuń z tego telefonu';

  @override
  String get settingsRemoveText => 'Aplikacja wyloguje się i zapomni tę centralę. Możesz ją później dodać ponownie.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get settingsSameAsPhone => 'Jak w telefonie';

  @override
  String get settingsSignInAgain => 'Zaloguj się ponownie';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String settingsVersion(String version) {
    return 'Wersja $version';
  }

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
  String get speechMakeTranscript => 'Transkrybuj';

  @override
  String get speechMakeTranscriptAgain => 'Transkrybuj ponownie';

  @override
  String get speechSummaryPending => 'Podsumowanie jest pisane.';

  @override
  String get speechSummaryTitle => 'Podsumowanie';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Brak transkrypcji: $reason';
  }

  @override
  String get speechTranscriptPending => 'Transkrypcja jest tworzona.';

  @override
  String get speechTranscriptSilent => 'Nikt w nim nie mówił.';

  @override
  String get speechTranscriptTitle => 'Transkrypcja';

  @override
  String get statusActive => 'Aktywne';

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
  String get statusDnd => 'Nie przeszkadzać';

  @override
  String get statusDndDetail => 'Połączenia trafiają na pocztę głosową';

  @override
  String get statusTitle => 'Twój status';

  @override
  String get stop => 'Zatrzymaj';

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
  String tabsRecentCount(String count) {
    return 'Ostatnie ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Ostatnie, $count nieodebranych';
  }

  @override
  String get tabsTeam => 'Zespół';

  @override
  String get tabsVoicemail => 'Poczta głosowa';

  @override
  String get teamAllDepartments => 'Wszystkie działy';

  @override
  String get teamChatAction => 'Czat';

  @override
  String get teamDepartment => 'Dział';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, numer wewnętrzny $number';
  }

  @override
  String get teamEmptyText => 'Tu pojawiają się twoi współpracownicy i ich status.';

  @override
  String get teamEmptyTitle => 'Brak współpracowników do pokazania';

  @override
  String get teamEveryone => 'Wszyscy';

  @override
  String teamExtensionLine(String number) {
    return 'Numer wewnętrzny $number';
  }

  @override
  String get teamFavourite => 'Ulubiony';

  @override
  String get teamFavouriteFailed => 'Nie udało się zapisać ulubionego. Spróbuj ponownie.';

  @override
  String get teamFavourites => 'Ulubione';

  @override
  String get teamFavouritesOnly => 'Pokaż tylko ulubionych';

  @override
  String get teamLoadFailed => 'Nie udało się wczytać współpracowników.';

  @override
  String get teamNobodyMatches => 'Nikt w zespole nie pasuje.';

  @override
  String get teamNumbers => 'Numery';

  @override
  String get teamPresenceOffline => 'Offline';

  @override
  String get teamPresenceOnCall => 'W rozmowie';

  @override
  String get teamPresenceOnHold => 'Zawieszony';

  @override
  String get teamPresenceRinging => 'Dzwoni';

  @override
  String get teamQueueBreak => 'Na przerwie';

  @override
  String teamQueueNoneWaiting(String state) {
    return '$state, nikt nie czeka';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count oczekuje';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active z $total aktywnych';
  }

  @override
  String get teamSearch => 'Szukaj w zespole';

  @override
  String get teamStatusCustom1 => 'Obiad';

  @override
  String get teamStatusCustom2 => 'Podróż służbowa';

  @override
  String get teamStatusNote => 'Status';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeLight => 'Jasny';

  @override
  String get today => 'Dziś';

  @override
  String get undo => 'Cofnij';

  @override
  String get username => 'Nazwa użytkownika';

  @override
  String get voicemailAccessDenied => 'Nie masz uprawnień do przeglądania ani zmiany tej skrzynki.';

  @override
  String get voicemailActionFailed => 'Nie udało się. Spróbuj ponownie.';

  @override
  String get voicemailActiveGreeting => 'Aktywne powitanie';

  @override
  String get voicemailAudioFailed => 'Nie udało się odtworzyć nagrania. Spróbuj ponownie.';

  @override
  String get voicemailAudioOutput => 'Wyjście dźwięku';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Wyjście dźwięku: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Wyłączona: dzwoniący nie mogą zostawiać wiadomości';

  @override
  String get voicemailBoxPicker => 'Skrzynka';

  @override
  String get voicemailCallBack => 'Oddzwoń';

  @override
  String get voicemailChatUnavailable => 'Nie udało się otworzyć czatu z tą osobą.';

  @override
  String get voicemailColCaller => 'Dzwoniący';

  @override
  String get voicemailColLength => 'Długość';

  @override
  String get voicemailColReceived => 'Odebrano';

  @override
  String get voicemailDelete => 'Usuń wiadomość';

  @override
  String get voicemailDeletedDone => 'Wiadomość została usunięta.';

  @override
  String get voicemailDeliveryAttach => 'E-mail z nagraniem';

  @override
  String get voicemailDeliveryAttachDelete => 'E-mail z nagraniem, potem usunięcie';

  @override
  String get voicemailDeliveryNone => 'Bez e-maila';

  @override
  String get voicemailDeliveryNotify => 'E-mail z linkiem';

  @override
  String get voicemailEarpiece => 'Słuchawka';

  @override
  String get voicemailEmptyFiltered => 'Żadna wiadomość nie pasuje do filtra.';

  @override
  String get voicemailEmptyText => 'Tu pojawiają się wiadomości dla ciebie i skrzynek, których możesz słuchać.';

  @override
  String get voicemailEmptyTitle => 'Brak wiadomości';

  @override
  String get voicemailFilterAll => 'Wszystkie';

  @override
  String get voicemailFilterHeard => 'Odsłuchane';

  @override
  String get voicemailFilterNew => 'Nowe';

  @override
  String get voicemailForward => 'Przekaż';

  @override
  String get voicemailForwardHint => 'Skrzynka dostaje kopię; ta zachowuje wiadomość.';

  @override
  String get voicemailForwardPick => 'Wybierz skrzynkę';

  @override
  String get voicemailForwardTitle => 'Przekaż wiadomość';

  @override
  String voicemailForwardedDone(String box) {
    return 'Kopia trafiła do $box.';
  }

  @override
  String get voicemailGreetingBusy => 'W trakcie rozmowy';

  @override
  String get voicemailGreetingBusyHint => 'Odtwarzane, gdy prowadzisz inną rozmowę.';

  @override
  String get voicemailGreetingByPhone => 'Nagrane przez telefon';

  @override
  String get voicemailGreetingDefault => 'Komunikat domyślny';

  @override
  String get voicemailGreetingDelete => 'Usuń powitanie';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Usunąć powitanie $greeting? Znowu będzie odtwarzany komunikat domyślny.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Usunąć to powitanie?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Powitanie $greeting zostało usunięte.';
  }

  @override
  String get voicemailGreetingName => 'Twoje imię';

  @override
  String get voicemailGreetingNameHint => 'Wypowiadane w komunikacie domyślnym zamiast numeru.';

  @override
  String get voicemailGreetingTemporary => 'Tymczasowe';

  @override
  String get voicemailGreetingTemporaryHint =>
      'Odtwarzane zamiast pozostałych, dopóki jest włączone, na przykład w czasie urlopu.';

  @override
  String get voicemailGreetingUnavailable => 'Niedostępny';

  @override
  String get voicemailGreetingUnavailableHint => 'Odtwarzane, gdy nikt nie odbiera lub żaden telefon nie jest online.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Powitanie $greeting zostało zapisane.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Przesłane';

  @override
  String get voicemailGreetingsFailed => 'Nie udało się wczytać powitań.';

  @override
  String get voicemailGreetingsIntro =>
      'Dzwoniący słyszą powitanie przed sygnałem. Bez własnego odtwarzany jest komunikat domyślny.';

  @override
  String get voicemailGroupAdmin => 'Skrzynka';

  @override
  String get voicemailGroupMenu => 'Menu dostępowe';

  @override
  String get voicemailGroupMenuDesc =>
      'Wybierz *97 na telefonie albo zadzwoń z zewnątrz i podaj skrzynkę oraz jej PIN.';

  @override
  String get voicemailGroupTemporary => 'Powitanie tymczasowe';

  @override
  String get voicemailHeadphones => 'Słuchawki';

  @override
  String get voicemailLanguageDe => 'Niemiecki';

  @override
  String get voicemailLanguageDefault => 'Jak dział';

  @override
  String get voicemailLanguageEn => 'Angielski';

  @override
  String get voicemailListFailed => 'Nie udało się wczytać wiadomości.';

  @override
  String get voicemailListen => 'Odsłuchaj';

  @override
  String get voicemailLoadFailed => 'Nie udało się wczytać twoich skrzynek.';

  @override
  String get voicemailLoadMore => 'Pokaż więcej';

  @override
  String get voicemailLockedUntil => 'Zablokowana po błędnych PIN-ach do';

  @override
  String get voicemailMailAddressInvalid => 'Wpisz prawidłowy adres e-mail lub zostaw pole puste.';

  @override
  String get voicemailMarkHeard => 'Oznacz jako odsłuchaną';

  @override
  String get voicemailMarkNew => 'Oznacz jako nową';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX potrzebuje mikrofonu, aby nagrać powitanie. Włącz mikrofon dla NeoPBX w ustawieniach telefonu i spróbuj ponownie.';

  @override
  String voicemailNewCount(String count) {
    return '$count nowe';
  }

  @override
  String get voicemailNoBox => 'Twoje konto nie ma numeru wewnętrznego, więc nie ma skrzynki.';

  @override
  String get voicemailNoForwardTargets => 'Brak innej skrzynki dostępnej do przekazania.';

  @override
  String get voicemailPause => 'Wstrzymaj';

  @override
  String get voicemailPinAgain => 'Ten sam PIN jeszcze raz';

  @override
  String get voicemailPinChange => 'Zmień PIN…';

  @override
  String get voicemailPinChoose => 'Wybierz PIN…';

  @override
  String get voicemailPinInvalid => 'Wpisz od 4 do 12 cyfr.';

  @override
  String get voicemailPinMismatch => 'Oba PIN-y nie są takie same.';

  @override
  String get voicemailPinNew => 'Nowy PIN';

  @override
  String get voicemailPinRules =>
      'Tylko cyfry, co najmniej cztery. Powtórzone cyfry, ciągi typu 1234 i numer wewnętrzny są odrzucane.';

  @override
  String get voicemailPinSave => 'Zapisz PIN';

  @override
  String get voicemailPinSaved => 'PIN został zapisany.';

  @override
  String get voicemailPinSetHelp => 'Skrzynka ma PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Bez PIN-u skrzynka otwiera się tylko z jej własnych telefonów.';

  @override
  String get voicemailPlay => 'Odtwórz';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Prędkość odtwarzania: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Nagraj ponownie';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Nagraj $greeting';
  }

  @override
  String get voicemailRecording => 'Nagrywanie';

  @override
  String get voicemailScrubPosition => 'Pozycja w wiadomości';

  @override
  String get voicemailSelectMessage => 'Wybierz wiadomość, aby odsłuchać i przeczytać transkrypcję.';

  @override
  String get voicemailSetDelivery => 'E-mail o nowych wiadomościach';

  @override
  String get voicemailSetDeliveryHelp => 'Trafia na adres poniżej, a w przeciwnym razie na adres konta.';

  @override
  String get voicemailSetEnabled => 'Dzwoniący mogą zostawiać wiadomości';

  @override
  String get voicemailSetEnabledHelp =>
      'Wyłączone: nikt nie dociera do skrzynki, a lampka wiadomości pozostaje zgaszona.';

  @override
  String get voicemailSetLanguage => 'Język komunikatów';

  @override
  String get voicemailSetLanguageHelp => 'Co słyszą dzwoniący i menu dostępowe.';

  @override
  String get voicemailSetLocked => 'Blokada';

  @override
  String get voicemailSetMailAddress => 'Adres e-mail';

  @override
  String get voicemailSetMailAddressHelp => 'Puste: adres twojego konta.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Mów, kto dzwonił, przed wiadomością';

  @override
  String get voicemailSetPlayReceivedAt => 'Mów, kiedy przyszła wiadomość';

  @override
  String get voicemailSetSkipPin => 'Bez PIN-u z moich telefonów';

  @override
  String get voicemailSetSkipPinHelp => '*97 na jednym z twoich urządzeń od razu otwiera skrzynkę.';

  @override
  String get voicemailSetTakeUnanswered => 'Przyjmuj nieodebrane połączenia';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Gdy żadna reguła przekierowania nie przejmie połączenia nieodebranego, zajętego lub bez telefonu, trafia ono tutaj.';

  @override
  String get voicemailSetTemporary => 'Odtwarzaj powitanie tymczasowe';

  @override
  String get voicemailSetTemporaryHelp => 'Dzwoniący słyszą je zamiast pozostałych powitań.';

  @override
  String get voicemailSetTemporaryMissing => 'Najpierw nagraj lub prześlij powitanie tymczasowe.';

  @override
  String get voicemailSettingsSaved => 'Zapisano ustawienia skrzynki.';

  @override
  String get voicemailStateHeard => 'Odsłuchana';

  @override
  String get voicemailStateNew => 'Nowa';

  @override
  String get voicemailTabGreetings => 'Powitania';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Poczta głosowa, $count nowe';
  }

  @override
  String get voicemailTabSettings => 'Ustawienia';

  @override
  String get voicemailUnknownCaller => 'Nieznany dzwoniący';

  @override
  String get voicemailUnlock => 'Zakończ blokadę';

  @override
  String get voicemailUnlocked => 'Blokada została zakończona.';

  @override
  String get yesterday => 'Wczoraj';
}
