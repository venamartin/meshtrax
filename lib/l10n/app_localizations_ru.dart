// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get tray_photo => 'Фото';

  @override
  String get photo_settingsTitle => 'Фото';

  @override
  String photo_enableHint(String size) {
    return 'Отправка и просмотр фото по радио. Нужна модель для фото ($size) на этом телефоне.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Фото в $channel';
  }

  @override
  String get photo_squareIntro =>
      'Выберите фото, затем — квадрат для отправки.';

  @override
  String get photo_takePhoto => 'Сделать фото';

  @override
  String get photo_choosePhoto => 'Выбрать фото';

  @override
  String get photo_chooseAnother => 'Выбрать другое фото';

  @override
  String get photo_cropHint =>
      'Сдвигайте и масштабируйте, пока главное не заполнит квадрат.';

  @override
  String get photo_preview => 'Предпросмотр';

  @override
  String get photo_changeCrop => 'Изменить обрезку';

  @override
  String get photo_checkingAndCoding => 'Проверка и кодирование фото…';

  @override
  String get photo_modelMissing =>
      'Модели для фото нет на этом устройстве. Чтобы скачать её, включите «Фото» в разделе «Настройки приложения» → «Обмен сообщениями».';

  @override
  String get photo_previewNoMemory =>
      'Здесь не хватает памяти, чтобы показать, что увидят другие. Отправить фото всё равно можно.';

  @override
  String get photo_rebuildingPreview =>
      'Воссоздаём то, что увидят другие… около 20 секунд';

  @override
  String photo_prepareFailed(String error) {
    return 'Не удалось подготовить фото: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Это фото нельзя отправить: его не пропустила проверка безопасности.';

  @override
  String get photo_tagTitle => 'Тег (необязательно)';

  @override
  String get photo_blurFaces => 'Размыть лица';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лица размыто',
      many: '$count лиц размыто',
      few: '$count лица размыты',
      one: '$count лицо размыто',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count лица закрыто серым: с размытием фото не прошло проверку безопасности',
      many:
          '$count лиц закрыто серым: с размытием фото не прошло проверку безопасности',
      few:
          '$count лица закрыты серым: с размытием фото не прошло проверку безопасности',
      one:
          '$count лицо закрыто серым: с размытием фото не прошло проверку безопасности',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Добавить местоположение';

  @override
  String get photo_noPosition => 'У вашего радио нет местоположения';

  @override
  String get photo_distance10km => '10 km';

  @override
  String get photo_distance600m => '600 m';

  @override
  String get photo_distance40m => '40 m';

  @override
  String get photo_distance2m => '2 m';

  @override
  String photo_positionAt(String position, String distance) {
    return '$position, точность около $distance';
  }

  @override
  String get photo_zeroHop => 'Нулевой хоп';

  @override
  String get photo_subjectOnly => 'Только объект';

  @override
  String get photo_autoCrop => 'Автообрезка';

  @override
  String get photo_tapWhatMatters =>
      'Нажмите на главное. Нажимайте на другие предметы, чтобы добавить их.';

  @override
  String get photo_outlining => 'Выделение контура…';

  @override
  String get photo_clearTaps => 'Очистить';

  @override
  String get photo_nothingThere =>
      'Там нечего выделить. Нажмите на середину предмета.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Для этого канала выбрано «Только рядом»';

  @override
  String get photo_repairPacket => 'Пакет для восстановления';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      many: '$packets пакетов',
      few: '$packets пакета',
      one: '$packets пакет',
    );
    return '$_temp0 · отправка займёт около $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds с';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'На частотах MeshCore радио отправляет через репитеры одно фото раз в $gap мин. Следующее через репитеры можно отправить через $minutes мин, а с нулевым хопом — прямо сейчас.';
  }

  @override
  String get photo_send => 'Отправить';

  @override
  String get photo_sending => 'Отправка…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Пакет $sent из $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Пакет $sent из $total (для восстановления)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Пакет $sent из $total повторно';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Пакет $sent из $total: спрашиваем наблюдателей';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Пакет $sent из $total: ждём репитер, который слышит это радио';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Следующее фото через репитеры — через $minutes мин';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'На частотах MeshCore фото делят эфир со всеми: после фото через репитеры (пакетов: $packets) следующее ждёт $gap мин. Фото с нулевым хопом доходит только до радио рядом с вами и может уйти сейчас.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'После вашего фото через репитеры нужно подождать';

  @override
  String photo_getPhotosHint(String size) {
    return 'Чтобы увидеть его, этому телефону нужна модель для фото: $size.';
  }

  @override
  String get photo_photosOffHint => 'Фото на этом телефоне выключены.';

  @override
  String get photo_getPhotos => 'Включить фото';

  @override
  String get photo_noPhotos => 'No photos';

  @override
  String get photo_noPhotosDone =>
      'Photos from others are hidden. Change it in App settings, Messaging.';

  @override
  String get photo_hideOthers => 'Hide photos from others';

  @override
  String get photo_hideOthersHint =>
      'Chats show nothing when someone sends a photo.';

  @override
  String get photo_getPhotosTitle => 'Включить фото?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax скачает модель для фото ($size), чтобы показывать полученные фото. Не закрывайте MeshTrax до конца загрузки; она также видна в разделе «Настройки приложения» → «Обмен сообщениями» → «Фото».';
  }

  @override
  String get photo_getPhotosWifi => 'Загрузка ждёт Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got из $total пакетов';
  }

  @override
  String photo_receivingLost(int lost) {
    return '$lost потеряно';
  }

  @override
  String get photo_askForRest => 'Запросить остальное';

  @override
  String photo_askIn(String time) {
    return 'Запросить через $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Запрошено $count пакета',
      many: 'Запрошено $count пакетов',
      few: 'Запрошено $count пакета',
      one: 'Запрошен $count пакет',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Запрос…';

  @override
  String get photo_othersAsked => 'Кто-то уже запросил; ждём';

  @override
  String get photo_askFailed => 'Не удалось запросить остальное';

  @override
  String get photo_waitingToSend => 'Ждёт отправки';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Отправлено · репитеры передали дальше пакетов: $heard из $total';
  }

  @override
  String get photo_stopSending => 'Остановить отправку';

  @override
  String get photo_sendStopped => 'Остановлено';

  @override
  String photo_notSent(String error) {
    return 'Не отправлено: $error';
  }

  @override
  String get photo_errorNotConnected => 'нет подключения к радио';

  @override
  String get photo_errorNoAnswer => 'радио не ответило';

  @override
  String get photo_errorUnheard => 'ни один репитер не услышал это радио';

  @override
  String photo_errorRefused(int code) {
    return 'радио отклонило пакет (ошибка $code)';
  }

  @override
  String get photo_confirmTitle => 'Отправить фото';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Фото в $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Большинство здесь его не увидит: фото показывает только MeshTrax.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    String _temp0 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages текстового сообщения',
      many: '$messages текстовых сообщений',
      few: '$messages текстовых сообщения',
      one: '$messages текстовое сообщение',
    );
    return 'Это фото занимает в эфире $airtime — столько же, сколько $_temp0.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Каждый репитер, который передаёт его дальше, снова отправляет его целиком — на частоте, общей для всех вокруг вас.';

  @override
  String get photo_openChannelBetter =>
      'Лучше: нулевой хоп, когда люди рядом, или приватный канал с теми, кто хочет получать фото. Обрезайте плотнее: чем проще картинка, тем меньше пакетов.';

  @override
  String get photo_dontShowAgain => 'Больше не показывать';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      many: '$packets пакетов',
      few: '$packets пакета',
      one: '$packets пакет',
    );
    String _temp1 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages текстового сообщения',
      many: '$messages текстовых сообщений',
      few: '$messages текстовых сообщения',
      one: '$messages текстовое сообщение',
    );
    return '$_temp0, $airtime в эфире: столько же, сколько $_temp1.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Его увидит любой в $channel, кто пользуется MeshTrax. Другие приложения фото не показывают.';
  }

  @override
  String get photo_confirmFlood =>
      'Каждый репитер, который его услышит, отправит его снова.';

  @override
  String get photo_confirmZeroHop =>
      'Нулевой хоп: его получат только радио в прямой досягаемости.';

  @override
  String get photo_label => 'Воссоздано ИИ';

  @override
  String get photo_tapToView => 'Нажмите, чтобы посмотреть';

  @override
  String get photo_enhance => 'Улучшить 4×';

  @override
  String get photo_enhancing => 'Улучшение…';

  @override
  String get photo_save => 'Сохранить';

  @override
  String get photo_saved => 'Сохранено в ваших фото';

  @override
  String get photo_saveFailed => 'Не удалось сохранить фото.';

  @override
  String get photo_details => 'Об этом фото';

  @override
  String photo_caption(int bytes) {
    return 'Воссоздано ИИ-моделью из $bytes байт. Мелкие детали сгенерированы, а не переданы: знаки и надписи не доходят. Это не свидетельство того, что там было.';
  }

  @override
  String get photo_enlargedNote =>
      'Улучшено 4× на этом телефоне: мелкие детали могут быть додуманы.';

  @override
  String get photo_enlargeNoMemory =>
      'Сейчас не хватает свободной памяти, чтобы увеличить фото. Закройте другие приложения и попробуйте снова.';

  @override
  String get photo_enlargeFlagged =>
      'Увеличенное изображение не прошло проверку безопасности, поэтому не показано.';

  @override
  String get photo_enlargeFailed => 'Не удалось увеличить фото.';

  @override
  String get photo_enlargeAutomatically => 'Автоматически увеличивать фото';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Выкл.: чтобы увеличить фото 4×, нажмите на него в полноэкранном режиме. Вкл.: оно увеличивается при открытии.';

  @override
  String get photo_liftWaits => 'Экстренно: без ожидания между фото';

  @override
  String get photo_liftWaitsHint =>
      'В течение часа ваши фото идут через репитеры без ожидания после предыдущего. Затем ожидание вернётся.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Включено: ещё $minutes мин, затем ожидание вернётся';
  }

  @override
  String get photo_liftWaitsTitle => 'Отменить ожидание между фото?';

  @override
  String get photo_liftWaitsBody =>
      'На частотах MeshCore фото делят эфир со всеми, а ожидание между ними оставляет его свободным для сообщений. Отменяйте его только в экстренной ситуации: в течение следующего часа ваши фото будут идти через репитеры без ожидания. Затем ожидание вернётся.';

  @override
  String get photo_liftWaitsOn => 'Включить';

  @override
  String get photo_rebuilding => 'Воссоздание… около 20 с';

  @override
  String get photo_hiddenFlagged =>
      'Изображение скрыто: помечено как неприемлемое';

  @override
  String get photo_hiddenReported => 'Фото скрыто: вы пожаловались на него';

  @override
  String get photo_noMemory =>
      'Сейчас не хватает памяти, чтобы воссоздать это фото. Закройте другие приложения или перезапустите MeshTrax, затем попробуйте снова.';

  @override
  String get photo_rebuildFailed => 'Не удалось воссоздать это фото.';

  @override
  String get photo_report => 'Пожаловаться';

  @override
  String photo_block(String name) {
    return 'Заблокировать $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Заблокировано: $name';
  }

  @override
  String get photo_reportTitle => 'Пожаловаться на это фото';

  @override
  String get photo_reportBody =>
      'Фото сразу и навсегда скрывается на этом телефоне, а жалоба уходит разработчику MeshTrax из приложения — сейчас или когда появится интернет. Больше ничего с вашего телефона не отправляется.';

  @override
  String get photo_reportInclude => 'Приложить фото';

  @override
  String get photo_reportIncludeHint =>
      'Его код — несколько сотен байт, из которых фото можно воссоздать. Не само изображение.';

  @override
  String get photo_reportReason => 'Что не так? (необязательно)';

  @override
  String get photo_reportedSent => 'Фото скрыто, жалоба отправлена. Спасибо.';

  @override
  String get photo_reportedQueued =>
      'Фото скрыто. Жалоба будет отправлена, когда появится интернет.';

  @override
  String photo_reportPending(String name) {
    return 'Жалоба на фото: $name';
  }

  @override
  String get photo_reportPendingHint => 'Ждёт интернета для отправки';

  @override
  String get photo_reportStillWaiting =>
      'Интернета всё ещё нет. Жалоба будет отправлена позже.';

  @override
  String get photo_autoRebuild => 'Автоматически воссоздавать полученные фото';

  @override
  String get photo_autoRebuildHint =>
      'Выкл.: нажмите на фото, чтобы воссоздать его. Вкл.: каждое фото воссоздаётся, как только приходит, пока MeshTrax открыт и телефону хватает памяти.';

  @override
  String get photo_modelTitle => 'Модель для фото';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done из $total';
  }

  @override
  String get photo_modelChecking => 'Проверка загрузки…';

  @override
  String get photo_modelRetrying => 'Повтор…';

  @override
  String get photo_modelPaused => 'Приостановлено';

  @override
  String get photo_modelWaitingWifi => 'Ожидание: загрузки ждут Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Ожидание…';

  @override
  String photo_modelInstalled(String size) {
    return 'На этом устройстве ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Ошибка загрузки: $error';
  }

  @override
  String get photo_modelNoReason => 'причина не указана';

  @override
  String photo_modelNeeded(String size) {
    return 'Нужна, чтобы отправлять и воссоздавать фото: $size';
  }

  @override
  String get photo_keepOpen =>
      'Не закрывайте MeshTrax, пока загрузка не завершится. Прогресс также виден в разделе «Офлайн-карты».';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Лицензии';
  }

  @override
  String get photo_cancelDownload => 'Отменить загрузку';

  @override
  String get photo_downloadModel => 'Скачать модель для фото';

  @override
  String get photo_tryAgain => 'Попробовать снова';

  @override
  String get photo_deleteModel => 'Удалить модель для фото';

  @override
  String get photo_downloadLicences => 'Скачать тексты лицензий';

  @override
  String get photo_deleteModelTitle => 'Удалить модель для фото?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Пока модель не будет скачана снова ($size), фото нельзя будет отправлять и воссоздавать.';
  }

  @override
  String get photo_keep => 'Оставить';

  @override
  String photo_downloadName(int index, int count) {
    return 'Модель для фото ($index из $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Лицензия модели для фото ($index из $count)';
  }

  @override
  String get photo_licencesTitle => 'Лицензии модели для фото';

  @override
  String get photo_licencesIntro =>
      'Модель, которая воссоздаёт фото, построена на SD-Turbo от Stability AI, с кодеком изображений AEIC и декодером AdcSR; проверка безопасности использует классификатор изображений на основе SwiftFormer. Здесь — уведомление и лицензии, которые к ним прилагаются.';

  @override
  String get photo_licencesMissing =>
      'Тексты лицензий скачиваются вместе с моделью для фото.';

  @override
  String photo_message(String id) {
    return '📷 Фото $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Фото $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Фото $id неполное: $got из $total пакетов';
  }

  @override
  String get photo_incompleteTitle => 'Неполное фото';

  @override
  String photo_unreadable(String id) {
    return '📷 Фото $id не удалось прочитать';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Для фото $id нужна более новая версия MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Узел $id';
  }

  @override
  String get photo_chatPhoto => '📷 Фото';

  @override
  String get photo_cameraDenied =>
      'MeshTrax не может использовать камеру. Разрешить доступ можно в настройках телефона.';

  @override
  String photo_pickFailed(String error) {
    return 'Нет фото: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Чаты';

  @override
  String get chats_title => 'Чаты';

  @override
  String get newChat_title => 'Выберите контакт';

  @override
  String newChat_contactCount(int count) {
    return 'Контактов: $count';
  }

  @override
  String get newChat_myContacts => 'Мои контакты';

  @override
  String get newChat_discovered => 'Обнаруженные';

  @override
  String get repeaters_title => 'Управление репитерами';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count репитера',
      many: '$count репитеров',
      few: '$count репитера',
      one: '$count репитер',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count репитера',
      many: '$count репитеров',
      few: '$count репитеров',
      one: '$count репитера',
    );
    return '$shown из $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Удалить репитеры';

  @override
  String get repeaters_olderThan => 'Старше';

  @override
  String get repeaters_anyAge => 'Любой давности';

  @override
  String repeaters_age(int hours, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days дня',
      many: '$days дней',
      few: '$days дня',
      one: '$days день',
    );
    return '$hours ч ($_temp0)';
  }

  @override
  String get repeaters_favoritesKept => 'Избранные сохраняются.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count репитера',
      many: 'Удалено $count репитеров',
      few: 'Удалено $count репитера',
      one: 'Удалён $count репитер',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Контакты';

  @override
  String get nav_channels => 'Каналы';

  @override
  String get nav_map => 'Карта';

  @override
  String get common_cancel => 'Отмена';

  @override
  String get common_syncing_device_info => 'Чтение данных устройства...';

  @override
  String get common_syncing_contacts => 'Чтение контактов...';

  @override
  String get common_syncing_channels => 'Чтение каналов...';

  @override
  String get common_syncing_messages => 'Чтение сообщений...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'ЭКСПЕРИМЕНТ';

  @override
  String get common_connect => 'Коннект';

  @override
  String get common_unknownDevice => 'Неизвестное устройство';

  @override
  String get common_save => 'Сохранить';

  @override
  String get common_delete => 'Удалить';

  @override
  String get common_deleteAll => 'Удалить все';

  @override
  String get common_close => 'Закрыть';

  @override
  String get common_edit => 'Изменить';

  @override
  String get common_add => 'Добавить';

  @override
  String get common_settings => 'Настройки';

  @override
  String get common_disconnect => 'Отключить';

  @override
  String get common_connected => 'Подключено';

  @override
  String get common_disconnected => 'Отключено';

  @override
  String get common_connectionLost => 'Соединение потеряно. Переподключение...';

  @override
  String get common_reconnecting => 'Переподключение...';

  @override
  String get common_create => 'Создать';

  @override
  String get common_continue => 'Продолжить';

  @override
  String get common_share => 'Поделиться';

  @override
  String get common_copy => 'Копировать';

  @override
  String get common_retry => 'Повторить';

  @override
  String get common_hide => 'Скрыть';

  @override
  String get common_remove => 'Убрать';

  @override
  String get common_enable => 'Включить';

  @override
  String get common_disable => 'Выключить';

  @override
  String get common_reboot => 'Перезагрузить';

  @override
  String get common_loading => 'Загрузка...';

  @override
  String get common_notAvailable => '—';

  @override
  String common_voltageValue(String volts) {
    return '$volts В';
  }

  @override
  String common_percentValue(int percent) {
    return '$percent%';
  }

  @override
  String get scanner_title => 'MeshTrax';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'Установить соединение по протоколу TCP';

  @override
  String get tcpHostLabel => 'IP-адрес';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Порт';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Введите адрес и подключитесь.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Подключение к $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Необходимо указать IP-адрес.';

  @override
  String get tcpErrorPortInvalid =>
      'Порт должен находиться в диапазоне от 1 до 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Протокол TCP не поддерживается на этой платформе.';

  @override
  String get tcpErrorTimedOut => 'Соединение TCP не удалось установить.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Не удалось установить соединение TCP: $error';
  }

  @override
  String get usbScreenTitle => 'Подключение через USB';

  @override
  String get usbScreenSubtitle =>
      'Выберите обнаруженное устройство с последовательным интерфейсом и подключите его напрямую к вашему узлу MeshCore.';

  @override
  String get usbScreenStatus => 'Выберите USB-устройство';

  @override
  String get usbScreenNote =>
      'USB-серийный порт активен на поддерживаемых устройствах Android и на настольных платформах.';

  @override
  String get usbScreenEmptyState =>
      'Не обнаружено устройств USB. Подключите одно из них и обновите список.';

  @override
  String get usbErrorPermissionDenied =>
      'Запрос на доступ через USB был отклонен.';

  @override
  String get usbErrorDeviceMissing =>
      'Выбранное USB-устройство больше недоступно.';

  @override
  String get usbErrorInvalidPort => 'Выберите действительное USB-устройство.';

  @override
  String get usbErrorBusy =>
      'Еще одно запрошенное соединение через USB уже находится в процессе.';

  @override
  String get usbErrorNotConnected => 'Ни одно USB-устройство не подключено.';

  @override
  String get usbErrorOpenFailed =>
      'Не удалось открыть выбранное USB-устройство.';

  @override
  String get usbErrorConnectFailed =>
      'Не удалось установить соединение с выбранным USB-устройством.';

  @override
  String get usbErrorUnsupported =>
      'Поддержка последовательного USB отсутствует на данной платформе.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'В этой сборке нет библиотеки USB serial, поэтому USB-устройства нельзя открыть. Переустановите MeshTrax или сообщите, что эта сборка неисправна.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Этот браузер не поддерживает Web Serial. Используйте Chrome или Edge по HTTPS (или localhost).';

  @override
  String get usbErrorAlreadyActive => 'USB-соединение уже установлено.';

  @override
  String get usbErrorNoDeviceSelected =>
      'Не было выбрано ни одно устройство USB.';

  @override
  String get usbErrorPortClosed => 'USB-соединение не установлено.';

  @override
  String get usbErrorConnectTimedOut =>
      'Соединение не установлено. Убедитесь, что устройство имеет установленное программное обеспечение USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Последовательное USB-устройство';

  @override
  String get usbStatus_notConnected => 'Выберите USB-устройство';

  @override
  String get usbStatus_connecting => 'Подключение к USB-устройству...';

  @override
  String get usbStatus_searching => 'Поиск USB-устройств...';

  @override
  String usbConnectionFailed(String error) {
    return 'Не удалось установить соединение через USB: $error';
  }

  @override
  String get scanner_scanning => 'Поиск устройств...';

  @override
  String get scanner_connecting => 'Подключение...';

  @override
  String get scanner_disconnecting => 'Отключение...';

  @override
  String get scanner_notConnected => 'Не подключено';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Подключено к $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Показать все Bluetooth-устройства';

  @override
  String get scanner_showMeshCoreOnly => 'Только радио MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'Радио не отвечает. Возможно, нужно сопряжение: откройте настройки Bluetooth, добавьте радио и введите его PIN, затем попробуйте снова.';

  @override
  String get scanner_pairingFailed =>
      'Сопряжение Bluetooth отменено или не удалось. Убедитесь, что к радио больше ничего не подключено (например, ваш телефон), затем попробуйте снова и введите его PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Подключение не удалось: $error';
  }

  @override
  String get scanner_stop => 'Стоп';

  @override
  String get scanner_scan => 'Сканирование';

  @override
  String get scanner_scanFromImage => 'Сканировать из изображения';

  @override
  String get scanner_noQrFoundInImage =>
      'На изображении нет подходящего QR-кода';

  @override
  String get scanner_bluetoothOff => 'Bluetooth выключен';

  @override
  String get scanner_bluetoothOffMessage =>
      'Пожалуйста, включите Bluetooth, чтобы найти устройства.';

  @override
  String get scanner_chromeRequired => 'Требуется браузер Chrome';

  @override
  String get scanner_chromeRequiredMessage =>
      'Для поддержки Bluetooth в этом веб-приложении требуется Google Chrome или браузер на базе Chromium.';

  @override
  String get scanner_enableBluetooth => 'Включите Bluetooth';

  @override
  String get device_quickSwitch => 'Быстрое переключение';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Проверка состояния';

  @override
  String get healthCheck_subtitle => 'Проверить настройки приложения и радио';

  @override
  String get healthCheck_running => 'Проверка настроек…';

  @override
  String get healthCheck_waitingForSync =>
      'Радио ещё синхронизируется. Проверка начнётся, когда синхронизация закончится.';

  @override
  String get healthCheck_noRadio =>
      'Радио не подключено, поэтому его настройки не проверялись.';

  @override
  String get healthCheck_partial =>
      'Не удалось прочитать некоторые настройки радио, поэтому результаты могут быть неактуальными. Проверьте ещё раз чуть позже.';

  @override
  String get healthCheck_allClear => 'Всё в порядке.';

  @override
  String get healthCheck_problems => 'Проблемы';

  @override
  String get healthCheck_suggestions => 'Рекомендации';

  @override
  String get healthCheck_tips => 'Советы';

  @override
  String healthCheck_passed(int count) {
    return 'Пройдено проверок: $count';
  }

  @override
  String get healthCheck_runAgain => 'Проверить снова';

  @override
  String get healthCheck_fix => 'Исправить';

  @override
  String get healthCheck_fixFailed =>
      'Изменение не применилось. Проверьте подключение к радио и повторите попытку.';

  @override
  String get healthCheck_openFailed =>
      'Не удалось открыть эту страницу настроек. Измените это в настройках устройства.';

  @override
  String get healthCheck_hide => 'Больше не показывать';

  @override
  String healthCheck_showHidden(int count) {
    return 'Показать скрытые результаты: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Исправить всё ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Внести эти изменения?';

  @override
  String get healthCheck_promptTitle => 'Запустить проверку состояния?';

  @override
  String get healthCheck_promptBody =>
      'Узнайте, что можно улучшить в настройках приложения и радио, в том числе как получать меньше уведомлений.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Узнайте, что можно улучшить в настройках приложения и радио.';

  @override
  String get healthCheck_promptRun => 'Запустить';

  @override
  String get healthCheck_promptLater => 'Не сейчас';

  @override
  String get settings_title => 'Настройки';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'Режим TRAX включён';

  @override
  String get trax_isOff => 'Режим TRAX выключен';

  @override
  String get trax_intro =>
      'Переводит радио на частоту группы. Обычная сеть mesh вас не слышит, пока вы не выйдете.';

  @override
  String get trax_now => 'Сейчас';

  @override
  String get trax_inTrax => 'В режиме TRAX';

  @override
  String get trax_repeatOn => '«Повторение \"вне сети\"» включено';

  @override
  String get trax_savedNote => '«Выйти из TRAX» вернёт ваши настройки.';

  @override
  String trax_until(String time) {
    return 'До $time';
  }

  @override
  String get trax_noEnd => 'Укажите конец поездки в настройках TRAX.';

  @override
  String get trax_tellsNot => 'Не сообщает группе.';

  @override
  String get trax_noChannel =>
      'Выберите канал поездки в настройках TRAX или выключите «Сообщить группе».';

  @override
  String get trax_trailhead =>
      'Переключайтесь в начале маршрута, когда у радио есть GPS-позиция.';

  @override
  String get trax_settings => 'Настройки TRAX';

  @override
  String get trax_switch => 'Перейти в TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Слышно на TRAX ($count): $names',
      zero: 'На TRAX пока никого не слышно',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Проверить снова';

  @override
  String get trax_noSaved =>
      'На этом телефоне нет сохранённых настроек: «Выйти из TRAX» спросит, к какому пресету вернуться.';

  @override
  String get trax_leave => 'Выйти из TRAX';

  @override
  String get trax_unsupported =>
      'Прошивка этого радио не умеет ретранслировать для других. Обновите её, чтобы пользоваться режимом TRAX.';

  @override
  String get trax_stepTelling => 'Сообщаем группе…';

  @override
  String get trax_stepSwitching => 'Переключаем…';

  @override
  String get trax_stepChecking => 'Отправляем проверку группы…';

  @override
  String get trax_stepLeaving => 'Выходим…';

  @override
  String get trax_errorBusy => 'Радио ещё занято. Попробуйте чуть позже.';

  @override
  String get trax_errorRefused =>
      'Радио не приняло настройки. Ничего не изменилось.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Это радио не может ретранслировать на $mhz МГц.';
  }

  @override
  String get trax_unconfirmed =>
      'Сообщение TRAX не подтверждено. Сообщите группе другим способом.';

  @override
  String get trax_preset => 'Пресет';

  @override
  String get trax_presetMesh => 'Как у сети mesh';

  @override
  String get trax_presetLongRange => 'Дальний';

  @override
  String get trax_presetLongRangeHint =>
      'Достаёт чуть дальше; сообщения идут ~3× дольше.';

  @override
  String get trax_tripChannel => 'Канал поездки';

  @override
  String get trax_tripChannelHint => 'Только частные каналы';

  @override
  String get trax_none => 'Нет';

  @override
  String get trax_tripEnds => 'Конец поездки';

  @override
  String get trax_notSet => 'Не задан';

  @override
  String get trax_tellGroup => 'Сообщить группе';

  @override
  String get trax_tellGroupHint =>
      'Публикует в канале поездки; остальные присоединяются одним касанием.';

  @override
  String get trax_keepTrack => 'Хранить мой трек';

  @override
  String get trax_keepTrackHint =>
      'Насколько далеко в прошлое тянется ваша линия — для вас и участников поездки. Более старые части удаляются на всех телефонах.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours ч';
  }

  @override
  String get trax_keepTrackWeek => '1 неделя';

  @override
  String get trax_icon => 'Ваш значок';

  @override
  String get trax_iconHint => 'Как вас видят на карте участники поездки.';

  @override
  String get trax_iconHike => 'Пешком';

  @override
  String get trax_iconVehicle => 'Автомобиль';

  @override
  String get trax_iconBoat => 'Лодка';

  @override
  String get trax_iconMotorcycle => 'Мотоцикл';

  @override
  String get trax_iconBicycle => 'Велосипед';

  @override
  String get trax_iconAircraft => 'Самолёт';

  @override
  String get trax_iconCamp => 'Лагерь';

  @override
  String trax_followBody(String name, String time) {
    return '$name перешёл в режим TRAX до $time. Тоже перейти?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Переводит радио на $settings. Обычная сеть mesh вас не слышит, пока вы не выйдете.';
  }

  @override
  String get trax_switchToo => 'Тоже перейти';

  @override
  String get trax_notNow => 'Не сейчас';

  @override
  String trax_leaveBody(String name) {
    return '$name выходит из режима TRAX. Тоже выйти?';
  }

  @override
  String get trax_leaveToo => 'Тоже выйти';

  @override
  String get trax_stillOn => 'Всё ещё в режиме TRAX. Выйти?';

  @override
  String get trax_pickPreset => 'К какому пресету вернуться?';

  @override
  String get trax_pickPresetHint =>
      'На этом телефоне нет сохранённых настроек этого радио: его переключил другой телефон.';

  @override
  String trax_cardOn(String name) {
    return '$name перешёл в режим TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name выходит из режима TRAX';
  }

  @override
  String get trax_cardYouOn => 'Вы перешли в режим TRAX';

  @override
  String get trax_cardYouOff => 'Вы вышли из режима TRAX';

  @override
  String get trax_youreOn => 'Вы на TRAX';

  @override
  String get trax_ended => 'Завершено';

  @override
  String get trax_notificationText =>
      'Обычная сеть mesh вас не слышит. Откройте MeshTrax, чтобы выйти.';

  @override
  String get trax_endedTitle => 'Ваша поездка закончилась';

  @override
  String get trax_endedText =>
      'Всё ещё в режиме TRAX: обычная сеть mesh вас не слышит.';

  @override
  String get trip_members => 'Участники поездки';

  @override
  String get trip_pickChannel =>
      'Выберите канал поездки: каждый, кто пишет в нём, — участник.';

  @override
  String get trip_noPosts => 'В канале поездки пока никто не писал.';

  @override
  String get trip_notContact => 'Нет в контактах этого радио';

  @override
  String get trip_canAsk => 'Может запросить ваше радио';

  @override
  String get trip_addMember => 'Добавить участника';

  @override
  String get trip_askMyRadio => 'Участники могут запрашивать моё радио';

  @override
  String get trip_askMyRadioHint =>
      'Где оно и его батарея. Включает GPS. Прекращается, когда вы выходите из TRAX после поездки.';

  @override
  String trip_shareOff(String setting) {
    return '«$setting» выключено: участники не могут запрашивать.';
  }

  @override
  String get trip_advertsHint =>
      'В режиме TRAX. Его может прочитать любой в зоне приёма.';

  @override
  String get trip_sosTitle => 'Чтобы SOS звучал даже в режиме «Не беспокоить»?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on из $total на TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: пока не слышно';
  }

  @override
  String trip_asking(String name) {
    return '$name: запрос к радио…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: нет ответа';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Ваше местоположение отправляется участникам поездки каждые $minutes мин.';
  }

  @override
  String get trax_meshIsOn => 'TRAX on the mesh';

  @override
  String trip_heardCount(int on, int total) {
    return '$on of $total heard';
  }

  @override
  String get trax_modeOffGrid => 'Off-grid';

  @override
  String get trax_modeOnMesh => 'On the mesh';

  @override
  String get trax_meshNote => 'Your location goes only when someone asks.';

  @override
  String get trax_sendNow => 'Send my location now';

  @override
  String trax_sentAt(String time) {
    return 'Sent $time';
  }

  @override
  String get trax_notSent => 'Not sent. Try again.';

  @override
  String get trax_goOffGrid => 'Go off-grid';

  @override
  String trax_followBodyMesh(String name, String time) {
    return '$name switched to TRAX on the mesh until $time. Switch too?';
  }

  @override
  String get trax_followDetailMesh =>
      'Your radio stays on the mesh. Your location goes only when someone asks.';

  @override
  String get trax_meshNotificationText => 'Your location goes only when asked.';

  @override
  String get trax_noChannelData =>
      'Прошивка этого радио не может отправлять ваше местоположение участникам поездки. Обновите её.';

  @override
  String get trax_locationsNoChannel =>
      'Выберите канал поездки в настройках TRAX, чтобы делиться местоположением.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: местоположения пока нет';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Обновите MeshTrax, чтобы видеть $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Обновите MeshTrax, чтобы видеть кого-то из участников поездки';

  @override
  String get trax_mayBeOld => 'может быть устаревшим';

  @override
  String get trax_askTrack => 'Запросить трек';

  @override
  String trax_trackAsked(String time) {
    return 'Трек запрошен в $time';
  }

  @override
  String get trax_group => 'Группа TRAX';

  @override
  String get trax_tripChannelLocation =>
      'В режиме TRAX ваше местоположение отправляется в этот канал.';

  @override
  String get map_lastHeard => 'Последний приём';

  @override
  String get map_fromYou => 'От вас';

  @override
  String get map_heading => 'Курс';

  @override
  String get map_speed => 'Скорость';

  @override
  String get map_notMoving => 'Не движется';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'с $time ($minutes мин)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Не движется $minutes мин';
  }

  @override
  String get map_elevation => 'Высота';

  @override
  String get map_radioBattery => 'Батарея радио';

  @override
  String get settings_deviceInfo => 'Информация об устройстве';

  @override
  String get settings_appSettings => 'Настройки приложения';

  @override
  String get settings_appSettingsSubtitle =>
      'Уведомления, сообщения и настройки карты';

  @override
  String get settings_nodeSettings => 'Настройки ноды';

  @override
  String get settings_nodeName => 'Имя ноды';

  @override
  String get settings_nodeNameNotSet => 'Не установлено';

  @override
  String get settings_nodeNameHint => 'Введите имя ноды';

  @override
  String get settings_nodeNameUpdated => 'Имя обновлено';

  @override
  String get blePin_title => 'PIN‑код Bluetooth';

  @override
  String get blePin_default => 'По умолчанию';

  @override
  String get blePin_defaultSubtitle =>
      'Случайный на экране радио или 123456, если экрана нет';

  @override
  String get blePin_fixed => 'Постоянный PIN';

  @override
  String get blePin_hint => '6 цифр';

  @override
  String get blePin_noLeadingZero => 'Не может начинаться с 0';

  @override
  String get blePin_rebootNote =>
      'Радио начнёт использовать его после перезагрузки.';

  @override
  String get blePin_saved =>
      'PIN сохранён. Радио начнёт использовать его после перезагрузки.';

  @override
  String get blePin_failed => 'Не удалось сохранить PIN';

  @override
  String get bleName_title => 'Имя Bluetooth';

  @override
  String get bleName_label => 'Имя';

  @override
  String get bleName_help =>
      'Имя, под которым это радио видно при поиске по Bluetooth. Оставьте пустым, чтобы было имя радио по умолчанию. Радио начнёт использовать его после перезагрузки. Радио с заданным вами именем видно при поиске, только когда включена кнопка фильтра.';

  @override
  String get bleName_badChars => 'В имени не может быть [ ] \\ : , ? или *';

  @override
  String get bleName_tooLong => 'Слишком длинное имя';

  @override
  String get bleName_saved =>
      'Имя сохранено. Радио начнёт использовать его после перезагрузки.';

  @override
  String get bleName_failed => 'Радио не приняло имя';

  @override
  String get buzzer_title => 'Зуммер';

  @override
  String get buzzer_subtitle =>
      'Радио подаёт сигнал при новом сообщении, пока к нему не подключено приложение';

  @override
  String get buzzer_failed => 'Радио не переключило зуммер';

  @override
  String get settings_radioSettings => 'Настройки радио';

  @override
  String get settings_radioSettingsSubtitle =>
      'Частота, мощность и коэффициент распространения';

  @override
  String get settings_traxSettingsSubtitle =>
      'Автономный пресет, канал и конец поездки';

  @override
  String get settings_radioSettingsUpdated => 'Настройки радио обновлены';

  @override
  String get settings_location => 'Позиция';

  @override
  String get settings_locationSubtitle => 'Координаты GPS';

  @override
  String get settings_locationUpdated => 'Позиция и настройки GPS обновлены';

  @override
  String get settings_locationBothRequired => 'Введите широту и долготу.';

  @override
  String get settings_locationInvalid => 'Неверная широта или долгота.';

  @override
  String get settings_locationGPSEnable => 'Включить GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Включение GPS для автоматического обновления позиции.';

  @override
  String get settings_latitude => 'Широта';

  @override
  String get settings_longitude => 'Долгота';

  @override
  String get settings_contactSettings => 'Настройки контактов';

  @override
  String get settings_contactSettingsSubtitle =>
      'Настройки добавления контактов';

  @override
  String get settings_privacyMode => 'Режим конфиденциальности';

  @override
  String get settings_privacyModeSubtitle =>
      'Скрыть имя/позицию в анонсировании';

  @override
  String get settings_privacyModeToggle =>
      'Включите режим конфиденциальности, чтобы скрыть свое имя и местоположение в анонсировании.';

  @override
  String get settings_privacyModeEnabled => 'Режим конфиденциальности включен';

  @override
  String get settings_privacyModeDisabled =>
      'Режим конфиденциальности выключен';

  @override
  String get settings_privacy => 'Настройки конфиденциальности';

  @override
  String get settings_privacySubtitle =>
      'Контролируйте, какую информацию делиться.';

  @override
  String get settings_privacySettingsDescription =>
      'Выберите, какую информацию ваше устройство будет делиться с другими.';

  @override
  String get settings_denyAll => 'Отклонить все';

  @override
  String get settings_allowByContact => 'Разрешить по флагам контактов';

  @override
  String get settings_allowAll => 'Разрешить все';

  @override
  String get settings_telemetryBaseMode => 'Базовый режим телеметрии';

  @override
  String get settings_telemetryLocationMode =>
      'Режим местоположения телеметрии';

  @override
  String get settings_telemetryEnvironmentMode => 'Режим среды телеметрии';

  @override
  String get settings_advertLocation => 'Местоположение рекламы';

  @override
  String get settings_advertLocationSubtitle =>
      'Включить местоположение в объявление';

  @override
  String get settings_telemetryModeUpdated => 'Режим телеметрии обновлен';

  @override
  String get settings_actions => 'Действия';

  @override
  String get settings_sendAdvertisement => 'Отправить анонсирование';

  @override
  String get settings_sendAdvertisementSubtitle =>
      'Отправить анонсирование о присутствии сейчас';

  @override
  String get settings_advertisementSent => 'Анонсирование отправлено';

  @override
  String get settings_syncTime => 'Синхронизация времени';

  @override
  String get settings_syncTimeSubtitle => 'Синхронизировать время с телефоном';

  @override
  String get settings_timeSynchronized => 'Время синхронизировано';

  @override
  String get settings_refreshContacts => 'Обновить контакты';

  @override
  String get settings_refreshContactsSubtitle =>
      'Перезагрузить список контактов с устройства';

  @override
  String get settings_rebootDevice => 'Перезагрузить устройство';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Перезапустить устройство MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Вы уверены, что хотите перезагрузить устройство? Вы будете отключены.';

  @override
  String get settings_debug => 'Отладка';

  @override
  String get settings_bleDebugLog => 'Журнал отладки BLE';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Команды BLE, ответы и сырые данные';

  @override
  String get settings_appDebugLog => 'Журнал отладки приложения';

  @override
  String get settings_appDebugLogSubtitle => 'Сообщения отладки приложения';

  @override
  String get settings_exportDatabase => 'Экспорт базы сообщений';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Копия всех чатов и контактов для отладки. Храните её в тайне.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'База сохранена в: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Ошибка экспорта: $error';
  }

  @override
  String get settings_about => 'О программе';

  @override
  String get remoteBench_pill => 'Удалённый стенд';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => '2026 MeshTrax Source Project';

  @override
  String get settings_aboutDescription =>
      'Открытое клиентское приложение на Flutter для устройств MeshCore с LoRa-сетями.';

  @override
  String get settings_reportBug => 'Сообщить об ошибке';

  @override
  String get settings_reportBugSubtitle =>
      'Открывает отчёт об ошибке на GitHub';

  @override
  String get settings_infoName => 'Имя';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Статус';

  @override
  String get settings_infoBattery => 'Батарея';

  @override
  String get settings_infoPublicKey => 'Публичный ключ';

  @override
  String get settings_infoContactsCount => 'Количество контактов';

  @override
  String get settings_infoChannelCount => 'Количество каналов';

  @override
  String get settings_presets => 'Пресеты';

  @override
  String get settings_presetSaveAs => 'Сохранить как пресет';

  @override
  String get settings_presetName => 'Название';

  @override
  String get settings_presetNameTaken => 'Пресет с таким названием уже есть';

  @override
  String get settings_presetDelete => 'Удалить пресет';

  @override
  String get settings_frequency => 'Частота (МГц)';

  @override
  String get settings_frequencyHelper => '300.0 – 2500.0';

  @override
  String get settings_frequencyInvalid => 'Недопустимая частота (300–2500 МГц)';

  @override
  String get settings_bandwidth => 'Полоса пропускания';

  @override
  String get settings_spreadingFactor => 'Коэффициент расширения';

  @override
  String get settings_codingRate => 'Коэффициент кодирования';

  @override
  String get settings_txPower => 'Мощность передачи (дБм)';

  @override
  String get settings_txPowerInvalid => 'Недопустимая мощность передачи';

  @override
  String get settings_clientRepeat => 'Повторение \"вне сети\"';

  @override
  String get settings_clientRepeatSubtitle =>
      'Позвольте этому устройству повторять пакеты данных для других устройств.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Для работы в режиме \"без подключения к сети\" требуется частота 433, 869 или 918 МГц.';

  @override
  String settings_error(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get appSettings_title => 'Настройки приложения';

  @override
  String get appSettings_appearance => 'Внешний вид';

  @override
  String get appSettings_theme => 'Тема';

  @override
  String get appSettings_themeSystem => 'Как в системе';

  @override
  String get appSettings_themeLight => 'Светлая';

  @override
  String get appSettings_themeDark => 'Тёмная';

  @override
  String get appSettings_language => 'Язык';

  @override
  String get appSettings_languageSystem => 'Как в системе';

  @override
  String get appSettings_languageEn => 'Английский';

  @override
  String get appSettings_languageFr => 'Французский';

  @override
  String get appSettings_languageEs => 'Испанский';

  @override
  String get appSettings_languageDe => 'Немецкий';

  @override
  String get appSettings_languagePl => 'Польский';

  @override
  String get appSettings_languageSl => 'Словенский';

  @override
  String get appSettings_languagePt => 'Португальский';

  @override
  String get appSettings_languageIt => 'Итальянский';

  @override
  String get appSettings_languageZh => 'Китайский';

  @override
  String get appSettings_languageSv => 'Шведский';

  @override
  String get appSettings_languageNl => 'Нидерландский';

  @override
  String get appSettings_languageSk => 'Словацкий';

  @override
  String get appSettings_languageBg => 'Болгарский';

  @override
  String get appSettings_languageRu => 'Русский';

  @override
  String get appSettings_languageUk => 'Українська';

  @override
  String get appSettings_enableMessageTracing =>
      'Включить трассировку сообщений';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Показывать подробные метаданные о маршрутизации и времени для сообщений';

  @override
  String get appSettings_senderNameColors => 'Цветные имена отправителей';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Свой цвет имени для каждого отправителя в канале. Если выключено, у всех цвет темы.';

  @override
  String get appSettings_mutedCount =>
      'Счётчик непрочитанных в чатах без звука';

  @override
  String get colorName_red => 'Красный';

  @override
  String get colorName_grey => 'Серый';

  @override
  String get colorName_blue => 'Синий';

  @override
  String get colorName_teal => 'Бирюзовый';

  @override
  String get colorName_green => 'Зелёный';

  @override
  String get colorName_amber => 'Янтарный';

  @override
  String get colorName_orange => 'Оранжевый';

  @override
  String get colorName_pink => 'Розовый';

  @override
  String get colorName_purple => 'Фиолетовый';

  @override
  String get colorName_indigo => 'Индиго';

  @override
  String get colorName_brown => 'Коричневый';

  @override
  String get appSettings_showTextFormatting =>
      'Показывать форматирование текста';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown в сообщениях: **жирный**, *курсив*, ||спойлеры||, заголовки, списки и ссылки. Другие приложения MeshCore показывают исходные символы.';

  @override
  String get appSettings_notifications => 'Уведомления';

  @override
  String get appSettings_enableNotifications => 'Включить уведомления';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Получать уведомления о сообщениях и оповещениях';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Разрешение на уведомления отклонено';

  @override
  String get appSettings_notificationsEnabled => 'Уведомления включены';

  @override
  String get appSettings_notificationsDisabled => 'Уведомления отключены';

  @override
  String get appSettings_messageNotifications => 'Уведомления о сообщениях';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Показывать уведомление при получении новых сообщений';

  @override
  String get appSettings_channelMessageNotifications =>
      'Уведомления о сообщениях в каналах';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Показывать уведомление при получении сообщений в каналах';

  @override
  String get appSettings_advertisementNotifications =>
      'Уведомления об анонсированиях';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Показывать уведомление при обнаружении новых нод';

  @override
  String get appSettings_messaging => 'Обмен сообщениями';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Макс. попыток для личных сообщений';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Сколько раз пытаться отправить, прежде чем личное сообщение или публикация в комнате будут отмечены как недоставленные. Первые попытки идут известными маршрутами, остальные — рассылкой.';

  @override
  String get appSettings_messageWaitLimit => 'Ожидание репитера';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Сколько личное сообщение ждёт репитер, который слышит ваше радио, прежде чем считаться недоставленным.';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count мин';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count ч';
  }

  @override
  String get appSettings_maxChannelMessageRetries =>
      'Макс. повторов сообщений в канале';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Столько раз будет повторять отправку, пока не услышит хотя бы один повтор';

  @override
  String get appSettings_heardCheck => 'Проверять отправку у наблюдателей';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Перед повторной отправкой сообщения в канал спросить сервер наблюдателей, было ли оно услышано';

  @override
  String get appSettings_heardServer => 'Сервер наблюдателей';

  @override
  String get appSettings_heardServerNotSet => 'Не задан';

  @override
  String get appSettings_heardServerAbout =>
      'Наблюдатели — это радиостанции, которые сообщают серверу, что они слышат. MeshTrax отправляет этому серверу отпечаток каждого вашего сообщения в канале, но никогда не его текст. Сервер видит ваш интернет-адрес и время отправки.';

  @override
  String get appSettings_heardServerOther => 'Другой адрес';

  @override
  String get appSettings_heardServerAddress => 'Адрес сервера';

  @override
  String get appSettings_heardServerChecking => 'Проверка сервера…';

  @override
  String get appSettings_heardServerNoAnswer => 'Нет ответа с этого адреса';

  @override
  String get appSettings_heardServerSaveAnyway => 'Всё равно сохранить';

  @override
  String get appSettings_heardServerAnswered => 'Сервер ответил';

  @override
  String get appSettings_heardServerMovedTitle => 'Сервер наблюдателей изменён';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Сервер наблюдателей Северной Калифорнии переехал на $server. Теперь MeshTrax проверяет ваши отправки там. Больше ничего не меняется.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Услышали $count наблюдателя',
      many: 'Услышали $count наблюдателей',
      few: 'Услышали $count наблюдателя',
      one: 'Услышал $count наблюдатель',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'напрямую';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'через $count репитера',
      many: 'через $count репитеров',
      few: 'через $count репитера',
      one: 'через $count репитер',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Батарея';

  @override
  String get appSettings_batteryChemistry => 'Химия батареи';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Установить для устройства ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Подключитесь к устройству, чтобы выбрать';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0–4.2 В)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2.6–3.65 В)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3.0–4.2 В)';

  @override
  String get appSettings_mapDisplay => 'Отображение карты';

  @override
  String get appSettings_showRepeaters => 'Показывать репитеры';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Отображать репитеры на карте';

  @override
  String get appSettings_showChatNodes => 'Показывать чат-ноды';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Отображать чат-ноды на карте';

  @override
  String get appSettings_showOtherNodes => 'Показывать другие ноды';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Отображать другие типы нод на карте';

  @override
  String get appSettings_timeFilter => 'Фильтр по времени';

  @override
  String get appSettings_timeFilterShowAll => 'Показывать все ноды';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Показывать ноды за последние $hours ч';
  }

  @override
  String get appSettings_mapTimeFilter => 'Временной фильтр карты';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Показывать ноды, обнаруженные за:';

  @override
  String get appSettings_allTime => 'Всё время';

  @override
  String get appSettings_lastHour => 'Последний час';

  @override
  String get appSettings_last6Hours => 'Последние 6 часов';

  @override
  String get appSettings_last24Hours => 'Последние 24 часа';

  @override
  String get appSettings_lastWeek => 'Последнюю неделю';

  @override
  String get appSettings_unitsTitle => 'Единицы';

  @override
  String get appSettings_unitsMetric => 'Метрическая (м/км)';

  @override
  String get appSettings_unitsImperial => 'Имперская (ft / mi)';

  @override
  String get appSettings_debugCard => 'Отладка';

  @override
  String get appSettings_appDebugLogging => 'Журнал отладки приложения';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Записывать отладочные сообщения приложения для диагностики';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Журнал отладки приложения включён';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Журнал отладки приложения отключён';

  @override
  String get appSettings_incrementalContactSync =>
      'Частичная синхронизация контактов';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'При переподключении запрашивать у радио только контакты, изменившиеся с прошлого раза';

  @override
  String get contacts_title => 'Контакты';

  @override
  String get contacts_noContacts => 'Контактов пока нет';

  @override
  String get contacts_shareMyQrCode => 'Поделиться моим QR-кодом';

  @override
  String get contacts_shareQrCodeDesc =>
      'Другие смогут отсканировать его и добавить вас в контакты';

  @override
  String get contacts_contactsWillAppear =>
      'Контакты появятся, когда устройства начнут рассылать оповещения';

  @override
  String get contacts_unread => 'Непрочитанное';

  @override
  String get contacts_searchContactsNoNumber => 'Поиск контактов...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Поиск контактов...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Поиск $number$str избранного...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Поиск $number$str пользователей...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Поиск $number$str ретрансляторов...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Поиск $number$str серверов комнат...';
  }

  @override
  String get contacts_noUnreadContacts => 'Нет непрочитанных контактов';

  @override
  String get contacts_noContactsFound => 'Контакты или группы не найдены';

  @override
  String get contacts_deleteContact => 'Удалить контакт';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Вы уверены, что хотите удалить $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Контакт $contactName удалён.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Не удалось удалить $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Нет контактов, подходящих под фильтр.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Удалить $contactName из контактов?';
  }

  @override
  String get contacts_manageRepeater => 'Управление репитером';

  @override
  String get contacts_manageRoom => 'Управление сервером комнат';

  @override
  String get contacts_roomLogin => 'Вход на сервер комнат';

  @override
  String get contacts_openChat => 'Открыть чат';

  @override
  String get contacts_editGroup => 'Изменить группу';

  @override
  String get contacts_deleteGroup => 'Удалить группу';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Удалить \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'Новая группа';

  @override
  String get contacts_groupName => 'Имя группы';

  @override
  String get contacts_groupNameRequired => 'Имя группы обязательно';

  @override
  String get contacts_groupNameReserved => 'Это имя группы зарезервировано';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Группа \"$name\" уже существует';
  }

  @override
  String get contacts_filterContacts => 'Фильтр контактов...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Нет контактов, соответствующих фильтру';

  @override
  String get contacts_noMembers => 'Нет участников';

  @override
  String get contacts_lastSeenNow => 'Видели только что';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Видели $minutes мин назад';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Видели 1 час назад';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Видели $hours ч назад';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Видели 1 день назад';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Видели $days дн. назад';
  }

  @override
  String get contact_info => 'Контактная информация';

  @override
  String get contact_settings => 'Настройки контактов';

  @override
  String get contact_telemetry => 'Телеметрия';

  @override
  String radioAsk_title(String name) {
    return 'Спросить радио $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Работает и при выключенном телефоне';

  @override
  String get radioAsk_waiting => 'Ожидание другого запроса';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Запрос… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Повторная проверка… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Повторная проверка в $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Радио $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts В';
  }

  @override
  String get radioAsk_noPosition => 'Нет GPS-позиции';

  @override
  String get radioAsk_noFix => 'Может быть устаревшей: нет GPS-привязки';

  @override
  String get radioAsk_unchanged =>
      'Может быть устаревшей: без изменений за 1 мин';

  @override
  String get radioAsk_notChecked => 'Второй запрос не удался';

  @override
  String get radioAsk_noAnswer => 'Нет ответа';

  @override
  String get radioAsk_showOnMap => 'Показать на карте';

  @override
  String get radioAsk_askAgain => 'Спросить снова';

  @override
  String get radioAsk_trackAsked =>
      'Также запрошен трек с их телефона; он появится на карте.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Радио $name · $time';
  }

  @override
  String get contact_nickname => 'Прозвище';

  @override
  String get contact_fullName => 'Полное имя';

  @override
  String get contact_note => 'Заметка';

  @override
  String get contact_nameAndNoteHint =>
      'Хранится на этом устройстве и в резервных копиях радио. Никогда не отправляется.';

  @override
  String get contact_lastSeen => 'Последний раз видели';

  @override
  String get contact_clearChat => 'Очистить чат';

  @override
  String get contact_teleBase => 'База телеметрии';

  @override
  String get contact_teleBaseSubtitle =>
      'Разрешить обмен уровнем заряда батареи и базовой телеметрией';

  @override
  String get contact_teleLoc => 'Местоположение телеметрии';

  @override
  String get contact_teleLocSubtitle =>
      'Разрешить обмен данными о местоположении';

  @override
  String get contact_teleEnv => 'Среда телеметрии';

  @override
  String get contact_teleEnvSubtitle =>
      'Разрешить обмен данными датчиков окружающей среды';

  @override
  String get contacts_publicKey => 'Публичный ключ';

  @override
  String get channels_title => 'Каналы';

  @override
  String get channels_noChannelsConfigured => 'Каналы не настроены';

  @override
  String get channels_addPublicChannel => 'Добавить публичный канал';

  @override
  String get channels_searchChannels => 'Поиск каналов...';

  @override
  String get channels_noChannelsFound => 'Каналы не найдены';

  @override
  String channels_channelIndex(int index) {
    return 'Канал $index';
  }

  @override
  String get channels_hashtagChannel => 'Хэштег-канал';

  @override
  String get channels_public => 'Публичный';

  @override
  String get channels_private => 'Приватный';

  @override
  String get channels_publicChannel => 'Публичный канал';

  @override
  String get channels_privateChannel => 'Приватный канал';

  @override
  String get channels_editChannel => 'Изменить канал';

  @override
  String get channels_shareChannel => 'Поделиться каналом';

  @override
  String get channels_shareChannelInstructions =>
      'Отсканируйте QR-код, чтобы добавить канал.';

  @override
  String get channels_secretKey => 'Секретный ключ';

  @override
  String get channels_meshcoreUri => 'URI MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Внимание: любой, кто отсканирует этот QR-код, получит доступ к этому каналу.';

  @override
  String get channels_muteChannel => 'Отключить уведомления канала';

  @override
  String get channels_unmuteChannel => 'Включить уведомления канала';

  @override
  String get channels_deleteChannel => 'Удалить канал';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Удалить \"$name\" и все его сообщения? Это действие нельзя отменить.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Не удалось удалить канал $name.';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Канал \"$name\" удалён';
  }

  @override
  String get channels_addChannel => 'Добавить канал';

  @override
  String get channels_channelIndexLabel => 'Индекс канала';

  @override
  String get channels_channelName => 'Имя канала';

  @override
  String get channels_usePublicChannel => 'Использовать публичный канал';

  @override
  String get channels_standardPublicPsk => 'Стандартный публичный PSK';

  @override
  String get channels_generateRandomPsk => 'Сгенерировать случайный PSK';

  @override
  String get channels_addChannelConfirmation => 'Добавить этот канал?';

  @override
  String get channels_noAvailableChannelSlots =>
      'Нет свободных слотов для каналов.';

  @override
  String get appSettings_mentionNotifications => 'Уведомления об упоминаниях';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Когда вас упоминают или вам отвечают — даже в каналах без уведомлений';

  @override
  String notification_mentionIn(String channelName) {
    return 'Упоминание в $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Канал \"$name\" добавлен';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Изменить канал $index';
  }

  @override
  String get channels_smazCompression => 'Сжатие SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Канал \"$name\" обновлён';
  }

  @override
  String get channels_sortBy => 'Сортировка';

  @override
  String get channels_sortManual => 'Вручную';

  @override
  String get channels_sortAZ => 'По алфавиту';

  @override
  String get channels_sortLatestMessages => 'По последним сообщениям';

  @override
  String get channels_sortUnread => 'По непрочитанным';

  @override
  String get channels_createPrivateChannel => 'Создать приватный канал';

  @override
  String get channels_createPrivateChannelDesc => 'Защищён секретным ключом.';

  @override
  String get channels_joinPublicChannel => 'Присоединиться к публичному каналу';

  @override
  String get channels_joinPublicChannelDesc =>
      'К этому каналу может присоединиться любой.';

  @override
  String get channels_scanQrCode => 'Сканировать QR-код';

  @override
  String get channels_scanQrCodeComingSoon => 'Скоро будет';

  @override
  String get channels_keepCapitals => 'Сохранить заглавные буквы';

  @override
  String get chat_noMessages => 'Сообщений пока нет';

  @override
  String get chat_sendMessage => 'Отправить сообщение';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Отправить сообщение $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Отправьте сообщение, чтобы начать';

  @override
  String get chat_originalMessageNotFound => 'Исходное сообщение не найдено';

  @override
  String chat_replyingTo(String name) {
    return 'Ответ для $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Ответить $name';
  }

  @override
  String get chat_location => 'Местоположение';

  @override
  String get common_copiedToClipboard => 'Скопировано в буфер обмена';

  @override
  String get common_copyToClipboard => 'Копировать в буфер обмена';

  @override
  String get chat_typeMessage => 'Напишите сообщение...';

  @override
  String get chat_searchMessages => 'Поиск сообщений';

  @override
  String get chat_searchNoMatches => 'Нет совпадений';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Сообщение слишком длинное (макс. $maxBytes байт).';
  }

  @override
  String get chat_messageCopied => 'Сообщение скопировано';

  @override
  String get chat_copyPath => 'Копировать маршрут';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count хопа',
      many: '$count хопов',
      few: '$count хопа',
      one: '$count хоп',
    );
    return '$sender → мне, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Маршрут скопирован ($count хопа)',
      many: 'Маршрут скопирован ($count хопов)',
      few: 'Маршрут скопирован ($count хопа)',
      one: 'Маршрут скопирован ($count хоп)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Выделить текст';

  @override
  String get chat_messageDeleted => 'Сообщение удалено';

  @override
  String get chat_sendGif => 'Отправить GIF';

  @override
  String get chat_reply => 'Ответить';

  @override
  String get chat_newMessages => 'НОВЫЕ СООБЩЕНИЯ';

  @override
  String get chat_addReaction => 'Добавить реакцию';

  @override
  String get chat_mention => 'Упомянуть';

  @override
  String get dmChannel_menuLabel => 'Личное сообщение';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Написать в ЛС: $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Проверьте ключ и время последней активности — имена не уникальны.';

  @override
  String get dmChannel_warningTitle => 'Это точно тот человек?';

  @override
  String get dmChannel_warningBody =>
      'Имена в каналах пользователи выбирают сами, и подделать их может кто угодно. Если речь о чём-то важном, сначала проверьте публичный ключ этого контакта другим способом.';

  @override
  String get dmChannel_dontShowAgain => 'Больше не показывать';

  @override
  String get batterySleep_title => 'Не давайте MeshTrax засыпать';

  @override
  String get batterySleep_bodySamsung =>
      'Телефоны Samsung усыпляют приложения ради экономии батареи, и связь с радио обрывается. Откройте Настройки → Приложения → MeshTrax → Батарея и выберите «Без ограничений». Также проверьте Батарея → Ограничения фонового использования и убедитесь, что MeshTrax нет в списках «Спящие приложения» и «Приложения в глубоком сне».';

  @override
  String get batterySleep_bodyGeneric =>
      'Телефон может останавливать MeshTrax в фоне ради экономии батареи, и связь с радио обрывается. Откройте настройки батареи и выберите для MeshTrax «Без ограничений» (или «Нет ограничений»). На некоторых телефонах также нужно включить «Автозапуск» для MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Открыть настройки';

  @override
  String get batterySleep_notNow => 'Не сейчас';

  @override
  String get batterySleep_settingsTile => 'Работа MeshTrax в фоне';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Не давать экономии батареи усыплять MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Пока нельзя написать $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'У вас пока нет их ключа, а им нужен ваш, чтобы ответить, — ключи передаются только в анонсах. «Отправить мой анонс» рассылает ваш прямо отсюда. «Спросить в канале» вписывает просьбу в поле сообщения, чтобы вы её отправили.';

  @override
  String get dmChannel_askInChannel => 'Спросить в канале';

  @override
  String get dmChannel_sendMyAdvert => 'Отправить мой анонс';

  @override
  String get dmChannel_askText =>
      'пожалуйста, отправьте анонс, чтобы можно было написать вам в ЛС';

  @override
  String get dmChannel_watching =>
      'Ждём их анонс — когда он придёт, вас спросят здесь.';

  @override
  String dmChannel_advertHeard(String name) {
    return 'С $name теперь можно связаться';
  }

  @override
  String get dmChannel_openDm => 'ЛС';

  @override
  String get appSettings_zoomLevel => 'Уровень масштаба';

  @override
  String get common_reset => 'Сбросить';

  @override
  String get chat_reactionsTitle => 'Реакции';

  @override
  String get chat_reactionUnknownSender => 'Неизвестный';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender: реакция на сообщение, которого нет в этом чате';
  }

  @override
  String get chat_me => 'Я';

  @override
  String get emojiCategorySmileys => 'Смайлы';

  @override
  String get emojiCategoryGestures => 'Жесты';

  @override
  String get emojiCategoryHearts => 'Сердечки';

  @override
  String get emojiCategoryObjects => 'Предметы';

  @override
  String get gifPicker_title => 'Выберите GIF';

  @override
  String get gifPicker_searchHint => 'Поиск GIF...';

  @override
  String get gifPicker_poweredBy => 'Работает на GIPHY';

  @override
  String get gifPicker_noGifsFound => 'GIF не найдены';

  @override
  String get gifPicker_failedLoad => 'Не удалось загрузить GIF';

  @override
  String get gifPicker_failedSearch => 'Не удалось выполнить поиск GIF';

  @override
  String get gifPicker_noInternet => 'Нет подключения к интернету';

  @override
  String get debugLog_appTitle => 'Журнал отладки приложения';

  @override
  String get debugLog_bleTitle => 'Журнал отладки BLE';

  @override
  String get debugLog_copyLog => 'Копировать журнал';

  @override
  String get debugLog_saveLog => 'Сохранить журнал в файл';

  @override
  String get debugLog_saved => 'Журнал сохранён';

  @override
  String get debugLog_saveCancelled => 'Сохранение отменено';

  @override
  String get debugLog_filterAll => 'Все';

  @override
  String get debugLog_filterWarnings => 'Предупреждения';

  @override
  String get debugLog_filterErrors => 'Ошибки';

  @override
  String get debugLog_clearLog => 'Очистить журнал';

  @override
  String get debugLog_copied => 'Журнал отладки скопирован';

  @override
  String get debugLog_bleCopied => 'Журнал BLE скопирован';

  @override
  String get debugLog_noEntries => 'Журнал отладки пока пуст';

  @override
  String get debugLog_enableInSettings =>
      'Включите запись журнала отладки в настройках';

  @override
  String get debugLog_frames => 'Фреймы';

  @override
  String get debugLog_rawLogRx => 'Сырой журнал приёма';

  @override
  String get debugLog_noBleActivity => 'Активность BLE пока отсутствует';

  @override
  String debugFrame_length(int count) {
    return 'Длина фрейма: $count байт';
  }

  @override
  String debugFrame_command(String value) {
    return 'Команда: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Фрейм текстового сообщения:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Публичный ключ получателя: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Временная метка: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Флаги: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Тип текста: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Команда CLI';

  @override
  String get debugFrame_textTypePlain => 'Обычный';

  @override
  String debugFrame_text(String text) {
    return '- Текст: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Шестнадцатеричный дамп:';

  @override
  String get chat_hopSingular => 'хоп';

  @override
  String get chat_hopPlural => 'хопов';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'хопов',
      many: 'хопов',
      few: 'хопа',
      one: 'хоп',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => 'Указать маршрут вручную';

  @override
  String get chat_fullPath => 'Полный маршрут';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Детали маршрута ещё недоступны. Попробуйте отправить сообщение для обновления.';

  @override
  String get chat_type => 'Тип';

  @override
  String get chat_path => 'Маршрут';

  @override
  String get chat_publicKey => 'Публичный ключ';

  @override
  String get chat_compressOutgoingMessages => 'Сжимать исходящие сообщения';

  @override
  String get chat_floodForced => 'Рассылка (принудительно)';

  @override
  String get chat_directForced => 'Прямой (принудительно)';

  @override
  String chat_hopsForced(int count) {
    return '$count хоп(ов) (принудительно)';
  }

  @override
  String get chat_floodAuto => 'Рассылка (авто)';

  @override
  String get chat_direct => 'Прямой';

  @override
  String get chat_poiShared => 'Точка интереса отправлена';

  @override
  String chat_unread(int count) {
    return 'Непрочитанных: $count';
  }

  @override
  String get chat_openLink => 'Открыть ссылку?';

  @override
  String get chat_openLinkConfirmation =>
      'Хотите открыть эту ссылку в вашем браузере?';

  @override
  String get chat_open => 'Открыть';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Не удалось открыть ссылку: $url';
  }

  @override
  String get chat_invalidLink => 'Неправильный формат ссылки';

  @override
  String get map_noNodesWithLocation => 'Нет нод с данными о местоположении';

  @override
  String get map_nodesNeedGps => 'На карте видны только ноды, передающие GPS';

  @override
  String map_nodesCount(int count) {
    return 'Нод: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Меток: $count';
  }

  @override
  String get map_chat => 'Чат';

  @override
  String get map_repeater => 'Репитер';

  @override
  String get map_room => 'Комната';

  @override
  String get map_sensor => 'Сенсор';

  @override
  String get map_pinDm => 'Метка (ЛС)';

  @override
  String get map_pinPrivate => 'Метка (Приватная)';

  @override
  String get map_pinPublic => 'Метка (Публичная)';

  @override
  String get map_lastSeen => 'Последнее появление';

  @override
  String get map_disconnectConfirm =>
      'Вы уверены, что хотите отключиться от этого устройства?';

  @override
  String get map_from => 'От';

  @override
  String get map_source => 'Источник';

  @override
  String get map_flags => 'Флаги';

  @override
  String get map_shareMarkerHere => 'Поделиться меткой здесь';

  @override
  String get map_lastKnown => 'Последнее известное';

  @override
  String map_lastKnownAt(String time) {
    return 'Последнее известное · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Откуда: ваше последнее известное местоположение, может быть устаревшим';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Откуда: ваше последнее известное местоположение ($time), может быть устаревшим';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Откуда: где вы были в $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Начинается в $distance от точки старта, вне нанесённых на карту дорог';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax не знает о перекрытиях, размывах и о том, где нужен полный привод. Перед выездом проверьте текущую обстановку.';

  @override
  String route_dataDate(String date) {
    return 'Данные карты от $date';
  }

  @override
  String get gps_lastKnown =>
      'Ваше последнее известное местоположение, может быть устаревшим';

  @override
  String gps_lastKnownAt(String time) {
    return 'Ваше последнее известное местоположение ($time), может быть устаревшим';
  }

  @override
  String get map_setAsMyLocation => 'Установить мое местоположение';

  @override
  String get map_pinLabel => 'Метка';

  @override
  String get map_label => 'Подпись';

  @override
  String get map_pointOfInterest => 'Точка интереса';

  @override
  String get map_sendToContact => 'Отправить контакту';

  @override
  String get map_sendToChannel => 'Отправить в канал';

  @override
  String get map_noChannelsAvailable => 'Нет доступных каналов';

  @override
  String get map_publicLocationShare => 'Публичная передача местоположения';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Поделиться местоположением в $channelLabel? Канал публичный: его увидит любой.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Подключитесь к устройству, чтобы делиться метками';

  @override
  String get map_filterNodes => 'Фильтр нод';

  @override
  String get map_chatNodes => 'Чат-ноды';

  @override
  String get map_repeaters => 'Репитеры';

  @override
  String get map_otherNodes => 'Другие ноды';

  @override
  String get map_showOverlaps => 'Перекрытия ключа повтора';

  @override
  String get map_keyPrefix => 'Префикс ключа';

  @override
  String get map_filterByKeyPrefix => 'Фильтр по префиксу ключа';

  @override
  String get map_publicKeyPrefix => 'Префикс публичного ключа';

  @override
  String get map_showDiscoveryContacts => 'Показать контакты Discovery';

  @override
  String get map_guessedLocation => 'Угаданное место';

  @override
  String get map_whichOne => 'Какой из них?';

  @override
  String get map_lastSeenTime => 'Время последнего появления';

  @override
  String get map_timeFilterPins =>
      'Скрывать метки старше, чем «Время последнего появления»';

  @override
  String get map_sharedPin => 'Общая метка';

  @override
  String get map_joinRoom => 'Присоединиться к комнате';

  @override
  String get map_manageRepeater => 'Управление репитером';

  @override
  String get map_tapToAdd => 'Нажимайте на узлы, чтобы добавить их в путь.';

  @override
  String get map_runTrace => 'Запустить трассировку пути';

  @override
  String get map_runTraceWithReturnPath => 'Вернуться обратно по тому же пути';

  @override
  String get map_removeLast => 'Удалить последний';

  @override
  String get map_pathTraceCancelled => 'Отмена трассировки пути';

  @override
  String get time_justNow => 'Только что';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes мин назад';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours ч назад';
  }

  @override
  String time_daysAgo(int days) {
    return '$days дн. назад';
  }

  @override
  String get time_hour => 'час';

  @override
  String get time_hours => 'часов';

  @override
  String get time_day => 'день';

  @override
  String get time_days => 'дней';

  @override
  String get time_week => 'неделя';

  @override
  String get time_weeks => 'недель';

  @override
  String get time_month => 'месяц';

  @override
  String get time_months => 'месяцев';

  @override
  String get time_minutes => 'минут';

  @override
  String get time_allTime => 'Всё время';

  @override
  String get dialog_disconnect => 'Отключиться';

  @override
  String get dialog_disconnectConfirm =>
      'Вы уверены, что хотите отключиться от этого устройства?';

  @override
  String get login_repeaterLogin => 'Вход в репитер';

  @override
  String get login_roomLogin => 'Вход на сервер комнат';

  @override
  String get login_password => 'Пароль';

  @override
  String get login_enterPassword => 'Введите пароль';

  @override
  String get login_savePassword => 'Сохранить пароль';

  @override
  String get login_autoLogin => 'Автовход';

  @override
  String get login_autoLoggingIn => 'Вход с сохранённым паролем…';

  @override
  String get login_cancelAutoLogin => 'Отменить автовход';

  @override
  String get login_savePasswordSubtitle =>
      'Пароль будет надёжно сохранён на этом устройстве';

  @override
  String get login_repeaterDescription =>
      'Введите пароль репитера для доступа к настройкам и статусу.';

  @override
  String get login_roomDescription =>
      'Введите пароль комнаты для доступа к настройкам и статусу.';

  @override
  String get login_login => 'Войти';

  @override
  String request_tryLogin(String route, int current, int max) {
    return 'Logging in $route, try $current of $max';
  }

  @override
  String request_tryAsk(String route, int current, int max) {
    return 'Asking $route, try $current of $max';
  }

  @override
  String get request_routeDirect => 'direct';

  @override
  String get request_routeFlood => 'by flood';

  @override
  String request_routeVia(String path) {
    return 'via $path';
  }

  @override
  String request_noAnswer(int max) {
    return 'No answer after $max tries';
  }

  @override
  String login_attempt(int current, int max) {
    return 'Попытка $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Вход… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Вход выполнен';

  @override
  String get repeater_noAnswer => 'Нет ответа';

  @override
  String login_failed(String error) {
    return 'Ошибка входа: $error';
  }

  @override
  String get login_failedMessage =>
      'Не удалось войти. Либо пароль неверен, либо репитер недоступен.';

  @override
  String get common_reload => 'Обновить';

  @override
  String get common_clear => 'Очистить';

  @override
  String get path_hexPrefixInstructions =>
      'Введите 2-символьные шестнадцатеричные префиксы для каждого хопа, разделённые запятыми.';

  @override
  String get path_hexPrefixExample =>
      'Пример: A1,F2,3C (каждый узел использует первый байт своего публичного ключа)';

  @override
  String get path_helperMaxHops =>
      'Максимум 64 хопа. Каждый префикс — 2 шестнадцатеричных символа (1 байт)';

  @override
  String get repeater_management => 'Управление репитером';

  @override
  String get room_management => 'Управление сервером комнат';

  @override
  String get repeater_guest => 'Информация о ретрансляторе';

  @override
  String get repeater_readOnly => 'Информация о ретрансляторе, только чтение';

  @override
  String get room_guest => 'Информация о сервере';

  @override
  String get repeater_managementTools => 'Инструменты управления';

  @override
  String get repeater_guestTools => 'Инструменты для гостей';

  @override
  String get repeater_status => 'Статус';

  @override
  String get repeater_statusSubtitle =>
      'Просмотр статуса, статистики и соседей репитера';

  @override
  String get repeater_telemetry => 'Телеметрия';

  @override
  String get repeater_telemetrySubtitle =>
      'Просмотр телеметрии датчиков и системной статистики';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Отправка команд репитеру';

  @override
  String get repeater_neighbors => 'Соседи';

  @override
  String get repeater_neighborsSubtitle => 'Просмотр соседей на нулевом хопе.';

  @override
  String get repeater_settings => 'Настройки';

  @override
  String get repeater_settingsSubtitle => 'Настройка параметров репитера';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Синхронизация часов после входа в систему';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Автоматически отправлять сообщение \"синхронизация времени\" после успешной авторизации.';

  @override
  String get repeater_statusTitle => 'Статус репитера';

  @override
  String get repeater_refresh => 'Обновить';

  @override
  String get repeater_statusRequestTimeout => 'Время ожидания статуса истекло.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Ошибка загрузки статуса: $error';
  }

  @override
  String get repeater_systemInformation => 'Системная информация';

  @override
  String get repeater_battery => 'Батарея';

  @override
  String get repeater_clockAtLogin => 'Время (при входе)';

  @override
  String get repeater_uptime => 'Время работы';

  @override
  String get repeater_queueLength => 'Длина очереди';

  @override
  String get repeater_debugFlags => 'Флаги отладки';

  @override
  String get repeater_radioStatistics => 'Радиостатистика';

  @override
  String get repeater_lastRssi => 'Последний RSSI';

  @override
  String get repeater_lastSnr => 'Последний SNR';

  @override
  String get repeater_noiseFloor => 'Уровень шума';

  @override
  String get repeater_txAirtime => 'Время эфира (передача)';

  @override
  String get repeater_rxAirtime => 'Время эфира (приём)';

  @override
  String get repeater_packetStatistics => 'Статистика пакетов';

  @override
  String get repeater_sent => 'Отправлено';

  @override
  String get repeater_received => 'Получено';

  @override
  String get repeater_duplicates => 'Дубликаты';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days дн. $hoursч $minutesм $secondsс';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Всего: $total, Рассылка: $flood, Прямые: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Всего: $total, Рассылка: $flood, Прямые: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Рассылка: $flood, Прямые: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Всего: $total';
  }

  @override
  String get repeater_settingsTitle => 'Настройки репитера';

  @override
  String get repeater_basicSettings => 'Основные настройки';

  @override
  String get repeater_repeaterName => 'Имя репитера';

  @override
  String get repeater_repeaterNameHelper => 'Отображаемое имя этого репитера';

  @override
  String get repeater_ownerInfo => 'Сведения о владельце';

  @override
  String get repeater_ownerInfoHelper =>
      'Кто его обслуживает и как с ним связаться';

  @override
  String get repeater_ownerInfoUnsupported => 'Нужна прошивка 1.12 или новее';

  @override
  String get repeater_adminPassword => 'Пароль администратора';

  @override
  String get repeater_adminPasswordHelper => 'Пароль с полным доступом';

  @override
  String get repeater_guestPassword => 'Гостевой пароль';

  @override
  String get repeater_guestPasswordHelper =>
      'Пароль для доступа только для чтения';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Участники входят и пишут с этим паролем';

  @override
  String get repeater_radioSettings => 'Настройки радио';

  @override
  String get repeater_frequencyMhz => 'Частота (МГц)';

  @override
  String get repeater_frequencyHelper => '300–2500 МГц';

  @override
  String get repeater_txPower => 'Мощность передачи';

  @override
  String get repeater_txPowerHelper => '-9 – 30 дБм';

  @override
  String get repeater_bandwidth => 'Полоса пропускания';

  @override
  String get repeater_spreadingFactor => 'Коэффициент расширения';

  @override
  String get repeater_codingRate => 'Коэффициент кодирования';

  @override
  String get repeater_locationSettings => 'Настройки местоположения';

  @override
  String get repeater_latitude => 'Широта';

  @override
  String get repeater_latitudeHelper =>
      'В десятичных градусах (напр., 37.7749)';

  @override
  String get repeater_longitude => 'Долгота';

  @override
  String get repeater_longitudeHelper =>
      'В десятичных градусах (напр., -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Функции';

  @override
  String get repeater_packetForwarding => 'Пересылка пакетов';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Разрешить репитеру пересылать пакеты';

  @override
  String get repeater_guestAccess => 'Гостевой доступ';

  @override
  String get repeater_guestAccessSubtitle =>
      'Разрешить гостевой доступ только для чтения';

  @override
  String get repeater_privacyMode => 'Режим конфиденциальности';

  @override
  String get repeater_privacyModeSubtitle =>
      'Скрывать имя/местоположение в оповещениях';

  @override
  String get repeater_advertisementSettings => 'Настройки анонсирования';

  @override
  String get repeater_localAdvertInterval => 'Интервал локальных анонсирований';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes минут';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Интервал анонсирований рассылкой (flood)';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours часов';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Интервал зашифрованных анонсирований';

  @override
  String get repeater_dangerZone => 'Опасная зона';

  @override
  String get repeater_rebootRepeater => 'Перезагрузить репитер';

  @override
  String get repeater_rebootRepeaterSubtitle =>
      'Перезапустить устройство репитера';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Вы уверены, что хотите перезагрузить этот репитер?';

  @override
  String get repeater_radioChangeTitle => 'Изменить настройки радио?';

  @override
  String get repeater_radioChangeBody =>
      'Они вступят в силу после перезапуска репитера. После этого это радио свяжется с ним только на тех же настройках.';

  @override
  String get repeater_regenerateIdentityKey => 'Пересоздать ключ идентификации';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Сгенерировать новую пару публичного/приватного ключей';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Это создаст новую идентичность для репитера. Продолжить?';

  @override
  String get repeater_eraseFileSystem => 'Стереть файловую систему';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Отформатировать файловую систему репитера';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'ВНИМАНИЕ: это удалит все данные на репитере. Действие нельзя отменить!';

  @override
  String get repeater_eraseSerialOnly =>
      'Очистка доступна только через последовательную консоль.';

  @override
  String repeater_commandSent(String command) {
    return 'Команда отправлена: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Ошибка отправки команды: $error';
  }

  @override
  String get repeater_confirm => 'Подтвердить';

  @override
  String get repeater_settingsSaved => 'Настройки успешно сохранены';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Ошибка сохранения настроек: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Обновить основные настройки';

  @override
  String get repeater_refreshRadioSettings => 'Обновить настройки радио';

  @override
  String get repeater_refreshTxPower => 'Обновить мощность передачи';

  @override
  String get repeater_refreshLocationSettings =>
      'Обновить настройки местоположения';

  @override
  String get repeater_refreshPacketForwarding => 'Обновить пересылку пакетов';

  @override
  String get repeater_refreshGuestAccess => 'Обновить гостевой доступ';

  @override
  String get repeater_refreshPrivacyMode => 'Обновить режим конфиденциальности';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Обновить настройки анонсирований';

  @override
  String repeater_refreshed(String label) {
    return '$label обновлён';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Ошибка обновления $label';
  }

  @override
  String get repeater_cliTitle => 'CLI репитера';

  @override
  String get repeater_debugNextCommand => 'Отладка следующей команды';

  @override
  String get repeater_commandHelp => 'Справка по командам';

  @override
  String get repeater_clearHistory => 'Очистить историю';

  @override
  String get repeater_noCommandsSent => 'Команды ещё не отправлялись';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Введите команду ниже или используйте быстрые команды';

  @override
  String get repeater_enterCommandHint => 'Введите команду...';

  @override
  String get repeater_previousCommand => 'Предыдущая команда';

  @override
  String get repeater_nextCommand => 'Следующая команда';

  @override
  String get repeater_enterCommandFirst => 'Сначала введите команду';

  @override
  String get repeater_cliCommandFrameTitle => 'Фрейм CLI-команды';

  @override
  String repeater_cliCommandError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Получить имя';

  @override
  String get repeater_cliQuickGetRadio => 'Получить радио';

  @override
  String get repeater_cliQuickGetTx => 'Получить TX';

  @override
  String get repeater_cliQuickNeighbors => 'Соседи';

  @override
  String get repeater_cliQuickVersion => 'Версия';

  @override
  String get repeater_cliQuickAdvertise => 'Анонсировать';

  @override
  String get repeater_cliQuickClock => 'Время';

  @override
  String get repeater_cliQuickClockSync => 'Синхронизация часов';

  @override
  String get repeater_cliQuickDiscovery => 'Обнаружить Соседей';

  @override
  String get repeater_cliQuickRepeatOn => 'Включить повтор';

  @override
  String get repeater_cliQuickRepeatOff => 'Выключить повтор';

  @override
  String get repeater_cliHelpAdvert => 'Отправляет пакет анонсирования';

  @override
  String get repeater_cliHelpReboot =>
      'Перезагружает устройство. (обычно вы получите «Тайм-аут» — это нормально)';

  @override
  String get repeater_cliHelpClock =>
      'Показывает текущее время по часам устройства.';

  @override
  String get repeater_cliHelpPassword =>
      'Устанавливает новый пароль администратора для устройства.';

  @override
  String get repeater_cliHelpVersion =>
      'Показывает версию устройства и дату сборки прошивки.';

  @override
  String get repeater_cliHelpClearStats =>
      'Сбрасывает различные счётчики статистики в ноль.';

  @override
  String get repeater_cliHelpSetAf =>
      'Устанавливает коэффициент времени в эфире.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Включает или отключает роль репитера для этой ноды.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Сервер комнат) Если «on», то вход без пароля разрешён, но публиковать в комнату нельзя (только чтение)';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Устанавливает максимальное число хопов для входящих пакетов в режиме рассылки (если >= макс., пакет не пересылается)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Устанавливает порог интерференции (в дБ). По умолчанию 14. Установите 0, чтобы отключить обнаружение помех.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Устанавливает интервал сброса автоматической регулировки усиления. Установите 0, чтобы отключить.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Включает или отключает функцию «двойных ACK».';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Устанавливает интервал (в минутах) отправки локального (нулевой хоп) анонсирования. Установите 0, чтобы отключить.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Устанавливает интервал (в часах) отправки анонсирований рассылкой. Установите 0, чтобы отключить.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Устанавливает/обновляет гостевой пароль. (для репитеров гости могут отправлять запрос «Get Stats»)';

  @override
  String get repeater_cliHelpSetName => 'Устанавливает имя в оповещениях.';

  @override
  String get repeater_cliHelpSetLat =>
      'Устанавливает широту для карты в оповещениях. (десятичные градусы)';

  @override
  String get repeater_cliHelpSetLon =>
      'Устанавливает долготу для карты в оповещениях. (десятичные градусы)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Устанавливает полностью новые параметры радио и сохраняет их в настройки. Требуется команда «reboot» для применения.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Устанавливает (экспериментально) базовую задержку (>1 для эффекта) для принятых пакетов на основе качества сигнала. Установите 0, чтобы отключить.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Устанавливает множитель времени в эфире для пакета в режиме рассылки и применяет случайную задержку перед пересылкой (чтобы уменьшить коллизии).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'То же, что txdelay, но для случайной задержки пересылки пакетов в прямом режиме.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Включить/выключить мост.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Установить задержку перед ретрансляцией пакетов.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Выбрать, будет ли мост ретранслировать полученные или отправленные пакеты.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Установить скорость последовательного соединения для мостов RS232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Установить секрет моста для мостов ESP-NOW.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Устанавливает пользовательский коэффициент коррекции напряжения батареи (поддерживается только на некоторых платах).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Устанавливает временные параметры радио на заданное число минут, затем возвращает исходные. (НЕ сохраняется в настройки).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Изменяет ACL. Удаляет запись (по префиксу публичного ключа), если «permissions» равен нулю. Добавляет новую запись, если указан полный ключ и он отсутствует в ACL. Обновляет запись по совпадению префикса. Биты прав зависят от роли прошивки, но младшие 2 бита: 0 (Гость), 1 (Только чтение), 2 (Чтение/запись), 3 (Админ)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Получает тип моста: none, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Начинает запись пакетов в файловую систему.';

  @override
  String get repeater_cliHelpLogStop =>
      'Останавливает запись пакетов в файловую систему.';

  @override
  String get repeater_cliHelpLogErase =>
      'Удаляет журналы пакетов из файловой системы.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Показывает список других репитеров, услышанных через оповещения нулевого хопа. Каждая строка: префикс-id-в-hex:временная-метка:snr×4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Удаляет первую подходящую запись (по префиксу публичного ключа в hex) из списка соседей.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'ПРИМЕЧАНИЕ: это специальная многострочная команда. Каждая следующая строка — имя региона (с отступом пробелами для указания иерархии, минимум один пробел). Завершается пустой строкой.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Ищет регион по префиксу имени (или «*» для глобальной области). Отвечает: «-> имя-региона (родитель) \'F\'»';

  @override
  String get repeater_cliHelpRegionPut =>
      'Добавляет или обновляет определение региона с заданным именем.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Удаляет определение региона с заданным именем. (должно точно совпадать и не иметь дочерних регионов)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Разрешает рассылку («F»lood) для заданного региона. («*» для глобальной/устаревшей области)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Запрещает рассылку («F»lood) для заданного региона. (НЕ рекомендуется для глобальной области!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Показывает текущий «домашний» регион. (Пока не используется, зарезервировано на будущее)';

  @override
  String get repeater_cliHelpRegionHomeSet =>
      'Устанавливает «домашний» регион.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Сохраняет список/карту регионов в память.';

  @override
  String get repeater_cliHelpGps =>
      'Показывает статус GPS. Если GPS выключен — отвечает только «off». Если включён — показывает статус, фиксацию, количество спутников.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Переключает состояние питания GPS.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Синхронизирует время ноды с часами GPS.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Устанавливает позицию ноды по координатам GPS и сохраняет в настройки.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Показывает конфигурацию передачи местоположения в анонсированиях:\n- none: не включать местоположение\n- share: передавать GPS-координаты (из SensorManager)\n- prefs: передавать координаты из настроек';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Устанавливает конфигурацию передачи местоположения.';

  @override
  String get repeater_cliHelpIntro =>
      'Нажмите на команду, чтобы вставить её в поле, затем замените части в фигурных скобках. Нажмите кнопку get, чтобы прочитать эту настройку. Это команды прошивки 1.18; в более старой прошивке некоторых из них может не быть.';

  @override
  String get repeater_cliSectionRadio => 'Радио';

  @override
  String get repeater_cliSectionPower => 'Питание';

  @override
  String get repeater_cliSectionRegions => 'Регионы';

  @override
  String get repeater_cliSectionSensors => 'Датчики';

  @override
  String get repeater_cliSectionRoom => 'Сервер комнат';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Отправляет анонс, который слышат только радио в прямой досягаемости. Репитеры его дальше не передают.';

  @override
  String get repeater_cliHelpClockSync =>
      'Ставит часы устройства по времени вашего телефона. Часы можно перевести только вперёд.';

  @override
  String get repeater_cliHelpTime =>
      'Ставит часы на время Unix в секундах. Часы можно перевести только вперёд.';

  @override
  String get repeater_cliHelpBoard =>
      'Показывает производителя и модель платы.';

  @override
  String get repeater_cliHelpGetRole =>
      'Показывает роль прошивки, например репитер или сервер комнат.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Показывает публичный ключ устройства.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Переводит часы назад на май 2024 года и перезагружает устройство. Используйте, когда часы спешат, а затем выполните clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Выключает устройство до нажатия его кнопки или повторной подачи питания. shutdown делает то же самое.';

  @override
  String get repeater_cliHelpStartOta =>
      'Запускает обновление прошивки по воздуху на платах, которые это поддерживают. В ответе сказано, как подключиться.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Публикует сообщение в комнате от имени самого сервера комнат.';

  @override
  String get repeater_cliHelpGetFreq => 'Показывает частоту радио в МГц.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Задаёт мощность передачи LoRa в дБм. Применяется сразу.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Задаёт долю времени, которую радио может тратить на передачу, в процентах. Это тот же коэффициент времени в эфире, только в других единицах.';

  @override
  String get repeater_cliHelpSetCad =>
      'Включает или выключает обнаружение активности в канале: перед передачей радио слушает другие сигналы LoRa.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Включает или выключает повышенное усиление приёма на радио, где оно есть.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Только для радио LR2021: дополнительно слушает ещё до трёх коэффициентов расширения.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Задаёт сведения о владельце, которые устройство по запросу сообщает вместе с именем и версией. Используйте | для новой строки.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Как flood.max, но для пакетов рассылки, отправленных без региона.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Как flood.max, но для анонсов. По умолчанию 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Задаёт, насколько строго репитер отбрасывает пакеты рассылки, которые ходят по кругу. По умолчанию minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Задаёт, сколько байт каждый хоп добавляет к пути пакета: 0 — 1 байт, 1 — 2 байта, 2 — 3 байта.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Заменяет идентичность устройства этим приватным ключом. Чтобы применить, перезагрузите. Старая идентичность будет потеряна, если вы не сохранили её ключ.';

  @override
  String get repeater_cliHelpPower =>
      'Показывает напряжение батареи и подключено ли питание от USB, солнечной панели или другого внешнего источника.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Показывает, включено ли энергосбережение.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Включает или выключает энергосбережение. Платы nRF52 начинают экономить сразу, платы ESP32 — через 2 минуты.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Показывает, есть ли у платы управление питанием.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Показывает, работает ли устройство от внешнего питания или от своей батареи.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Показывает, почему устройство в последний раз запустилось и почему в последний раз выключилось.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Показывает напряжение батареи при последнем запуске устройства.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Показывает версию загрузчика на платах nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Просит репитеры поблизости ответить, чтобы заполнить список соседей.';

  @override
  String get repeater_cliHelpRegions =>
      'Показывает список регионов и в каких из них разрешена рассылка (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Добавляет регионы одной командой: каждое имя встаёт под предыдущее. Напишите name|parent, чтобы поставить следующее имя под этого родителя.';

  @override
  String get repeater_cliHelpRegionList =>
      'Показывает регионы, в которых рассылка разрешена (allowed) или запрещена (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Показывает регион по умолчанию — тот, в котором уходят собственные пакеты рассылки этого устройства.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Задаёт регион по умолчанию или <null>, чтобы его не было. Новое имя добавляется как регион. Сохраняется сразу.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Показывает подробности GPS для поиска проблем.';

  @override
  String get repeater_cliHelpSensorList =>
      'Показывает настройки датчиков платы. Добавьте число, чтобы начать дальше по списку.';

  @override
  String get repeater_cliHelpSensorGet => 'Показывает одну настройку датчика.';

  @override
  String get repeater_cliHelpSensorSet => 'Изменяет одну настройку датчика.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Задаёт канал Wi-Fi для мостов ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Список команд';

  @override
  String get repeater_commandsListNote =>
      'ПРИМЕЧАНИЕ: для большинства команд «set ...» существуют соответствующие команды «get ...».';

  @override
  String get repeater_general => 'Общие';

  @override
  String get repeater_settingsCategory => 'Настройки';

  @override
  String get repeater_bridge => 'Мост';

  @override
  String get repeater_logging => 'Журналирование';

  @override
  String get repeater_neighborsRepeaterOnly => 'Соседи (только для репитеров)';

  @override
  String get repeater_regionNote =>
      'Команды регионов введены для управления определениями регионов и правами доступа.';

  @override
  String get repeater_gpsManagement => 'Управление GPS';

  @override
  String get repeater_gpsNote =>
      'Команда gps введена для управления параметрами, связанными с местоположением.';

  @override
  String get telemetry_requestTimeout => 'Время ожидания телеметрии истекло.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Ошибка загрузки телеметрии: $error';
  }

  @override
  String get telemetry_noData => 'Данные телеметрии недоступны.';

  @override
  String telemetry_updated(String time) {
    return 'Обновлено $time';
  }

  @override
  String get telemetry_thisRepeater => 'Этот репитер';

  @override
  String telemetry_sensor(int channel) {
    return 'Сенсор $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Влажность';

  @override
  String get telemetry_pressureLabel => 'Давление';

  @override
  String get telemetry_lightLabel => 'Освещённость';

  @override
  String get telemetry_batteryLabel => 'Батарея';

  @override
  String get telemetry_voltageLabel => 'Напряжение';

  @override
  String get telemetry_mcuTemperatureLabel => 'Температура МК';

  @override
  String get telemetry_temperatureLabel => 'Температура';

  @override
  String get telemetry_currentLabel => 'Ток';

  @override
  String telemetry_voltageValue(String volts) {
    return '$voltsВ';
  }

  @override
  String telemetry_currentValue(String amps) {
    return '$ampsА';
  }

  @override
  String telemetry_temperatureValue(String celsius, String fahrenheit) {
    return '$celsius°C / $fahrenheit°F';
  }

  @override
  String get neighbors_receivedData => 'Полученные данные о соседях';

  @override
  String get neighbors_requestTimedOut =>
      'Время ожидания данных о соседях истекло.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Ошибка загрузки соседей: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Соседи репитеров';

  @override
  String get neighbors_noData => 'Данные о соседях недоступны.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Неизвестный $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Слушал(а): $time назад';
  }

  @override
  String get channelPath_title => 'Путь пакета';

  @override
  String get channelPath_viewMap => 'Посмотреть на карте';

  @override
  String get channelPath_otherObservedPaths => 'Другие наблюдаемые пути';

  @override
  String get channelPath_repeaterHops => 'Хопы через репитеры';

  @override
  String get channelPath_noHopDetails =>
      'Детали хопов для этого пакета не предоставлены.';

  @override
  String get channelPath_messageDetails => 'Детали сообщения';

  @override
  String get channelPath_senderLabel => 'Отправитель';

  @override
  String get channelPath_timeLabel => 'Время';

  @override
  String get channelPath_repeatsLabel => 'Повторы';

  @override
  String channelPath_pathLabel(int index) {
    return 'Путь $index';
  }

  @override
  String get channelPath_observedLabel => 'Наблюдаемый';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Наблюдаемый путь $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Нет данных о местоположении';

  @override
  String get channelPath_unknownPath => 'Неизвестный';

  @override
  String get channelPath_floodPath => 'Рассылка';

  @override
  String get channelPath_directPath => 'Прямой';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'Осталось $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Слишком длинно для MeshTrax: уйдёт стандартным сообщением';

  @override
  String get chat_standardMode => 'Стандарт';

  @override
  String get chat_switchToStandard =>
      'Отправлять этому контакту стандартные сообщения';

  @override
  String get chat_switchToMeshTrax =>
      'Отправлять этому контакту сообщения MeshTrax';

  @override
  String get chat_sentStandard => 'Стандартное сообщение';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Получено по пути, оставалось: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 из $total хопов';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed из $total хопов';
  }

  @override
  String get channelPath_mapTitle => 'Карта пути';

  @override
  String get channelPath_noRepeaterLocations =>
      'Нет данных о местоположении репитеров для этого пути.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Путь $index (Основной)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Путь';

  @override
  String get channelPath_observedPathHeader => 'Наблюдаемый путь';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Детали хопов для этого пакета недоступны.';

  @override
  String get channelPath_unknownRepeater => 'Неизвестный репитер';

  @override
  String get community_title => 'Сообщество';

  @override
  String get community_create => 'Создать сообщество';

  @override
  String get community_createDesc =>
      'Создать новое сообщество и поделиться через QR-код.';

  @override
  String get community_join => 'Присоединиться';

  @override
  String get community_joinTitle => 'Присоединиться к сообществу';

  @override
  String community_joinConfirmation(String name) {
    return 'Вы хотите присоединиться к сообществу  \"$name\"?';
  }

  @override
  String get community_scanQr => 'Сканировать QR-код сообщества';

  @override
  String get community_scanInstructions =>
      'Наведите камеру на QR-код сообщества';

  @override
  String get community_showQr => 'Показать QR-код';

  @override
  String get community_publicChannel => 'Публичный канал сообщества';

  @override
  String get community_hashtagChannel => 'Хэштег-канал сообщества';

  @override
  String get community_name => 'Имя сообщества';

  @override
  String get community_enterName => 'Введите имя сообщества';

  @override
  String community_created(String name) {
    return 'Сообщество \"$name\" создано';
  }

  @override
  String community_joined(String name) {
    return 'Присоединились к сообществу \"$name\"';
  }

  @override
  String get community_qrTitle => 'Поделиться сообществом';

  @override
  String community_qrInstructions(String name) {
    return 'Отсканируйте этот QR-код, чтобы присоединиться к \"$name\"';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Хэштег-каналы сообщества доступны только его участникам';

  @override
  String get community_invalidQrCode => 'Недопустимый QR-код сообщества';

  @override
  String get community_alreadyMember => 'Уже участник';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Вы уже участник сообщества \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Добавить публичный канал сообщества';

  @override
  String get community_addPublicChannelHint =>
      'Автоматически добавить публичный канал для этого сообщества';

  @override
  String get community_noCommunities =>
      'Вы ещё не присоединились ни к одному сообществу';

  @override
  String get community_scanOrCreate =>
      'Отсканируйте QR-код или создайте сообщество, чтобы начать';

  @override
  String get community_manageCommunities => 'Управление сообществами';

  @override
  String get community_delete => 'Покинуть сообщество';

  @override
  String community_deleteConfirm(String name) {
    return 'Покинуть \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Это также удалит $count канал(ов) и их сообщения.';
  }

  @override
  String community_deleted(String name) {
    return 'Покинули сообщество \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Пересоздать секрет';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Пересоздать секретный ключ для \"$name\"? Все участники должны будут отсканировать новый QR-код для продолжения общения.';
  }

  @override
  String get community_regenerate => 'Пересоздать';

  @override
  String community_secretRegenerated(String name) {
    return 'Секрет пересоздан для \"$name\"';
  }

  @override
  String get community_updateSecret => 'Обновить секрет';

  @override
  String community_secretUpdated(String name) {
    return 'Секрет обновлён для \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Отсканируйте новый QR-код, чтобы обновить секрет для \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Добавить хэштег-канал сообщества';

  @override
  String get community_addHashtagChannelDesc =>
      'Добавить хэштег-канал для этого сообщества';

  @override
  String get community_selectCommunity => 'Выбрать сообщество';

  @override
  String get community_regularHashtag => 'Обычный хэштег';

  @override
  String get community_regularHashtagDesc =>
      'Публичный хэштег (любой может присоединиться)';

  @override
  String get community_communityHashtag => 'Хэштег сообщества';

  @override
  String get community_communityHashtagDesc =>
      'Доступен только участникам сообщества';

  @override
  String community_forCommunity(String name) {
    return 'Для $name';
  }

  @override
  String get listFilter_tooltip => 'Фильтр и сортировка';

  @override
  String get listFilter_sortBy => 'Сортировка по';

  @override
  String get listFilter_latestMessages => 'Последние сообщения';

  @override
  String get listFilter_heardRecently => 'Слышали недавно';

  @override
  String get listFilter_az => 'По алфавиту';

  @override
  String get listFilter_filters => 'Фильтры';

  @override
  String get listFilter_source => 'Источник';

  @override
  String get listFilter_saved => 'Сохранённые';

  @override
  String get listFilter_discovered => 'Обнаруженные';

  @override
  String get listFilter_all => 'Все';

  @override
  String get listFilter_favorites => 'Избранное';

  @override
  String get listFilter_addToFavorites => 'Добавить в избранное';

  @override
  String get listFilter_removeFromFavorites => 'Удалить из избранного';

  @override
  String get listFilter_users => 'Пользователи';

  @override
  String get listFilter_repeaters => 'Репитеры';

  @override
  String get listFilter_roomServers => 'Серверы комнат';

  @override
  String get listFilter_unreadOnly => 'Только непрочитанные';

  @override
  String get listFilter_newGroup => 'Новая группа';

  @override
  String get pathTrace_you => 'Вы';

  @override
  String get pathTrace_failed => 'Путь трассировки не выполнен.';

  @override
  String get pathTrace_notAvailable => 'Трассировка пути недоступна.';

  @override
  String get pathTrace_refreshTooltip => 'Обновить Path Trace';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Одному или нескольким хмелям не указано местоположение!';

  @override
  String get pathTrace_clearTooltip => 'Очистить путь';

  @override
  String get pathTrace_tapDestination =>
      'Нажмите на репитер, до которого хотите дойти.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder выбрал путь. Нажмите «Трассировать», чтобы проверить его.';

  @override
  String get pathTrace_pickWay => 'Нажимайте или вводите репитеры по порядку.';

  @override
  String get pathTrace_pickNext =>
      'Нажмите или введите следующий репитер либо нажмите «Трассировать».';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder пока не знает пути к $name. Нажимайте или вводите репитеры по порядку.';
  }

  @override
  String get pathTrace_to => 'Куда';

  @override
  String get pathTrace_out => 'Туда';

  @override
  String get pathTrace_back => 'Обратно';

  @override
  String get pathTrace_backIsGuess =>
      'Обратно тем же путём: обратный путь пока неизвестен.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Путь $n от Pathfinder';
  }

  @override
  String pathTrace_likely(int percent) {
    return 'Вероятность $percent%';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Туда путём $n из $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Обратно путём $n из $count';
  }

  @override
  String get pathTrace_otherWays => 'Другие пути';

  @override
  String get pathTrace_trace => 'Трассировать';

  @override
  String get pathTrace_chooseMyself => 'Выбрать путь самому';

  @override
  String get pathTrace_letPathfinder => 'Пусть выберет Pathfinder';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder пока не знает пути к $name.';
  }

  @override
  String customPath_to(String name) {
    return 'До $name';
  }

  @override
  String customPath_full(int n) {
    return 'Максимум репитеров в пути: $n.';
  }

  @override
  String get repeaterBox_label => 'Добавить по коду или имени';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Каждый код состоит из $chars символов.';
  }

  @override
  String get repeaterBox_noSuchName => 'Нет репитера с таким именем.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Ни у одного контакта нет кода $code. + всё равно добавит его.';
  }

  @override
  String get pathTrace_backSameWay => 'Вернуться тем же путём';

  @override
  String get pathTrace_levelStrong => 'Сильный';

  @override
  String get pathTrace_levelGood => 'Хороший';

  @override
  String get pathTrace_levelFair => 'Средний';

  @override
  String get pathTrace_levelWeak => 'Слабый';

  @override
  String get pathTrace_levelVeryWeak => 'Плохой';

  @override
  String get pathTrace_waiting => 'Отправлено. Ждём возвращения.';

  @override
  String get pathTrace_notSent => 'Не отправлено';

  @override
  String get pathTrace_showOnMap => 'Показать на карте';

  @override
  String get repeaterPing_pinging => 'Пингование…';

  @override
  String get repeaterPing_again => 'Пинговать снова';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Для трассировки нужны 1- или 2-байтовые коды репитеров. Этот путь записан $width-байтовыми кодами.';
  }

  @override
  String get pathTrace_notSentRefused => 'Радио не приняло трассировку.';

  @override
  String get pathTrace_notSentOffline => 'Нет подключения к радио.';

  @override
  String get pathTrace_tracing => 'Трассировка…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Попытка $n из $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Новая попытка';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Ответа пока нет. Каждый репитер передаёт трассировку только один раз, так что она теряется, если эфир на миг занят.';

  @override
  String get pathTrace_reached => 'Достигнуто';

  @override
  String get pathTrace_noAnswer => 'Нет ответа';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds с · с первой попытки';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds с · попытка $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Трассировка вернулась, когда попытки уже прекратились.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n попытки',
      many: '$n попыток',
      few: '$n попытки',
      one: '$n попытка',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Туда и обратно.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Самое слабое звено — от $from до $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Трассировка не вернулась.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Трассировка не вернулась, и по следующему лучшему пути Pathfinder тоже.';

  @override
  String get pathTrace_again => 'Трассировать снова';

  @override
  String get pathTrace_changeWay => 'Изменить путь';

  @override
  String get contacts_pathTrace => 'Трассировка пути';

  @override
  String get contacts_ping => 'Пинговать';

  @override
  String get contacts_showOnMap => 'Показать на карте';

  @override
  String get contacts_repeaterPathTrace => 'Отследить путь к ретранслятору';

  @override
  String get contacts_repeaterPing => 'Пинговать повторитель';

  @override
  String get contacts_roomPathTrace => 'Трассировка пути к серверу комнаты';

  @override
  String get contacts_roomPing => 'Пинговать сервер комнаты';

  @override
  String get contacts_chatTraceRoute => 'Трассировка маршрута';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Показать маршрут к $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Буфер обмена пуст.';

  @override
  String get contacts_invalidAdvertFormat =>
      'Недействительные контактные данные';

  @override
  String get contacts_contactImported => 'Контакт был импортирован';

  @override
  String get contacts_contactImportFailed => 'Контакт не удалось импортировать';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name уже есть в ваших контактах.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Реклама Zero Hop';

  @override
  String get contacts_floodAdvert => 'Рекламный поток';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Копировать рекламу в буфер обмена';

  @override
  String get contacts_addContactFromClipboard =>
      'Добавить контакт из буфера обмена';

  @override
  String get contacts_ShareContactZeroHop =>
      'Поделиться контактом по объявлению';

  @override
  String get contacts_shareByAdvertFailed =>
      'Радио не смогло поделиться этим контактом. Сначала оно должно услышать его объявление.';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Отправлено сообщение по объявлению.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Не удалось отправить контакт.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Копирование рекламы в буфер обмена не удалось.';

  @override
  String get contacts_addContact => 'Добавить контакт';

  @override
  String get notification_activityTitle => 'Активность MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'сообщений',
      many: 'сообщений',
      few: 'сообщения',
      one: 'сообщение',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'сообщений канала',
      many: 'сообщений канала',
      few: 'сообщения канала',
      one: 'сообщение канала',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'новых узлов',
      many: 'новых узлов',
      few: 'новых узла',
      one: 'новый узел',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Обнаружен новый $contactType';
  }

  @override
  String get notification_receivedNewMessage => 'Получено новое сообщение';

  @override
  String get settings_gpxExportRepeaters =>
      'Экспортировать рипитеры / сервер комнаты в GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Экспортирует ретрансляторы / сервер комнат с местоположением в файл GPX.';

  @override
  String get settings_gpxExportContacts => 'Экспортировать спутников в GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Экспортирует спутников с местоположением в файл GPX.';

  @override
  String get settings_gpxExportAll => 'Экспортировать все контакты в GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Экспортирует все контакты с местоположением в файл GPX.';

  @override
  String get settings_gpxExportSuccess => 'Успешно экспортирован файл GPX.';

  @override
  String get settings_gpxExportNoContacts => 'Нет контактов для экспорта.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Не поддерживается на вашем устройстве/ОС';

  @override
  String get settings_gpxExportError => 'Произошла ошибка при экспорте.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Местоположения повторителей и серверов комнат';

  @override
  String get settings_gpxExportChat => 'Местоположения спутников';

  @override
  String get settings_gpxExportAllContacts => 'Все местоположения контактов';

  @override
  String get settings_gpxExportShareText =>
      'Данные карты экспортированы из MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax экспорт данных карты GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Ближайшие ретрансляторы';

  @override
  String get channelLoad_title => 'Загрузка канала у этого радио';

  @override
  String get channelLoad_measuring => 'Измерение, около 2 минут...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% занято · $errors% ошибок';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get nearbyHelp_tooltip => 'Об этом списке';

  @override
  String get nearbyHelp_intro =>
      'Репитеры, которые ваше радио слышит напрямую, и какие из них слышат вас. Ваши сообщения входят в сеть через один из них.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Просит ответить все репитеры в зоне досягаемости. Ответившие слышат вас прямо сейчас. Репитер отвечает не чаще 4 раз за 2 минуты.';

  @override
  String get nearbyHelp_listHead => 'Список';

  @override
  String get nearbyHelp_answered =>
      'Ответил на последний Discover: слышит вас.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Ответил на один из прежних Discover, но не на последний.';

  @override
  String get nearbyHelp_heardOnly =>
      'Только слышен: ваше радио его слышит, но он не ответил.';

  @override
  String get nearbyHelp_shared =>
      'Услышан по короткому коду, общему для нескольких контактов. Имя курсивом — ближайший из них. Нажмите на строку, чтобы увидеть всех.';

  @override
  String get nearbyHelp_location => 'Его местоположение известно.';

  @override
  String get nearbyHelp_regions =>
      'Регионы, которые он передаёт; запрашиваются после запущенного вами Discover.';

  @override
  String get nearbyHelp_up =>
      'Вверх: насколько хорошо он слышал вас. SNR в дБ, чем больше, тем лучше.';

  @override
  String get nearbyHelp_down =>
      'Вниз: насколько хорошо вы слышите его. SNR в дБ, чем больше, тем лучше.';

  @override
  String get nearbyHelp_tap => 'Нажмите на репитер, чтобы войти в него.';

  @override
  String get channelLoad_helpTitle => 'Загрузка канала';

  @override
  String get channelLoad_helpBusy =>
      '«Занято» — какую долю времени это радио слышит канал занятым.';

  @override
  String get channelLoad_helpTick =>
      'Полоса показывает последние 5 минут. Черта поперёк неё — последний час.';

  @override
  String get channelLoad_helpLimit =>
      'Радио в сети mesh не ждут своей очереди, поэтому пакеты начинают сталкиваться задолго до заполнения канала. Выше 25% сеть замедляется. Выше 40% многие сообщения теряются.';

  @override
  String get channelLoad_helpErrors =>
      'Ошибки — это пакеты, которые радио услышало, но не смогло прочитать, чаще всего из-за столкновений или слабого сигнала.';

  @override
  String get channelLoad_helpHere =>
      'Всё это — картина с вашего радио там, где оно сейчас. Место важно: переместите его, и список и загрузка изменятся. Репитер на холме слышит больше сети и может быть гораздо загруженнее.';

  @override
  String get snrIndicator_lastSeen => 'Последний раз видели';

  @override
  String get contactsSettings_title => 'Настройки контактов';

  @override
  String get contactsSettings_autoAddTitle => 'Автоматическое обнаружение';

  @override
  String get contactsSettings_otherTitle =>
      'Другие настройки, связанные с контактами';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Автоматически добавлять пользователей';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Разрешить компаньону автоматически добавлять обнаруженных пользователей';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Автоматически добавлять ретрансляторы';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Разрешить спутнику автоматически добавлять обнаруженные ретрансляторы';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Автоматически добавлять серверы комнат';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Разрешить компаньону автоматически добавлять обнаруженные сервера комнат.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Автоматически добавлять датчики';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Разрешить компаньону автоматически добавлять обнаруженные датчики';

  @override
  String get contactsSettings_overwriteOldestTitle =>
      'Перезаписать самое старое';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Когда список контактов заполнен, будет заменен самый старый контакт, который не находится в избранном.';

  @override
  String get discoveredContacts_Title => 'Обнаруженные контакты';

  @override
  String get discoveredContacts_noMatching => 'Нет совпадающих контактов';

  @override
  String get listFilter_searchHint => 'Поиск...';

  @override
  String get discoveredContacts_searchHint => 'Найденные контакты поиска';

  @override
  String get discoveredContacts_contactAdded => 'Контакт добавлен';

  @override
  String get discoveredContacts_addContact => 'Добавить контакт';

  @override
  String get discoveredContacts_deleteContact => 'Удалить контакт';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Удалить обнаруженные контакты';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Вы уверены, что хотите удалить все обнаруженные контакты?';

  @override
  String get chat_sendCooldown =>
      'Пожалуйста, подождите немного, прежде чем отправлять сообщение снова.';

  @override
  String get chat_notConnected =>
      'Нет подключения к радио. Сообщение не отправлено.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Перейти к самому старому непрочитанному сообщению';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'При открытии чата с непрочитанными сообщениями, прокрутите страницу, чтобы увидеть первое непрочитанное сообщение, а не последнее.';

  @override
  String get appSettings_languageHu => 'Венгерский';

  @override
  String get appSettings_languageJa => 'Японский';

  @override
  String get appSettings_languageKo => 'Корейский';

  @override
  String get radioStats_screenTitle => 'Статистика радиовещания';

  @override
  String get radioStats_notConnected =>
      'Подключитесь к устройству, чтобы просмотреть статистику радио.';

  @override
  String get radioStats_firmwareTooOld =>
      'Для работы радиостатистики требуется установленная версия прошивки v8 или более новая.';

  @override
  String get radioStats_waiting => 'Ожидаем данных…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Уровень шума: $noiseDbm дБм';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Последнее значение RSSI: $rssiDbm дБм';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Последнее значение SNR: $snr дБ';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Время эфира на телеканале TX (общее): $seconds секунд';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Общее время использования RX (в секундах): $seconds с';
  }

  @override
  String get radioStats_chartCaption =>
      'Уровень шума (дБм) на основе последних измерений.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Уровень шума: $noiseDbm дБм';
  }

  @override
  String get radioStats_stripWaiting => 'Получение данных о радио…';

  @override
  String get radioStats_settingsTile => 'Статистика радиовещания';

  @override
  String get radioStats_settingsSubtitle =>
      'Уровень шума, RSSI, SNR и время передачи';

  @override
  String get translation_title => 'Перевод';

  @override
  String get translation_enableTitle => 'Включить перевод';

  @override
  String get translation_enableSubtitle =>
      'Переводить входящие сообщения и позволять предварительный перевод перед отправкой.';

  @override
  String get translation_composerTitle => 'Переводить перед отправкой';

  @override
  String get translation_composerSubtitle =>
      'Управляет исходным состоянием значка перевода, предоставляемого редактором.';

  @override
  String get translation_targetLanguage => 'Целевой язык';

  @override
  String get translation_useAppLanguage => 'Используйте язык приложения';

  @override
  String get translation_downloadedModelLabel => 'Загруженная модель';

  @override
  String get translation_presetModelLabel =>
      'Предопределенная модель от Hugging Face';

  @override
  String get translation_manualUrlLabel => 'Ссылка на руководство';

  @override
  String get translation_downloadModel => 'Скачать модель';

  @override
  String get translation_downloading => 'Загрузка...';

  @override
  String get translation_working => 'Работа...';

  @override
  String get translation_stop => 'Прекратите';

  @override
  String get translation_mergingChunks =>
      'Объединение скачанных фрагментов в один финальный файл...';

  @override
  String get translation_downloadedModels => 'Загруженные модели';

  @override
  String get translation_deleteModel => 'Удалить модель';

  @override
  String get translation_modelDownloaded => 'Модель перевода загружена.';

  @override
  String get translation_downloadStopped => 'Процесс загрузки был прерван.';

  @override
  String translation_downloadFailed(String error) {
    return 'Не удалось скачать: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Сначала введите URL модели.';

  @override
  String get scanner_linuxPairingShowPin => 'Показать PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Скрыть PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'PIN‑код сопряжения Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Введите PIN‑код для $deviceName (оставьте пустым, если нет).';
  }

  @override
  String get translation_messageTranslation => 'Перевод сообщения';

  @override
  String get translation_translateBeforeSending => 'Перевести перед отправкой';

  @override
  String get translation_composerEnabledHint =>
      'Сообщения будут переведены перед отправкой.';

  @override
  String get translation_composerDisabledHint =>
      'Отправляйте сообщения на языке, в котором они были изначально набраны.';

  @override
  String translation_translateTo(String language) {
    return 'Перевести на $language';
  }

  @override
  String get translation_translationOptions => 'Варианты перевода';

  @override
  String get translation_systemLanguage => 'Язык системы';

  @override
  String get routing_title => 'Маршрутизация';

  @override
  String routing_route(String route) {
    return 'Сохранённый маршрут: $route';
  }

  @override
  String get routing_noRoute =>
      'пока нет — следующее сообщение уйдёт рассылкой и найдёт его';

  @override
  String get routing_noRoutePathfinder => 'пока нет';

  @override
  String get routing_auto => 'Автоматически';

  @override
  String get routing_autoSubtitle =>
      'Использовать маршрут, сохранённый в радио. Рекомендуется.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder включён: сначала пробует изученные маршруты';

  @override
  String get routing_flood => 'Всегда рассылкой';

  @override
  String get routing_floodSubtitle => 'Каждое сообщение уходит во всю сеть';

  @override
  String get routing_custom => 'Свой маршрут';

  @override
  String get routing_customSubtitle => 'Выберите репитеры сами';

  @override
  String get routing_forget => 'Сбросить маршрут';

  @override
  String get routing_forgetDone =>
      'Маршрут сброшен. Следующее сообщение уйдёт рассылкой и найдёт новый.';

  @override
  String get routing_forgetDonePathfinder => 'Маршрут сброшен.';

  @override
  String get routing_pathfinder => 'Что знает Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Репитеры, которые слышат вас и их, и изученные маршруты туда и обратно';

  @override
  String get path_direct => 'Напрямую — без репитеров';

  @override
  String get path_directSubtitle => 'Только если контакт слышит само это радио';

  @override
  String get chat_kindFlood => 'рассылка';

  @override
  String get chat_kindDirect => 'напрямую';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'хопов',
      many: 'хопов',
      few: 'хопа',
      one: 'хоп',
    );
    return 'маршрут ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'В очереди';

  @override
  String get chat_channelNoSign => 'Отправлено · не видно, кто получил';

  @override
  String chat_sentByItsClock(String time) {
    return 'отправлено $time по часам отправителя';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'Радио $name отправляет короткие коды репитеров (1 байт). Pathfinder не сможет изучить маршруты к этому контакту, пока его радио не перейдёт на 2-байтовые коды.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Отправка · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Повтор · $kind · попытка $attempt из $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Получено · $kind · $secs с';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Получено с попытки $attempt · $kind · $secs с';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Получено с опозданием · $kind · $secs с';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Получено · $secs с';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'попыток',
      many: 'попыток',
      few: 'попыток',
      one: 'попытки',
    );
    return 'Не доставлено после $attempts $_temp0 · нажмите, чтобы повторить';
  }

  @override
  String get chat_statusFailedShort =>
      'Не доставлено · нажмите, чтобы повторить';

  @override
  String get chat_resending => 'Повторная отправка';

  @override
  String get pathfinderHelp_title => 'Что делает Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'Ваше радио помнит один маршрут к каждому контакту. Если сообщение по этому маршруту не доходит, MeshTrax вместо этого отправляет его рассылкой во всю сеть. Pathfinder слушает всё, что слышит радио: анонсы репитеров, разговоры в каналах, чужие сообщения. Из этого он строит карту: какие репитеры слышат друг друга, какие слышат вас и какие — каждого из ваших контактов.';

  @override
  String get pathfinderHelp_how =>
      'Когда вы отправляете сообщение, Pathfinder сначала пробует свой лучший маршрут, затем следующий по качеству и только в крайнем случае отправляет рассылкой. Янтарный значок маршрута отмечает сообщение, отправленное по маршруту Pathfinder.';

  @override
  String get pathfinderHelp_learning =>
      'Ему нужно время. Новая карта пока ничего не знает, поэтому поначалу ваши сообщения отправляются рассылкой, пока он не узнает маршрут. Через несколько часов прослушивания на одном месте он начинает предлагать маршруты, а каждая доставка или неудача учит его чему-то новому. В первый день многого от него не ждите, а на каждом новом месте — снова меньше.';

  @override
  String get pathfinderHelp_discover =>
      'Если Pathfinder не уверен, какие репитеры слышат вас здесь, он отправляет один короткий запрос Discover (не чаще одного раза в 10 минут и только после неудачной отправки). С радио, у которого есть GPS, он также запоминает на этом телефоне, какие репитеры слышали вас в каждой зоне размером около 500 м, но ваше точное местоположение не сохраняет.';

  @override
  String get pathfinderHelp_off =>
      'Если выключить Pathfinder, радио будет прокладывать маршруты точно так же, как раньше.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Больше не показывать';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Изучает маршруты по всему, что слышит радио, и при отправке ЛС сначала пробует лучшие из них. Янтарный значок маршрута отмечает сообщение, отправленное по маршруту Pathfinder.';

  @override
  String get map_routeAndTrace => 'Маршрут и трассировка';

  @override
  String get map_pathfinderTrace => 'Трассировка туда и обратно';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Туда — по лучшему маршруту Pathfinder, обратно — по его лучшему обратному маршруту';

  @override
  String get map_routeBackMirrored =>
      'Обратный маршрут пока неизвестен — возврат тем же путём';

  @override
  String get map_traceHelpTitle => 'Кнопки трассировки пути';

  @override
  String get map_traceHelpCustom => 'Введите или выберите репитеры сами.';

  @override
  String get map_traceHelpRun =>
      'Отправляет трассировку в одну сторону через выбранные репитеры.';

  @override
  String get map_traceHelpThereAndBack => 'Туда и обратно';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Отправляет трассировку туда, а затем обратно через те же репитеры в обратном порядке.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder выбирает лучший маршрут через два последних выбранных репитера и лучший маршрут обратно к вам. Результат показывает Pathfinder, какие связи действительно работают. Нужно выбрать два репитера.';

  @override
  String get map_traceHelpRemoveLast => 'Убирает последний репитер из пути.';

  @override
  String get map_traceHelpCancel =>
      'Прекращает построение трассировки. Показывается, пока не выбран ни один репитер.';

  @override
  String get chat_resendingByRoute =>
      'Повторная отправка по заданному маршруту';

  @override
  String get room_mute => 'Отключить уведомления комнаты';

  @override
  String get room_unmute => 'Включить уведомления комнаты';

  @override
  String get room_roleAdmin => 'админ';

  @override
  String get room_roleMember => 'участник';

  @override
  String get room_roleReadOnly => 'только чтение';

  @override
  String room_clockOff(int minutes) {
    return 'Часы комнаты расходятся примерно на $minutes мин — время сообщений может быть неверным';
  }

  @override
  String get room_fixClock => 'Исправить часы';

  @override
  String get room_clockSyncSent => 'Синхронизация часов отправлена комнате';

  @override
  String get room_readOnlyNotice =>
      'Только чтение: комната не приняла ваш пароль, ваши сообщения не дойдут до других участников.';

  @override
  String get room_postAnnouncement => 'Опубликовать объявление';

  @override
  String get room_postAnnouncementSubtitle =>
      'Отправить сообщение от имени комнаты всем участникам';

  @override
  String get room_announcementSent => 'Объявление опубликовано';

  @override
  String get room_announcementFailed => 'Не удалось опубликовать объявление';

  @override
  String get room_users => 'Пользователи комнаты';

  @override
  String get room_usersSubtitle => 'Просмотр админов и назначение ролей';

  @override
  String get room_usersAdminsNote =>
      'Комната показывает только админов. Участники с паролем комнаты не отображаются.';

  @override
  String get room_usersLoadFailed => 'Не удалось загрузить список админов';

  @override
  String get room_setUserRole => 'Назначить роль';

  @override
  String get room_removeAccess => 'Убрать доступ';

  @override
  String get room_removeOnlyUnknown =>
      'Этого пользователя нет в контактах — его можно только удалить, но не изменить.';

  @override
  String get room_roleUpdated => 'Роль обновлена';

  @override
  String get room_roleUpdateFailed => 'Не удалось изменить роль';

  @override
  String get room_postsStored => 'Сохранённые сообщения';

  @override
  String get room_postsDelivered => 'Доставленные сообщения';

  @override
  String get room_reloadPosts => 'Перезагрузить последние сообщения';

  @override
  String get room_reloadPostsExplain =>
      'Просит комнату снова отправить последние сообщения (хранится до 32). Потребуется пароль комнаты. Уже полученные сообщения сохранятся.';

  @override
  String get room_reloadFailed => 'Не удалось сбросить комнату на радио';

  @override
  String get companionCli_title => 'Командная строка';

  @override
  String get companionCli_settingsSubtitle =>
      'Текстовые команды для этого радио';

  @override
  String get companionCli_rebooting => 'Перезапуск радио…';

  @override
  String get companionCli_cancelled => 'Отменено';

  @override
  String get companionCli_poweringOff => 'Выключение радио…';

  @override
  String get companionCli_noReply => 'Радио не отвечает. Попробуйте снова.';

  @override
  String get companionCli_powerOffTitle => 'Выключить радио?';

  @override
  String get companionCli_powerOffBody =>
      'Оно останется выключенным, пока вы не нажмёте его кнопку или не подключите питание.';

  @override
  String get companionCli_powerOff => 'Выключить';

  @override
  String get companionCli_quickBoard => 'Плата';

  @override
  String get companionCli_quickWifiStatus => 'Статус Wi‑Fi';

  @override
  String get companionCli_quickWifiAddress => 'Адрес Wi‑Fi';

  @override
  String get companionCli_helpBoard =>
      'Показывает производителя и модель платы.';

  @override
  String get companionCli_helpReboot => 'Перезапускает радио.';

  @override
  String get companionCli_helpPowerOff => 'Выключает радио.';

  @override
  String get companionCli_helpSetPin =>
      'Задаёт PIN для сопряжения Bluetooth. Применяется после перезапуска.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Задаёт число часов, добавляемых к UTC, для часов на экране самого радио (от -12 до +14).';

  @override
  String get companionCli_helpSetTx =>
      'Задаёт мощность передачи в дБм. Применяется сразу.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Задаёт порог помех в дБ. 0 отключает обнаружение помех.';

  @override
  String get companionCli_helpSetCad =>
      'Слушает другие радио перед отправкой (обнаружение активности в канале).';

  @override
  String get companionCli_helpSetRxGain =>
      'Повышенное усиление приёма на радио SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Байт на репитер в маршруте: 0 = 1 байт, 1 = 2 байта, 2 = 3 байта.';

  @override
  String get companionCli_helpWifiStatus =>
      'Показывает, подключено ли радио к сети Wi‑Fi.';

  @override
  String get companionCli_helpWifiIp => 'Показывает адрес радио в сети Wi‑Fi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Задаёт имя сети Wi‑Fi. Применяется после перезапуска.';

  @override
  String get companionCli_helpWifiPwd =>
      'Задаёт пароль Wi‑Fi. Применяется после перезапуска.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Включает (1) или выключает (0) Wi‑Fi. Применяется после перезапуска.';

  @override
  String get companionCli_helpWifiClear =>
      'Забывает сеть Wi‑Fi. Применяется после перезапуска.';

  @override
  String get companionCli_remoteNoReply =>
      'Нет ответа. Другому радио нужна прошивка 1.18 или новее, и оно должно разрешать вам пользоваться его командной строкой.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Отправлено. Радио не отвечает на перезапуск или выключение.';

  @override
  String companionCli_blocked(String name, String command) {
    return 'Попытка от $name использовать командную строку вашего радио: «$command». Не разрешено.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Попытка использовать командную строку вашего радио: «$command». Не разрешено.';
  }

  @override
  String get contact_remoteCli => 'Разрешить удалённую командную строку';

  @override
  String get contact_remoteCliSubtitle =>
      'Этот контакт сможет выполнять команды на вашем радио';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Дать $name управлять вашим радио?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name сможет менять настройки вашего радио, читать ваш пароль Wi‑Fi, переименовывать радио, перезапускать и выключать его. Разрешайте только тому, кому полностью доверяете.';
  }

  @override
  String get contact_remoteCliAllow => 'Разрешить';

  @override
  String get connection_secondApp =>
      'К этому радио подключено другое приложение. Сообщения и настройки могут перепутаться. Закройте другое приложение.';

  @override
  String get wifi_title => 'Wi‑Fi';

  @override
  String get wifi_settingsSubtitle => 'Сеть, пароль и подключение';

  @override
  String get wifi_use => 'Использовать Wi‑Fi';

  @override
  String get wifi_networkName => 'Имя сети';

  @override
  String get wifi_password => 'Пароль';

  @override
  String get wifi_passwordUnchanged => 'Без изменений';

  @override
  String get wifi_showPassword => 'Показать пароль';

  @override
  String get wifi_nameMissing => 'Введите имя сети';

  @override
  String get wifi_nameTooLong => 'Имя сети слишком длинное (не более 32 байт)';

  @override
  String get wifi_passwordTooLong =>
      'Пароль слишком длинный (не более 63 байт)';

  @override
  String get wifi_savedRestart =>
      'Сохранено. Изменения Wi‑Fi применятся после перезапуска радио.';

  @override
  String get wifi_forget => 'Забыть сеть';

  @override
  String get wifi_forgetConfirm =>
      'Забыть эту сеть Wi‑Fi? После перезапуска радио перестанет использовать Wi‑Fi.';

  @override
  String wifi_notAccepted(String reply) {
    return 'Радио не приняло это: $reply';
  }

  @override
  String get wifi_noReply => 'Радио не отвечает. Попробуйте снова.';

  @override
  String get wifi_restartTitle => 'Перезапустить радио?';

  @override
  String get wifi_later => 'Позже';

  @override
  String get wifi_loadFailed =>
      'Не удалось прочитать настройки Wi‑Fi из радио.';

  @override
  String wifi_connectedTo(String address) {
    return 'Подключено · $address';
  }

  @override
  String get wifi_notConnected => 'Нет подключения к Wi‑Fi';

  @override
  String wifi_portNote(int port) {
    return 'Приложения в той же сети могут подключиться через порт $port';
  }

  @override
  String get wifi_connectOverWifi => 'Подключиться по Wi‑Fi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax отключится от этого радио и откроет экран TCP с уже заполненными адресом $address и портом $port. Там нажмите «Коннект».';
  }

  @override
  String get wifi_noteRestart =>
      'Изменения применятся после перезапуска радио.';

  @override
  String get wifi_noteSecurity =>
      'Любой в вашей сети Wi‑Fi может подключиться к радио через порт 5000. Пароля для этого нет.';

  @override
  String get wifi_noteBattery =>
      'Wi‑Fi не даёт радио засыпать, поэтому батарея садится быстрее.';

  @override
  String get wifi_noteWrongPassword =>
      'Если пароль неверный, радио продолжает пытаться каждые несколько секунд. Bluetooth продолжает работать.';

  @override
  String get room_selfDemoteWarning =>
      'Вы меняете собственный доступ. Если вы лишитесь роли админа, вернуть её сможет только консоль комнаты.';

  @override
  String get scanner_offlineMaps => 'Офлайн-карты';

  @override
  String get appSettings_offlineMaps => 'Офлайн-карты';

  @override
  String get appSettings_offlineMapsNone => 'Ничего не скачано';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count регионов',
      many: '$count регионов',
      few: '$count региона',
      one: '$count регион',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count районов морских карт',
      many: '$count районов морских карт',
      few: '$count района морских карт',
      one: '$count район морских карт',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступно $count обновлений',
      many: 'Доступно $count обновлений',
      few: 'Доступно $count обновления',
      one: 'Доступно $count обновление',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Скачивать только по Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle => 'Загрузки ждут Wi‑Fi';

  @override
  String get offlineMaps_title => 'Офлайн-карты';

  @override
  String get offlineMaps_tabMaps => 'Карты';

  @override
  String get offlineMaps_tabCharts => 'Морские карты';

  @override
  String get offlineMaps_chartsNotice => 'Не для навигации · Почему?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Рекомендуемые · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Районы карт по побережьям';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count районов',
      many: '$count районов',
      few: '$count района',
      one: '$count район',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Скачано: $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get offlineMaps_selectAll => 'Выбрать все';

  @override
  String get offlineMaps_clearSelection => 'Сбросить';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Также в: $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Пока недоступно';

  @override
  String get offlineMaps_chartsHint =>
      'Карты NOAA выбираются по побережьям на вкладке «Морские карты».';

  @override
  String offlineMaps_chartsName(String area) {
    return '$area — карты NOAA';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count районов',
      many: '$count районов',
      few: '$count района',
      one: '$count район',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Скачанные';

  @override
  String get offlineMaps_refresh => 'Проверить новые карты';

  @override
  String get offlineMaps_loading => 'Загрузка списка карт…';

  @override
  String get offlineMaps_serverError => 'Сервер карт недоступен';

  @override
  String get offlineMaps_unavailable => 'Карт пока нет';

  @override
  String get offlineMaps_unavailableHint => 'Проверьте позже.';

  @override
  String get offlineMaps_chartsUnavailable => 'Карт NOAA пока нет';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Показан список от $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Обновите MeshTrax, чтобы получить новейшие карты.';

  @override
  String get offlineMaps_world => 'Мир';

  @override
  String get offlineMaps_suggested => 'Рекомендуемые';

  @override
  String get offlineMaps_regions => 'Регионы';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Регионы: $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return 'Внутри: $count';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return 'Офлайн-карты на этом устройстве: $size';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return 'Офлайн-карты на SD-карте: $size';
  }

  @override
  String get offlineMaps_storeOn => 'Где хранить карты';

  @override
  String get offlineMaps_storeOnCard => 'SD-карта';

  @override
  String get offlineMaps_storeOnPhone => 'Этот телефон';

  @override
  String offlineMaps_spaceFree(String size) {
    return 'Свободно $size';
  }

  @override
  String get offlineMaps_cardNotIn => 'Нет в телефоне';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Перенос карт на SD-карту: $done из $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Перенос карт на этот телефон: $done из $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Карты скопированы. Закройте MeshTrax и откройте снова, чтобы завершить перенос.';

  @override
  String get offlineMaps_moveWaiting =>
      'Карты скопированы. Чтобы завершить перенос, дождитесь окончания загрузок карт или отмените их, затем закройте MeshTrax и откройте снова.';

  @override
  String get offlineMaps_moveReopen =>
      'Закройте MeshTrax и откройте снова, чтобы хранить карты на этом телефоне.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Недостаточно места для переноса карт: нужно $needed, свободно $free.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Недостаточно места для скачивания: нужно $needed, свободно $free.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Перенос карт прерван: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'SD-карта с вашими картами не вставлена в телефон. Вставьте её и снова откройте MeshTrax или храните карты на этом телефоне.';

  @override
  String get offlineMaps_cardTakenOut =>
      'SD-карту с вашими картами извлекли. Вставьте её, затем закройте MeshTrax и откройте снова.';

  @override
  String get offlineMaps_cardBack =>
      'SD-карта снова на месте. Закройте MeshTrax и откройте снова, чтобы использовать карты с неё.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Загрузки ждут: SD-карта с вашими картами извлечена.';

  @override
  String offlineMaps_updates(int count) {
    return 'Обновления ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Обновить все ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Скачивание';

  @override
  String get offlineMaps_update => 'Обновить';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Скачано $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Есть обновление';

  @override
  String get offlineMaps_otherFiles => 'Другие файлы карт';

  @override
  String get offlineMaps_emptyTitle => 'Офлайн-карт пока нет';

  @override
  String get offlineMaps_emptyBody =>
      'Скачайте регион, чтобы пользоваться картой без подключения.';

  @override
  String get offlineMaps_findMaps => 'Найти карты';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Освободится $size. Позже можно скачать снова.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Освободится $size. Его нет в каталоге карт, поэтому скачать его снова нельзя.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return 'Удалено: $name';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done из $total';
  }

  @override
  String get offlineMaps_kindMap => 'Карта';

  @override
  String get offlineMaps_kindMapDetail => 'OpenStreetMap: улицы, тропы, места';

  @override
  String get offlineMaps_kindContours => 'Горизонтали';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Линии высот, также используются для прямой видимости';

  @override
  String get offlineMaps_kindUsgs => 'Топокарта USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Тропы, ручьи, заповедники';

  @override
  String get offlineMaps_kindTerrain => 'Отмывка рельефа';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Холмы и горы с тенями под картой';

  @override
  String get offlineMaps_kindCharts => 'Морские карты NOAA';

  @override
  String get offlineMaps_usOnly => 'Только США';

  @override
  String offlineMaps_download(String size) {
    return 'Скачать $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Скачать';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Большая загрузка ($size). Используйте Wi‑Fi и держите устройство на зарядке.';
  }

  @override
  String get offlineMaps_waiting => 'Ожидание…';

  @override
  String get offlineMaps_checking => 'Проверка загрузки…';

  @override
  String get offlineMaps_retrying => 'Повтор…';

  @override
  String offlineMaps_failed(String error) {
    return 'Ошибка загрузки: $error';
  }

  @override
  String get offlineMaps_pause => 'Пауза';

  @override
  String get offlineMaps_resume => 'Продолжить';

  @override
  String get offlineMaps_deleteRegion => 'Удалить регион';

  @override
  String get offlineMaps_notInCatalogue => 'Недоступно для этого региона';

  @override
  String get offlineMaps_notificationRunning => 'Скачивание';

  @override
  String get offlineMaps_notificationPaused => 'Загрузка приостановлена';

  @override
  String get offlineMaps_notificationFailed => 'Не удалось скачать';

  @override
  String get map_notForNavigation => 'Не для навигации';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax рисует эти карты по данным NOAA, чтобы вы видели воду вокруг ваших радио и могли планировать. Это не официальные карты. Не прокладывайте по ним курс.';

  @override
  String get map_chartsNoticeWhy => 'Почему:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Они устаревают. NOAA постоянно исправляет свои карты, а скачанная карта не меняется, пока вы не обновите её в разделе «Офлайн-карты».';

  @override
  String get map_chartsNoticeLeftOut =>
      'На них показано не всё. Многие условные знаки, секторы огней и примечания не рисуются, а часть подписей видна только при увеличении.';

  @override
  String get map_chartsNoticePositions =>
      'Координаты могут быть неточными или устаревшими. GPS может ошибаться на 10 м (30 футов) и больше, а нода находится там, откуда сообщила о себе в последний раз.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax — не сертифицированный картплоттер.';

  @override
  String get map_chartsNoticeUse =>
      'Для навигации используйте официальные актуальные карты NOAA (бумажные или ENC от NOAA в сертифицированном картплоттере) с последними Извещениями мореплавателям.';

  @override
  String get map_downloadForDetail =>
      'Скачайте регион, чтобы видеть подробности';

  @override
  String get map_noCharts => 'Здесь нет морских карт';

  @override
  String get map_myLocation => 'Моё местоположение';

  @override
  String get map_zoomIn => 'Увеличить';

  @override
  String get map_zoomOut => 'Уменьшить';

  @override
  String get gps_on => 'GPS вкл.';

  @override
  String get gps_off => 'GPS выкл.';

  @override
  String get gps_noPosition =>
      'Местоположения пока нет. На открытом месте первое определение может занять несколько минут.';

  @override
  String get gps_position => 'Координаты';

  @override
  String get gps_altitude => 'Высота';

  @override
  String get gps_turnOnTitle => 'Включить GPS?';

  @override
  String get gps_turnOnBody =>
      'GPS радио выключен. Определение позиции может занять несколько минут.';

  @override
  String get gps_turnOn => 'Включить';

  @override
  String get gps_notNow => 'Не сейчас';

  @override
  String get map_zoomInForCharts => 'Увеличьте, чтобы увидеть морские карты';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Скачать $region · $size';
  }

  @override
  String get mapLayers_title => 'Слои карты';

  @override
  String get mapLayers_mapType => 'Тип карты';

  @override
  String get mapLayers_standard => 'Стандартная';

  @override
  String get mapLayers_usgs => 'Топокарта USGS';

  @override
  String get mapLayers_charts => 'Морские карты';

  @override
  String get mapLayers_notDownloaded => 'Не скачано';

  @override
  String get mapLayers_details => 'Детали карты';

  @override
  String get mapLayers_contours => 'Горизонтали';

  @override
  String get mapLayers_hillShading => 'Отмывка рельефа';

  @override
  String get mapLayers_places => 'Места';

  @override
  String get mapLayers_parks => 'Парки';

  @override
  String get mapLayers_dark => 'Тёмная карта';

  @override
  String get mapLayers_downloadedAreas => 'Скачанные области';

  @override
  String get mapLayers_nodes => 'Ноды';

  @override
  String get mapLayers_pins => 'Метки';

  @override
  String get mapLayers_guessed => 'Предполагаемые';

  @override
  String get mapLayers_moreFilters => 'Другие фильтры';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Последняя активность, префикс ключа, пересечения';

  @override
  String get map_legend => 'Легенда';

  @override
  String get scanner_map => 'Карта';

  @override
  String get structured_openMap => 'Открыть карту';

  @override
  String get structured_addToCalendar => 'Добавить в календарь';

  @override
  String get structured_details => 'Подробности';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Событие';

  @override
  String get structured_notice => 'Объявление';

  @override
  String get structured_repeaterStatus => 'Состояние репитеров';

  @override
  String get repeaterStatus_stateCritical => 'критический';

  @override
  String get repeaterStatus_stateVeryLow => 'очень низкий';

  @override
  String get repeaterStatus_stateLow => 'низкий';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'ждёт своего объявления';

  @override
  String get repeaterStatus_unreachable => 'недоступен';

  @override
  String get repeaterStatus_noReading => 'нет показаний';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'ретрансляция вкл.';

  @override
  String get repeaterStatus_repeatOff => 'ретрансляция выкл.';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count мин';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count ч';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count д';
  }

  @override
  String repeaterStatus_ago(String time) {
    return '$time назад';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'следующий опрос через $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пропущенного опроса',
      many: '$count пропущенных опросов',
      few: '$count пропущенных опроса',
      one: '$count пропущенный опрос',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'был $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'последний уровень $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'для $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'показание $value отброшено';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Страница $page из $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Только симуляция';

  @override
  String get structured_allDay => 'Весь день';

  @override
  String get structured_calendarFailed => 'Не удалось открыть календарь';

  @override
  String get structured_today => 'Сегодня';

  @override
  String get structured_tomorrow => 'Завтра';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Через $count дней',
      many: 'Через $count дней',
      few: 'Через $count дня',
      one: 'Через $count день',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Прошло';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'День $day из $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дней',
      many: '$count дней',
      few: '$count дня',
      one: '$count день',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Дата окончания';

  @override
  String get dialog_eventSameDay => 'Тот же день';

  @override
  String get structured_map => 'Карта';

  @override
  String get structured_navigate => 'Навигация';

  @override
  String get route_otherApp => 'Открыть в другом приложении';

  @override
  String get navigate_otherApp => 'Другое приложение';

  @override
  String get navigate_showDownload => 'Показать загрузку';

  @override
  String get navigate_pickStart => 'Выбрать старт';

  @override
  String navigate_routingMissing(String region) {
    return 'Офлайн-маршрутов для $region нет на этом телефоне.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Размер загрузки — $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Для этой области пока нет офлайн-маршрутов.';

  @override
  String get navigate_noPosition =>
      'Нет GPS-позиции. Выберите старт на карте или используйте другое приложение.';

  @override
  String get structured_channel => 'Канал';

  @override
  String get structured_contact => 'Контакт';

  @override
  String get structured_room => 'Комната';

  @override
  String get structured_repeater => 'Репитер';

  @override
  String get structured_sensor => 'Сенсор';

  @override
  String get structured_joinChannel => 'Присоединиться к каналу';

  @override
  String get structured_addContact => 'Добавить контакт';

  @override
  String get structured_addRoom => 'Добавить комнату';

  @override
  String get structured_addRepeater => 'Добавить репитер';

  @override
  String get structured_addSensor => 'Добавить сенсор';

  @override
  String get structured_open => 'Открыть чат';

  @override
  String get structured_added => 'Добавлено';

  @override
  String get tray_add => 'Добавить';

  @override
  String get tray_myLocation => 'Моё местоположение';

  @override
  String get tray_pointOnMap => 'Точка на карте';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Событие';

  @override
  String get tray_notice => 'Объявление';

  @override
  String get tray_noRadioPosition =>
      'У вашего радио пока нет местоположения. Выберите его на карте.';

  @override
  String get location_sendPositionOnly => 'Только позиция';

  @override
  String get location_sendWithMotion => 'Позиция, курс, скорость и высота';

  @override
  String get location_time => 'Время';

  @override
  String get location_timeNow => 'Сейчас';

  @override
  String get location_motionNotKnown => 'Курс и скорость пока неизвестны';

  @override
  String get add_title => 'Новый канал или контакт';

  @override
  String get add_or => 'Или';

  @override
  String get add_hashtagRow => 'Присоединиться к хэштег-каналу';

  @override
  String get add_hashtagRowHelp => 'Введите его название после #';

  @override
  String get add_keyRow => 'Ввести имя и ключ';

  @override
  String get add_keyRowHelp =>
      'Секретный ключ канала или публичный ключ контакта';

  @override
  String get add_name => 'Имя';

  @override
  String get add_key => 'Ключ';

  @override
  String get add_keyInvalid => 'Ключ канала — 32 символа, контакта — 64.';

  @override
  String get add_typePerson => 'Человек';

  @override
  String get add_box => 'Вставьте или введите';

  @override
  String get add_boxHint =>
      'Ссылка meshcore://, <key:type:name>, #хэштег или ключ';

  @override
  String get add_paste => 'Вставить';

  @override
  String get add_clipboardEmpty => 'Нечего вставить.';

  @override
  String get add_unreadableTitle => 'Пока нечего добавить';

  @override
  String get add_unreadable =>
      'Для контакта: ссылка meshcore://, <key:type:name>, карточка контакта или ключ из 64 символов. Для канала: ссылка meshcore://, #хэштег или секретный ключ из 32 символов с его названием.';

  @override
  String get add_contactName => 'Имя (необязательно)';

  @override
  String get add_scanInstructions => 'Отсканируйте QR-код контакта или канала';

  @override
  String get add_scanUnreadable => 'Этот QR-код — не контакт и не канал.';

  @override
  String get copy_link => 'Копировать ссылку';

  @override
  String get copy_asText => 'Копировать как текст';

  @override
  String get share_asText => 'В виде текста';

  @override
  String get dialog_insert => 'Вставить';

  @override
  String get dialog_eventTitle => 'Название';

  @override
  String get dialog_eventDate => 'Дата';

  @override
  String get dialog_eventStart => 'Начало';

  @override
  String get dialog_eventEnd => 'Конец';

  @override
  String get dialog_eventNoEnd => 'Без времени окончания';

  @override
  String get dialog_eventPlace => 'Место (необязательно)';

  @override
  String get dialog_pickOnMap => 'Выбрать на карте';

  @override
  String get dialog_sosTitle => 'Отправить SOS';

  @override
  String get dialog_sosText => 'Что случилось?';

  @override
  String get sos_alsoPublic => 'Отправить также в Public';

  @override
  String get sos_alsoPublicHint =>
      'Любой в зоне связи прочтёт его и вашу позицию. Уходит один раз.';

  @override
  String get sos_askingRadio => 'Запрашиваем позицию у рации…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Позиция рации от $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Новой позиции нет. Последняя известная от $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Последняя известная позиция, время неизвестно.';

  @override
  String get sos_positionTyped =>
      'Ваша собственная позиция: каждый повтор отправляет её.';

  @override
  String get sos_repeats =>
      'Повтор каждые 2 мин с вашей позицией, пока вы не отмените; после «Принято» — каждые 5 мин.';

  @override
  String get sos_publicOnce => 'В Public уходит один раз.';

  @override
  String get sos_traxOnly => 'Режим TRAX: его слышат только радио TRAX.';

  @override
  String sos_replacesOther(String chat) {
    return 'Это отменит ваш SOS в $chat.';
  }

  @override
  String get sos_active => 'Ваш SOS активен';

  @override
  String sos_lastSent(String time) {
    return 'Последняя отправка $time';
  }

  @override
  String get sos_waitingForRadio => 'Ждём рацию, чтобы отправить';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Принято ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Пока никто не ответил «Принято»';

  @override
  String get sos_cancel => 'Отменить SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Все в $chat получат «SOS cancelled».';
  }

  @override
  String get sos_keep => 'Оставить SOS';

  @override
  String get sos_cancelPending =>
      'SOS отменён. Уйдёт, когда рация подключится.';

  @override
  String sos_stopped(String time) {
    return 'SOS остановлен, когда MeshTrax закрылся. Последняя отправка $time.';
  }

  @override
  String get sos_sendAgain => 'Отправить снова';

  @override
  String get sos_gotIt => 'Принято';

  @override
  String sos_updated(String time) {
    return 'Обновлено $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Отменено $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Отправлено $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Ваш SOS активен · последняя отправка $time';
  }

  @override
  String get sos_activeWaiting => 'Ваш SOS активен · ждём рацию';

  @override
  String get sos_stoppedSendAgain => 'Ваш SOS остановился · Отправить снова';

  @override
  String get sos_cancelledWaiting => 'SOS отменён · ждём рацию';

  @override
  String get sos_dndStepsSamsung =>
      'Откроются настройки на странице «Не беспокоить». Нажмите «Уведомления приложений», затем «Добавить приложения», выберите MeshTrax и включите только «SOS-оповещения».';

  @override
  String get sos_dndStepsOther =>
      'Откроются настройки на странице «SOS-оповещения»: включите «Игнорировать режим „Не беспокоить“». Если на вашем телефоне там нет такого переключателя, откройте «Не беспокоить», найдите приложения, которым разрешено прерывать, добавьте MeshTrax и включите «SOS-оповещения».';

  @override
  String get notification_sosChannel => 'SOS-оповещения';

  @override
  String get notification_sosChannelDescription =>
      'SOS, отправленный вам или в чат, где вы состоите';

  @override
  String notification_sosFrom(String name) {
    return 'SOS от $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return '$name отменил(а) SOS';
  }

  @override
  String get notification_mySosChannel => 'Ваш SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Ваш собственный SOS, пока он активен';

  @override
  String get appSettings_sosAlerts => 'SOS-оповещения';

  @override
  String get appSettings_sosAlways =>
      'SOS всегда оповещает, даже в заглушённом чате или при выключенных уведомлениях о сообщениях.';

  @override
  String get appSettings_sosThroughDnd =>
      'Звучит даже в режиме «Не беспокоить».';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Режим «Не беспокоить» заглушает его. Нажмите, чтобы он звучал.';

  @override
  String get appSettings_sosBlocked =>
      'На телефоне SOS-оповещения выключены. Нажмите, чтобы включить.';

  @override
  String get appSettings_sosApple =>
      'Фокусирование и бесшумный режим всё ещё могут заглушить его на этом устройстве.';

  @override
  String get appSettings_sosOff =>
      'Уведомления выключены, поэтому SOS-оповещения тоже.';

  @override
  String get dialog_noticeTitle => 'Объявление';

  @override
  String get dialog_noticeText => 'Что нужно знать всем?';

  @override
  String get dialog_labelTitle => 'Точка на карте';

  @override
  String get dialog_note => 'Заметка (необязательно)';

  @override
  String get paste_convertLocation =>
      'Похоже на ссылку на карту. Преобразовать в местоположение?';

  @override
  String get paste_convertEvent =>
      'Похоже на событие из календаря. Преобразовать в событие?';

  @override
  String get paste_convert => 'Преобразовать';

  @override
  String get paste_resolveFailed => 'Не удалось обработать ссылку';

  @override
  String get paste_shortLinkNoPosition =>
      'В этой короткой ссылке нет позиции. Откройте её в приложении карт и скопируйте координаты.';

  @override
  String get pinned_dismiss => 'Скрыть';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Присоединиться к каналу $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Добавить $name в контакты?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Вы уже в канале $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Вы присоединились к $name';
  }

  @override
  String get map_pickPositionHint => 'Нажмите на карту, чтобы выбрать точку';

  @override
  String get map_legendMesh => 'Сеть';

  @override
  String get chartLegend_title => 'Условные знаки карт';

  @override
  String get chartLegend_sectionBuoys => 'Буи и знаки';

  @override
  String get chartLegend_sectionLights => 'Огни';

  @override
  String get chartLegend_sectionHazards => 'Опасности';

  @override
  String get chartLegend_sectionTides => 'Приливы и течения';

  @override
  String get chartLegend_sectionDepths => 'Глубины и грунт';

  @override
  String get chartLegend_sectionAreas => 'Районы, полосы и линии';

  @override
  String get chartLegend_sectionLandmarks => 'Ориентиры';

  @override
  String get chartLegend_sectionAbbreviations => 'Сокращения';

  @override
  String get chartLegend_chartNo1 => 'Все условные знаки: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Зелёный цилиндрический буй';

  @override
  String get chartLegend_portBuoyHint => 'Оставляйте слева при входе с моря';

  @override
  String get chartLegend_starboardBuoy => 'Красный конический буй';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Оставляйте справа при входе: красный — справа, когда возвращаетесь с моря';

  @override
  String get chartLegend_junctionBuoy => 'Буй с горизонтальными полосами';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Разделение фарватера: ориентируйтесь по цвету верхней полосы';

  @override
  String get chartLegend_safeWaterBuoy => 'Красные и белые вертикальные полосы';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Вокруг безопасные воды; часто у входа в фарватер';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Чёрные и красные полосы';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Небольшая опасность, вокруг безопасные воды: держитесь в стороне';

  @override
  String get chartLegend_specialBuoy => 'Жёлтый буй';

  @override
  String get chartLegend_specialBuoyHint =>
      'Специальный знак, не для навигации: якорная стоянка, кабель, исследования';

  @override
  String get chartLegend_cardinalBuoy => 'Чёрный и жёлтый';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Кардинальный знак: проходите с той стороны, по которой он назван (в США редок)';

  @override
  String get chartLegend_mooringBuoy => 'Швартовная бочка';

  @override
  String get chartLegend_portBeacon => 'Зелёный квадратный знак';

  @override
  String get chartLegend_portBeaconHint =>
      'Как зелёный буй: оставляйте слева при входе';

  @override
  String get chartLegend_starboardBeacon => 'Красный треугольный знак';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Как красный буй: оставляйте справа при входе';

  @override
  String get chartLegend_otherBeacon => 'Ромбовидный знак';

  @override
  String get chartLegend_otherBeaconHint =>
      'Информация или предупреждение, а не сторона фарватера';

  @override
  String get chartLegend_beaconTower => 'Башня маяка или сооружение знака';

  @override
  String get chartLegend_topmark => 'Топовая фигура';

  @override
  String get chartLegend_topmarkHint =>
      'Фигура на верхушке знака уточняет его значение';

  @override
  String get chartLegend_light => 'Огонь';

  @override
  String get chartLegend_lightHint =>
      'Пурпурная вспышка обозначает огонь; подпись говорит, как он мигает';

  @override
  String get chartLegend_lightExample =>
      'Зелёный проблесковый, каждые 4 секунды';

  @override
  String get chartLegend_lightExampleHint =>
      'Подпись огня: характер, цвет, затем период';

  @override
  String get chartLegend_lightFixed => 'Постоянный';

  @override
  String get chartLegend_lightFixedHint => 'Горит не мигая';

  @override
  String get chartLegend_lightFlashing => 'Проблесковый';

  @override
  String get chartLegend_lightFlashingHint =>
      'Короткие проблески, темнота между ними дольше';

  @override
  String get chartLegend_lightGroup => 'Группо-проблесковый';

  @override
  String get chartLegend_lightGroupHint =>
      'Проблески группами, здесь по 2, затем темнота';

  @override
  String get chartLegend_lightComposite => 'Сложный группо-проблесковый';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 проблеска, затем 1: разделение фарватера';

  @override
  String get chartLegend_lightQuick => 'Частый проблесковый';

  @override
  String get chartLegend_lightQuickHint => 'Около одного проблеска в секунду';

  @override
  String get chartLegend_lightIsophase => 'Изофазный';

  @override
  String get chartLegend_lightIsophaseHint => 'Свет и темнота поровну';

  @override
  String get chartLegend_lightOcculting => 'Затмевающийся';

  @override
  String get chartLegend_lightOccultingHint => 'Свет дольше темноты';

  @override
  String get chartLegend_lightMorse => 'Азбука Морзе A';

  @override
  String get chartLegend_lightMorseHint => 'Короткий, длинный: безопасные воды';

  @override
  String get chartLegend_lightAlternating => 'Переменный';

  @override
  String get chartLegend_lightAlternatingHint => 'Меняет цвет';

  @override
  String get chartLegend_lightColours => 'Белый, красный, зелёный, жёлтый';

  @override
  String get chartLegend_lightPeriod => 'Период';

  @override
  String get chartLegend_lightPeriodHint => 'Секунды на полный цикл';

  @override
  String get chartLegend_rock => 'Подводный камень';

  @override
  String get chartLegend_rockHint =>
      'Всегда под водой, но может быть близко к поверхности';

  @override
  String get chartLegend_rockAwash => 'Камень на уровне воды';

  @override
  String get chartLegend_rockAwashHint => 'У самой поверхности в малую воду';

  @override
  String get chartLegend_rockCovers => 'Осыхающий камень';

  @override
  String get chartLegend_rockCoversHint => 'Виден в малую воду, скрыт в полную';

  @override
  String get chartLegend_wreckDangerous => 'Опасное затонувшее судно';

  @override
  String get chartLegend_wreckDangerousHint => 'Достаточно мелко, чтобы задеть';

  @override
  String get chartLegend_wreck => 'Затонувшее судно';

  @override
  String get chartLegend_wreckHint =>
      'Достаточно глубоко для надводных судов; не становитесь на якорь';

  @override
  String get chartLegend_wreckShowing => 'Затонувшее судно, видное над водой';

  @override
  String get chartLegend_wreckShowingHint =>
      'Часть корпуса выступает над водой';

  @override
  String get chartLegend_obstruction => 'Препятствие';

  @override
  String get chartLegend_obstructionHint =>
      'Что-то на дне; глубина над ним, если известна';

  @override
  String get chartLegend_foulGround => 'Засорённый грунт';

  @override
  String get chartLegend_foulGroundHint =>
      'Проходить можно, но не становитесь на якорь и не тралите';

  @override
  String get chartLegend_hazardArea => 'Граница опасного района';

  @override
  String get chartLegend_hazardAreaHint =>
      'Внутри камни, затонувшие суда или препятствия';

  @override
  String get chartLegend_pile => 'Свая или столб';

  @override
  String get chartLegend_floodStream => 'Приливное течение';

  @override
  String get chartLegend_floodStreamHint => 'Течение, пока вода прибывает';

  @override
  String get chartLegend_ebbStream => 'Отливное течение';

  @override
  String get chartLegend_ebbStreamHint => 'Течение, пока вода убывает';

  @override
  String get chartLegend_current => 'Постоянное течение';

  @override
  String get chartLegend_currentHint =>
      'Течёт в одну сторону независимо от прилива';

  @override
  String get chartLegend_rips => 'Сулои или водовороты';

  @override
  String get chartLegend_ripsHint => 'Бурная, закрученная вода';

  @override
  String get chartLegend_breakers => 'Буруны';

  @override
  String get chartLegend_breakersHint => 'Волны разбиваются на мелководье';

  @override
  String get chartLegend_sounding => 'Отметка глубины';

  @override
  String get chartLegend_soundingHint => 'Глубина при средней малой воде';

  @override
  String get chartLegend_depthContour => 'Изобата';

  @override
  String get chartLegend_depthContourHint => 'Подпись показывает глубину';

  @override
  String get chartLegend_drying => 'Осыхает в малую воду';

  @override
  String get chartLegend_dredged => 'Дноуглублённый канал';

  @override
  String get chartLegend_dredgedHint => 'Поддерживается указанная глубина';

  @override
  String get chartLegend_swept => 'Протраленный район';

  @override
  String get chartLegend_sweptHint =>
      'Проверено, что чисто до указанной глубины';

  @override
  String get chartLegend_unsurveyed => 'Не обследовано';

  @override
  String get chartLegend_unsurveyedHint => 'Глубины не измерены';

  @override
  String get chartLegend_weed => 'Ламинария или водоросли';

  @override
  String get chartLegend_restricted => 'Район с ограничениями';

  @override
  String get chartLegend_restrictedHint =>
      'Вход ограничен; засечки направлены внутрь';

  @override
  String get chartLegend_regulatedLimit => 'Граница регулируемого района';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Якорная стоянка, кабельный район, район стрельб и др.: см. подпись';

  @override
  String get chartLegend_greyLimit => 'Свалка грунта, район промысла или ферма';

  @override
  String get chartLegend_anchorage => 'Якорная стоянка';

  @override
  String get chartLegend_anchorBerth => 'Якорное место';

  @override
  String get chartLegend_noAnchoring => 'Якорная стоянка запрещена';

  @override
  String get chartLegend_caution => 'Район предостережения';

  @override
  String get chartLegend_cautionHint => 'Будьте здесь особенно внимательны';

  @override
  String get chartLegend_trafficLane => 'Полоса движения';

  @override
  String get chartLegend_trafficLaneHint =>
      'Крупные суда, движение в одну сторону: пересекайте под прямым углом';

  @override
  String get chartLegend_separationZone => 'Зона разделения';

  @override
  String get chartLegend_separationZoneHint =>
      'Между полосами движения: не заходите';

  @override
  String get chartLegend_precautionary => 'Район, где нужна осторожность';

  @override
  String get chartLegend_precautionaryHint =>
      'Здесь сходятся суда: будьте осторожны';

  @override
  String get chartLegend_fairway => 'Фарватер';

  @override
  String get chartLegend_fairwayHint => 'Основной судовой ход';

  @override
  String get chartLegend_track => 'Рекомендованный путь';

  @override
  String get chartLegend_ferry => 'Паромная линия';

  @override
  String get chartLegend_leadingLine => 'Створная линия';

  @override
  String get chartLegend_leadingLineHint =>
      'Совместите два створных знака, чтобы держаться фарватера';

  @override
  String get chartLegend_cable => 'Подводный кабель';

  @override
  String get chartLegend_cableHint => 'Не становитесь на якорь';

  @override
  String get chartLegend_pipeline => 'Подводный трубопровод';

  @override
  String get chartLegend_pipelineHint => 'Не становитесь на якорь';

  @override
  String get chartLegend_overhead => 'Воздушный кабель';

  @override
  String get chartLegend_overheadHint =>
      'Высота прохода под ним подписана как VC';

  @override
  String get chartLegend_tower => 'Башня';

  @override
  String get chartLegend_windTurbine => 'Ветрогенератор';

  @override
  String get chartLegend_chimney => 'Дымовая труба';

  @override
  String get chartLegend_mast => 'Мачта или антенна';

  @override
  String get chartLegend_church => 'Церковь или шпиль';

  @override
  String get chartLegend_flagstaff => 'Флагшток';

  @override
  String get chartLegend_dome => 'Купол';

  @override
  String get chartLegend_landmark => 'Другой ориентир';

  @override
  String get chartLegend_abbrAnch => 'Якорная стоянка';

  @override
  String get chartLegend_abbrWk => 'Затонувшее судно';

  @override
  String get chartLegend_abbrBr => 'Буруны';

  @override
  String get chartLegend_abbrWd => 'Водоросли';

  @override
  String get chartLegend_abbrVar => 'Магнитное склонение';

  @override
  String get chartLegend_abbrVc => 'Высота прохода под мостом или кабелем';

  @override
  String get chartLegend_abbrTr => 'Башня';

  @override
  String get chartLegend_abbrCh => 'Церковь';

  @override
  String get chartLegend_abbrChy => 'Дымовая труба';

  @override
  String get chartLegend_abbrFs => 'Флагшток';

  @override
  String get chartLegend_abbrTk => 'Резервуар';

  @override
  String get chartLegend_abbrRBn => 'Радиомаяк';

  @override
  String get chartLegend_abbrCg => 'Станция береговой охраны';

  @override
  String get chartLegend_abbrRacon =>
      'Радиолокационный маяк-ответчик: виден на радаре';

  @override
  String get chartLegend_abbrFog =>
      'Туманный сигнал: ревун, колокол, гонг, свисток или сирена';

  @override
  String get chartLegend_abbrVAis => 'Виртуальный знак: виден только в AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return 'от $from до $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Глубже $depth';
  }

  @override
  String get parkLegend_title => 'Обозначения парков и троп';

  @override
  String get parkLegend_campsite => 'Кемпинг';

  @override
  String get parkLegend_picnicSite => 'Место для пикника';

  @override
  String get parkLegend_shelter => 'Укрытие';

  @override
  String get parkLegend_toilets => 'Туалет';

  @override
  String get parkLegend_drinkingWater => 'Питьевая вода';

  @override
  String get parkLegend_parking => 'Парковка';

  @override
  String get parkLegend_viewpoint => 'Смотровая площадка';

  @override
  String get parkLegend_attraction => 'Достопримечательность';

  @override
  String get parkLegend_gate => 'Ворота';

  @override
  String get parkLegend_telephone => 'Телефон';

  @override
  String get parkLegend_information => 'Информационный стенд';

  @override
  String get parkLegend_guidepost => 'Указатель';

  @override
  String get roadLegend_title => 'Дороги, тропы и линии';

  @override
  String get roadLegend_freeway => 'Автомагистраль';

  @override
  String get roadLegend_majorRoad => 'Шоссе или главная дорога';

  @override
  String get roadLegend_road => 'Дорога';

  @override
  String get roadLegend_track => 'Грунтовая или полевая дорога';

  @override
  String get roadLegend_trail => 'Тропа';

  @override
  String get roadLegend_walkway => 'Пешеходная или велосипедная дорожка';

  @override
  String get roadLegend_interstate => 'Межштатная автомагистраль';

  @override
  String get roadLegend_usRoute => 'Шоссе США';

  @override
  String get roadLegend_stateRoute => 'Шоссе штата';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Железная дорога';

  @override
  String get roadLegend_stream => 'Река или ручей';

  @override
  String get roadLegend_contour => 'Горизонталь';

  @override
  String get roadLegend_park => 'Граница парка';

  @override
  String get roadLegend_wilderness => 'Зона дикой природы или национальный лес';

  @override
  String get roadLegend_boundary => 'Граница штата или округа';

  @override
  String get dialog_noticeExpires => 'Срок действия';

  @override
  String get dialog_noticeNoExpiry => 'Бессрочно';

  @override
  String get dialog_noticeExpiryRequired =>
      'Выберите дату (в комнате обязательно)';

  @override
  String get dialog_noticeExpiryTime => 'Время';

  @override
  String get dialog_noticeEndOfDay => 'Конец дня';

  @override
  String structured_until(String when) {
    return 'До $when';
  }

  @override
  String get structured_expired => 'Срок истёк';

  @override
  String get structured_announcement => 'Оповещение';

  @override
  String structured_locationOf(String name) {
    return 'Местоположение: $name';
  }

  @override
  String get reaction_searchHint => 'Поиск эмодзи';

  @override
  String get reaction_noResults => 'Эмодзи не найдены';

  @override
  String get share_qrAndLink => 'Поделиться QR-кодом и ссылкой';

  @override
  String get share_roomTitle => 'Поделиться комнатой';

  @override
  String get share_contactTitle => 'Поделиться контактом';

  @override
  String get share_roomInstructions =>
      'Отсканируйте QR-код, чтобы добавить эту комнату. Для входа понадобится её пароль.';

  @override
  String get share_contactInstructions =>
      'Отсканируйте QR-код, чтобы добавить этот контакт.';

  @override
  String get clearChat_body =>
      'Удалить сообщения этого чата с этого устройства. Новые сообщения продолжат приходить сюда.';

  @override
  String get clearChat_olderThanDay => 'Старше 1 дня';

  @override
  String get clearChat_olderThanWeek => 'Старше 1 недели';

  @override
  String get clearChat_olderThanMonth => 'Старше 1 месяца';

  @override
  String get clearChat_everything => 'Все сообщения';

  @override
  String get chats_markAllRead => 'Отметить все как прочитанные';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отметить $count чатов как прочитанные?',
      many: 'Отметить $count чатов как прочитанные?',
      few: 'Отметить $count чата как прочитанные?',
      one: 'Отметить $count чат как прочитанный?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Отметить';

  @override
  String get chats_nothingUnread => 'Нет непрочитанных сообщений';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отметить $count показанных чатов как прочитанные?',
      many: 'Отметить $count показанных чатов как прочитанные?',
      few: 'Отметить $count показанных чата как прочитанные?',
      one: 'Отметить $count показанный чат как прочитанный?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Все';

  @override
  String get chats_filterUnread => 'Непрочитанные';

  @override
  String get chats_filterChannels => 'Каналы';

  @override
  String get chats_filterPeople => 'Люди';

  @override
  String get chats_filterRooms => 'Комнаты';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Нет каналов',
      'people': 'Нет чатов с людьми',
      'rooms': 'Нет комнат',
      'other': 'Нет чатов',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Нет непрочитанных каналов',
      'people': 'Нет непрочитанных чатов с людьми',
      'rooms': 'Нет непрочитанных комнат',
      'other': 'Нет непрочитанных чатов',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Показать все';

  @override
  String get chats_draft => 'Черновик';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Без звука';

  @override
  String get chats_pin => 'Закрепить';

  @override
  String get chats_unpin => 'Открепить';

  @override
  String get chats_pinned => 'Закреплён';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Можно закрепить до $count чатов',
      many: 'Можно закрепить до $count чатов',
      few: 'Можно закрепить до $count чатов',
      one: 'Можно закрепить до $count чата',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Изменить значок';

  @override
  String get chatIcon_onlyHere => 'Только на этом телефоне';

  @override
  String get chatIcon_emoji => 'Эмодзи';

  @override
  String get chatIcon_icons => 'Значки';

  @override
  String get chatIcon_photo => 'Фото';

  @override
  String get chatIcon_moreEmoji => 'Другие эмодзи';

  @override
  String get chatIcon_pickEmoji => 'Выберите эмодзи';

  @override
  String get chatIcon_choosePhoto => 'Выбрать фото';

  @override
  String get chatIcon_takePhoto => 'Сделать фото';

  @override
  String get chatIcon_remove => 'Убрать значок';

  @override
  String get chatIcon_cropTitle => 'Сдвиг и масштаб';

  @override
  String get chatIcon_usePhoto => 'Использовать фото';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Вышка';

  @override
  String get chatIconName_radio => 'Радио';

  @override
  String get chatIconName_test => 'Тест';

  @override
  String get chatIconName_signal => 'Сигнал';

  @override
  String get chatIconName_bot => 'Бот';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Предупреждение';

  @override
  String get chatIconName_medical => 'Медицина';

  @override
  String get chatIconName_fire => 'Пожар';

  @override
  String get chatIconName_quake => 'Землетрясение';

  @override
  String get chatIconName_power => 'Электричество';

  @override
  String get chatIconName_weather => 'Погода';

  @override
  String get chatIconName_sun => 'Солнце';

  @override
  String get chatIconName_snow => 'Снег';

  @override
  String get chatIconName_mountain => 'Гора';

  @override
  String get chatIconName_forest => 'Лес';

  @override
  String get chatIconName_water => 'Вода';

  @override
  String get chatIconName_map => 'Карта';

  @override
  String get chatIconName_flag => 'Флаг';

  @override
  String get chatIconName_camp => 'Лагерь';

  @override
  String get chatIconName_waves => 'Волны';

  @override
  String get chatIconName_sailing => 'Парусный спорт';

  @override
  String get chatIconName_anchor => 'Якорь';

  @override
  String get chatIconName_hike => 'Поход';

  @override
  String get chatIconName_vehicle => 'Автомобиль';

  @override
  String get chatIconName_motorcycle => 'Мотоцикл';

  @override
  String get chatIconName_bicycle => 'Велосипед';

  @override
  String get chatIconName_boat => 'Лодка';

  @override
  String get chatIconName_aircraft => 'Самолёт';

  @override
  String get chatIconName_city => 'Город';

  @override
  String get chatIconName_home => 'Дом';

  @override
  String get chatIconName_group => 'Группа';

  @override
  String get chatIconName_family => 'Семья';

  @override
  String get chatIconName_heart => 'Сердце';

  @override
  String get chatIconName_star => 'Звезда';

  @override
  String get chatIconName_chat => 'Чат';

  @override
  String get chatIconName_news => 'Новости';

  @override
  String get chatIconName_event => 'Событие';

  @override
  String get chatIconName_fun => 'Развлечения';

  @override
  String get chatIconName_book => 'Книга';

  @override
  String get chatIconName_code => 'Код';

  @override
  String get contact_teleBlockedTitle => 'Заблокировано вашим радио';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Настройки конфиденциальности вашего радио ни с кем этим не делятся, поэтому $name это не получит. Изменить их, чтобы это получали контакты, которым вы разрешите?';
  }

  @override
  String get contact_teleNotNow => 'Не сейчас';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Ваше радио ни с кем этим не делится ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Ваше радио делится этим со всеми ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Может получить ваше местоположение';

  @override
  String get pathfinder_meshTitle => 'Другая сеть?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'Большинство репитеров, услышанных после подключения, есть на карте Pathfinder «$other», а не «$graph». Переключиться на неё?';
  }

  @override
  String get pathfinder_meshSwitch => 'Переключить';

  @override
  String get pathfinder_meshKeep => 'Оставить эту';

  @override
  String get pathfinder_graphNameTitle => 'Название новой карты';

  @override
  String get pathfinder_graphNameHint => 'Например, Вашингтон';

  @override
  String get pathfinder_graphCreate => 'Создать';

  @override
  String get route_pathPaved => 'Шоссе';

  @override
  String get route_pathDirt => 'Грунт';

  @override
  String get route_pathHiking => 'Пешком';

  @override
  String route_minutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String route_to(String destination) {
    return 'Куда: $destination';
  }

  @override
  String get route_clear => 'Убрать маршрут';

  @override
  String get route_finding => 'Построение маршрута…';

  @override
  String get route_none => 'Маршрут не найден';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Маршрут обрывается за $distance до цели ($destination): дальше асфальта нет.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Маршрут обрывается за $distance до цели ($destination): дальше дороги нет.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Маршрут обрывается за $distance до цели ($destination): дальше троп нет.';
  }

  @override
  String get route_directions => 'Пошаговые инструкции';

  @override
  String get route_here => 'Маршрут сюда';

  @override
  String route_destinationNow(String destination) {
    return 'Текущий пункт назначения: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Текущий пункт отправления: $start';
  }

  @override
  String get route_startNowYou =>
      'Текущий пункт отправления: ваше местоположение';

  @override
  String route_from(String start) {
    return 'Откуда: $start';
  }

  @override
  String get route_fromYou => 'Откуда: ваше местоположение';

  @override
  String get route_useMyPosition => 'Использовать моё местоположение';

  @override
  String get route_noHeights => 'Для этого района нет данных о высотах.';

  @override
  String get route_noHeightsHiking =>
      'Для этого района нет данных о высотах, поэтому расчёт времени не учитывает подъёмы.';

  @override
  String get route_options => 'Параметры маршрута';

  @override
  String get route_optionsReset => 'Сбросить';

  @override
  String get route_prefer => 'Предпочтение';

  @override
  String get route_dirtFastest => 'Быстрее';

  @override
  String get route_dirtBalanced => 'Баланс';

  @override
  String get route_dirtDirect => 'Напрямик';

  @override
  String get route_dirtFastestHelp =>
      'Грунтовые дороги — только там, где так быстрее.';

  @override
  String get route_dirtBalancedHelp =>
      'Грунтовые дороги — там, где они заметно сокращают путь.';

  @override
  String get route_dirtDirectHelp =>
      'Кратчайший путь, какими бы медленными ни были дороги.';

  @override
  String get route_avoid => 'Избегать';

  @override
  String get route_avoidHighways => 'Автомагистрали';

  @override
  String get route_avoidTolls => 'Платные дороги';

  @override
  String get route_avoidFerries => 'Паромы';

  @override
  String get route_hardestTrail => 'Максимальная сложность троп';

  @override
  String get route_trailT1 => 'T1 Пеший туризм';

  @override
  String get route_trailT2 => 'T2 Горный туризм';

  @override
  String get route_trailT3 => 'T3 Трудный горный туризм';

  @override
  String get route_trailT4 => 'T4 Альпийский туризм';

  @override
  String get route_trailT5 => 'T5 Трудный альпийский туризм';

  @override
  String get route_trailT6 => 'T6 Сложный альпийский туризм';

  @override
  String get route_climbs => 'Подъёмы';

  @override
  String get route_climbsAvoid => 'Избегать';

  @override
  String get route_climbsSome => 'Немного';

  @override
  String get route_climbsAny => 'Неважно';

  @override
  String get route_pace => 'Темп';

  @override
  String get route_paceSlow => 'Медленный';

  @override
  String get route_paceNormal => 'Обычный';

  @override
  String get route_paceFast => 'Быстрый';

  @override
  String get place_nrhp => 'Национальный реестр исторических мест';

  @override
  String get place_textCredit => 'Текст: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Читать в Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Фото: $author, $licence';
  }

  @override
  String get search_hint => 'Поиск мест, адресов или координат';

  @override
  String get search_noPlaces =>
      'Скачайте «Точки интереса», чтобы искать места. Координаты работают и без них.';

  @override
  String get search_noResults => 'Ничего не найдено';

  @override
  String search_near(String name) {
    return 'рядом с $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Десятичные градусы';

  @override
  String get coordFormat_degreesMinutes => 'Градусы и минуты';

  @override
  String get coordFormat_dms => 'Градусы, минуты, секунды';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Локатор Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Вершина';

  @override
  String get poiKind_volcano => 'Вулкан';

  @override
  String get poiKind_saddle => 'Седловина';

  @override
  String get poiKind_pass => 'Перевал';

  @override
  String get poiKind_spring => 'Родник';

  @override
  String get poiKind_hotSpring => 'Горячий источник';

  @override
  String get poiKind_waterfall => 'Водопад';

  @override
  String get poiKind_cave => 'Пещера';

  @override
  String get poiKind_arch => 'Природная арка';

  @override
  String get poiKind_glacier => 'Ледник';

  @override
  String get poiKind_rock => 'Скала';

  @override
  String get poiKind_cliff => 'Утёс';

  @override
  String get poiKind_beach => 'Пляж';

  @override
  String get poiKind_trailhead => 'Начало тропы';

  @override
  String get poiKind_campground => 'Кемпинг';

  @override
  String get poiKind_picnicSite => 'Место для пикника';

  @override
  String get poiKind_hut => 'Хижина';

  @override
  String get poiKind_shelter => 'Укрытие';

  @override
  String get poiKind_drinkingWater => 'Питьевая вода';

  @override
  String get poiCaveat_spring => 'Может пересохнуть или быть небезопасным';

  @override
  String get poiCaveat_drinkingWater => 'Может быть перекрыта';

  @override
  String get poiKind_toilets => 'Туалет';

  @override
  String get poiKind_viewpoint => 'Смотровая площадка';

  @override
  String get poiKind_attraction => 'Достопримечательность';

  @override
  String get poiKind_observatory => 'Обсерватория';

  @override
  String get poiKind_zoo => 'Зоопарк';

  @override
  String get poiKind_themePark => 'Парк развлечений';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Рудник';

  @override
  String get poiKind_mineShaft => 'Ствол шахты';

  @override
  String get poiKind_adit => 'Штольня';

  @override
  String get poiKind_ghostTown => 'Город-призрак';

  @override
  String get poiKind_ruins => 'Руины';

  @override
  String get poiKind_monument => 'Памятник';

  @override
  String get poiKind_memorial => 'Мемориал';

  @override
  String get poiKind_fort => 'Форт';

  @override
  String get poiKind_historic => 'Историческое место';

  @override
  String get poiKind_rangerStation => 'Пост рейнджеров';

  @override
  String get poiKind_visitorCenter => 'Визит-центр';

  @override
  String get poiKind_hospital => 'Больница';

  @override
  String get poiKind_police => 'Полиция';

  @override
  String get poiKind_fireStation => 'Пожарная часть';

  @override
  String get poiKind_emergencyPhone => 'Экстренный телефон';

  @override
  String get poiKind_fuel => 'АЗС';

  @override
  String get poiKind_restArea => 'Площадка отдыха';

  @override
  String get poiKind_travelCenter => 'Придорожный комплекс';

  @override
  String get poiKind_museum => 'Музей';

  @override
  String get poiKind_city => 'Город';

  @override
  String get poiKind_town => 'Населённый пункт';

  @override
  String get poiKind_locality => 'Местность';

  @override
  String get poiKind_lake => 'Озеро';

  @override
  String get poiKind_river => 'Река';

  @override
  String get poiKind_valley => 'Долина';

  @override
  String get poiKind_range => 'Горный хребет';

  @override
  String get poiKind_trail => 'Тропа';

  @override
  String get poiKind_dirtRoad => 'Грунтовая дорога';

  @override
  String get poiKind_road => 'Дорога';

  @override
  String get poiKind_address => 'Адрес';

  @override
  String get poiKind_place => 'Место';

  @override
  String get offlineMaps_kindRouting => 'Построение маршрутов';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Маршруты по тропам, грунтовкам и асфальту';

  @override
  String get offlineMaps_kindPoi => 'Точки интереса';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Места для поиска, со статьями Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Адреса';

  @override
  String get offlineMaps_kindAddressesDetail => 'Адреса домов для поиска';

  @override
  String get offlineMaps_useDrive => 'Использовать накопитель';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Карты с накопителя $name, от $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Вернуться к интернету';

  @override
  String get offlineMaps_keepOpen =>
      'Установка с накопителя. Не закрывайте MeshTrax.';

  @override
  String get offlineMaps_driveRemoved =>
      'Накопитель извлечён. Снова показаны карты из интернета.';

  @override
  String get offlineMaps_readingDrive => 'Чтение накопителя…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Там нет карт MeshTrax. Выберите папку MeshTrax-maps на накопителе.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Не удалось прочитать накопитель: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle => 'Остановить установку с накопителя?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Уже установленное останется на этом устройстве.';

  @override
  String get offlineMaps_stopDrive => 'Остановить';

  @override
  String get offlineMaps_keepInstalling => 'Продолжить';

  @override
  String offlineMaps_install(String size) {
    return 'Установить $size';
  }

  @override
  String get offlineMaps_installTotal => 'Установить';

  @override
  String get offlineMaps_routingDriveOlder =>
      'На этом устройстве данные маршрутов новее, чем на накопителе.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Данные маршрутов на накопителе охватывают не все регионы этого устройства.';

  @override
  String get offlineMaps_kindWaterRouting => 'Построение маршрутов по воде';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Маршруты по воде';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Маршруты по воде. Морская карта скачается вместе с ними.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Маршруты по воде. Морская карта тоже обновится.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Перестраивается под новые карты';

  @override
  String get map_search => 'Поиск';

  @override
  String get map_fullScreen => 'Полноэкранный режим';

  @override
  String get map_leaveFullScreen => 'Выйти из полноэкранного режима';

  @override
  String get map_fullScreenHintBack =>
      'Чтобы выйти из полноэкранного режима, нажмите «Назад» или ту же кнопку.';

  @override
  String get map_fullScreenHintTap =>
      'Чтобы выйти из полноэкранного режима, нажмите ту же кнопку.';

  @override
  String get map_fullScreenHintKey =>
      'Чтобы выйти из полноэкранного режима, нажмите Esc или ту же кнопку.';

  @override
  String get route_fromHere => 'Маршрут отсюда';

  @override
  String get route_startSet =>
      'Пункт отправления задан. Теперь выберите пункт назначения.';

  @override
  String get route_noStart =>
      'Нет пункта отправления. Нажмите и удерживайте карту, затем выберите «Маршрут отсюда».';

  @override
  String get route_noData =>
      'Скачайте «Построение маршрутов» для этого региона в разделе «Офлайн-карты».';

  @override
  String get route_pin => 'Точка на карте';

  @override
  String get water_yourBoat => 'Ваша лодка';

  @override
  String get water_yourBoatIntro =>
      'Каждый маршрут по воде учитывает эти параметры. Позже их можно изменить в разделе «Параметры маршрута».';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'осадка $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance от берега';
  }

  @override
  String water_boatMast(String height) {
    return 'мачта $height';
  }

  @override
  String get water_classRestricted => 'Район с ограничениями';

  @override
  String get water_classCaution => 'Район предостережения';

  @override
  String get water_classMilitary => 'Военный район';

  @override
  String get water_classAnchorage => 'Якорная стоянка';

  @override
  String get water_classDumping => 'Район свалки грунта';

  @override
  String get water_classTrafficLane => 'Полоса движения';

  @override
  String get water_classSeparation => 'Зона разделения';

  @override
  String get water_classPrecautionary => 'Район, где нужна осторожность';

  @override
  String get water_classInshoreTraffic => 'Зона прибрежного плавания';

  @override
  String get water_classMarineFarm => 'Морская ферма';

  @override
  String get water_classBridge => 'Мост';

  @override
  String get water_classCable => 'Воздушный кабель';

  @override
  String get water_classPipe => 'Воздушный трубопровод';

  @override
  String get water_classConveyor => 'Конвейер';

  @override
  String get water_classGate => 'Ворота';

  @override
  String get water_movedLand => 'эта точка на суше или за пределами карт';

  @override
  String get water_movedShallow => 'там слишком мелко';

  @override
  String get water_movedHazard =>
      'рядом опасность на глубине, слишком малой для лодки';

  @override
  String get water_movedNoEntry => 'туда вход запрещён';

  @override
  String get water_movedMast => 'там что-то ниже мачты';

  @override
  String water_startMoved(String distance, String why) {
    return 'Начинается в $distance от выбранной точки: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Заканчивается в $distance от выбранной точки: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Маршрут обрывается за $distance до цели ($destination): по карте глубина $band. Пройдут суда с осадкой до $draft.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Маршрут обрывается за $distance до цели ($destination): по карте глубина $band, слишком мелко, чтобы пройти.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Маршрут обрывается за $distance до цели ($destination): $objects — слишком низко для мачты.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Маршрут обрывается за $distance до цели ($destination): на картах нет воды, которая бы их соединяла.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Маршрут обрывается за $distance до цели ($destination): слишком далеко для одного маршрута. Постройте его по частям.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Наименьшая глубина: по карте $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Наименьшая высота прохода $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Наименьшая высота прохода $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Мельче $depth';
  }

  @override
  String get water_poorSurvey => 'Плохо обследовано';

  @override
  String get water_needsOpening => 'нужно развести';

  @override
  String get water_magneticModelOld =>
      'Пеленги по магнитной модели, действительной до 2030 года';

  @override
  String water_couldntKeep(String distance) {
    return 'Ближе $distance к берегу';
  }

  @override
  String get water_onTheWay => 'По пути';

  @override
  String water_stretch(String length, String from) {
    return '$length, начиная с $from пути';
  }

  @override
  String get water_speed => 'Скорость';

  @override
  String get water_draft => 'Осадка';

  @override
  String get water_underKeel => 'Запас под килем';

  @override
  String get water_preferDepth => 'Желаемая глубина';

  @override
  String get water_none => 'Нет';

  @override
  String get water_mastHeight => 'Высота мачты';

  @override
  String get water_offLand => 'Расстояние от берега';

  @override
  String get water_avoidLanes => 'Полосы движения';

  @override
  String get water_avoidSecurity => 'Зоны безопасности';

  @override
  String get water_avoidOpening => 'Разводные мосты';

  @override
  String get water_notForNavigation => 'Не для навигации';

  @override
  String get water_noData =>
      'Скачайте «Построение маршрутов по воде» для этого района морских карт в разделе «Офлайн-карты».';

  @override
  String water_routingMissing(String area) {
    return 'Маршрутов по воде для $area нет на этом телефоне.';
  }

  @override
  String get route_onLand => 'Маршрут по суше';

  @override
  String get route_onWater => 'Маршрут по воде';

  @override
  String get water_noTiles => 'Здесь нет маршрутов по воде';

  @override
  String get water_mixedBuilds =>
      'Обновите маршруты по воде в разделе «Офлайн-карты»: их районы из разных сборок.';

  @override
  String get water_noWater => 'Здесь нет воды, по которой может пройти лодка';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Под $count пролётами без высоты прохода на карте',
      many: 'Под $count пролётами без высоты прохода на карте',
      few: 'Под $count пролётами без высоты прохода на карте',
      one: 'Под $count пролётом без высоты прохода на карте',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Формат координат';

  @override
  String get map_copyPosition => 'Копировать координаты';

  @override
  String get sheet_copyKey => 'Копировать ключ';

  @override
  String get poiKind_park => 'Парк';

  @override
  String get poiKind_protectedArea => 'Охраняемая территория';

  @override
  String get common_more => 'Ещё';

  @override
  String get common_less => 'Свернуть';

  @override
  String get locationSharing_noPosition =>
      'У вашего радио ещё нет местоположения, поэтому его никто не видит';

  @override
  String get locationSharing_adverts => 'Местоположение в анонсах';

  @override
  String get dialog_positionHint => 'Вставьте координаты или ссылку на карту';

  @override
  String get dialog_positionUnreadable => 'Здесь не удаётся прочитать позицию';

  @override
  String get locationSharing_share => 'Делиться моим местоположением';

  @override
  String get chats_advertise => 'Анонсировать';

  @override
  String get tray_drawing => 'Рисунок';

  @override
  String get drawing_tabDraw => 'Рисование';

  @override
  String get drawing_tabPaste => 'Вставка';

  @override
  String get drawing_toolPen => 'Перо';

  @override
  String get drawing_toolLine => 'Линия';

  @override
  String get drawing_toolRect => 'Прямоугольник';

  @override
  String get drawing_toolCircle => 'Круг';

  @override
  String get drawing_toolEllipse => 'Эллипс';

  @override
  String get drawing_toolArrow => 'Стрелка';

  @override
  String get drawing_undo => 'Отменить';

  @override
  String get drawing_caption => 'Подпись';

  @override
  String get drawing_captionHint => 'Необязательно, показывается под рисунком';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max байт';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count точек',
      many: '$count точек',
      few: '$count точки',
      one: '$count точка',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Все нарисованные точки сохранены.';

  @override
  String drawing_simplified(String percent) {
    return 'Упрощено: линии отклоняются от исходных не более чем на $percent% размера рисунка.';
  }

  @override
  String get drawing_tooDetailed =>
      'Слишком много деталей для одного сообщения, даже после упрощения. Отмените штрих или используйте фигуры — они занимают гораздо меньше места.';

  @override
  String get drawing_empty => 'Рисуйте пальцем или выберите фигуру.';

  @override
  String get drawing_pasteHint =>
      'Вставьте SVG-файл или данные контура, например M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Применить SVG';

  @override
  String get drawing_pasteNote =>
      'Цвета и заливки не передаются: рисунок отправляется линиями и отображается цветом пера получателя.';

  @override
  String get drawing_pasteEmpty => 'Сначала вставьте SVG или данные контура.';

  @override
  String get drawing_pasteTooBig =>
      'Слишком большой или детальный SVG: прочитать его не удаётся. Вставьте SVG поменьше.';

  @override
  String get drawing_pasteUnreadable =>
      'Приложение не может прочитать это как SVG.';

  @override
  String get drawing_pasteNothing =>
      'В этом SVG нет ничего видимого — рисовать нечего.';

  @override
  String get drawing_copySvg => 'Копировать SVG';

  @override
  String get appSettings_drawings => 'Рисунки';

  @override
  String get appSettings_drawingsSubtitle =>
      'Картинки, отправляемые в виде SVG, и как они выглядят у вас';

  @override
  String get drawingSettings_show => 'Показывать рисунки';

  @override
  String get drawingSettings_showSubtitle =>
      'Если выключено, вместо рисунков показывается код SVG';

  @override
  String get drawingSettings_penColor => 'Цвет пера';

  @override
  String get drawingSettings_colorCode => 'Код цвета';

  @override
  String get drawingSettings_lineWidth => 'Толщина линии';

  @override
  String get drawingSettings_glow => 'Свечение';

  @override
  String get drawingSettings_scanlines => 'Линии развёртки';

  @override
  String get drawing_toolRoute => 'Маршрут';

  @override
  String get drawing_toolX => 'Крестик';

  @override
  String get drawing_routeHint =>
      'Нажимайте, чтобы добавлять точки. Чтобы закончить, нажмите на последнюю ещё раз.';

  @override
  String get drawing_mapNone => 'Без карты';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Рисовать здесь';

  @override
  String get drawing_moveMap => 'Переместить карту';

  @override
  String get drawing_mapHint =>
      'Найдите нужное место, перемещая и масштабируя карту, затем нажмите «Рисовать здесь».';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance в ширину';
  }

  @override
  String get drawing_mapNotDownloaded => 'Эта область не скачана';

  @override
  String get listFilter_hopsAway => 'Число переходов';

  @override
  String get listFilter_lastHeard => 'Последний приём';

  @override
  String get listFilter_heardAnyTime => 'За всё время';

  @override
  String get listFilter_heardHour => 'Последний час';

  @override
  String get listFilter_heardTwoDays => 'Последние 48 часов';

  @override
  String get listFilter_heardWeek => 'Последние 7 дней';

  @override
  String settings_radioFirmware(String version) {
    return 'Прошивка радио $version';
  }

  @override
  String get settings_locationTapMap =>
      'Коснитесь карты, чтобы задать позицию, или введите числа.';

  @override
  String get settings_locationGpsNote =>
      'При включённом GPS радио заменяет эту позицию, как только GPS определит местоположение.';

  @override
  String get settings_gpsSleep => 'Сон GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Всегда включён';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Просыпается раз в $count минуты',
      many: 'Просыпается раз в $count минут',
      few: 'Просыпается раз в $count минуты',
      one: 'Просыпается раз в $count минуту',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Просыпается раз в $count часа',
      many: 'Просыпается раз в $count часов',
      few: 'Просыпается раз в $count часа',
      one: 'Просыпается раз в $count час',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Экономит энергию. Позиция может быть такой давности.';

  @override
  String get settings_gpsSleepFailed => 'Радио не изменило сон GPS';

  @override
  String get settings_gpsSleepTrax =>
      'TRAX держит его включённым, пока вы не выйдете';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count перехода',
      many: '$count переходов',
      few: '$count перехода',
      one: '1 переход',
      zero: 'Напрямую',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Прямая видимость';

  @override
  String get los_reachFromMe => 'Радиопокрытие от меня';

  @override
  String get los_lineFromMe => 'Прямая видимость от меня';

  @override
  String get los_reachFromHere => 'Радиопокрытие отсюда';

  @override
  String los_reachFrom(String name) {
    return 'Радиопокрытие: $name';
  }

  @override
  String get los_reach => 'Радиопокрытие';

  @override
  String get los_clear => 'Свободно';

  @override
  String get los_marginal => 'На грани';

  @override
  String get los_blocked => 'Закрыто';

  @override
  String get los_cantTell => 'Неизвестно';

  @override
  String get los_checking => 'Проверка…';

  @override
  String get los_failed => 'Здесь не удалось рассчитать прямую видимость.';

  @override
  String get los_pickTarget => 'Нажмите на человека или место на карте.';

  @override
  String get los_noPosition =>
      'Ваше местоположение пока неизвестно. Нажмите на карту, чтобы начать оттуда.';

  @override
  String get los_nothingInWay => 'Препятствий нет.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Рельеф в $distance от вас на $height выше линии.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Рельеф в $distance от начала на $height выше линии.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Рельеф в $distance от вас подходит к линии на $height.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Рельеф в $distance от начала подходит к линии на $height.';
  }

  @override
  String get los_higherHelps =>
      'Поможет более высокое место или более высокая антенна.';

  @override
  String los_noContours(String length) {
    return 'На $length этой линии нет горизонталей.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'На $length этой линии нет горизонталей ($regions).';
  }

  @override
  String get los_noContoursArea => 'Для части этой области нет горизонталей.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Для части этой области нет горизонталей ($regions).';
  }

  @override
  String get los_noHeightData => 'Для этой области пока нет данных о высоте.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Скачать горизонтали: $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Скачайте здесь горизонтали до поездки (нужен интернет).';

  @override
  String get los_spotBelowLowest => 'Ниже уровня моря: высота неизвестна.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name ниже уровня моря: высота неизвестна.';
  }

  @override
  String get los_youBelowLowest =>
      'Вы ниже уровня моря: высота неизвестна. При включённом GPS используется высота рации.';

  @override
  String get los_noLinesNear =>
      'У этого конца нет горизонталей: высота неизвестна.';

  @override
  String get los_from => 'Откуда';

  @override
  String get los_to => 'Куда';

  @override
  String get los_thisRadio => 'Эта рация';

  @override
  String get los_me => 'Я';

  @override
  String los_meAgo(String age) {
    return 'Я, $age';
  }

  @override
  String get los_meByHand => 'Я, местоположение задано вручную';

  @override
  String get los_meNotYetGps => 'Я, местоположение ещё не обновлено по GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Антенна';

  @override
  String get los_handHeld => 'В руке';

  @override
  String get los_vehicle => 'На машине';

  @override
  String get los_raised => 'Поднятая';

  @override
  String get los_raisedTitle => 'Поднятая антенна';

  @override
  String get los_raisedLabel => 'Высота над землёй';

  @override
  String get los_terrainOnly => 'Только рельеф, по скачанным горизонталям.';

  @override
  String los_credits(String credits) {
    return 'Высоты: $credits';
  }

  @override
  String get los_aboutTitle => 'О прямой видимости';

  @override
  String get los_helpBody =>
      'Ответ основан только на рельефе, взятом из скачанных горизонталей. Он ничего не знает о деревьях, зданиях, людях, линиях электропередачи или других антеннах, а вершина холма может быть до одной горизонтали выше, чем нарисовано.\n\n«Свободно» значит, что рельеф не мешает. Это не гарантирует, что сообщение дойдёт. «На грани» значит, что рельеф подходит близко к линии. «Закрыто» значит, что рельеф мешает: сообщение ещё может пройти через один невысокий хребет, но не рассчитывайте на это.\n\nПроверьте это на местности со своими рациями, прежде чем полагаться на результат.';

  @override
  String los_reachShaded(String distance) {
    return 'Закрашено: рельеф не мешает связи с рацией в руке, до $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Часть рельефа не удаётся рассчитать (ниже уровня моря), поэтому она не закрашена.';

  @override
  String get los_reachTapHint =>
      'Нажмите на карту или имя, чтобы увидеть прямую видимость до этой точки.';

  @override
  String get los_positionGuessed => 'Предполагаемая позиция';

  @override
  String los_positionGuessedVia(String names) {
    return 'Предполагаемая позиция (через $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Смотреть дальше ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Никого с местоположением в пределах $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Горизонтали для прямой видимости';

  @override
  String get contacts_deleteComesBack =>
      'Радио само сохраняет такие контакты, поэтому он вернётся, когда его услышат в следующий раз.';

  @override
  String get tray_contact => 'Контакт';

  @override
  String get shareContact_title => 'Поделиться контактом';

  @override
  String get shareContact_myContact => 'Мой контакт';

  @override
  String get regions_title => 'Регионы';

  @override
  String get regions_settingsSubtitle =>
      'Сообщения канала только в одной местности';

  @override
  String get regions_intro =>
      'Регион держит сообщения канала на ретрансляторах, которые обслуживают одну местность. Ретранслятор, не знающий региона, не передаст сообщение дальше, поэтому используйте имена, которые используют ретрансляторы в вашей местности.';

  @override
  String get regions_yourRegions => 'Ваши регионы';

  @override
  String get regions_empty =>
      'Регионов пока нет. Добавьте имя, которое используют ретрансляторы в вашей местности.';

  @override
  String get regions_add => 'Добавить регион';

  @override
  String get regions_nameLabel => 'Имя региона';

  @override
  String get regions_nameHelp => 'Регистр важен: SF и sf — два разных региона.';

  @override
  String get regions_nameBadCharacter =>
      'Пробелы, точки, запятые и большинство знаков препинания нельзя.';

  @override
  String get regions_nameTooLong => 'Слишком длинное: не больше 30 байт.';

  @override
  String get regions_nameExists => 'Уже есть в вашем списке.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используют $count канала',
      many: 'Используют $count каналов',
      few: 'Используют $count канала',
      one: 'Использует $count канал',
      zero: 'Не используется ни одним каналом',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Удалить $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count канала используют этот регион. Они останутся без региона.',
      many: '$count каналов используют этот регион. Они останутся без региона.',
      few: '$count канала используют этот регион. Они останутся без региона.',
      one: '$count канал использует этот регион. Он останется без региона.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Регион радио по умолчанию';

  @override
  String get regions_radioDefaultHelp =>
      'Хранится в радио. Его используют каналы без своего региона, личные сообщения и адверты, из любого приложения.';

  @override
  String get regions_none => 'Нет';

  @override
  String get regions_radioNoAnswer =>
      'Радио не приняло изменение. Попробуйте ещё раз.';

  @override
  String get regions_inQr => 'Регион в QR-кодах каналов';

  @override
  String get regions_inQrSubtitle =>
      'Включено: QR-код канала содержит его регион, а сканирование кода задаёт регион из него.';

  @override
  String get regions_unsupported =>
      'Прошивка этого радио слишком старая для регионов.';

  @override
  String get channelRegion_title => 'Регион';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Нет (по умолчанию в радио: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Везде (без региона)';

  @override
  String get channelRegion_help =>
      'Сообщения этого канала идут только через ретрансляторы, которые знают его регион.';

  @override
  String get channelRegion_manage => 'Управление регионами';

  @override
  String channelRegion_qrLine(String name) {
    return 'Регион: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Какие регионы передаёт этот ретранслятор';

  @override
  String get repeaterRegions_reading => 'Чтение регионов ретранслятора…';

  @override
  String get repeaterRegions_tooOld =>
      'Прошивка этого ретранслятора слишком старая, чтобы управлять его регионами здесь. Нужна 1.15 или новее.';

  @override
  String get repeaterRegions_noAnswer =>
      'Ретранслятор не ответил. Попробуйте ещё раз.';

  @override
  String get repeaterRegions_noRegion => 'Повторять сообщения без региона';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Большинство отправляет без региона. Если выключить, этот ретранслятор перестанет передавать их сообщения.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Перестать повторять сообщения без региона?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Все поблизости, кто не использует регион, больше не будут повторяться этим ретранслятором.';

  @override
  String get repeaterRegions_turnOff => 'Выключить';

  @override
  String get repeaterRegions_own => 'Собственный регион ретранслятора';

  @override
  String get repeaterRegions_ownHelp =>
      'Его используют адверты ретранслятора, а также его ответы, когда он не знает, в каком регионе пришёл запрос.';

  @override
  String get repeaterRegions_onRepeater => 'Регионы на этом ретрансляторе';

  @override
  String get repeaterRegions_empty =>
      'Регионов пока нет. Сообщение с регионом повторяется здесь, только когда его регион добавлен.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'Список ретранслятора длинный, и его ответ обрезан, поэтому здесь могут быть не все регионы.';

  @override
  String get repeaterRegions_repeated => 'Повторяется';

  @override
  String get repeaterRegions_notRepeated => 'Не повторяется';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Удалить $name с ретранслятора?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'У ретранслятора ещё есть регионы под этим. Сначала удалите их.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Ретранслятор ответил: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Из ваших регионов';

  @override
  String get repeaterRegions_alreadyThere => 'Уже есть на этом ретрансляторе.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Включить регион $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Только рядом (без ретрансляторов)';

  @override
  String get channelRegion_nearby => 'Только рядом';

  @override
  String get channelRegion_nearbyHelp =>
      'Слышат только радио в зоне досягаемости. Отправляется один раз, без повторов.';

  @override
  String get channelRegion_nearbyTrip =>
      'Отчёты TRAX в этом канале другие радио дальше не передадут.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Регионы: $names и сообщения без региона';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Регионы: только $names, без сообщений без региона';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Регионов нет';

  @override
  String get nearbyRegions_nothing =>
      'Ничего не повторяет: ни регионов, ни сообщений без региона';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago назад';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ретранслятора рядом',
      many: '$count ретрансляторов рядом',
      few: '$count ретранслятора рядом',
      one: '$count ретранслятор рядом',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier =>
      'Ни один ретранслятор рядом его не передаёт';

  @override
  String get regions_heardNearby => 'Услышаны от ретрансляторов рядом';

  @override
  String regions_nearbySpelling(String name) {
    return 'Ретрансляторы рядом пишут его как $name';
  }

  @override
  String get regions_useSpelling => 'Использовать';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Неизвестный вам (код $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Отправлено в $region · нет признаков, кто получил. Ретрансляторы, не знающие $region, его отбрасывают.';
  }

  @override
  String get myLocation_title => 'Моё местоположение';

  @override
  String get myLocation_onlyYou => 'Только вы';

  @override
  String get myLocation_people => 'Выбранные вами люди могут запрашивать';

  @override
  String get myLocation_everyone =>
      'Все сохранённые в вашем радио могут запрашивать';

  @override
  String get myLocation_adverts => 'В ваших анонсах';

  @override
  String get myLocation_gpsNoFix => 'GPS вкл., позиции пока нет';

  @override
  String get myLocation_radioGps => 'GPS радио';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Позиция $ago назад · $position';
  }

  @override
  String get myLocation_noFix => 'Позиции пока нет.';

  @override
  String get myLocation_offSaves => 'Выключение экономит батарею.';

  @override
  String myLocation_lastFix(String time) {
    return 'Последняя позиция в $time.';
  }

  @override
  String get myLocation_inAdverts => 'В моих анонсах';

  @override
  String get myLocation_advertsHint => 'Любой, кто слышит ваше радио';

  @override
  String get myLocation_advertsInfo =>
      'Ваши анонсы передают ваше местоположение всем, кто их слышит: позицию GPS, а при выключенном GPS — последнюю позицию или введённое вручную местоположение. Они уходят, только когда вы отправляете анонс сами или это делает TRAX.';

  @override
  String get myLocation_peopleWho => 'Кто может запрашивать';

  @override
  String get myLocation_nobody => 'Никто';

  @override
  String myLocation_allSaved(int count) {
    return 'Все сохранённые в вашем радио ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Выбрать отдельных людей';

  @override
  String get myLocation_batterySensors => 'Батарея и датчики';

  @override
  String get myLocation_peopleHint =>
      'Они могут запросить у вашего радио, где оно и какой у него заряд батареи.';

  @override
  String get myLocation_addSomeone => 'Добавить человека';

  @override
  String myLocation_search(int count) {
    return 'Поиск по контактам ($count)';
  }

  @override
  String get myLocation_recent => 'Последние сообщения';

  @override
  String get myLocation_canAsk => 'Может запрашивать';

  @override
  String get myLocation_gpsFix => 'GPS-привязка';

  @override
  String get myLocation_fix3d => '3D-привязка';

  @override
  String get myLocation_fix2d => '2D-привязка';

  @override
  String get myLocation_fixNow => 'Есть привязка';

  @override
  String get myLocation_noFixNow => 'Нет привязки';

  @override
  String get myLocation_satellitesLabel => 'Используемые спутники';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count спутника',
      many: '$count спутников',
      few: '$count спутника',
      one: '$count спутник',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Поиск привязки';

  @override
  String myLocation_searching(String time) {
    return 'Поиск уже $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Период GPS';

  @override
  String myLocation_every(String time) {
    return 'Раз в $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Следующая привязка';

  @override
  String myLocation_nextFix(String time) {
    return 'Следующая привязка через $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Выключатель GPS';

  @override
  String get myLocation_switchedOff => 'Выключен на радио';

  @override
  String get myLocation_locateNow => 'Определить сейчас';

  @override
  String get myLocation_locateFailed => 'GPS не проснулся';

  @override
  String get iconHelp_title => 'Что означают значки';

  @override
  String get iconHelp_tap => 'Нажмите на значок на панели, чтобы открыть его.';

  @override
  String get iconHelp_radio => 'Радио';

  @override
  String get iconHelp_battery => 'Батарея радио';

  @override
  String get iconHelp_batteryText => 'Нажмите, чтобы увидеть напряжение.';

  @override
  String get iconHelp_signal => 'Сигнал';

  @override
  String get iconHelp_signalText =>
      'Насколько хорошо ваше радио слышит лучший репитер рядом с вами. Нажмите, чтобы открыть список.';

  @override
  String get iconHelp_repeaters => 'Слышимые репитеры';

  @override
  String get iconHelp_repeatersText => 'Сколько · код лучшего · как давно';

  @override
  String get iconHelp_traxOff => 'Режим TRAX выключен';

  @override
  String get iconHelp_traxOn => 'Режим TRAX включён';

  @override
  String get iconHelp_traxOnText => 'Ваше радио на частоте группы.';

  @override
  String get iconHelp_who => 'Моё местоположение: кто его видит';

  @override
  String get iconHelp_people => 'Выбранные вами люди';

  @override
  String get iconHelp_peopleText =>
      'Они могут запросить у вашего радио, где оно.';

  @override
  String get iconHelp_advertsText => 'Любой, кто слышит ваше радио.';

  @override
  String get iconHelp_gps => 'Моё местоположение: GPS радио';

  @override
  String get iconHelp_filled => 'Закрашенный: GPS вкл.';

  @override
  String get iconHelp_outline => 'Контур: GPS выкл.';

  @override
  String get iconHelp_dashed => 'Пунктир: GPS-позиции пока нет';

  @override
  String get iconHelp_red => 'Красный: позиции нет, а кто-то может его видеть';

  @override
  String get traxGuide_title => 'Как работает TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX показывает, где все находятся, только через ваши радио: без сотовой связи, без репитеров. Допустим, вы идёте впереди, друзья — позади, а завтра присоединятся ещё люди.';

  @override
  String get traxGuide_beforeTitle => 'Перед выходом';

  @override
  String get traxGuide_before =>
      'Создайте приватный канал для поездки. Все присоединяются к нему, добавляют друг друга в контакты и один раз пишут в нём.';

  @override
  String get traxGuide_trailheadTitle => 'В начале маршрута';

  @override
  String get traxGuide_trailhead =>
      'Когда у радио появится GPS-позиция, нажмите на след ботинка, затем «Перейти в TRAX». Радио перейдёт на частоту группы, а остальные получат «Тоже перейти?».';

  @override
  String get traxGuide_trailTitle => 'На маршруте';

  @override
  String get traxGuide_trail =>
      'Каждый телефон раз в минуту-две отправляет местоположение своего радио в канал поездки, а время от времени — и свой трек. Кнопка с тремя людьми на карте показывает всех: как далеко, в какой стороне, когда их слышали.';

  @override
  String get traxGuide_behindTitle => 'Друзья позади';

  @override
  String get traxGuide_behind =>
      'Каждое радио передаёт сообщения остальных дальше, поэтому их сообщения доходят до тех, кто впереди, через вас. Они видят вас на карте в виде вашего значка; нажатие показывает ваш трек, по которому можно идти.';

  @override
  String get traxGuide_quietTitle => 'Кто-то молчит?';

  @override
  String get traxGuide_quiet =>
      'В их карточке видно, когда их слышали в последний раз. Спросите их радио: оно ответит само, даже если телефон выключен.';

  @override
  String get traxGuide_joinTitle => 'Присоединиться на следующий день';

  @override
  String get traxGuide_join =>
      'Добавьте канал поездки. В настройках TRAX выберите его и конец поездки, а также «Дальний», если группа его использует. Затем переключитесь. Треки всех за последние 2 дня придут постепенно.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'В чате поездки нажмите +, затем SOS. Группа будет получать ваше местоположение каждые 2 минуты, пока вы не отмените.';

  @override
  String get traxGuide_endTitle => 'Когда поездка закончится';

  @override
  String get traxGuide_end =>
      'MeshTrax предложит выйти. Пока вы не выйдете, обычная сеть mesh вас не слышит.';

  @override
  String get traxGuide_iconsTitle => 'Значки';

  @override
  String get traxGuide_member => 'Участник — в виде выбранного им значка';

  @override
  String get traxGuide_memberText => 'Ваш — в настройках TRAX.';

  @override
  String get traxGuide_old => 'Серый: их GPS-позиция может быть устаревшей';

  @override
  String get traxGuide_you => 'Вы';

  @override
  String get traxGuide_yourTrack => 'Ваш трек';

  @override
  String get traxGuide_theirTrack => 'Их трек, пока открыта их карточка';

  @override
  String get traxGuide_tripChannel => 'Канал поездки';

  @override
  String get traxGuide_tripChannelText =>
      'Первый в списке «Чаты», пока TRAX включён.';

  @override
  String get traxGuide_dontShowAgain => 'Больше не показывать';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Импорт';

  @override
  String get trex_importing => 'Импорт…';

  @override
  String get trex_empty => 'TREX пока нет';

  @override
  String get trex_emptyHint =>
      'Импортируйте файлы GPX или zip-архив с ними, чтобы видеть их на карте и следовать по ним.';

  @override
  String get trex_search => 'Поиск TREX';

  @override
  String get trex_sort => 'Сортировка';

  @override
  String get trex_sortNearMe => 'Рядом со мной';

  @override
  String get trex_sortName => 'Название';

  @override
  String get trex_sortNewest => 'Новые';

  @override
  String get trex_sortLength => 'Длина';

  @override
  String trex_importAdded(int count) {
    return 'Импортировано TREX: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Уже есть в TREX: $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено $count фото',
      one: 'Восстановлено $count фото',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $count фото',
      one: 'Не удалось прочитать $count фото',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count файла нет линии',
      many: 'В $count файлах нет линии',
      few: 'В $count файлах нет линии',
      one: 'В $count файле нет линии',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $count файла',
      many: 'Не удалось прочитать $count файлов',
      few: 'Не удалось прочитать $count файла',
      one: 'Не удалось прочитать $count файл',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Нечего импортировать';

  @override
  String trex_away(String distance) {
    return 'В $distance от вас';
  }

  @override
  String trex_climbFact(String height) {
    return 'Подъём $height';
  }

  @override
  String get trex_descent => 'Спуск';

  @override
  String trex_atLeast(String value) {
    return 'не менее $value';
  }

  @override
  String get trex_noContours => 'Нет высот: здесь не скачаны горизонтали.';

  @override
  String get trex_downloadContours => 'Скачать горизонтали';

  @override
  String get trex_workingOutHeights => 'Расчёт высот…';

  @override
  String get trex_caveat =>
      'MeshTrax не знает о перекрытиях, размывах и о том, где нужен полный привод.';

  @override
  String get trex_waypoints => 'Путевые точки';

  @override
  String trex_offLine(String distance) {
    return '$distance от TREX';
  }

  @override
  String get trex_follow => 'Следовать';

  @override
  String get trex_stopFollowing => 'Перестать следовать';

  @override
  String get trex_exportGpx => 'Экспорт GPX';

  @override
  String get trex_showOnMap => 'Показать на карте';

  @override
  String get trex_rename => 'Переименовать';

  @override
  String get trex_colour => 'Цвет';

  @override
  String get trex_select => 'Выбрать';

  @override
  String trex_selected(int count) {
    return 'Выбрано: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалить $count TREX?',
      one: 'Удалить $count TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Это нельзя отменить.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Также удалятся $count фото. Это нельзя отменить.',
      one: 'Также удалится $count фото. Это нельзя отменить.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Не экспортировано';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Следовать с конца';

  @override
  String get trex_turnAround => 'Развернуться';

  @override
  String get trex_waitingForPosition =>
      'Ожидание позиции от GPS вашего радио. Ему нужен открытый вид на небо.';

  @override
  String get trex_offWarning => 'Предупреждать при уходе с TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Звук, вибрация и уведомление, если 30 с вы дальше $distance от TREX';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Снова на TREX: $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Карта не скачана для $distance этого TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Нет горизонталей для $distance этого TREX';
  }

  @override
  String get trex_download => 'Скачать';

  @override
  String get trex_saveMyTrack => 'Сохранить мой трек как TREX';

  @override
  String get trex_saveTrackTitle => 'Сохранить ваш трек как TREX?';

  @override
  String get trex_saveTrackText =>
      'Линия позади вас: чтобы пройти её снова или поделиться. Разрывы в ней останутся пропусками.';

  @override
  String get trex_sinceTrax => 'С начала режима TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Последние $hours часа',
      many: 'Последние $hours часов',
      few: 'Последние $hours часа',
      one: 'Последний $hours час',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Весь трек: последние $hours ч';
  }

  @override
  String get trex_noTrackYet => 'Трека для сохранения пока нет';

  @override
  String trex_trackName(String when) {
    return 'Трек $when';
  }

  @override
  String get trex_alreadyKept => 'Уже в TREX';

  @override
  String trex_savedAs(String name) {
    return 'Сохранено как $name';
  }

  @override
  String get trex_open => 'Открыть';

  @override
  String get trex_fromTrax => 'Из вашего трека TRAX';

  @override
  String get trex_edit => 'Изменить';

  @override
  String get trex_editTitle => 'Изменение TREX';

  @override
  String get trex_undo => 'Отменить';

  @override
  String get trex_redo => 'Повторить';

  @override
  String get trex_editHint =>
      'Нажмите на точку, чтобы изменить её, на линию — чтобы добавить точку, или нажмите и удерживайте, чтобы добавить путевую точку.';

  @override
  String get trex_pointHint => 'Нажмите на карту, чтобы переместить эту точку.';

  @override
  String get trex_startHere => 'Начало здесь';

  @override
  String get trex_endHere => 'Конец здесь';

  @override
  String get trex_splitHere => 'Разделить здесь';

  @override
  String get trex_deletePoint => 'Удалить точку';

  @override
  String get trex_keepTwoPoints => 'Линии нужны две точки';

  @override
  String trex_splitTitle(String name) {
    return 'Разделить $name здесь?';
  }

  @override
  String get trex_splitText =>
      'Часть после этой точки станет отдельным TREX. Изменения, сделанные до сих пор, сохранятся вместе с ней, и отменить их потом будет нельзя.';

  @override
  String get trex_split => 'Разделить';

  @override
  String trex_splitPartName(String name) {
    return '$name, часть 2';
  }

  @override
  String get trex_splitDone => 'Разделено надвое';

  @override
  String get trex_join => 'Присоединить другой TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Присоединить $name к концу?';
  }

  @override
  String get trex_joinStraight => 'С прямым участком между ними';

  @override
  String get trex_joinGap => 'С пропуском между ними';

  @override
  String get trex_joinButton => 'Присоединить';

  @override
  String get trex_waypoint => 'Путевая точка';

  @override
  String get trex_waypointName => 'Название';

  @override
  String get trex_waypointNote => 'Заметка';

  @override
  String get trex_change => 'Изменить';

  @override
  String get trex_move => 'Переместить';

  @override
  String get trex_waypointMoveHint =>
      'Нажмите на карту там, где должна быть путевая точка.';

  @override
  String get trex_leaveTitle => 'Выйти без сохранения?';

  @override
  String trex_leaveText(String name) {
    return 'Ваши изменения в $name будут потеряны.';
  }

  @override
  String get trex_keepEditing => 'Продолжить правку';

  @override
  String get trex_leave => 'Выйти';

  @override
  String get trex_new => 'Новый TREX';

  @override
  String get trex_newTitle => 'Новый TREX';

  @override
  String get trex_newName => 'Новый TREX';

  @override
  String get trex_nameTitle => 'Назовите этот TREX';

  @override
  String get trex_noRouteHere =>
      'Здесь нет пути по дорогам и тропам: прямой участок';

  @override
  String get trex_findingWay => 'Поиск пути…';

  @override
  String get trex_buildFirstHint => 'Нажмите на карту там, где начало.';

  @override
  String get trex_buildNextHint => 'Нажмите на карту для следующей точки.';

  @override
  String get trex_noRoutingData =>
      'Данные для маршрутов не скачаны, поэтому участки прямые.';

  @override
  String trex_offPaths(String distance) {
    return '$distance вне дорог и троп';
  }

  @override
  String get trex_straight => 'По прямой';

  @override
  String get trex_backToStart => 'Назад к началу';

  @override
  String get trex_returnSameWay => 'Обратно тем же путём';

  @override
  String get trex_saveFailed => 'Не удалось сохранить TREX. Попробуйте снова.';

  @override
  String trex_redoLastAs(String type) {
    return 'Последний участок заново: $type';
  }

  @override
  String get trex_leaveNewText => 'Этот новый TREX будет потерян.';

  @override
  String get trex_saveRoute => 'Сохранить как TREX';

  @override
  String trex_routeName(String destination) {
    return 'До $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Кнопками ниже выберите, как туда добраться.';

  @override
  String get trex_share => 'Поделиться';

  @override
  String get trex_shareOn => 'Поделиться в канале';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Отправить $name в $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      many: '$packets пакетов',
      few: '$packets пакета',
      one: '$packets пакет',
    );
    return '$_temp0 — примерно как фото. Все в канале, у кого MeshTrax, смогут его сохранить. Его заметки и фото останутся на этом телефоне.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel — хэштег-канал: любой, кто знает его название, может прочитать этот маршрут с его началом, концом и путевыми точками. Его показывает только MeshTrax, так что большинство людей там его не увидят, но каждый репитер снова отправляет его целиком.';
  }

  @override
  String get trex_noChannel =>
      'TREX отправляются в приватные каналы и хэштег-каналы. Добавьте такой канал, чтобы поделиться.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count путевой точки в конце не помещаются и не будут отправлены.',
      many: '$count путевых точек в конце не помещаются и не будут отправлены.',
      few: '$count путевые точки в конце не помещаются и не будут отправлены.',
      one: '$count путевая точка в конце не помещается и не будет отправлена.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Подключите радио, чтобы поделиться';

  @override
  String get trex_radioTooOld =>
      'Прошивка этого радио слишком старая, чтобы делиться TREX. Нужна версия 1.15 или новее.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Пакет $packet из $packets';
  }

  @override
  String get trex_notSent => 'Не отправлено';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count путевой точки',
      many: '$count путевых точек',
      few: '$count путевые точки',
      one: '$count путевая точка',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'От $name';
  }

  @override
  String get trex_saved => 'Сохранено';

  @override
  String get trex_cantRead => 'Этот TREX не удаётся прочитать';

  @override
  String get trex_waitTitle => 'Подождите с отправкой';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Подождите $minutes минуты',
      many: 'Подождите $minutes минут',
      few: 'Подождите $minutes минуты',
      one: 'Подождите $minutes минуту',
    );
    return '$_temp0: на частотах MeshCore фото и TREX через репитеры делят эфир.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX от $name: $have из $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance впереди вас по TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance позади вас по TREX';
  }

  @override
  String get trex_withYou => 'Рядом с вами на TREX';

  @override
  String get trex_gpsOff => 'GPS вашего радио выключен, поэтому прогресса нет';

  @override
  String get trex_notConnectedFollow => 'Подключите радио, чтобы следовать';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Радио не подключено · последняя позиция $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Последняя позиция: $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Осталось $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return 'Пройдено $distance';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance до $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Направление: $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Вне TREX: $distance от $name. Направление: $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Следование прекращено: $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Следование в обратную сторону: $name';
  }

  @override
  String trex_followingName(String name) {
    return 'Следование: $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX — это треки позади вас. TREX — это маршруты впереди вас.';

  @override
  String get trexGuide_title => 'Как работает TREX';

  @override
  String get trexGuide_lead =>
      'TRAX — это треки позади людей. TREX — маршруты, по которым они идут: линия на карте, её путевые точки и высоты.';

  @override
  String get trexGuide_getTitle => 'Где взять';

  @override
  String get trexGuide_get =>
      'Импортируйте файлы GPX или zip-архив с ними, сохраните свой трек TRAX, постройте TREX точка за точкой через «Новый TREX» или сохраните тот, которым друг поделился в чате.';

  @override
  String get trexGuide_followTitle => 'Следуйте по нему';

  @override
  String get trexGuide_follow =>
      'Нажмите на TREX, затем «Следовать». Панель над картой показывает, сколько осталось, и следующую путевую точку. «Следовать с конца» — чтобы идти в обратную сторону.';

  @override
  String get trexGuide_offTitle => 'Вне TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Если вы 30 с дальше $distance от него, телефон предупредит вас и подскажет, в какой он стороне. Это работает по GPS вашего радио: если GPS выключен или позиция устарела, панель так и скажет и предупреждать не будет.';
  }

  @override
  String get trexGuide_straightTitle => 'Пунктирные участки';

  @override
  String get trexGuide_straight =>
      'Пунктирный участок идёт по прямой, вне дорог и троп: через сухое русло, дюны или открытую местность. Никто не обещает, что там можно пройти.';

  @override
  String get trexGuide_heightsTitle => 'Высоты';

  @override
  String get trexGuide_shareOn =>
      '«Поделиться» отправляет TREX по радио в приватный канал или хэштег-канал, несколькими пакетами, в темпе фото. В хэштег-канале маршрут может прочитать любой, кто знает его название.';

  @override
  String get trexGuide_heights =>
      'Подъём и профиль высот берутся из скачанных вами горизонталей, а не из файла, поэтому все TREX измеряются одинаково.';

  @override
  String get trexGuide_shareTitle => 'Поделиться';

  @override
  String get trexGuide_photosTitle => 'Фото';

  @override
  String get trexGuide_photos =>
      'Добавляйте фото в TREX из его карточки — они встают туда, где были сняты. Фото, снятое в MeshTrax, сохраняется и в галерее телефона. Фото не попадают в резервные копии: экспорт «GPX с фото» сохраняет их вместе с TREX.';

  @override
  String get trex_sendAgain => 'Отправить снова';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX от $name пришёл не полностью ($have из $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Поделиться TREX';

  @override
  String get trex_openTrex => 'Открыть TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$name: $distance по маршруту';
  }

  @override
  String get trex_selectAll => 'Выбрать все';

  @override
  String trex_importCouldntRead(String names) {
    return 'Не удалось прочитать: $names';
  }

  @override
  String get trex_symbolPlace => 'Место';

  @override
  String get trex_symbolFlag => 'Флаг';

  @override
  String get trex_symbolCamp => 'Лагерь';

  @override
  String get trex_symbolWater => 'Вода';

  @override
  String get trex_symbolLodge => 'Приют или хижина';

  @override
  String get trex_symbolMine => 'Шахта';

  @override
  String get trex_symbolInfo => 'Информация';

  @override
  String get trex_colourPurple => 'Фиолетовый';

  @override
  String get trex_colourPink => 'Розовый';

  @override
  String get trex_colourTeal => 'Бирюзовый';

  @override
  String get trex_colourBrown => 'Коричневый';

  @override
  String get trex_colourOlive => 'Оливковый';

  @override
  String get trex_colourIndigo => 'Индиго';

  @override
  String get trex_photos => 'Фото';

  @override
  String get trex_addPhoto => 'Добавить фото';

  @override
  String get trex_photoUntitled => 'Фото';

  @override
  String get trex_openPhoto => 'Открыть фото';

  @override
  String get trex_takePhoto => 'Сделать фото';

  @override
  String get trex_fromPhotos => 'Из галереи';

  @override
  String get trex_placePhotoTitle => 'Где сделано фото?';

  @override
  String get trex_placeTaken => 'По данным фото';

  @override
  String get trex_placeHere => 'Где я сейчас';

  @override
  String get trex_placeOnMap => 'Выбрать на карте';

  @override
  String trex_alongTrex(String distance) {
    return '$distance по TREX';
  }

  @override
  String get trex_photoCaption => 'Подпись';

  @override
  String get trex_add => 'Добавить';

  @override
  String get trex_next => 'Далее';

  @override
  String get trex_photoBackupHint =>
      'Фото не попадают в резервные копии: их сохраняет экспорт «GPX с фото».';

  @override
  String trex_photoAddedOn(String date) {
    return 'Добавлено $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance по маршруту';
  }

  @override
  String get trex_photoAdded => 'Фото добавлено';

  @override
  String get trex_photoAddedSaved =>
      'Фото добавлено и сохранено в галерее телефона';

  @override
  String get trex_photoNotKept => 'Не удалось сохранить фото';

  @override
  String get trex_photoMissing => 'Фото нет на этом телефоне';

  @override
  String get trex_photoMissingHint =>
      'Фото не попадают в резервные копии. Их сохраняет экспорт «GPX с фото».';

  @override
  String get trex_photoBringBack =>
      'Чтобы вернуть его, импортируйте zip-архив из экспорта «GPX с фото».';

  @override
  String get trex_coverSet => 'Сделать обложкой';

  @override
  String get trex_coverIs => 'Обложка';

  @override
  String get trex_movePhoto => 'Переместить';

  @override
  String get trex_deletePhotoTitle => 'Удалить это фото?';

  @override
  String get trex_deletePhotoBody => 'Оно удалится из TREX и с этого телефона.';

  @override
  String get trex_placePickHint => 'Нажмите на карту там, где сделано фото.';

  @override
  String get trex_placeHereButton => 'Поставить здесь';

  @override
  String get trex_exportGpxOnly => 'Только GPX';

  @override
  String get trex_exportWithPhotos => 'GPX с фото';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$name: $distance по маршруту · добавлено $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Проверять у наблюдателей в $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Спрашивает наблюдателей, услышано ли каждое отправленное здесь сообщение';

  @override
  String get channelRegion_observersOff =>
      'Здесь без проверки у наблюдателей и без повторной отправки, если сообщение передал только один ретранслятор';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Ни один наблюдатель не услышал последние отправки здесь ($count). Новая попытка: $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Миниатюры YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Показывает картинку для ссылок на YouTube в чатах, загруженную с YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Автовоспроизведение GIF';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Выкл.: GIF показывает первый кадр, пока вы не нажмёте на него';

  @override
  String get alert_warning => 'Штормовое предупреждение';

  @override
  String get alert_watch => 'Угроза опасной погоды';

  @override
  String get alert_advisory => 'Неблагоприятная погода';

  @override
  String get alert_statement => 'Сообщение о погоде';

  @override
  String get alert_general => 'Предупреждение';

  @override
  String alert_updated(String time) {
    return 'Обновлено $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Отменено $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Отмена от $name, не подтверждена';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Обновление от $name, не подтверждено';
  }

  @override
  String get alert_test => 'Тест';

  @override
  String alert_relayedFrom(String source) {
    return 'Источник: $source · переслано';
  }

  @override
  String get alert_relayed => 'Пересланное предупреждение';

  @override
  String get weather_report => 'Погода';

  @override
  String weather_forecast(String period) {
    return 'Прогноз · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'ясно',
      'sunny': 'солнечно',
      'fair': 'малооблачно',
      'partly': 'переменная облачность',
      'cloudy': 'облачно',
      'overcast': 'пасмурно',
      'fog': 'туман',
      'frz_fog': 'переохлаждённый туман',
      'mist': 'дымка',
      'haze': 'мгла',
      'smoke': 'дым',
      'dust': 'пыль',
      'sand': 'песок',
      'ash': 'пепел',
      'drizzle': 'морось',
      'rain': 'дождь',
      'showers': 'ливневые осадки',
      'tstorm': 'гроза',
      'snow': 'снег',
      'blsnow': 'низовая метель',
      'sleet': 'дождь со снегом',
      'frz_rain': 'ледяной дождь',
      'hail': 'град',
      'wind': 'ветер',
      'funnel': 'воронкообразное облако',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky слабой интенсивности';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky сильной интенсивности';
  }

  @override
  String get weather_skyLabel => 'Небо';

  @override
  String get weather_temperature => 'Температура';

  @override
  String weather_feelsLike(String value) {
    return 'Ощущается как $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Точка росы $value';
  }

  @override
  String weather_high(String value) {
    return 'Макс. $value';
  }

  @override
  String weather_low(String value) {
    return 'Мин. $value';
  }

  @override
  String weather_sea(String value) {
    return 'Море $value';
  }

  @override
  String get weather_humidity => 'Влажность';

  @override
  String get weather_wind => 'Ветер';

  @override
  String weather_gusts(String speed) {
    return 'порывы $speed';
  }

  @override
  String get weather_pressure => 'Давление';

  @override
  String get weather_visibility => 'Видимость';

  @override
  String get weather_cloud => 'Облачность';

  @override
  String get weather_rain => 'Дождь';

  @override
  String get weather_snow => 'Снег';

  @override
  String get weather_rainChance => 'Вероятность осадков';

  @override
  String get weather_uv => 'УФ-индекс';

  @override
  String get weather_airQuality => 'Качество воздуха';

  @override
  String get weather_lightning => 'Ближайшая молния за последние 15 минут';

  @override
  String get weather_waves => 'Волны';

  @override
  String get weather_tide => 'Приливы';

  @override
  String get weather_river => 'Уровень реки / уровень затопления';

  @override
  String get weather_space => 'Космическая погода';

  @override
  String get weather_sun => 'Восход и закат';

  @override
  String get weather_station => 'Станция';

  @override
  String get weather_alertInForce => 'Действующее предупреждение';

  @override
  String get tray_voice => 'Голосовое';

  @override
  String get voice_settingsTitle => 'Голосовые сообщения';

  @override
  String voice_enableHint(String size) {
    return 'Запись, отправка и прослушивание голосовых сообщений по радио. Нужна голосовая модель ($size) на этом телефоне.';
  }

  @override
  String get voice_modelTitle => 'Голосовая модель';

  @override
  String voice_modelNeeded(String size) {
    return 'Нужна для записи и прослушивания голосовых сообщений: $size';
  }

  @override
  String get voice_downloadModel => 'Скачать голосовую модель';

  @override
  String get voice_deleteModel => 'Удалить голосовую модель';

  @override
  String get voice_deleteModelTitle => 'Удалить голосовую модель?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Пока модель не будет скачана снова ($size), голосовые сообщения нельзя будет записывать и прослушивать.';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Голосовая модель ($index из $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Лицензия голосовой модели ($index из $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Лицензии';
  }

  @override
  String get voice_licencesTitle => 'Лицензии голосовой модели';

  @override
  String get voice_licencesIntro =>
      'Голосовые сообщения кодируются с помощью Mimi от Kyutai (CC BY 4.0) и очищаются от фонового шума с помощью RNNoise от Xiph (BSD-3-Clause). Здесь — уведомления и лицензии, которые к ним прилагаются.';

  @override
  String get voice_licencesMissing =>
      'Тексты лицензий скачиваются вместе с голосовой моделью.';

  @override
  String get voice_noiseFilter => 'Шумоподавление';

  @override
  String get voice_noiseFilterHint =>
      'Убирает фоновый шум перед отправкой сообщения';

  @override
  String get voice_quality => 'Качество звука';

  @override
  String get voice_qualityLow => 'Низкое';

  @override
  String get voice_qualityMedium => 'Среднее';

  @override
  String get voice_qualityHigh => 'Высокое';

  @override
  String get voice_qualityDrops =>
      'Длинное сообщение записывается в более низком качестве, чтобы поместиться';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Около $seconds с речи в каждом пакете';
  }

  @override
  String get voice_title => 'Голосовое сообщение';

  @override
  String get voice_cantRead => 'Это голосовое сообщение не удаётся прочитать';

  @override
  String get voice_newer =>
      'Для этого голосового сообщения нужна более новая версия MeshTrax';

  @override
  String get voice_playOnPhone => 'Прослушайте его на телефоне';

  @override
  String get voice_getVoice => 'Включить голосовые сообщения';

  @override
  String voice_getVoiceHint(String size) {
    return 'Чтобы прослушать его, этому телефону нужна голосовая модель: $size.';
  }

  @override
  String get voice_offHint => 'Голосовые сообщения на этом телефоне выключены.';

  @override
  String get voice_getVoiceTitle => 'Включить голосовые сообщения?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax скачает голосовую модель ($size), чтобы записывать и воспроизводить голосовые сообщения. Не закрывайте MeshTrax до конца загрузки; она также видна в разделе «Настройки приложения» → «Обмен сообщениями» → «Голосовые сообщения».';
  }

  @override
  String get voice_play => 'Воспроизвести';

  @override
  String get voice_stop => 'Стоп';

  @override
  String get voice_preparing => 'Готовим к прослушиванию…';

  @override
  String voice_partial(int have, int count) {
    return '$have из $count пакетов';
  }

  @override
  String get voice_noMemory =>
      'Не хватает свободной памяти. Закройте другие приложения и попробуйте снова.';

  @override
  String get voice_playFailed => 'Не удалось воспроизвести';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Голосовое сообщение от $name: $have из $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Голосовое сообщение от $name пришло не полностью ($have из $count)';
  }

  @override
  String get voice_playWhatCame => 'Воспроизвести то, что пришло';

  @override
  String get voice_notConnected =>
      'Подключите радио, чтобы отправить голосовое сообщение';

  @override
  String get voice_radioTooOld =>
      'Прошивка этого радио слишком старая, чтобы отправлять голосовые сообщения. Нужна версия 1.15 или новее.';

  @override
  String get voice_waitTitle => 'Подождите с отправкой';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Подождите $minutes минуты',
      many: 'Подождите $minutes минут',
      few: 'Подождите $minutes минуты',
      one: 'Подождите $minutes минуту',
    );
    return '$_temp0: на частотах MeshCore фото, TREX и голосовые сообщения через репитеры делят эфир.';
  }

  @override
  String get voice_starting => 'Подготовка…';

  @override
  String get voice_recording => 'Запись';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · осталось около $left';
  }

  @override
  String get voice_recordHint =>
      'Паузы сокращаются. Запись остановится сама, когда сообщение заполнится.';

  @override
  String get voice_finishing => 'Завершение…';

  @override
  String get voice_full => 'Сообщение заполнено';

  @override
  String voice_droppedTo(String quality) {
    return '$quality качество, чтобы поместилось';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      many: '$packets пакетах',
      few: '$packets пакетах',
      one: '$packets пакете',
    );
    return '$length в $_temp0 + пакет для восстановления';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Затем фото, TREX и голосовые сообщения через репитеры ждут $minutes мин';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel — открытый канал: любой, кто к нему присоединится, может это услышать.';
  }

  @override
  String get voice_send => 'Отправить';

  @override
  String get voice_listen => 'Прослушать';

  @override
  String get voice_again => 'Перезаписать';

  @override
  String get voice_nothingHeard => 'Речь не обнаружена';

  @override
  String get voice_noMicrophone =>
      'У MeshTrax нет доступа к микрофону. Разрешите его в настройках телефона.';

  @override
  String get voice_failed => 'Запись прервалась';

  @override
  String get repair_settingsTitle => 'Помогать другим получить остальное';

  @override
  String get repair_settingsHint =>
      'Если кому-то не хватает части фото, голосового сообщения или TREX, которые вы получили, ваш телефон может её отправить. Первым отправляет телефон, ближайший к этому человеку.';

  @override
  String get repair_offerTitle => 'Помогать другим получить остальное?';

  @override
  String repair_offerBody(String channel) {
    return 'Фото, голосовые сообщения и TREX идут по сети небольшими частями. Иногда часть теряется, и тот, кому её не хватает, нажимает «Запросить остальное».\n\nКто-то в $channel только что запросил, и у вашего телефона есть недостающие части.\n\nВключите это, и ваш телефон сможет отправить ему эти части. Первым отправляет телефон, ближайший к этому человеку, поэтому обычно отправляет только один.\n\nИногда это занимает немного эфирного времени вашего радио. Изменить это можно в любой момент в Настройках.';
  }

  @override
  String get repair_notNow => 'Не сейчас';

  @override
  String get repair_turnOn => 'Включить';

  @override
  String keyClash_strip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count контакта',
      many: '$count контактов',
      few: '$count контакта',
      one: '$count контакт',
    );
    return 'На радио $_temp0 с одинаковым началом ключа';
  }

  @override
  String get keyClash_title => 'Конфликт ключей на радио';

  @override
  String get keyClash_risk =>
      'Стандартные ЛС могут уйти не тому контакту или оказаться не в том чате';

  @override
  String keyClash_messaged(String when) {
    return 'Вы писали: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Вы не писали';

  @override
  String get keyClash_removeOthers => 'Удалить остальные с радио';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Удалить $names с радио? Ваши чаты с ними тоже удалятся.';
  }

  @override
  String keyClash_with(String names) {
    return 'Конфликт ключа с $names';
  }

  @override
  String get gif_cantLoad =>
      'Не удаётся загрузить GIF\nНажмите, чтобы повторить';

  @override
  String get gif_tapToLoad => 'Нажмите, чтобы загрузить GIF';

  @override
  String get contacts_clockCorrected =>
      'Часы отправителя идут неверно — показано время получения';

  @override
  String get appSettings_privacy => 'Конфиденциальность';

  @override
  String get appSettings_termsOfUse => 'Условия использования';

  @override
  String get appSettings_noBlocked =>
      'Заблокированных пользователей нет. Удерживайте сообщение, чтобы заблокировать отправителя или пожаловаться на него.';

  @override
  String get appSettings_blockedContact => 'Заблокированный контакт';

  @override
  String get appSettings_blockedChannelSender =>
      'Заблокированный отправитель в канале';

  @override
  String get appSettings_unblock => 'Разблокировать';

  @override
  String get appSettings_connection => 'Подключение';

  @override
  String get appSettings_autoConnect => 'Автоподключение при запуске';

  @override
  String get appSettings_autoConnectSubtitle =>
      'При открытии приложения автоматически подключаться к последнему Bluetooth-устройству. Чтобы выбрать другое устройство, отключитесь через меню.';

  @override
  String get appSettings_autoFavorite =>
      'Автоматически добавлять в избранное при переписке';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Автоматически отмечать контакт как избранный, когда вы начинаете с ним переписку. Радио может перезаписать контакт, который не в избранном, поэтому рекомендуется оставить это включённым.';

  @override
  String get appSettings_autoFavoriteOn => 'Автоизбранное включено';

  @override
  String get appSettings_autoFavoriteOff => 'Автоизбранное выключено';

  @override
  String get appSettings_inlineGifs => 'GIF в чате';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Показывать ссылки Giphy в чате как анимированные GIF';

  @override
  String get appSettings_gifsAsLinks => 'Отправлять GIF ссылками';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Отправляет https-ссылку на Giphy вместо кода g:. Люди, чьи приложения не читают коды g:, могут нажать на ссылку, чтобы увидеть GIF.';

  @override
  String get signal_wait => 'Ждите';

  @override
  String notification_reacted(String emoji) {
    return 'Реакция: $emoji';
  }

  @override
  String get notification_sentGif => 'Отправлен GIF';

  @override
  String get notification_sentDrawing => 'Отправлен рисунок';

  @override
  String get background_title => 'MeshTrax работает';

  @override
  String get background_text => 'Поддерживает связь с радио';

  @override
  String get background_channelName => 'MeshTrax в фоне';

  @override
  String get background_channelDescription =>
      'Поддерживает работу MeshTrax в фоне.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Удалить обнаруженные контакты с этого устройства.';

  @override
  String get discoveredContacts_includeRepeaters => 'Включая репитеры';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Старше $days дня',
      many: 'Старше $days дней',
      few: 'Старше $days дней',
      one: 'Старше $days дня',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Удалены обнаруженные контакты старше $days дня.',
      many: 'Удалены обнаруженные контакты старше $days дней.',
      few: 'Удалены обнаруженные контакты старше $days дней.',
      one: 'Удалены обнаруженные контакты старше $days дня.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Все обнаруженные контакты';

  @override
  String get discoveredContacts_deletedAll =>
      'Все обнаруженные контакты удалены.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: 'Не удалось $failed из $total: $first',
      many: 'Не удалось $failed из $total: $first',
      few: 'Не удалось $failed из $total: $first',
      one: 'Не удалось $failed из $total: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Повтор ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'через $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Неизвестный [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'напр., ab12';

  @override
  String get common_unknown => 'Неизвестно';

  @override
  String get backup_abortedNotConnected =>
      'Резервное копирование прервано: радио не подключено';

  @override
  String backup_abortedTimeout(String step) {
    return 'Резервное копирование прервано: $step не завершилась вовремя';
  }

  @override
  String get backup_stepChannelSync => 'синхронизация каналов';

  @override
  String get backup_stepContactSync => 'синхронизация контактов';

  @override
  String get backup_stepFullContactSync => 'полная синхронизация контактов';

  @override
  String get restore_identityNotAccepted => 'Ключ идентичности радио не принят';

  @override
  String restore_notAccepted(String what) {
    return 'Не принято: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'Команда «$command» не принята';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Нет ответа на команду «$command»';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Канал «$name» не принят';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Слот канала $slot не принят';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Слот канала $slot не очищен';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Контакт «$name» не принят';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Радио не подтвердило восстановленную идентичность вовремя';

  @override
  String get restore_contactsStillSyncing =>
      'Список контактов ещё синхронизировался, когда восстановление закончилось';

  @override
  String channelHealth_noName(int slot) {
    return 'В слоте $slot есть ключ, но нет имени.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Дубликат канала: слоты $slots используют один и тот же ключ ($name). Удалите лишний слот.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Каналы $names имеют одинаковый эфирный хеш — доставка работает, но декодирование медленнее, а для прослушивающих трафик выглядит одинаково.';
  }

  @override
  String get restore_whyNotInBackup => 'нет в резервной копии';

  @override
  String get restore_whyUnsupported =>
      'не поддерживается прошивкой этого радио';

  @override
  String get restore_whyOnOffOnly =>
      'это радио может только включить или выключить его, а резервная копия разрешает одни типы и не разрешает другие';

  @override
  String get restore_whyNoWifi => 'у этого радио нет Wi‑Fi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Ретрансляция клиентом выключена: на сохранённой частоте ретранслировать нельзя';

  @override
  String get restore_wifiPasswordNote =>
      'Пароль Wi‑Fi (резервные копии его не хранят: введите его в настройках Wi‑Fi, затем перезапустите радио)';

  @override
  String get restore_labelRadioSettings => 'Настройки радио';

  @override
  String get restore_labelTxPower => 'Мощность передачи';

  @override
  String get restore_labelPathHashSize => 'Размер хеша пути';

  @override
  String get restore_labelTelemetryAdvert => 'Настройки телеметрии и анонсов';

  @override
  String get restore_labelAutoAddSettings =>
      'Настройки автодобавления контактов';

  @override
  String get restore_labelFloodScope => 'Регион рассылки по умолчанию';

  @override
  String get restore_labelTuning => 'Настройки тонкой настройки';

  @override
  String restore_labelSetting(String key) {
    return 'Параметр $key';
  }

  @override
  String get restore_labelClientRepeat => 'Ретрансляция клиентом';

  @override
  String get restore_labelTelemetrySharing => 'Передача телеметрии';

  @override
  String get restore_labelAutoAdd => 'Автодобавление контактов';

  @override
  String get restore_labelAutoAddHops => 'Лимит хопов для автодобавления';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Настройки радио $names';
  }

  @override
  String get restore_labelCliSettings => 'Настройки командной строки';

  @override
  String get restore_labelWifi => 'Wi‑Fi';

  @override
  String get backup_notSavedTelemetry => 'передача телеметрии';

  @override
  String get backup_notSavedAdvertLocation => 'местоположение в анонсах';

  @override
  String get backup_notSavedMultiAcks => 'многократные подтверждения';

  @override
  String get backup_notSavedAutoAdd => 'автодобавление контактов';

  @override
  String get backup_notSavedAutoAddHops => 'лимит хопов для автодобавления';

  @override
  String get backup_notSavedClientRepeat => 'ретрансляция клиентом';

  @override
  String get backup_notSavedPathHash => 'размер хеша пути';

  @override
  String get backup_notSavedFloodScope => 'регион рассылки по умолчанию';

  @override
  String get backup_notSavedTuning => 'тонкая настройка';

  @override
  String get backup_notSavedCli => 'настройки командной строки';

  @override
  String get settings_infoFirmwareVersion => 'Версия прошивки';

  @override
  String get settings_infoProtocolVersion => 'Версия протокола';

  @override
  String get settings_infoTransportType => 'Тип подключения';

  @override
  String get settings_infoCurrentTxPower => 'Текущая мощность передачи';

  @override
  String get settings_infoMaxTxPower => 'Максимальная мощность передачи';

  @override
  String get settings_infoFrequency => 'Частота';

  @override
  String get settings_infoSpreadingFactor => 'Коэффициент расширения (SF)';

  @override
  String get settings_infoCodingRate => 'Скорость кодирования (CR)';

  @override
  String get settings_pathHashSize => 'Размер хеша пути';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Задать размер хеша пути (1–2 байта)';

  @override
  String get settings_forgetRoutes => 'Забыть все маршруты';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Заново изучает каждый маршрут при текущем размере хеша пути. Следующее сообщение каждому контакту один раз уйдёт рассылкой по сети.';

  @override
  String get settings_purgeContacts => 'Очистить контакты';

  @override
  String get settings_purgeContactsSubtitle =>
      'Удалить с устройства контакты не из избранного';

  @override
  String get settings_backUp => 'Резервная копия этого радио';

  @override
  String get settings_backUpSubtitle =>
      'Сохранить в файл идентичность, настройки, каналы и контакты радио, а также настройки приложения';

  @override
  String get settings_restore => 'Восстановить это радио';

  @override
  String get settings_restoreSubtitle =>
      'Настроить радио из файла резервной копии';

  @override
  String get settings_noLearnedRoutes => 'В радио нет изученных маршрутов.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'Радио хранит $routes изученного маршрута',
      many: 'Радио хранит $routes изученных маршрутов',
      few: 'Радио хранит $routes изученных маршрута',
      one: 'Радио хранит $routes изученный маршрут',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes байта',
      many: '$bytes байтами',
      few: '$bytes байтами',
      one: '$bytes байтом',
    );
    return '$_temp0, каждый с тем размером хеша, с которым он изучен. Если их забыть, следующее сообщение каждому контакту один раз уйдёт рассылкой по сети и изучит маршрут заново с $_temp1.';
  }

  @override
  String get settings_forget => 'Забыть';

  @override
  String get settings_forgettingRoutes => 'Маршруты забываются…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Забыто $count маршрута.',
      many: 'Забыто $count маршрутов.',
      few: 'Забыто $count маршрута.',
      one: 'Забыт $count маршрут.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Выберите число байтов на хоп. Больший хеш уменьшает число совпадений, но и максимальное число хопов (1 байт ≈ 64 хопа, 2 байта ≈ 32 хопа).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count байта',
      many: '$count байтов',
      few: '$count байта',
      one: '$count байт',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated => 'Размер хеша пути обновлён.';

  @override
  String get settings_purgeContactsConfirm =>
      'Контакты будут удалены из памяти устройства. Без резервной копии это не отменить.';

  @override
  String get settings_purgeIncludeFavorites => 'Включая избранные';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Если отмечено, будут удалены и контакты со звёздочкой.';

  @override
  String get settings_purge => 'Очистить';

  @override
  String get settings_backUpConfirmTitle =>
      'Создать резервную копию этого радио?';

  @override
  String get settings_backUpConfirm =>
      'В резервную копию сохраняются идентичность, имя, настройки радио, каналы и контакты, а также настройки этого приложения.\n\nФайл содержит закрытый ключ радио, ключи каналов и сохранённые пароли репитеров. Любой, у кого есть файл, может читать ваши сообщения и отправлять от имени этого радио, поэтому храните его в надёжном месте.\n\nСохраняются только настройки, о которых сообщает прошивка этого радио. Настройки, которые есть только на экране самого радио (например, зуммер), не включаются.';

  @override
  String get settings_backUpAction => 'Создать копию';

  @override
  String get settings_backupReadingSettings => 'Чтение настроек радио...';

  @override
  String get settings_backingUp => 'Резервное копирование';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Чтение контакта $done из $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Не удалось создать резервную копию: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Резервная копия сохранена: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'неизвестная версия';

  @override
  String get settings_backupSavedNoKey =>
      'Резервная копия сохранена без ключа идентичности';

  @override
  String get settings_backupSaved => 'Резервная копия сохранена';

  @override
  String get settings_backupNoKeyExplained =>
      'Прошивка этого радио не позволяет экспортировать ключ идентичности. После восстановления этой копии у радио будет новая идентичность, и вашим контактам нужно будет сначала его услышать, прежде чем они смогут ему писать.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Прошивка этого радио ($firmware) не сообщает эти настройки, поэтому они не сохранены: $settings. При восстановлении этой копии они останутся такими, как сейчас на радио.';
  }

  @override
  String get settings_backupParseFailed =>
      'Не удалось прочитать данные резервной копии. Убедитесь, что это правильный файл резервной копии MeshTrax.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстанавливается $count контакта...',
      many: 'Восстанавливаются $count контактов...',
      few: 'Восстанавливаются $count контакта...',
      one: 'Восстанавливается $count контакт...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Контакты восстановлены.';

  @override
  String get settings_restoreConfirmTitle => 'Восстановить это радио?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts контакта',
      many: '$contacts контактов',
      few: '$contacts контакта',
      one: '$contacts контакт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels канала',
      many: '$channels каналов',
      few: '$channels канала',
      one: '$channels канал',
    );
    return 'Резервная копия «$name»: $_temp0 и $_temp1.';
  }

  @override
  String settings_restoreBackupOfMade(
    String name,
    String made,
    int contacts,
    int channels,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts контакта',
      many: '$contacts контактов',
      few: '$contacts контакта',
      one: '$contacts контакт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels канала',
      many: '$channels каналов',
      few: '$channels канала',
      one: '$channels канал',
    );
    return 'Резервная копия «$name» от $made: $_temp0 и $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Это заменит всё на подключённом радио — идентичность, имя, настройки радио, каналы и контакты. Отменить это нельзя.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Это заменит всё на подключённом радио — идентичность, имя, настройки радио, каналы и контакты. Можно также заменить настройки этого приложения настройками из резервной копии. Отменить это нельзя.';

  @override
  String get settings_restoreNoIdentity =>
      'В этой резервной копии нет ключа идентичности, поэтому радио сохранит текущую идентичность.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Резервная копия сделана на радио с более новой прошивкой ($backup), чем это ($radio). Настройки, которых у этого радио нет, останутся без изменений.';
  }

  @override
  String get settings_restoreRadioOnly => 'Только радио';

  @override
  String get settings_restoreRadioAndApp => 'Радио + настройки приложения';

  @override
  String get settings_restoreAction => 'Восстановить';

  @override
  String get settings_restoreStarting => 'Запуск...';

  @override
  String get settings_restoring => 'Восстановление';

  @override
  String get settings_restoreStepIdentity => 'Восстановление идентичности...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Запись настроек ($done из $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Запись каналов ($done из $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Удаление контактов, которых нет в резервной копии ($done из $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Запись контактов ($done из $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Повторное чтение радио...';

  @override
  String settings_restoreFailed(String error) {
    return 'Не удалось восстановить: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts контакта',
      many: '$contacts контактов',
      few: '$contacts контакта',
      one: '$contacts контакт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels канала',
      many: '$channels каналов',
      few: '$channels канала',
      one: '$channels канал',
    );
    return 'Восстановлено: $_temp0 и $_temp1.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'Теперь радио использует идентичность из резервной копии. Если исходное радио всё ещё настроено, держите включённым только одно из них.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Прошивка этого радио не позволяет импортировать ключ идентичности, поэтому оно сохраняет свою.';

  @override
  String get settings_restoreIdentityMissing =>
      'В резервной копии нет ключа идентичности, поэтому радио сохраняет свою.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'С радио удалены $count контакта, которых не было в резервной копии.',
      many:
          'С радио удалены $count контактов, которых не было в резервной копии.',
      few:
          'С радио удалены $count контакта, которых не было в резервной копии.',
      one: 'С радио удалён $count контакт, которого не было в резервной копии.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count канала не поместились в это радио и пропущены.',
      many: '$count каналов не поместились в это радио и пропущены.',
      few: '$count канала не поместились в это радио и пропущены.',
      one: '$count канал не поместился в это радио и пропущен.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Проблемы:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Оставлено без изменений:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Перезапустите приложение, чтобы применить все восстановленные настройки.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Восстановление завершено с проблемами';

  @override
  String get settings_restoreComplete => 'Восстановление завершено';

  @override
  String get settings_restoreRestartRadio => 'Перезапустить радио';

  @override
  String get settings_restoreDone => 'Готово';

  @override
  String get nearby_listening => 'Слушаю...';

  @override
  String get nearby_repeater => 'Репитер';

  @override
  String get nearby_up => '↑ Вверх';

  @override
  String get nearby_down => '↓ Вниз';

  @override
  String get nearby_waiting => 'Ожидание ответов...';

  @override
  String get nearby_noneHeard => 'Репитеры пока не слышны.';

  @override
  String get nearby_asking => 'Опрос репитеров, которые вас слышат...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пока ответили $count репитера...',
      many: 'Пока ответили $count репитеров...',
      few: 'Пока ответили $count репитера...',
      one: 'Пока ответил $count репитер...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Нажмите Discover, чтобы спросить, какие репитеры слышат вас сейчас.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Ни один репитер не ответил ($ago назад). Репитеры отвечают не чаще 4 раз за 2 минуты, так что попробуйте ещё раз чуть позже.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ответили $count репитера ($ago назад)',
      many: 'Ответили $count репитеров ($ago назад)',
      few: 'Ответили $count репитера ($ago назад)',
      one: 'Ответил $count репитер ($ago назад)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'ответил $ago назад';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'слышен $ago назад';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return 'У $count код $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'ближайший $distance';
  }

  @override
  String get nearby_noPosition => 'нет позиции';

  @override
  String get nearby_notInContacts => 'Нет в контактах';

  @override
  String nearby_ambiguous(int count) {
    return 'Этот код у $count контактов — не понять, у какого';
  }

  @override
  String get nearby_codeOnly =>
      'Известен только код — нажмите Discover, чтобы войти';

  @override
  String contacts_autoAdded(String name) {
    return '$name автоматически добавлен в контакты.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'Не удалось сохранить $name в контактах.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Камера не поддерживается.\nИспользуйте кнопку галереи.';

  @override
  String get qr_cameraPermissionDenied =>
      'Нет разрешения на камеру.\nРазрешите доступ к камере в настройках.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Камера не поддерживается на этом устройстве.';

  @override
  String qr_cameraFailed(String details) {
    return 'Не удалось запустить камеру.\n$details';
  }

  @override
  String get map_failedToLoad => 'Не удалось загрузить карту.';

  @override
  String get offlineMaps_startFailed => 'Не удалось начать загрузку';

  @override
  String get offlineMaps_restartFailed => 'Не удалось возобновить загрузку';

  @override
  String get offlineMaps_installFailed => 'Не удалось установить карту';

  @override
  String get offlineMaps_copyDriveRemoved => 'Накопитель извлечён';

  @override
  String get terms_title => 'Правила сообщества';

  @override
  String get terms_body =>
      'MeshTrax позволяет обмениваться сообщениями через децентрализованную сеть LoRa mesh. Продолжая, вы принимаете наши Условия использования:\n\n• Никакого неприемлемого, оскорбительного, травящего или незаконного контента.\n• К такому контенту и поведению — нулевая терпимость.\n• Из любого сообщения можно пожаловаться на контент и заблокировать пользователя.\n\nКонтент передаётся напрямую между устройствами; разработчик его не хранит и не контролирует, но реагирует на жалобы. Полные условия — в разделе Настройки → Конфиденциальность.';

  @override
  String get terms_decline => 'Отклонить';

  @override
  String get terms_agree => 'Принимаю';

  @override
  String get report_noEmailApp =>
      'Нет почтового приложения, чтобы отправить жалобу.';

  @override
  String get offlineMaps_fileMissing => 'Загруженный файл не найден';

  @override
  String get offlineMaps_checkFailed => 'Файл не прошёл проверку';

  @override
  String get offlineMaps_notOnDrive => 'Файла нет на накопителе';

  @override
  String get offlineMaps_copyFailed => 'Не удалось скопировать с накопителя';

  @override
  String get offlineMaps_couldNotCheck =>
      'Не удалось проверить загруженный файл';

  @override
  String get offlineMaps_noConnection => 'Нет соединения с сервером';

  @override
  String get offlineMaps_storageOrNetworkError => 'Ошибка хранилища или сети';

  @override
  String get offlineMaps_badAddress => 'Неверный адрес загрузки';

  @override
  String get offlineMaps_resumeFailed =>
      'Не удалось продолжить загрузку с места остановки';

  @override
  String get offlineMaps_unknownError => 'Неизвестная ошибка';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Не удалось установить загруженный файл';

  @override
  String get healthRule_radioNameTitle => 'У радио всё ещё стандартное имя';

  @override
  String get healthRule_radioNameWhy =>
      'Ваше радио всё ещё использует стандартное имя — набор букв и цифр, поэтому никто не знает, кто вы.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Радио не на региональном пресете';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Настройки радио не совпадают ни с одним региональным пресетом в приложении. Если ваша местная сеть использует пресет, вы можете её не слышать, а она — вас.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Радио всё ещё на заводской частоте';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'За пределами ЕС, Великобритании и Швейцарии выберите пресет своего региона, чтобы слышать местную сеть и чтобы она слышала вас. Если это уже совпадает с вашей местной сетью, нажмите «Больше не показывать».';

  @override
  String get healthRule_radioPositionTitle => 'У радио нет позиции';

  @override
  String get healthRule_radioGpsTitle => 'GPS выключен';

  @override
  String get healthRule_radioGpsFix => 'Включить GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Автодобавление пользователей выключено';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Люди, которых вы слышите, не сохраняются в радио, а оно может читать личные сообщения только от сохранённых контактов. Новый человек не сможет связаться с вами, пока вы его не добавите.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Включить автодобавление пользователей.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Автодобавление репитеров включено';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Каждый услышанный репитер занимает место в ограниченном списке контактов радио, и для людей места остаётся меньше. Приложение всё равно показывает те, что слышит, так что вы сможете добавить нужный, когда понадобится.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Выключить автодобавление репитеров.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Автодобавление серверов комнат включено';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Каждый услышанный сервер комнат занимает место в ограниченном списке контактов радио, и для людей места остаётся меньше. Приложение всё равно показывает те, что слышит, так что вы сможете добавить те, которыми пользуетесь.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Выключить автодобавление серверов комнат.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Автодобавление датчиков включено';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Каждый услышанный датчик занимает место в ограниченном списке контактов радио, и для людей места остаётся меньше. Приложение всё равно показывает те, что слышит, так что вы сможете добавить те, которыми пользуетесь.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Выключить автодобавление датчиков.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Перезапись самого старого контакта выключена';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Когда список контактов заполнен, новые контакты не сохраняются. Эта настройка освобождает место, заменяя самый старый контакт не из избранного. Заменённый контакт пропадает из ваших чатов, когда его сообщения прочитаны, а сами сообщения сохраняются. Ответ добавляет его обратно.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Включить перезапись самого старого контакта.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Это радио ретранслирует чужой трафик';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Повтор клиентом включён. Подключённое к телефону радио, которое ретранслирует, добавляет шум в сеть и быстрее разряжает аккумулятор.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Радио использует 1-байтовые коды репитеров';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder не может учиться на 1-байтовых кодах, потому что слишком много репитеров делят один и тот же код, поэтому он не будет работать как надо. Перейдите на 2-байтовые коды. Репитеры с прошивкой старше 1.14 их не пересылают.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Перевести это радио на 2-байтовые коды репитеров.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Прошивка радио старше $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Новая прошивка исправляет ошибки и добавляет функции, которые может использовать это приложение. Для обновления нужен компьютер с Chrome или Edge.';

  @override
  String get healthRule_firmwareFlasher => 'Открыть прошивальщик';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Это радио не может пересылать, поэтому режим TRAX не заработает';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Режиму TRAX нужно, чтобы радио пересылало сообщения для группы, а для этого нужна прошивка 1.13 или новее. В походе не будет интернета для обновления, так что обновите её до поездки.';

  @override
  String get healthRule_radioClockTitle => 'Часы радио сильно сбиты';

  @override
  String get healthRule_radioClockWhy =>
      'Радио ставит своё время на свои анонсы и на то, когда оно последний раз слышало каждый контакт. Когда часы сильно сбиты, другие радио могут показывать для вас неверное время и игнорировать ваши анонсы.';

  @override
  String get healthRule_radioClockFix =>
      'Установить часы радио по этому устройству.';

  @override
  String get healthRule_radioClockAhead =>
      'Часы радио спешат относительно этого устройства. Прошивка не переводит часы назад, поэтому приложение не может это исправить.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Таблица контактов почти заполнена';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Когда список контактов радио заполнен, оно не может добавить никого нового, если только не перезапишет самый старый контакт не из избранного.';

  @override
  String get healthRule_radioStorageFullTitle => 'Память радио почти заполнена';

  @override
  String get healthRule_radioStorageFullWhy =>
      'Радио хранит контакты и настройки в небольшой флеш-памяти. Когда она заполняется, сохранение может не удаться.';

  @override
  String get healthRule_radioBatteryLowTitle => 'Аккумулятор радио разряжен';

  @override
  String get healthRule_radioChannelsTitle => 'Слоты каналов требуют внимания';

  @override
  String get healthRule_radioChannelsWhy =>
      'Два слота используют один ключ, у слота с ключом нет имени или два канала выглядят в эфире одинаково. Подробности ниже.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Похоже, это радио использует другое приложение';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Сообщения и настройки могут перепутаться. Закройте другое приложение. Это предупреждение останется до переподключения.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Ближайшие репитеры повторяют только сообщения с регионом';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Репитеры, которые недавно ответили на ваш Discover, не пересылают сообщения без региона, например из Public. Поместите свои каналы в регион, который они передают: Настройки → Регионы покажут их.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'Регион канала не передаётся поблизости';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Ни один репитер, недавно ответивший на ваш Discover, не передаёт эти регионы, поэтому сообщения этих каналов не уходят дальше радио в зоне связи.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Загрузки разрешены через мобильный интернет';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Загружать только по Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Тема карты';

  @override
  String get healthRule_appMapThemeFix => 'Использовать светлую тему карты.';

  @override
  String get healthRule_appNotificationsOffTitle => 'Уведомления выключены';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Вы не узнаете о новых сообщениях, пока приложение не открыто.';

  @override
  String get healthRule_appNotificationsOffFix => 'Включить уведомления.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Это устройство блокирует уведомления';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Уведомления в MeshTrax включены, но это устройство разрешает не все, поэтому некоторые или все не появятся.';

  @override
  String get healthRule_appSosDndTitle =>
      'Сигналы SOS не проходят через режим «Не беспокоить»';

  @override
  String get healthRule_appSosDndWhy =>
      'Если кто-то из вашей группы ночью отправит SOS, когда этот телефон в режиме «Не беспокоить», телефон оставит его беззвучным или вообще не покажет, и он вас не разбудит. Разрешите сигналам SOS обходить режим «Не беспокоить».';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Громкость будильника выключена или низкая';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Сигнал SOS звучит с громкостью будильника этого телефона — той, что использует его будильник, а не с громкостью звонка или медиа. Если она выключена или низкая, ночной SOS может вас не разбудить.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Уведомления о личных сообщениях выключены';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Вы не узнаете, что вам прислали личное сообщение, пока приложение не открыто.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Включить уведомления о личных сообщениях.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Уведомления о сообщениях в каналах выключены';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Вы не узнаете о новых сообщениях в своих каналах, пока приложение не открыто. Если канал слишком активный, лучше отключите звук только у него.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Включить уведомления о сообщениях в каналах.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Уведомления об упоминаниях выключены';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Вы не узнаете, когда вас упоминают или вам отвечают. Когда они включены, вы узнаёте об этом даже в каналах без звука.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Включить уведомления об упоминаниях.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Уведомления об анонсах включены';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Вы получаете уведомление каждый раз, когда слышно новое радио или репитер, а в загруженной сети их быстро становится много.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Выключить уведомления об анонсах.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Канал Public присылает вам уведомления';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'В Public может писать любой в сети, поэтому он может часто вас уведомлять. Отключите у него звук и оставьте уведомления об упоминаниях: вы всё равно узнаете, когда кто-то говорит с вами или о вас.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Отключить звук канала Public.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Трассировка сообщений выключена';

  @override
  String get healthRule_appMessageTracingFix =>
      'Включить трассировку сообщений.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'У личных сообщений слишком мало попыток';

  @override
  String get healthRule_appDmRetriesWhy =>
      'При менее чем 4 попытках личное сообщение получает одну попытку по маршруту, прежде чем приложение отправит его рассылкой по всей сети. При 4 или 5 оно может сначала получить вторую попытку по маршруту, если у приложения есть что попробовать, и больше сообщений доходит без рассылки. Если нет, лишняя попытка уходит рассылкой.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Установить 4 попытки для личных сообщений.';

  @override
  String get healthRule_appChannelRetriesTitle => 'Повторы сообщений в каналах';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Установить 1 повтор для сообщений в каналах.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Больше попыток для неуслышанных сообщений в каналах';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Когда ваше радио не слышит, чтобы какой-нибудь репитер передал сообщение в канале дальше, MeshTrax отправляет его снова не больше одного раза. При включённом «Проверять отправку у наблюдателей» приложение сначала спрашивает сервер наблюдателей и никогда не отправляет повторно сообщение, которое слышал наблюдатель, поэтому лишние попытки достаются только сообщениям, которые действительно не ушли. «Исправить» устанавливает 2 повтора для каналов.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Установить 2 повтора для сообщений в каналах.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Новые чаты не добавляются в избранное';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Когда список контактов заполнен, радио может перезаписать контакт не из избранного. Если добавлять людей в избранное, когда вы начинаете чат, они останутся в радио.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Автоматически добавлять новые чаты в избранное.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Чаты открываются на последнем сообщении';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Чат с непрочитанными сообщениями открывается на самом новом, и вы можете пропустить те, что были раньше. Переход к самому старому непрочитанному начинает с первого, которое вы не прочитали.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Включить переход к самому старому непрочитанному.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'У всех отправителей в каналах один цвет имени';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Если у каждого отправителя свой цвет, в активном канале проще увидеть, кто что сказал.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Включить цветные имена отправителей.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'Форматирование текста выключено';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Сообщения показывают исходные символы, например **жирный**, вместо форматирования, которое они обозначают.';

  @override
  String get healthRule_appTextFormattingFix =>
      'Включить форматирование текста.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Автоподключение к последнему радио выключено';

  @override
  String get healthRule_appAutoConnectFix =>
      'Включить автоподключение к последнему радио.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Контакты загружаются целиком при каждом подключении';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'При каждом подключении приложение загружает весь список контактов, что при нескольких сотнях контактов может занять 25 секунд. Частичная синхронизация запрашивает только изменения, поэтому переподключение намного быстрее.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Включить частичную синхронизацию контактов.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder выключен';

  @override
  String get healthRule_appPathfinderWhy =>
      'Ваше радио запоминает один маршрут к каждому контакту и рассылает сообщение по всей сети, когда этот маршрут не срабатывает. Pathfinder узнаёт маршруты из всего, что слышит радио, сначала пробует лучшие и прибегает к рассылке только в крайнем случае. Ему нужно несколько часов прослушивания, прежде чем он начнёт помогать, а пока он не узнал маршрут, сообщения этому контакту уходят рассылкой.';

  @override
  String get healthRule_appPathfinderFix => 'Включить Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle => 'Журнал отладки приложения включён';

  @override
  String get healthRule_appDebugLogWhy =>
      'Журнал отладки хранит до 20 000 строк — в памяти и в файле. Выключите его, если только вы не ищете причину проблемы.';

  @override
  String get healthRule_appDebugLogFix => 'Выключить журнал отладки.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Телефон может усыплять MeshTrax';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Этот телефон может останавливать фоновые приложения ради экономии заряда, и это обрывает связь с радио. При выключенном экране сообщения могут перестать приходить.';
}
