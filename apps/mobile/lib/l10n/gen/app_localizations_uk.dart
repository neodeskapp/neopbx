// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Ukrainian (`uk`).
class AppLocalizationsUk extends AppLocalizations {
  AppLocalizationsUk([String locale = 'uk']) : super(locale);

  @override
  String get addAddress => 'Адреса';

  @override
  String get addChecking => 'Перевірка адреси';

  @override
  String get addErrorCertificate => 'Сертифікат цієї адреси недійсний, тому застосунок не під’єднується.';

  @override
  String get addErrorEmpty => 'Спочатку введи адресу.';

  @override
  String get addErrorHttp => 'Застосунок під’єднується лише через https.';

  @override
  String get addErrorInvalid => 'Це не адреса. Введи її як pbx.example.com.';

  @override
  String get addErrorNetwork => 'Адреса недоступна. Перевір її та з’єднання.';

  @override
  String get addErrorNotNeopbx => 'За цією адресою не відповідає NeoPBX.';

  @override
  String get addText => 'Введи адресу своєї телефонної системи. Її може підказати адміністратор.';

  @override
  String get answer => 'Відповісти';

  @override
  String get askFirst => 'Спершу запитати';

  @override
  String get audio => 'Звук';

  @override
  String get backToCall => 'Назад до дзвінка';

  @override
  String get barSettings => 'Налаштування';

  @override
  String barSystem(String name) {
    return 'Телефонна система: $name. Змінити';
  }

  @override
  String get call => 'Подзвонити';

  @override
  String get callAddNow => 'Додати до дзвінка';

  @override
  String get callAddPerson => 'Додати особу';

  @override
  String get callAddTitle => 'Додати особу до дзвінка';

  @override
  String callCalledYou(String number) {
    return 'Дзвонив(-ла) тобі з $number';
  }

  @override
  String get callControls => 'Керування дзвінком';

  @override
  String get callFindColleague => 'Знайти колегу';

  @override
  String get callGood => 'Добре з’єднання';

  @override
  String get callHangUp => 'Завершити';

  @override
  String callHeldRow(String name) {
    return '$name, на утриманні. Перейти до цього дзвінка';
  }

  @override
  String get callHereNow => 'Цей дзвінок тепер тут';

  @override
  String get callHoldAnswer => 'Утримати й відповісти';

  @override
  String callIncomingFrom(String name) {
    return 'Вхідний дзвінок від $name';
  }

  @override
  String callIncomingOn(String line) {
    return 'Вхідний на $line';
  }

  @override
  String get callJoin => 'Об’єднати';

  @override
  String get callMicOpen => 'Відкрити налаштування телефона';

  @override
  String get callMicText =>
      'NeoPBX потрібен мікрофон, щоб дзвонити та приймати дзвінки. Увімкни Мікрофон для NeoPBX у налаштуваннях телефона й повернися.';

  @override
  String get callMicTitle => 'Дозволити мікрофон';

  @override
  String get callMove => 'Перенести цей дзвінок';

  @override
  String get callMoveBack => 'Повернути на цей телефон';

  @override
  String get callMoveCall => 'Перенести дзвінок';

  @override
  String get callNoise => 'Шумозаглушення';

  @override
  String callNowOn(String device) {
    return 'Тепер на $device';
  }

  @override
  String callOnHold(String time) {
    return 'На утриманні $time';
  }

  @override
  String callOnLineFrom(String line, String number) {
    return 'На $line з $number';
  }

  @override
  String callReconnecting(String seconds) {
    return 'Перепідключення, $seconds с';
  }

  @override
  String get callReply => 'Відповісти повідомленням';

  @override
  String get callReplyBusy => 'Я на іншому дзвінку. Залиш, будь ласка, повідомлення.';

  @override
  String get callReplyChat => 'Можеш надіслати мені повідомлення в чат?';

  @override
  String get callReplyLater => 'Я передзвоню за кілька хвилин.';

  @override
  String get callReplyOwn => 'Або напиши своє';

  @override
  String get callReplySend => 'Надіслати й відхилити';

  @override
  String callReplyTitle(String name) {
    return 'Відповісти $name';
  }

  @override
  String get callResume => 'Продовжити';

  @override
  String get callSecondCall => 'Другий дзвінок';

  @override
  String get callSendNow => 'Переадресувати зараз';

  @override
  String get callSendVoicemail => 'На голосову пошту';

