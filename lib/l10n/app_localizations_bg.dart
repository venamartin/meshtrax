// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bulgarian (`bg`).
class AppLocalizationsBg extends AppLocalizations {
  AppLocalizationsBg([String locale = 'bg']) : super(locale);

  @override
  String get tray_photo => 'Снимка';

  @override
  String get photo_settingsTitle => 'Снимки';

  @override
  String photo_enableHint(String size) {
    return 'Изпращане и преглед на снимки по радиото. Нужен е моделът за снимки ($size) на този телефон.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Снимка до $channel';
  }

  @override
  String get photo_squareIntro =>
      'Изберете снимка, после — квадрата за изпращане.';

  @override
  String get photo_takePhoto => 'Направи снимка';

  @override
  String get photo_choosePhoto => 'Избери снимка';

  @override
  String get photo_chooseAnother => 'Избери друга снимка';

  @override
  String get photo_cropHint =>
      'Местете и мащабирайте, докато важното не запълни квадрата.';

  @override
  String get photo_preview => 'Преглед';

  @override
  String get photo_changeCrop => 'Промени изрязването';

  @override
  String get photo_checkingAndCoding => 'Проверка и кодиране на снимката…';

  @override
  String get photo_modelMissing =>
      'Моделът за снимки не е на това устройство. За да го изтеглите, включете „Снимки“ в „Настройки на приложението“ → „Съобщения“.';

  @override
  String get photo_previewNoMemory =>
      'Тук няма достатъчно памет, за да се покаже какво ще видят другите. Все пак можете да я изпратите.';

  @override
  String get photo_rebuildingPreview =>
      'Реконструиране на това, което ще видят… около 20 секунди';

  @override
  String photo_prepareFailed(String error) {
    return 'Снимката не можа да се подготви: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Тази снимка не може да бъде изпратена: проверката за безопасност я маркира.';

  @override
  String get photo_tagTitle => 'Етикет (по избор)';

  @override
  String get photo_blurFaces => 'Замъгли лицата';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count лица са замъглени',
      one: '1 лице е замъглено',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count лица са покрити в сиво: със замъгляване снимката не премина проверката за безопасност',
      one: '1 лице е покрито в сиво: със замъгляване снимката не премина проверката за безопасност',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Включи местоположението';

  @override
  String get photo_noPosition => 'Радиото ви няма местоположение';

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
    return '$position, с точност около $distance';
  }

  @override
  String get photo_zeroHop => 'Без скок';

  @override
  String get photo_subjectOnly => 'Само обекта';

  @override
  String get photo_autoCrop => 'Автоизрязване';

  @override
  String get photo_tapWhatMatters =>
      'Докоснете важното. Докоснете още неща, за да ги добавите.';

  @override
  String get photo_outlining => 'Очертаване…';

  @override
  String get photo_clearTaps => 'Изчисти';

  @override
  String get photo_nothingThere =>
      'Там няма какво да се очертае. Докоснете средата му.';

  @override
  String get photo_zeroHopNearbyOnly => 'Този канал е „Само наблизо“';

