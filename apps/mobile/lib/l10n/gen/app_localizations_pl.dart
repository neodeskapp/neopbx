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
  String get recentQualityFair => 'Średnia';

  @override
  String get recentQualityGood => 'Dobra';

  @override
  String get recentQualityPoor => 'Słaba';

  @override
  String get recentQualityReasonJitter => 'Niestabilne połączenie';

  @override
  String get recentQualityReasonLatency => 'Wysokie opóźnienie';

  @override
  String get recentQualityReasonNoAudio => 'Utracony dźwięk';

  @override
  String get recentQualityReasonPacketLoss => 'Utrata pakietów';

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
  String get record => 'Nagraj';

  @override
  String get recoveryCode => 'Kod odzyskiwania';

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
  String get teamQueueNoneWaiting => 'Nikt nie czeka';

  @override
  String teamQueueWaiting(String count) {
    return '$count oczekuje';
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
  String get username => 'Nazwa użytkownika';

  @override
  String get voicemailEmptyText => 'Tu pojawiają się wiadomości dla ciebie i skrzynek, których możesz słuchać.';

  @override
  String get voicemailEmptyTitle => 'Brak wiadomości';
}