  @override
  String get callSwap => 'Перемкнути';

  @override
  String get callTonesSent => 'Надіслані тони';

  @override
  String get callTransfer => 'Переадресувати';

  @override
  String callTransferTitle(String name) {
    return 'Переадресувати $name';
  }

  @override
  String get callVideo => 'Відео';

  @override
  String get callWeak => 'Слабке з’єднання';

  @override
  String get callWeakNote => 'Слабке з’єднання: твоя мережа втрачає звук';

  @override
  String callWith(String name) {
    return 'Дзвінок з $name';
  }

  @override
  String callYouCalled(String number) {
    return 'Ти дзвонив(-ла) на $number';
  }

  @override
  String get cancel => 'Скасувати';

  @override
  String get chatEmptyText => 'Тут з’являються чати з колегами та повідомлення ззовні.';

  @override
  String get chatEmptyTitle => 'Ще немає розмов';

  @override
  String get close => 'Закрити';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonContinue => 'Далі';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonLoading => 'Завантаження...';

  @override
  String get commonNobodyMatches => 'Нікого не знайдено.';

  @override
  String get commonNone => 'Немає';

  @override
  String get commonOff => 'Вимкнено';

  @override
  String get commonOn => 'Увімкнено';

  @override
  String get commonReadOnlyPage => 'Ви можете переглядати цю сторінку, але не змінювати її.';

  @override
  String get commonRefresh => 'Оновити';

  @override
  String get commonRetry => 'Повторити';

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
  String get decline => 'Відхилити';

  @override
  String dialCallAgain(String name, String number) {
    return 'Подзвонити $name ще раз, $number';
  }

  @override
  String dialCallTarget(String name) {
    return 'Подзвонити $name';
  }

  @override
  String get dialErase => 'Видалити останній символ';

  @override
  String dialExtension(String number) {
    return 'Внутрішній номер $number';
  }

  @override
  String dialFillsIn(String name) {
    return 'Подзвонити, підставить $name';
  }

  @override
  String get dialHash => 'Решітка';

  @override
  String get dialNothingTyped => 'Нічого не введено';

  @override
  String get dialPad => 'Номеронабирач';

  @override
  String get dialPlaceholder => 'Введи ім’я або номер';

  @override
  String get dialPlus => 'Додати знак плюс';

  @override
  String get dialStar => 'Зірочка';

  @override
  String get errorNetwork => 'Не вдалося зв\'язатися із сервером. Перевірте з\'єднання й спробуйте ще раз.';

  @override
  String get errorNoPermission => 'У вас немає дозволу на цю дію. Зверніться до адміністратора.';

  @override
  String get errorTryAgain => 'Спробувати ще раз';

  @override
  String forwardingAllCallers(String when) {
    return '$when: усі абоненти';
  }

  @override
  String get forwardingAllCallersShort => 'Усі абоненти';

  @override
  String get forwardingBoxUnknown => 'Скринька, якої ти не бачиш';

  @override
  String get forwardingBusyNow => 'Зайнято';

  @override
  String get forwardingCallerPattern => 'Абоненти';

  @override
  String get forwardingCallerPatternHint =>
      'Номер, внутрішній номер, anonymous або цифри з * на початку чи в кінці. Порожньо для всіх абонентів.';

  @override
  String forwardingCallersLine(String pattern) {
    return 'Абоненти: $pattern';
  }

  @override
  String get forwardingChooseBox => 'Вибери скриньку';

  @override
  String get forwardingChooseExtension => 'Виберіть внутрішній номер';

  @override
  String get forwardingColDays => 'Дні';

  @override
  String get forwardingDaysEvery => 'Щодня';

  @override
  String forwardingDaysHours(String days, String from, String to) {
    return '$days, з $from до $to';
  }

  @override
  String get forwardingDaysWeekdays => 'З понеділка до п\'ятниці';

  @override
  String get forwardingDaysWeekend => 'Вихідні';

  @override
  String get forwardingDid => 'Набраний номер';

  @override
  String get forwardingDidHint => 'Лише дзвінки на цей номер. Порожньо для всіх дзвінків.';

  @override
  String forwardingDidLine(String number) {
    return 'На $number';
  }

  @override
  String get forwardingDndNote =>
      'Не турбувати не вмикає дзвінок на жодному пристрої. Дзвінки йдуть туди, куди кажуть правила нижче, або завершуються.';

  @override
  String get forwardingDuration => 'На який час';

