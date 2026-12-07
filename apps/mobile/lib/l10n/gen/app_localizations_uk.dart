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
  String get callWeakDelay => 'Слабке з’єднання: ваш голос надходить із запізненням';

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
  String get contactKindFax => 'Факс';

  @override
  String get contactKindHome => 'Домашній';

  @override
  String get contactKindMobile => 'Мобільний';

  @override
  String get contactKindOther => 'Інший';

  @override
  String get contactKindWork => 'Робочий';

  @override
  String get decline => 'Відхилити';

  @override
  String get deleteLabel => 'Видалити';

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
  String get readOnlyPage => 'Ви можете переглядати цю сторінку, але не змінювати її.';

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
  String get refresh => 'Оновити';

  @override
  String get retry => 'Повторити';

  @override
  String get save => 'Зберегти';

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
  String get speechMakeTranscript => 'Транскрибувати';

  @override
  String get speechMakeTranscriptAgain => 'Транскрибувати знову';

  @override
  String get speechSummaryPending => 'Підсумок пишеться.';

  @override
  String get speechSummaryTitle => 'Підсумок';

  @override
  String speechTranscriptFailed(String reason) {
    return 'Немає транскрипції: $reason';
  }

  @override
  String get speechTranscriptPending => 'Транскрипція створюється.';

  @override
  String get speechTranscriptSilent => 'Ніхто нічого не сказав.';

  @override
  String get speechTranscriptTitle => 'Транскрипція';

  @override
  String get statusActive => 'Активний';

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
  String get stop => 'Зупинити';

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
  String teamQueueNoneWaiting(String state) {
    return '$state, ніхто не чекає';
  }

  @override
  String teamQueueWaiting(String count, String state) {
    return '$state, $count очікує';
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
  String get today => 'Сьогодні';

  @override
  String get undo => 'Скасувати';

  @override
  String get username => 'Ім\'я користувача';

  @override
  String get voicemailAccessDenied => 'Ти не маєш дозволу переглядати або змінювати цю скриньку.';

  @override
  String get voicemailActionFailed => 'Не вдалося. Спробуй ще раз.';

  @override
  String get voicemailActiveGreeting => 'Активне привітання';

  @override
  String get voicemailAudioFailed => 'Не вдалося відтворити запис. Спробуй ще раз.';

  @override
  String get voicemailAudioOutput => 'Аудіовихід';

  @override
  String voicemailAudioOutputCurrent(String output) {
    return 'Аудіовихід: $output';
  }

  @override
  String get voicemailBluetooth => 'Bluetooth';

  @override
  String get voicemailBoxOff => 'Вимкнено: абоненти не можуть залишати повідомлення';

  @override
  String get voicemailBoxPicker => 'Скринька';

  @override
  String get voicemailCallBack => 'Передзвонити';

  @override
  String get voicemailChatUnavailable => 'Не вдалося відкрити чат із цим колегою.';

  @override
  String get voicemailColCaller => 'Абонент';

  @override
  String get voicemailColLength => 'Тривалість';

  @override
  String get voicemailColReceived => 'Отримано';

  @override
  String get voicemailDelete => 'Видалити повідомлення';

  @override
  String get voicemailDeletedDone => 'Повідомлення видалено.';

  @override
  String get voicemailDeliveryAttach => 'Лист із записом';

  @override
  String get voicemailDeliveryAttachDelete => 'Лист із записом, потім видалити його';

  @override
  String get voicemailDeliveryNone => 'Без листа';

  @override
  String get voicemailDeliveryNotify => 'Лист із посиланням';

  @override
  String get voicemailEarpiece => 'Слухавка';

  @override
  String get voicemailEmptyFiltered => 'Жодне повідомлення не відповідає фільтру.';

  @override
  String get voicemailEmptyText => 'Тут з’являються повідомлення для тебе та скриньки, які ти можеш слухати.';

  @override
  String get voicemailEmptyTitle => 'Немає повідомлень';

  @override
  String get voicemailFilterAll => 'Усі';

  @override
  String get voicemailFilterHeard => 'Прослухані';

  @override
  String get voicemailFilterNew => 'Нові';

  @override
  String get voicemailForward => 'Переслати';

  @override
  String get voicemailForwardHint => 'Скринька отримує копію; ця зберігає повідомлення.';

  @override
  String get voicemailForwardPick => 'Вибери скриньку';

  @override
  String get voicemailForwardTitle => 'Переслати повідомлення';

  @override
  String voicemailForwardedDone(String box) {
    return 'Копію надіслано до $box.';
  }

  @override
  String get voicemailGreetingBusy => 'На дзвінку';

  @override
  String get voicemailGreetingBusyHint => 'Звучить, поки ти на іншому дзвінку.';

  @override
  String get voicemailGreetingByPhone => 'Записано телефоном';

  @override
  String get voicemailGreetingDefault => 'Стандартне оголошення';

  @override
  String get voicemailGreetingDelete => 'Видалити привітання';

  @override
  String voicemailGreetingDeleteConfirm(String greeting) {
    return 'Видалити привітання $greeting? Знову звучатиме стандартне оголошення.';
  }

  @override
  String get voicemailGreetingDeleteTitle => 'Видалити це привітання?';

  @override
  String voicemailGreetingDeleted(String greeting) {
    return 'Привітання $greeting видалено.';
  }

  @override
  String get voicemailGreetingName => 'Твоє ім\'я';

  @override
  String get voicemailGreetingNameHint => 'Звучить у стандартному оголошенні замість номера.';

  @override
  String get voicemailGreetingTemporary => 'Тимчасове';

  @override
  String get voicemailGreetingTemporaryHint => 'Звучить замість інших, поки увімкнене, наприклад у відпустці.';

  @override
  String get voicemailGreetingUnavailable => 'Недоступний';

  @override
  String get voicemailGreetingUnavailableHint => 'Звучить, коли ніхто не відповідає або жоден телефон не в мережі.';

  @override
  String voicemailGreetingUploaded(String greeting) {
    return 'Привітання $greeting збережено.';
  }

  @override
  String get voicemailGreetingUploadedState => 'Завантажено';

  @override
  String get voicemailGreetingsFailed => 'Не вдалося завантажити привітання.';

  @override
  String get voicemailGreetingsIntro =>
      'Абоненти чують привітання перед сигналом. Без власного звучить стандартне оголошення.';

  @override
  String get voicemailGroupAdmin => 'Скринька';

  @override
  String get voicemailGroupMenu => 'Меню доступу';

  @override
  String get voicemailGroupMenuDesc => 'Набери *97 на телефоні або зателефонуй ззовні і введи скриньку та її PIN.';

  @override
  String get voicemailGroupTemporary => 'Тимчасове привітання';

  @override
  String get voicemailHeadphones => 'Навушники';

  @override
  String get voicemailLanguageDe => 'Німецька';

  @override
  String get voicemailLanguageDefault => 'Як у відділу';

  @override
  String get voicemailLanguageEn => 'Англійська';

  @override
  String get voicemailListFailed => 'Не вдалося завантажити повідомлення.';

  @override
  String get voicemailListen => 'Прослухати';

  @override
  String get voicemailLoadFailed => 'Не вдалося завантажити твої скриньки.';

  @override
  String get voicemailLoadMore => 'Показати ще';

  @override
  String get voicemailLockedUntil => 'Заблоковано після неправильних PIN до';

  @override
  String get voicemailMailAddressInvalid => 'Введи дійсну адресу електронної пошти або залиш поле порожнім.';

  @override
  String get voicemailMarkHeard => 'Позначити як прослухане';

  @override
  String get voicemailMarkNew => 'Позначити як нове';

  @override
  String get voicemailMicDeniedText =>
      'NeoPBX потрібен мікрофон для запису привітання. Увімкни мікрофон для NeoPBX у налаштуваннях телефону й спробуй ще раз.';

  @override
  String voicemailNewCount(String count) {
    return '$count нових';
  }

  @override
  String get voicemailNoBox => 'Твій обліковий запис не має внутрішньої лінії, тому не має скриньки.';

  @override
  String get voicemailNoForwardTargets => 'Немає іншої скриньки, доступної для пересилання.';

  @override
  String get voicemailPause => 'Пауза';

  @override
  String get voicemailPinAgain => 'Той самий PIN ще раз';

  @override
  String get voicemailPinChange => 'Змінити PIN…';

  @override
  String get voicemailPinChoose => 'Вибрати PIN…';

  @override
  String get voicemailPinInvalid => 'Введи від 4 до 12 цифр.';

  @override
  String get voicemailPinMismatch => 'Два PIN не збігаються.';

  @override
  String get voicemailPinNew => 'Новий PIN';

  @override
  String get voicemailPinRules =>
      'Лише цифри, щонайменше чотири. Повторювані цифри, послідовності на зразок 1234 і номер внутрішньої лінії відхиляються.';

  @override
  String get voicemailPinSave => 'Зберегти PIN';

  @override
  String get voicemailPinSaved => 'PIN збережено.';

  @override
  String get voicemailPinSetHelp => 'Скринька має PIN.';

  @override
  String get voicemailPinUnsetHelp => 'Без PIN скринька відкривається лише з її власних телефонів.';

  @override
  String get voicemailPlay => 'Відтворити';

  @override
  String voicemailPlaybackSpeed(String speed) {
    return 'Швидкість відтворення: $speed';
  }

  @override
  String get voicemailRecordAgain => 'Записати ще раз';

  @override
  String voicemailRecordGreeting(String greeting) {
    return 'Записати $greeting';
  }

  @override
  String get voicemailRecording => 'Запис';

  @override
  String get voicemailScrubPosition => 'Позиція в повідомленні';

  @override
  String get voicemailSelectMessage => 'Вибери повідомлення, щоб прослухати його й прочитати розшифрування.';

  @override
  String get voicemailSetDelivery => 'Лист про нові повідомлення';

  @override
  String get voicemailSetDeliveryHelp => 'Надходить на адресу нижче, інакше на адресу облікового запису.';

  @override
  String get voicemailSetEnabled => 'Абоненти можуть залишати повідомлення';

  @override
  String get voicemailSetEnabledHelp =>
      'Вимкнено: ніхто не потрапляє до скриньки, а індикатор повідомлень не світиться.';

  @override
  String get voicemailSetLanguage => 'Мова оголошень';

  @override
  String get voicemailSetLanguageHelp => 'Що чують абоненти і меню доступу.';

  @override
  String get voicemailSetLocked => 'Блокування';

  @override
  String get voicemailSetMailAddress => 'Адреса пошти';

  @override
  String get voicemailSetMailAddressHelp => 'Порожньо: адреса твого облікового запису.';

  @override
  String get voicemailSetPin => 'PIN';

  @override
  String get voicemailSetPlayCallerId => 'Казати перед повідомленням, хто дзвонив';

  @override
  String get voicemailSetPlayReceivedAt => 'Казати, коли надійшло повідомлення';

  @override
  String get voicemailSetSkipPin => 'Без PIN з моїх телефонів';

  @override
  String get voicemailSetSkipPinHelp => '*97 на одному з твоїх пристроїв одразу відкриває скриньку.';

  @override
  String get voicemailSetTakeUnanswered => 'Приймати дзвінки без відповіді';

  @override
  String get voicemailSetTakeUnansweredHelp =>
      'Коли жодне правило переадресації не бере дзвінок без відповіді, зайнятий або без телефону, він потрапляє сюди.';

  @override
  String get voicemailSetTemporary => 'Відтворювати тимчасове привітання';

  @override
  String get voicemailSetTemporaryHelp => 'Абоненти чують його замість інших привітань.';

  @override
  String get voicemailSetTemporaryMissing => 'Спершу запиши або завантаж тимчасове привітання.';

  @override
  String get voicemailSettingsSaved => 'Налаштування скриньки збережено.';

  @override
  String get voicemailStateHeard => 'Прослухане';

  @override
  String get voicemailStateNew => 'Нове';

  @override
  String get voicemailTabGreetings => 'Привітання';

  @override
  String voicemailTabNewLabel(String count) {
    return 'Голосова пошта, $count нових';
  }

  @override
  String get voicemailTabSettings => 'Налаштування';

  @override
  String get voicemailUnknownCaller => 'Невідомий абонент';

  @override
  String get voicemailUnlock => 'Зняти блокування';

  @override
  String get voicemailUnlocked => 'Блокування знято.';

  @override
  String get yesterday => 'Учора';
}