  @override
  String get photo_repairPacket => 'Възстановяващ пакет';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      one: '1 пакет',
    );
    return '$_temp0 · изпращането отнема около $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds с';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'На честотите на MeshCore едно радио изпраща по една снимка през повторители на всеки $gap минути. Можете да изпратите следваща през повторители след $minutes мин или една без скок още сега.';
  }

  @override
  String get photo_send => 'Изпрати';

  @override
  String get photo_sending => 'Изпращане…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Пакет $sent от $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Пакет $sent от $total (възстановяващ)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Пакет $sent от $total отново';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Пакет $sent от $total: питаме наблюдателите';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Пакет $sent от $total: чакаме повторител, който чува това радио';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Следваща снимка през повторители след $minutes мин';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'На честотите на MeshCore снимките делят ефира с всички: след снимка от $packets пакета през повторители следващата чака $gap минути. Снимка без скок стига само до радиата близо до вас и може да тръгне сега.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Снимките през повторители чакат след последната ви';

  @override
  String photo_getPhotosHint(String size) {
    return 'За да я видите, на този телефон трябва моделът за снимки: $size.';
  }

  @override
  String get photo_photosOffHint => 'Снимките са изключени на този телефон.';

  @override
  String get photo_getPhotos => 'Включи снимките';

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
  String get photo_getPhotosTitle => 'Да се включат ли снимките?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax изтегля модела за снимки ($size), за да показва получените снимки. Не затваряйте MeshTrax, докато не приключи; изтеглянето се вижда и в „Настройки на приложението“ → „Съобщения“ → „Снимки“.';
  }

  @override
  String get photo_getPhotosWifi => 'Изтеглянето чака Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got от $total пакета';
  }

  @override
  String photo_receivingLost(int lost) {
    return 'загубени: $lost';
  }

  @override
  String get photo_askForRest => 'Поискай останалото';

  @override
  String photo_askIn(String time) {
    return 'Поискай след $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поискани са $count пакета',
      one: 'Поискан е 1 пакет',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Запитване…';

  @override
  String get photo_othersAsked => 'Някой вече поиска; чакаме';

  @override
  String get photo_askFailed => 'Останалото не можа да се поиска';

  @override
  String get photo_waitingToSend => 'Чака изпращане';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Изпратено · повторителите предадоха нататък $heard от $total пакета';
  }

  @override
  String get photo_stopSending => 'Спри изпращането';

  @override
  String get photo_sendStopped => 'Спряно';

  @override
  String photo_notSent(String error) {
    return 'Не е изпратено: $error';
  }

  @override
  String get photo_errorNotConnected => 'няма връзка с радио';

  @override
  String get photo_errorNoAnswer => 'радиото не отговори';

  @override
  String get photo_errorUnheard => 'никой повторител не чу това радио';

  @override
  String photo_errorRefused(int code) {
    return 'радиото отказа пакет (грешка $code)';
  }

  @override
  String get photo_confirmTitle => 'Изпрати снимка';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Снимки в $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Повечето хора тук няма да я видят: само MeshTrax показва снимки.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    String _temp0 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages текстови съобщения',
      one: '$messages текстово съобщение',
    );
    return 'Тази снимка заема $airtime в ефир, колкото $_temp0.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Всеки повторител, който я предава нататък, я изпраща отново цялата — на честота, обща за всички около вас.';

  @override
  String get photo_openChannelBetter =>
      'По-добре: без скок, когато хората са наблизо, или частен канал с хората, които искат снимки. Изрязвайте плътно: по-простата картина означава по-малко пакети.';

  @override
  String get photo_dontShowAgain => 'Да не се показва повече';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      one: '$packets пакет',
    );
    String _temp1 = intl.Intl.pluralLogic(
      messages,
      locale: localeName,
      other: '$messages текстови съобщения',
      one: '$messages текстово съобщение',
    );
    return '$_temp0, $airtime в ефир: колкото $_temp1.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Всеки в $channel, който използва MeshTrax, може да я види. Другите приложения не показват снимки.';
  }

  @override
  String get photo_confirmFlood =>
      'Всеки повторител, който я чуе, я изпраща отново.';

  @override
  String get photo_confirmZeroHop =>
      'Без скок: получават я само радиата в пряк обхват.';

  @override
  String get photo_label => 'Реконструирано от ИИ';

  @override
  String get photo_tapToView => 'Докоснете за преглед';

  @override
  String get photo_enhance => 'Подобри 4×';

  @override
  String get photo_enhancing => 'Подобряване…';

  @override
  String get photo_save => 'Запази';

  @override
  String get photo_saved => 'Запазено в снимките ви';

  @override
  String get photo_saveFailed => 'Снимката не можа да се запази.';

  @override
  String get photo_details => 'За тази снимка';

  @override
  String photo_caption(int bytes) {
    return 'ИИ модел я е реконструирал от $bytes байта. Фините детайли са генерирани, не изпратени: табелите и текстът не се предават. Не е запис на това, което е имало там.';
  }

  @override
  String get photo_enlargedNote =>
      'Подобрено 4× на този телефон: фините детайли може да са измислени.';

  @override
  String get photo_enlargeNoMemory =>
      'В момента няма достатъчно свободна памет за увеличаване. Затворете други приложения и опитайте отново.';

  @override
  String get photo_enlargeFlagged =>
      'Увеличеното изображение не премина проверката за безопасност, затова не се показва.';

  @override
  String get photo_enlargeFailed => 'Снимката не можа да се увеличи.';

  @override
  String get photo_enlargeAutomatically =>
      'Автоматично увеличаване на снимките';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Изключено: докоснете снимка на цял екран, за да я увеличите 4×. Включено: увеличава се при отваряне.';

  @override
  String get photo_liftWaits => 'Спешно: без чакане между снимките';

  @override
  String get photo_liftWaitsHint =>
      'В продължение на един час снимките ви минават през повторители без чакане след последната. След това чакането се връща.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Включено: още $minutes мин, после чакането се връща';
  }

  @override
  String get photo_liftWaitsTitle =>
      'Да се премахне ли чакането между снимките?';

  @override
  String get photo_liftWaitsBody =>
      'На честотите на MeshCore снимките делят ефира с всички, а чакането между тях го оставя свободен за съобщения. Премахвайте го само при спешен случай: през следващия час снимките ви минават през повторители без чакане. След това чакането се връща.';

  @override
  String get photo_liftWaitsOn => 'Включи';

  @override
  String get photo_rebuilding => 'Реконструиране… около 20 с';

  @override
  String get photo_hiddenFlagged =>
      'Изображението е скрито: маркирано като неподходящо';

  @override
  String get photo_hiddenReported =>
      'Снимката е скрита: подадохте сигнал за нея';

  @override
  String get photo_noMemory =>
      'В момента няма достатъчно памет за реконструиране на тази снимка. Затворете други приложения или рестартирайте MeshTrax, след което опитайте отново.';

  @override
  String get photo_rebuildFailed =>
      'Тази снимка не можа да бъде реконструирана.';

  @override
  String get photo_report => 'Подай сигнал';

  @override
  String photo_block(String name) {
    return 'Блокирай $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Блокирано: $name';
  }

  @override
  String get photo_reportTitle => 'Сигнал за тази снимка';

  @override
  String get photo_reportBody =>
      'Снимката веднага и завинаги се скрива на този телефон, а приложението изпраща сигнал до разработчика на MeshTrax — сега или когато има интернет. Нищо друго от телефона ви не се изпраща.';

  @override
  String get photo_reportInclude => 'Приложи снимката';

  @override
  String get photo_reportIncludeHint =>
      'Нейният код, няколкостотин байта, от който тя може да бъде реконструирана. Не самото изображение.';

  @override
  String get photo_reportReason => 'Какво не е наред? (по избор)';

  @override
  String get photo_reportedSent =>
      'Снимката е скрита и сигналът е изпратен. Благодарим ви.';

  @override
  String get photo_reportedQueued =>
      'Снимката е скрита. Сигналът ще бъде изпратен, когато има интернет.';

  @override
  String photo_reportPending(String name) {
    return 'Сигнал за снимка: $name';
  }

  @override
  String get photo_reportPendingHint => 'Чака интернет, за да се изпрати';

  @override
  String get photo_reportStillWaiting =>
      'Все още няма интернет. Сигналът ще бъде изпратен по-късно.';

  @override
  String get photo_autoRebuild =>
      'Автоматично реконструиране на получените снимки';

  @override
  String get photo_autoRebuildHint =>
      'Изключено: докоснете снимка, за да я реконструирате. Включено: всяка снимка се реконструира при пристигане, докато приложението MeshTrax е отворено и телефонът има достатъчно памет.';

  @override
  String get photo_modelTitle => 'Модел за снимки';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done от $total';
  }

  @override
  String get photo_modelChecking => 'Проверка на изтеглянето…';

  @override
  String get photo_modelRetrying => 'Нов опит…';

  @override
  String get photo_modelPaused => 'На пауза';

  @override
  String get photo_modelWaitingWifi => 'Изчакване: изтеглянията чакат Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Изчакване…';

  @override
  String photo_modelInstalled(String size) {
    return 'На това устройство ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Неуспешно изтегляне: $error';
  }

  @override
  String get photo_modelNoReason => 'без посочена причина';

  @override
  String photo_modelNeeded(String size) {
    return 'Нужен за изпращане и реконструиране на снимки: $size';
  }

  @override
  String get photo_keepOpen =>
      'Не затваряйте MeshTrax, докато изтеглянето не завърши. Напредъкът се вижда и в Офлайн карти.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Лицензи';
  }

  @override
  String get photo_cancelDownload => 'Отмени изтеглянето';

  @override
  String get photo_downloadModel => 'Изтегли модела за снимки';

  @override
  String get photo_tryAgain => 'Опитай отново';

  @override
  String get photo_deleteModel => 'Изтрий модела за снимки';

  @override
  String get photo_downloadLicences => 'Изтегли текстовете на лицензите';

  @override
  String get photo_deleteModelTitle => 'Да се изтрие ли моделът за снимки?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Снимките няма да могат да се изпращат или реконструират, докато не го изтеглите отново ($size).';
  }

  @override
  String get photo_keep => 'Запази';

  @override
  String photo_downloadName(int index, int count) {
    return 'Модел за снимки ($index от $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Лиценз на модела за снимки ($index от $count)';
  }

  @override
  String get photo_licencesTitle => 'Лицензи на модела за снимки';

  @override
  String get photo_licencesIntro =>
      'Моделът, който реконструира снимките, е изграден върху SD-Turbo на Stability AI, с кодека за изображения AEIC и декодера на AdcSR; проверката за безопасност използва класификатор на изображения, изграден върху SwiftFormer. Това са уведомлението и лицензите, които ги придружават.';

  @override
  String get photo_licencesMissing =>
      'Текстовете на лицензите се изтеглят заедно с модела за снимки.';

  @override
  String photo_message(String id) {
    return '📷 Снимка $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Снимка $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Снимка $id е непълна: $got от $total пакета';
  }

  @override
  String get photo_incompleteTitle => 'Непълна снимка';

  @override
  String photo_unreadable(String id) {
    return '📷 Снимка $id не можа да бъде прочетена';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Снимка $id изисква по-нова версия на MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Възел $id';
  }

  @override
  String get photo_chatPhoto => '📷 Снимка';

  @override
  String get photo_cameraDenied =>
      'MeshTrax не може да използва камерата. Можете да разрешите това в настройките на телефона.';

  @override
  String photo_pickFailed(String error) {
    return 'Няма снимка: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Чатове';

  @override
  String get chats_title => 'Чатове';

  @override
  String get newChat_title => 'Изберете контакт';

  @override
  String newChat_contactCount(int count) {
    return 'Контакти: $count';
  }

  @override
  String get newChat_myContacts => 'Моите контакти';

  @override
  String get newChat_discovered => 'Открити';

  @override
  String get repeaters_title => 'Управление на повторители';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторителя',
      one: '1 повторител',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count повторителя',
      one: '1 повторител',
    );
    return '$shown от $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Изтриване на повторители';

  @override
  String get repeaters_olderThan => 'По-стари от';

  @override
  String get repeaters_anyAge => 'Без ограничение';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours ч ($days дни)';
  }

  @override
  String get repeaters_favoritesKept => 'Любимите се запазват.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Изтрити са $count повторителя',
      one: 'Изтрит е 1 повторител',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Контакти';

  @override
  String get nav_channels => 'Канали';

  @override
  String get nav_map => 'Карта';

  @override
  String get common_cancel => 'Отказ';

  @override
  String get common_syncing_device_info =>
      'Четене на данните за устройството...';

  @override
  String get common_syncing_contacts => 'Четене на контактите...';

  @override
  String get common_syncing_channels => 'Четене на каналите...';

  @override
  String get common_syncing_messages => 'Четене на съобщенията...';

  @override
  String get common_ok => 'Добре';

  @override
  String get common_experimental => 'ЕКСПЕРИМЕНТ';

  @override
  String get common_connect => 'Свържи се';

  @override
  String get common_unknownDevice => 'Неизвестно устройство';

  @override
  String get common_save => 'Запази';

  @override
  String get common_delete => 'Изтрий';

  @override
  String get common_deleteAll => 'Изтрий всичко';

  @override
  String get common_close => 'Затвори';

  @override
  String get common_edit => 'Редактирай';

  @override
  String get common_add => 'Добави';

  @override
  String get common_settings => 'Настройки';

  @override
  String get common_disconnect => 'Прекъсни';

  @override
  String get common_connected => 'Свързано';

  @override
  String get common_disconnected => 'Откъснато';

  @override
  String get common_connectionLost =>
      'Връзката е загубена. Свързване отново...';

  @override
  String get common_reconnecting => 'Свързване отново...';

  @override
  String get common_create => 'Създай';

  @override
  String get common_continue => 'Продължи';

  @override
  String get common_share => 'Сподели';

  @override
  String get common_copy => 'Копирай';

  @override
  String get common_retry => 'Опитай отново';

  @override
  String get common_hide => 'Скриване';

  @override
  String get common_remove => 'Изтрий';

  @override
  String get common_enable => 'Активирай';

  @override
  String get common_disable => 'Деактивирай';

  @override
  String get common_reboot => 'Рестартирай';

  @override
  String get common_loading => 'Зареждане...';

  @override
  String get common_notAvailable => '—';

  @override
  String common_voltageValue(String volts) {
    return '$volts V';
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
  String get tcpScreenTitle => 'Свържете се чрез TCP';

  @override
  String get tcpHostLabel => 'IP адрес';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Пристанище';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Въведете крайната точка и свържете се.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Свързване към $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Необходим е IP адрес.';

  @override
  String get tcpErrorPortInvalid => 'Портът трябва да бъде между 1 и 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Транспортът чрез TCP не се поддържа на тази платформа.';

  @override
  String get tcpErrorTimedOut => 'Връзката TCP изтекла.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Неуспешно е установено TCP връзката: $error';
  }

  @override
  String get usbScreenTitle => 'Свържете се чрез USB';

  @override
  String get usbScreenSubtitle =>
      'Изберете открития сериен уред и свържете директно към вашия MeshCore възел.';

  @override
  String get usbScreenStatus => 'Изберете USB устройство';

  @override
  String get usbScreenNote =>
      'USB серийната връзка е активна на поддържаните Android устройства и настолни платформи.';

  @override
  String get usbScreenEmptyState =>
      'Няма открити USB устройства. Включете едно и опитайте отново.';

  @override
  String get usbErrorPermissionDenied => 'Не беше разрешено достъпът през USB.';

  @override
  String get usbErrorDeviceMissing =>
      'Избраното USB устройство вече не е налично.';

  @override
  String get usbErrorInvalidPort => 'Изберете валитно USB устройство.';

  @override
  String get usbErrorBusy =>
      'Друг мол за свързване през USB вече е в процес на изпълнение.';

  @override
  String get usbErrorNotConnected => 'Няма свързано USB устройство.';

  @override
  String get usbErrorOpenFailed =>
      'Не успях да отворя избраното USB устройство.';

  @override
  String get usbErrorConnectFailed =>
      'Не успях да се свържа с избраното USB устройство.';

  @override
  String get usbErrorUnsupported =>
      'USB серийната комуникация не се поддържа на тази платформа.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'В тази версия липсва библиотеката за USB serial, затова USB устройствата не могат да се отворят. Инсталирайте MeshTrax отново или съобщете, че тази версия е повредена.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Този браузър не поддържа Web Serial. Използвайте Chrome или Edge през HTTPS (или localhost).';

  @override
  String get usbErrorAlreadyActive => 'USB връзката вече е активирана.';

  @override
  String get usbErrorNoDeviceSelected => 'Няма избран USB устройство.';

  @override
  String get usbErrorPortClosed => 'USB връзката не е активна.';

  @override
  String get usbErrorConnectTimedOut =>
      'Връзката прекъсна. Уверете се, че устройството има софтуер за USB връзка.';

  @override
  String get usbFallbackDeviceName => 'USB серийно устройство';

  @override
  String get usbStatus_notConnected => 'Изберете USB устройство';

  @override
  String get usbStatus_connecting => 'Свързване към USB устройство...';

  @override
  String get usbStatus_searching => 'Търсене на USB устройства...';

  @override
  String usbConnectionFailed(String error) {
    return 'Неуспешно свързване през USB: $error';
  }

  @override
  String get scanner_scanning => 'Сканиране за устройства...';

  @override
  String get scanner_connecting => 'Свързвам се...';

  @override
  String get scanner_disconnecting => 'Изключване...';

  @override
  String get scanner_notConnected => 'Не е свързан';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Свързано с $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Покажи всички Bluetooth устройства';

  @override
  String get scanner_showMeshCoreOnly => 'Само радиа с MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'Радиото не отговаря. Може да трябва сдвояване: отворете настройките на Bluetooth, добавете радиото и въведете неговия PIN, после опитайте отново.';

  @override
  String get scanner_pairingFailed =>
      'Сдвояването чрез Bluetooth е отказано или неуспешно. Уверете се, че нищо друго (например телефонът ви) не е свързано с радиото, после опитайте отново и въведете неговия PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Връзката не успя: $error';
  }

  @override
  String get scanner_stop => 'Спрете';

  @override
  String get scanner_scan => 'Сканирай';

  @override
  String get scanner_scanFromImage => 'Сканирай от изображение';

  @override
  String get scanner_noQrFoundInImage => 'В изображението няма валиден QR код';

  @override
  String get scanner_bluetoothOff => 'Bluetooth е изключен.';

  @override
  String get scanner_bluetoothOffMessage =>
      'Моля, активирайте Bluetooth, за да сканирате за устройства.';

  @override
  String get scanner_chromeRequired => 'Изисква се браузър Chrome';

  @override
  String get scanner_chromeRequiredMessage =>
      'Това уеб приложение изисква Google Chrome или браузър, базиран на Chromium, за поддръжка на Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Активирайте Bluetooth';

  @override
  String get device_quickSwitch => 'Бързо превключване';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Проверка на състоянието';

  @override
  String get healthCheck_subtitle =>
      'Проверка на настройките на приложението и радиото';

  @override
  String get healthCheck_running => 'Проверка на настройките…';

  @override
  String get healthCheck_waitingForSync =>
      'Радиото все още се синхронизира. Проверката ще започне, когато приключи.';

  @override
  String get healthCheck_noRadio =>
      'Няма свързано радио, затова настройките му не бяха проверени.';

  @override
  String get healthCheck_partial =>
      'Някои настройки на радиото не можаха да бъдат прочетени, затова резултатите може да не са актуални. Проверете отново след малко.';

  @override
  String get healthCheck_allClear => 'Всичко изглежда наред.';

  @override
  String get healthCheck_problems => 'Проблеми';

  @override
  String get healthCheck_suggestions => 'Предложения';

  @override
  String get healthCheck_tips => 'Съвети';

  @override
  String healthCheck_passed(int count) {
    return 'Успешни проверки: $count';
  }

  @override
  String get healthCheck_runAgain => 'Провери отново';

  @override
  String get healthCheck_fix => 'Поправи';

  @override
  String get healthCheck_fixFailed =>
      'Промяната не беше приложена. Проверете връзката с радиото и опитайте отново.';

  @override
  String get healthCheck_openFailed =>
      'Тази страница с настройки не можа да се отвори. Променете това от настройките на устройството.';

  @override
  String get healthCheck_hide => 'Да не се показва повече';

  @override
  String healthCheck_showHidden(int count) {
    return 'Показване на скритите резултати: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Поправи всички ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Да се направят ли тези промени?';

  @override
  String get healthCheck_promptTitle =>
      'Да се изпълни ли проверка на състоянието?';

  @override
  String get healthCheck_promptBody =>
      'Вижте какво може да работи по-добре в настройките на приложението и радиото, включително как да получавате по-малко известия.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Вижте какво може да работи по-добре в настройките на приложението и радиото.';

  @override
  String get healthCheck_promptRun => 'Изпълни проверка';

  @override
  String get healthCheck_promptLater => 'Не сега';

  @override
  String get settings_title => 'Настройки';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'Режимът TRAX е включен';

  @override
  String get trax_isOff => 'Режимът TRAX е изключен';

  @override
  String get trax_intro =>
      'Премества радиото ви на честотата на групата. Обичайната mesh мрежа не ви чува, докато не излезете.';

  @override
  String get trax_now => 'Сега';

  @override
  String get trax_inTrax => 'В режим TRAX';

  @override
  String get trax_repeatOn => '„Без електричество – повторение“ включено';

  @override
  String get trax_savedNote => '„Изход от TRAX“ връща настройките ви.';

  @override
  String trax_until(String time) {
    return 'До $time';
  }

  @override
  String get trax_noEnd => 'Задайте края на пътуването в настройките на TRAX.';

  @override
  String get trax_tellsNot => 'Не съобщава на групата.';

  @override
  String get trax_noChannel =>
      'Изберете канал за пътуването в настройките на TRAX или изключете „Съобщи на групата“.';

  @override
  String get trax_trailhead =>
      'Превключете в началото на маршрута, щом радиото има GPS позиция.';

  @override
  String get trax_settings => 'Настройки на TRAX';

  @override
  String get trax_switch => 'Превключи на TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Чути в TRAX ($count): $names',
      zero: 'Още никой не е чут в TRAX',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Провери отново';

  @override
  String get trax_noSaved =>
      'Няма запазени настройки на този телефон: „Изход от TRAX“ ще попита към коя предварителна настройка да се върне.';

  @override
  String get trax_leave => 'Изход от TRAX';

  @override
  String get trax_unsupported =>
      'Фърмуерът на това радио не може да препредава за други. Обновете го, за да използвате режим TRAX.';

  @override
  String get trax_stepTelling => 'Съобщаване на групата…';

  @override
  String get trax_stepSwitching => 'Превключване…';

  @override
  String get trax_stepChecking => 'Изпращане на проверката на групата…';

  @override
  String get trax_stepLeaving => 'Излизане…';

  @override
  String get trax_errorBusy =>
      'Радиото все още е заето. Опитайте отново след малко.';

  @override
  String get trax_errorRefused =>
      'Радиото не прие настройките. Нищо не е променено.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Това радио не може да препредава на $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Съобщението TRAX не е потвърдено. Съобщете на групата по друг начин.';

  @override
  String get trax_preset => 'Предварителна настройка';

  @override
  String get trax_presetMesh => 'Тази на mesh мрежата';

  @override
  String get trax_presetLongRange => 'Голям обхват';

  @override
  String get trax_presetLongRangeHint =>
      'Стига малко по-далеч; съобщенията отнемат ~3× повече време.';

  @override
  String get trax_tripChannel => 'Канал на пътуването';

  @override
  String get trax_tripChannelHint => 'Само частни канали';

  @override
  String get trax_none => 'Няма';

  @override
  String get trax_tripEnds => 'Край на пътуването';

  @override
  String get trax_notSet => 'Не е зададен';

  @override
  String get trax_tellGroup => 'Съобщи на групата';

  @override
  String get trax_tellGroupHint =>
      'Публикува в канала на пътуването; другите последват с едно докосване.';

  @override
  String get trax_keepTrack => 'Пази следата ми';

  @override
  String get trax_keepTrackHint =>
      'Колко назад стига линията ви — за вас и за пътуването. По-старите части се изтриват на всеки телефон.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours часа';
  }

  @override
  String get trax_keepTrackWeek => '1 седмица';

  @override
  String get trax_icon => 'Вашата икона';

  @override
  String get trax_iconHint =>
      'Как ви виждат членовете на пътуването на картата.';

  @override
  String get trax_iconHike => 'Пеша';

  @override
  String get trax_iconVehicle => 'Автомобил';

  @override
  String get trax_iconBoat => 'Лодка';

  @override
  String get trax_iconMotorcycle => 'Мотоциклет';

  @override
  String get trax_iconBicycle => 'Велосипед';

  @override
  String get trax_iconAircraft => 'Самолет';

  @override
  String get trax_iconCamp => 'Лагер';

  @override
  String trax_followBody(String name, String time) {
    return '$name превключи на режим TRAX до $time. Да превключите ли и вие?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Премества радиото ви на $settings. Обичайната mesh мрежа не ви чува, докато не излезете.';
  }

  @override
  String get trax_switchToo => 'Превключи и аз';

  @override
  String get trax_notNow => 'Не сега';

  @override
  String trax_leaveBody(String name) {
    return '$name излиза от режим TRAX. Да излезете ли и вие?';
  }

  @override
  String get trax_leaveToo => 'Излез и аз';

  @override
  String get trax_stillOn => 'Все още в режим TRAX. Изход?';

  @override
  String get trax_pickPreset => 'Към коя предварителна настройка да се върне?';

  @override
  String get trax_pickPresetHint =>
      'Този телефон няма запазени настройки за това радио: друг телефон го е превключил.';

  @override
  String trax_cardOn(String name) {
    return '$name превключи на режим TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name излиза от режим TRAX';
  }

  @override
  String get trax_cardYouOn => 'Превключихте на режим TRAX';

  @override
  String get trax_cardYouOff => 'Излязохте от режим TRAX';

  @override
  String get trax_youreOn => 'Вие сте в TRAX';

  @override
  String get trax_ended => 'Приключило';

  @override
  String get trax_notificationText =>
      'Обичайната mesh мрежа не ви чува. Отворете MeshTrax, за да излезете.';

  @override
  String get trax_endedTitle => 'Пътуването ви приключи';

  @override
  String get trax_endedText =>
      'Все още в режим TRAX: обичайната mesh мрежа не ви чува.';

  @override
  String get trip_members => 'Членове на пътуването';

  @override
  String get trip_pickChannel =>
      'Изберете канал на пътуването: всеки, който пише там, е член.';

  @override
  String get trip_noPosts => 'Още никой не е писал в канала на пътуването.';

  @override
  String get trip_notContact => 'Не е контакт в това радио';

  @override
  String get trip_canAsk => 'Може да пита радиото ви';

  @override
  String get trip_addMember => 'Добави член';

  @override
  String get trip_askMyRadio => 'Членовете могат да питат радиото ми';

  @override
  String get trip_askMyRadioHint =>
      'Къде е и батерията му. Включва GPS. Спира, когато излезете от TRAX след пътуването.';

  @override
  String trip_shareOff(String setting) {
    return '„$setting“ е изключено: членовете не могат да питат.';
  }

  @override
  String get trip_advertsHint =>
      'В режим TRAX. Всеки в обхват може да го прочете.';

  @override
  String get trip_sosTitle => 'SOS да звъни и при „Не безпокойте“?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on от $total в TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: още не е чут';
  }

  @override
  String trip_asking(String name) {
    return '$name: питане на радиото…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: няма отговор';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Местоположението ви се изпраща на пътуването на всеки $minutes мин.';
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
      'Фърмуерът на това радио не може да изпраща местоположението ви на пътуването. Обновете го.';

  @override
  String get trax_locationsNoChannel =>
      'Изберете канал на пътуването в настройките на TRAX, за да споделяте местоположения.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: още няма местоположение';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Обновете MeshTrax, за да виждате $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Обновете MeshTrax, за да виждате някого от пътуването';

  @override
  String get trax_mayBeOld => 'може да е старо';

  @override
  String get trax_askTrack => 'Поискай следата';

  @override
  String trax_trackAsked(String time) {
    return 'Следата е поискана в $time';
  }

  @override
  String get trax_group => 'Група TRAX';

  @override
  String get trax_tripChannelLocation =>
      'В режим TRAX местоположението ви се изпраща в този канал.';

  @override
  String get map_lastHeard => 'Последно чут';

  @override
  String get map_fromYou => 'От вас';

  @override
  String get map_heading => 'Посока';

  @override
  String get map_speed => 'Скорост';

  @override
  String get map_notMoving => 'Не се движи';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'от $time ($minutes мин)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Не се движи от $minutes мин';
  }

  @override
  String get map_elevation => 'Надморска височина';

  @override
  String get map_radioBattery => 'Батерия на радиото';

  @override
  String get settings_deviceInfo => 'Информация за устройството';

  @override
  String get settings_appSettings => 'Настройки на приложението';

  @override
  String get settings_appSettingsSubtitle =>
      'Уведомления, съобщения и предпочитания за карта';

  @override
  String get settings_nodeSettings => 'Настройки на възела';

  @override
  String get settings_nodeName => 'Име на възела';

  @override
  String get settings_nodeNameNotSet => 'Не е зададено';

  @override
  String get settings_nodeNameHint => 'Въведете име на възел';

  @override
  String get settings_nodeNameUpdated => 'Името е актуализирано';

  @override
  String get blePin_title => 'PIN за Bluetooth';

  @override
  String get blePin_default => 'По подразбиране';

  @override
  String get blePin_defaultSubtitle =>
      'Случаен на екрана на радиото или 123456, ако няма екран';

  @override
  String get blePin_fixed => 'Фиксиран PIN';

  @override
  String get blePin_hint => '6 цифри';

  @override
  String get blePin_noLeadingZero => 'Не може да започва с 0';

  @override
  String get blePin_rebootNote => 'Радиото ще го използва след рестарт.';

  @override
  String get blePin_saved =>
      'PIN кодът е запазен. Радиото ще го използва след рестарт.';

  @override
  String get blePin_failed => 'PIN кодът не можа да се запази';

  @override
  String get bleName_title => 'Име за Bluetooth';

  @override
  String get bleName_label => 'Име';

  @override
  String get bleName_help =>
      'Името, с което това радио се показва, когато го търсите през Bluetooth. Оставете го празно за името на радиото по подразбиране. Радиото ще го използва след рестарт. Радио със зададено от вас име се показва при търсене само с включен бутон за филтър.';

  @override
  String get bleName_badChars => 'Името не може да съдържа [ ] \\ : , ? или *';

  @override
  String get bleName_tooLong => 'Името е твърде дълго';

  @override
  String get bleName_saved =>
      'Името е запазено. Радиото ще го използва след рестарт.';

  @override
  String get bleName_failed => 'Радиото не прие името';

  @override
  String get buzzer_title => 'Зумер';

  @override
  String get buzzer_subtitle =>
      'Радиото издава звук при съобщение, докато към него няма свързано приложение';

  @override
  String get buzzer_failed => 'Радиото не промени зумера';

  @override
  String get settings_radioSettings => 'Настройки на радиопредавателя';

  @override
  String get settings_radioSettingsSubtitle =>
      'Честота, мощност, разпространяващ фактор';

  @override
  String get settings_traxSettingsSubtitle =>
      'Автономна настройка, канал и край на пътуването';

  @override
  String get settings_radioSettingsUpdated =>
      'Радио настройките са актуализирани';

  @override
  String get settings_location => 'Местоположение';

  @override
  String get settings_locationSubtitle => 'Координати на GPS';

  @override
  String get settings_locationUpdated => 'Местоположението е актуализирано';

  @override
  String get settings_locationBothRequired =>
      'Въведете както географска ширина, така и географска дължина.';

  @override
  String get settings_locationInvalid => 'Невалидна ширина или дължина.';

  @override
  String get settings_locationGPSEnable => 'Активиране на GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Активирайте автоматичното актуализиране на местоположението чрез GPS.';

  @override
  String get settings_latitude => 'Широчина';

  @override
  String get settings_longitude => 'Дължина';

  @override
  String get settings_contactSettings => 'Настройки за контакти';

  @override
  String get settings_contactSettingsSubtitle =>
      'Настройки за добавяне на контакти.';

  @override
  String get settings_privacyMode => 'Режим на поверителност';

  @override
  String get settings_privacyModeSubtitle =>
      'Скриване на име/местоположение в рекламите';

  @override
  String get settings_privacyModeToggle =>
      'Активирайте режим на поверителност, за да скриете името и местоположението си в рекламите.';

  @override
  String get settings_privacyModeEnabled =>
      'Режим на поверителност е активиран';

  @override
  String get settings_privacyModeDisabled =>
      'Режим на поверителност е деактивиран';

  @override
  String get settings_privacy => 'Настройки на поверителността';

  @override
  String get settings_privacySubtitle =>
      'Контролирайте каква информация се споделя.';

  @override
  String get settings_privacySettingsDescription =>
      'Изберете каква информация устройството ви споделя с другите.';

  @override
  String get settings_denyAll => 'Откажи всичко';

  @override
  String get settings_allowByContact => 'Позволи по флагове за контакт';

  @override
  String get settings_allowAll => 'Позволи всичко';

  @override
  String get settings_telemetryBaseMode => 'Базов режим на телеметрия';

  @override
  String get settings_telemetryLocationMode =>
      'Режим на местоположение на телеметрията';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Режим на средата на телеметрията';

  @override
  String get settings_advertLocation => 'Място на обявата';

  @override
  String get settings_advertLocationSubtitle =>
      'Включи местоположение в обявата';

  @override
  String get settings_telemetryModeUpdated => 'Режим на телеметрията е обновен';

  @override
  String get settings_actions => 'Действия';

  @override
  String get settings_sendAdvertisement => 'Изпрати Реклама';

  @override
  String get settings_sendAdvertisementSubtitle => 'Сега присъствие в ефир';

  @override
  String get settings_advertisementSent => 'Реклама изпратена';

  @override
  String get settings_syncTime => 'Време за синхронизация';

  @override
  String get settings_syncTimeSubtitle =>
      'Задайте часовника на устройството да отговаря на времето на телефона.';

  @override
  String get settings_timeSynchronized => 'Синхронизирано във времето';

  @override
  String get settings_refreshContacts => 'Презареди контакти';

  @override
  String get settings_refreshContactsSubtitle =>
      'Презареди списъка с контакти от устройството';

  @override
  String get settings_rebootDevice => 'Рестартирайте устройството';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Рестартирайте устройството MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Сигурни ли сте, че искате да рестартирате устройството? Ще бъдете откъснати.';

  @override
  String get settings_debug => 'Отстрани';

  @override
  String get settings_bleDebugLog => 'Лог за отстраняване на грешки на BLE';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Команди, отговори и сурови данни BLE';

  @override
  String get settings_appDebugLog =>
      'Лог на отстраняване на грешки на приложението';

  @override
  String get settings_appDebugLogSubtitle =>
      'Съобщения за отстраняване на грешки на приложението';

  @override
  String get settings_exportDatabase => 'Експортиране на базата със съобщения';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Копие на всички чатове и контакти за отстраняване на грешки. Пазете го лично.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Базата е запазена в: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Експортирането не бе успешно: $error';
  }

  @override
  String get settings_about => 'За нас';

  @override
  String get remoteBench_pill => 'Отдалечен стенд';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'Проект MeshCore с отворен код 2024 г.';

  @override
  String get settings_aboutDescription =>
      'Отворен софтуер за Flutter клиент за MeshCore LoRa мрежови устройства.';

  @override
  String get settings_reportBug => 'Съобщете за грешка';

  @override
  String get settings_reportBugSubtitle => 'Отваря доклад за грешка в GitHub';

  @override
  String get settings_infoName => 'Име';

  @override
  String get settings_infoId => 'ИД';

  @override
  String get settings_infoStatus => 'Статус';

  @override
  String get settings_infoBattery => 'Батерия';

  @override
  String get settings_infoPublicKey => 'Общ публичен ключ';

  @override
  String get settings_infoContactsCount => 'Брой контакти';

  @override
  String get settings_infoChannelCount => 'Брой канали';

  @override
  String get settings_presets => 'Предварителни настройки';

  @override
  String get settings_presetSaveAs => 'Запази като предварителна настройка';

  @override
  String get settings_presetName => 'Име';

  @override
  String get settings_presetNameTaken =>
      'Вече има предварителна настройка с това име';

  @override
  String get settings_presetDelete => 'Изтрий предварителната настройка';

  @override
  String get settings_frequency => 'Честота (MHz)';

  @override
  String get settings_frequencyHelper => '300.0 - 2500.0';

  @override
  String get settings_frequencyInvalid => 'Невалидна честота (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Ширина на честотния спектър';

  @override
  String get settings_spreadingFactor => 'Фактор на разпространение';

  @override
  String get settings_codingRate => 'Такса за кодиране';

  @override
  String get settings_txPower => 'TX Мощност (dBm)';

  @override
  String get settings_txPowerInvalid => 'Невалидна мощност на TX';

  @override
  String get settings_clientRepeat => 'Без електричество – повторение';

  @override
  String get settings_clientRepeatSubtitle =>
      'Позволете на това устройство да предава пакети към мрежата за други устройства.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'За повторение извън мрежата са необходими честоти от 433, 869 или 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Грешка: $message';
  }

  @override
  String get appSettings_title => 'Настройки на приложението';

  @override
  String get appSettings_appearance => 'Външен вид';

  @override
  String get appSettings_theme => 'Тема';

  @override
  String get appSettings_themeSystem => 'Система по подразбиране';

  @override
  String get appSettings_themeLight => 'Ярка';

  @override
  String get appSettings_themeDark => 'Тъмно';

  @override
  String get appSettings_language => 'Език';

  @override
  String get appSettings_languageSystem => 'Система по подразбиране';

  @override
  String get appSettings_languageEn => 'English';

  @override
  String get appSettings_languageFr => 'Français';

  @override
  String get appSettings_languageEs => 'Español';

  @override
  String get appSettings_languageDe => 'Deutsch';

  @override
  String get appSettings_languagePl => 'Polski';

  @override
  String get appSettings_languageSl => 'Slovenščina';

  @override
  String get appSettings_languagePt => 'Português';

  @override
  String get appSettings_languageIt => 'Italiano';

  @override
  String get appSettings_languageZh => '中文';

  @override
  String get appSettings_languageSv => 'Svenska';

  @override
  String get appSettings_languageNl => 'Nederlands';

  @override
  String get appSettings_languageSk => 'Slovenčina';

  @override
  String get appSettings_languageBg => 'Български';

  @override
  String get appSettings_languageRu => 'Руски';

  @override
  String get appSettings_languageUk => 'Украински';

  @override
  String get appSettings_enableMessageTracing =>
      'Разрешаване на проследяване на съобщения';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Показване на подробни метаданни за маршрутизация и синхронизация за съобщения';

  @override
  String get appSettings_senderNameColors => 'Цветни имена на подателите';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Всеки подател в канал получава свой цвят на името. Когато е изключено, всички са в цвета на темата.';

  @override
  String get appSettings_mutedCount => 'Брой непрочетени в заглушените чатове';

  @override
  String get colorName_red => 'Червен';

  @override
  String get colorName_grey => 'Сив';

  @override
  String get colorName_blue => 'Син';

  @override
  String get colorName_teal => 'Тюркоазен';

  @override
  String get colorName_green => 'Зелен';

  @override
  String get colorName_amber => 'Кехлибарен';

  @override
  String get colorName_orange => 'Оранжев';

  @override
  String get colorName_pink => 'Розов';

  @override
  String get colorName_purple => 'Лилав';

  @override
  String get colorName_indigo => 'Индиго';

  @override
  String get colorName_brown => 'Кафяв';

  @override
  String get appSettings_showTextFormatting =>
      'Показвай форматирането на текста';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown в съобщенията: **удебелен**, *курсив*, ||спойлери||, заглавия, списъци и връзки. Другите приложения за MeshCore показват символите както са.';

  @override
  String get appSettings_notifications => 'Уведомления';

  @override
  String get appSettings_enableNotifications => 'Активирай Известия';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Получете известия за съобщения и реклами';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Отказвано е разрешение за известия';

  @override
  String get appSettings_notificationsEnabled => 'Уведомителни са активирани';

  @override
  String get appSettings_notificationsDisabled => 'Известия са изключени';

  @override
  String get appSettings_messageNotifications => 'Уведомления';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Покажи известие при получаване на нови съобщения';

  @override
  String get appSettings_channelMessageNotifications =>
      'Уведомления за съобщения от канал';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Покажи известие при получаване на съобщения от канали';

  @override
  String get appSettings_advertisementNotifications => 'Уведомления за реклами';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Покажи известие, когато бъдат открити нови възли.';

  @override
  String get appSettings_messaging => 'Съобщения';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Макс. опити за лични съобщения';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Опити за изпращане, преди лично съобщение или публикация в стая да се отбележи като неуспешно. Първите опити минават по известни маршрути, останалите — до цялата мрежа.';

  @override
  String get appSettings_messageWaitLimit => 'Изчакване на повторител';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Колко дълго лично съобщение чака повторител, който чува радиото ви, преди да се отбележи като неуспешно.';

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
      'Макс. повторни опити за съобщения в канал';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Толкова пъти ще опитва отново, докато не чуе поне едно повторение';

  @override
  String get appSettings_heardCheck =>
      'Проверка на изпращанията при наблюдатели';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Преди повторно изпращане на съобщение в канал да се пита сървър на наблюдатели дали е било чуто';

  @override
  String get appSettings_heardServer => 'Сървър на наблюдатели';

  @override
  String get appSettings_heardServerNotSet => 'Не е зададен';

  @override
  String get appSettings_heardServerAbout =>
      'Наблюдателите са радиостанции, които съобщават на сървър какво чуват. MeshTrax изпраща на този сървър отпечатък на всяко съобщение в канал, което изпращате, но никога текста му. Сървърът вижда интернет адреса ви и кога сте изпратили.';

  @override
  String get appSettings_heardServerOther => 'Друг адрес';

  @override
  String get appSettings_heardServerAddress => 'Адрес на сървъра';

  @override
  String get appSettings_heardServerChecking => 'Проверка на сървъра…';

  @override
  String get appSettings_heardServerNoAnswer => 'Няма отговор от този адрес';

  @override
  String get appSettings_heardServerSaveAnyway => 'Запази въпреки това';

  @override
  String get appSettings_heardServerAnswered => 'Сървърът отговори';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Сървърът на наблюдатели е сменен';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Сървърът на наблюдатели за Северна Калифорния се премести на $server. MeshTrax вече проверява изпратеното от вас там. Нищо друго не се променя.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Чуто от $count наблюдатели',
      one: 'Чуто от 1 наблюдател',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'директно';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'през $count ретранслатора',
      one: 'през 1 ретранслатор',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Батерия';

  @override
  String get appSettings_batteryChemistry => 'Химия на батерията';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Зададено за устройство ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Свържете се с устройство, за да изберете.';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => 'Литиево желязо фосфат (2.6-3.65V)';

  @override
  String get appSettings_batteryLipo => 'Литиев полимер (3.0-4.2V)';

  @override
  String get appSettings_mapDisplay => 'Карта за показване';

  @override
  String get appSettings_showRepeaters => 'Показване на повторители';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Показване на възпроизвеждащи се възли на картата';

  @override
  String get appSettings_showChatNodes => 'Покажи Възли на Чат';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Показване на чат възли на картата';

  @override
  String get appSettings_showOtherNodes => 'Покажи други възли';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Покажи други типове възли на картата';

  @override
  String get appSettings_timeFilter => 'Филтриране по време';

  @override
  String get appSettings_timeFilterShowAll => 'Покажи всички възли';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Покажи възли от последните $hours часа';
  }

  @override
  String get appSettings_mapTimeFilter => 'Филтри за време на картата';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Покажи възлите, открити в:';

  @override
  String get appSettings_allTime => 'Всичко време';

  @override
  String get appSettings_lastHour => 'Последната минута';

  @override
  String get appSettings_last6Hours => 'Последни 6 часа';

  @override
  String get appSettings_last24Hours => 'Последно 24 часа';

  @override
  String get appSettings_lastWeek => 'Миналата седмица';

  @override
  String get appSettings_unitsTitle => 'единици';

  @override
  String get appSettings_unitsMetric => 'Метрика (m / km)';

  @override
  String get appSettings_unitsImperial => 'Имперска (ft / mi)';

  @override
  String get appSettings_debugCard => 'Отстрани';

  @override
  String get appSettings_appDebugLogging =>
      'Логване за отстраняване на грешки на приложението';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Записване на съобщения за отстраняване на грешки от приложението за отстраняване на грешки.';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Режимът за отстраняване на грешки в приложението е активиран.';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Логването за отстраняване на грешки в приложението е изключено.';

  @override
  String get appSettings_incrementalContactSync =>
      'Частична синхронизация на контактите';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'При повторно свързване иска от радиото само контактите, променени от последния път';

  @override
  String get contacts_title => 'Контакти';

  @override
  String get contacts_noContacts => 'Няма контакти към момента.';

  @override
  String get contacts_shareMyQrCode => 'Сподели моя QR код';

  @override
  String get contacts_shareQrCodeDesc =>
      'Другите могат да го сканират, за да ви добавят като контакт';

  @override
  String get contacts_contactsWillAppear =>
      'Контактите ще се появят, когато устройствата рекламират.';

  @override
  String get contacts_unread => 'Непрочетено';

  @override
  String get contacts_searchContactsNoNumber => 'Търси контакти...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Търсене на контакти...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Търсене на $number$str любими...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Търсене на $number$str потребители...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Търсене на $number$str повтарящи се...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Търсене на $number$str сървъри в стаята...';
  }

  @override
  String get contacts_noUnreadContacts => 'Няма непрочетени контакти';

  @override
  String get contacts_noContactsFound => 'Няма намерени контакти или групи.';

  @override
  String get contacts_deleteContact => 'Изтрий Контакт';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Сигурни ли сте, че искате да изтриете $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Контактът $contactName е изтрит.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Неуспешно изтриване на $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Няма контакти, отговарящи на филтъра.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Изтрий $contactName от контактите?';
  }

  @override
  String get contacts_manageRepeater => 'Управление на Повтарящ се Елемент';

  @override
  String get contacts_manageRoom => 'Управление на сървър за стая';

  @override
  String get contacts_roomLogin => 'Вход в стаята';

  @override
  String get contacts_openChat => 'Отвори чат';

  @override
  String get contacts_editGroup => 'Редактирай Група';

  @override
  String get contacts_deleteGroup => 'Изтрий група';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Премахнете \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'Нова група';

  @override
  String get contacts_groupName => 'Група';

  @override
  String get contacts_groupNameRequired => 'Името на групата е задължително.';

  @override
  String get contacts_groupNameReserved => 'Това име на група е запазено';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Групата \"$name\" вече съществува.';
  }

  @override
  String get contacts_filterContacts => 'Филтрирайте контактите...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Няма съвпадения с вашия филтър.';

  @override
  String get contacts_noMembers => 'Няма членове';

  @override
  String get contacts_lastSeenNow => 'Последно видяно сега';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Последна активност $minutes минути преди';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Последно видяно преди час';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Последно видян $hours часа преди.';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Последно видяно преди 1 ден';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Последно видян $days дни преди.';
  }

  @override
  String get contact_info => 'Контактна информация';

  @override
  String get contact_settings => 'Настройки за контакти';

  @override
  String get contact_telemetry => 'Телеметрия';

  @override
  String radioAsk_title(String name) {
    return 'Попитай радиото на $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Работи и при изключен телефон';

  @override
  String get radioAsk_waiting => 'Изчаква друга заявка';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Пита… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Проверява отново… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Нова проверка в $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Радиото на $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Няма GPS позиция';

  @override
  String get radioAsk_noFix => 'Може да е стара: без GPS сигнал';

  @override
  String get radioAsk_unchanged => 'Може да е стара: без промяна за 1 мин';

  @override
  String get radioAsk_notChecked => 'Втората заявка не успя';

  @override
  String get radioAsk_noAnswer => 'Няма отговор';

  @override
  String get radioAsk_showOnMap => 'Покажи на картата';

  @override
  String get radioAsk_askAgain => 'Попитай отново';

  @override
  String get radioAsk_trackAsked =>
      'Поискана е и следата от телефона им; тя ще се покаже на картата.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Радиото на $name · $time';
  }

  @override
  String get contact_nickname => 'Прякор';

  @override
  String get contact_fullName => 'Пълно име';

  @override
  String get contact_note => 'Бележка';

  @override
  String get contact_nameAndNoteHint =>
      'Пази се на това устройство и в резервните копия на радиото. Никога не се изпраща.';

  @override
  String get contact_lastSeen => 'Последно видян';

  @override
  String get contact_clearChat => 'Изчисти чата';

  @override
  String get contact_teleBase => 'Базата данни за телеметрия';

  @override
  String get contact_teleBaseSubtitle =>
      'Позволи споделяне на ниво на батерията и основна телеметрия';

  @override
  String get contact_teleLoc => 'Местоположение на телеметрията';

  @override
  String get contact_teleLocSubtitle =>
      'Позволи споделяне на данни за местоположение';

  @override
  String get contact_teleEnv => 'Среда на телеметрия';

  @override
  String get contact_teleEnvSubtitle =>
      'Позволи споделяне на данни от средносферните датчици';

  @override
  String get contacts_publicKey => 'Публичен ключ';

  @override
  String get channels_title => 'Канали';

  @override
  String get channels_noChannelsConfigured => 'Няма конфигурирани канали';

  @override
  String get channels_addPublicChannel => 'Добави публичен канал';

  @override
  String get channels_searchChannels => 'Търсене на канали...';

  @override
  String get channels_noChannelsFound => 'Няма намерени канали';

  @override
  String channels_channelIndex(int index) {
    return 'Канал $index';
  }

  @override
  String get channels_hashtagChannel => 'Канал с хаштаг';

  @override
  String get channels_public => 'Публично';

  @override
  String get channels_private => 'Личен';

  @override
  String get channels_publicChannel => 'Публичен канал';

  @override
  String get channels_privateChannel => 'Частен канал';

  @override
  String get channels_editChannel => 'Редактирай канал';

  @override
  String get channels_shareChannel => 'Сподели канала';

  @override
  String get channels_shareChannelInstructions =>
      'Сканирайте QR кода, за да добавите канала.';

  @override
  String get channels_secretKey => 'Таен ключ';

  @override
  String get channels_meshcoreUri => 'URI на MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Внимание: всеки, който сканира този QR код, ще има достъп до този канал.';

  @override
  String get channels_muteChannel => 'Заглуши канала';

  @override
  String get channels_unmuteChannel => 'Включи известията на канала';

  @override
  String get channels_deleteChannel => 'Изтрий канала';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Изтрий \"$name\" и всички негови съобщения? Това не може да бъде отменено.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Неуспешно изтриване на канала \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Каналът \"$name\" е изтрит';
  }

  @override
  String get channels_addChannel => 'Добави Канал';

  @override
  String get channels_channelIndexLabel => 'Индекс на канал';

  @override
  String get channels_channelName => 'Име на канала';

  @override
  String get channels_usePublicChannel => 'Използвайте публичен канал';

  @override
  String get channels_standardPublicPsk => 'Стандартен публичен PSK';

  @override
  String get channels_generateRandomPsk => 'Генерирай случайна PSK';

  @override
  String get channels_addChannelConfirmation =>
      'Искате ли да добавите следния канал?';

  @override
  String get channels_noAvailableChannelSlots =>
      'Няма свободни места за канали.';

  @override
  String get appSettings_mentionNotifications => 'Известия за споменавания';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Когато някой ви спомене или ви отговори — дори в заглушени канали';

  @override
  String notification_mentionIn(String channelName) {
    return 'Споменаване в $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Каналът \"$name\" е добавен';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Редактирай Канал $index';
  }

  @override
  String get channels_smazCompression => 'Компресия SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Каналът \"$name\" е актуализиран';
  }

  @override
  String get channels_sortBy => 'Сортирай по';

  @override
  String get channels_sortManual => 'Ръчно';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Последни съобщения';

  @override
  String get channels_sortUnread => 'Непрочетено';

  @override
  String get channels_createPrivateChannel => 'Създай Частен Канал';

  @override
  String get channels_createPrivateChannelDesc => 'Защитено с таен ключ.';

  @override
  String get channels_joinPublicChannel =>
      'Присъединете се към Публичния канал';

  @override
  String get channels_joinPublicChannelDesc =>
      'Всеки може да се присъедини към този канал.';

  @override
  String get channels_scanQrCode => 'Сканирайте QR код';

  @override
  String get channels_scanQrCodeComingSoon => 'Ще излезе скоро';

  @override
  String get channels_keepCapitals => 'Запази главните букви';

  @override
  String get chat_noMessages => 'Няма съобщения.';

  @override
  String get chat_sendMessage => 'Изпратете съобщение';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Изпрати съобщение на $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Изпрати съобщение, за да започнеш.';

  @override
  String get chat_originalMessageNotFound => 'Съобщението не е намерено';

  @override
  String chat_replyingTo(String name) {
    return 'Отговарям на $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Отговори на $name';
  }

  @override
  String get chat_location => 'Местоположение';

  @override
  String get common_copiedToClipboard => 'Копирано в клипборда';

  @override
  String get common_copyToClipboard => 'Копирай в клипборда';

  @override
  String get chat_typeMessage => 'Въведете съобщение...';

  @override
  String get chat_searchMessages => 'Търсене на съобщения';

  @override
  String get chat_searchNoMatches => 'Няма съвпадения';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Съобщението е твърде дълго (макс $maxBytes байта).';
  }

  @override
  String get chat_messageCopied => 'Съобщението е копирано';

  @override
  String get chat_copyPath => 'Копирай пътя';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count скока',
      one: '1 скок',
    );
    return '$sender → мен, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пътят е копиран ($count скока)',
      one: 'Пътят е копиран (1 скок)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Избери текст';

  @override
  String get chat_messageDeleted => 'Съобщението е изтрито';

  @override
  String get chat_sendGif => 'Изпрати GIF';

  @override
  String get chat_reply => 'Отговори';

  @override
  String get chat_newMessages => 'НОВИ СЪОБЩЕНИЯ';

  @override
  String get chat_addReaction => 'Добави Реакция';

  @override
  String get chat_mention => 'Споменаване';

  @override
  String get dmChannel_menuLabel => 'Лично съобщение';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Лично съобщение до $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Проверете ключа и кога е видян последно — имената не са уникални.';

  @override
  String get dmChannel_warningTitle => 'Наистина ли е този човек?';

  @override
  String get dmChannel_warningBody =>
      'Имената в каналите се избират свободно и всеки може да ги имитира. За нещо поверително първо проверете публичния ключ на този контакт по друг начин.';

  @override
  String get dmChannel_dontShowAgain => 'Не показвай отново';

  @override
  String get batterySleep_title => 'Нека MeshTrax работи';

  @override
  String get batterySleep_bodySamsung =>
      'Телефоните Samsung приспиват приложенията, за да пестят батерия, и това прекъсва връзката с радиото. Отворете Настройки → Приложения → MeshTrax → Батерия и изберете „Неограничено“. Проверете и Батерия → Ограничения за използване във фонов режим и се уверете, че MeshTrax не е в „Спящи приложения“ или „Приложения в дълбок сън“.';

  @override
  String get batterySleep_bodyGeneric =>
      'Телефонът може да спира MeshTrax във фонов режим, за да пести батерия, и това прекъсва връзката с радиото. Отворете настройките на батерията и задайте за MeshTrax „Неограничено“ (или „Без ограничения“). На някои телефони трябва да включите и „Автоматично стартиране“ за MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Отвори настройките';

  @override
  String get batterySleep_notNow => 'Не сега';

  @override
  String get batterySleep_settingsTile => 'MeshTrax да работи във фонов режим';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Пестенето на батерия да не приспива MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Още не можете да пишете на $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Още нямате ключа им, а на тях им трябва вашият, за да отговорят — ключовете се пренасят само в обяви. „Изпрати моята обява“ разпраща вашата оттук. „Попитай в канала“ написва молба в полето за съобщение, за да я изпратите.';

  @override
  String get dmChannel_askInChannel => 'Попитай в канала';

  @override
  String get dmChannel_sendMyAdvert => 'Изпрати моята обява';

  @override
  String get dmChannel_askText =>
      'моля, изпратете обява, за да мога да ви пиша лично';

  @override
  String get dmChannel_watching =>
      'Чакаме обявата им — ще бъдете попитани тук, когато пристигне.';

  @override
  String dmChannel_advertHeard(String name) {
    return 'Вече можете да се свържете с $name';
  }

  @override
  String get dmChannel_openDm => 'Пиши';

  @override
  String get appSettings_zoomLevel => 'Ниво на мащабиране';

  @override
  String get common_reset => 'Нулиране';

  @override
  String get chat_reactionsTitle => 'Реакции';

  @override
  String get chat_reactionUnknownSender => 'Неизвестен';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender: реакция на съобщение, което не е в този чат';
  }

  @override
  String get chat_me => 'Аз';

  @override
  String get emojiCategorySmileys => 'Емотикони';

  @override
  String get emojiCategoryGestures => 'Жестове';

  @override
  String get emojiCategoryHearts => 'Сърца';

  @override
  String get emojiCategoryObjects => 'Обекти';

  @override
  String get gifPicker_title => 'Изберете GIF';

  @override
  String get gifPicker_searchHint => 'Търсене на GIF-ове...';

  @override
  String get gifPicker_poweredBy => 'Задвижвано от GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Няма намерени GIF файлове.';

  @override
  String get gifPicker_failedLoad => 'Не можа да се заредят GIF файловете';

  @override
  String get gifPicker_failedSearch => 'Неуспешно търсене на GIF-ове';

  @override
  String get gifPicker_noInternet => 'Няма интернет връзка';

  @override
  String get debugLog_appTitle =>
      'Лог на отстраняване на грешки на приложението';

  @override
  String get debugLog_bleTitle => 'Лог за отстраняване на грешки на BLE';

  @override
  String get debugLog_copyLog => 'Копирай лог';

  @override
  String get debugLog_saveLog => 'Запази лога във файл';

  @override
  String get debugLog_saved => 'Логът е запазен';

  @override
  String get debugLog_saveCancelled => 'Запазването е отказано';

  @override
  String get debugLog_filterAll => 'Всички';

  @override
  String get debugLog_filterWarnings => 'Предупреждения';

  @override
  String get debugLog_filterErrors => 'Грешки';

  @override
  String get debugLog_clearLog => 'Изчисти логовете';

  @override
  String get debugLog_copied => 'Копирано лого за отстраняване на грешки';

  @override
  String get debugLog_bleCopied => 'Копиран лог от BLE';

  @override
  String get debugLog_noEntries => 'Все още няма дебъг логове.';

  @override
  String get debugLog_enableInSettings =>
      'Активирайте отстраняване на грешки в настройките на приложението';

  @override
  String get debugLog_frames => 'Рамки';

  @override
  String get debugLog_rawLogRx => 'Raw Log-RX';

  @override
  String get debugLog_noBleActivity => 'Няма BLE активност към момента.';

  @override
  String debugFrame_length(int count) {
    return 'Дължина на кадъра: $count байта';
  }

  @override
  String debugFrame_command(String value) {
    return 'Команда: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Съобщение:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Дестинация Публичен Ключ: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Време: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Флагове: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Тип текст: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI команда';

  @override
  String get debugFrame_textTypePlain => 'Просто';

  @override
  String debugFrame_text(String text) {
    return '- Текст: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Хексадесетичен Dump:';

  @override
  String get chat_hopSingular => 'скочи';

  @override
  String get chat_hopPlural => 'скоци';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => 'Задайте персонализиран път';

  @override
  String get chat_fullPath => 'Пълен път';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Детайлите за пътя все още не са налични. Опитайте да изпратите съобщение, за да освежите.';

  @override
  String get chat_type => 'Въведете';

  @override
  String get chat_path => 'Пътекино';

  @override
  String get chat_publicKey => 'Публичен ключ';

  @override
  String get chat_compressOutgoingMessages =>
      'Компресиране на изходящи съобщения';

  @override
  String get chat_floodForced => 'Потоп (принуден)';

  @override
  String get chat_directForced => 'Директно (принудително)';

  @override
  String chat_hopsForced(int count) {
    return '$count скока (принудително)';
  }

  @override
  String get chat_floodAuto => 'Потоп (автоматично)';

  @override
  String get chat_direct => 'Директно';

  @override
  String get chat_poiShared => 'Споделено място от интерес';

  @override
  String chat_unread(int count) {
    return 'Непрочетени: $count';
  }

  @override
  String get chat_openLink => 'Отваряне на връзката?';

  @override
  String get chat_openLinkConfirmation =>
      'Искате ли да отворите тази връзка в браузъра си?';

  @override
  String get chat_open => 'Отвори';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Не можа да се отвори връзката: $url';
  }

  @override
  String get chat_invalidLink => 'Невалиден формат на връзката';

  @override
  String get map_noNodesWithLocation => 'Няма възли с данни за местоположение.';

  @override
  String get map_nodesNeedGps =>
      'На картата се показват само възли, които споделят GPS';

  @override
  String map_nodesCount(int count) {
    return 'Нодове: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Ключове: $count';
  }

  @override
  String get map_chat => 'Чат';

  @override
  String get map_repeater => 'Повтарящ се';

  @override
  String get map_room => 'Стая';

  @override
  String get map_sensor => 'Датчик';

  @override
  String get map_pinDm => 'Задържане (DM)';

  @override
  String get map_pinPrivate => 'Задържане (Приватно)';

  @override
  String get map_pinPublic => 'Публичен ключ';

  @override
  String get map_lastSeen => 'Последна видяна';

  @override
  String get map_disconnectConfirm =>
      'Сигурни ли сте, че искате да се откъснете от това устройство?';

  @override
  String get map_from => 'От';

  @override
  String get map_source => 'Източник';

  @override
  String get map_flags => 'Флаг';

  @override
  String get map_shareMarkerHere => 'Споделете маркер тук';

  @override
  String get map_lastKnown => 'Последно известно';

  @override
  String map_lastKnownAt(String time) {
    return 'Последно известно · $time';
  }

  @override
  String get route_fromLastKnown =>
      'От последното ви известно местоположение, може да е старо';

  @override
  String route_fromLastKnownAt(String time) {
    return 'От последното ви известно местоположение ($time), може да е старо';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'От мястото, където бяхте в $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Започва на $distance от началната ви точка, извън картографираните пътеки';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax не знае за затваряния, отнесени пътища или кои пътища изискват 4x4. Проверете актуалните условия, преди да тръгнете.';

  @override
  String route_dataDate(String date) {
    return 'Картни данни от $date';
  }

  @override
  String get gps_lastKnown =>
      'Последното ви известно местоположение, може да е старо';

  @override
  String gps_lastKnownAt(String time) {
    return 'Последното ви известно местоположение ($time), може да е старо';
  }

  @override
  String get map_setAsMyLocation => 'Задайте като моя местоположение';

  @override
  String get map_pinLabel => 'Етикетиране на пин';

  @override
  String get map_label => 'Етикет';

  @override
  String get map_pointOfInterest => 'Точка на интерес';

  @override
  String get map_sendToContact => 'Изпрати на контакт';

  @override
  String get map_sendToChannel => 'Изпрати в канала';

  @override
  String get map_noChannelsAvailable => 'Няма налични канали';

  @override
  String get map_publicLocationShare => 'Споделяне на публично място';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Да споделите ли местоположение в $channelLabel? Публично е: всеки може да го види.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Свържете се с устройство, за да споделите маркери.';

  @override
  String get map_filterNodes => 'Филтрирайте възли';

  @override
  String get map_chatNodes => 'Възли на чата';

  @override
  String get map_repeaters => 'Повторители';

  @override
  String get map_otherNodes => 'Други възли';

  @override
  String get map_showOverlaps => 'Покриване на ключа на повтаряча';

  @override
  String get map_keyPrefix => 'Префикс на ключа';

  @override
  String get map_filterByKeyPrefix => 'Филтрирайте по префикс на ключ';

  @override
  String get map_publicKeyPrefix => 'Префикс на публичен ключ';

  @override
  String get map_showDiscoveryContacts => 'Покажи контакти за откриване';

  @override
  String get map_guessedLocation => 'Предполагано местоположение';

  @override
  String get map_whichOne => 'Кой от тях?';

  @override
  String get map_lastSeenTime => 'Последна видяна дата';

  @override
  String get map_timeFilterPins =>
      'Скриване на маркерите, по-стари от „Последна видяна дата“';

  @override
  String get map_sharedPin => 'Споделено копие';

  @override
  String get map_joinRoom => 'Присъедини се към стаята';

  @override
  String get map_manageRepeater => 'Управление на Повтарящ се Елемент';

  @override
  String get map_tapToAdd =>
      'Натиснете върху възлите, за да ги добавите към пътя.';

  @override
  String get map_runTrace => 'Изпълни Път на Следване';

  @override
  String get map_runTraceWithReturnPath => 'Върни се по същия път.';

  @override
  String get map_removeLast => 'Премахни Последно';

  @override
  String get map_pathTraceCancelled => 'Отменен е следването на пътя.';

  @override
  String get time_justNow => 'Сега';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes минути преди';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours часа преди';
  }

  @override
  String time_daysAgo(int days) {
    return '$days дни преди';
  }

  @override
  String get time_hour => 'час';

  @override
  String get time_hours => 'часове';

  @override
  String get time_day => 'ден';

  @override
  String get time_days => 'дни';

  @override
  String get time_week => 'седмица';

  @override
  String get time_weeks => 'секти';

  @override
  String get time_month => 'месец';

  @override
  String get time_months => 'месеци';

  @override
  String get time_minutes => 'минути';

  @override
  String get time_allTime => 'Всичко време';

  @override
  String get dialog_disconnect => 'Прекъсни';

  @override
  String get dialog_disconnectConfirm =>
      'Сигурни ли сте, че искате да се откъснете от това устройство?';

  @override
  String get login_repeaterLogin => 'Повторител Вход';

  @override
  String get login_roomLogin => 'Вход в стаята';

  @override
  String get login_password => 'Парола';

  @override
  String get login_enterPassword => 'Въведете парола';

  @override
  String get login_savePassword => 'Запази парола';

  @override
  String get login_autoLogin => 'Автоматичен вход';

  @override
  String get login_autoLoggingIn => 'Влизане със запазената парола…';

  @override
  String get login_cancelAutoLogin => 'Отказ от автоматичния вход';

  @override
  String get login_savePasswordSubtitle =>
      'Паролата ще бъде съхранена сигурно на това устройство.';

  @override
  String get login_repeaterDescription =>
      'Въведете паролата на репитера, за да получите достъп до настройките и статуса.';

  @override
  String get login_roomDescription =>
      'Въведете паролата на стаята, за да получите достъп до настройките и статуса.';

  @override
  String get login_login => 'Вход';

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
    return 'Опитвате $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Влизане… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Влязохте';

  @override
  String get repeater_noAnswer => 'Няма отговор';

  @override
  String login_failed(String error) {
    return 'Входът не беше успешен: $error';
  }

  @override
  String get login_failedMessage =>
      'Входът не беше успешен. Или паролата е грешна, или повторителят е недостъпен.';

  @override
  String get common_reload => 'Презареди';

  @override
  String get common_clear => 'Изчисти';

  @override
  String get path_hexPrefixInstructions =>
      'Въведете 2-символни шестнадесетични префикси за всеки хоп, разделени с кама.';

  @override
  String get path_hexPrefixExample =>
      'A1,F2,3C (всяка нода използва първия байт от публичния си ключ)';

  @override
  String get path_helperMaxHops =>
      'Максимум 64 скока. Всеки префикс е 2 шестнадесетични знака (1 байт).';

  @override
  String get repeater_management => 'Управление на повторители';

  @override
  String get room_management => 'Управление на сървъра за стая';

  @override
  String get repeater_guest => 'Информация за ретранслаторите';

  @override
  String get repeater_readOnly => 'Информация за ретранслатора, само за четене';

  @override
  String get room_guest => 'Информация за сървъра на стаята';

  @override
  String get repeater_managementTools => 'Инструменти за управление';

  @override
  String get repeater_guestTools => 'Инструменти за гости';

  @override
  String get repeater_status => 'Статус';

  @override
  String get repeater_statusSubtitle =>
      'Прегледайте статуса, статистиката и съседните устройства.';

  @override
  String get repeater_telemetry => 'Телеметрия';

  @override
  String get repeater_telemetrySubtitle =>
      'Прегледайте телеметрията на сензорите и системните статистики';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Изпрати команди към ретранслатора';

  @override
  String get repeater_neighbors => 'Съседи';

  @override
  String get repeater_neighborsSubtitle =>
      'Преглед на съседни възли с нулев скок.';

  @override
  String get repeater_settings => 'Настройки';

  @override
  String get repeater_settingsSubtitle =>
      'Конфигурирайте параметрите на репитера';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Синхронизиране на часовника след влизане';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Автоматично изпращайте съобщение \"синхронизиране на часовника\" след успешно влизане.';

  @override
  String get repeater_statusTitle => 'Статус на повтарянето';

  @override
  String get repeater_refresh => 'Презареди';

  @override
  String get repeater_statusRequestTimeout =>
      'Заявката за статус премина прекалено дълго.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Грешка при зареждане на статуса: $error';
  }

  @override
  String get repeater_systemInformation => 'Информация за системата';

  @override
  String get repeater_battery => 'Батерия';

  @override
  String get repeater_clockAtLogin => 'Часовник (при влизане)';

  @override
  String get repeater_uptime => 'Наличност';

  @override
  String get repeater_queueLength => 'Дължина на опашката';

  @override
  String get repeater_debugFlags => 'Контролни точки за отстраняване на грешки';

  @override
  String get repeater_radioStatistics => 'Статистика на радиостанциите';

  @override
  String get repeater_lastRssi => 'Последна RSSI';

  @override
  String get repeater_lastSnr => 'Последна SNR';

  @override
  String get repeater_noiseFloor => 'Ниво на шум';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Статистика на пакетите';

  @override
  String get repeater_sent => 'Изпратено';

  @override
  String get repeater_received => 'Получено';

  @override
  String get repeater_duplicates => 'Дубликати';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days дни $hoursч $minutesм $secondsс';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Общо: $total, Наводнение: $flood, Директно: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Общо: $total, Наводнение: $flood, Директно: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Поливане: $flood, Директен: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Общо: $total';
  }

  @override
  String get repeater_settingsTitle => 'Настройки на повтарящия се елемент';

  @override
  String get repeater_basicSettings => 'Основни настройки';

  @override
  String get repeater_repeaterName => 'Име на повтарящ се елемент';

  @override
  String get repeater_repeaterNameHelper =>
      'Показване на името на този репитер';

  @override
  String get repeater_ownerInfo => 'Данни за собственика';

  @override
  String get repeater_ownerInfoHelper =>
      'Кой го поддържа и как да се свържете с него';

  @override
  String get repeater_ownerInfoUnsupported => 'Нужен е фърмуер 1.12 или по-нов';

  @override
  String get repeater_adminPassword => 'Парола на администратора';

  @override
  String get repeater_adminPasswordHelper => 'Пълен достъпен парола';

  @override
  String get repeater_guestPassword => 'Парола на гост';

  @override
  String get repeater_guestPasswordHelper => 'Достъп с ограничен достъп';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Членовете влизат и публикуват с тази парола';

  @override
  String get repeater_radioSettings => 'Настройки на радиостанцията';

  @override
  String get repeater_frequencyMhz => 'Честота (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Ширина на честотния спектър';

  @override
  String get repeater_spreadingFactor => 'Фактор на разпространение';

  @override
  String get repeater_codingRate => 'Такса за кодиране';

  @override
  String get repeater_locationSettings => 'Настройки на местоположението';

  @override
  String get repeater_latitude => 'Широчина';

  @override
  String get repeater_latitudeHelper => 'Десетични градуси (напр. 37.7749)';

  @override
  String get repeater_longitude => 'Дължина';

  @override
  String get repeater_longitudeHelper =>
      'Градуси с десетични знаци (напр. -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Характеристики';

  @override
  String get repeater_packetForwarding => 'Пренасочване на пакети';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Активирайте репитера, за да препращате пакети.';

  @override
  String get repeater_guestAccess => 'Достъп за Гост';

  @override
  String get repeater_guestAccessSubtitle => 'Разрешете самочетене за гости';

  @override
  String get repeater_privacyMode => 'Режим на поверителност';

  @override
  String get repeater_privacyModeSubtitle =>
      'Скриване на име/местоположение в рекламите';

  @override
  String get repeater_advertisementSettings => 'Настройки на рекламите';

  @override
  String get repeater_localAdvertInterval => 'Местен Рекламен Интервал';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes минути';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Интервал на рекламата за наводнения';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours часа';
  }

  @override
  String get repeater_encryptedAdvertInterval => 'Криптиран Рекламен Интервал';

  @override
  String get repeater_dangerZone =>
      'Опасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно Безопасно';

  @override
  String get repeater_rebootRepeater => 'БеРестартирай Репитер';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Рестартирайте ретранслатора.';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Сигурни ли сте, че искате да рестартирате този репитер?';

  @override
  String get repeater_radioChangeTitle =>
      'Да се променят ли радио настройките?';

  @override
  String get repeater_radioChangeBody =>
      'Влизат в сила, когато ретранслаторът се рестартира. След това радиото го достига само със същите настройки.';

  @override
  String get repeater_regenerateIdentityKey =>
      'Генериране на Ключ за Идентичност';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Генериране на нова двойка публичен/частен ключ';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'БеТова ще генерира нова идентичност за репитера. Продължете?';

  @override
  String get repeater_eraseFileSystem => 'Изтрий Файлова Система';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Форматирайте файла на репитера';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'ВНИМАНИЕ: Това ще изтрие всички данни от репетитора. Това не може да бъде отменено!';

  @override
  String get repeater_eraseSerialOnly =>
      'Изтриването е достъпно само през серийния терминал.';

  @override
  String repeater_commandSent(String command) {
    return 'Командата е изпратена: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Грешка при изпращане на командата: $error';
  }

  @override
  String get repeater_confirm => 'БеПотвърди';

  @override
  String get repeater_settingsSaved => 'Настройките са запазени успешно.';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Грешка при запазване на настройките: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Обнови Основни Настройки';

  @override
  String get repeater_refreshRadioSettings =>
      'Обнови настройките на радиопредавателите';

  @override
  String get repeater_refreshTxPower => 'Обнови TX захранване';

  @override
  String get repeater_refreshLocationSettings =>
      'Обнови настройките на местоположението';

  @override
  String get repeater_refreshPacketForwarding => 'Обнови пакетно пренасочване';

  @override
  String get repeater_refreshGuestAccess => 'Обнови достъп за гости';

  @override
  String get repeater_refreshPrivacyMode => 'Обнови Режим на поверителност';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Обнови Настройки на Рекламата';

  @override
  String repeater_refreshed(String label) {
    return '$label е обновено';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Грешка при обновяване на $label';
  }

  @override
  String get repeater_cliTitle => 'Повторител CLI';

  @override
  String get repeater_debugNextCommand => 'Поправи Следваща Команда';

  @override
  String get repeater_commandHelp => 'Помощ';

  @override
  String get repeater_clearHistory => 'Изчисти История';

  @override
  String get repeater_noCommandsSent => 'Няма изпратени команди засега.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Въведете команда по-долу или използвайте бързи команди';

  @override
  String get repeater_enterCommandHint => 'Въведете команда...';

  @override
  String get repeater_previousCommand => 'Предходна команда';

  @override
  String get repeater_nextCommand => 'Следваща команда';

  @override
  String get repeater_enterCommandFirst => 'Въведете първо команда.';

  @override
  String get repeater_cliCommandFrameTitle => 'Рамка за команда CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Грешка: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Получи име';

  @override
  String get repeater_cliQuickGetRadio => 'Получи радио';

  @override
  String get repeater_cliQuickGetTx => 'Получи TX';

  @override
  String get repeater_cliQuickNeighbors => 'Съседи';

  @override
  String get repeater_cliQuickVersion => 'Версия';

  @override
  String get repeater_cliQuickAdvertise => 'Рекламирай';

  @override
  String get repeater_cliQuickClock => 'Часовник';

  @override
  String get repeater_cliQuickClockSync => 'Синхронизация на часовника';

  @override
  String get repeater_cliQuickDiscovery => 'Открий Съседи';

  @override
  String get repeater_cliQuickRepeatOn => 'Включи повторението';

  @override
  String get repeater_cliQuickRepeatOff => 'Изключи повторението';

  @override
  String get repeater_cliHelpAdvert => 'Изпраща рекламен пакет';

  @override
  String get repeater_cliHelpReboot =>
      'Рестартира устройството. (Забележка, може да получите \'Timeout\', което е нормално)';

  @override
  String get repeater_cliHelpClock =>
      'Показва текущото време според часовника на всяко устройство.';

  @override
  String get repeater_cliHelpPassword =>
      'Задава се нова администраторска парола за устройството.';

  @override
  String get repeater_cliHelpVersion =>
      'Показва версията на устройството и датата на компилация на фърмуера.';

  @override
  String get repeater_cliHelpClearStats =>
      'Рестартира различни статистики броячи до нула.';

  @override
  String get repeater_cliHelpSetAf => 'Задава времето на фактора.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Активира или деактивира ролята на репитера за този възел.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Сървър на стаята) Ако е \"включено\", тогава влизането с празен парола ще бъде разрешено, но не може да публикува в стаята (само четене).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Задава максималния брой хопове на входящ пакет за заливване (ако >= max, пакетът не се предава).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Задава праг на интерференцията (в dB). По подразбиране е 14. Задайте на 0, за да деактивирате откриването на интерференция на каналите.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Задава интервала за рестартиране на Автоматичния контролер за усилване. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Активира или деактивира функцията \'двойни ACKs\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Задава интервала на таймера в минути за изпращане на локален (безпроблемен) рекламен пакет. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Задава интервала на таймера в часове за изпращане на пакет с реклама за наводнение. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Задава/обновява паролата на гост. (за повторители, гостите могат да изпращат заявката \"Get Stats\")';

  @override
  String get repeater_cliHelpSetName => 'Задава име на обявата.';

  @override
  String get repeater_cliHelpSetLat =>
      'Задава географска ширина на картата с реклами (в десетими градуси).';

  @override
  String get repeater_cliHelpSetLon =>
      'Задава обхвата на дължина на картата на рекламата. (десетими градуса)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Задава напълно нови радио параметри и ги запазва в предпочитанията. Изисква команда \"рестарт\", за да бъдат приложени.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Зададени (експериментални) основи (трябва да е > 1 за ефект) за прилагане на леко забавяне на получените пакети, базирано на силата на сигнала/резултата. Задайте на 0, за да го деактивирате.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Задава фактор, умножен по времето на въздух за пакет в режим на наводнение и с рандомизирана система за слотове, за да забави предаването му (за да намали вероятността от сблъсъци).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Същото като txdelay, но за прилагане на случайна забавяне при препращането на пакети в директен режим.';

  @override
  String get repeater_cliHelpSetBridgeEnabled =>
      'Активиране/Деактивиране на мост.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Задайте забавяне преди преизпращане на пакети.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Изберете дали мостът ще предава препратени пакети или получени пакети.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Задайте скоростта на предаване за RS232 мостовете.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Задайте тайна за мостовете на EspNow.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Задава персонализиран коефициент за коригиране на отчетеното напрежение на батерията (поддържа се само на избрани дъски).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Задава временни радио параметри за посочения брой минути, връщайки се към оригиналните радио параметри след това. (не се запазва в предпочитанията).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Променя ACL. Премахва съответстващия запис (по префикс на pubkey), ако \"permissions\" е нула. Добавя нов запис, ако pubkey-hex е с пълна дължина и не е в ACL. Актуализира запис, съответстващ на префикса на pubkey. Битовете за разрешения варират според ролята на firmware, но долните 2 бита са: 0 (Гост), 1 (Само четене), 2 (Четене и писане), 3 (Администратор).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Получава тип мост none, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Започва записване на пакети във файловата система.';

  @override
  String get repeater_cliHelpLogStop =>
      'Спира записването на пакети във файловата система.';

  @override
  String get repeater_cliHelpLogErase =>
      'Изтрива логовете от пакета от файловата система.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Показва списък с други възли на репитер, чути чрез нулев хоп реклами. Всяка линия е id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Премахва първия съвпадащ запис (по префикси на pubkey (hex)) от списъка с съседи.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'Забележка: това е специално многокомандно извикване. Всяка следваща команда е име на регион (отстъпен с интервали, за да се покаже йерархията, с минимум един интервал). Завършва се чрез изпращане на празен ред/команда.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Търси регион с даден префикс на име (или \"\" за глобалния обхват). Отговаря с \"-> region-name (parent-name) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Добавя или актуализира дефиниция на регион с дадено име.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Премахва дефиниция на регион с дадено име. (трябва да съвпада точно и да няма подрегиони)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Задава \'Потоп\' разрешение за посочената област. (\'\' за глобалния/стария обхват)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Премахва разрешението \"F\"лоуд за посочената област. (ЗАБЕЛЕЖКА: в момента не се препоръчва да се използва на глобалното/старото ниво!! )';

  @override
  String get repeater_cliHelpRegionHome =>
      'Отговаря с текущия \'home\' регион. (Забележка: не е приложена никъде, запазена за бъдещи нужди).';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Задава \'домашно\' региона.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Запазва списъка/картата с региони в съхранение.';

  @override
  String get repeater_cliHelpGps =>
      'Показва статуса на GPS. Когато GPS е изключен, отговаря само с \"off\", ако е включен отговаря с \"on\", статус, fix, брой на сателити.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Включва/Изключва GPS захранването.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Синхронизира времето на възела с GPS часовника.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Задава координатите на нодата по GPS и запазва предпочитанията.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Предоставя конфигурацията на рекламата за местоположението на възела:\n- none: не включвайте местоположението в рекламите\n- share: споделяйте gps местоположението (от SensorManager)\n- prefs: рекламирайте местоположението, съхранено в предпочитанията';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Задава конфигурация на обявите за местоположение.';

  @override
  String get repeater_cliHelpIntro =>
      'Докоснете команда, за да я поставите в полето, после заменете частите във фигурни скоби. Докоснете бутон get, за да прочетете тази настройка. Това са командите на фърмуер 1.18; по-старият фърмуер може да няма всички.';

  @override
  String get repeater_cliSectionRadio => 'Радио';

  @override
  String get repeater_cliSectionPower => 'Захранване';

  @override
  String get repeater_cliSectionRegions => 'Региони';

  @override
  String get repeater_cliSectionSensors => 'Сензори';

  @override
  String get repeater_cliSectionRoom => 'Сървър на стая';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Изпраща обява, която чуват само радиата в пряк обхват. Повторителите не я предават нататък.';

  @override
  String get repeater_cliHelpClockSync =>
      'Сверява часовника на устройството с часа на телефона ви. Часовникът може да се мести само напред.';

  @override
  String get repeater_cliHelpTime =>
      'Задава часовника на Unix време в секунди. Часовникът може да се мести само напред.';

  @override
  String get repeater_cliHelpBoard =>
      'Показва производителя и модела на платката.';

  @override
  String get repeater_cliHelpGetRole =>
      'Показва ролята на фърмуера, например повторител или сървър на стая.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Показва публичния ключ на устройството.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Връща часовника на май 2024 г. и рестартира. Използвайте я, когато часовникът избързва, после изпълнете clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Изключва устройството, докато не се натисне бутонът му или захранването не се изключи и включи отново. shutdown прави същото.';

  @override
  String get repeater_cliHelpStartOta =>
      'Стартира обновяване на фърмуера по въздуха на платките, които го поддържат. Отговорът казва как да се свържете.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Публикува съобщение в стаята от името на самия сървър на стаята.';

  @override
  String get repeater_cliHelpGetFreq => 'Показва честотата на радиото в MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Задава мощността на предаване на LoRa в dBm. Влиза в сила веднага.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Задава каква част от времето радиото може да предава, в проценти. Това е коефициентът за време в ефир, но в други единици.';

  @override
  String get repeater_cliHelpSetCad =>
      'Включва или изключва откриването на активност в канала: преди да предава, радиото слуша за други LoRa сигнали.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Включва или изключва усиленото приемане при радиата, които го имат.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Само за радиа LR2021: слуша и до три допълнителни фактора на разпространение.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Задава данните за собственика, които устройството дава при запитване заедно с името и версията си. Използвайте | за нов ред.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Като flood.max, но за пакети до цялата мрежа, изпратени без регион.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Като flood.max, но за обяви. По подразбиране е 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Задава колко строго повторителят отхвърля пакети до цялата мрежа, които се въртят в кръг. По подразбиране е minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Задава колко байта добавя всеки скок към пътя на пакета: 0 за 1 байт, 1 за 2 байта, 2 за 3 байта.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Заменя идентичността на устройството с този частен ключ. Рестартирайте, за да се приложи. Старата идентичност се губи, освен ако не сте запазили ключа ѝ.';

  @override
  String get repeater_cliHelpPower =>
      'Показва напрежението на батерията и дали е свързано USB, слънчево или друго външно захранване.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Показва дали енергоспестяването е включено.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Включва или изключва енергоспестяването. Платките nRF52 започват да пестят веднага, платките ESP32 — след 2 минути.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Показва дали платката има управление на захранването.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Показва дали устройството работи на външно захранване или на батерията си.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Показва защо устройството е стартирало последния път и защо се е изключило последния път.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Показва напрежението на батерията при последното стартиране на устройството.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Показва версията на зареждащата програма (bootloader) при платките nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Моли повторителите наблизо да отговорят, за да се попълни списъкът със съседи.';

  @override
  String get repeater_cliHelpRegions =>
      'Показва регионите и в кои е разрешено изпращане до цялата мрежа (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Добавя региони с една команда: всяко име застава под предишното. Напишете name|parent, за да поставите следващото име под този родител.';

  @override
  String get repeater_cliHelpRegionList =>
      'Показва регионите, в които изпращането до цялата мрежа е разрешено (allowed) или забранено (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Показва региона по подразбиране — този, в който излизат собствените пакети до цялата мрежа на това устройство.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Задава региона по подразбиране или <null> за никакъв. Ново име се добавя като регион. Запазва се веднага.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Показва подробности за GPS за откриване на проблеми.';

  @override
  String get repeater_cliHelpSensorList =>
      'Показва настройките на сензорите на платката. Добавете число, за да започнете по-надолу в списъка.';

  @override
  String get repeater_cliHelpSensorGet => 'Показва една настройка на сензор.';

  @override
  String get repeater_cliHelpSensorSet => 'Променя една настройка на сензор.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Задава Wi-Fi канала за мостовете ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Списък с команди';

  @override
  String get repeater_commandsListNote =>
      'ЗАБЕЛЕЖКА: за различните команди \"set ...\", също така съществува команда \"get ...\".';

  @override
  String get repeater_general => 'Общо';

  @override
  String get repeater_settingsCategory => 'Настройки';

  @override
  String get repeater_bridge => 'Мост';

  @override
  String get repeater_logging => 'Логване';

  @override
  String get repeater_neighborsRepeaterOnly => 'Съседи (Само за повтаряне)';

  @override
  String get repeater_regionNote =>
      'Регионните команди са въведени, за да управляват дефинициите и разрешенията на регионите.';

  @override
  String get repeater_gpsManagement => 'Управление на GPS';

  @override
  String get repeater_gpsNote =>
      'GPS командата е въведена, за да управлява теми, свързани с местоположението.';

  @override
  String get telemetry_requestTimeout => 'Заявката за телеметрия е прекъсната.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Грешка при зареждане на телеметрията: $error';
  }

  @override
  String get telemetry_noData => 'Няма налични данни за телеметрията.';

  @override
  String telemetry_updated(String time) {
    return 'Обновен $time';
  }

  @override
  String get telemetry_thisRepeater => 'Този ретранслатор';

  @override
  String telemetry_sensor(int channel) {
    return 'Датчик $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Влажност';

  @override
  String get telemetry_pressureLabel => 'Налягане';

  @override
  String get telemetry_lightLabel => 'Светлина';

  @override
  String get telemetry_batteryLabel => 'Батерия';

  @override
  String get telemetry_voltageLabel => 'Напрежение';

  @override
  String get telemetry_mcuTemperatureLabel => 'Температура на MCU';

  @override
  String get telemetry_temperatureLabel => 'Температура';

  @override
  String get telemetry_currentLabel => 'Текущо';

  @override
  String telemetry_voltageValue(String volts) {
    return '${volts}V';
  }

  @override
  String telemetry_currentValue(String amps) {
    return '${amps}A';
  }

  @override
  String telemetry_temperatureValue(String celsius, String fahrenheit) {
    return '$celsius°C / $fahrenheit°F';
  }

  @override
  String get neighbors_receivedData => 'Получени данни за съседи';

  @override
  String get neighbors_requestTimedOut => 'Съседите поискат изтичане на време.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Грешка при зареждане на съседи: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Повторители Съседи';

  @override
  String get neighbors_noData => 'Няма налични данни за съседи.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Неизвестна $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Слушано преди $time.';
  }

  @override
  String get channelPath_title => 'Пътеки пъзел';

  @override
  String get channelPath_viewMap => 'Преглед на картата';

  @override
  String get channelPath_otherObservedPaths => 'Други Наблюдавани Пътища';

  @override
  String get channelPath_repeaterHops => 'Повтарящи се скокове';

  @override
  String get channelPath_noHopDetails =>
      'Детайлите за пакета не са предоставени.';

  @override
  String get channelPath_messageDetails => 'Подробности на съобщението';

  @override
  String get channelPath_senderLabel => 'Изпращач';

  @override
  String get channelPath_timeLabel => 'Време';

  @override
  String get channelPath_repeatsLabel => 'Повтаря';

  @override
  String channelPath_pathLabel(int index) {
    return 'Път $index';
  }

  @override
  String get channelPath_observedLabel => 'Наблюдавано';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Наблюдаван път $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Няма данни за местоположение.';

  @override
  String get channelPath_unknownPath => 'Неизвестно';

  @override
  String get channelPath_floodPath => 'Поливане';

  @override
  String get channelPath_directPath => 'Директно';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'Остават $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Твърде дълго за MeshTrax: ще отиде като стандартно съобщение';

  @override
  String get chat_standardMode => 'Стандартно';

  @override
  String get chat_switchToStandard =>
      'Изпращай стандартни съобщения на този контакт';

  @override
  String get chat_switchToMeshTrax =>
      'Изпращай съобщения MeshTrax на този контакт';

  @override
  String get chat_sentStandard => 'Стандартно съобщение';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Получено по пътя, оставаше: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 от $total скокове';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed от $total скокове';
  }

  @override
  String get channelPath_mapTitle => 'Карта на пътя';

  @override
  String get channelPath_noRepeaterLocations =>
      'Няма налични местоположения на повторителите за този път.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Път $index (Основен)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Пътекино';

  @override
  String get channelPath_observedPathHeader => 'Наблюдаван път';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Няма налични детайли за този пакет.';

  @override
  String get channelPath_unknownRepeater => 'Неизвестен повторител';

  @override
  String get community_title => 'Общност';

  @override
  String get community_create => 'Създай общност';

  @override
  String get community_createDesc =>
      'Създайте нова общност и я споделете чрез QR код.';

  @override
  String get community_join => 'Присъедини се';

  @override
  String get community_joinTitle => 'Присъедини се към общността';

  @override
  String community_joinConfirmation(String name) {
    return 'Искате ли да се присъедините към общността \"$name\"?';
  }

  @override
  String get community_scanQr => 'Сканирайте QR кода на общността';

  @override
  String get community_scanInstructions =>
      'Насочете камерата към QR код на общността';

  @override
  String get community_showQr => 'Покажи QR код';

  @override
  String get community_publicChannel => 'Обществено общност';

  @override
  String get community_hashtagChannel => 'Хаштаг на общността';

  @override
  String get community_name => 'Име на общността';

  @override
  String get community_enterName => 'Въведете име на общността';

  @override
  String community_created(String name) {
    return 'Общността \"$name\" е създадена';
  }

  @override
  String community_joined(String name) {
    return 'Присъединено общност \"$name\"';
  }

  @override
  String get community_qrTitle => 'Споделяне в общността';

  @override
  String community_qrInstructions(String name) {
    return 'Сканирайте този QR код, за да се присъедините към $name.';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Хаштаг каналите на общността са достъпни само за членове на общността';

  @override
  String get community_invalidQrCode => 'Невалиден QR код на общността';

  @override
  String get community_alreadyMember => 'Вече съм член';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Вие вече сте член на \"$name\".';
  }

  @override
  String get community_addPublicChannel => 'Добави публичен общностен канал';

  @override
  String get community_addPublicChannelHint =>
      'Автоматично добавете публичния канал за тази общност.';

  @override
  String get community_noCommunities => 'Няма присъединени общности още.';

  @override
  String get community_scanOrCreate =>
      'Сканирайте QR код или създайте общност, за да започнете.';

  @override
  String get community_manageCommunities => 'Управление на общности';

  @override
  String get community_delete => 'Напусни общността';

  @override
  String community_deleteConfirm(String name) {
    return 'Напускате \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Това ще изтрие също $count канал(а) и техните съобщения.';
  }

  @override
  String community_deleted(String name) {
    return 'Остави общността \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Регенерейрай секрет';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Регенерация на секретния ключ за \"$name\"? Всички членове ще трябва да сканират новия QR код, за да продължат комуникацията.';
  }

  @override
  String get community_regenerate => 'Регенерация';

  @override
  String community_secretRegenerated(String name) {
    return 'Секретно презареждане за \"$name\"';
  }

  @override
  String get community_updateSecret => 'Актуализирай тайна';

  @override
  String community_secretUpdated(String name) {
    return 'Секретно обновено за \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Сканьорвайте новия QR код, за да актуализирате секрета за \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Добави общностен хаштаг';

  @override
  String get community_addHashtagChannelDesc =>
      'Добавете хаштаг канал за тази общност';

  @override
  String get community_selectCommunity => 'Изберете общност';

  @override
  String get community_regularHashtag => 'Обикновен хаштаг';

  @override
  String get community_regularHashtagDesc =>
      'Общ хаштаг (всеки може да се присъедини)';

  @override
  String get community_communityHashtag => 'Общностен хаштаг';

  @override
  String get community_communityHashtagDesc => 'Само за членове на общността';

  @override
  String community_forCommunity(String name) {
    return 'За $name';
  }

  @override
  String get listFilter_tooltip => 'Филтрирайте и сортирайте';

  @override
  String get listFilter_sortBy => 'Сортирай по';

  @override
  String get listFilter_latestMessages => 'Последни съобщения';

  @override
  String get listFilter_heardRecently => 'Слушано е наскоро';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Филтри';

  @override
  String get listFilter_source => 'Източник';

  @override
  String get listFilter_saved => 'Запазени';

  @override
  String get listFilter_discovered => 'Открити';

  @override
  String get listFilter_all => 'Всички';

  @override
  String get listFilter_favorites => 'Любими';

  @override
  String get listFilter_addToFavorites => 'Добави към любими';

  @override
  String get listFilter_removeFromFavorites => 'Премахване от списъка с любими';

  @override
  String get listFilter_users => 'Потребители';

  @override
  String get listFilter_repeaters => 'Повторители';

  @override
  String get listFilter_roomServers => 'Сървъри на стая';

  @override
  String get listFilter_unreadOnly => 'Само непрочетените';

  @override
  String get listFilter_newGroup => 'Нова група';

  @override
  String get pathTrace_you => 'Вие';

  @override
  String get pathTrace_failed => 'Пътят за проследяване не успя.';

  @override
  String get pathTrace_notAvailable => 'Пътека за проследяване не е достъпна.';

  @override
  String get pathTrace_refreshTooltip => 'Обнови Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Един или повече от хмелите липсва местоположение!';

  @override
  String get pathTrace_clearTooltip => 'Изчисти пътя';

  @override
  String get pathTrace_tapDestination =>
      'Докоснете повторителя, до който искате да стигнете.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder избра пътя. Докоснете „Трасирай“, за да го изпробвате.';

  @override
  String get pathTrace_pickWay =>
      'Докосвайте или въвеждайте повторителите по ред.';

  @override
  String get pathTrace_pickNext =>
      'Докоснете или въведете следващия повторител, или докоснете „Трасирай“.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder още не знае път до $name. Докосвайте или въвеждайте повторителите по ред.';
  }

  @override
  String get pathTrace_to => 'До';

  @override
  String get pathTrace_out => 'Натам';

  @override
  String get pathTrace_back => 'Обратно';

  @override
  String get pathTrace_backIsGuess =>
      'Обратно по същия път: още не е известен път обратно.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Път $n на Pathfinder';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% вероятност';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Натам по път $n от $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Обратно по път $n от $count';
  }

  @override
  String get pathTrace_otherWays => 'Други пътища';

  @override
  String get pathTrace_trace => 'Трасирай';

  @override
  String get pathTrace_chooseMyself => 'Ръчен избор на пътя';

  @override
  String get pathTrace_letPathfinder => 'Нека Pathfinder избере';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder още не знае път до $name.';
  }

  @override
  String customPath_to(String name) {
    return 'До $name';
  }

  @override
  String customPath_full(int n) {
    return 'Пътят може да има най-много $n повторителя.';
  }

  @override
  String get repeaterBox_label => 'Добави по код или име';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Всеки код е от $chars знака.';
  }

  @override
  String get repeaterBox_noSuchName => 'Няма повторител с това име.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Никой контакт няма $code. + го добавя въпреки това.';
  }

  @override
  String get pathTrace_backSameWay => 'Връщане по същия път';

  @override
  String get pathTrace_levelStrong => 'Силен';

  @override
  String get pathTrace_levelGood => 'Добър';

  @override
  String get pathTrace_levelFair => 'Среден';

  @override
  String get pathTrace_levelWeak => 'Слаб';

  @override
  String get pathTrace_levelVeryWeak => 'Лош';

  @override
  String get pathTrace_waiting => 'Изпратено. Чакаме да се върне.';

  @override
  String get pathTrace_notSent => 'Не е изпратено';

  @override
  String get pathTrace_showOnMap => 'Покажи на картата';

  @override
  String get repeaterPing_pinging => 'Пингване…';

  @override
  String get repeaterPing_again => 'Пингни отново';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Трасирането изисква 1- или 2-байтови кодове на повторители. Този път е записан с $width-байтови кодове.';
  }

  @override
  String get pathTrace_notSentRefused => 'Радиото не прие трасирането.';

  @override
  String get pathTrace_notSentOffline => 'Няма връзка с радиото.';

  @override
  String get pathTrace_tracing => 'Трасиране…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Опит $n от $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Нов опит';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Още няма отговор. Всеки повторител изпраща трасирането само веднъж, затова то се губи, ако ефирът е зает за миг.';

  @override
  String get pathTrace_reached => 'Достигнато';

  @override
  String get pathTrace_noAnswer => 'Няма отговор';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds с · от първия опит';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds с · опит $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Върна се, след като опитите бяха прекратени.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n опита',
      one: '1 опит',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Натам и обратно.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Най-слабото звено е от $from до $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Трасирането не се върна.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Трасирането не се върна и по следващия най-добър път на Pathfinder.';

  @override
  String get pathTrace_again => 'Трасирай отново';

  @override
  String get pathTrace_changeWay => 'Промени пътя';

  @override
  String get contacts_pathTrace => 'Пътен проследяване';

  @override
  String get contacts_ping => 'Пинг';

  @override
  String get contacts_showOnMap => 'Покажи на картата';

  @override
  String get contacts_repeaterPathTrace => 'Трасировка до повторител';

  @override
  String get contacts_repeaterPing => 'Пингване на повторителя';

  @override
  String get contacts_roomPathTrace => 'Трасиране на път до съ';

  @override
  String get contacts_roomPing => 'Ping на сървъра на стаята';

  @override
  String get contacts_chatTraceRoute => 'Трасиране на път';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Проследи маршрут към $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Клипборда е празна.';

  @override
  String get contacts_invalidAdvertFormat => 'Невалидни данни за контакт';

  @override
  String get contacts_contactImported => 'Контактът е импортиран.';

  @override
  String get contacts_contactImportFailed =>
      'Контактът не е успешно импортиран.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name вече е в контактите ви.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Реклама без скок';

  @override
  String get contacts_floodAdvert => 'Потопна реклама';

  @override
  String get contacts_copyAdvertToClipboard => 'Копирай обявата в клипборда';

  @override
  String get contacts_addContactFromClipboard => 'Добави контакт от клипборда';

  @override
  String get contacts_ShareContactZeroHop => 'Сподели контакт чрез обява';

  @override
  String get contacts_shareByAdvertFailed =>
      'Радиото не можа да сподели този контакт. Първо трябва да чуе обявата му.';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Изпратен контакт по обява.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Неуспешно изпращане на контакт.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Копирането на обявата в клипборда не успя.';

  @override
  String get contacts_addContact => 'Добави контакт';

  @override
  String get notification_activityTitle => 'Активност на MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'съобщения',
      one: 'съобщение',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'съобщения в канали',
      one: 'съобщение в канал',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'нови възли',
      one: 'нов възел',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Открит нов $contactType';
  }

  @override
  String get notification_receivedNewMessage => 'Получено ново съобщение';

  @override
  String get settings_gpxExportRepeaters =>
      'Експортиране на повтарящи се устройства / сървър на стаята до GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Изпраща повторители / roomserver с местоположение в GPX файл.';

  @override
  String get settings_gpxExportContacts => 'Експортирай спътници към GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Експортира спътници с местоположение в GPX файл.';

  @override
  String get settings_gpxExportAll => 'Експортирай всички контакти в GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Експортира всички контакти с местоположение в файл GPX.';

  @override
  String get settings_gpxExportSuccess => 'Успешно изlexport на файл GPX.';

  @override
  String get settings_gpxExportNoContacts => 'Няма контакти за изlexport.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Не е поддържан на вашето устройство/ОС';

  @override
  String get settings_gpxExportError => 'Възникна грешка при изнасяне.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Местоположения на повторител и сървър на стаята';

  @override
  String get settings_gpxExportChat => 'Местоположения на спътници';

  @override
  String get settings_gpxExportAllContacts =>
      'Местоположения на всички контакти';

  @override
  String get settings_gpxExportShareText =>
      'Картинни данни изнесени от MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax износ на данни за карта в формат GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Близки повтарящи се устройства';

  @override
  String get channelLoad_title => 'Натоварване на канала при това радио';

  @override
  String get channelLoad_measuring => 'Измерване, около 2 минути...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% заето · $errors% грешки';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get nearbyHelp_tooltip => 'За този списък';

  @override
  String get nearbyHelp_intro =>
      'Повторителите, които радиото ви чува директно, и кои от тях могат да ви чуят. Съобщенията ви влизат в мрежата през един от тях.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Моли всеки повторител в обхват да отговори. Отговорилите ви чуват в момента. Повторителят отговаря най-много 4 пъти на 2 минути.';

  @override
  String get nearbyHelp_listHead => 'Списъкът';

  @override
  String get nearbyHelp_answered => 'Отговори на последния Discover: чува ви.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Отговори на по-ранен Discover, но не на последния.';

  @override
  String get nearbyHelp_heardOnly =>
      'Само чут: радиото ви го чува, но той не е отговорил.';

  @override
  String get nearbyHelp_shared =>
      'Чут по кратък код, общ за няколко контакта. Името в курсив е най-близкият от тях. Докоснете реда, за да ги видите всички.';

  @override
  String get nearbyHelp_location => 'Местоположението му е известно.';

  @override
  String get nearbyHelp_regions =>
      'Регионите, които предава, поискани след Discover, който стартирате.';

  @override
  String get nearbyHelp_up =>
      'Нагоре: колко добре ви е чул. SNR в dB, по-високото е по-добре.';

  @override
  String get nearbyHelp_down =>
      'Надолу: колко добре го чувате. SNR в dB, по-високото е по-добре.';

  @override
  String get nearbyHelp_tap => 'Докоснете повторител, за да влезете в него.';

  @override
  String get channelLoad_helpTitle => 'Натоварване на канала';

  @override
  String get channelLoad_helpBusy =>
      '„Заето“ е каква част от времето това радио чува канала зает.';

  @override
  String get channelLoad_helpTick =>
      'Лентата показва последните 5 минути. Чертичката през нея показва последния час.';

  @override
  String get channelLoad_helpLimit =>
      'Радиата в mesh мрежата не се редуват, затова пакетите започват да се сблъскват много преди каналът да е пълен. Над 25% мрежата се забавя. Над 40% много съобщения се губят.';

  @override
  String get channelLoad_helpErrors =>
      'Грешките са пакети, които това радио е чуло, но не е могло да прочете, най-често заради сблъсъци или слаб сигнал.';

  @override
  String get channelLoad_helpHere =>
      'Всичко това е картината от вашето радио, там където е сега. Мястото има значение: преместете го и списъкът и натоварването се променят. Повторител на хълм чува повече от мрежата и може да е много по-натоварен.';

  @override
  String get snrIndicator_lastSeen => 'Последно видян';

  @override
  String get contactsSettings_title => 'Настройки на контактите';

  @override
  String get contactsSettings_autoAddTitle => 'Автоматично откриване';

  @override
  String get contactsSettings_otherTitle =>
      'Други настройки свързани с контакти';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Автоматично добавяне на потребители';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Позволи на спътника да добавя автоматично откритите потребители.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Автоматично добавяне на повтарящи се елементи';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Позволи на спътника да добавя автоматично откритите повтарящи се устройства.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Автоматично добавяне на сървъри на стаите';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Позволи на спътника да добавя автоматично откритите сървъри на стаите.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Автоматично добавяне на датчици';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Позволи на спътника да добавя автоматично откритите датчици.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Премахни най-старото';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Когато списъкът с контакти е пълен, най-старият неключов контакт ще бъде заменен.';

  @override
  String get discoveredContacts_Title => 'Открити контакти';

  @override
  String get discoveredContacts_noMatching => 'Няма съвпадащи контакти';

  @override
  String get listFilter_searchHint => 'Търсене...';

  @override
  String get discoveredContacts_searchHint => 'Търсене на открити контакти';

  @override
  String get discoveredContacts_contactAdded => 'Контакт добавен';

  @override
  String get discoveredContacts_addContact => 'Добави контакт';

  @override
  String get discoveredContacts_deleteContact => 'Изтрий контакт';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Изтриване на открити контакти';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Сигурни ли сте, че искате да изтриете всички открити контакти?';

  @override
  String get chat_sendCooldown =>
      'Моля, изчакайте малко, преди да изпратите отново.';

  @override
  String get chat_notConnected =>
      'Няма връзка с радио. Съобщението не е изпратено.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Преминете към най-старата непочетена статия';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Когато отворите чат с непрочетени съобщения, плъзнете надолу, за да видите първото непрочетено съобщение, вместо най-новото.';

  @override
  String get appSettings_languageHu => 'Унгарски';

  @override
  String get appSettings_languageJa => 'Японски';

  @override
  String get appSettings_languageKo => 'Корейски';

  @override
  String get radioStats_screenTitle =>
      'Статистически данни за радиопредаванията';

  @override
  String get radioStats_notConnected =>
      'Свържете се с устройство, за да видите статистически данни за радиопредаване.';

  @override
  String get radioStats_firmwareTooOld =>
      'Статистиката на радиостанцията изисква съвместимо софтуерно решение версия 8 или по-нова.';

  @override
  String get radioStats_waiting => 'Изчакване на данни…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Ниво на шума: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Последен RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Последна стойност на SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Време на въздух (общо): $seconds секунди';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Общо време на използване на RX (в секунди): $seconds с';
  }

  @override
  String get radioStats_chartCaption =>
      'Ниво на шума (dBm) за последните измервания.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Ниво на шума: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Извличане на данни за радиото…';

  @override
  String get radioStats_settingsTile => 'Статистически данни за радиостанции';

  @override
  String get radioStats_settingsSubtitle =>
      'Ниво на шума, RSSI, SNR и време на пренос';

  @override
  String get translation_title => 'Превод';

  @override
  String get translation_enableTitle => 'Активирайте превода';

  @override
  String get translation_enableSubtitle =>
      'Превеждайте входящите съобщения и позволявайте предварително превеждане преди изпращане.';

  @override
  String get translation_composerTitle => 'Преведете преди да изпратите';

  @override
  String get translation_composerSubtitle =>
      'Контролира началния статус на иконата за превод, създадена от композитора.';

  @override
  String get translation_targetLanguage => 'Целеви език';

  @override
  String get translation_useAppLanguage => 'Използвайте езика на приложението';

  @override
  String get translation_downloadedModelLabel => 'Изтегнат модел';

  @override
  String get translation_presetModelLabel =>
      'Предварително конфигуриран модел от Hugging Face';

  @override
  String get translation_manualUrlLabel => 'URL на ръководството';

  @override
  String get translation_downloadModel => 'Изтеглете модела';

  @override
  String get translation_downloading => 'Изтегляне...';

  @override
  String get translation_working => 'Работа...';

  @override
  String get translation_stop => 'Спрете';

  @override
  String get translation_mergingChunks =>
      'Съединяване на изтеглените части в един файл...';

  @override
  String get translation_downloadedModels => 'Изтеглени модели';

  @override
  String get translation_deleteModel => 'Изтриване на модела';

  @override
  String get translation_modelDownloaded => 'Моделът за превод е изтеглен.';

  @override
  String get translation_downloadStopped => 'Изтеглянето беше прекъснато.';

  @override
  String translation_downloadFailed(String error) {
    return 'Не успях да изтегля: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Въведете първо URL адрес на модела.';

  @override
  String get scanner_linuxPairingShowPin => 'Покажи PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Скриване на PIN кода';

  @override
  String get scanner_linuxPairingPinTitle => 'PIN за съвпадение чрез Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Въведете PIN кода за $deviceName (оставете празно, ако няма такъв).';
  }

  @override
  String get translation_messageTranslation => 'Превод на съобщението';

  @override
  String get translation_translateBeforeSending =>
      'Преведете преди да изпратите';

  @override
  String get translation_composerEnabledHint =>
      'Съобщенията ще бъдат преведени, преди да бъдат изпратени.';

  @override
  String get translation_composerDisabledHint =>
      'Изпращайте съобщения на оригиналния въведен език.';

  @override
  String translation_translateTo(String language) {
    return 'Превеждане на $language';
  }

  @override
  String get translation_translationOptions => 'Опции за превод';

  @override
  String get translation_systemLanguage => 'Език на системата';

  @override
  String get routing_title => 'Маршрутизация';

  @override
  String routing_route(String route) {
    return 'Запазен път: $route';
  }

  @override
  String get routing_noRoute =>
      'още няма — следващото съобщение ще отиде до цялата мрежа и ще намери път';

  @override
  String get routing_noRoutePathfinder => 'още няма';

  @override
  String get routing_auto => 'Автоматично';

  @override
  String get routing_autoSubtitle =>
      'Използва пътя, запазен в радиото. Препоръчително.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder е включен: първо опитва научените маршрути';

  @override
  String get routing_flood => 'Винаги до цялата мрежа';

  @override
  String get routing_floodSubtitle => 'Всяко съобщение отива до цялата мрежа';

  @override
  String get routing_custom => 'Собствен път';

  @override
  String get routing_customSubtitle => 'Изберете повторителите сами';

  @override
  String get routing_forget => 'Нулирай пътя';

  @override
  String get routing_forgetDone =>
      'Пътят е нулиран. Следващото съобщение ще отиде до цялата мрежа и ще намери нов.';

  @override
  String get routing_forgetDonePathfinder => 'Пътят е нулиран.';

  @override
  String get routing_pathfinder => 'Какво знае Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Повторители, които чуват вас и тях, и научени маршрути натам и обратно';

  @override
  String get path_direct => 'Директно — без повторители';

  @override
  String get path_directSubtitle => 'Само ако контактът чува самото това радио';

  @override
  String get chat_kindFlood => 'до цялата мрежа';

  @override
  String get chat_kindDirect => 'директно';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'скока',
      one: 'скок',
    );
    return 'маршрут ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'На опашка';

  @override
  String get chat_channelNoSign => 'Изпратено · няма знак кой го е получил';

  @override
  String chat_sentByItsClock(String time) {
    return 'изпратено $time по часовника на подателя';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'Радиото на $name изпраща кратки кодове на повторители (1 байт). Pathfinder не може да научи маршрути до този контакт, докато радиото му не започне да използва 2-байтови кодове.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Изпращане · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Нов опит · $kind · опит $attempt от $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Получено · $kind · $secs с';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Получено при опит $attempt · $kind · $secs с';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Получено със закъснение · $kind · $secs с';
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
      other: 'опита',
      one: 'опит',
    );
    return 'Неуспешно след $attempts $_temp0 · докоснете, за да изпратите отново';
  }

  @override
  String get chat_statusFailedShort =>
      'Неуспешно · докоснете, за да изпратите отново';

  @override
  String get chat_resending => 'Повторно изпращане';

  @override
  String get pathfinderHelp_title => 'Какво прави Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'Радиото ви помни по един маршрут до всеки контакт. Когато съобщение по този маршрут не стигне, MeshTrax вместо това го изпраща до цялата мрежа. Pathfinder слуша всичко, което радиото чува: обявите на повторителите, разговорите в каналите, съобщенията на други хора. От това изгражда карта: кои повторители се чуват помежду си, кои чуват вас и кои чуват всеки от контактите ви.';

  @override
  String get pathfinderHelp_how =>
      'Когато изпращате съобщение, Pathfinder първо опитва най-добрия си маршрут, после следващия и само в краен случай изпраща до цялата мрежа. Кехлибарена икона на път отбелязва съобщение, изпратено по маршрут на Pathfinder.';

  @override
  String get pathfinderHelp_learning =>
      'Нужно му е време. Новата карта още не знае нищо, затова в началото съобщенията ви се изпращат до цялата мрежа, докато не научи маршрут. След няколко часа слушане на едно място започва да предлага маршрути и научава повече от всяка доставка или неуспех. Не очаквайте много от него през първия ден, нито всеки път, когато отидете на ново място.';

  @override
  String get pathfinderHelp_discover =>
      'Когато не е сигурен кои повторители ви чуват тук, Pathfinder изпраща една кратка заявка Discover (най-много веднъж на 10 минути и само след неуспешно изпращане), а при радио с GPS запомня на този телефон кои повторители са ви чули във всяка зона от около 500 м — никога точното ви местоположение.';

  @override
  String get pathfinderHelp_off =>
      'Ако изключите Pathfinder, радиото ще избира маршрутите точно както преди.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Не показвай повече';

  @override
  String get pathfinderHelp_ok => 'Добре';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Научава маршрути от всичко, което радиото чува, и при изпращане на лично съобщение първо опитва най-добрите. Кехлибарена икона на път отбелязва съобщение, изпратено по маршрут на Pathfinder.';

  @override
  String get map_routeAndTrace => 'Маршрут и трасиране';

  @override
  String get map_pathfinderTrace => 'Трасиране натам и обратно';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Натам по най-добрия маршрут на Pathfinder, обратно по най-добрия му обратен маршрут';

  @override
  String get map_routeBackMirrored =>
      'Още няма известен обратен маршрут — връщане по същия път';

  @override
  String get map_traceHelpTitle => 'Бутони за трасиране на път';

  @override
  String get map_traceHelpCustom => 'Въведете или изберете повторителите сами.';

  @override
  String get map_traceHelpRun =>
      'Изпраща трасиране в една посока през докоснатите повторители.';

  @override
  String get map_traceHelpThereAndBack => 'Натам и обратно';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Изпраща трасирането натам, после обратно през същите повторители в обратен ред.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder избира най-добрия маршрут през последните два докоснати повторителя и най-добрия маршрут обратно до вас. Резултатът показва на Pathfinder кои връзки наистина работят. Трябва да докоснете два повторителя.';

  @override
  String get map_traceHelpRemoveLast =>
      'Премахва последния повторител от пътя.';

  @override
  String get map_traceHelpCancel =>
      'Спира изграждането на трасирането. Показва се, преди да е докоснат повторител.';

  @override
  String get chat_resendingByRoute =>
      'Повторно изпращане по зададения от вас маршрут';

  @override
  String get room_mute => 'Заглушаване на стаята';

  @override
  String get room_unmute => 'Включване на звука за стаята';

  @override
  String get room_roleAdmin => 'админ';

  @override
  String get room_roleMember => 'член';

  @override
  String get room_roleReadOnly => 'само четене';

  @override
  String room_clockOff(int minutes) {
    return 'Часовникът на стаята се разминава с около $minutes мин — часовете на съобщенията може да са грешни';
  }

  @override
  String get room_fixClock => 'Поправи часовника';

  @override
  String get room_clockSyncSent =>
      'Синхронизацията на часовника е изпратена към стаята';

  @override
  String get room_readOnlyNotice =>
      'Само четене: стаята не прие паролата ви, съобщенията ви няма да стигнат до другите членове.';

  @override
  String get room_postAnnouncement => 'Публикуване на обявление';

  @override
  String get room_postAnnouncementSubtitle =>
      'Изпрати съобщение от името на стаята до всички членове';

  @override
  String get room_announcementSent => 'Обявлението е публикувано';

  @override
  String get room_announcementFailed =>
      'Публикуването на обявлението се провали';

  @override
  String get room_users => 'Потребители на стаята';

  @override
  String get room_usersSubtitle => 'Преглед на админите и задаване на роли';

  @override
  String get room_usersAdminsNote =>
      'Стаята показва само своите админи. Членовете с паролата на стаята не се показват.';

  @override
  String get room_usersLoadFailed => 'Списъкът с админи не можа да се зареди';

  @override
  String get room_setUserRole => 'Задай роля';

  @override
  String get room_removeAccess => 'Премахни достъпа';

  @override
  String get room_removeOnlyUnknown =>
      'Този потребител не е в контактите ви — може само да бъде премахнат, не променен.';

  @override
  String get room_roleUpdated => 'Ролята е обновена';

  @override
  String get room_roleUpdateFailed => 'Смяната на ролята се провали';

  @override
  String get room_postsStored => 'Съхранени съобщения';

  @override
  String get room_postsDelivered => 'Доставени съобщения';

  @override
  String get room_reloadPosts => 'Презареди последните съобщения';

  @override
  String get room_reloadPostsExplain =>
      'Иска от стаята да изпрати отново последните съобщения (пази до 32). Ще бъдете помолени за паролата на стаята. Наличните съобщения се запазват.';

  @override
  String get room_reloadFailed => 'Стаята не можа да бъде нулирана на радиото';

  @override
  String get companionCli_title => 'Команден ред';

  @override
  String get companionCli_settingsSubtitle => 'Текстови команди за това радио';

  @override
  String get companionCli_rebooting => 'Рестартиране на радиото…';

  @override
  String get companionCli_cancelled => 'Отказано';

  @override
  String get companionCli_poweringOff => 'Изключване на радиото…';

  @override
  String get companionCli_noReply =>
      'Няма отговор от радиото. Опитайте отново.';

  @override
  String get companionCli_powerOffTitle => 'Да се изключи ли радиото?';

  @override
  String get companionCli_powerOffBody =>
      'Ще остане изключено, докато не натиснете бутона му или не го включите към захранване.';

  @override
  String get companionCli_powerOff => 'Изключи';

  @override
  String get companionCli_quickBoard => 'Платка';

  @override
  String get companionCli_quickWifiStatus => 'Състояние на Wi‑Fi';

  @override
  String get companionCli_quickWifiAddress => 'Адрес в Wi‑Fi';

  @override
  String get companionCli_helpBoard =>
      'Показва производителя и модела на платката.';

  @override
  String get companionCli_helpReboot => 'Рестартира радиото.';

  @override
  String get companionCli_helpPowerOff => 'Изключва радиото.';

  @override
  String get companionCli_helpSetPin =>
      'Задава PIN за сдвояване чрез Bluetooth. Влиза в сила след рестарт.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Задава часовете, добавяни към UTC, за часовника на собствения екран на радиото (от -12 до +14).';

  @override
  String get companionCli_helpSetTx =>
      'Задава мощността на предаване в dBm. Влиза в сила веднага.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Задава прага на смущенията в dB. 0 изключва откриването на смущения.';

  @override
  String get companionCli_helpSetCad =>
      'Слуша за други радиа преди изпращане (откриване на активност в канала).';

  @override
  String get companionCli_helpSetRxGain => 'Усилено приемане при радиа SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Байтове на повторител в маршрута: 0 = 1 байт, 1 = 2 байта, 2 = 3 байта.';

  @override
  String get companionCli_helpWifiStatus =>
      'Показва дали радиото е свързано към Wi‑Fi мрежата.';

  @override
  String get companionCli_helpWifiIp =>
      'Показва адреса на радиото в Wi‑Fi мрежата.';

  @override
  String get companionCli_helpWifiSsid =>
      'Задава името на Wi‑Fi мрежата. Влиза в сила след рестарт.';

  @override
  String get companionCli_helpWifiPwd =>
      'Задава паролата за Wi‑Fi. Влиза в сила след рестарт.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Включва (1) или изключва (0) Wi‑Fi. Влиза в сила след рестарт.';

  @override
  String get companionCli_helpWifiClear =>
      'Забравя Wi‑Fi мрежата. Влиза в сила след рестарт.';

  @override
  String get companionCli_remoteNoReply =>
      'Няма отговор. Другото радио трябва да има фърмуер 1.18 или по-нов и да ви позволява да използвате командния му ред.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Изпратено. Радиото не отговаря на рестарт или изключване.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name опита да използва командния ред на радиото ви: „$command“. Не беше разрешено.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Опит за използване на командния ред на радиото ви: „$command“. Не беше разрешено.';
  }

  @override
  String get contact_remoteCli => 'Разреши отдалечен команден ред';

  @override
  String get contact_remoteCliSubtitle =>
      'Позволява на този контакт да изпълнява команди на радиото ви';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Да позволите ли на $name да управлява радиото ви?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name ще може да променя настройките на радиото ви, да чете паролата ви за Wi‑Fi, да преименува радиото и да го рестартира или изключва. Разрешавайте само на човек, на когото имате пълно доверие.';
  }

  @override
  String get contact_remoteCliAllow => 'Разреши';

  @override
  String get connection_secondApp =>
      'Друго приложение е свързано с това радио. Съобщенията и настройките може да се объркат. Затворете другото приложение.';

  @override
  String get wifi_title => 'Wi‑Fi';

  @override
  String get wifi_settingsSubtitle => 'Мрежа, парола и връзка';

  @override
  String get wifi_use => 'Използвай Wi‑Fi';

  @override
  String get wifi_networkName => 'Име на мрежата';

  @override
  String get wifi_password => 'Парола';

  @override
  String get wifi_passwordUnchanged => 'Без промяна';

  @override
  String get wifi_showPassword => 'Покажи паролата';

  @override
  String get wifi_nameMissing => 'Въведете името на мрежата';

  @override
  String get wifi_nameTooLong =>
      'Името на мрежата е твърде дълго (най-много 32 байта)';

  @override
  String get wifi_passwordTooLong =>
      'Паролата е твърде дълга (най-много 63 байта)';

  @override
  String get wifi_savedRestart =>
      'Запазено. Промените в Wi‑Fi влизат в сила след рестарт на радиото.';

  @override
  String get wifi_forget => 'Забрави мрежата';

  @override
  String get wifi_forgetConfirm =>
      'Да се забрави ли тази Wi‑Fi мрежа? След рестарт радиото спира да използва Wi‑Fi.';

  @override
  String wifi_notAccepted(String reply) {
    return 'Радиото не прие това: $reply';
  }

  @override
  String get wifi_noReply => 'Няма отговор от радиото. Опитайте отново.';

  @override
  String get wifi_restartTitle => 'Да се рестартира ли радиото?';

  @override
  String get wifi_later => 'По-късно';

  @override
  String get wifi_loadFailed =>
      'Настройките за Wi‑Fi не можаха да се прочетат от радиото.';

  @override
  String wifi_connectedTo(String address) {
    return 'Свързано · $address';
  }

  @override
  String get wifi_notConnected => 'Няма връзка с Wi‑Fi';

  @override
  String wifi_portNote(int port) {
    return 'Приложения в същата мрежа могат да се свържат на порт $port';
  }

  @override
  String get wifi_connectOverWifi => 'Свързване през Wi‑Fi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax ще прекъсне връзката с това радио и ще отвори екрана за TCP с попълнени адрес $address и порт $port. Там докоснете „Свържи се“.';
  }

  @override
  String get wifi_noteRestart =>
      'Промените влизат в сила след рестарт на радиото.';

  @override
  String get wifi_noteSecurity =>
      'Всеки във вашата Wi‑Fi мрежа може да се свърже с радиото на порт 5000. За това няма парола.';

  @override
  String get wifi_noteBattery =>
      'Wi‑Fi държи радиото будно, затова батерията се изтощава по-бързо.';

  @override
  String get wifi_noteWrongPassword =>
      'Ако паролата е грешна, радиото продължава да опитва на всеки няколко секунди. Bluetooth продължава да работи.';

  @override
  String get room_selfDemoteWarning =>
      'Променяте собствения си достъп. Ако се откажете от ролята на админ, само конзолата на стаята може да я върне.';

  @override
  String get scanner_offlineMaps => 'Офлайн карти';

  @override
  String get appSettings_offlineMaps => 'Офлайн карти';

  @override
  String get appSettings_offlineMapsNone => 'Няма изтеглени';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count региона',
      one: '$count регион',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count района с морски карти',
      one: '$count район с морски карти',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count налични актуализации',
      one: '$count налична актуализация',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Изтегляй само през Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Изтеглянията чакат Wi‑Fi';

  @override
  String get offlineMaps_title => 'Офлайн карти';

  @override
  String get offlineMaps_tabMaps => 'Карти';

  @override
  String get offlineMaps_tabCharts => 'Морски карти';

  @override
  String get offlineMaps_chartsNotice => 'Не е за навигация · Защо?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Предложени · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Райони с карти по крайбрежие';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count района',
      one: '$count район',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Изтеглени: $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Избрани: $count';
  }

  @override
  String get offlineMaps_selectAll => 'Избери всички';

  @override
  String get offlineMaps_clearSelection => 'Изчисти';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Също в: $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Още не е налично';

  @override
  String get offlineMaps_chartsHint =>
      'Картите на NOAA се избират по крайбрежие в раздела „Морски карти“.';

  @override
  String offlineMaps_chartsName(String area) {
    return '$area — карти на NOAA';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count района',
      one: '$count район',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Изтеглени';

  @override
  String get offlineMaps_refresh => 'Провери за нови карти';

  @override
  String get offlineMaps_loading => 'Зареждане на наличните карти…';

  @override
  String get offlineMaps_serverError => 'Няма връзка със сървъра за карти';

  @override
  String get offlineMaps_unavailable => 'Още няма налични карти';

  @override
  String get offlineMaps_unavailableHint => 'Проверете отново по-късно.';

  @override
  String get offlineMaps_chartsUnavailable => 'Още няма налични карти на NOAA';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Показан е списъкът от $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Обновете MeshTrax, за да получите най-новите карти.';

  @override
  String get offlineMaps_world => 'Свят';

  @override
  String get offlineMaps_suggested => 'Предложени';

  @override
  String get offlineMaps_regions => 'Региони';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Региони в $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return 'Вътре: $count';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return 'Офлайн карти на това устройство: $size';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return 'Офлайн карти на SD картата: $size';
  }

  @override
  String get offlineMaps_storeOn => 'Място за картите';

  @override
  String get offlineMaps_storeOnCard => 'SD карта';

  @override
  String get offlineMaps_storeOnPhone => 'Този телефон';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size свободни';
  }

  @override
  String get offlineMaps_cardNotIn => 'Не е в телефона';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Преместване на картите на SD картата: $done от $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Преместване на картите на този телефон: $done от $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Картите са копирани. Затворете MeshTrax и го отворете отново, за да завършите преместването.';

  @override
  String get offlineMaps_moveWaiting =>
      'Картите са копирани. За да завършите преместването, оставете изтеглянията на карти да приключат или ги отменете, после затворете MeshTrax и го отворете отново.';

  @override
  String get offlineMaps_moveReopen =>
      'Затворете MeshTrax и го отворете отново, за да пазите картите на този телефон.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Няма достатъчно място за преместване на картите: нужни $needed, свободни $free.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Няма достатъчно място за изтегляне: нужни $needed, свободни $free.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Преместването на картите спря: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'SD картата с картите ви не е в телефона. Поставете я и отворете MeshTrax отново или пазете картите на този телефон.';

  @override
  String get offlineMaps_cardTakenOut =>
      'SD картата с картите ви беше извадена. Поставете я, после затворете MeshTrax и го отворете отново.';

  @override
  String get offlineMaps_cardBack =>
      'SD картата е обратно. Затворете MeshTrax и го отворете отново, за да използвате картите от нея.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Изтеглянията чакат: SD картата с картите ви е извадена.';

  @override
  String offlineMaps_updates(int count) {
    return 'Актуализации ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Актуализирай всички ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Изтегляне';

  @override
  String get offlineMaps_update => 'Актуализирай';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Изтеглено на $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Има актуализация';

  @override
  String get offlineMaps_otherFiles => 'Други файлове с карти';

  @override
  String get offlineMaps_emptyTitle => 'Още няма офлайн карти';

  @override
  String get offlineMaps_emptyBody =>
      'Изтеглете регион, за да използвате картата без връзка.';

  @override
  String get offlineMaps_findMaps => 'Намери карти';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Да се изтрие ли $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Ще се освободят $size. Можете да го изтеглите отново по-късно.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Това освобождава $size. Не е в каталога с карти, затова не може да се изтегли отново.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return 'Изтрито: $name';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done от $total';
  }

  @override
  String get offlineMaps_kindMap => 'Карта';

  @override
  String get offlineMaps_kindMapDetail => 'OpenStreetMap: улици, пътеки, места';

  @override
  String get offlineMaps_kindContours => 'Хоризонтали';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Линии на надморската височина, използват се и за пряка видимост';

  @override
  String get offlineMaps_kindUsgs => 'Топографска карта USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Пътеки, потоци, резервати';

  @override
  String get offlineMaps_kindTerrain => 'Засенчване на релефа';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Хълмове и планини, засенчени под картата';

  @override
  String get offlineMaps_kindCharts => 'Морски карти на NOAA';

  @override
  String get offlineMaps_usOnly => 'Само за САЩ';

  @override
  String offlineMaps_download(String size) {
    return 'Изтегли $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Изтегли';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Голямо изтегляне ($size). Използвайте Wi‑Fi и дръжте устройството на зарядно.';
  }

  @override
  String get offlineMaps_waiting => 'Изчакване…';

  @override
  String get offlineMaps_checking => 'Проверка на изтеглянето…';

  @override
  String get offlineMaps_retrying => 'Нов опит…';

  @override
  String offlineMaps_failed(String error) {
    return 'Неуспешно изтегляне: $error';
  }

  @override
  String get offlineMaps_pause => 'Пауза';

  @override
  String get offlineMaps_resume => 'Продължи';

  @override
  String get offlineMaps_deleteRegion => 'Изтрий региона';

  @override
  String get offlineMaps_notInCatalogue => 'Не е налично за този регион';

  @override
  String get offlineMaps_notificationRunning => 'Изтегляне';

  @override
  String get offlineMaps_notificationPaused => 'Изтеглянето е на пауза';

  @override
  String get offlineMaps_notificationFailed => 'Неуспешно изтегляне';

  @override
  String get map_notForNavigation => 'Не е за навигация';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax рисува тези карти по данни на NOAA, за да виждате водата около радиата си и да планирате. Те не са официални карти. Не се ориентирайте по тях при плаване.';

  @override
  String get map_chartsNoticeWhy => 'Защо:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Остаряват. NOAA постоянно коригира картите си, а изтеглената карта остава същата, докато не я обновите в „Офлайн карти“.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Не показват всичко. Много символи, сектори на светлините и бележки не се изобразяват, а някои надписи се появяват само при увеличение.';

  @override
  String get map_chartsNoticePositions =>
      'Местоположенията може да са неточни или стари. GPS може да греши с 10 м (30 фута) или повече, а възелът е там, откъдето се е обадил последно.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax не е сертифициран картплотер.';

  @override
  String get map_chartsNoticeUse =>
      'За навигация използвайте официални, актуални карти на NOAA (хартиени или ENC на NOAA в сертифициран картплотер) с последните Известия до мореплавателите.';

  @override
  String get map_downloadForDetail => 'Изтеглете регион за повече подробности';

  @override
  String get map_noCharts => 'Тук няма морски карти';

  @override
  String get map_myLocation => 'Моето местоположение';

  @override
  String get map_zoomIn => 'Увеличи';

  @override
  String get map_zoomOut => 'Намали';

  @override
  String get gps_on => 'GPS вкл.';

  @override
  String get gps_off => 'GPS изкл.';

  @override
  String get gps_noPosition =>
      'Още няма местоположение. На открито първото може да отнеме няколко минути.';

  @override
  String get gps_position => 'Координати';

  @override
  String get gps_altitude => 'Надморска височина';

  @override
  String get gps_turnOnTitle => 'Да се включи ли GPS?';

  @override
  String get gps_turnOnBody =>
      'GPS на радиото е изключен. Намирането на позиция може да отнеме няколко минути.';

  @override
  String get gps_turnOn => 'Включи';

  @override
  String get gps_notNow => 'Не сега';

  @override
  String get map_zoomInForCharts => 'Увеличете, за да видите морските карти';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Изтегли $region · $size';
  }

  @override
  String get mapLayers_title => 'Слоеве на картата';

  @override
  String get mapLayers_mapType => 'Тип карта';

  @override
  String get mapLayers_standard => 'Стандартна';

  @override
  String get mapLayers_usgs => 'Топографска USGS';

  @override
  String get mapLayers_charts => 'Морски карти';

  @override
  String get mapLayers_notDownloaded => 'Не е изтеглено';

  @override
  String get mapLayers_details => 'Детайли на картата';

  @override
  String get mapLayers_contours => 'Хоризонтали';

  @override
  String get mapLayers_hillShading => 'Засенчване на релефа';

  @override
  String get mapLayers_places => 'Места';

  @override
  String get mapLayers_parks => 'Паркове';

  @override
  String get mapLayers_dark => 'Тъмна карта';

  @override
  String get mapLayers_downloadedAreas => 'Изтеглени области';

  @override
  String get mapLayers_nodes => 'Възли';

  @override
  String get mapLayers_pins => 'Маркери';

  @override
  String get mapLayers_guessed => 'Предполагаеми';

  @override
  String get mapLayers_moreFilters => 'Още филтри';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Последно видени, префикс на ключа, припокривания';

  @override
  String get map_legend => 'Легенда';

  @override
  String get scanner_map => 'Карта';

  @override
  String get structured_openMap => 'Отвори картата';

  @override
  String get structured_addToCalendar => 'Добави в календара';

  @override
  String get structured_details => 'Подробности';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Събитие';

  @override
  String get structured_notice => 'Обявление';

  @override
  String get structured_repeaterStatus => 'Състояние на ретранслаторите';

  @override
  String get repeaterStatus_stateCritical => 'критичен';

  @override
  String get repeaterStatus_stateVeryLow => 'много нисък';

  @override
  String get repeaterStatus_stateLow => 'нисък';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'чака своята обява';

  @override
  String get repeaterStatus_unreachable => 'недостъпен';

  @override
  String get repeaterStatus_noReading => 'няма показание';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'препредаване вкл.';

  @override
  String get repeaterStatus_repeatOff => 'препредаване изкл.';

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
    return 'преди $time';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'следваща проверка след $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пропуснати проверки',
      one: '$count пропусната проверка',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'беше $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'последно ниво $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'за $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'показание $value пренебрегнато';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Страница $page от $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Само симулация';

  @override
  String get structured_allDay => 'Цял ден';

  @override
  String get structured_calendarFailed => 'Календарът не можа да се отвори';

  @override
  String get structured_today => 'Днес';

  @override
  String get structured_tomorrow => 'Утре';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'След $count дни',
      one: 'След $count ден',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Минало';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Ден $day от $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дни',
      one: '$count ден',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Крайна дата';

  @override
  String get dialog_eventSameDay => 'Същия ден';

  @override
  String get structured_map => 'Карта';

  @override
  String get structured_navigate => 'Навигация';

  @override
  String get route_otherApp => 'Отвори в друго приложение';

  @override
  String get navigate_otherApp => 'Друго приложение';

  @override
  String get navigate_showDownload => 'Покажи изтеглянето';

  @override
  String get navigate_pickStart => 'Избери начало';

  @override
  String navigate_routingMissing(String region) {
    return 'Офлайн маршрутите за $region не са на този телефон.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Изтеглянето е $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'За тази област все още няма офлайн маршрути.';

  @override
  String get navigate_noPosition =>
      'Няма GPS позиция. Изберете начало на картата или използвайте друго приложение.';

  @override
  String get structured_channel => 'Канал';

  @override
  String get structured_contact => 'Контакт';

  @override
  String get structured_room => 'Стая';

  @override
  String get structured_repeater => 'Повторител';

  @override
  String get structured_sensor => 'Датчик';

  @override
  String get structured_joinChannel => 'Присъедини се към канала';

  @override
  String get structured_addContact => 'Добави контакт';

  @override
  String get structured_addRoom => 'Добави стая';

  @override
  String get structured_addRepeater => 'Добави повторител';

  @override
  String get structured_addSensor => 'Добави датчик';

  @override
  String get structured_open => 'Отвори чата';

  @override
  String get structured_added => 'Добавено';

  @override
  String get tray_add => 'Добави';

  @override
  String get tray_myLocation => 'Моето местоположение';

  @override
  String get tray_pointOnMap => 'Точка на картата';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Събитие';

  @override
  String get tray_notice => 'Обявление';

  @override
  String get tray_noRadioPosition =>
      'Радиото ви още няма местоположение. Изберете го на картата.';

  @override
  String get location_sendPositionOnly => 'Само позицията';

  @override
  String get location_sendWithMotion => 'Позиция, посока, скорост и височина';

  @override
  String get location_time => 'Дата и час';

  @override
  String get location_timeNow => 'Сега';

  @override
  String get location_motionNotKnown =>
      'Посоката и скоростта още не са известни';

  @override
  String get add_title => 'Нов канал или контакт';

  @override
  String get add_or => 'Или';

  @override
  String get add_hashtagRow => 'Присъедини се към хаштаг канал';

  @override
  String get add_hashtagRowHelp => 'Въведете името му след #';

  @override
  String get add_keyRow => 'Въведи име и ключ';

  @override
  String get add_keyRowHelp =>
      'Таен ключ на канал или публичен ключ на контакт';

  @override
  String get add_name => 'Име';

  @override
  String get add_key => 'Ключ';

  @override
  String get add_keyInvalid => 'Ключът на канал е 32 знака, на контакт — 64.';

  @override
  String get add_typePerson => 'Човек';

  @override
  String get add_box => 'Поставете или въведете';

  @override
  String get add_boxHint =>
      'Връзка meshcore://, <key:type:name>, #хаштаг или ключ';

  @override
  String get add_paste => 'Постави';

  @override
  String get add_clipboardEmpty => 'Няма нищо за поставяне.';

  @override
  String get add_unreadableTitle => 'Още няма какво да се добави';

  @override
  String get add_unreadable =>
      'За контакт: връзка meshcore://, <key:type:name>, визитка на контакт или ключ от 64 знака. За канал: връзка meshcore://, #хаштаг или таен ключ от 32 знака с името му.';

  @override
  String get add_contactName => 'Име (по избор)';

  @override
  String get add_scanInstructions => 'Сканирайте QR кода на контакт или канал';

  @override
  String get add_scanUnreadable => 'Този QR код не е контакт или канал.';

  @override
  String get copy_link => 'Копирай връзката';

  @override
  String get copy_asText => 'Копирай като текст';

  @override
  String get share_asText => 'Като текст';

  @override
  String get dialog_insert => 'Вмъкни';

  @override
  String get dialog_eventTitle => 'Заглавие';

  @override
  String get dialog_eventDate => 'Дата';

  @override
  String get dialog_eventStart => 'Начало';

  @override
  String get dialog_eventEnd => 'Край';

  @override
  String get dialog_eventNoEnd => 'Без краен час';

  @override
  String get dialog_eventPlace => 'Място (по избор)';

  @override
  String get dialog_pickOnMap => 'Избери на картата';

  @override
  String get dialog_sosTitle => 'Изпрати SOS';

  @override
  String get dialog_sosText => 'Какво се случи?';

  @override
  String get sos_alsoPublic => 'Изпрати и в Public';

  @override
  String get sos_alsoPublicHint =>
      'Всеки в обхват може да го прочете заедно с позицията ви. Изпраща се веднъж.';

  @override
  String get sos_askingRadio => 'Питаме радиото за позицията му…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Позиция на радиото от $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Няма нова позиция. Последна известна: $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Последна известна позиция с неизвестна давност.';

  @override
  String get sos_positionTyped => 'Ваша позиция: всяко повторение я изпраща.';

  @override
  String get sos_repeats =>
      'Повтаря се на всеки 2 мин с позицията ви, докато не го отмените; на всеки 5 мин след „Разбрах“.';

  @override
  String get sos_publicOnce => 'В Public се изпраща веднъж.';

  @override
  String get sos_traxOnly => 'Режим TRAX: чуват го само радиата в TRAX.';

  @override
  String sos_replacesOther(String chat) {
    return 'Това отменя вашия SOS в $chat.';
  }

  @override
  String get sos_active => 'Вашият SOS е активен';

  @override
  String sos_lastSent(String time) {
    return 'Последно изпратен $time';
  }

  @override
  String get sos_waitingForRadio => 'Чака радиото, за да го изпрати';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Разбрали ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Още няма „Разбрах“';

  @override
  String get sos_cancel => 'Отмени SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Всички в $chat ще получат „SOS cancelled“.';
  }

  @override
  String get sos_keep => 'Запази SOS';

  @override
  String get sos_cancelPending =>
      'SOS е отменен. Ще се изпрати, щом радиото се свърже.';

  @override
  String sos_stopped(String time) {
    return 'SOS спря при затварянето на MeshTrax. Последно изпратен $time.';
  }

  @override
  String get sos_sendAgain => 'Изпрати отново';

  @override
  String get sos_gotIt => 'Разбрах';

  @override
  String sos_updated(String time) {
    return 'Обновен $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Отменен $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Изпратен $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Вашият SOS е активен · последно изпратен $time';
  }

  @override
  String get sos_activeWaiting => 'Вашият SOS е активен · чака радиото';

  @override
  String get sos_stoppedSendAgain => 'Вашият SOS спря · Изпрати отново';

  @override
  String get sos_cancelledWaiting => 'SOS е отменен · чака радиото';

  @override
  String get sos_dndStepsSamsung =>
      'Настройките се отварят на „Не безпокойте“. Докоснете „Известия от приложения“, после „Добавяне на приложения“, изберете MeshTrax и включете само „SOS сигнали“.';

  @override
  String get sos_dndStepsOther =>
      'Настройките се отварят на „SOS сигнали“: включете отмяната на „Не безпокойте“. Ако телефонът ви няма такъв превключвател там, отворете „Не безпокойте“, намерете приложенията, на които е разрешено да прекъсват, добавете MeshTrax и включете „SOS сигнали“.';

  @override
  String get notification_sosChannel => 'SOS сигнали';

  @override
  String get notification_sosChannelDescription =>
      'SOS, изпратен до вас или до чат, в който сте';

  @override
  String notification_sosFrom(String name) {
    return 'SOS от $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS отменен от $name';
  }

  @override
  String get notification_mySosChannel => 'Вашият SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Вашият собствен SOS, докато е активен';

  @override
  String get appSettings_sosAlerts => 'SOS сигнали';

  @override
  String get appSettings_sosAlways =>
      'SOS винаги сигнализира, дори в заглушен чат или при изключени известия за съобщения.';

  @override
  String get appSettings_sosThroughDnd => 'Звучи и при „Не безпокойте“.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Режимът „Не безпокойте“ го заглушава. Докоснете, за да звучи.';

  @override
  String get appSettings_sosBlocked =>
      'SOS сигналите са изключени в телефона. Докоснете, за да ги включите.';

  @override
  String get appSettings_sosApple =>
      'Фокус и безшумният режим все още могат да го заглушат на това устройство.';

  @override
  String get appSettings_sosOff =>
      'Известията са изключени, така че и SOS сигналите са изключени.';

  @override
  String get dialog_noticeTitle => 'Обявление';

  @override
  String get dialog_noticeText => 'Какво трябва да знаят всички?';

  @override
  String get dialog_labelTitle => 'Точка на картата';

  @override
  String get dialog_note => 'Бележка (по избор)';

  @override
  String get paste_convertLocation =>
      'Изглежда като връзка към карта. Да се превърне ли в местоположение?';

  @override
  String get paste_convertEvent =>
      'Изглежда като споделено събитие от календар. Да се превърне ли в събитие?';

  @override
  String get paste_convert => 'Превърни';

  @override
  String get paste_resolveFailed => 'Връзката не можа да се обработи';

  @override
  String get paste_shortLinkNoPosition =>
      'Тази кратка връзка не съдържа позиция. Отворете я в приложението си за карти и копирайте координатите.';

  @override
  String get pinned_dismiss => 'Скрий';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Да се присъедините ли към канала $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Да добавите ли $name към контактите си?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Вече сте в $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Присъединихте се към $name';
  }

  @override
  String get map_pickPositionHint => 'Докоснете картата, за да изберете място';

  @override
  String get map_legendMesh => 'Мрежа';

  @override
  String get chartLegend_title => 'Условни знаци на картата';

  @override
  String get chartLegend_sectionBuoys => 'Шамандури и знаци';

  @override
  String get chartLegend_sectionLights => 'Светлини';

  @override
  String get chartLegend_sectionHazards => 'Опасности';

  @override
  String get chartLegend_sectionTides => 'Приливи и течения';

  @override
  String get chartLegend_sectionDepths => 'Дълбочини и дъно';

  @override
  String get chartLegend_sectionAreas => 'Райони, платна и линии';

  @override
  String get chartLegend_sectionLandmarks => 'Ориентири';

  @override
  String get chartLegend_sectionAbbreviations => 'Съкращения';

  @override
  String get chartLegend_chartNo1 => 'Всички условни знаци: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Зелена цилиндрична шамандура';

  @override
  String get chartLegend_portBuoyHint =>
      'Оставете я вляво, когато влизате от морето';

  @override
  String get chartLegend_starboardBuoy => 'Червена конична шамандура';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Оставете я вдясно при влизане: червено — вдясно, когато се връщате от морето';

  @override
  String get chartLegend_junctionBuoy => 'Шамандура с хоризонтални ивици';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Разклонение на фарватера: приемете я за цвета на горната ивица';

  @override
  String get chartLegend_safeWaterBuoy => 'Червени и бели вертикални ивици';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Безопасни води наоколо, често при входа на фарватер';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Черни и червени ивици';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Малка опасност с безопасни води около нея: стойте настрана';

  @override
  String get chartLegend_specialBuoy => 'Жълта шамандура';

  @override
  String get chartLegend_specialBuoyHint =>
      'Специален знак, не за навигация: котвена стоянка, кабел, изследвания';

  @override
  String get chartLegend_cardinalBuoy => 'Черно и жълто';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Кардинален знак: минете от страната, на която е наречен (рядко в САЩ)';

  @override
  String get chartLegend_mooringBuoy => 'Швартова шамандура';

  @override
  String get chartLegend_portBeacon => 'Зелен квадратен знак';

  @override
  String get chartLegend_portBeaconHint =>
      'Като зелена шамандура: оставете го вляво при влизане';

  @override
  String get chartLegend_starboardBeacon => 'Червен триъгълен знак';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Като червена шамандура: оставете го вдясно при влизане';

  @override
  String get chartLegend_otherBeacon => 'Ромбовиден знак';

  @override
  String get chartLegend_otherBeaconHint =>
      'Информация или предупреждение, а не страна на фарватера';

  @override
  String get chartLegend_beaconTower => 'Фарова кула или конструкция на знак';

  @override
  String get chartLegend_topmark => 'Топова фигура';

  @override
  String get chartLegend_topmarkHint =>
      'Фигурата върху знака допълва значението му';

  @override
  String get chartLegend_light => 'Светлина';

  @override
  String get chartLegend_lightHint =>
      'Пурпурният пламък обозначава светлина; надписът казва как мига';

  @override
  String get chartLegend_lightExample =>
      'Зелена проблясваща, на всеки 4 секунди';

  @override
  String get chartLegend_lightExampleHint =>
      'Надписът на светлината: ритъм, цвят, после период';

  @override
  String get chartLegend_lightFixed => 'Постоянна';

  @override
  String get chartLegend_lightFixedHint => 'Свети без прекъсване';

  @override
  String get chartLegend_lightFlashing => 'Проблясваща';

  @override
  String get chartLegend_lightFlashingHint =>
      'Кратки проблясъци, по-дълга тъмнина между тях';

  @override
  String get chartLegend_lightGroup => 'Групово проблясваща';

  @override
  String get chartLegend_lightGroupHint =>
      'Проблясъци на групи, тук по 2, после тъмно';

  @override
  String get chartLegend_lightComposite => 'Съставна групово проблясваща';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 проблясъка, после 1: разклонение на фарватера';

  @override
  String get chartLegend_lightQuick => 'Бързо проблясваща';

  @override
  String get chartLegend_lightQuickHint => 'Около един проблясък в секунда';

  @override
  String get chartLegend_lightIsophase => 'Изофазна';

  @override
  String get chartLegend_lightIsophaseHint =>
      'Еднакво време светлина и тъмнина';

  @override
  String get chartLegend_lightOcculting => 'Затъмняваща се';

  @override
  String get chartLegend_lightOccultingHint =>
      'Свети по-дълго, отколкото е тъмно';

  @override
  String get chartLegend_lightMorse => 'Морзов код A';

  @override
  String get chartLegend_lightMorseHint => 'Кратко, дълго: безопасни води';

  @override
  String get chartLegend_lightAlternating => 'Редуваща се';

  @override
  String get chartLegend_lightAlternatingHint => 'Сменя цвета си';

  @override
  String get chartLegend_lightColours => 'Бяла, червена, зелена, жълта';

  @override
  String get chartLegend_lightPeriod => 'Период';

  @override
  String get chartLegend_lightPeriodHint => 'Секунди за един пълен цикъл';

  @override
  String get chartLegend_rock => 'Подводна скала';

  @override
  String get chartLegend_rockHint =>
      'Винаги под водата, но може да е близо до повърхността';

  @override
  String get chartLegend_rockAwash => 'Скала на нивото на водата';

  @override
  String get chartLegend_rockAwashHint => 'Близо до повърхността при отлив';

  @override
  String get chartLegend_rockCovers => 'Скала, която се показва и скрива';

  @override
  String get chartLegend_rockCoversHint =>
      'Показва се при отлив, скрита е при прилив';

  @override
  String get chartLegend_wreckDangerous => 'Опасен потънал кораб';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Достатъчно плитко, за да го ударите';

  @override
  String get chartLegend_wreck => 'Потънал кораб';

  @override
  String get chartLegend_wreckHint =>
      'Достатъчно дълбоко за плавателни съдове; не пускайте котва';

  @override
  String get chartLegend_wreckShowing => 'Потънал кораб, видим над водата';

  @override
  String get chartLegend_wreckShowingHint => 'Част от него се вижда над водата';

  @override
  String get chartLegend_obstruction => 'Препятствие';

  @override
  String get chartLegend_obstructionHint =>
      'Нещо на дъното; дълбочината над него, ако е известна';

  @override
  String get chartLegend_foulGround => 'Замърсено дъно';

  @override
  String get chartLegend_foulGroundHint =>
      'Може да се минава отгоре, но не пускайте котва и не тралете';

  @override
  String get chartLegend_hazardArea => 'Граница на опасен район';

  @override
  String get chartLegend_hazardAreaHint =>
      'Вътре има скали, потънали кораби или препятствия';

  @override
  String get chartLegend_pile => 'Пилон или стълб';

  @override
  String get chartLegend_floodStream => 'Приливно течение';

  @override
  String get chartLegend_floodStreamHint => 'Течение, докато водата се покачва';

  @override
  String get chartLegend_ebbStream => 'Отливно течение';

  @override
  String get chartLegend_ebbStreamHint => 'Течение, докато водата спада';

  @override
  String get chartLegend_current => 'Постоянно течение';

  @override
  String get chartLegend_currentHint =>
      'Тече в една посока независимо от прилива';

  @override
  String get chartLegend_rips => 'Вълнения или водовъртежи';

  @override
  String get chartLegend_ripsHint => 'Бурна, завихрена вода';

  @override
  String get chartLegend_breakers => 'Разбиващи се вълни';

  @override
  String get chartLegend_breakersHint => 'Вълни се разбиват над плитчини';

  @override
  String get chartLegend_sounding => 'Измерена дълбочина';

  @override
  String get chartLegend_soundingHint => 'Дълбочина при среден отлив';

  @override
  String get chartLegend_depthContour => 'Изобата';

  @override
  String get chartLegend_depthContourHint => 'Надписът ѝ показва дълбочината';

  @override
  String get chartLegend_drying => 'Пресъхва при отлив';

  @override
  String get chartLegend_dredged => 'Драгиран канал';

  @override
  String get chartLegend_dredgedHint => 'Поддържа се показаната дълбочина';

  @override
  String get chartLegend_swept => 'Протрален район';

  @override
  String get chartLegend_sweptHint =>
      'Проверен като чист до показаната дълбочина';

  @override
  String get chartLegend_unsurveyed => 'Непроучено';

  @override
  String get chartLegend_unsurveyedHint => 'Няма измерени дълбочини';

  @override
  String get chartLegend_weed => 'Ламинария или водорасли';

  @override
  String get chartLegend_restricted => 'Район с ограничения';

  @override
  String get chartLegend_restrictedHint =>
      'Достъпът е ограничен; чертичките сочат навътре';

  @override
  String get chartLegend_regulatedLimit => 'Граница на регулиран район';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Котвена стоянка, кабелен район, район за стрелби и др.: вижте надписа';

  @override
  String get chartLegend_greyLimit =>
      'Депо за изкопан грунт, риболовен район или ферма';

  @override
  String get chartLegend_anchorage => 'Котвена стоянка';

  @override
  String get chartLegend_anchorBerth => 'Котвено място';

  @override
  String get chartLegend_noAnchoring => 'Забранено пускане на котва';

  @override
  String get chartLegend_caution => 'Предупредителен район';

  @override
  String get chartLegend_cautionHint => 'Бъдете особено внимателни тук';

  @override
  String get chartLegend_trafficLane => 'Платно за движение';

  @override
  String get chartLegend_trafficLaneHint =>
      'Големи кораби, еднопосочно: пресичайте под прав ъгъл';

  @override
  String get chartLegend_separationZone => 'Разделителна зона';

  @override
  String get chartLegend_separationZoneHint =>
      'Между платната за движение: не влизайте';

  @override
  String get chartLegend_precautionary => 'Район за повишено внимание';

  @override
  String get chartLegend_precautionaryHint =>
      'Тук корабите се събират: внимавайте';

  @override
  String get chartLegend_fairway => 'Фарватер';

  @override
  String get chartLegend_fairwayHint => 'Основен плавателен път';

  @override
  String get chartLegend_track => 'Препоръчителен курс';

  @override
  String get chartLegend_ferry => 'Фериботна линия';

  @override
  String get chartLegend_leadingLine => 'Створна линия';

  @override
  String get chartLegend_leadingLineHint =>
      'Подравнете двата ѝ знака, за да останете във фарватера';

  @override
  String get chartLegend_cable => 'Подводен кабел';

  @override
  String get chartLegend_cableHint => 'Не пускайте котва';

  @override
  String get chartLegend_pipeline => 'Подводен тръбопровод';

  @override
  String get chartLegend_pipelineHint => 'Не пускайте котва';

  @override
  String get chartLegend_overhead => 'Въздушен кабел';

  @override
  String get chartLegend_overheadHint => 'Височината под него е означена с VC';

  @override
  String get chartLegend_tower => 'Кула';

  @override
  String get chartLegend_windTurbine => 'Вятърна турбина';

  @override
  String get chartLegend_chimney => 'Комин';

  @override
  String get chartLegend_mast => 'Мачта или антена';

  @override
  String get chartLegend_church => 'Църква или шпил';

  @override
  String get chartLegend_flagstaff => 'Флагщок';

  @override
  String get chartLegend_dome => 'Купол';

  @override
  String get chartLegend_landmark => 'Друг ориентир';

  @override
  String get chartLegend_abbrAnch => 'Котвена стоянка';

  @override
  String get chartLegend_abbrWk => 'Потънал кораб';

  @override
  String get chartLegend_abbrBr => 'Разбиващи се вълни';

  @override
  String get chartLegend_abbrWd => 'Водорасли';

  @override
  String get chartLegend_abbrVar => 'Магнитна деклинация';

  @override
  String get chartLegend_abbrVc => 'Височина под мост или кабел';

  @override
  String get chartLegend_abbrTr => 'Кула';

  @override
  String get chartLegend_abbrCh => 'Църква';

  @override
  String get chartLegend_abbrChy => 'Комин';

  @override
  String get chartLegend_abbrFs => 'Флагщок';

  @override
  String get chartLegend_abbrTk => 'Резервоар';

  @override
  String get chartLegend_abbrRBn => 'Радиофар';

  @override
  String get chartLegend_abbrCg => 'Станция на бреговата охрана';

  @override
  String get chartLegend_abbrRacon =>
      'Радарен маяк-отговарящ: вижда се на радара';

  @override
  String get chartLegend_abbrFog =>
      'Мъглов сигнал: тифон, камбана, гонг, свирка или сирена';

  @override
  String get chartLegend_abbrVAis => 'Виртуален знак: показва се само в AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return 'от $from до $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'По-дълбоко от $depth';
  }

  @override
  String get parkLegend_title => 'Символи за паркове и пътеки';

  @override
  String get parkLegend_campsite => 'Къмпинг';

  @override
  String get parkLegend_picnicSite => 'Място за пикник';

  @override
  String get parkLegend_shelter => 'Заслон';

  @override
  String get parkLegend_toilets => 'Тоалетна';

  @override
  String get parkLegend_drinkingWater => 'Питейна вода';

  @override
  String get parkLegend_parking => 'Паркинг';

  @override
  String get parkLegend_viewpoint => 'Панорамна площадка';

  @override
  String get parkLegend_attraction => 'Забележителност';

  @override
  String get parkLegend_gate => 'Порта';

  @override
  String get parkLegend_telephone => 'Телефон';

  @override
  String get parkLegend_information => 'Информационно табло';

  @override
  String get parkLegend_guidepost => 'Указателна табела';

  @override
  String get roadLegend_title => 'Пътища, пътеки и линии';

  @override
  String get roadLegend_freeway => 'Автомагистрала';

  @override
  String get roadLegend_majorRoad => 'Шосе или главен път';

  @override
  String get roadLegend_road => 'Път';

  @override
  String get roadLegend_track => 'Черен или горски път';

  @override
  String get roadLegend_trail => 'Пътека';

  @override
  String get roadLegend_walkway => 'Алея или велоалея';

  @override
  String get roadLegend_interstate => 'Междущатска магистрала';

  @override
  String get roadLegend_usRoute => 'Федерален път на САЩ';

  @override
  String get roadLegend_stateRoute => 'Щатски път';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Железопътна линия';

  @override
  String get roadLegend_stream => 'Река или поток';

  @override
  String get roadLegend_contour => 'Хоризонтала';

  @override
  String get roadLegend_park => 'Граница на парк';

  @override
  String get roadLegend_wilderness => 'Дива природа или национална гора';

  @override
  String get roadLegend_boundary => 'Граница на щат или окръг';

  @override
  String get dialog_noticeExpires => 'Изтича';

  @override
  String get dialog_noticeNoExpiry => 'Никога';

  @override
  String get dialog_noticeExpiryRequired =>
      'Изберете дата (задължително в стая)';

  @override
  String get dialog_noticeExpiryTime => 'Час';

  @override
  String get dialog_noticeEndOfDay => 'В края на деня';

  @override
  String structured_until(String when) {
    return 'До $when';
  }

  @override
  String get structured_expired => 'Изтекло';

  @override
  String get structured_announcement => 'Съобщение от стаята';

  @override
  String structured_locationOf(String name) {
    return 'Местоположение на $name';
  }

  @override
  String get reaction_searchHint => 'Търсене на емоджи';

  @override
  String get reaction_noResults => 'Няма намерени емоджи';

  @override
  String get share_qrAndLink => 'Сподели QR код и връзка';

  @override
  String get share_roomTitle => 'Сподели стаята';

  @override
  String get share_contactTitle => 'Сподели контакта';

  @override
  String get share_roomInstructions =>
      'Сканирайте, за да добавите тази стая. За да влезете, ще ви трябва паролата ѝ.';

  @override
  String get share_contactInstructions =>
      'Сканирайте, за да добавите този контакт.';

  @override
  String get clearChat_body =>
      'Изтрийте съобщения от този чат на това устройство. Новите съобщения ще продължат да пристигат тук.';

  @override
  String get clearChat_olderThanDay => 'По-стари от 1 ден';

  @override
  String get clearChat_olderThanWeek => 'По-стари от 1 седмица';

  @override
  String get clearChat_olderThanMonth => 'По-стари от 1 месец';

  @override
  String get clearChat_everything => 'Всички съобщения';

  @override
  String get chats_markAllRead => 'Маркирай всички като прочетени';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Да се маркират ли $count чата като прочетени?',
      one: 'Да се маркира ли $count чат като прочетен?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Маркирай';

  @override
  String get chats_nothingUnread => 'Няма непрочетени съобщения';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Да се маркират ли $count показани чата като прочетени?',
      one: 'Да се маркира ли 1 показан чат като прочетен?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Всички';

  @override
  String get chats_filterUnread => 'Непрочетени';

  @override
  String get chats_filterChannels => 'Канали';

  @override
  String get chats_filterPeople => 'Хора';

  @override
  String get chats_filterRooms => 'Стаи';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Няма канали',
      'people': 'Няма чатове с хора',
      'rooms': 'Няма стаи',
      'other': 'Няма чатове',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Няма непрочетени канали',
      'people': 'Няма непрочетени чатове с хора',
      'rooms': 'Няма непрочетени стаи',
      'other': 'Няма непрочетени чатове',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Покажи всички';

  @override
  String get chats_draft => 'Чернова';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Заглушен';

  @override
  String get chats_pin => 'Закачи';

  @override
  String get chats_unpin => 'Откачи';

  @override
  String get chats_pinned => 'Закачен';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Можете да закачите до $count чата',
      one: 'Можете да закачите само 1 чат',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Промени иконата';

  @override
  String get chatIcon_onlyHere => 'Само на този телефон';

  @override
  String get chatIcon_emoji => 'Емоджи';

  @override
  String get chatIcon_icons => 'Икони';

  @override
  String get chatIcon_photo => 'Снимка';

  @override
  String get chatIcon_moreEmoji => 'Още емоджи';

  @override
  String get chatIcon_pickEmoji => 'Изберете емоджи';

  @override
  String get chatIcon_choosePhoto => 'Избери снимка';

  @override
  String get chatIcon_takePhoto => 'Направи снимка';

  @override
  String get chatIcon_remove => 'Премахни иконата';

  @override
  String get chatIcon_cropTitle => 'Местене и мащабиране';

  @override
  String get chatIcon_usePhoto => 'Използвай снимката';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Кула';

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
  String get chatIconName_quake => 'Земетресение';

  @override
  String get chatIconName_power => 'Електричество';

  @override
  String get chatIconName_weather => 'Времето';

  @override
  String get chatIconName_sun => 'Слънце';

  @override
  String get chatIconName_snow => 'Сняг';

  @override
  String get chatIconName_mountain => 'Планина';

  @override
  String get chatIconName_forest => 'Гора';

  @override
  String get chatIconName_water => 'Вода';

  @override
  String get chatIconName_map => 'Карта';

  @override
  String get chatIconName_flag => 'Знаме';

  @override
  String get chatIconName_camp => 'Лагер';

  @override
  String get chatIconName_waves => 'Вълни';

  @override
  String get chatIconName_sailing => 'Ветроходство';

  @override
  String get chatIconName_anchor => 'Котва';

  @override
  String get chatIconName_hike => 'Туризъм';

  @override
  String get chatIconName_vehicle => 'Автомобил';

  @override
  String get chatIconName_motorcycle => 'Мотоциклет';

  @override
  String get chatIconName_bicycle => 'Велосипед';

  @override
  String get chatIconName_boat => 'Лодка';

  @override
  String get chatIconName_aircraft => 'Самолет';

  @override
  String get chatIconName_city => 'Град';

  @override
  String get chatIconName_home => 'Дом';

  @override
  String get chatIconName_group => 'Група';

  @override
  String get chatIconName_family => 'Семейство';

  @override
  String get chatIconName_heart => 'Сърце';

  @override
  String get chatIconName_star => 'Звезда';

  @override
  String get chatIconName_chat => 'Чат';

  @override
  String get chatIconName_news => 'Новини';

  @override
  String get chatIconName_event => 'Събитие';

  @override
  String get chatIconName_fun => 'Забавление';

  @override
  String get chatIconName_book => 'Книга';

  @override
  String get chatIconName_code => 'Код';

  @override
  String get contact_teleBlockedTitle => 'Блокирано от радиото ви';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Настройките за поверителност на радиото ви не споделят това с никого, така че $name няма да го получи. Да ги промените ли, за да го получават контактите, на които разрешите?';
  }

  @override
  String get contact_teleNotNow => 'Не сега';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Радиото ви не споделя това с никого ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Радиото ви споделя това с всички ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Може да получи местоположението ви';

  @override
  String get pathfinder_meshTitle => 'Друга мрежа?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'Повечето повторители, чути след свързването, са в картата на Pathfinder „$other“, а не в „$graph“. Да превключите ли към нея?';
  }

  @override
  String get pathfinder_meshSwitch => 'Превключи';

  @override
  String get pathfinder_meshKeep => 'Запази тази';

  @override
  String get pathfinder_graphNameTitle => 'Име на новата карта';

  @override
  String get pathfinder_graphNameHint => 'Например Вашингтон';

  @override
  String get pathfinder_graphCreate => 'Създай';

  @override
  String get route_pathPaved => 'Асфалт';

  @override
  String get route_pathDirt => 'Чакъл';

  @override
  String get route_pathHiking => 'Пеша';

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
    return 'До $destination';
  }

  @override
  String get route_clear => 'Изчисти маршрута';

  @override
  String get route_finding => 'Търсене на маршрут…';

  @override
  String get route_none => 'Не е намерен маршрут';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Маршрутът завършва на $distance преди $destination, където свършва асфалтът.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Маршрутът завършва на $distance преди $destination, където свършва пътят.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Маршрутът завършва на $distance преди $destination, където свършват пътеките.';
  }

  @override
  String get route_directions => 'Упътвания';

  @override
  String get route_here => 'Маршрут дотук';

  @override
  String route_destinationNow(String destination) {
    return 'Текуща цел: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Текуща начална точка: $start';
  }

  @override
  String get route_startNowYou => 'Текуща начална точка: вашето местоположение';

  @override
  String route_from(String start) {
    return 'От $start';
  }

  @override
  String get route_fromYou => 'От вашето местоположение';

  @override
  String get route_useMyPosition => 'Използвайте моето местоположение';

  @override
  String get route_noHeights =>
      'Няма данни за надморската височина в този район.';

  @override
  String get route_noHeightsHiking =>
      'Няма данни за надморската височина в този район, затова времето не отчита изкачванията.';

  @override
  String get route_options => 'Опции за маршрута';

  @override
  String get route_optionsReset => 'Нулиране';

  @override
  String get route_prefer => 'Предпочитание';

  @override
  String get route_dirtFastest => 'Най-бърз';

  @override
  String get route_dirtBalanced => 'Балансиран';

  @override
  String get route_dirtDirect => 'Най-пряк';

  @override
  String get route_dirtFastestHelp => 'Черни пътища само където са по-бързи.';

  @override
  String get route_dirtBalancedHelp =>
      'Черен път, когато значително скъсява разстоянието.';

  @override
  String get route_dirtDirectHelp =>
      'Най-краткият маршрут, дори по бавни черни пътища.';

  @override
  String get route_avoid => 'Избягвай';

  @override
  String get route_avoidHighways => 'Магистрали';

  @override
  String get route_avoidTolls => 'Платени пътища';

  @override
  String get route_avoidFerries => 'Фериботи';

  @override
  String get route_hardestTrail => 'Най-трудна пътека';

  @override
  String get route_trailT1 => 'T1 Пешеходен туризъм';

  @override
  String get route_trailT2 => 'T2 Планински туризъм';

  @override
  String get route_trailT3 => 'T3 Взискателен планински туризъм';

  @override
  String get route_trailT4 => 'T4 Алпийски туризъм';

  @override
  String get route_trailT5 => 'T5 Взискателен алпийски туризъм';

  @override
  String get route_trailT6 => 'T6 Труден алпийски туризъм';

  @override
  String get route_climbs => 'Изкачвания';

  @override
  String get route_climbsAvoid => 'Избягвай';

  @override
  String get route_climbsSome => 'Умерени';

  @override
  String get route_climbsAny => 'Всякакви';

  @override
  String get route_pace => 'Темпо';

  @override
  String get route_paceSlow => 'Бавно';

  @override
  String get route_paceNormal => 'Нормално';

  @override
  String get route_paceFast => 'Бързо';

  @override
  String get place_nrhp => 'Национален регистър на историческите места';

  @override
  String get place_textCredit => 'Текст: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Прочети в Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Снимка: $author, $licence';
  }

  @override
  String get search_hint => 'Търсене на места, адреси или координати';

  @override
  String get search_noPlaces =>
      'Изтеглете „Интересни места“, за да търсите места. Координатите работят и без това.';

  @override
  String get search_noResults => 'Няма резултати';

  @override
  String search_near(String name) {
    return 'близо до $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Десетични градуси';

  @override
  String get coordFormat_degreesMinutes => 'Градуси и минути';

  @override
  String get coordFormat_dms => 'Градуси, минути, секунди';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Локатор Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Връх';

  @override
  String get poiKind_volcano => 'Вулкан';

  @override
  String get poiKind_saddle => 'Седловина';

  @override
  String get poiKind_pass => 'Проход';

  @override
  String get poiKind_spring => 'Извор';

  @override
  String get poiKind_hotSpring => 'Горещ извор';

  @override
  String get poiKind_waterfall => 'Водопад';

  @override
  String get poiKind_cave => 'Пещера';

  @override
  String get poiKind_arch => 'Скална арка';

  @override
  String get poiKind_glacier => 'Ледник';

  @override
  String get poiKind_rock => 'Скала';

  @override
  String get poiKind_cliff => 'Отвесна скала';

  @override
  String get poiKind_beach => 'Плаж';

  @override
  String get poiKind_trailhead => 'Начало на пътека';

  @override
  String get poiKind_campground => 'Къмпинг';

  @override
  String get poiKind_picnicSite => 'Място за пикник';

  @override
  String get poiKind_hut => 'Хижа';

  @override
  String get poiKind_shelter => 'Заслон';

  @override
  String get poiKind_drinkingWater => 'Питейна вода';

  @override
  String get poiCaveat_spring => 'Може да е пресъхнал или опасен';

  @override
  String get poiCaveat_drinkingWater => 'Може да е спряна';

  @override
  String get poiKind_toilets => 'Тоалетна';

  @override
  String get poiKind_viewpoint => 'Панорамна площадка';

  @override
  String get poiKind_attraction => 'Забележителност';

  @override
  String get poiKind_observatory => 'Обсерватория';

  @override
  String get poiKind_zoo => 'Зоопарк';

  @override
  String get poiKind_themePark => 'Увеселителен парк';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Рудник';

  @override
  String get poiKind_mineShaft => 'Минна шахта';

  @override
  String get poiKind_adit => 'Минна галерия';

  @override
  String get poiKind_ghostTown => 'Град призрак';

  @override
  String get poiKind_ruins => 'Руини';

  @override
  String get poiKind_monument => 'Паметник';

  @override
  String get poiKind_memorial => 'Мемориал';

  @override
  String get poiKind_fort => 'Крепост';

  @override
  String get poiKind_historic => 'Историческо място';

  @override
  String get poiKind_rangerStation => 'Рейнджърски пост';

  @override
  String get poiKind_visitorCenter => 'Посетителски център';

  @override
  String get poiKind_hospital => 'Болница';

  @override
  String get poiKind_police => 'Полиция';

  @override
  String get poiKind_fireStation => 'Пожарна';

  @override
  String get poiKind_emergencyPhone => 'Авариен телефон';

  @override
  String get poiKind_fuel => 'Бензиностанция';

  @override
  String get poiKind_restArea => 'Място за почивка';

  @override
  String get poiKind_travelCenter => 'Крайпътен комплекс';

  @override
  String get poiKind_museum => 'Музей';

  @override
  String get poiKind_city => 'Град';

  @override
  String get poiKind_town => 'Населено място';

  @override
  String get poiKind_locality => 'Местност';

  @override
  String get poiKind_lake => 'Езеро';

  @override
  String get poiKind_river => 'Река';

  @override
  String get poiKind_valley => 'Долина';

  @override
  String get poiKind_range => 'Планинска верига';

  @override
  String get poiKind_trail => 'Пътека';

  @override
  String get poiKind_dirtRoad => 'Черен път';

  @override
  String get poiKind_road => 'Път';

  @override
  String get poiKind_address => 'Адрес';

  @override
  String get poiKind_place => 'Място';

  @override
  String get offlineMaps_kindRouting => 'Планиране на маршрути';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Маршрути по пътеки, черни и асфалтирани пътища';

  @override
  String get offlineMaps_kindPoi => 'Интересни места';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Места за търсене, с текст от Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Адреси';

  @override
  String get offlineMaps_kindAddressesDetail => 'Адреси на сгради за търсене';

  @override
  String get offlineMaps_useDrive => 'Използвай диск';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Карти от диска $name, от $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Обратно към интернет';

  @override
  String get offlineMaps_keepOpen =>
      'Инсталиране от диска. Не затваряйте MeshTrax.';

  @override
  String get offlineMaps_driveRemoved =>
      'Дискът беше премахнат. Показват се картите от интернет.';

  @override
  String get offlineMaps_readingDrive => 'Четене на диска…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Там няма карти на MeshTrax. Изберете папката MeshTrax-maps на диска.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Дискът не може да бъде прочетен: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      'Да се спре ли инсталирането от диска?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Вече инсталираното остава на това устройство.';

  @override
  String get offlineMaps_stopDrive => 'Спри';

  @override
  String get offlineMaps_keepInstalling => 'Продължи';

  @override
  String offlineMaps_install(String size) {
    return 'Инсталирай $size';
  }

  @override
  String get offlineMaps_installTotal => 'Инсталирай';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Това устройство има по-нови данни за маршрути от диска.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Данните за маршрути на диска не покриват всички региони на това устройство.';

  @override
  String get offlineMaps_kindWaterRouting => 'Планиране на маршрути по вода';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Маршрути по вода';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Маршрути по вода. Изтегля се и морската карта.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Маршрути по вода. Морската карта също се обновява.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Преизгражда се за новите карти';

  @override
  String get map_search => 'Търсене';

  @override
  String get map_fullScreen => 'Цял екран';

  @override
  String get map_leaveFullScreen => 'Изход от цял екран';

  @override
  String get map_fullScreenHintBack =>
      'За изход от цял екран натиснете „Назад“ или същия бутон.';

  @override
  String get map_fullScreenHintTap =>
      'За изход от цял екран докоснете същия бутон.';

  @override
  String get map_fullScreenHintKey =>
      'За изход от цял екран натиснете Esc или щракнете върху същия бутон.';

  @override
  String get route_fromHere => 'Маршрут оттук';

  @override
  String get route_startSet =>
      'Началната точка на маршрута е зададена. Сега изберете къде да отидете.';

  @override
  String get route_noStart =>
      'Няма начална точка. Докоснете и задръжте картата, после изберете „Маршрут оттук“.';

  @override
  String get route_noData =>
      'Изтеглете „Планиране на маршрути“ за този регион от „Офлайн карти“.';

  @override
  String get route_pin => 'Поставен маркер';

  @override
  String get water_yourBoat => 'Вашата лодка';

  @override
  String get water_yourBoatIntro =>
      'Всеки маршрут по вода се съобразява с тези данни. Можете да ги промените по-късно в „Опции за маршрута“.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'газене $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance от брега';
  }

  @override
  String water_boatMast(String height) {
    return 'мачта $height';
  }

  @override
  String get water_classRestricted => 'Район с ограничения';

  @override
  String get water_classCaution => 'Предупредителен район';

  @override
  String get water_classMilitary => 'Военен район';

  @override
  String get water_classAnchorage => 'Котвена стоянка';

  @override
  String get water_classDumping => 'Район за изхвърляне';

  @override
  String get water_classTrafficLane => 'Платно за движение';

  @override
  String get water_classSeparation => 'Разделителна зона';

  @override
  String get water_classPrecautionary => 'Район за повишено внимание';

  @override
  String get water_classInshoreTraffic => 'Зона за крайбрежно плаване';

  @override
  String get water_classMarineFarm => 'Морска ферма';

  @override
  String get water_classBridge => 'Мост';

  @override
  String get water_classCable => 'Въздушен кабел';

  @override
  String get water_classPipe => 'Въздушен тръбопровод';

  @override
  String get water_classConveyor => 'Конвейер';

  @override
  String get water_classGate => 'Врата';

  @override
  String get water_movedLand => 'тази точка е на суша или извън картите';

  @override
  String get water_movedShallow => 'там е твърде плитко';

  @override
  String get water_movedHazard =>
      'наблизо има опасност на дълбочина, твърде малка за лодката';

  @override
  String get water_movedNoEntry => 'там влизането е забранено';

  @override
  String get water_movedMast => 'там нещо е по-ниско от мачтата';

  @override
  String water_startMoved(String distance, String why) {
    return 'Започва на $distance от избраната точка: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Завършва на $distance от избраната точка: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Маршрутът завършва на $distance преди $destination: по карта дълбочината е $band. Минават съдове с газене до $draft.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Маршрутът завършва на $distance преди $destination: по карта дълбочината е $band, твърде плитко за преминаване.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Маршрутът завършва на $distance преди $destination: $objects — твърде ниско за мачтата.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Маршрутът завършва на $distance преди $destination: на картите няма вода, която да ги свързва.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Маршрутът завършва на $distance преди $destination: твърде дълъг за един маршрут. Планирайте го на части.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Най-малка дълбочина: по карта $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Най-малка височина за преминаване $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Най-малка височина за преминаване $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'По-плитко от $depth';
  }

  @override
  String get water_poorSurvey => 'Слабо проучено';

  @override
  String get water_needsOpening => 'трябва да се отвори';

  @override
  String get water_magneticModelOld =>
      'Пеленги по магнитен модел, валиден до 2030 г.';

  @override
  String water_couldntKeep(String distance) {
    return 'По-близо от $distance до брега';
  }

  @override
  String get water_onTheWay => 'По пътя';

  @override
  String water_stretch(String length, String from) {
    return '$length, от $from по маршрута';
  }

  @override
  String get water_speed => 'Скорост';

  @override
  String get water_draft => 'Газене';

  @override
  String get water_underKeel => 'Запас под кила';

  @override
  String get water_preferDepth => 'Предпочитана дълбочина';

  @override
  String get water_none => 'Няма';

  @override
  String get water_mastHeight => 'Височина на мачтата';

  @override
  String get water_offLand => 'Разстояние от брега';

  @override
  String get water_avoidLanes => 'Платна за движение';

  @override
  String get water_avoidSecurity => 'Зони за сигурност';

  @override
  String get water_avoidOpening => 'Подвижни мостове';

  @override
  String get water_notForNavigation => 'Не е за навигация';

  @override
  String get water_noData =>
      'Изтеглете „Планиране на маршрути по вода“ за този район с морски карти от „Офлайн карти“.';

  @override
  String water_routingMissing(String area) {
    return 'Маршрутите по вода за $area не са на този телефон.';
  }

  @override
  String get route_onLand => 'Маршрут по суша';

  @override
  String get route_onWater => 'Маршрут по вода';

  @override
  String get water_noTiles => 'Тук няма маршрути по вода';

  @override
  String get water_mixedBuilds =>
      'Обновете маршрутите по вода в „Офлайн карти“: районите им са от различни версии.';

  @override
  String get water_noWater => 'Тук няма вода, по която лодката да мине';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Под $count отвора без височина на картата',
      one: 'Под 1 отвор без височина на картата',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Формат на координатите';

  @override
  String get map_copyPosition => 'Копирай координатите';

  @override
  String get sheet_copyKey => 'Копирай ключа';

  @override
  String get poiKind_park => 'Парк';

  @override
  String get poiKind_protectedArea => 'Защитена територия';

  @override
  String get common_more => 'Повече';

  @override
  String get common_less => 'По-малко';

  @override
  String get locationSharing_noPosition =>
      'Радиото ви още няма местоположение, затова никой не го вижда';

  @override
  String get locationSharing_adverts => 'Местоположение в анонсите';

  @override
  String get dialog_positionHint => 'Поставете координати или линк към карта';

  @override
  String get dialog_positionUnreadable => 'Тук не може да се разчете позиция';

  @override
  String get locationSharing_share => 'Споделяй местоположението ми';

  @override
  String get chats_advertise => 'Обявяване';

  @override
  String get tray_drawing => 'Рисунка';

  @override
  String get drawing_tabDraw => 'Рисуване';

  @override
  String get drawing_tabPaste => 'Поставяне';

  @override
  String get drawing_toolPen => 'Писалка';

  @override
  String get drawing_toolLine => 'Линия';

  @override
  String get drawing_toolRect => 'Правоъгълник';

  @override
  String get drawing_toolCircle => 'Кръг';

  @override
  String get drawing_toolEllipse => 'Елипса';

  @override
  String get drawing_toolArrow => 'Стрелка';

  @override
  String get drawing_undo => 'Отмени';

  @override
  String get drawing_caption => 'Надпис';

  @override
  String get drawing_captionHint => 'По избор, показва се под рисунката';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max байта';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count точки',
      one: '1 точка',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Всички нарисувани точки са запазени.';

  @override
  String drawing_simplified(String percent) {
    return 'Опростено: отклонението на линиите е до $percent% от размера на рисунката.';
  }

  @override
  String get drawing_tooDetailed =>
      'Рисунката е твърде подробна за едно съобщение дори след опростяване. Отменете един щрих или използвайте фигури, които заемат много по-малко място.';

  @override
  String get drawing_empty => 'Рисувайте с пръст или изберете фигура.';

  @override
  String get drawing_pasteHint =>
      'Поставете SVG файл или данни за контур, напр. M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Използвай този SVG';

  @override
  String get drawing_pasteNote =>
      'Цветовете и запълванията не се предават: изпращат се само линии, а получателят ги вижда в своя цвят на писалката.';

  @override
  String get drawing_pasteEmpty => 'Първо поставете SVG или данни за контур.';

  @override
  String get drawing_pasteTooBig =>
      'Това е твърде голямо или твърде подробно, за да се прочете. Поставете по-малък SVG.';

  @override
  String get drawing_pasteUnreadable =>
      'Това не е SVG, който приложението може да прочете.';

  @override
  String get drawing_pasteNothing => 'В този SVG няма нищо видимо за рисуване.';

  @override
  String get drawing_copySvg => 'Копирай SVG';

  @override
  String get appSettings_drawings => 'Рисунки';

  @override
  String get appSettings_drawingsSubtitle =>
      'Изображения, изпращани като SVG, и как изглеждат тук';

  @override
  String get drawingSettings_show => 'Показвай рисунките';

  @override
  String get drawingSettings_showSubtitle =>
      'Когато е изключено, вместо тях се показва SVG кодът';

  @override
  String get drawingSettings_penColor => 'Цвят на писалката';

  @override
  String get drawingSettings_colorCode => 'Код на цвета';

  @override
  String get drawingSettings_lineWidth => 'Дебелина на линията';

  @override
  String get drawingSettings_glow => 'Сияние';

  @override
  String get drawingSettings_scanlines => 'Сканиращи линии';

  @override
  String get drawing_toolRoute => 'Маршрут';

  @override
  String get drawing_toolX => 'Знак X';

  @override
  String get drawing_routeHint =>
      'Докосвайте, за да добавяте точки. Докоснете последната точка отново, за да завършите.';

  @override
  String get drawing_mapNone => 'Без карта';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Рисувай тук';

  @override
  String get drawing_moveMap => 'Премести картата';

  @override
  String get drawing_mapHint =>
      'Преместете и мащабирайте картата до мястото, после докоснете „Рисувай тук“.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance в ширина';
  }

  @override
  String get drawing_mapNotDownloaded => 'Тази област не е изтеглена';

  @override
  String get listFilter_hopsAway => 'Брой скокове';

  @override
  String get listFilter_lastHeard => 'Последно чут';

  @override
  String get listFilter_heardAnyTime => 'По всяко време';

  @override
  String get listFilter_heardHour => 'Последната минута';

  @override
  String get listFilter_heardTwoDays => 'Последните 48 часа';

  @override
  String get listFilter_heardWeek => 'Последните 7 дни';

  @override
  String settings_radioFirmware(String version) {
    return 'Фърмуер на радиото $version';
  }

  @override
  String get settings_locationTapMap =>
      'Докоснете картата, за да зададете позицията, или въведете числата.';

  @override
  String get settings_locationGpsNote =>
      'При включен GPS радиото заменя тази позиция, щом GPS определи местоположение.';

  @override
  String get settings_gpsSleep => 'Заспиване на GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Винаги включен';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Събужда се на всеки $count минути',
      one: 'Събужда се всяка минута',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Събужда се на всеки $count часа',
      one: 'Събужда се всеки час',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Пести енергия. Позицията може да е толкова стара.';

  @override
  String get settings_gpsSleepFailed => 'Радиото не промени заспиването на GPS';

  @override
  String get settings_gpsSleepTrax =>
      'TRAX го държи включен, докато не излезете';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count скока',
      one: '1 скок',
      zero: 'Директно',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Пряка видимост';

  @override
  String get los_reachFromMe => 'Радиообхват от мен';

  @override
  String get los_lineFromMe => 'Пряка видимост от мен';

  @override
  String get los_reachFromHere => 'Радиообхват оттук';

  @override
  String los_reachFrom(String name) {
    return 'Радиообхват от $name';
  }

  @override
  String get los_reach => 'Радиообхват';

  @override
  String get los_clear => 'Свободно';

  @override
  String get los_marginal => 'На ръба';

  @override
  String get los_blocked => 'Блокирано';

  @override
  String get los_cantTell => 'Неясно';

  @override
  String get los_checking => 'Проверка…';

  @override
  String get los_failed => 'Пряката видимост не можа да бъде изчислена тук.';

  @override
  String get los_pickTarget => 'Докоснете човек или място на картата.';

  @override
  String get los_noPosition =>
      'Местоположението ви още не е известно. Докоснете картата, за да започнете оттам.';

  @override
  String get los_nothingInWay => 'Нищо не пречи.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Теренът на $distance от вас е $height над линията.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Теренът на $distance от началото е $height над линията.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Теренът на $distance от вас стига на $height от линията.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Теренът на $distance от началото стига на $height от линията.';
  }

  @override
  String get los_higherHelps => 'Помага по-високо място или по-висока антена.';

  @override
  String los_noContours(String length) {
    return 'Няма хоризонтали за $length от тази линия.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Няма хоризонтали за $length от тази линия ($regions).';
  }

  @override
  String get los_noContoursArea => 'Няма хоризонтали за част от тази област.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Няма хоризонтали за част от тази област ($regions).';
  }

  @override
  String get los_noHeightData =>
      'Все още няма данни за височината в тази област.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Изтегли хоризонтали за $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Изтеглете хоризонталите тук преди пътуването (нужен е интернет).';

  @override
  String get los_spotBelowLowest =>
      'Под морското равнище: височина неизвестна.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name е под морското равнище: височина неизвестна.';
  }

  @override
  String get los_youBelowLowest =>
      'Вие сте под морското равнище: височина неизвестна. При включен GPS се ползва височината на радиото.';

  @override
  String get los_noLinesNear =>
      'Няма хоризонтали близо до този край: височина неизвестна.';

  @override
  String get los_from => 'От';

  @override
  String get los_to => 'До';

  @override
  String get los_thisRadio => 'Това радио';

  @override
  String get los_me => 'Аз';

  @override
  String los_meAgo(String age) {
    return 'Аз, $age';
  }

  @override
  String get los_meByHand => 'Аз, местоположение зададено ръчно';

  @override
  String get los_meNotYetGps => 'Аз, местоположението още не е обновено от GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Антена';

  @override
  String get los_handHeld => 'Ръчна';

  @override
  String get los_vehicle => 'На автомобил';

  @override
  String get los_raised => 'Издигната';

  @override
  String get los_raisedTitle => 'Издигната антена';

  @override
  String get los_raisedLabel => 'Височина над земята';

  @override
  String get los_terrainOnly => 'Само терен, по вашите хоризонтали.';

  @override
  String los_credits(String credits) {
    return 'Височини: $credits';
  }

  @override
  String get los_aboutTitle => 'За пряката видимост';

  @override
  String get los_helpBody =>
      'Отговорът се базира само на терена, прочетен от изтеглените от вас хоризонтали. Той не знае нищо за дървета, сгради, хора, електропроводи или други антени, а един връх може да е до една хоризонтала по-висок от начертаното.\n\n„Свободно“ означава, че теренът не пречи. Това не гарантира, че съобщението ще стигне. „На ръба“ означава, че теренът се доближава до линията. „Блокирано“ означава, че теренът пречи: съобщението все пак може да мине над един нисък хребет, но не разчитайте на това.\n\nИзпробвайте го на място със своите радиостанции, преди да разчитате на него.';

  @override
  String los_reachShaded(String distance) {
    return 'Оцветено: теренът не пречи на ръчно радио, до $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Част от терена не може да се изчисли (под морското равнище), затова не е оцветена.';

  @override
  String get los_reachTapHint =>
      'Докоснете картата или име за пряката видимост дотам.';

  @override
  String get los_positionGuessed => 'Предполагаема позиция';

  @override
  String los_positionGuessedVia(String names) {
    return 'Предполагаема позиция (чрез $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Виж по-далеч ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Няма никого с местоположение в радиус $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Хоризонтали за пряка видимост';

  @override
  String get contacts_deleteComesBack =>
      'Радиото запазва този вид контакт само, така че той ще се върне следващия път, когато бъде чут.';

  @override
  String get tray_contact => 'Контакт';

  @override
  String get shareContact_title => 'Споделяне на контакт';

  @override
  String get shareContact_myContact => 'Моят контакт';

  @override
  String get regions_title => 'Региони';

  @override
  String get regions_settingsSubtitle =>
      'Съобщенията на канал само в една област';

  @override
  String get regions_intro =>
      'Регионът държи съобщенията на канала при ретранслаторите, които обслужват една област. Ретранслатор, който не познава региона, не предава съобщението, затова използвайте имената, които използват ретранслаторите във вашата област.';

  @override
  String get regions_yourRegions => 'Вашите региони';

  @override
  String get regions_empty =>
      'Все още няма региони. Добавете името, което използват ретранслаторите във вашата област.';

  @override
  String get regions_add => 'Добавяне на регион';

  @override
  String get regions_nameLabel => 'Име на региона';

  @override
  String get regions_nameHelp =>
      'Главните букви имат значение: SF и sf са два различни региона.';

  @override
  String get regions_nameBadCharacter =>
      'Интервали, точки, запетаи и повечето препинателни знаци не са разрешени.';

  @override
  String get regions_nameTooLong => 'Твърде дълго: най-много 30 байта.';

  @override
  String get regions_nameExists => 'Вече е във вашия списък.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Използва се от $count канала',
      one: 'Използва се от 1 канал',
      zero: 'Никой канал не го използва',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Изтриване на $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count канала използват този регион. Те остават без регион.',
      one: '1 канал използва този регион. Той остава без регион.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Регион по подразбиране на радиото';

  @override
  String get regions_radioDefaultHelp =>
      'Записан в радиото. Използват го каналите без собствен регион, личните съобщения и адвертите, от всяко приложение.';

  @override
  String get regions_none => 'Няма';

  @override
  String get regions_radioNoAnswer =>
      'Радиото не прие промяната. Опитайте пак.';

  @override
  String get regions_inQr => 'Регион в QR кодовете на канали';

  @override
  String get regions_inQrSubtitle =>
      'Включено: QR кодът на канала носи неговия регион, а сканираният код задава региона, който носи.';

  @override
  String get regions_unsupported =>
      'Фърмуерът на това радио е твърде стар за региони.';

  @override
  String get channelRegion_title => 'Регион';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Няма (по подразбиране на радиото: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Навсякъде (без регион)';

  @override
  String get channelRegion_help =>
      'Съобщенията в този канал минават само през ретранслатори, които познават неговия регион.';

  @override
  String get channelRegion_manage => 'Управление на регионите';

  @override
  String channelRegion_qrLine(String name) {
    return 'Регион: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Кои региони предава този ретранслатор';

  @override
  String get repeaterRegions_reading => 'Четене на регионите на ретранслатора…';

  @override
  String get repeaterRegions_tooOld =>
      'Фърмуерът на този ретранслатор е твърде стар, за да се управляват регионите му тук. Нужна е 1.15 или по-нова.';

  @override
  String get repeaterRegions_noAnswer =>
      'Ретранслаторът не отговори. Опитайте пак.';

  @override
  String get repeaterRegions_noRegion => 'Повтаряне на съобщения без регион';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Повечето хора изпращат без регион. Изключено, този ретранслатор спира да предава техните съобщения.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Да спре ли повтарянето на съобщения без регион?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Никой наблизо, който не използва регион, вече няма да бъде повтарян от този ретранслатор.';

  @override
  String get repeaterRegions_turnOff => 'Изключване';

  @override
  String get repeaterRegions_own => 'Собствен регион на ретранслатора';

  @override
  String get repeaterRegions_ownHelp =>
      'Използват го неговите адверти, а и отговорите му, когато не знае в кой регион е дошла заявката.';

  @override
  String get repeaterRegions_onRepeater => 'Региони на този ретранслатор';

  @override
  String get repeaterRegions_empty =>
      'Все още няма региони. Съобщение с регион се повтаря тук едва след като регионът му бъде добавен.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'Списъкът на ретранслатора е дълъг и отговорът му е отрязан, затова тук може да липсват региони.';

  @override
  String get repeaterRegions_repeated => 'Повтаря се';

  @override
  String get repeaterRegions_notRepeated => 'Не се повтаря';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Премахване на $name от ретранслатора?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Ретранслаторът все още има региони под този. Първо премахнете тях.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Ретранслаторът отговори: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'От вашите региони';

  @override
  String get repeaterRegions_alreadyThere => 'Вече е на този ретранслатор.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Включване на региона $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Само наблизо (без ретранслатори)';

  @override
  String get channelRegion_nearby => 'Само наблизо';

  @override
  String get channelRegion_nearbyHelp =>
      'Чуват го само радиата в обхват. Изпраща се веднъж, без повторни опити.';

  @override
  String get channelRegion_nearbyTrip =>
      'Другите радиа няма да предават нататък отчетите на TRAX в този канал.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Региони: $names и съобщения без регион';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Региони: само $names, без съобщения без регион';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Без региони';

  @override
  String get nearbyRegions_nothing =>
      'Не повтаря нищо: нито региони, нито съобщения без регион';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · преди $ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ретранслатора наблизо',
      one: '1 ретранслатор наблизо',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier =>
      'Никой ретранслатор наблизо не го предава';

  @override
  String get regions_heardNearby => 'Чути от ретранслатори наблизо';

  @override
  String regions_nearbySpelling(String name) {
    return 'Ретранслаторите наблизо го пишат $name';
  }

  @override
  String get regions_useSpelling => 'Използване';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Непознат за вас (код $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Изпратено в $region · няма следа кой го е получил. Ретранслаторите, които не познават $region, го изхвърлят.';
  }

  @override
  String get myLocation_title => 'Моето местоположение';

  @override
  String get myLocation_onlyYou => 'Само вие';

  @override
  String get myLocation_people => 'Избраните от вас хора могат да питат';

  @override
  String get myLocation_everyone =>
      'Всички запазени в радиото ви могат да питат';

  @override
  String get myLocation_adverts => 'Във вашите обяви';

  @override
  String get myLocation_gpsNoFix => 'GPS вкл., още няма позиция';

  @override
  String get myLocation_radioGps => 'GPS на радиото';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Позиция преди $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Още няма позиция.';

  @override
  String get myLocation_offSaves => 'Изключването пести батерия.';

  @override
  String myLocation_lastFix(String time) {
    return 'Последна позиция в $time.';
  }

  @override
  String get myLocation_inAdverts => 'В моите обяви';

  @override
  String get myLocation_advertsHint => 'Всеки, който чува радиото ви';

  @override
  String get myLocation_advertsInfo =>
      'Обявите ви носят местоположението ви до всеки, който ги чуе: GPS позицията, а при изключен GPS — последната позиция или ръчно въведено местоположение. Изпращат се само когато вие изпратите обява или TRAX го направи.';

  @override
  String get myLocation_peopleWho => 'Кой може да пита';

  @override
  String get myLocation_nobody => 'Никой';

  @override
  String myLocation_allSaved(int count) {
    return 'Всички запазени в радиото ви ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Избери конкретни хора';

  @override
  String get myLocation_batterySensors => 'Батерия и сензори';

  @override
  String get myLocation_peopleHint =>
      'Те могат да питат радиото ви къде е и каква е батерията му.';

  @override
  String get myLocation_addSomeone => 'Добави човек';

  @override
  String myLocation_search(int count) {
    return 'Търсене в контактите ($count)';
  }

  @override
  String get myLocation_recent => 'Последни съобщения';

  @override
  String get myLocation_canAsk => 'Може да пита';

  @override
  String get myLocation_gpsFix => 'GPS позиция';

  @override
  String get myLocation_fix3d => '3D позиция';

  @override
  String get myLocation_fix2d => '2D позиция';

  @override
  String get myLocation_fixNow => 'Има позиция';

  @override
  String get myLocation_noFixNow => 'Няма позиция';

  @override
  String get myLocation_satellitesLabel => 'Използвани спътници';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count спътника',
      one: '1 спътник',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Търсене на позиция';

  @override
  String myLocation_searching(String time) {
    return 'Търси вече $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Период на GPS';

  @override
  String myLocation_every(String time) {
    return 'На всеки $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Следваща позиция';

  @override
  String myLocation_nextFix(String time) {
    return 'Следваща позиция след $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Превключвател на GPS';

  @override
  String get myLocation_switchedOff => 'Изключен на радиото';

  @override
  String get myLocation_locateNow => 'Определи сега';

  @override
  String get myLocation_locateFailed => 'GPS не се събуди';

  @override
  String get iconHelp_title => 'Какво означават иконите';

  @override
  String get iconHelp_tap => 'Докоснете икона в лентата, за да я отворите.';

  @override
  String get iconHelp_radio => 'Радио';

  @override
  String get iconHelp_battery => 'Батерия на радиото';

  @override
  String get iconHelp_batteryText => 'Докоснете, за да видите напрежението.';

  @override
  String get iconHelp_signal => 'Сигнал';

  @override
  String get iconHelp_signalText =>
      'Колко добре радиото ви чува най-добрия повторител наблизо. Докоснете за списъка.';

  @override
  String get iconHelp_repeaters => 'Чути повторители';

  @override
  String get iconHelp_repeatersText =>
      'Колко · кодът на най-добрия · преди колко време';

  @override
  String get iconHelp_traxOff => 'Режимът TRAX е изключен';

  @override
  String get iconHelp_traxOn => 'Режимът TRAX е включен';

  @override
  String get iconHelp_traxOnText => 'Радиото ви е на честотата на групата.';

  @override
  String get iconHelp_who => 'Моето местоположение: кой го вижда';

  @override
  String get iconHelp_people => 'Избраните от вас хора';

  @override
  String get iconHelp_peopleText => 'Те могат да питат радиото ви къде е.';

  @override
  String get iconHelp_advertsText => 'Всеки, който чува радиото ви.';

  @override
  String get iconHelp_gps => 'Моето местоположение: GPS на радиото';

  @override
  String get iconHelp_filled => 'Запълнена: GPS вкл.';

  @override
  String get iconHelp_outline => 'Контур: GPS изкл.';

  @override
  String get iconHelp_dashed => 'Пунктир: още няма GPS позиция';

  @override
  String get iconHelp_red => 'Червена: няма позиция, а някой може да го вижда';

  @override
  String get traxGuide_title => 'Как работи TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX споделя къде е всеки само чрез радиата ви: без мобилна мрежа, без повторители. Да кажем, че сте отпред, приятелите ви са зад вас, а утре ще се присъединят още хора.';

  @override
  String get traxGuide_beforeTitle => 'Преди тръгване';

  @override
  String get traxGuide_before =>
      'Създайте частен канал за пътуването. Всички се присъединяват към него, добавят се един друг като контакти и пишат в него веднъж.';

  @override
  String get traxGuide_trailheadTitle => 'В началото на маршрута';

  @override
  String get traxGuide_trailhead =>
      'Щом радиото ви има GPS позиция, докоснете отпечатъка от ботуш и „Превключи на TRAX“. Радиото ви преминава на честотата на групата, а другите получават „Да превключите ли и вие?“.';

  @override
  String get traxGuide_trailTitle => 'По маршрута';

  @override
  String get traxGuide_trail =>
      'Всеки телефон изпраща местоположението на радиото си в канала на пътуването на всяка минута-две, а от време на време и следата си. Бутонът с трима души на картата показва всички: колко далеч, в каква посока, кога са чути.';

  @override
  String get traxGuide_behindTitle => 'Приятели зад вас';

  @override
  String get traxGuide_behind =>
      'Всяко радио предава съобщенията на другите нататък, така че техните стигат до хората отпред през вас. Те ви виждат на картата като вашата икона; докосване показва следата ви, по която да вървят.';

  @override
  String get traxGuide_quietTitle => 'Някой мълчи?';

  @override
  String get traxGuide_quiet =>
      'В картичката им пише кога са чути за последно. Попитайте радиото им: то отговаря само, дори при изключен телефон.';

  @override
  String get traxGuide_joinTitle => 'Присъединяване на следващия ден';

  @override
  String get traxGuide_join =>
      'Добавете канала на пътуването. В настройките на TRAX изберете него, края на пътуването и „Голям обхват“, ако групата го използва. После превключете. Следите на всички от последните 2 дни пристигат малко по малко.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'В чата на пътуването докоснете +, после SOS. Групата получава местоположението ви на всеки 2 минути, докато не отмените.';

  @override
  String get traxGuide_endTitle => 'Когато пътуването приключи';

  @override
  String get traxGuide_end =>
      'MeshTrax ще ви подкани да излезете. Докато не го направите, обичайната mesh мрежа не ви чува.';

  @override
  String get traxGuide_iconsTitle => 'Иконите';

  @override
  String get traxGuide_member => 'Член, с иконата, която е избрал';

  @override
  String get traxGuide_memberText => 'Вашата е в настройките на TRAX.';

  @override
  String get traxGuide_old => 'Сива: GPS позицията им може да е стара';

  @override
  String get traxGuide_you => 'Вие';

  @override
  String get traxGuide_yourTrack => 'Вашата следа';

  @override
  String get traxGuide_theirTrack =>
      'Следата им, докато картичката им е отворена';

  @override
  String get traxGuide_tripChannel => 'Каналът на пътуването';

  @override
  String get traxGuide_tripChannelText =>
      'Първи в „Чатове“, докато TRAX е включен.';

  @override
  String get traxGuide_dontShowAgain => 'Да не се показва повече';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Импортирай';

  @override
  String get trex_importing => 'Импортиране…';

  @override
  String get trex_empty => 'Още няма TREX';

  @override
  String get trex_emptyHint =>
      'Импортирайте GPX файлове или zip архив с тях, за да ги виждате на картата и да ги следвате.';

  @override
  String get trex_search => 'Търсене в TREX';

  @override
  String get trex_sort => 'Сортиране';

  @override
  String get trex_sortNearMe => 'Близо до мен';

  @override
  String get trex_sortName => 'Име';

  @override
  String get trex_sortNewest => 'Най-нови';

  @override
  String get trex_sortLength => 'Дължина';

  @override
  String trex_importAdded(int count) {
    return 'Импортирани TREX: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Вече са в TREX: $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Възстановени са $count снимки',
      one: 'Възстановена е 1 снимка',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count снимки не можаха да бъдат прочетени',
      one: '1 снимка не можа да бъде прочетена',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count файла няма линия',
      one: 'В 1 файл няма линия',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count файла не можаха да бъдат прочетени',
      one: '1 файл не можа да бъде прочетен',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Няма какво да се импортира';

  @override
  String trex_away(String distance) {
    return 'На $distance от вас';
  }

  @override
  String trex_climbFact(String height) {
    return 'Изкачване $height';
  }

  @override
  String get trex_descent => 'Спускане';

  @override
  String trex_atLeast(String value) {
    return 'поне $value';
  }

  @override
  String get trex_noContours =>
      'Няма височини: тук няма изтеглени хоризонтали.';

  @override
  String get trex_downloadContours => 'Изтегли хоризонтали';

  @override
  String get trex_workingOutHeights => 'Изчисляване на височините…';

  @override
  String get trex_caveat =>
      'MeshTrax не знае за затваряния, отнесени пътища или кои пътища изискват 4x4.';

  @override
  String get trex_waypoints => 'Пътни точки';

  @override
  String trex_offLine(String distance) {
    return '$distance от TREX';
  }

  @override
  String get trex_follow => 'Следвай';

  @override
  String get trex_stopFollowing => 'Спри следването';

  @override
  String get trex_exportGpx => 'Експортирай GPX';

  @override
  String get trex_showOnMap => 'Покажи на картата';

  @override
  String get trex_rename => 'Преименувай';

  @override
  String get trex_colour => 'Цвят';

  @override
  String get trex_select => 'Избери';

  @override
  String trex_selected(int count) {
    return 'Избрани: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Да се изтрият ли $count TREX?',
      one: 'Да се изтрие ли този TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Това не може да бъде отменено.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count снимки също се изтриват. Това не може да бъде отменено.',
      one: 'Снимката му също се изтрива. Това не може да бъде отменено.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Не е експортирано';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Следвай от края';

  @override
  String get trex_turnAround => 'Обърни посоката';

  @override
  String get trex_waitingForPosition =>
      'Чака се позиция от GPS на радиото ви. Нужна му е открита гледка към небето.';

  @override
  String get trex_offWarning => 'Предупреждавай при отклонение от TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Звук, вибрация и известие, ако 30 с сте на повече от $distance от TREX';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Отново на TREX: $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Няма изтеглена карта за $distance от този TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Няма хоризонтали за $distance от този TREX';
  }

  @override
  String get trex_download => 'Изтегли';

  @override
  String get trex_saveMyTrack => 'Запази следата ми като TREX';

  @override
  String get trex_saveTrackTitle => 'Да се запази ли следата ви като TREX?';

  @override
  String get trex_saveTrackText =>
      'Линията зад вас, за да я следвате отново или да я споделите. Прекъсванията в нея остават празнини.';

  @override
  String get trex_sinceTrax => 'От началото на режим TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Последните $hours часа',
      one: 'Последния час',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Цялата следа: последните $hours ч';
  }

  @override
  String get trex_noTrackYet => 'Още няма следа за запазване';

  @override
  String trex_trackName(String when) {
    return 'Следа $when';
  }

  @override
  String get trex_alreadyKept => 'Вече е в TREX';

  @override
  String trex_savedAs(String name) {
    return 'Запазено като $name';
  }

  @override
  String get trex_open => 'Отвори';

  @override
  String get trex_fromTrax => 'От следата ви в TRAX';

  @override
  String get trex_edit => 'Редактирай';

  @override
  String get trex_editTitle => 'Редактиране на TREX';

  @override
  String get trex_undo => 'Отмени';

  @override
  String get trex_redo => 'Повтори';

  @override
  String get trex_editHint =>
      'Докоснете точка, за да я промените, линията — за да добавите точка, или задръжте, за да добавите пътна точка.';

  @override
  String get trex_pointHint =>
      'Докоснете картата, за да преместите тази точка.';

  @override
  String get trex_startHere => 'Начало тук';

  @override
  String get trex_endHere => 'Край тук';

  @override
  String get trex_splitHere => 'Раздели тук';

  @override
  String get trex_deletePoint => 'Изтрий точката';

  @override
  String get trex_keepTwoPoints => 'Линията трябва да има две точки';

  @override
  String trex_splitTitle(String name) {
    return 'Да се раздели ли $name тук?';
  }

  @override
  String get trex_splitText =>
      'Частта след тази точка става отделен TREX. Промените ви досега се запазват заедно с нея и след това не могат да бъдат отменени.';

  @override
  String get trex_split => 'Раздели';

  @override
  String trex_splitPartName(String name) {
    return '$name, част 2';
  }

  @override
  String get trex_splitDone => 'Разделено на две';

  @override
  String get trex_join => 'Присъедини друг TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Да се присъедини ли $name към края?';
  }

  @override
  String get trex_joinStraight => 'С права отсечка между тях';

  @override
  String get trex_joinGap => 'С празнина между тях';

  @override
  String get trex_joinButton => 'Присъедини';

  @override
  String get trex_waypoint => 'Пътна точка';

  @override
  String get trex_waypointName => 'Име';

  @override
  String get trex_waypointNote => 'Бележка';

  @override
  String get trex_change => 'Промени';

  @override
  String get trex_move => 'Премести';

  @override
  String get trex_waypointMoveHint =>
      'Докоснете картата там, където да бъде пътната точка.';

  @override
  String get trex_leaveTitle => 'Изход без запазване?';

  @override
  String trex_leaveText(String name) {
    return 'Промените ви в $name ще бъдат загубени.';
  }

  @override
  String get trex_keepEditing => 'Продължи редакцията';

  @override
  String get trex_leave => 'Излез';

  @override
  String get trex_new => 'Нов TREX';

  @override
  String get trex_newTitle => 'Нов TREX';

  @override
  String get trex_newName => 'Нов TREX';

  @override
  String get trex_nameTitle => 'Наименувайте този TREX';

  @override
  String get trex_noRouteHere =>
      'Тук няма път по пътища и пътеки: права отсечка';

  @override
  String get trex_findingWay => 'Търсене на пътя…';

  @override
  String get trex_buildFirstHint => 'Докоснете картата там, където започва.';

  @override
  String get trex_buildNextHint => 'Докоснете картата за следващата точка.';

  @override
  String get trex_noRoutingData =>
      'Няма изтеглени данни за маршрути, затова отсечките са прави.';

  @override
  String trex_offPaths(String distance) {
    return '$distance извън пътища и пътеки';
  }

  @override
  String get trex_straight => 'Права линия';

  @override
  String get trex_backToStart => 'Обратно към началото';

  @override
  String get trex_returnSameWay => 'Връщане по същия път';

  @override
  String get trex_saveFailed => 'TREX не можа да се запази. Опитайте отново.';

  @override
  String trex_redoLastAs(String type) {
    return 'Последната отсечка отново: $type';
  }

  @override
  String get trex_leaveNewText => 'Този нов TREX ще бъде загубен.';

  @override
  String get trex_saveRoute => 'Запази като TREX';

  @override
  String trex_routeName(String destination) {
    return 'До $destination';
  }

  @override
  String get trex_buildModeHint =>
      'С бутоните по-долу изберете как да се стигне дотам.';

  @override
  String get trex_share => 'Сподели';

  @override
  String get trex_shareOn => 'Сподели в канал';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Да се сподели ли $name в $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      one: '1 пакет',
    );
    return '$_temp0, горе-долу колкото снимка. Всеки в канала, който има MeshTrax, може да го запази. Бележките и снимките му остават на този телефон.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel е хаштаг канал: всеки, който знае името му, може да прочете този маршрут с началото, края и пътните му точки. Само MeshTrax го показва, така че повечето хора там няма да го видят, но всеки повторител го изпраща отново целия.';
  }

  @override
  String get trex_noChannel =>
      'TREX се изпращат в частни и хаштаг канали. Добавете такъв канал, за да споделите.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Последните $count пътни точки не се побират, затова не се изпращат.',
      one: 'Последната пътна точка не се побира, затова не се изпраща.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Свържете радио, за да споделите';

  @override
  String get trex_radioTooOld =>
      'Фърмуерът на това радио е твърде стар, за да споделя TREX. Нужна е версия 1.15 или по-нова.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Пакет $packet от $packets';
  }

  @override
  String get trex_notSent => 'Не е изпратено';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count пътни точки',
      one: '1 пътна точка',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'От $name';
  }

  @override
  String get trex_saved => 'Запазено';

  @override
  String get trex_cantRead => 'Този TREX не може да бъде прочетен';

  @override
  String get trex_waitTitle => 'Изчакайте, преди да споделите';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Изчакайте $minutes минути',
      one: 'Изчакайте една минута',
    );
    return '$_temp0: на честотите на MeshCore снимките и TREX през повторители делят ефира.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX от $name: $have от $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance пред вас по TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance зад вас по TREX';
  }

  @override
  String get trex_withYou => 'До вас по TREX';

  @override
  String get trex_gpsOff =>
      'GPS на радиото ви е изключен, затова няма напредък';

  @override
  String get trex_notConnectedFollow => 'Свържете радиото си, за да следвате';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Радиото не е свързано · последна позиция $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Последна позиция: $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Остават $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return 'Изминати $distance';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance до $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Посока: $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Извън TREX: $distance от $name. Посока: $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Следването на $name е спряно';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Следване на $name в обратна посока';
  }

  @override
  String trex_followingName(String name) {
    return 'Следване на $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX са следите зад вас. TREX са маршрутите пред вас.';

  @override
  String get trexGuide_title => 'Как работи TREX';

  @override
  String get trexGuide_lead =>
      'TRAX са следите зад хората. TREX са маршрутите, които те следват: линия на картата, пътните ѝ точки и височините ѝ.';

  @override
  String get trexGuide_getTitle => 'Откъде да вземете';

  @override
  String get trexGuide_get =>
      'Импортирайте GPX файлове или zip архив с тях, запазете следата си от TRAX, създайте TREX точка по точка с „Нов TREX“ или запазете такъв, споделен от приятел в чат.';

  @override
  String get trexGuide_followTitle => 'Следвайте го';

  @override
  String get trexGuide_follow =>
      'Докоснете TREX, после „Следвай“. Лентата над картата показва колко остава и следващата пътна точка. „Следвай от края“ е за обратната посока.';

  @override
  String get trexGuide_offTitle => 'Извън TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Ако 30 с сте на повече от $distance от него, телефонът ви предупреждава и казва в коя посока е. Работи по GPS на радиото ви: при изключен GPS или стара позиция лентата го казва и не предупреждава.';
  }

  @override
  String get trexGuide_straightTitle => 'Пунктирни отсечки';

  @override
  String get trexGuide_straight =>
      'Пунктирната отсечка върви направо, извън пътищата: през сухо дере, дюни или открит терен. Нищо не гарантира, че там може да се мине.';

  @override
  String get trexGuide_heightsTitle => 'Височини';

  @override
  String get trexGuide_shareOn =>
      '„Сподели“ изпраща TREX по радиото в частен или хаштаг канал, на няколко пакета, с темпото на снимка. В хаштаг канал всеки, който знае името му, може да прочете маршрута.';

  @override
  String get trexGuide_heights =>
      'Изкачването и профилът на височините идват от изтеглените ви хоризонтали, а не от файла, така че всеки TREX се измерва по един и същи начин.';

  @override
  String get trexGuide_shareTitle => 'Споделете го';

  @override
  String get trexGuide_photosTitle => 'Снимки';

  @override
  String get trexGuide_photos =>
      'Добавяйте снимки към TREX от картичката му — те се поставят там, където са направени. Снимка, направена в MeshTrax, се запазва и в снимките на телефона. Снимките не влизат в резервните копия: експортът „GPX със снимки“ ги пази заедно с TREX.';

  @override
  String get trex_sendAgain => 'Изпрати отново';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX от $name не пристигна изцяло ($have от $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Сподели TREX';

  @override
  String get trex_openTrex => 'Отвори TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$distance по $name';
  }

  @override
  String get trex_selectAll => 'Избери всички';

  @override
  String trex_importCouldntRead(String names) {
    return 'Не можаха да се прочетат: $names';
  }

  @override
  String get trex_symbolPlace => 'Място';

  @override
  String get trex_symbolFlag => 'Флаг';

  @override
  String get trex_symbolCamp => 'Лагер';

  @override
  String get trex_symbolWater => 'Вода';

  @override
  String get trex_symbolLodge => 'Хижа или заслон';

  @override
  String get trex_symbolMine => 'Мина';

  @override
  String get trex_symbolInfo => 'Информация';

  @override
  String get trex_colourPurple => 'Лилав';

  @override
  String get trex_colourPink => 'Розов';

  @override
  String get trex_colourTeal => 'Синьозелен';

  @override
  String get trex_colourBrown => 'Кафяв';

  @override
  String get trex_colourOlive => 'Маслинен';

  @override
  String get trex_colourIndigo => 'Индиго';

  @override
  String get trex_photos => 'Снимки';

  @override
  String get trex_addPhoto => 'Добави снимка';

  @override
  String get trex_photoUntitled => 'Снимка';

  @override
  String get trex_openPhoto => 'Отвори снимката';

  @override
  String get trex_takePhoto => 'Направи снимка';

  @override
  String get trex_fromPhotos => 'От галерията';

  @override
  String get trex_placePhotoTitle => 'Къде е направена?';

  @override
  String get trex_placeTaken => 'От данните на снимката';

  @override
  String get trex_placeHere => 'Където съм';

  @override
  String get trex_placeOnMap => 'Избери на картата';

  @override
  String trex_alongTrex(String distance) {
    return '$distance по TREX';
  }

  @override
  String get trex_photoCaption => 'Надпис';

  @override
  String get trex_add => 'Добави';

  @override
  String get trex_next => 'Напред';

  @override
  String get trex_photoBackupHint =>
      'Снимките не влизат в резервните копия: експортът „GPX със снимки“ ги запазва.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Добавена на $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance по маршрута';
  }

  @override
  String get trex_photoAdded => 'Снимката е добавена';

  @override
  String get trex_photoAddedSaved =>
      'Снимката е добавена и запазена в снимките на телефона';

  @override
  String get trex_photoNotKept => 'Снимката не можа да бъде запазена';

  @override
  String get trex_photoMissing => 'Снимката не е на този телефон';

  @override
  String get trex_photoMissingHint =>
      'Снимките не влизат в резервните копия. Експортът „GPX със снимки“ ги запазва.';

  @override
  String get trex_photoBringBack =>
      'Импортирайте zip архива от експорта „GPX със снимки“, за да я върнете.';

  @override
  String get trex_coverSet => 'Направи корица';

  @override
  String get trex_coverIs => 'Корица';

  @override
  String get trex_movePhoto => 'Премести';

  @override
  String get trex_deletePhotoTitle => 'Да се изтрие ли тази снимка?';

  @override
  String get trex_deletePhotoBody =>
      'Тя се премахва от TREX и от този телефон.';

  @override
  String get trex_placePickHint =>
      'Докоснете картата там, където е направена снимката.';

  @override
  String get trex_placeHereButton => 'Постави тук';

  @override
  String get trex_exportGpxOnly => 'Само GPX';

  @override
  String get trex_exportWithPhotos => 'GPX със снимки';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$distance по $name · добавена на $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Проверка при наблюдатели в $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Пита наблюдателите дали всяко изпращане тук е чуто';

  @override
  String get channelRegion_observersOff =>
      'Тук без проверки при наблюдатели и без повторно изпращане, ако съобщението е предадено само от един ретранслатор';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Никой наблюдател не чу последните изпращания тук ($count). Нов опит: $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Миниатюри от YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Показва картинка за връзки към YouTube в чатовете, изтеглена от YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Автоматично възпроизвеждане на GIF';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Изключено: GIF показва първия си кадър, докато не го докоснете';

  @override
  String get alert_warning => 'Метеорологично предупреждение';

  @override
  String get alert_watch => 'Възможно опасно време';

  @override
  String get alert_advisory => 'Метеорологично уведомление';

  @override
  String get alert_statement => 'Метеорологично съобщение';

  @override
  String get alert_general => 'Предупреждение';

  @override
  String alert_updated(String time) {
    return 'Обновено $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Отменено $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Отмяна от $name, непотвърдена';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Обновяване от $name, непотвърдено';
  }

  @override
  String get alert_test => 'Тест';

  @override
  String alert_relayedFrom(String source) {
    return 'От $source · препредадено';
  }

  @override
  String get alert_relayed => 'Препредадено предупреждение';

  @override
  String get weather_report => 'Времето';

  @override
  String weather_forecast(String period) {
    return 'Прогноза · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'ясно',
      'sunny': 'слънчево',
      'fair': 'предимно ясно',
      'partly': 'разкъсана облачност',
      'cloudy': 'облачно',
      'overcast': 'плътна облачност',
      'fog': 'мъгла',
      'frz_fog': 'преохладена мъгла',
      'mist': 'димка',
      'haze': 'омара',
      'smoke': 'дим',
      'dust': 'прах',
      'sand': 'пясък',
      'ash': 'пепел',
      'drizzle': 'ръмеж',
      'rain': 'дъжд',
      'showers': 'превалявания',
      'tstorm': 'гръмотевична буря',
      'snow': 'сняг',
      'blsnow': 'виелица',
      'sleet': 'суграшица',
      'frz_rain': 'леден дъжд',
      'hail': 'градушка',
      'wind': 'вятър',
      'funnel': 'фуниевиден облак',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky (слабо)';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky (силно)';
  }

  @override
  String get weather_skyLabel => 'Небе';

  @override
  String get weather_temperature => 'Температура';

  @override
  String weather_feelsLike(String value) {
    return 'Усеща се като $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Точка на роса $value';
  }

  @override
  String weather_high(String value) {
    return 'Максимална $value';
  }

  @override
  String weather_low(String value) {
    return 'Минимална $value';
  }

  @override
  String weather_sea(String value) {
    return 'Море $value';
  }

  @override
  String get weather_humidity => 'Влажност';

  @override
  String get weather_wind => 'Вятър';

  @override
  String weather_gusts(String speed) {
    return 'пориви до $speed';
  }

  @override
  String get weather_pressure => 'Налягане';

  @override
  String get weather_visibility => 'Видимост';

  @override
  String get weather_cloud => 'Облачност';

  @override
  String get weather_rain => 'Дъжд';

  @override
  String get weather_snow => 'Сняг';

  @override
  String get weather_rainChance => 'Вероятност за дъжд или сняг';

  @override
  String get weather_uv => 'UV индекс';

  @override
  String get weather_airQuality => 'Качество на въздуха';

  @override
  String get weather_lightning =>
      'Най-близката мълния през последните 15 минути';

  @override
  String get weather_waves => 'Вълни';

  @override
  String get weather_tide => 'Прилив и отлив';

  @override
  String get weather_river => 'Ниво на реката / ниво на наводнение';

  @override
  String get weather_space => 'Космическо време';

  @override
  String get weather_sun => 'Изгрев и залез';

  @override
  String get weather_station => 'Станция';

  @override
  String get weather_alertInForce => 'Действащо предупреждение';

  @override
  String get tray_voice => 'Гласово';

  @override
  String get voice_settingsTitle => 'Гласови съобщения';

  @override
  String voice_enableHint(String size) {
    return 'Записване, изпращане и слушане на гласови съобщения по радиото. Нужен е гласовият модел ($size) на този телефон.';
  }

  @override
  String get voice_modelTitle => 'Гласов модел';

  @override
  String voice_modelNeeded(String size) {
    return 'Нужен за записване и слушане на гласови съобщения: $size';
  }

  @override
  String get voice_downloadModel => 'Изтегли гласовия модел';

  @override
  String get voice_deleteModel => 'Изтрий гласовия модел';

  @override
  String get voice_deleteModelTitle => 'Да се изтрие ли гласовият модел?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Гласовите съобщения няма да могат да се записват или слушат, докато не го изтеглите отново ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Гласов модел ($index от $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Лиценз на гласовия модел ($index от $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Лицензи';
  }

  @override
  String get voice_licencesTitle => 'Лицензи на гласовия модел';

  @override
  String get voice_licencesIntro =>
      'Гласовите съобщения се кодират с Mimi на Kyutai (CC BY 4.0) и се изчистват от фонов шум с RNNoise на Xiph (BSD-3-Clause). Това са уведомленията и лицензите, които ги придружават.';

  @override
  String get voice_licencesMissing =>
      'Текстовете на лицензите се изтеглят заедно с гласовия модел.';

  @override
  String get voice_noiseFilter => 'Филтър за шум';

  @override
  String get voice_noiseFilterHint =>
      'Премахва фоновия шум, преди съобщението да бъде изпратено';

  @override
  String get voice_quality => 'Качество на звука';

  @override
  String get voice_qualityLow => 'Ниско';

  @override
  String get voice_qualityMedium => 'Средно';

  @override
  String get voice_qualityHigh => 'Високо';

  @override
  String get voice_qualityDrops =>
      'По-дългото съобщение минава на по-ниско качество, за да се побере';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Около $seconds с реч във всеки пакет';
  }

  @override
  String get voice_title => 'Гласово съобщение';

  @override
  String get voice_cantRead =>
      'Това гласово съобщение не може да бъде прочетено';

  @override
  String get voice_newer =>
      'Това гласово съобщение изисква по-нова версия на MeshTrax';

  @override
  String get voice_playOnPhone => 'Пуснете го на телефона си';

  @override
  String get voice_getVoice => 'Включи гласовите съобщения';

  @override
  String voice_getVoiceHint(String size) {
    return 'За да го чуете, на този телефон трябва гласовият модел: $size.';
  }

  @override
  String get voice_offHint =>
      'Гласовите съобщения са изключени на този телефон.';

  @override
  String get voice_getVoiceTitle => 'Да се включат ли гласовите съобщения?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax изтегля гласовия модел ($size), за да може да записва и пуска гласови съобщения. Не затваряйте MeshTrax, докато не приключи; изтеглянето се вижда и в „Настройки на приложението“ → „Съобщения“ → „Гласови съобщения“.';
  }

  @override
  String get voice_play => 'Пусни';

  @override
  String get voice_stop => 'Спри';

  @override
  String get voice_preparing => 'Подготвя се…';

  @override
  String voice_partial(int have, int count) {
    return '$have от $count пакета';
  }

  @override
  String get voice_noMemory =>
      'Няма достатъчно свободна памет. Затворете други приложения и опитайте отново.';

  @override
  String get voice_playFailed => 'Не можа да бъде пуснато';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Гласово съобщение от $name: $have от $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Гласовото съобщение от $name не пристигна изцяло ($have от $count)';
  }

  @override
  String get voice_playWhatCame => 'Пусни пристигналото';

  @override
  String get voice_notConnected =>
      'Свържете радио, за да изпратите гласово съобщение';

  @override
  String get voice_radioTooOld =>
      'Фърмуерът на това радио е твърде стар, за да изпраща гласови съобщения. Нужна е версия 1.15 или по-нова.';

  @override
  String get voice_waitTitle => 'Изчакайте, преди да изпратите';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Изчакайте $minutes минути',
      one: 'Изчакайте една минута',
    );
    return '$_temp0: на честотите на MeshCore снимките, TREX и гласовите съобщения през повторители делят ефира.';
  }

  @override
  String get voice_starting => 'Подготовка…';

  @override
  String get voice_recording => 'Записване';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · остават около $left';
  }

  @override
  String get voice_recordHint =>
      'Паузите се съкращават. Записът спира сам, когато съобщението се запълни.';

  @override
  String get voice_finishing => 'Завършване…';

  @override
  String get voice_full => 'Съобщението е запълнено';

  @override
  String voice_droppedTo(String quality) {
    return '$quality качество, за да се побере';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets пакета',
      one: '1 пакет',
    );
    return '$length в $_temp0 + възстановяващ пакет';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'След това снимките, TREX и гласовите съобщения през повторители чакат $minutes мин';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel е отворен канал: всеки, който се присъедини към него, може да чуе това.';
  }

  @override
  String get voice_send => 'Изпрати';

  @override
  String get voice_listen => 'Чуй';

  @override
  String get voice_again => 'Запиши отново';

  @override
  String get voice_nothingHeard => 'Не се чу реч';

  @override
  String get voice_noMicrophone =>
      'MeshTrax няма достъп до микрофона. Разрешете го в настройките на телефона.';

  @override
  String get voice_failed => 'Записът спря';

  @override
  String get repair_settingsTitle => 'Помощ на другите за останалото';

  @override
  String get repair_settingsHint =>
      'Когато на някого липсва част от снимка, гласово съобщение или TREX, които сте получили, телефонът ви може да му я изпрати. Първи изпраща телефонът, който е най-близо до него.';

  @override
  String get repair_offerTitle => 'Да помагате ли на другите за останалото?';

  @override
  String repair_offerBody(String channel) {
    return 'Снимките, гласовите съобщения и TREX пътуват по мрежата на малки части. Понякога част се губи и този, на когото липсва, докосва „Поискай останалото“.\n\nНякой в $channel току-що поиска, а телефонът ви има частите, които му липсват.\n\nВключете това и телефонът ви ще може да му изпраща тези части. Първи изпраща телефонът, който е най-близо до него, така че обикновено изпраща само един.\n\nОт време на време това отнема малко ефирно време на радиото ви. Можете да го промените по всяко време в Настройки.';
  }

  @override
  String get repair_notNow => 'Не сега';

  @override
  String get repair_turnOn => 'Включи';

  @override
  String keyClash_strip(int count) {
    return '$count контакта в радиото имат еднакво начало на ключа';
  }

  @override
  String get keyClash_title => 'Конфликт на ключове в радиото';

  @override
  String get keyClash_risk =>
      'Стандартните лични съобщения може да стигнат до грешния контакт или да се покажат в грешния чат';

  @override
  String keyClash_messaged(String when) {
    return 'Писали сте: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Не сте писали';

  @override
  String get keyClash_removeOthers => 'Премахни останалите от радиото';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Да се премахнат ли $names от радиото? Чатовете ви с тях също се изтриват.';
  }

  @override
  String keyClash_with(String names) {
    return 'Конфликт на ключа с $names';
  }

  @override
  String get gif_cantLoad => 'GIF не може да се зареди\nДокоснете за нов опит';

  @override
  String get gif_tapToLoad => 'Докоснете, за да заредите GIF';

  @override
  String get contacts_clockCorrected =>
      'Часовникът на подателя е грешен — показва се часът на получаване';

  @override
  String get appSettings_privacy => 'Поверителност';

  @override
  String get appSettings_termsOfUse => 'Условия за ползване';

  @override
  String get appSettings_noBlocked =>
      'Няма блокирани потребители. Задръжте съобщение, за да блокирате или докладвате подателя.';

  @override
  String get appSettings_blockedContact => 'Блокиран контакт';

  @override
  String get appSettings_blockedChannelSender => 'Блокиран подател в канал';

  @override
  String get appSettings_unblock => 'Отблокирай';

  @override
  String get appSettings_connection => 'Връзка';

  @override
  String get appSettings_autoConnect => 'Автоматично свързване при стартиране';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Автоматично свързване с последното Bluetooth устройство при отваряне на приложението. Прекъснете връзката от менюто, за да изберете друго устройство.';

  @override
  String get appSettings_autoFavorite =>
      'Автоматично добавяне в любими при чат';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Автоматично отбелязва контакт като любим, когато започнете чат с него. Радиото може да презапише контакт, който не е любим, затова е препоръчително това да остане включено.';

  @override
  String get appSettings_autoFavoriteOn =>
      'Автоматичното добавяне в любими е включено';

  @override
  String get appSettings_autoFavoriteOff =>
      'Автоматичното добавяне в любими е изключено';

  @override
  String get appSettings_inlineGifs => 'GIF в чата';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Показва връзките към Giphy като анимирани GIF в чата';

  @override
  String get appSettings_gifsAsLinks => 'Изпращане на GIF като връзки';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Изпраща https връзка към Giphy вместо код g:. Хората с приложения, които не разчитат кодове g:, могат да докоснат връзката, за да видят GIF.';

  @override
  String get signal_wait => 'Изчакайте';

  @override
  String notification_reacted(String emoji) {
    return 'Реагира с $emoji';
  }

  @override
  String get notification_sentGif => 'Изпрати GIF';

  @override
  String get notification_sentDrawing => 'Изпрати рисунка';

  @override
  String get background_title => 'MeshTrax работи';

  @override
  String get background_text => 'Поддържа връзката с радиото';

  @override
  String get background_channelName => 'MeshTrax във фонов режим';

  @override
  String get background_channelDescription =>
      'Поддържа MeshTrax да работи във фонов режим.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Премахва откритите контакти от това устройство.';

  @override
  String get discoveredContacts_includeRepeaters =>
      'Включително ретранслаторите';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'По-стари от $days дни',
      one: 'По-стари от 1 ден',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Изтрити са откритите контакти, по-стари от $days дни.',
      one: 'Изтрити са откритите контакти, по-стари от 1 ден.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Всички открити контакти';

  @override
  String get discoveredContacts_deletedAll =>
      'Всички открити контакти са изтрити.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed от $total неуспешни: $first',
      one: '1 от $total неуспешна: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Нов опит ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'през $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Неизвестен [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'напр. ab12';

  @override
  String get common_unknown => 'Неизвестно';

  @override
  String get backup_abortedNotConnected =>
      'Архивирането е прекъснато: радиото не е свързано';

  @override
  String backup_abortedTimeout(String step) {
    return 'Архивирането е прекъснато: $step не завърши навреме';
  }

  @override
  String get backup_stepChannelSync => 'синхронизацията на каналите';

  @override
  String get backup_stepContactSync => 'синхронизацията на контактите';

  @override
  String get backup_stepFullContactSync =>
      'пълната синхронизация на контактите';

  @override
  String get restore_identityNotAccepted =>
      'Ключът за самоличност на радиото не беше приет';

  @override
  String restore_notAccepted(String what) {
    return 'Не беше прието: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'Командата „$command“ не беше приета';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Командата „$command“ не получи отговор';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Каналът „$name“ не беше приет';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Каналът в слот $slot не беше приет';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Слот $slot за канал не беше изчистен';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Контактът „$name“ не беше приет';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Радиото не потвърди навреме възстановената самоличност';

  @override
  String get restore_contactsStillSyncing =>
      'Списъкът с контакти още се синхронизираше, когато възстановяването приключи';

  @override
  String channelHealth_noName(int slot) {
    return 'Слот $slot има ключ, но няма име.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Дублиран канал: слотове $slots използват един и същ ключ ($name). Изтрийте излишния слот.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Каналите $names имат еднакъв ефирен хеш — доставката работи, но очаквайте по-бавно декодиране и еднакво изглеждащ трафик за подслушващите.';
  }

  @override
  String get restore_whyNotInBackup => 'липсва в резервното копие';

  @override
  String get restore_whyUnsupported =>
      'не се поддържа от фърмуера на това радио';

  @override
  String get restore_whyOnOffOnly =>
      'това радио може само да го включва и изключва, а резервното копие позволява някои типове, но не и други';

  @override
  String get restore_whyNoWifi => 'това радио няма Wi‑Fi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Препредаването от радиото беше изключено: честотата от резервното копие не позволява препредаване';

  @override
  String get restore_wifiPasswordNote =>
      'Парола за Wi‑Fi (резервните копия никога не я пазят: въведете я в настройките на Wi‑Fi, след това рестартирайте радиото)';

  @override
  String get restore_labelRadioSettings => 'Радионастройки';

  @override
  String get restore_labelTxPower => 'Мощност на предаване';

  @override
  String get restore_labelPathHashSize => 'Размер на хеша на пътя';

  @override
  String get restore_labelTelemetryAdvert => 'Настройки за телеметрия и анонси';

  @override
  String get restore_labelAutoAddSettings =>
      'Настройки за автоматично добавяне на контакти';

  @override
  String get restore_labelFloodScope => 'Регион по подразбиране за разпращане';

  @override
  String get restore_labelTuning => 'Настройки за фина настройка';

  @override
  String restore_labelSetting(String key) {
    return 'Настройка $key';
  }

  @override
  String get restore_labelClientRepeat => 'Препредаване от радиото';

  @override
  String get restore_labelTelemetrySharing => 'Споделяне на телеметрия';

  @override
  String get restore_labelAutoAdd => 'Автоматично добавяне на контакти';

  @override
  String get restore_labelAutoAddHops =>
      'Ограничение на скоковете за автоматично добавяне';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Радионастройки $names';
  }

  @override
  String get restore_labelCliSettings => 'Настройки от командния ред';

  @override
  String get restore_labelWifi => 'Wi‑Fi';

  @override
  String get backup_notSavedTelemetry => 'споделяне на телеметрия';

  @override
  String get backup_notSavedAdvertLocation => 'местоположение в анонсите';

  @override
  String get backup_notSavedMultiAcks => 'многократни потвърждения';

  @override
  String get backup_notSavedAutoAdd => 'автоматично добавяне на контакти';

  @override
  String get backup_notSavedAutoAddHops =>
      'ограничение на скоковете за автоматично добавяне';

  @override
  String get backup_notSavedClientRepeat => 'препредаване от радиото';

  @override
  String get backup_notSavedPathHash => 'размер на хеша на пътя';

  @override
  String get backup_notSavedFloodScope =>
      'регион по подразбиране за разпращане';

  @override
  String get backup_notSavedTuning => 'фина настройка';

  @override
  String get backup_notSavedCli => 'настройки от командния ред';

  @override
  String get settings_infoFirmwareVersion => 'Версия на фърмуера';

  @override
  String get settings_infoProtocolVersion => 'Версия на протокола';

  @override
  String get settings_infoTransportType => 'Вид връзка';

  @override
  String get settings_infoCurrentTxPower => 'Текуща мощност на предаване';

  @override
  String get settings_infoMaxTxPower => 'Максимална мощност на предаване';

  @override
  String get settings_infoFrequency => 'Честота';

  @override
  String get settings_infoSpreadingFactor => 'Фактор на разпространение (SF)';

  @override
  String get settings_infoCodingRate => 'Скорост на кодиране (CR)';

  @override
  String get settings_pathHashSize => 'Размер на хеша на пътя';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Задайте размера на хеша на пътя (1–2 байта)';

  @override
  String get settings_forgetRoutes => 'Забравяне на всички маршрути';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Научава всеки маршрут наново с текущия размер на хеша на пътя. Следващото съобщение до всеки контакт се разпраща веднъж до цялата мрежа.';

  @override
  String get settings_purgeContacts => 'Изчистване на контакти';

  @override
  String get settings_purgeContactsSubtitle =>
      'Премахване на контактите, които не са любими, от устройството';

  @override
  String get settings_backUp => 'Архивиране на това радио';

  @override
  String get settings_backUpSubtitle =>
      'Запазване на самоличността, настройките, каналите и контактите на радиото и настройките на приложението във файл';

  @override
  String get settings_restore => 'Възстановяване на това радио';

  @override
  String get settings_restoreSubtitle =>
      'Настройване на радиото от файл с резервно копие';

  @override
  String get settings_noLearnedRoutes => 'Радиото няма научени маршрути.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'Радиото пази $routes научени маршрута',
      one: 'Радиото пази 1 научен маршрут',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes байта',
      one: '1 байт',
    );
    return '$_temp0, всеки с размера на хеша, с който е научен. Ако ги забравите, следващото съобщение до всеки контакт се разпраща веднъж до цялата мрежа и научава маршрута наново с $_temp1.';
  }

  @override
  String get settings_forget => 'Забрави';

  @override
  String get settings_forgettingRoutes => 'Забравяне на маршрутите…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Забравени са $count маршрута.',
      one: 'Забравен е 1 маршрут.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Изберете броя байтове на скок. По-големият хеш намалява съвпаденията, но и максималния брой скокове (1 байт ≈ 64 скока, 2 байта ≈ 32 скока).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count байта',
      one: '1 байт',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Размерът на хеша на пътя е обновен.';

  @override
  String get settings_purgeContactsConfirm =>
      'Това ще премахне контакти от паметта на устройството. Не може да се отмени, освен ако нямате резервно копие.';

  @override
  String get settings_purgeIncludeFavorites => 'Включително любимите';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Ако е отметнато, ще бъдат премахнати и контактите със звезда.';

  @override
  String get settings_purge => 'Изчисти';

  @override
  String get settings_backUpConfirmTitle => 'Да се архивира ли това радио?';

  @override
  String get settings_backUpConfirm =>
      'Резервното копие запазва самоличността, името, радионастройките, каналите и контактите на радиото, както и настройките на това приложение.\n\nФайлът съдържа частния ключ на радиото, ключовете на каналите и запазените пароли за повторители. Всеки с файла може да чете съобщенията ви и да изпраща като това радио, затова го пазете на сигурно място.\n\nЗапазват се само настройките, които фърмуерът на радиото съобщава. Настройки, които съществуват само на екрана на самото радио (например зумерът), не се включват.';

  @override
  String get settings_backUpAction => 'Архивирай';

  @override
  String get settings_backupReadingSettings => 'Четене на радионастройките...';

  @override
  String get settings_backingUp => 'Архивиране';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Четене на контакт $done от $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Архивирането не успя: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Резервното копие е запазено в: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'неизвестна версия';

  @override
  String get settings_backupSavedNoKey =>
      'Резервното копие е запазено без ключ за самоличност';

  @override
  String get settings_backupSaved => 'Резервното копие е запазено';

  @override
  String get settings_backupNoKeyExplained =>
      'Фърмуерът на това радио не позволява изнасяне на ключа за самоличност. Възстановяването на това копие ще настрои радио с нова самоличност и контактите ви ще трябва да го чуят, преди да могат да му пишат.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Фърмуерът на това радио ($firmware) не съобщава тези настройки, затова не бяха запазени: $settings. Възстановяването на това копие ги оставя такива, каквито са на радиото.';
  }

  @override
  String get settings_backupParseFailed =>
      'Данните от резервното копие не могат да бъдат прочетени. Уверете се, че това е валиден файл с резервно копие на MeshTrax.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Възстановяване на $count контакта...',
      one: 'Възстановяване на 1 контакт...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Контактите са възстановени успешно.';

  @override
  String get settings_restoreConfirmTitle => 'Да се възстанови ли това радио?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts контакта',
      one: '1 контакт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels канала',
      one: '1 канал',
    );
    return 'Резервно копие на „$name“ с $_temp0 и $_temp1.';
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
      one: '1 контакт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels канала',
      one: '1 канал',
    );
    return 'Резервно копие на „$name“ от $made с $_temp0 и $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Това заменя всичко на свързаното радио — самоличността, името, радионастройките, каналите и контактите му. Не може да се отмени.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Това заменя всичко на свързаното радио — самоличността, името, радионастройките, каналите и контактите му. Можете също да замените настройките на това приложение с тези от резервното копие. Не може да се отмени.';

  @override
  String get settings_restoreNoIdentity =>
      'Това резервно копие няма ключ за самоличност, затова радиото запазва сегашната си самоличност.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Резервното копие е от радио с по-нов фърмуер ($backup) от това ($radio). Настройките, които това радио няма, остават непроменени.';
  }

  @override
  String get settings_restoreRadioOnly => 'Само радиото';

  @override
  String get settings_restoreRadioAndApp => 'Радио + настройки на приложението';

  @override
  String get settings_restoreAction => 'Възстанови';

  @override
  String get settings_restoreStarting => 'Започване...';

  @override
  String get settings_restoring => 'Възстановяване';

  @override
  String get settings_restoreStepIdentity =>
      'Възстановяване на самоличността...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Записване на настройките ($done от $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Записване на каналите ($done от $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Премахване на контакти, които липсват в резервното копие ($done от $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Записване на контактите ($done от $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Повторно четене на радиото...';

  @override
  String settings_restoreFailed(String error) {
    return 'Възстановяването не успя: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts контакта',
      one: '1 контакт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels канала',
      one: '1 канал',
    );
    return 'Възстановени: $_temp0 и $_temp1.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'Радиото вече използва самоличността от резервното копие. Ако оригиналното радио все още е настроено, дръжте включено само едното от тях.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Фърмуерът на това радио не позволява внасяне на ключ за самоличност, затова то запазва своята.';

  @override
  String get settings_restoreIdentityMissing =>
      'Резервното копие няма ключ за самоличност, затова радиото запазва своята.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count контакта, които липсват в резервното копие, бяха премахнати от радиото.',
      one: '1 контакт, който липсва в резервното копие, беше премахнат от радиото.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count канала не се побраха на това радио и бяха пропуснати.',
      one: '1 канал не се побра на това радио и беше пропуснат.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Проблеми:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Без промяна:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Рестартирайте приложението, за да влязат в сила всички възстановени настройки.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Възстановяването завърши с проблеми';

  @override
  String get settings_restoreComplete => 'Възстановяването завърши';

  @override
  String get settings_restoreRestartRadio => 'Рестартирай радиото';

  @override
  String get settings_restoreDone => 'Готово';

  @override
  String get nearby_listening => 'Слушане...';

  @override
  String get nearby_repeater => 'Повторител';

  @override
  String get nearby_up => '↑ Нагоре';

  @override
  String get nearby_down => '↓ Надолу';

  @override
  String get nearby_waiting => 'Изчакване на отговори...';

  @override
  String get nearby_noneHeard => 'Още не е чут повторител.';

  @override
  String get nearby_asking => 'Питане на повторителите, които ви чуват...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Досега отговориха $count повторителя...',
      one: 'Досега отговори 1 повторител...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Докоснете Discover, за да попитате кои повторители ви чуват в момента.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Никой повторител не отговори (преди $ago). Повторителите отговарят най-много 4 пъти на всеки 2 минути, затова опитайте отново след малко.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Отговориха $count повторителя (преди $ago)',
      one: 'Отговори 1 повторител (преди $ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'отговори преди $ago';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'чут преди $ago';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count споделят $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'най-близкият $distance';
  }

  @override
  String get nearby_noPosition => 'без местоположение';

  @override
  String get nearby_notInContacts => 'Не е в контактите';

  @override
  String nearby_ambiguous(int count) {
    return 'Този код е на $count контакта — не може да се разбере кой';
  }

  @override
  String get nearby_codeOnly =>
      'Известен е само кодът му — използвайте Discover, за да влезете';

  @override
  String contacts_autoAdded(String name) {
    return '$name е добавен автоматично към контактите.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '$name не можа да бъде запазен в контактите.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Камерата не се поддържа.\nИзползвайте бутона за галерията.';

  @override
  String get qr_cameraPermissionDenied =>
      'Достъпът до камерата е отказан.\nРазрешете достъпа до камерата в настройките.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Камерата не се поддържа на това устройство.';

  @override
  String qr_cameraFailed(String details) {
    return 'Камерата не можа да се стартира.\n$details';
  }

  @override
  String get map_failedToLoad => 'Картата не можа да се зареди.';

  @override
  String get offlineMaps_startFailed => 'Изтеглянето не можа да започне';

  @override
  String get offlineMaps_restartFailed => 'Изтеглянето не можа да продължи';

  @override
  String get offlineMaps_installFailed => 'Картата не можа да се инсталира';

  @override
  String get offlineMaps_copyDriveRemoved =>
      'Устройството за съхранение беше извадено';

  @override
  String get terms_title => 'Правила на общността';

  @override
  String get terms_body =>
      'MeshTrax ви позволява да обменяте съобщения през децентрализирана LoRa мрежа. Като продължите, приемате нашите Условия за ползване:\n\n• Без неприемливо, обидно, тормозещо или незаконно съдържание.\n• Към такова съдържание и поведение няма никаква толерантност.\n• От всяко съобщение можете да докладвате съдържание и да блокирате потребители.\n\nСъдържанието се предава директно между устройствата; разработчикът не го хоства и не го контролира, но ще реагира на сигнали. Пълните условия са в Настройки → Поверителност.';

  @override
  String get terms_decline => 'Отказвам';

  @override
  String get terms_agree => 'Приемам';

  @override
  String get report_noEmailApp =>
      'Няма имейл приложение, с което да се изпрати сигналът.';

  @override
  String get offlineMaps_fileMissing => 'Изтегленият файл липсва';

  @override
  String get offlineMaps_checkFailed => 'Файлът не премина проверката';

  @override
  String get offlineMaps_notOnDrive =>
      'Файлът не е на устройството за съхранение';

  @override
  String get offlineMaps_copyFailed =>
      'Копирането от устройството за съхранение не успя';

  @override
  String get offlineMaps_couldNotCheck =>
      'Изтегленият файл не можа да се провери';

  @override
  String get offlineMaps_noConnection => 'Няма връзка със сървъра';

  @override
  String get offlineMaps_storageOrNetworkError =>
      'Грешка в хранилището или в мрежата';

  @override
  String get offlineMaps_badAddress => 'Невалиден адрес за изтегляне';

  @override
  String get offlineMaps_resumeFailed =>
      'Изтеглянето не можа да продължи оттам, където спря';

  @override
  String get offlineMaps_unknownError => 'Неизвестна грешка';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Изтегленият файл не можа да се инсталира';

  @override
  String get healthRule_radioNameTitle =>
      'Радиото все още има името си по подразбиране';

  @override
  String get healthRule_radioNameWhy =>
      'Радиото ви все още използва името си по подразбиране — поредица от букви и цифри, така че никой не знае кой сте.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Радиото не е на регионална предварителна настройка';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Настройките на радиото не съвпадат с никоя регионална предварителна настройка в приложението. Ако местната ви мрежа използва предварителна настройка, може да не я чувате или тя да не чува вас.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Радиото все още е на фабричната си честота';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Извън ЕС, Обединеното кралство и Швейцария изберете предварителната настройка за вашия регион, за да чувате местната си мрежа и тя да чува вас. Ако това вече съвпада с местната ви мрежа, докоснете „Да не се показва повече“.';

  @override
  String get healthRule_radioPositionTitle => 'Радиото няма позиция';

  @override
  String get healthRule_radioGpsTitle => 'GPS е изключен';

  @override
  String get healthRule_radioGpsFix => 'Включване на GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Автоматичното добавяне на потребители е изключено';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Хората, които чувате, не се запазват в радиото, а то може да чете лични съобщения само от запазени контакти. Някой нов не може да се свърже с вас, докато не го добавите.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Включване на автоматичното добавяне на потребители.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Автоматичното добавяне на повторители е включено';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Всеки чут повторител заема място в ограничения списък с контакти на радиото и остава по-малко място за хора. Приложението все пак показва тези, които чува, така че можете да добавите един, когато ви трябва.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Изключване на автоматичното добавяне на повторители.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Автоматичното добавяне на сървъри на стаи е включено';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Всеки чут сървър на стая заема място в ограничения списък с контакти на радиото и остава по-малко място за хора. Приложението все пак показва тези, които чува, така че можете да добавите тези, които използвате.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Изключване на автоматичното добавяне на сървъри на стаи.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Автоматичното добавяне на датчици е включено';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Всеки чут датчик заема място в ограничения списък с контакти на радиото и остава по-малко място за хора. Приложението все пак показва тези, които чува, така че можете да добавите тези, които използвате.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Изключване на автоматичното добавяне на датчици.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Презаписването на най-стария контакт е изключено';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Когато списъкът с контакти е пълен, новите контакти не се запазват. Тази настройка освобождава място, като заменя най-стария контакт, който не е любим. Замененият контакт изчезва от чатовете ви, след като съобщенията му бъдат прочетени, а самите съобщения се запазват. Отговор го добавя обратно.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Включване на презаписването на най-стария контакт.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Това радио повтаря чуждия трафик';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Повторението от клиента е включено. Свързано с телефон радио, което повтаря, добавя шум в мрежата и изтощава батерията си по-бързо.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Радиото използва 1-байтови кодове на повторители';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder не може да се учи от 1-байтови кодове, защото твърде много повторители имат един и същ код, затова няма да работи правилно. Преминете към 2-байтови кодове. Повторителите с фърмуер, по-стар от 1.14, не ги препращат.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Превключване на това радио към 2-байтови кодове на повторители.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Фърмуерът на радиото е по-стар от $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'По-новият фърмуер поправя грешки и добавя функции, които това приложение може да използва. За обновяването е нужен компютър с Chrome или Edge.';

  @override
  String get healthRule_firmwareFlasher =>
      'Отваряне на инструмента за запис на фърмуер';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Това радио не може да препраща, затова режимът TRAX няма да работи';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Режимът TRAX изисква радиото да препраща за групата, а за това е нужен фърмуер 1.13 или по-нов. На терен няма интернет за обновяване, затова обновете преди пътуването.';

  @override
  String get healthRule_radioClockTitle =>
      'Часовникът на радиото е силно разминат';

  @override
  String get healthRule_radioClockWhy =>
      'Радиото поставя собственото си време в анонсите си и в момента, в който за последно е чуло всеки контакт. Когато часовникът е силно разминат, други радиа може да показват грешно време за вас и да пренебрегват анонсите ви.';

  @override
  String get healthRule_radioClockFix =>
      'Сверяване на часовника на радиото с това устройство.';

  @override
  String get healthRule_radioClockAhead =>
      'Часовникът на радиото избързва спрямо това устройство. Фърмуерът не връща часовника назад, затова приложението не може да поправи това.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Таблицата с контакти е почти пълна';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Когато списъкът с контакти на радиото е пълен, то не може да добави никого нов, освен ако не презапише най-стария контакт, който не е любим.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'Паметта на радиото е почти пълна';

  @override
  String get healthRule_radioStorageFullWhy =>
      'Радиото пази контактите и настройките в малка флаш памет. Когато се напълни, записването може да не успее.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'Батерията на радиото е изтощена';

  @override
  String get healthRule_radioChannelsTitle =>
      'Слотовете на каналите се нуждаят от внимание';

  @override
  String get healthRule_radioChannelsWhy =>
      'Два слота имат един и същ ключ, слот с ключ няма име или два канала изглеждат еднакво в ефира. Подробностите са по-долу.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Изглежда, че друго приложение използва това радио';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Съобщенията и настройките може да се объркат. Затворете другото приложение. Това предупреждение остава до повторното свързване.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Близките повторители повтарят само съобщения с регион';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Повторителите, които наскоро отговориха на вашия Discover, не препращат съобщения без регион, като тези в Public. Поставете каналите си в регион, който те пренасят: Настройки → Региони ги показва.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'Регионът на канал не се пренася наблизо';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Нито един повторител, отговорил наскоро на вашия Discover, не пренася тези региони, затова съобщенията на тези канали не стигат по-далеч от радиата в обхват.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Изтеглянията са разрешени през мобилни данни';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Изтегляне само през Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Тема на картата';

  @override
  String get healthRule_appMapThemeFix =>
      'Използване на светлата тема на картата.';

  @override
  String get healthRule_appNotificationsOffTitle => 'Известията са изключени';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Няма да разберете за нови съобщения, освен ако приложението не е отворено.';

  @override
  String get healthRule_appNotificationsOffFix => 'Включване на известията.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Това устройство блокира известията';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Известията са включени в MeshTrax, но това устройство не разрешава всички, затова някои или всички няма да се появят.';

  @override
  String get healthRule_appSosDndTitle =>
      'Сигналите SOS не минават през „Не безпокойте“';

  @override
  String get healthRule_appSosDndWhy =>
      'Ако някой от групата ви изпрати SOS през нощта, докато този телефон е на „Не безпокойте“, телефонът го оставя без звук или изобщо не го показва, така че няма да ви събуди. Разрешете на сигналите SOS да заобикалят „Не безпокойте“.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Силата на звука на алармата е изключена или ниска';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Сигналът SOS звъни със силата на звука на алармата на този телефон — тази, която използва будилникът му, а не със силата на звънене или на медиите. Ако е изключена или ниска, нощен SOS може да не ви събуди.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Известията за лични съобщения са изключени';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Няма да разберете, че някой ви е изпратил лично съобщение, освен ако приложението не е отворено.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Включване на известията за лични съобщения.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Известията за съобщения в канали са изключени';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Няма да разберете за нови съобщения в каналите си, освен ако приложението не е отворено. Ако даден канал е твърде оживен, заглушете само него.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Включване на известията за съобщения в канали.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Известията за споменавания са изключени';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Няма да разберете, когато някой ви спомене или ви отговори. Когато са включени, научавате за това дори в заглушените канали.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Включване на известията за споменавания.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Известията за анонси са включени';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Получавате известие всеки път, когато се чуе ново радио или повторител, а в натоварена мрежа те бързо се трупат.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Изключване на известията за анонси.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Каналът Public ви изпраща известия';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Всеки в мрежата може да пише в Public, затова той може често да ви известява. Заглушете го и оставете известията за споменавания включени: пак ще знаете, когато някой говори с вас или за вас.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Заглушаване на канала Public.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Проследяването на съобщения е изключено';

  @override
  String get healthRule_appMessageTracingFix =>
      'Включване на проследяването на съобщения.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Личните съобщения имат твърде малко опити';

  @override
  String get healthRule_appDmRetriesWhy =>
      'С по-малко от 4 опита личното съобщение получава един опит по маршрут, преди приложението да го изпрати до цялата мрежа. С 4 или 5 то може първо да получи втори опит по маршрут, ако приложението има какво да опита, така че повече съобщения пристигат, без да се пращат до цялата мрежа. Ако няма, допълнителният опит отива до цялата мрежа.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Задаване на 4 опита за лични съобщения.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Повторни опити за съобщения в канали';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Задаване на 1 повторен опит за съобщения в канали.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Повече опити за нечути съобщения в канали';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Когато радиото ви не чуе нито един повторител да препрати съобщение в канал, MeshTrax го изпраща отново най-много веднъж. Когато „Проверка на изпращанията при наблюдатели“ е включено, приложението първо пита сървъра на наблюдателите и никога не изпраща повторно съобщение, което наблюдател е чул, така че допълнителните опити отиват само за съобщения, които наистина не са излезли. „Поправи“ задава 2 повторни опита за каналите.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Задаване на 2 повторни опита за съобщения в канали.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Новите чатове не се отбелязват като любими';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Когато списъкът с контакти е пълен, радиото може да презапише контакт, който не е любим. Ако отбелязвате хората като любими, когато започнете чат, те остават в радиото.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Автоматично отбелязване на новите чатове като любими.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Чатовете се отварят на последното съобщение';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Чат с непрочетени съобщения се отваря на най-новото, така че може да пропуснете предишните. Преминаването към най-старото непрочетено започва от първото, което не сте прочели.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Включване на преминаването към най-старото непрочетено.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Всички податели в каналите имат един и същ цвят на името';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Ако всеки подател има свой цвят, в оживен канал е по-лесно да видите кой какво е казал.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Включване на цветните имена на подателите.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'Форматирането на текста е изключено';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Съобщенията показват суровите знаци, например **удебелен**, вместо форматирането, което означават.';

  @override
  String get healthRule_appTextFormattingFix =>
      'Включване на форматирането на текста.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Автоматичното свързване с последното радио е изключено';

  @override
  String get healthRule_appAutoConnectFix =>
      'Включване на автоматичното свързване с последното радио.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Контактите се изтеглят изцяло при всяко свързване';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'При всяко свързване приложението изтегля целия ви списък с контакти, което при няколкостотин контакта може да отнеме 25 секунди. Частичната синхронизация пита само за промените, така че повторното свързване е много по-бързо.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Включване на частичната синхронизация на контактите.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder е изключен';

  @override
  String get healthRule_appPathfinderWhy =>
      'Радиото ви помни един маршрут до всеки контакт и праща до цялата мрежа, когато този маршрут се провали. Pathfinder научава маршрути от всичко, което радиото чува, първо опитва най-добрите и праща до цялата мрежа само в краен случай. Нужни са му няколко часа слушане, преди да помогне, а докато не научи маршрут, съобщенията до този контакт отиват до цялата мрежа.';

  @override
  String get healthRule_appPathfinderFix => 'Включване на Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'Дневникът за отстраняване на грешки е включен';

  @override
  String get healthRule_appDebugLogWhy =>
      'Дневникът за отстраняване на грешки пази до 20 000 реда — в паметта и във файл. Изключете го, освен ако не търсите причината за проблем.';

  @override
  String get healthRule_appDebugLogFix =>
      'Изключване на дневника за отстраняване на грешки.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Телефонът ви може да приспива MeshTrax';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Този телефон може да спира приложения във фонов режим, за да пести батерия, което прекъсва връзката с радиото ви. При изключен екран съобщенията може да спрат да пристигат.';
}