  @override
  String get forwardingDurationHint => 'Після цього статус повертається до попереднього.';

  @override
  String get forwardingDurationNone => 'Доки я не зміню';

  @override
  String get forwardingExceptionAdd => 'Додати виняток';

  @override
  String get forwardingExceptionAddTitle => 'Додати виняток';

  @override
  String get forwardingExceptionDelete => 'Видалити';

  @override
  String forwardingExceptionDeleteConfirm(String name) {
    return 'Видалити виняток $name? Його дзвінки знову підуть за правилами статусу.';
  }

  @override
  String get forwardingExceptionDeleteTitle => 'Видалити виняток';

  @override
  String get forwardingExceptionDeleted => 'Виняток видалено.';

  @override
  String get forwardingExceptionDestination => 'Куди йдуть дзвінки';

  @override
  String get forwardingExceptionEdit => 'Змінити';

  @override
  String get forwardingExceptionEditTitle => 'Змінити виняток';

  @override
  String get forwardingExceptionName => 'Назва';

  @override
  String get forwardingExceptionNameHint => 'Щоб знайти його знову, наприклад Офіс у Гамбурзі.';

  @override
  String get forwardingExceptionSave => 'Зберегти виняток';

  @override
  String get forwardingExceptionSaved => 'Виняток збережено.';

  @override
  String get forwardingExceptionUnnamed => 'Без назви';

  @override
  String get forwardingExceptionsEmpty => 'Винятків немає. Кожен дзвінок іде за правилами статусу.';

  @override
  String get forwardingExceptionsNote =>
      'Винятки діють перед правилами статусу, у цьому порядку. Дзвінок бере перший, що підходить до абонента, номера й часу.';

  @override
  String get forwardingExceptionsTitle => 'Винятки';

  @override
  String forwardingExtensionOption(String name, String number) {
    return '$number $name';
  }

  @override
  String forwardingExternalCallers(String when) {
    return '$when: зовнішні абоненти';
  }

  @override
  String get forwardingFrom => 'З';

  @override
  String get forwardingHoursInvalid => 'Введіть обидва часи або жодного, і щоб вони відрізнялися.';

  @override
  String get forwardingHoursNote => 'Без днів діє щодня. Без часу діє весь день. Час вказано в часовому поясі відділу.';

  @override
  String get forwardingHoursTitle => 'Дні та час';

  @override
  String get forwardingIgnoreRingGroups => 'Не залучати мене до дзвінків групам дзвінка';

  @override
  String forwardingInternalCallers(String when) {
    return '$when: абоненти цієї АТС';
  }

  @override
  String get forwardingLoadFailed => 'Не вдалося завантажити.';

  @override
  String get forwardingMessage => 'Повідомлення';

  @override
  String get forwardingMessageHint => 'Інші бачать його поруч із вашим статусом, наприклад Повернуся о 14:00.';

  @override
  String get forwardingMobileConfirm => 'Приймати дзвінки на мобільному клавішею 1';

  @override
  String get forwardingMobileConfirmHint =>
      'Мобільний чує сигнал і бере дзвінок клавішею 1. Якщо відповідає голосова пошта мобільного, дзвінок вважається без відповіді.';

  @override
  String get forwardingMobileNumber => 'Номер мобільного';

  @override
  String get forwardingMobileNumberHint =>
      'Номер, на який дзвонить Мій мобільний. Дзвінок іде як ваш власний, з вашою забороною дзвінків.';

  @override
  String get forwardingMobileTitle => 'Мій мобільний';

  @override
  String get forwardingMultipleCalls => 'Приймати інші дзвінки під час розмови';

  @override
  String get forwardingMultipleCallsHint => 'Вимкнено: поки ви в розмові, нові дзвінки йдуть за правилом «зайнято».';

  @override
  String get forwardingNameCustom1 => 'Назва першого власного статусу';

  @override
  String get forwardingNameCustom2 => 'Назва другого власного статусу';

  @override
  String get forwardingNamesNote => 'Ваші назви для двох власних статусів. Порожньо бере назву АТС.';

  @override
  String get forwardingNamesTitle => 'Назви статусів';

  @override
  String get forwardingNoExtension =>
      'Ваш обліковий запис не має внутрішнього номера, тож і статусу та переадресації немає. Попросіть його в адміністратора.';

  @override
  String get forwardingPush => 'Сповіщати застосунки про вхідні дзвінки';

