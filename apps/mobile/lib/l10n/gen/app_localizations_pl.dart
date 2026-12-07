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
  String get chatActionFailed => 'To nie zadziałało. Spróbuj ponownie.';

  @override
  String get chatAddMember => 'Dodaj';

  @override
  String get chatAddPeople => 'Dodaj osoby';

  @override
  String get chatAttach => 'Dołącz pliki';

  @override
  String get chatAttachedFiles => 'Załączone pliki';

  @override
  String get chatBackToList => 'Powrót do rozmów';

  @override
  String get chatCameraUnavailable => 'Na tym urządzeniu nie ma dostępnego aparatu.';

  @override
  String get chatCancelEdit => 'Zakończ edycję';

  @override
  String get chatCancelReply => 'Anuluj odpowiedź';

  @override
  String get chatChooseFile => 'Wybierz plik';

  @override
  String get chatChooseMembers => 'Wybierz członków';

  @override
  String get chatChoosePerson => 'Wybierz osobę';

  @override
  String get chatChoosePhoto => 'Wybierz zdjęcie';

  @override
  String get chatClose => 'Oznacz jako załatwioną';

  @override
  String get chatCloseText => 'Zniknie z list otwartych rozmów. Nowa wiadomość od tej osoby rozpocznie nową rozmowę.';

  @override
  String chatCloseTitle(String title) {
    return 'Oznaczyć $title jako załatwioną?';
  }

  @override
  String get chatClosedDone => 'Rozmowa została oznaczona jako załatwiona.';

  @override
  String get chatClosedNotice => 'Ta rozmowa została załatwiona. Otwórz ją ponownie, aby odpowiedzieć.';

  @override
  String get chatContactOptedOut => 'Nie chce otrzymywać wiadomości (STOP)';

  @override
  String get chatConversationActions => 'Akcje rozmowy';

  @override
  String get chatConversations => 'Rozmowy';

  @override
  String get chatCopied => 'Skopiowano do schowka';

  @override
  String get chatCopy => 'Kopiuj';

  @override
  String get chatDayToday => 'Dzisiaj';

  @override
  String get chatDayYesterday => 'Wczoraj';

  @override
  String get chatDelete => 'Usuń';

  @override
  String get chatDeleteMessage => 'Usuń wiadomość';

  @override
  String get chatDeleteMessageText =>
      'Wszyscy w rozmowie zobaczą, że wiadomość została usunięta. Jej treść i pliki znikną.';

  @override
  String get chatDeleteMessageTitle => 'Usunąć tę wiadomość?';

  @override
  String get chatDeleteText => 'Wszystkie wiadomości i pliki tej rozmowy zostaną usunięte dla wszystkich.';

  @override
  String chatDeleteTitle(String title) {
    return 'Usunąć $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Dostarczono';

  @override
  String get chatDeliveryFailed => 'Nie dostarczono';

  @override
  String get chatDeliveryQueued => 'Czeka na wysłanie';

  @override
  String get chatDeliverySent => 'Wysłano';

  @override
  String get chatDepartment => 'Dział';

  @override
  String get chatDepartmentConversation => 'Wszyscy w dziale';

  @override
  String chatDraftPrefix(String text) {
    return 'Szkic: $text';
  }

  @override
  String get chatEdit => 'Edytuj';

  @override
  String get chatEdited => 'zmieniono';

  @override
  String get chatEditing => 'Edytowanie wiadomości';

  @override
  String get chatEmptyText => 'Tu pojawiają się czaty ze współpracownikami i wiadomości z zewnątrz.';

  @override
  String get chatEmptyTitle => 'Jeszcze brak rozmów';

  @override
  String get chatExtension => 'Numer wewnętrzny';

  @override
  String get chatFileOpenFailed => 'Nie udało się otworzyć pliku.';

  @override
  String chatFileTooLarge(String max) {
    return 'Plik jest większy niż $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Ten typ pliku nie jest dozwolony.';

  @override
  String chatFilesCount(String count) {
    return 'Pliki: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Maksymalnie $max plików na wiadomość.';
  }

  @override
  String get chatForbidden => 'Nie masz do tego uprawnień.';

  @override
  String get chatGroupTitle => 'Nazwa grupy';

  @override
  String get chatLeave => 'Opuść';

  @override
  String get chatLeaveText => 'Nie będziesz już widzieć tej grupy ani jej wiadomości.';

  @override
  String chatLeaveTitle(String title) {
    return 'Opuścić $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Nie udało się otworzyć linku.';

  @override
  String get chatLoadFailed => 'Nie udało się wczytać czatu.';

  @override
  String get chatLoadOlder => 'Wczytaj starsze wiadomości';

  @override
  String get chatLoadingConversations => 'Wczytywanie rozmów.';

  @override
  String get chatLoadingMembers => 'Wczytywanie członków.';

  @override
  String get chatLoadingMessages => 'Wczytywanie wiadomości.';

  @override
  String get chatLoadingPeople => 'Wczytywanie osób.';

  @override
  String chatLost(String title) {
    return 'Nie masz już dostępu do rozmowy $title.';
  }

  @override
  String get chatMakeAdmin => 'Mianuj administratorem';

  @override
  String get chatMakeMember => 'Ustaw jako członka';

  @override
  String get chatMakeOwner => 'Przekaż grupę';

  @override
  String chatMemberActions(String name) {
    return 'Akcje dla $name';
  }

  @override
  String get chatMembers => 'Członkowie';

  @override
  String chatMembersCount(String count) {
    return 'Członkowie: $count';
  }

  @override
  String get chatMembersFailed => 'Nie udało się wczytać członków.';

  @override
  String chatMembersTitle(String title) {
    return 'Członkowie grupy $title';
  }

  @override
  String get chatMessageActions => 'Akcje wiadomości';

  @override
  String get chatMessageDeleted => 'Ta wiadomość została usunięta.';

  @override
  String chatMessageTo(String title) {
    return 'Wiadomość do $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Wiadomości z $title';
  }

  @override
  String get chatMessagesMatching => 'Wiadomości';

  @override
  String get chatMute => 'Wycisz';

  @override
  String get chatMuted => 'Wyciszona. Otrzymasz powiadomienie tylko wtedy, gdy wiadomość Cię wspomni.';

  @override
  String get chatNew => 'Nowa rozmowa';

  @override
  String get chatNewDirect => 'Jedna osoba';

  @override
  String get chatNewGroup => 'Grupa';

  @override
  String get chatNewKind => 'Rozmowa z';

  @override
  String get chatNewMessage => 'Nowa wiadomość';

  @override
  String chatNewMessageFrom(String name) {
    return 'Nowa wiadomość od $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Nowa rozmowa';

  @override
  String get chatNoConversation => 'Brak otwartej rozmowy';

  @override
  String get chatNoConversationsFiltered => 'Żadna rozmowa nie pasuje.';

  @override
  String get chatNoMembers => 'Brak członków.';

  @override
  String get chatNoMessages => 'Brak wiadomości. Napisz pierwszą.';

  @override
  String get chatNoPeople => 'Nie ma jeszcze nikogo, z kim możesz rozmawiać.';

  @override
  String get chatNoPeopleFound => 'Nikt nie pasuje.';

  @override
  String get chatNoPermission => 'Nie masz uprawnień do tej czynności. Poproś administratora.';

  @override
  String get chatNoSmsNumbers => 'Żaden z Twoich numerów nie odbiera jeszcze SMS-ów.';

  @override
  String get chatNotificationChannel => 'Wiadomości czatu';

  @override
  String get chatNotificationReply => 'Odpowiedz';

  @override
  String get chatNotificationReplyHint => 'Napisz odpowiedź';

  @override
  String get chatNumbersFailed => 'Nie udało się wczytać numerów SMS.';

  @override
  String get chatOffline => 'Niedostępny';

  @override
  String get chatOfflineQueued => 'Oczekiwanie na połączenie';

  @override
  String get chatOnline => 'Dostępny';

  @override
  String get chatOpen => 'Otwórz';

  @override
  String get chatOpenFile => 'Otwórz plik';

  @override
  String get chatPeopleFailed => 'Nie udało się wczytać listy osób.';

  @override
  String chatPersonInfo(String name) {
    return 'Szczegóły dla $name';
  }

  @override
  String get chatPick => 'Wybierz rozmowę z listy.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Szybkie odpowiedzi';

  @override
  String get chatReadOnlyNotice => 'Przejmij rozmowę, aby odpowiedzieć.';

  @override
  String chatRemoveFile(String name) {
    return 'Usuń $name';
  }

  @override
  String get chatRemoveMember => 'Usuń';

  @override
  String get chatRemoveMemberText => 'Ta osoba nie będzie już widzieć grupy ani jej wiadomości.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Usunąć $name?';
  }

  @override
  String get chatRename => 'Zmień nazwę';

  @override
  String get chatRenameTitle => 'Zmień nazwę grupy';

  @override
  String get chatReopen => 'Otwórz ponownie';

  @override
  String get chatReply => 'Odpowiedz';

  @override
  String chatReplyingTo(String name) {
    return 'Odpowiedź do $name';
  }

  @override
  String get chatRetry => 'Spróbuj ponownie';

  @override
  String get chatRoleAdmin => 'Administrator';

  @override
  String get chatRoleMember => 'Członek';

  @override
  String get chatRoleOwner => 'Właściciel';

  @override
  String get chatSaveEdit => 'Zapisz';

  @override
  String get chatSaveFile => 'Zapisz plik';

  @override
  String get chatSearchConversations => 'Szukaj rozmów';

  @override
  String get chatSearchPeople => 'Szukaj osób';

  @override
  String get chatSeen => 'Wyświetlono';

  @override
  String get chatSend => 'Wyślij';

  @override
  String get chatSendFailed => 'Nie udało się wysłać wiadomości.';

  @override
  String get chatSending => 'Wysyłanie';

  @override
  String get chatShowAll => 'Wszystkie';

  @override
  String get chatShowClosed => 'Zamknięte';

  @override
  String get chatShowExternal => 'Klienci';

  @override
  String get chatShowLabel => 'Pokaż';

  @override
  String get chatShowMine => 'Moje';

  @override
  String get chatShowTeam => 'Zespół';

  @override
  String get chatShowWaiting => 'Oczekujące';

  @override
  String get chatSignedOut => 'Zaloguj się ponownie, aby czytać i wysyłać wiadomości.';

  @override
  String get chatSmsFirstMessage => 'Pierwsza wiadomość';

  @override
  String get chatSmsFrom => 'Wyślij z';

  @override
  String get chatSmsTo => 'Na numer';

  @override
  String get chatSmsToHint => 'Tak jak go wybierasz, np. 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS na $number';
  }

  @override
  String get chatSomeone => 'Ktoś';

  @override
  String get chatStart => 'Rozpocznij';

  @override
  String get chatStartFailed => 'Nie udało się rozpocząć rozmowy.';

  @override
  String get chatStateActive => 'Przejęta';

  @override
  String get chatStateClosed => 'Zamknięta';

  @override
  String get chatStateWaiting => 'Oczekuje';

  @override
  String chatSystemClosed(String name) {
    return '$name oznaczył rozmowę jako załatwioną.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Zamknięto po $days dniach bez wiadomości.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name znów chce otrzymywać wiadomości.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name poprosił o niewysyłanie kolejnych wiadomości.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name utworzył grupę $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name zmienił nazwę grupy na $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name dodał $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name opuścił grupę.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name usunął $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name mianował $member administratorem.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name ustawił $member jako członka.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name przekazał grupę $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name ponownie otworzył rozmowę.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name przejął rozmowę.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name odesłał rozmowę z powrotem do $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name przekazał rozmowę do $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Przejmij';

  @override
  String get chatTakePhoto => 'Zrób zdjęcie';

  @override
  String chatTakenBy(String name) {
    return 'u $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Wiadomość ma więcej niż $max znaków.';
  }

  @override
  String get chatTranscriptHint => 'Zostaw puste, aby nie wysyłać e-maila.';

  @override
  String get chatTranscriptTo => 'Wyślij zapis rozmowy e-mailem na';

  @override
  String get chatTransfer => 'Przekaż';

  @override
  String chatTransferBack(String name) {
    return 'Z powrotem do $name, gdzie przejmie ją pierwsza osoba, która odpowie';
  }

  @override
  String get chatTransferFailed => 'Nie udało się przekazać rozmowy.';

  @override
  String chatTransferTitle(String title) {
    return 'Przekaż $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Piszą: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name pisze.';
  }

  @override
  String get chatUnmute => 'Wyłącz wyciszenie';

  @override
  String get chatUploadFailed => 'Nie udało się przesłać pliku.';

  @override
  String chatUploading(String percent) {
    return 'Przesyłanie, $percent%';
  }

  @override
  String get chatWriteMessage => 'Napisz wiadomość';

  @override
  String get chatYou => 'Ty';

  @override
  String chatYouNamed(String name) {
    return '$name (Ty)';
  }

  @override
  String get close => 'Zamknij';

  @override
  String get commonBack => 'Wstecz';

  @override
  String get commonContinue => 'Dalej';

  @override
  String get commonDone => 'Gotowe';

  @override
  String get commonNobodyMatches => 'Nikt nie pasuje.';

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
