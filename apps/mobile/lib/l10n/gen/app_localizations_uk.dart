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
  String get chatActionFailed => 'Не вдалося виконати дію. Спробуй ще раз.';

  @override
  String get chatAddMember => 'Додати';

  @override
  String get chatAddPeople => 'Додати людей';

  @override
  String get chatAttach => 'Додати файли';

  @override
  String get chatAttachedFiles => 'Прикріплені файли';

  @override
  String get chatBackToList => 'Назад до розмов';

  @override
  String get chatCameraUnavailable => 'На цьому пристрої камера недоступна.';

  @override
  String get chatCancelEdit => 'Скасувати редагування';

  @override
  String get chatCancelReply => 'Скасувати відповідь';

  @override
  String get chatChooseFile => 'Вибрати файл';

  @override
  String get chatChooseMembers => 'Обери учасників';

  @override
  String get chatChoosePerson => 'Обери людину';

  @override
  String get chatChoosePhoto => 'Вибрати фото';

  @override
  String get chatClose => 'Позначити як завершену';

  @override
  String get chatCloseText => 'Вона зникне з відкритих списків. Нове повідомлення від цієї людини почне нову розмову.';

  @override
  String chatCloseTitle(String title) {
    return 'Позначити $title як завершену?';
  }

  @override
  String get chatClosedDone => 'Розмову позначено як завершену.';

  @override
  String get chatClosedNotice => 'Цю розмову завершено. Відкрий її знову, щоб відповісти.';

  @override
  String get chatContactOptedOut => 'Не хоче отримувати повідомлення (STOP)';

  @override
  String get chatConversationActions => 'Дії розмови';

  @override
  String get chatConversations => 'Розмови';

  @override
  String get chatCopied => 'Скопійовано в буфер обміну';

  @override
  String get chatCopy => 'Копіювати';

  @override
  String get chatDayToday => 'Сьогодні';

  @override
  String get chatDayYesterday => 'Учора';

  @override
  String get chatDelete => 'Видалити';

  @override
  String get chatDeleteMessage => 'Видалити повідомлення';

  @override
  String get chatDeleteMessageText => 'Усі в розмові побачать, що повідомлення видалено. Його текст і файли зникнуть.';

  @override
  String get chatDeleteMessageTitle => 'Видалити це повідомлення?';

  @override
  String get chatDeleteText => 'Усі повідомлення та файли розмови буде видалено для всіх.';

  @override
  String chatDeleteTitle(String title) {
    return 'Видалити $title?';
  }

  @override
  String get chatDeliveryDelivered => 'Доставлено';

  @override
  String get chatDeliveryFailed => 'Не доставлено';

  @override
  String get chatDeliveryQueued => 'Очікує надсилання';

  @override
  String get chatDeliverySent => 'Надіслано';

  @override
  String get chatDepartment => 'Відділ';

  @override
  String get chatDepartmentConversation => 'Усі у відділі';

  @override
  String chatDraftPrefix(String text) {
    return 'Чернетка: $text';
  }

  @override
  String get chatEdit => 'Змінити';

  @override
  String get chatEdited => 'змінено';

  @override
  String get chatEditing => 'Редагування твого повідомлення';

  @override
  String get chatEmptyText => 'Тут з’являються чати з колегами та повідомлення ззовні.';

  @override
  String get chatEmptyTitle => 'Ще немає розмов';

  @override
  String get chatExtension => 'Внутрішній номер';

  @override
  String get chatFileOpenFailed => 'Не вдалося відкрити файл.';

  @override
  String chatFileTooLarge(String max) {
    return 'Файл більший за $max.';
  }

  @override
  String get chatFileTypeNotAllowed => 'Цей тип файлу не дозволено.';

  @override
  String chatFilesCount(String count) {
    return 'Файли: $count';
  }

  @override
  String chatFilesLimit(String max) {
    return 'Щонайбільше $max файлів на повідомлення.';
  }

  @override
  String get chatForbidden => 'У вас немає дозволу на цю дію.';

  @override
  String get chatGroupTitle => 'Назва групи';

  @override
  String get chatLeave => 'Вийти';

  @override
  String get chatLeaveText => 'Ти більше не бачитимеш цю групу та її повідомлення.';

  @override
  String chatLeaveTitle(String title) {
    return 'Вийти з $title?';
  }

  @override
  String get chatLinkOpenFailed => 'Не вдалося відкрити посилання.';

  @override
  String get chatLoadFailed => 'Не вдалося завантажити чат.';

  @override
  String get chatLoadOlder => 'Завантажити старіші повідомлення';

  @override
  String get chatLoadingConversations => 'Завантаження розмов.';

  @override
  String get chatLoadingMembers => 'Завантаження учасників.';

  @override
  String get chatLoadingMessages => 'Завантаження повідомлень.';

  @override
  String get chatLoadingPeople => 'Завантаження людей.';

  @override
  String chatLost(String title) {
    return 'Ти більше не бачиш розмову $title.';
  }

  @override
  String get chatMakeAdmin => 'Зробити адміністратором';

  @override
  String get chatMakeMember => 'Зробити учасником';

  @override
  String get chatMakeOwner => 'Передати групу';

  @override
  String chatMemberActions(String name) {
    return 'Дії для $name';
  }

  @override
  String get chatMembers => 'Учасники';

  @override
  String chatMembersCount(String count) {
    return 'Учасники: $count';
  }

  @override
  String get chatMembersFailed => 'Не вдалося завантажити учасників.';

  @override
  String chatMembersTitle(String title) {
    return 'Учасники $title';
  }

  @override
  String get chatMessageActions => 'Дії повідомлення';

  @override
  String get chatMessageDeleted => 'Це повідомлення видалено.';

  @override
  String chatMessageTo(String title) {
    return 'Повідомлення для $title';
  }

  @override
  String chatMessagesLabel(String title) {
    return 'Повідомлення з $title';
  }

  @override
  String get chatMessagesMatching => 'Повідомлення';

  @override
  String get chatMute => 'Вимкнути звук';

  @override
  String get chatMuted => 'Звук вимкнено. Ти отримаєш сповіщення, лише коли повідомлення згадає тебе.';

  @override
  String get chatNew => 'Нова розмова';

  @override
  String get chatNewDirect => 'Одна людина';

  @override
  String get chatNewGroup => 'Група';

  @override
  String get chatNewKind => 'Розмова з';

  @override
  String get chatNewMessage => 'Нове повідомлення';

  @override
  String chatNewMessageFrom(String name) {
    return 'Нове повідомлення від $name';
  }

  @override
  String get chatNewSms => 'SMS';

  @override
  String get chatNewTitle => 'Нова розмова';

  @override
  String get chatNoConversation => 'Немає відкритої розмови';

  @override
  String get chatNoConversationsFiltered => 'Жодна розмова не підходить.';

  @override
  String get chatNoMembers => 'Немає учасників.';

  @override
  String get chatNoMessages => 'Повідомлень ще немає. Напиши перше.';

  @override
  String get chatNoPeople => 'Ще немає нікого, з ким можна спілкуватися.';

  @override
  String get chatNoPeopleFound => 'Нікого не знайдено.';

  @override
  String get chatNoPermission => 'У вас немає дозволу на цю дію. Зверніться до адміністратора.';

  @override
  String get chatNoSmsNumbers => 'Жоден із твоїх номерів ще не приймає SMS.';

  @override
  String get chatNotificationChannel => 'Повідомлення чату';

  @override
  String get chatNotificationReply => 'Відповісти';

  @override
  String get chatNotificationReplyHint => 'Написати відповідь';

  @override
  String get chatNumbersFailed => 'Не вдалося завантажити номери SMS.';

  @override
  String get chatOffline => 'Не в мережі';

  @override
  String get chatOfflineQueued => 'Очікування з\'єднання';

  @override
  String get chatOnline => 'У мережі';

  @override
  String get chatOpen => 'Відкрити';

  @override
  String get chatOpenFile => 'Відкрити файл';

  @override
  String get chatPeopleFailed => 'Не вдалося завантажити список людей.';

  @override
  String chatPersonInfo(String name) {
    return 'Відомості про $name';
  }

  @override
  String get chatPick => 'Виберіть розмову зі списку.';

  @override
  String chatPreviewBy(String name, String text) {
    return '$name: $text';
  }

  @override
  String get chatQuickReplies => 'Швидкі відповіді';

  @override
  String get chatReadOnlyNotice => 'Візьми розмову, щоб відповісти.';

  @override
  String chatRemoveFile(String name) {
    return 'Вилучити $name';
  }

  @override
  String get chatRemoveMember => 'Вилучити';

  @override
  String get chatRemoveMemberText => 'Людина більше не бачитиме групу та її повідомлення.';

  @override
  String chatRemoveMemberTitle(String name) {
    return 'Вилучити $name?';
  }

  @override
  String get chatRename => 'Перейменувати';

  @override
  String get chatRenameTitle => 'Перейменувати групу';

  @override
  String get chatReopen => 'Відкрити знову';

  @override
  String get chatReply => 'Відповісти';

  @override
  String chatReplyingTo(String name) {
    return 'Відповідь для $name';
  }

  @override
  String get chatRetry => 'Спробувати ще раз';

  @override
  String get chatRoleAdmin => 'Адміністратор';

  @override
  String get chatRoleMember => 'Учасник';

  @override
  String get chatRoleOwner => 'Власник';

  @override
  String get chatSaveEdit => 'Зберегти';

  @override
  String get chatSaveFile => 'Зберегти файл';

  @override
  String get chatSearchConversations => 'Шукати розмови';

  @override
  String get chatSearchPeople => 'Шукати людей';

  @override
  String get chatSeen => 'Переглянуто';

  @override
  String get chatSend => 'Надіслати';

  @override
  String get chatSendFailed => 'Не вдалося надіслати повідомлення.';

  @override
  String get chatSending => 'Надсилання';

  @override
  String get chatShowAll => 'Усі';

  @override
  String get chatShowClosed => 'Завершені';

  @override
  String get chatShowExternal => 'Клієнти';

  @override
  String get chatShowLabel => 'Показати';

  @override
  String get chatShowMine => 'Мої';

  @override
  String get chatShowTeam => 'Команда';

  @override
  String get chatShowWaiting => 'Очікують';

  @override
  String get chatSignedOut => 'Увійдіть знову, щоб читати й надсилати повідомлення.';

  @override
  String get chatSmsFirstMessage => 'Перше повідомлення';

  @override
  String get chatSmsFrom => 'Надіслати з';

  @override
  String get chatSmsTo => 'На номер';

  @override
  String get chatSmsToHint => 'Як набираєш на телефоні, наприклад 030 23125821.';

  @override
  String chatSmsVia(String number) {
    return 'SMS на $number';
  }

  @override
  String get chatSomeone => 'Хтось';

  @override
  String get chatStart => 'Почати';

  @override
  String get chatStartFailed => 'Не вдалося розпочати розмову.';

  @override
  String get chatStateActive => 'Взято';

  @override
  String get chatStateClosed => 'Завершено';

  @override
  String get chatStateWaiting => 'Очікує';

  @override
  String chatSystemClosed(String name) {
    return '$name позначив розмову як завершену.';
  }

  @override
  String chatSystemClosedIdle(String days) {
    return 'Закрито після $days днів без повідомлень.';
  }

  @override
  String chatSystemContactOptedIn(String name) {
    return '$name знову хоче отримувати повідомлення.';
  }

  @override
  String chatSystemContactOptedOut(String name) {
    return '$name попросив більше не надсилати повідомлень.';
  }

  @override
  String chatSystemGroupCreated(String name, String title) {
    return '$name створив групу $title.';
  }

  @override
  String chatSystemGroupRenamed(String name, String title) {
    return '$name перейменував групу на $title.';
  }

  @override
  String chatSystemMemberAdded(String member, String name) {
    return '$name додав $member.';
  }

  @override
  String chatSystemMemberLeft(String name) {
    return '$name вийшов із групи.';
  }

  @override
  String chatSystemMemberRemoved(String member, String name) {
    return '$name вилучив $member.';
  }

  @override
  String chatSystemMemberRoleAdmin(String member, String name) {
    return '$name зробив $member адміністратором.';
  }

  @override
  String chatSystemMemberRoleMember(String member, String name) {
    return '$name зробив $member учасником.';
  }

  @override
  String chatSystemMemberRoleOwner(String member, String name) {
    return '$name передав групу $member.';
  }

  @override
  String chatSystemReopened(String name) {
    return '$name знову відкрив розмову.';
  }

  @override
  String chatSystemTaken(String name) {
    return '$name узяв розмову.';
  }

  @override
  String chatSystemTransferredToDestination(String name, String to) {
    return '$name повернув розмову до $to.';
  }

  @override
  String chatSystemTransferredToPerson(String name, String to) {
    return '$name передав розмову $to.';
  }

  @override
  String chatTabUnread(String count, String label) {
    return '$label ($count)';
  }

  @override
  String get chatTake => 'Взяти';

  @override
  String get chatTakePhoto => 'Зробити фото';

  @override
  String chatTakenBy(String name) {
    return 'у $name';
  }

  @override
  String chatTooLong(String max) {
    return 'Повідомлення довше за $max символів.';
  }

  @override
  String get chatTranscriptHint => 'Залиш порожнім, щоб не надсилати листа.';

  @override
  String get chatTranscriptTo => 'Надіслати стенограму листом на';

  @override
  String get chatTransfer => 'Передати';

  @override
  String chatTransferBack(String name) {
    return 'Назад до $name, де її забере перший, хто відповість';
  }

  @override
  String get chatTransferFailed => 'Не вдалося передати розмову.';

  @override
  String chatTransferTitle(String title) {
    return 'Передати $title';
  }

  @override
  String chatTypingMany(String count) {
    return 'Друкують: $count';
  }

  @override
  String chatTypingOne(String name) {
    return '$name друкує.';
  }

  @override
  String get chatUnmute => 'Увімкнути звук';

  @override
  String get chatUploadFailed => 'Не вдалося завантажити файл.';

  @override
  String chatUploading(String percent) {
    return 'Завантаження, $percent%';
  }

  @override
  String get chatWriteMessage => 'Написати повідомлення';

  @override
  String get chatYou => 'Ви';

  @override
  String chatYouNamed(String name) {
    return '$name (ти)';
  }

  @override
  String get close => 'Закрити';

  @override
  String get commonBack => 'Назад';

  @override
  String get commonContinue => 'Далі';

  @override
  String get commonDone => 'Готово';

  @override
  String get commonNobodyMatches => 'Нікого не знайдено.';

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