  @override
  String get forwardingQueues => 'Черги';

  @override
  String get forwardingQueuesHint => 'Що цей статус робить із вашими входами в черги.';

  @override
  String get forwardingQueuesKeep => 'Залишити як є';

  @override
  String get forwardingQueuesLogIn => 'Увійти в мої черги';

  @override
  String get forwardingQueuesLogOut => 'Вийти з моїх черг';

  @override
  String get forwardingRingDevices => 'Дзвонити на мої пристрої';

  @override
  String get forwardingRingDevicesHint => 'Вимкнено: кожен дзвінок одразу йде за правилом «немає відповіді».';

  @override
  String get forwardingRingMobile => 'Водночас дзвонити на мій мобільний';

  @override
  String get forwardingRingMobileHint => 'Потрібен номер мобільного нижче.';

  @override
  String get forwardingRingSeconds => 'Час дзвінка в секундах';

  @override
  String get forwardingRingSecondsHint =>
      'Скільки дзвонять пристрої, перш ніж дзвінок вважається без відповіді. 0 бере час внутрішнього номера.';

  @override
  String get forwardingRingSecondsInvalid => 'Час дзвінка 0 або від 5 до 600 секунд.';

  @override
  String get forwardingRulesNote =>
      'Виберіть статус і вкажіть, куди йдуть його дзвінки. Абоненти цієї АТС і зовнішні абоненти можуть іти в різні місця.';

  @override
  String get forwardingRulesTitle => 'Переадресація за статусом';

  @override
  String get forwardingSameForAll => 'Однаково для всіх абонентів';

  @override
  String get forwardingSave => 'Зберегти переадресацію';

  @override
  String get forwardingSaveFailed => 'Не вдалося зберегти переадресацію.';

  @override
  String get forwardingSaved => 'Переадресацію збережено.';

  @override
  String get forwardingSendTo => 'Надсилати дзвінки на';

  @override
  String get forwardingStatusCustom1 => 'Обід';

  @override
  String get forwardingStatusCustom2 => 'Відрядження';

  @override
  String get forwardingTargetBusy => 'Сигнал «зайнято»';

  @override
  String get forwardingTargetExtension => 'Інший внутрішній номер';

  @override
  String get forwardingTargetExternal => 'Зовнішній номер';

  @override
  String forwardingTargetIncomplete(String status) {
    return 'У правилі статусу $status бракує внутрішнього номера або номера.';
  }

  @override
  String get forwardingTargetMissing => 'Виберіть внутрішній номер або введіть номер.';

  @override
  String get forwardingTargetMyMobile => 'Мій мобільний';

  @override
  String get forwardingTargetNone => 'Нікуди, завершити дзвінок';

  @override
  String get forwardingTargetVoicemail => 'Голосова пошта';

  @override
  String get forwardingTo => 'До';

  @override
  String forwardingUntilLine(String at, String status) {
    return 'До $at, потім $status';
  }

  @override
  String get forwardingWhenBusy => 'Коли зайнято';

  @override
  String get forwardingWhenBusyHint => 'Коли ви не приймаєте більше дзвінків або відхиляєте один.';

  @override
  String get forwardingWhenNoAnswer => 'Коли ніхто не відповідає';

  @override
  String get forwardingWhenNoAnswerHint => 'Після часу дзвінка або одразу, якщо жоден пристрій не дзвонить.';

  @override
  String get forwardingWhenUnregistered => 'Коли жоден пристрій не в мережі';

  @override
  String get forwardingWhenUnregisteredHint => 'Коли жоден із ваших телефонів, застосунків чи вебтелефонів не ввійшов.';

  @override
  String get hold => 'Утримати';

  @override
  String get keypad => 'Клавіатура';

  @override
  String get microphone => 'Мікрофон';

  @override
  String get mute => 'Вимкнути мікрофон';

  @override
  String get password => 'Пароль';

  @override
  String get recentEmptyText => 'Тут з’являються дзвінки, які ти робиш і приймаєш на будь-якому своєму пристрої.';

  @override
  String get recentEmptyTitle => 'Ще немає дзвінків';

  @override
  String get recentOpenDialPad => 'Відкрити клавіатуру';

  @override
  String get record => 'Записати';

  @override
  String get recoveryCode => 'Код відновлення';

  @override
  String get sessionsEmpty => 'Сеансів немає.';

  @override
  String get sessionsEnd => 'Завершити';

