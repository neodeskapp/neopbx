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
  String get callControls => 'Керування викликом';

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
  String get commonCopied => 'Скопійовано в буфер обміну';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonNobodyMatches => 'Нікого не знайдено.';

  @override
  String get commonRefresh => 'Оновити';

  @override
  String get commonRetry => 'Спробувати ще раз';

  @override
  String get commonToday => 'Сьогодні';

  @override
  String get commonYesterday => 'Учора';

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
  String get hold => 'Утримання';

  @override
  String get keypad => 'Клавіатура';

  @override
  String get microphone => 'Мікрофон';

  @override
  String get mute => 'Вимкнути мікрофон';

  @override
  String get password => 'Пароль';

  @override
  String get queuesActionFailed => 'Не вдалося. Спробуйте ще раз.';

  @override
  String get queuesEndBreak => 'Завершити перерву';

  @override
  String get queuesLogInAll => 'Увійти в усі';

  @override
  String get queuesLogOutAll => 'Вийти з усіх';

  @override
  String get queuesLoggedIn => 'Увійшов';

  @override
  String queuesLoggedInTo(String name) {
    return 'Увійшов у $name';
  }

  @override
  String get queuesMineFailed => 'Не вдалося завантажити ваші черги.';

  @override
  String get queuesOnBreakSince => 'Перерва з';

  @override
  String get queuesStateAvailable => 'Вільний';

  @override
  String get queuesStateBusy => 'Розмовляє';

  @override
  String get queuesStateLoggedOut => 'Вийшов';

  @override
  String get queuesStateOnBreak => 'На перерві';

  @override
  String get queuesStateRinging => 'Дзвонить';

  @override
  String get queuesStateWrapUp => 'Обробка після дзвінка';

  @override
  String get queuesTakeBreak => 'Зробити перерву';

  @override
  String get queuesTitle => 'Мої черги';

  @override
  String get recentAddContact => 'Додати до контактів';

  @override
  String get recentAll => 'Усі';

  @override
  String get recentCallBack => 'Передзвонити';

  @override
  String get recentContactsDenied => 'Дозвольте доступ до контактів у налаштуваннях телефона, щоб зберегти цей номер.';

  @override
  String get recentCopyNumber => 'Скопіювати номер';

  @override
  String get recentDetailFailed => 'Не вдалося завантажити подробиці дзвінка.';

  @override
  String get recentEarpiece => 'Слухавка';

  @override
  String get recentElsewhere => 'Відповів хтось інший';

  @override
  String get recentEmptyIncoming => 'Немає вхідних викликів.';

  @override
  String get recentEmptyMissed => 'Немає пропущених викликів.';

  @override
  String get recentEmptyOutgoing => 'Немає вихідних викликів.';

  @override
  String get recentEmptyText => 'Тут з’являються дзвінки, які ти робиш і приймаєш на будь-якому своєму пристрої.';

  @override
  String get recentEmptyTitle => 'Ще немає дзвінків';

  @override
  String get recentFactCall => 'Виклик';

  @override
  String get recentFactDevice => 'Пристрій';

  @override
  String get recentFactLength => 'Тривалість';

  @override
  String get recentFactLine => 'Лінія';

  @override
  String get recentFactQuality => 'Якість';

  @override
  String get recentFactQueue => 'Черга';

  @override
  String get recentFactWhen => 'Коли';

  @override
  String get recentHiddenNumber => 'Прихований номер';

  @override
  String get recentIncoming => 'Вхідний';

  @override
  String recentKindIncoming(String number) {
    return 'Вхідний, $number';
  }

  @override
  String recentKindIncomingLine(String line) {
    return 'Вхідний на $line';
  }

  @override
  String recentKindMissed(String number) {
    return 'Пропущений, $number';
  }

  @override
  String recentKindOutgoing(String number) {
    return 'Вихідний, $number';
  }

  @override
  String get recentLoadFailed => 'Не вдалося завантажити дзвінки.';

  @override
  String get recentLoadMore => 'Завантажити ще';

  @override
  String get recentMissed => 'Пропущений';

  @override
  String get recentNoExtension => 'Ваш обліковий запис ще не має внутрішнього номера.';

  @override
  String get recentOpenDialPad => 'Відкрити клавіатуру';

  @override
  String get recentOutgoing => 'Вихідний';

  @override
  String get recentPause => 'Пауза';

  @override
  String get recentPlay => 'Відтворити';

  @override
  String get recentPlayerFailed => 'Не вдалося відтворити звук.';

  @override
  String get recentPosition => 'Позиція';

  @override
  String get recentQualityFair => 'Задовільна';

  @override
  String get recentQualityGood => 'Хороша';

  @override
  String get recentQualityPoor => 'Слабка';

  @override
  String get recentQualityReasonJitter => 'Нестабільне з\'єднання';

  @override
  String get recentQualityReasonLatency => 'Велика затримка';

  @override
  String get recentQualityReasonNoAudio => 'Втрата звуку';

  @override
  String get recentQualityReasonPacketLoss => 'Втрата пакетів';

  @override
  String get recentRecordingForbidden => 'Ви не можете прослуховувати записи на цьому сервері.';

  @override
  String get recentRecordingProcessing => 'Запис готується.';

  @override
  String get recentRecordingTitle => 'Запис';

  @override
  String get recentSavedContact => 'Збережено в контактах';

  @override
  String recentSpeakerChannel(String channel) {
    return 'Мовець $channel';
  }

  @override
  String get recentSummaryTitle => 'Підсумок';

  @override
  String get recentTranscribe => 'Транскрибувати';

  @override
  String get recentTranscriptLoadFailed => 'Не вдалося завантажити транскрипцію.';

  @override
  String get recentTranscriptNone => 'Транскрипції немає.';

  @override
  String get recentTranscriptPending => 'Транскрипція створюється.';

  @override
  String get recentTranscriptSilent => 'Ніхто нічого не сказав.';

  @override
  String get recentTranscriptTitle => 'Транскрипція';

  @override
  String get record => 'Записати';

  @override
  String get recoveryCode => 'Код відновлення';

  @override
  String get settingsAbout => 'Про застосунок';

  @override
  String get settingsAppearance => 'Вигляд';

  @override
  String get settingsClose => 'Закрити налаштування';

  @override
  String get settingsGallery => 'Галерея компонентів';

  @override
  String get settingsLanguage => 'Мова';

  @override
  String get settingsLicences => 'Ліцензії';

  @override
  String get settingsRemove => 'Видалити з цього телефона';

  @override
  String get settingsRemoveText => 'Застосунок вийде й забуде цю телефонну систему. Ти зможеш додати її знову пізніше.';

  @override
  String settingsRemoveTitle(String name) {
    return 'Видалити $name?';
  }

  @override
  String get settingsSameAsPhone => 'Як на телефоні';

  @override
  String get settingsSignInAgain => 'Увійти знову';

  @override
  String get settingsTitle => 'Налаштування';

  @override
  String settingsVersion(String version) {
    return 'Версія $version';
  }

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
  String get statusDnd => 'Не турбувати';

  @override
  String get statusDndDetail => 'Дзвінки йдуть на голосову пошту';

  @override
  String get statusTitle => 'Твій статус';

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
  String tabsRecentCount(String count) {
    return 'Останні ($count)';
  }

  @override
  String tabsRecentMissedLabel(String count) {
    return 'Останні, $count пропущених';
  }

  @override
  String get tabsTeam => 'Команда';

  @override
  String get tabsVoicemail => 'Голосова пошта';

  @override
  String get teamAllDepartments => 'Усі відділи';

  @override
  String get teamChatAction => 'Чат';

  @override
  String get teamDepartment => 'Відділ';

  @override
  String teamDepartmentExtension(String department, String number) {
    return '$department, внутрішній $number';
  }

  @override
  String get teamEmptyText => 'Тут з’являються твої колеги та їхній статус.';

  @override
  String get teamEmptyTitle => 'Немає колег для показу';

  @override
  String get teamEveryone => 'Усі';

  @override
  String teamExtensionLine(String number) {
    return 'Внутрішній $number';
  }

  @override
  String get teamFavourite => 'Обраний';

  @override
  String get teamFavouriteFailed => 'Не вдалося зберегти обране. Спробуйте ще раз.';

  @override
  String get teamFavourites => 'Обрані';

  @override
  String get teamFavouritesOnly => 'Показувати лише обраних';

  @override
  String get teamLoadFailed => 'Не вдалося завантажити колег.';

  @override
  String get teamNobodyMatches => 'У команді нікого не знайдено.';

  @override
  String get teamNumbers => 'Номери';

  @override
  String get teamPresenceOffline => 'Не в мережі';

  @override
  String get teamPresenceOnCall => 'На дзвінку';

  @override
  String get teamPresenceOnHold => 'На утриманні';

  @override
  String get teamPresenceRinging => 'Дзвонить';

  @override
  String get teamQueueBreak => 'На перерві';

  @override
  String get teamQueueNoneWaiting => 'Ніхто не чекає';

  @override
  String teamQueueWaiting(String count) {
    return '$count очікує';
  }

  @override
  String teamQueuesSummary(String active, String total) {
    return '$active з $total активні';
  }

  @override
  String get teamSearch => 'Пошук у команді';

  @override
  String get teamStatusCustom1 => 'Обід';

  @override
  String get teamStatusCustom2 => 'Відрядження';

  @override
  String get teamStatusNote => 'Статус';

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