  @override
  String get sessionsEndFailed => 'Не вдалося завершити сеанс.';

  @override
  String sessionsLastSeen(String time) {
    return 'Остання активність: $time';
  }

  @override
  String get sessionsLoadFailed => 'Не вдалося завантажити сеанси.';

  @override
  String get sessionsOwnNote => 'Де зараз виконано вхід у твій обліковий запис.';

  @override
  String get sessionsSignOutEverywhere => 'Вийти всюди…';

  @override
  String get sessionsSignOutEverywhereConfirm =>
      'Кожен сеанс твого облікового запису завершиться, і цей теж. Потім ти увійдеш знову.';

  @override
  String sessionsStartedAt(String date) {
    return 'Вхід $date';
  }

  @override
  String sessionsStartedFrom(String date, String ip) {
    return 'Вхід $date з $ip';
  }

  @override
  String get sessionsTitle => 'Сеанси';

  @override
  String get sessionsUnknownDevice => 'Невідомий браузер';

  @override
  String get settingsAbout => 'Про застосунок';

  @override
  String get settingsAllowNotifications => 'Дозволити сповіщення';

  @override
  String get settingsAppLock => 'Блокування додатку';

  @override
  String get settingsAppLock15m => '15 хвилин';

  @override
  String get settingsAppLock1m => '1 хвилина';

  @override
  String get settingsAppLock30m => '30 хвилин';

  @override
  String get settingsAppLock5m => '5 хвилин';

  @override
  String get settingsAppLockAfter => 'Блокувати через';

  @override
  String get settingsAppLockHint =>
      'Блокує відкриття додатка відбитком пальця, розпізнаванням обличчя або блокуванням екрана телефону та приховує вміст у перемикачі додатків. Вхідні виклики й сповіщення показуються й надалі.';

  @override
  String get settingsAppLockImmediately => 'Негайно';

  @override
  String get settingsAppLockUnavailable =>
      'Спочатку налаштуй відбиток пальця, розпізнавання обличчя або блокування екрана в налаштуваннях телефону.';

  @override
  String get settingsAppLockedReason => 'Розблокувати NeoPBX';

  @override
  String get settingsAppLockedTitle => 'NeoPBX заблоковано';

  @override
  String get settingsAppUnlock => 'Розблокувати';

  @override
  String get settingsAppearance => 'Вигляд';

  @override
  String get settingsCallWaiting => 'Очікування виклику';

  @override
  String get settingsCallWaitingHint => 'Дозволити другий вхідний дзвінок під час розмови.';

  @override
  String get settingsCalls => 'Дзвінки';

  @override
  String get settingsClose => 'Закрити налаштування';

  @override
  String get settingsDefaultRoute => 'Стандартний аудіовихід';

  @override
  String get settingsDeviceOffline => 'Не в мережі';

  @override
  String get settingsDeviceOnline => 'У мережі';

  @override
  String get settingsDevicesEmpty => 'Немає зареєстрованих пристроїв.';

  @override
  String get settingsDevicesHeading => 'Зареєстровані пристрої';

  @override
  String get settingsDevicesNoPermission => 'Лише адміністратори можуть переглядати пристрої цієї телефонної системи.';

  @override
  String get settingsDiagnostics => 'Зберегти діагностику';

  @override
  String get settingsDiagnosticsFailed => 'Не вдалося зберегти файл діагностики.';

  @override
  String get settingsDiagnosticsHint => 'Записує файл без токенів, номерів телефонів та імен.';

  @override
  String settingsDiagnosticsSaved(String path) {
    return 'Діагностику збережено в $path.';
  }

  @override
  String get settingsForwarding => 'Переадресація';

  @override
  String get settingsForwardingTitle => 'Статус і переадресація';

  @override
  String get settingsGallery => 'Галерея компонентів';

  @override
  String get settingsInputLevel => 'Рівень сигналу';

  @override
  String get settingsLanguage => 'Мова';

  @override
  String get settingsLicences => 'Ліцензії';

  @override
  String get settingsLicencesNotices => 'Повідомлення третіх сторін';

  @override
  String get settingsLicencesPackages => 'Пакети';

  @override
  String get settingsMoveDown => 'Перемістити вниз';

  @override
  String get settingsMoveUp => 'Перемістити вгору';

  @override
  String get settingsNoiseDefault => 'Приглушення шуму за замовчуванням';

  @override
  String get settingsNotifications => 'Сповіщення';

  @override
  String get settingsNotifyCalls => 'Вхідні дзвінки';

  @override
  String get settingsNotifyCallsHint => 'Завжди увімкнено, щоб не пропустити жодного дзвінка.';

  @override
  String get settingsNotifyMessages => 'Повідомлення';

  @override
  String get settingsNotifyMissed => 'Пропущені дзвінки';

  @override
  String get settingsNotifyPermissionOff => 'Сповіщення вимкнено в налаштуваннях телефону.';

  @override
  String get settingsNotifyVoicemail => 'Голосова пошта';

  @override
  String get settingsOpenPhoneSettings => 'Відкрити налаштування телефону';

  @override
  String get settingsPermissionDefault => 'Ще не запитано';

  @override
  String get settingsPermissionDenied => 'Заблоковано';

  @override
  String get settingsPermissionGranted => 'Дозволено';

  @override
  String get settingsPhoneCallList => 'Показувати дзвінки в журналі викликів телефону';

  @override
  String get settingsPhoneSystemActive => 'Клавіатура телефонує звідси';

  @override
  String get settingsPhoneSystemName => 'Назва на цьому телефоні';

  @override
  String get settingsPhoneSystemRename => 'Перейменувати';

  @override
  String get settingsPhoneSystemRenameTitle => 'Перейменувати телефонну систему';

  @override
  String get settingsPlayTone => 'Відтворити мелодію дзвінка';

  @override
  String get settingsRemove => 'Видалити з цього телефона';

  @override
  String get settingsRemoveText => 'Застосунок вийде й забуде цю телефонну систему. Ти зможеш додати її знову пізніше.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Видалити $name?';
  }

  @override
  String get settingsRingTone => 'Мелодія дзвінка';

  @override
  String get settingsRingToneSystem => 'Стандартний мелодії телефону';

  @override
  String get settingsRouteBluetooth => 'Bluetooth або гарнітура';

  @override
  String get settingsRouteEarpiece => 'Телефон';

  @override
  String get settingsRouteSpeaker => 'Гучномовець';

  @override
  String get settingsRunSetup => 'Запустити налаштування знову';

  @override
  String get settingsSameAsPhone => 'Як на телефоні';

  @override
  String get settingsSecurity => 'Безпека';

  @override
  String settingsServerVersion(String name, String version) {
    return '$name: сервер $version';
  }

  @override
  String settingsServerVersionUnknown(String name) {
    return '$name: версія недоступна';
  }

  @override
  String get settingsSessionsAndDevices => 'Сеанси та пристрої';

  @override
  String get settingsSessionsThisPhone => 'Цей телефон';

  @override
  String get settingsSignInAgain => 'Увійти знову';

  @override
  String get settingsSignOutPhone => 'Вийти на цьому телефоні';

  @override
  String settingsSignOutPhoneConfirm(String name) {
    return 'Ти більше не отримуватимеш дзвінки з $name на цьому телефоні, доки не увійдеш знову.';
  }

  @override
  String get settingsStopTest => 'Зупинити';

  @override
  String get settingsTestMic => 'Перевірити мікрофон';

  @override
  String get settingsTestSpeaker => 'Відтворити тестовий сигнал';

  @override
  String get settingsTextSize => 'Розмір тексту';

  @override
  String get settingsTextSizeHint => 'Використовує налаштування розміру тексту телефону.';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String get settingsToneBright => 'Яскрава';

  @override
  String get settingsToneChord => 'Акорд';

  @override
  String get settingsToneClassic => 'Класична';

  @override
  String get settingsToneSoft => 'М\'яка';

  @override
  String settingsVersion(String version) {
    return 'Версія $version';
  }

  @override
  String get settingsVibration => 'Вібрація';

  @override
  String get setupAudioText => 'Скажи щось. Смужка рухається, коли мікрофон тебе чує.';

  @override
  String get setupAudioTitle => 'Перевір звук';

  @override
  String get setupMicAllow => 'Дозволити мікрофон';

  @override
  String get setupMicAllowed => 'Доступ до мікрофона надано.';

  @override
  String get setupMicText =>
      'NeoPBX потрібен мікрофон для здійснення та прийому дзвінків. Звук передається лише під час розмови.';

  @override
  String get setupNotificationsAllowed => 'Сповіщення дозволено.';

  @override
  String get setupNotificationsText =>
      'NeoPBX використовує сповіщення для вхідних дзвінків, повідомлень і голосової пошти.';

  @override
  String get setupPlayTestSound => 'Відтворити тестовий звук';

  @override
  String get setupSkip => 'Пропустити';

  @override
  String get setupStart => 'Почати';

  @override
  String setupStep(String current, String total) {
    return 'Крок $current із $total';
  }

  @override
  String get setupSystemText =>
      'Дзвінки з клавіатури проходять через цю телефонну систему. Ти можеш додати іншу пізніше в Налаштуваннях.';

  @override
  String get setupSystemTitle => 'Вибери свою телефонну систему';

  @override
  String get signIn => 'Увійти';

  @override
  String get signInCode => 'Код';

  @override
  String get signInCodeText =>
      'Відкрий застосунок автентифікації та введи шість цифр, які він показує для цієї телефонної системи.';

  @override
  String get signInCodeTitle => 'Введи код';

  @override
  String get signInErrorUnknown => 'Щось пішло не так. Спробуй ще раз.';

  @override
  String get signInMustEnrol =>
      'Твоя телефонна система спершу вимагає другий фактор. Налаштуй його у вебконсолі, а потім увійди тут.';

  @override
  String get signInOtherAddress => 'Використати іншу адресу';

  @override
  String signInProvider(String name) {
    return 'Увійти через $name';
  }

  @override
  String signInProviderFailed(String name) {
    return 'Вхід через $name не завершився.';
  }

  @override
  String signInProviderUnsupported(String name) {
    return 'Ця телефонна система ще не може впустити застосунок через $name. Увійди з паролем або звернися до адміністратора.';
  }

  @override
  String signInServer(String host, String version) {
    return '$host, NeoPBX $version';
  }

  @override
  String signInTitle(String name) {
    return 'Увійти в $name';
  }

  @override
  String get signInUseAppCode => 'Використати код із застосунку';

  @override
  String get signInUseRecovery => 'Використати код відновлення';

  @override
  String get signOut => 'Вийти';

  @override
  String get speaker => 'Динамік';

  @override
  String get statusAvailable => 'Доступний';

  @override
  String get statusAvailableDetail => 'Дзвінки лунають на всіх твоїх пристроях';

  @override
  String get statusAway => 'Відсутній';

  @override
  String get statusAwayDetail => 'Дзвінки й далі лунають, команда бачить, що тебе немає';

  @override
  String statusChange(String status) {
    return 'Твій статус: $status. Змінити статус';
  }

  @override
  String get statusClear => 'Скинути статус';

  @override
  String get statusCustomTime => 'Вибрати час';

  @override
  String get statusDnd => 'Не турбувати';

  @override
  String get statusDndDetail => 'Дзвінки йдуть на голосову пошту';

  @override
  String get statusDuration1h => '1 година';

  @override
  String get statusDuration2h => '2 години';

  @override
  String get statusDuration30m => '30 хвилин';

  @override
  String get statusDuration4h => '4 години';

  @override
  String get statusDuration8h => '8 годин';

  @override
  String get statusNoRingDetail => 'Дзвінки не лунають на твоїх пристроях';

  @override
  String get statusRevertTo => 'Потім повернутися до';

  @override
  String get statusSave => 'Зберегти';

  @override
  String get statusTitle => 'Твій статус';

  @override
  String statusUntilShort(String time) {
    return 'до $time';
  }

  @override
  String get systemsAdd => 'Додати телефонну систему';

  @override
  String systemsDetail(String name, String number) {
    return '$name, внутрішній номер $number';
  }

  @override
  String get systemsHeading => 'Телефонні системи';

  @override
  String get systemsSignedOut => 'Вийшли';

  @override
  String get systemsTitle => 'Телефонна система';

  @override
  String get tabsChat => 'Чат';

  @override
  String get tabsRecent => 'Останні';

  @override
  String get tabsTeam => 'Команда';

  @override
  String get tabsVoicemail => 'Голосова пошта';

  @override
  String get teamEmptyText => 'Тут з’являються твої колеги та їхній статус.';

  @override
  String get teamEmptyTitle => 'Немає колег для показу';

  @override
  String get themeDark => 'Темна';

  @override
  String get themeLight => 'Світла';

  @override
  String get username => 'Ім\'я користувача';

  @override
  String get voicemailEmptyText => 'Тут з’являються повідомлення для тебе та скриньки, які ти можеш слухати.';

  @override
  String get voicemailEmptyTitle => 'Немає повідомлень';
}
