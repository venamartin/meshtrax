// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovak (`sk`).
class AppLocalizationsSk extends AppLocalizations {
  AppLocalizationsSk([String locale = 'sk']) : super(locale);

  @override
  String get tray_photo => 'Fotka';

  @override
  String get photo_settingsTitle => 'Fotky';

  @override
  String photo_enableHint(String size) {
    return 'Posielajte a prezerajte si fotky cez rádio. Vyžaduje model pre fotky ($size) v tomto telefóne.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Fotka do $channel';
  }

  @override
  String get photo_squareIntro =>
      'Vyberte fotku a potom štvorec, ktorý sa má odoslať.';

  @override
  String get photo_takePhoto => 'Odfotiť';

  @override
  String get photo_choosePhoto => 'Vybrať fotku';

  @override
  String get photo_chooseAnother => 'Vybrať inú fotku';

  @override
  String get photo_cropHint =>
      'Posúvajte a približujte, kým to podstatné nevyplní štvorec.';

  @override
  String get photo_preview => 'Zobraziť náhľad';

  @override
  String get photo_changeCrop => 'Zmeniť orez';

  @override
  String get photo_checkingAndCoding => 'Fotka sa kontroluje a kóduje…';

  @override
  String get photo_modelMissing =>
      'Model pre fotky nie je v tomto zariadení. Ak ho chcete stiahnuť, zapnite „Fotky“ v Nastaveniach aplikácie v časti Správy.';

  @override
  String get photo_previewNoMemory =>
      'Nie je tu dosť pamäte na zobrazenie toho, čo uvidia ostatní. Fotku môžete aj tak odoslať.';

  @override
  String get photo_rebuildingPreview =>
      'Rekonštruuje sa to, čo uvidia ostatní… asi 20 sekúnd';

  @override
  String photo_prepareFailed(String error) {
    return 'Fotku sa nepodarilo pripraviť: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Túto fotku nemožno odoslať: bezpečnostná kontrola ju označila.';

  @override
  String get photo_tagTitle => 'Štítok (voliteľný)';

  @override
  String get photo_blurFaces => 'Rozmazať tváre';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rozmazaných $count tvárí',
      many: 'Rozmazaných $count tvárí',
      few: 'Rozmazané $count tváre',
      one: 'Rozmazaná 1 tvár',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sivou zakrytých $count tvárí: ani po rozmazaní fotka neprešla bezpečnostnou kontrolou',
      many:
          'Sivou zakrytých $count tvárí: ani po rozmazaní fotka neprešla bezpečnostnou kontrolou',
      few:
          'Sivou zakryté $count tváre: ani po rozmazaní fotka neprešla bezpečnostnou kontrolou',
      one: 'Sivou zakrytá 1 tvár: ani po rozmazaní fotka neprešla bezpečnostnou kontrolou',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Priložiť polohu';

  @override
  String get photo_noPosition => 'Vaše rádio nemá polohu';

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
    return '$position, s presnosťou asi $distance';
  }

  @override
  String get photo_zeroHop => 'Bez skokov';

  @override
  String get photo_subjectOnly => 'Len objekt';

  @override
  String get photo_autoCrop => 'Automatický orez';

  @override
  String get photo_tapWhatMatters =>
      'Klepnite na to podstatné. Klepnutím na ďalšie veci ich pridáte.';

  @override
  String get photo_outlining => 'Obkresľuje sa…';

  @override
  String get photo_clearTaps => 'Vymazať';

  @override
  String get photo_nothingThere =>
      'Nie je tu čo obkresliť. Klepnite do stredu objektu.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Tento kanál je nastavený na „Len v blízkosti“';

  @override
  String get photo_repairPacket => 'Opravný paket';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paketov',
      many: '$packets paketu',
      few: '$packets pakety',
      one: '1 paket',
    );
    return '$_temp0 · odoslanie asi $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Na frekvenciách MeshCore rádio posiela jednu fotku cez opakovače každých $gap minút. Ďalšiu cez opakovače môžete poslať o $minutes min alebo jednu bez skokov hneď teraz.';
  }

  @override
  String get photo_send => 'Odoslať';

  @override
  String get photo_sending => 'Odosiela sa…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Paket $sent z $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Paket $sent z $total (opravný)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Paket $sent z $total znova';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Paket $sent z $total: zisťuje sa u pozorovateľov';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Paket $sent z $total: čaká sa na opakovač, ktorý počuje toto rádio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Ďalšia fotka cez opakovače o $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Na frekvenciách MeshCore sa fotky delia o éter so všetkými: po fotke z $packets paketov cez opakovače čaká ďalšia $gap minút. Fotka bez skokov sa dostane len k rádiám vo vašej blízkosti a môže ísť hneď.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Fotky cez opakovače čakajú po vašej poslednej';

  @override
  String photo_getPhotosHint(String size) {
    return 'Na jej zobrazenie potrebuje tento telefón model pre fotky: $size.';
  }

  @override
  String get photo_photosOffHint => 'Fotky sú v tomto telefóne vypnuté.';

  @override
  String get photo_getPhotos => 'Zapnúť fotky';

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
  String get photo_getPhotosTitle => 'Zapnúť fotky?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax stiahne model pre fotky, $size, aby mohol zobrazovať fotky, ktoré dostanete. Nechajte MeshTrax otvorený, kým sa sťahovanie nedokončí; priebeh je vidno aj v Nastaveniach aplikácie, v časti Správy, Fotky.';
  }

  @override
  String get photo_getPhotosWifi => 'Sťahovanie čaká na Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got z $total paketov';
  }

  @override
  String photo_receivingLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost stratených',
      many: '$lost strateného',
      few: '$lost stratené',
      one: '$lost stratený',
    );
    return '$_temp0';
  }

  @override
  String get photo_askForRest => 'Vyžiadať zvyšok';

  @override
  String photo_askIn(String time) {
    return 'Vyžiadať o $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vyžiadaných $count paketov',
      many: 'Vyžiadaného $count paketu',
      few: 'Vyžiadané $count pakety',
      one: 'Vyžiadaný 1 paket',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Žiada sa…';

  @override
  String get photo_othersAsked => 'Niekto už požiadal; čaká sa';

  @override
  String get photo_askFailed => 'Zvyšok sa nepodarilo vyžiadať';

  @override
  String get photo_waitingToSend => 'Čaká na odoslanie';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Odoslané · opakovače preposlali $heard z $total paketov';
  }

  @override
  String get photo_stopSending => 'Zastaviť odosielanie';

  @override
  String get photo_sendStopped => 'Zastavené';

  @override
  String photo_notSent(String error) {
    return 'Neodoslané: $error';
  }

  @override
  String get photo_errorNotConnected => 'bez pripojenia k rádiu';

  @override
  String get photo_errorNoAnswer => 'rádio neodpovedalo';

  @override
  String get photo_errorUnheard => 'žiadny opakovač nepočul toto rádio';

  @override
  String photo_errorRefused(int code) {
    return 'rádio odmietlo paket (chyba $code)';
  }

  @override
  String get photo_confirmTitle => 'Odoslať fotku';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Fotky v kanáli $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Väčšina ľudí tu ju neuvidí: fotky zobrazuje len MeshTrax.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Táto fotka zaberie $airtime vysielacieho času, čo zodpovedá $messages textovým správam.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Každý opakovač, ktorý ju posiela ďalej, ju celú odošle znova, a to na frekvencii, ktorú zdieľajú všetci okolo vás.';

  @override
  String get photo_openChannelBetter =>
      'Lepšie: bez skokov, keď sú ľudia blízko, alebo súkromný kanál s ľuďmi, ktorí chcú fotky. Orežte tesne: jednoduchší obrázok znamená menej paketov.';

  @override
  String get photo_dontShowAgain => 'Už nezobrazovať';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return 'Pakety: $packets, vysielací čas: $airtime, čo zodpovedá $messages textovým správam.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Ktokoľvek v kanáli $channel, kto používa MeshTrax, ju uvidí. Iné aplikácie fotky nezobrazujú.';
  }

  @override
  String get photo_confirmFlood =>
      'Každý opakovač, ktorý ju počuje, ju odošle znova.';

  @override
  String get photo_confirmZeroHop =>
      'Bez skokov: dostanú ju len rádiá v priamom dosahu.';

  @override
  String get photo_label => 'Zrekonštruované pomocou AI';

  @override
  String get photo_tapToView => 'Klepnutím zobrazíte';

  @override
  String get photo_enhance => 'Zväčšiť 4×';

  @override
  String get photo_enhancing => 'Zväčšuje sa…';

  @override
  String get photo_save => 'Uložiť';

  @override
  String get photo_saved => 'Uložené do galérie';

  @override
  String get photo_saveFailed => 'Fotku sa nepodarilo uložiť.';

  @override
  String get photo_details => 'O tejto fotke';

  @override
  String photo_caption(int bytes) {
    return 'Fotku zrekonštruoval model AI z $bytes bajtov. Jemné detaily sú vygenerované, nie odoslané: značky a text sa neprenesú. Nie je to záznam toho, čo tam bolo.';
  }

  @override
  String get photo_enlargedNote =>
      'Zväčšené 4× v tomto telefóne: jemné detaily môžu byť vymyslené.';

  @override
  String get photo_enlargeNoMemory =>
      'Na zväčšenie teraz nie je dosť voľnej pamäte. Zatvorte iné aplikácie a skúste to znova.';

  @override
  String get photo_enlargeFlagged =>
      'Zväčšený obrázok neprešiel bezpečnostnou kontrolou, preto sa nezobrazuje.';

  @override
  String get photo_enlargeFailed => 'Fotku sa nepodarilo zväčšiť.';

  @override
  String get photo_enlargeAutomatically => 'Automaticky zväčšovať fotky';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Vypnuté: fotku na celej obrazovke zväčšíte 4× klepnutím. Zapnuté: zväčší sa pri otvorení.';

  @override
  String get photo_liftWaits => 'V núdzi: bez čakania medzi fotkami';

  @override
  String get photo_liftWaitsHint =>
      'Počas jednej hodiny idú vaše fotky cez opakovače bez čakania po vašej poslednej. Potom sa opäť čaká.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Zapnuté: ešte $minutes min, potom sa opäť čaká';
  }

  @override
  String get photo_liftWaitsTitle => 'Zrušiť čakanie medzi fotkami?';

  @override
  String get photo_liftWaitsBody =>
      'Na frekvenciách MeshCore sa fotky delia o éter so všetkými a čakanie medzi nimi necháva priestor pre správy. Zrušte ho len v núdzi: počas nasledujúcej hodiny idú vaše fotky cez opakovače bez čakania. Potom sa opäť čaká.';

  @override
  String get photo_liftWaitsOn => 'Zapnúť';

  @override
  String get photo_rebuilding => 'Rekonštruuje sa… asi 20 s';

  @override
  String get photo_hiddenFlagged => 'Obrázok skrytý: označený ako nevhodný';

  @override
  String get photo_hiddenReported => 'Fotka skrytá: nahlásili ste ju';

  @override
  String get photo_noMemory =>
      'Na zrekonštruovanie tejto fotky teraz nie je dosť pamäte. Zatvorte iné aplikácie alebo reštartujte MeshTrax a potom to skúste znova.';

  @override
  String get photo_rebuildFailed => 'Túto fotku sa nepodarilo zrekonštruovať.';

  @override
  String get photo_report => 'Nahlásiť';

  @override
  String photo_block(String name) {
    return 'Zablokovať $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Zablokované: $name';
  }

  @override
  String get photo_reportTitle => 'Nahlásiť túto fotku';

  @override
  String get photo_reportBody =>
      'Fotka sa v tomto telefóne hneď a natrvalo skryje a aplikácia pošle hlásenie vývojárovi MeshTrax, teraz alebo keď bude internet. Nič iné z vášho telefónu sa neodošle.';

  @override
  String get photo_reportInclude => 'Priložiť fotku';

  @override
  String get photo_reportIncludeHint =>
      'Jej kód, niekoľko stoviek bajtov, z ktorého sa dá zrekonštruovať. Nie samotný obrázok.';

  @override
  String get photo_reportReason => 'V čom je problém? (voliteľné)';

  @override
  String get photo_reportedSent =>
      'Fotka je skrytá a hlásenie odoslané. Ďakujeme.';

  @override
  String get photo_reportedQueued =>
      'Fotka je skrytá. Hlásenie sa odošle, keď bude internet.';

  @override
  String photo_reportPending(String name) {
    return 'Hlásenie fotky: $name';
  }

  @override
  String get photo_reportPendingHint =>
      'Čaká na internet, aby sa mohlo odoslať';

  @override
  String get photo_reportStillWaiting =>
      'Stále nie je internet. Odošle sa neskôr.';

  @override
  String get photo_autoRebuild => 'Automaticky rekonštruovať prijaté fotky';

  @override
  String get photo_autoRebuildHint =>
      'Vypnuté: fotku zrekonštruujete klepnutím. Zapnuté: každá fotka sa zrekonštruuje hneď po prijatí, kým je MeshTrax otvorený a telefón má dosť pamäte.';

  @override
  String get photo_modelTitle => 'Model pre fotky';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done z $total';
  }

  @override
  String get photo_modelChecking => 'Kontrolujú sa stiahnuté súbory…';

  @override
  String get photo_modelRetrying => 'Skúša sa znova…';

  @override
  String get photo_modelPaused => 'Pozastavené';

  @override
  String get photo_modelWaitingWifi => 'Čaká sa: sťahovanie čaká na Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Čaká sa…';

  @override
  String photo_modelInstalled(String size) {
    return 'V tomto zariadení ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Sťahovanie zlyhalo: $error';
  }

  @override
  String get photo_modelNoReason => 'bez uvedenia dôvodu';

  @override
  String photo_modelNeeded(String size) {
    return 'Potrebný na odosielanie a rekonštrukciu fotiek: $size';
  }

  @override
  String get photo_keepOpen =>
      'Nechajte MeshTrax otvorený, kým sa sťahovanie nedokončí. Priebeh sa zobrazuje aj v Offline mapách.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licencie';
  }

  @override
  String get photo_cancelDownload => 'Zrušiť sťahovanie';

  @override
  String get photo_downloadModel => 'Stiahnuť model pre fotky';

  @override
  String get photo_tryAgain => 'Skúsiť znova';

  @override
  String get photo_deleteModel => 'Odstrániť model pre fotky';

  @override
  String get photo_downloadLicences => 'Stiahnuť texty licencií';

  @override
  String get photo_deleteModelTitle => 'Odstrániť model pre fotky?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Fotky nebude možné odosielať ani rekonštruovať, kým ho znova nestiahnete ($size).';
  }

  @override
  String get photo_keep => 'Ponechať';

  @override
  String photo_downloadName(int index, int count) {
    return 'Model pre fotky ($index z $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licencia modelu pre fotky ($index z $count)';
  }

  @override
  String get photo_licencesTitle => 'Licencie modelu pre fotky';

  @override
  String get photo_licencesIntro =>
      'Model, ktorý rekonštruuje fotky, je postavený na SD-Turbo od Stability AI, s obrazovým kodekom AEIC a dekodérom z AdcSR; bezpečnostná kontrola používa klasifikátor obrázkov postavený na SwiftFormer. Toto je oznámenie a licencie, ktoré k nim patria.';

  @override
  String get photo_licencesMissing =>
      'Texty licencií sa stiahnu spolu s modelom pre fotky.';

  @override
  String photo_message(String id) {
    return '📷 Fotka $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Fotka $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Fotka $id je neúplná: $got z $total paketov';
  }

  @override
  String get photo_incompleteTitle => 'Neúplná fotka';

  @override
  String photo_unreadable(String id) {
    return '📷 Fotku $id sa nepodarilo prečítať';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Fotka $id vyžaduje novšiu verziu MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Uzol $id';
  }

  @override
  String get photo_chatPhoto => '📷 Fotka';

  @override
  String get photo_cameraDenied =>
      'MeshTrax nemôže používať fotoaparát. Môžete to povoliť v nastaveniach telefónu.';

  @override
  String photo_pickFailed(String error) {
    return 'Žiadna fotka: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Chaty';

  @override
  String get chats_title => 'Chaty';

  @override
  String get newChat_title => 'Vyberte kontakt';

  @override
  String newChat_contactCount(int count) {
    return 'Kontakty: $count';
  }

  @override
  String get newChat_myContacts => 'Moje kontakty';

  @override
  String get newChat_discovered => 'Objavené';

  @override
  String get repeaters_title => 'Spravovať opakovače';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opakovačov',
      many: '$count opakovača',
      few: '$count opakovače',
      one: '1 opakovač',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opakovačov',
      many: '$count opakovača',
      few: '$count opakovačov',
      one: '1 opakovača',
    );
    return '$shown z $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Odstrániť opakovače';

  @override
  String get repeaters_olderThan => 'Staršie ako';

  @override
  String get repeaters_anyAge => 'Ľubovoľne staré';

  @override
  String repeaters_age(int hours, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dní',
      many: '$days dňa',
      few: '$days dni',
      one: '1 deň',
    );
    return '$hours h ($_temp0)';
  }

  @override
  String get repeaters_favoritesKept => 'Obľúbené zostanú zachované.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odstránilo sa $count opakovačov',
      many: 'Odstránilo sa $count opakovača',
      few: 'Odstránili sa $count opakovače',
      one: 'Odstránil sa 1 opakovač',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Kontakty';

  @override
  String get nav_channels => 'Kanály';

  @override
  String get nav_map => 'Mapa';

  @override
  String get common_cancel => 'Zrušiť';

  @override
  String get common_syncing_device_info =>
      'Načítavajú sa informácie o zariadení...';

  @override
  String get common_syncing_contacts => 'Načítavajú sa kontakty...';

  @override
  String get common_syncing_channels => 'Načítavajú sa kanály...';

  @override
  String get common_syncing_messages => 'Načítavajú sa správy...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'EXPERIMENTÁLNE';

  @override
  String get common_connect => 'Pripojiť';

  @override
  String get common_unknownDevice => 'Neznáme zariadenie';

  @override
  String get common_save => 'Uložiť';

  @override
  String get common_delete => 'Odstrániť';

  @override
  String get common_deleteAll => 'Zmazať všetko';

  @override
  String get common_close => 'Zavrieť';

  @override
  String get common_edit => 'Upraviť';

  @override
  String get common_add => 'Pridať';

  @override
  String get common_settings => 'Nastavenia';

  @override
  String get common_disconnect => 'Odpojiť';

  @override
  String get common_connected => 'Pripojené';

  @override
  String get common_disconnected => 'Odpojené';

  @override
  String get common_connectionLost =>
      'Spojenie sa stratilo. Opätovné pripájanie...';

  @override
  String get common_reconnecting => 'Opätovné pripájanie...';

  @override
  String get common_create => 'Vytvoriť';

  @override
  String get common_continue => 'Pokračovať';

  @override
  String get common_share => 'Zdieľať';

  @override
  String get common_copy => 'Kopírovať';

  @override
  String get common_retry => 'Pokusť znova';

  @override
  String get common_hide => 'Skryť';

  @override
  String get common_remove => 'Odstrániť';

  @override
  String get common_enable => 'Povolit';

  @override
  String get common_disable => 'Zakázať';

  @override
  String get common_reboot => 'Restartovať';

  @override
  String get common_loading => 'Načítavanie...';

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
  String get tcpScreenTitle => 'Spojte sa pomocou protokolu TCP';

  @override
  String get tcpHostLabel => 'IP adresa';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Zadajte cieľovú adresu a pripojte sa.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Pripojenie k $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Je potrebné zadať IP adresu.';

  @override
  String get tcpErrorPortInvalid => 'Číslo portu musí byť medzi 1 a 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Prevoz prostredníctvom protokolu TCP nie je na tejto platforme podporovaný.';

  @override
  String get tcpErrorTimedOut => 'Pripojenie TCP vypršalo.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Neúspešné vytvorenie TCP spojenia: $error';
  }

  @override
  String get usbScreenTitle => 'Pripojte cez USB';

  @override
  String get usbScreenSubtitle =>
      'Vyberte detekovaný sériový zariadenie a pripojte ho priamo k vašej MeshCore uzlu.';

  @override
  String get usbScreenStatus => 'Vyberte USB zariadenie';

  @override
  String get usbScreenNote =>
      'USB sériová komunikácia je aktívna na podporovaných zariadeniach s Androidom a na desktopových platformách.';

  @override
  String get usbScreenEmptyState =>
      'Nenašli sa žiadne USB zariadenia. Pripojte jedno a obnovte.';

  @override
  String get usbErrorPermissionDenied =>
      'Žiadosť o prístup cez USB bola zamietnutá.';

  @override
  String get usbErrorDeviceMissing =>
      'Vybrané USB zariadenie už nie je dostupné.';

  @override
  String get usbErrorInvalidPort => 'Vyberte platné USB zariadenie.';

  @override
  String get usbErrorBusy =>
      'Ďalšia požiadavka na pripojenie cez USB je aktuálne v procese.';

  @override
  String get usbErrorNotConnected => 'Nie je pripojené žiadne USB zariadenie.';

  @override
  String get usbErrorOpenFailed =>
      'Nepodarilo sa otvoriť vybrané USB zariadenie.';

  @override
  String get usbErrorConnectFailed =>
      'Nepodarilo sa sa sa pripojiť k vybranému USB zariadeniu.';

  @override
  String get usbErrorUnsupported =>
      'Podpora USB sériového rozhrania nie je na tejto platforme dostupná.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Tejto zostave chýba knižnica pre sériový port USB, takže zariadenia USB nemožno otvoriť. Preinštalujte MeshTrax alebo nahláste túto zostavu ako chybnú.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Tento prehliadač nepodporuje Web Serial. Použite Chrome alebo Edge cez HTTPS (alebo localhost).';

  @override
  String get usbErrorAlreadyActive => 'Pripojenie cez USB je už aktivované.';

  @override
  String get usbErrorNoDeviceSelected =>
      'Nebolo vybrané žiadne USB zariadenie.';

  @override
  String get usbErrorPortClosed => 'Pripojenie cez USB nie je aktivované.';

  @override
  String get usbErrorConnectTimedOut =>
      'Pripojenie nebolo úspešné. Uistite sa, že zariadenie má nainštalovaný firmware USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Sériové zariadenie USB';

  @override
  String get usbStatus_notConnected => 'Vyberte USB zariadenie';

  @override
  String get usbStatus_connecting => 'Pripojenie k USB zariadeniu...';

  @override
  String get usbStatus_searching => 'Hľadanie USB zariadení...';

  @override
  String usbConnectionFailed(String error) {
    return 'Neúspešné pripojenie cez USB: $error';
  }

  @override
  String get scanner_scanning => 'Skrívania zariadení...';

  @override
  String get scanner_connecting => 'Pripojujem sa...';

  @override
  String get scanner_disconnecting => 'Odpojuje sa...';

  @override
  String get scanner_notConnected => 'Nezriadené';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Pripojené k $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Zobraziť všetky zariadenia Bluetooth';

  @override
  String get scanner_showMeshCoreOnly => 'Zobraziť len rádiá MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'Rádio neodpovedá. Možno ho treba spárovať: otvorte nastavenia Bluetooth, pridajte rádio a zadajte jeho PIN, potom to skúste znova.';

  @override
  String get scanner_pairingFailed =>
      'Párovanie Bluetooth bolo zrušené alebo zlyhalo. Uistite sa, že k rádiu nie je pripojené nič iné (napríklad váš telefón), potom to skúste znova a zadajte jeho PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Pripojenie zlyhalo: $error';
  }

  @override
  String get scanner_stop => 'Zastavte';

  @override
  String get scanner_scan => 'Skončiť';

  @override
  String get scanner_scanFromImage => 'Skenovať z obrázka';

  @override
  String get scanner_noQrFoundInImage => 'Na obrázku sa nenašiel platný QR kód';

  @override
  String get scanner_bluetoothOff => 'Bluetooth je vypnutý';

  @override
  String get scanner_bluetoothOffMessage =>
      'Prosím, zapnite Bluetooth, aby ste mohli skenovať pre zariadenia.';

  @override
  String get scanner_chromeRequired => 'Vyžaduje sa prehliadač Chrome';

  @override
  String get scanner_chromeRequiredMessage =>
      'Táto webová aplikácia vyžaduje Google Chrome alebo prehliadač založený na Chromium pre podporu Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Povolte Bluetooth';

  @override
  String get device_quickSwitch => 'Rýchle prepínač';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Kontrola stavu';

  @override
  String get healthCheck_subtitle =>
      'Skontrolovať nastavenia aplikácie a rádia';

  @override
  String get healthCheck_running => 'Kontrolujú sa nastavenia…';

  @override
  String get healthCheck_waitingForSync =>
      'Rádio sa ešte synchronizuje. Kontrola sa začne, keď sa to dokončí.';

  @override
  String get healthCheck_noRadio =>
      'Nie je pripojené žiadne rádio, preto sa jeho nastavenia nekontrolovali.';

  @override
  String get healthCheck_partial =>
      'Niektoré nastavenia rádia sa nepodarilo načítať, preto tieto výsledky nemusia byť aktuálne. O chvíľu to skontrolujte znova.';

  @override
  String get healthCheck_allClear => 'Všetko vyzerá v poriadku.';

  @override
  String get healthCheck_problems => 'Problémy';

  @override
  String get healthCheck_suggestions => 'Návrhy';

  @override
  String get healthCheck_tips => 'Tipy';

  @override
  String healthCheck_passed(int count) {
    return 'Úspešné kontroly: $count';
  }

  @override
  String get healthCheck_runAgain => 'Skontrolovať znova';

  @override
  String get healthCheck_fix => 'Opraviť';

  @override
  String get healthCheck_fixFailed =>
      'Zmena sa neuplatnila. Skontrolujte pripojenie k rádiu a skúste to znova.';

  @override
  String get healthCheck_openFailed =>
      'Túto stránku nastavení sa nepodarilo otvoriť. Zmeňte to v nastaveniach zariadenia.';

  @override
  String get healthCheck_hide => 'Už nezobrazovať';

  @override
  String healthCheck_showHidden(int count) {
    return 'Zobraziť skryté výsledky: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Opraviť všetko ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Vykonať tieto zmeny?';

  @override
  String get healthCheck_promptTitle => 'Spustiť kontrolu stavu?';

  @override
  String get healthCheck_promptBody =>
      'Pozrite si, čo by mohlo lepšie fungovať v nastaveniach aplikácie a rádia, aj ako dostávať menej upozornení.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Pozrite si, čo by mohlo lepšie fungovať v nastaveniach aplikácie a rádia.';

  @override
  String get healthCheck_promptRun => 'Spustiť kontrolu';

  @override
  String get healthCheck_promptLater => 'Teraz nie';

  @override
  String get settings_title => 'Nastavenia';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'Režim TRAX je zapnutý';

  @override
  String get trax_isOff => 'Režim TRAX je vypnutý';

  @override
  String get trax_intro =>
      'Presunie vaše rádio na frekvenciu skupiny. Bežná sieť mesh vás nepočuje, kým TRAX neopustíte.';

  @override
  String get trax_now => 'Teraz';

  @override
  String get trax_inTrax => 'V režime TRAX';

  @override
  String get trax_repeatOn =>
      '„Opätovné použitie bez elektrickej siete“ zapnuté';

  @override
  String get trax_savedNote => '„Opustiť TRAX“ vráti nastavenia.';

  @override
  String trax_until(String time) {
    return 'Do $time';
  }

  @override
  String get trax_noEnd => 'Nastavte koniec výletu v nastaveniach TRAX.';

  @override
  String get trax_tellsNot => 'Skupine nič neoznámi.';

  @override
  String get trax_noChannel =>
      'Vyberte kanál výletu v nastaveniach TRAX alebo vypnite „Oznámiť skupine“.';

  @override
  String get trax_trailhead =>
      'Prepnite na začiatku trasy, keď má rádio polohu z GPS.';

  @override
  String get trax_settings => 'Nastavenia TRAX';

  @override
  String get trax_switch => 'Prepnúť na TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Počuť na TRAX ($count): $names',
      zero: 'Na TRAX zatiaľ nikoho nepočuť',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Skontrolovať znova';

  @override
  String get trax_noSaved =>
      'V tomto telefóne nie sú uložené nastavenia: „Opustiť TRAX“ sa spýta, na ktorú predvoľbu sa vrátiť.';

  @override
  String get trax_leave => 'Opustiť TRAX';

  @override
  String get trax_unsupported =>
      'Firmvér tohto rádia nevie preposielať pre iných. Aktualizujte ho, aby ste mohli používať režim TRAX.';

  @override
  String get trax_stepTelling => 'Oznamuje sa skupine…';

  @override
  String get trax_stepSwitching => 'Prepína sa…';

  @override
  String get trax_stepChecking => 'Posiela sa kontrola skupiny…';

  @override
  String get trax_stepLeaving => 'Opúšťa sa…';

  @override
  String get trax_errorBusy =>
      'Rádio je ešte zaneprázdnené. Skúste to o chvíľu znova.';

  @override
  String get trax_errorRefused =>
      'Rádio neprijalo nastavenia. Nič sa nezmenilo.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Toto rádio nemôže preposielať na $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Správa TRAX nepotvrdená. Oznámte to skupine inak.';

  @override
  String get trax_preset => 'Predvoľba';

  @override
  String get trax_presetMesh => 'Tá zo siete mesh';

  @override
  String get trax_presetLongRange => 'Veľký dosah';

  @override
  String get trax_presetLongRangeHint =>
      'Siaha o niečo ďalej; správy trvajú ~3× dlhšie.';

  @override
  String get trax_tripChannel => 'Kanál výletu';

  @override
  String get trax_tripChannelHint => 'Iba súkromné kanály';

  @override
  String get trax_none => 'Žiadny';

  @override
  String get trax_tripEnds => 'Koniec výletu';

  @override
  String get trax_notSet => 'Nenastavené';

  @override
  String get trax_tellGroup => 'Oznámiť skupine';

  @override
  String get trax_tellGroupHint =>
      'Uverejní správu v kanáli výletu; ostatní sa pridajú jedným ťuknutím.';

  @override
  String get trax_keepTrack => 'Uchovávať moju stopu';

  @override
  String get trax_keepTrackHint =>
      'Ako ďaleko dozadu siaha vaša čiara, u vás aj u členov výletu. Staršie časti sa vymažú v každom telefóne.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours hodín';
  }

  @override
  String get trax_keepTrackWeek => '1 týždeň';

  @override
  String get trax_icon => 'Vaša ikona';

  @override
  String get trax_iconHint => 'Tak vás uvidia na mape členovia výletu.';

  @override
  String get trax_iconHike => 'Turistika';

  @override
  String get trax_iconVehicle => 'Vozidlo';

  @override
  String get trax_iconBoat => 'Loď';

  @override
  String get trax_iconMotorcycle => 'Motocykel';

  @override
  String get trax_iconBicycle => 'Bicykel';

  @override
  String get trax_iconAircraft => 'Lietadlo';

  @override
  String get trax_iconCamp => 'Tábor';

  @override
  String trax_followBody(String name, String time) {
    return '$name prepol do režimu TRAX do $time. Prepnúť aj vás?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Presunie vaše rádio na $settings. Bežná sieť mesh vás nepočuje, kým TRAX neopustíte.';
  }

  @override
  String get trax_switchToo => 'Prepnúť aj mňa';

  @override
  String get trax_notNow => 'Teraz nie';

  @override
  String trax_leaveBody(String name) {
    return '$name opúšťa režim TRAX. Opustiť aj vy?';
  }

  @override
  String get trax_leaveToo => 'Opustiť aj ja';

  @override
  String get trax_stillOn => 'Stále v režime TRAX. Opustiť?';

  @override
  String get trax_pickPreset => 'Na ktorú predvoľbu sa vrátiť?';

  @override
  String get trax_pickPresetHint =>
      'Tento telefón nemá uložené nastavenia tohto rádia: prepol ho iný telefón.';

  @override
  String trax_cardOn(String name) {
    return '$name prepol do režimu TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name opúšťa režim TRAX';
  }

  @override
  String get trax_cardYouOn => 'Prepli ste do režimu TRAX';

  @override
  String get trax_cardYouOff => 'Opustili ste režim TRAX';

  @override
  String get trax_youreOn => 'Ste na TRAX';

  @override
  String get trax_ended => 'Skončené';

  @override
  String get trax_notificationText =>
      'Bežná sieť mesh vás nepočuje. Otvorte MeshTrax a režim opustite.';

  @override
  String get trax_endedTitle => 'Váš výlet sa skončil';

  @override
  String get trax_endedText =>
      'Stále v režime TRAX: bežná sieť mesh vás nepočuje.';

  @override
  String get trip_members => 'Členovia výletu';

  @override
  String get trip_pickChannel => 'Vyberte kanál výletu: kto tam píše, je člen.';

  @override
  String get trip_noPosts => 'Na kanáli výletu zatiaľ nikto nepísal.';

  @override
  String get trip_notContact => 'Nie je kontaktom v tomto rádiu';

  @override
  String get trip_canAsk => 'Môže sa opýtať vášho rádia';

  @override
  String get trip_addMember => 'Pridať člena';

  @override
  String get trip_askMyRadio => 'Členovia sa môžu opýtať môjho rádia';

  @override
  String get trip_askMyRadioHint =>
      'Kde je a jeho batéria. Zapne GPS. Skončí, keď po výlete opustíte TRAX.';

  @override
  String trip_shareOff(String setting) {
    return '„$setting“ je vypnuté: členovia sa nemôžu pýtať.';
  }

  @override
  String get trip_advertsHint =>
      'V režime TRAX. Môže ju prečítať ktokoľvek v dosahu.';

  @override
  String get trip_sosTitle => 'Má SOS zvoniť aj v režime Nerušiť?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on z $total na TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: zatiaľ nepočuť';
  }

  @override
  String trip_asking(String name) {
    return '$name: pýtam sa jeho rádia…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: žiadna odpoveď';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Vaša poloha sa posiela výletu každých $minutes min.';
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
      'Firmvér tohto rádia nevie poslať vašu polohu výletu. Aktualizujte ho.';

  @override
  String get trax_locationsNoChannel =>
      'Ak chcete zdieľať polohy, vyberte kanál výletu v nastaveniach TRAX.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: zatiaľ bez polohy';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Aktualizujte MeshTrax, aby ste videli $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Aktualizujte MeshTrax, aby ste videli niekoho na tomto výlete';

  @override
  String get trax_mayBeOld => 'môže byť stará';

  @override
  String get trax_askTrack => 'Vyžiadať stopu';

  @override
  String trax_trackAsked(String time) {
    return 'Stopa vyžiadaná o $time';
  }

  @override
  String get trax_group => 'Skupina TRAX';

  @override
  String get trax_tripChannelLocation =>
      'V režime TRAX sa vaša poloha posiela do tohto kanála.';

  @override
  String get map_lastHeard => 'Naposledy počuté';

  @override
  String get map_fromYou => 'Od vás';

  @override
  String get map_heading => 'Smer';

  @override
  String get map_speed => 'Rýchlosť';

  @override
  String get map_notMoving => 'Nehýbe sa';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'od $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Nehýbe sa $minutes min';
  }

  @override
  String get map_elevation => 'Nadmorská výška';

  @override
  String get map_radioBattery => 'Batéria rádia';

  @override
  String get settings_deviceInfo => 'Informácie o zariadení';

  @override
  String get settings_appSettings => 'Nastavenia aplikácie';

  @override
  String get settings_appSettingsSubtitle =>
      'Upozornenia, správy a nastavenia mapy';

  @override
  String get settings_nodeSettings => 'Nastavenia uzla';

  @override
  String get settings_nodeName => 'Názov uzla';

  @override
  String get settings_nodeNameNotSet => 'Nezriadené';

  @override
  String get settings_nodeNameHint => 'Zadajte názov uzla';

  @override
  String get settings_nodeNameUpdated => 'Meno aktualizované';

  @override
  String get blePin_title => 'PIN Bluetooth';

  @override
  String get blePin_default => 'Predvolený PIN rádia';

  @override
  String get blePin_defaultSubtitle =>
      'Náhodný na jeho displeji alebo 123456, ak displej nemá';

  @override
  String get blePin_fixed => 'Pevný PIN';

  @override
  String get blePin_hint => '6 číslic';

  @override
  String get blePin_noLeadingZero => 'Nemôže začínať číslicou 0';

  @override
  String get blePin_rebootNote => 'Rádio ho použije po reštarte.';

  @override
  String get blePin_saved => 'PIN uložený. Rádio ho použije po reštarte.';

  @override
  String get blePin_failed => 'PIN sa nepodarilo uložiť';

  @override
  String get bleName_title => 'Názov Bluetooth';

  @override
  String get bleName_label => 'Názov';

  @override
  String get bleName_help =>
      'Názov, ktorý toto rádio ukazuje, keď ho hľadáte cez Bluetooth. Nechajte prázdne, ak má rádio používať svoj predvolený názov. Rádio ho použije po reštarte. Rádio s vlastným názvom sa pri vyhľadávaní zobrazí len so zapnutým tlačidlom filtra.';

  @override
  String get bleName_badChars => 'Názov nemôže obsahovať [ ] \\ : , ? ani *';

  @override
  String get bleName_tooLong => 'Tento názov je príliš dlhý';

  @override
  String get bleName_saved => 'Názov uložený. Rádio ho použije po reštarte.';

  @override
  String get bleName_failed => 'Rádio neprijalo názov';

  @override
  String get buzzer_title => 'Bzučiak';

  @override
  String get buzzer_subtitle =>
      'Rádio pípne pri správe, kým k nemu nie je pripojená žiadna aplikácia';

  @override
  String get buzzer_failed => 'Rádio nezmenilo nastavenie bzučiaka';

  @override
  String get settings_radioSettings => 'Nastavenia rádia';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frekvencia, výkon, rozptylovací faktor';

  @override
  String get settings_traxSettingsSubtitle =>
      'Mimosieťová predvoľba, kanál a koniec výletu';

  @override
  String get settings_radioSettingsUpdated => 'Nastavenia rádia aktualizované';

  @override
  String get settings_location => 'Lokalita';

  @override
  String get settings_locationSubtitle => 'GPS súradnice';

  @override
  String get settings_locationUpdated => 'Lokalita aktualizovaná';

  @override
  String get settings_locationBothRequired =>
      'Zadajte obidve zložky zemyslenia a zložky meracieho kruhu.';

  @override
  String get settings_locationInvalid => 'Neplatná šírka alebo dĺžka.';

  @override
  String get settings_locationGPSEnable => 'Aktivovať GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Povolí automatické aktualizovanie polohy pomocou GPS.';

  @override
  String get settings_latitude => 'Súradnica';

  @override
  String get settings_longitude => 'Dĺžka';

  @override
  String get settings_contactSettings => 'Nastavenia kontaktov';

  @override
  String get settings_contactSettingsSubtitle =>
      'Nastavenia pre pridávanie kontaktov.';

  @override
  String get settings_privacyMode => 'Režim ochrany súkromia';

  @override
  String get settings_privacyModeSubtitle => 'Skryť meno/poloha v reklamách';

  @override
  String get settings_privacyModeToggle =>
      'Prepínač súkromného režimu skryje vaše meno a polohu v reklamách.';

  @override
  String get settings_privacyModeEnabled => 'Ochranný režim je povolený.';

  @override
  String get settings_privacyModeDisabled => 'Ochranný režim je vypnutý';

  @override
  String get settings_privacy => 'Nastavenia súkromia';

  @override
  String get settings_privacySubtitle => 'Ovládni, aké informácie sa zdieľajú.';

  @override
  String get settings_privacySettingsDescription =>
      'Vyberte, ktoré informácie váš zariadenie zdieľa s ostatnými.';

  @override
  String get settings_denyAll => 'Zamietnuť všetko';

  @override
  String get settings_allowByContact => 'Povoliť podľa kontaktových vlajok';

  @override
  String get settings_allowAll => 'Povoliť všetko';

  @override
  String get settings_telemetryBaseMode => 'Základný režim telemetrie';

  @override
  String get settings_telemetryLocationMode => 'Režim umiestnenia telemetrie';

  @override
  String get settings_telemetryEnvironmentMode => 'Režim prostredia telemetrie';

  @override
  String get settings_advertLocation => 'Umiestnenie inzerátu';

  @override
  String get settings_advertLocationSubtitle => 'Zahrnúť polohu do inzerátu';

  @override
  String get settings_telemetryModeUpdated =>
      'Režim telemetrie bol aktualizovaný';

  @override
  String get settings_actions => 'Možné akcie';

  @override
  String get settings_sendAdvertisement => 'Odoslať reklamu';

  @override
  String get settings_sendAdvertisementSubtitle => 'Momentálne priezornejšie.';

  @override
  String get settings_advertisementSent => 'Reklama odeslaná';

  @override
  String get settings_syncTime => 'Čas synchronizácie';

  @override
  String get settings_syncTimeSubtitle =>
      'Nastaviť hodiny zariadenia na čas telefónu';

  @override
  String get settings_timeSynchronized => 'Čas synchronizovaný';

  @override
  String get settings_refreshContacts => 'Načítať Kontakty';

  @override
  String get settings_refreshContactsSubtitle =>
      'Načítať zoznam kontaktov z zariadenia';

  @override
  String get settings_rebootDevice => 'Restartovať zariadenie';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Restartujte zariadenie MeshCore.';

  @override
  String get settings_rebootDeviceConfirm =>
      'Ste si istý, že chcete zariadenie reštartovať? Budete odpojení.';

  @override
  String get settings_debug => 'Ladenie';

  @override
  String get settings_bleDebugLog => 'Log BLE Debug';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Príkazy BLE, odpovede a surové dáta';

  @override
  String get settings_appDebugLog => 'Záznam ladenia aplikácie';

  @override
  String get settings_appDebugLogSubtitle => 'Správy z ladenia aplikácie';

  @override
  String get settings_exportDatabase => 'Exportovať databázu správ';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Kópia všetkých chatov a kontaktov na ladenie. Uchovajte ju v súkromí.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Databáza uložená do: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Export zlyhal: $error';
  }

  @override
  String get settings_about => 'O nás';

  @override
  String get remoteBench_pill => 'Vzdialené testovanie';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'MeshTrax Source Projekt 2024';

  @override
  String get settings_aboutDescription =>
      'Otvorený zdrojový Flutter klient pre MeshCore LoRa sieťové zariadenia.';

  @override
  String get settings_reportBug => 'Nahlásiť chybu';

  @override
  String get settings_reportBugSubtitle => 'Otvorí hlásenie chyby na GitHube';

  @override
  String get settings_infoName => 'Meno';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Batéria';

  @override
  String get settings_infoPublicKey => 'Verejný kľúč';

  @override
  String get settings_infoContactsCount => 'Počet kontaktov';

  @override
  String get settings_infoChannelCount => 'Počet kanálov';

  @override
  String get settings_presets => 'Prednastavenia';

  @override
  String get settings_presetSaveAs => 'Uložiť ako prednastavenie';

  @override
  String get settings_presetName => 'Názov';

  @override
  String get settings_presetNameTaken =>
      'Prednastavenie s týmto názvom už existuje';

  @override
  String get settings_presetDelete => 'Odstrániť prednastavenie';

  @override
  String get settings_frequency => 'Frekvencia (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 – 2500,0';

  @override
  String get settings_frequencyInvalid => 'Neplatná frekvencia (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Šírka pásma';

  @override
  String get settings_spreadingFactor => 'Rozptýľovací faktor';

  @override
  String get settings_codingRate => 'Cenový kurz pre programovanie';

  @override
  String get settings_txPower => 'TX Výkon (dBm)';

  @override
  String get settings_txPowerInvalid => 'Neplatná hodnota výkonu TX';

  @override
  String get settings_clientRepeat => 'Opätovné použitie bez elektrickej siete';

  @override
  String get settings_clientRepeatSubtitle =>
      'Umožnite, aby toto zariadenie opakovávalo siete pre ostatných.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Použitie off-grid systému vyžaduje frekvencie 433, 869 alebo 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Chyba: $message';
  }

  @override
  String get appSettings_title => 'Nastavenia aplikácie';

  @override
  String get appSettings_appearance => 'Vzhľad';

  @override
  String get appSettings_theme => 'Téma';

  @override
  String get appSettings_themeSystem => 'Predvolený systém';

  @override
  String get appSettings_themeLight => 'Svetlo';

  @override
  String get appSettings_themeDark => 'Tmavé';

  @override
  String get appSettings_language => 'Jazyk';

  @override
  String get appSettings_languageSystem => 'Predvolený systém';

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
  String get appSettings_languageRu => 'Ruština';

  @override
  String get appSettings_languageUk => 'Ukrajinská';

  @override
  String get appSettings_enableMessageTracing => 'Povoliť sledovanie správ';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Zobraziť podrobné metadáta o smerovaní a časovaní správ';

  @override
  String get appSettings_senderNameColors => 'Farebné mená odosielateľov';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Každý odosielateľ v kanáli dostane vlastnú farbu mena. Vypnuté znamená farbu témy pre všetkých.';

  @override
  String get appSettings_mutedCount =>
      'Počet neprečítaných pri stlmených chatoch';

  @override
  String get colorName_red => 'Červená';

  @override
  String get colorName_grey => 'Sivá';

  @override
  String get colorName_blue => 'Modrá';

  @override
  String get colorName_teal => 'Modrozelená';

  @override
  String get colorName_green => 'Zelená';

  @override
  String get colorName_amber => 'Jantárová';

  @override
  String get colorName_orange => 'Oranžová';

  @override
  String get colorName_pink => 'Ružová';

  @override
  String get colorName_purple => 'Fialová';

  @override
  String get colorName_indigo => 'Indigová';

  @override
  String get colorName_brown => 'Hnedá';

  @override
  String get appSettings_showTextFormatting => 'Zobraziť formátovanie textu';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown v správach: **tučné**, *kurzíva*, ||spoilery||, nadpisy, zoznamy a odkazy. Iné aplikácie MeshCore zobrazujú nespracované znaky.';

  @override
  String get appSettings_notifications => 'Upozornenia';

  @override
  String get appSettings_enableNotifications => 'Povolte Notifikácie';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Zísť o upozornenia na správy a inzeráty';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Odmietená povolenie notifikácií';

  @override
  String get appSettings_notificationsEnabled => 'Upozornenia povolené';

  @override
  String get appSettings_notificationsDisabled => 'Upozornenia sú vypnuté';

  @override
  String get appSettings_messageNotifications => 'Správy od upozornení';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Zobraziť upozornenie pri prijímaní nových správ';

  @override
  String get appSettings_channelMessageNotifications => 'Notifikácie z kanálov';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Zobraziť upozornenie pri prijímaní správ z kanálu';

  @override
  String get appSettings_advertisementNotifications => 'Upozornenia na reklamy';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Zobraziť upozornenie, keď sa objavia nové uzly.';

  @override
  String get appSettings_messaging => 'Správy';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Max. počet pokusov priamej správy';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Počet pokusov o odoslanie, po ktorých sa priama správa alebo príspevok v miestnosti označí ako neúspešný. Prvé pokusy idú známymi trasami, ostatné záplavou.';

  @override
  String get appSettings_messageWaitLimit => 'Čakanie na opakovač';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Ako dlho priama správa čaká na opakovač, ktorý počuje vaše rádio, kým sa označí ako neúspešná.';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count min';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count h';
  }

  @override
  String get appSettings_maxChannelMessageRetries =>
      'Max. počet opakovaní správ v kanáli';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Opakuje toľkokrát, kým nezachytí aspoň jedno zopakovanie';

  @override
  String get appSettings_heardCheck => 'Kontrolovať odoslanie u pozorovateľov';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Pred opätovným odoslaním správy v kanáli sa opýtať servera pozorovateľov, či bola počutá';

  @override
  String get appSettings_heardServer => 'Server pozorovateľov';

  @override
  String get appSettings_heardServerNotSet => 'Nenastavené';

  @override
  String get appSettings_heardServerAbout =>
      'Pozorovatelia sú rádiostanice, ktoré hlásia serveru, čo počujú. MeshTrax posiela tomuto serveru odtlačok každej správy, ktorú pošlete do kanála, nikdy jej text. Server vidí vašu internetovú adresu a čas odoslania.';

  @override
  String get appSettings_heardServerOther => 'Iná adresa';

  @override
  String get appSettings_heardServerAddress => 'Adresa servera';

  @override
  String get appSettings_heardServerChecking => 'Kontrola servera…';

  @override
  String get appSettings_heardServerNoAnswer => 'Žiadna odpoveď z tejto adresy';

  @override
  String get appSettings_heardServerSaveAnyway => 'Aj tak uložiť';

  @override
  String get appSettings_heardServerAnswered => 'Server odpovedal';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Server pozorovateľov sa zmenil';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Server pozorovateľov pre severnú Kaliforniu sa presunul na $server. MeshTrax teraz kontroluje vaše odoslané správy tam. Nič iné sa nemení.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Počulo $count pozorovateľov',
      few: 'Počuli $count pozorovatelia',
      one: 'Počul 1 pozorovateľ',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'priamo';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cez $count opakovačov',
      few: 'cez $count opakovače',
      one: 'cez 1 opakovač',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Batéria';

  @override
  String get appSettings_batteryChemistry => 'Chemická zloženie batérie';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Nastavenie pre $deviceName';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Pripojte sa k zariadeniu na výber';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6–3,65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_mapDisplay => 'Zobrazenie mapy';

  @override
  String get appSettings_showRepeaters => 'Zobraziť opakovače';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Zobraziť opakujúce sa uzly na mape';

  @override
  String get appSettings_showChatNodes => 'Zobraziť uzly chatových správ';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Zobraziť chatové uzly na mape';

  @override
  String get appSettings_showOtherNodes => 'Zobraziť ďalšie uzly';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Zobraziť ostatné typy uzlov na mape';

  @override
  String get appSettings_timeFilter => 'Filtrovacie Časové Obdoby';

  @override
  String get appSettings_timeFilterShowAll => 'Zobraziť všetky uzly';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Zobraziť uzly z posledných $hours hodín';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filtračný čas mapy';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Zobraziť uzly objavené v:';

  @override
  String get appSettings_allTime => 'Všetky časy';

  @override
  String get appSettings_lastHour => 'Posledná hodina';

  @override
  String get appSettings_last6Hours => 'Posledné 6 hodín';

  @override
  String get appSettings_last24Hours => 'Posledných 24 hodín';

  @override
  String get appSettings_lastWeek => 'Minul týždeň';

  @override
  String get appSettings_unitsTitle => 'Jednotky';

  @override
  String get appSettings_unitsMetric => 'Metrické (m / km)';

  @override
  String get appSettings_unitsImperial => 'Imperiálne (ft / mi)';

  @override
  String get appSettings_debugCard => 'Ladenie';

  @override
  String get appSettings_appDebugLogging => 'Záznamy ladenia aplikácie';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Logovací správy aplikácie pre ladenie';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Aplikácia povolila ladenie protokolmi';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Zabudované ladenie aplikácie je vypnuté.';

  @override
  String get appSettings_incrementalContactSync =>
      'Prírastková synchronizácia kontaktov';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Po opätovnom pripojení žiadať od rádia len kontakty zmenené od minula';

  @override
  String get contacts_title => 'Kontakty';

  @override
  String get contacts_noContacts => 'Zatiaľ žiadne kontakty.';

  @override
  String get contacts_shareMyQrCode => 'Zdieľať môj QR kód';

  @override
  String get contacts_shareQrCodeDesc =>
      'Nechajte ostatných naskenovať kód a pridať si vás ako kontakt';

  @override
  String get contacts_contactsWillAppear =>
      'Kontakty sa zobrazia, keď zariadenia spúšťajú reklamu.';

  @override
  String get contacts_unread => 'Neprečítané';

  @override
  String get contacts_searchContactsNoNumber => 'Hľadať kontakty...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Vyhľadávajte kontakty...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Hľadať $number$str obľúbené...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Hľadať $number$str používateľov...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Hľadať $number$str opakovače...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Hľadaj $number$str serverov miestností...';
  }

  @override
  String get contacts_noUnreadContacts => 'Žiadne neprečítané kontakty';

  @override
  String get contacts_noContactsFound =>
      'Neboli nájdených žiadnych kontaktov ani skupiny.';

  @override
  String get contacts_deleteContact => 'Odstrániť kontakt';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Naozaj chcete odstrániť $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Kontakt $contactName bol odstránený.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Nepodarilo sa odstrániť $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Filtru nezodpovedajú žiadne kontakty.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Odstrániť $contactName z kontaktov?';
  }

  @override
  String get contacts_manageRepeater => 'Spravovať opakované zoznamy';

  @override
  String get contacts_manageRoom => 'Spravovať server miestnosti';

  @override
  String get contacts_roomLogin => 'Prihlásenie do miestnosti';

  @override
  String get contacts_openChat => 'Otvorené Chat';

  @override
  String get contacts_editGroup => 'Upraviť skupinu';

  @override
  String get contacts_deleteGroup => 'Vymažť skupinu';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Odstrániť \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'Nová skupina';

  @override
  String get contacts_groupName => 'Názov skupiny';

  @override
  String get contacts_groupNameRequired => 'Skupina musí mať názov.';

  @override
  String get contacts_groupNameReserved => 'Tento názov skupiny je rezervovaný';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Skupina \"$name\" už existuje';
  }

  @override
  String get contacts_filterContacts => 'Filtrovať kontakty...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Žiadne kontakty neodídu vášmu filtru.';

  @override
  String get contacts_noMembers => 'Žiadni členovia';

  @override
  String get contacts_lastSeenNow => 'Posledné zreteľné zobrazenie teraz';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Posledné zobrazenie $minutes min. dozadu';
  }

  @override
  String get contacts_lastSeenHourAgo =>
      'Zobral/Zabral poslednýkrát pred hodinou.';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Posledné zobrazenie $hours hodín dozadu';
  }

  @override
  String get contacts_lastSeenDayAgo =>
      'Zobral/Zabral posledný raz pred 1 dňom.';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Posledné zobrazenie $days dní dozadu';
  }

  @override
  String get contact_info => 'Kontaktné informácie';

  @override
  String get contact_settings => 'Nastavenia kontaktov';

  @override
  String get contact_telemetry => 'Telemetria';

  @override
  String radioAsk_title(String name) {
    return 'Opýtať sa rádia $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Funguje aj pri vypnutom telefóne';

  @override
  String get radioAsk_waiting => 'Čaká sa na inú otázku';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Pýta sa… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Znova overuje… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Znova overí o $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Rádio $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Bez polohy GPS';

  @override
  String get radioAsk_noFix => 'Môže byť stará: bez GPS fixu';

  @override
  String get radioAsk_unchanged => 'Môže byť stará: bez zmeny za 1 min';

  @override
  String get radioAsk_notChecked => 'Druhá otázka zlyhala';

  @override
  String get radioAsk_noAnswer => 'Žiadna odpoveď';

  @override
  String get radioAsk_showOnMap => 'Zobraziť na mape';

  @override
  String get radioAsk_askAgain => 'Opýtať sa znova';

  @override
  String get radioAsk_trackAsked =>
      'Aj telefón tejto osoby bol požiadaný o jej stopu; zobrazí sa na mape.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Rádio $name · $time';
  }

  @override
  String get contact_nickname => 'Prezývka';

  @override
  String get contact_fullName => 'Celé meno';

  @override
  String get contact_note => 'Poznámka';

  @override
  String get contact_nameAndNoteHint =>
      'Zostáva v tomto zariadení a v zálohách rádia. Nikdy sa neodosiela.';

  @override
  String get contact_lastSeen => 'Naposledy videný';

  @override
  String get contact_clearChat => 'Vymazať chat';

  @override
  String get contact_teleBase => 'Báza telemetrie';

  @override
  String get contact_teleBaseSubtitle =>
      'Povoliť zdieľanie úrovne batérie a základnej telemetrie';

  @override
  String get contact_teleLoc => 'Lokácia telemetrie';

  @override
  String get contact_teleLocSubtitle => 'Povoliť zdieľanie údajov o lokalite';

  @override
  String get contact_teleEnv => 'Prostredie telemetrie';

  @override
  String get contact_teleEnvSubtitle =>
      'Povoliť zdieľanie údajov senzorov prostredia';

  @override
  String get contacts_publicKey => 'Verejný kľúč';

  @override
  String get channels_title => 'Kanály';

  @override
  String get channels_noChannelsConfigured => 'Neobsiahnuté žiadne kanály';

  @override
  String get channels_addPublicChannel => 'Pridať verejný kanál';

  @override
  String get channels_searchChannels => 'Vyhľadávajte kanály...';

  @override
  String get channels_noChannelsFound => 'Neobsiahlo sa žiadnych kanálov.';

  @override
  String channels_channelIndex(int index) {
    return 'Kanál $index';
  }

  @override
  String get channels_hashtagChannel => 'Kanál s hashtagom';

  @override
  String get channels_public => 'Veľké verejné';

  @override
  String get channels_private => 'Osobné';

  @override
  String get channels_publicChannel => 'Veľké verejne kanály';

  @override
  String get channels_privateChannel => 'Osobné kanál';

  @override
  String get channels_editChannel => 'Upraviť kanál';

  @override
  String get channels_shareChannel => 'Zdieľať kanál';

  @override
  String get channels_shareChannelInstructions =>
      'Naskenujte QR kód a pridajte kanál.';

  @override
  String get channels_secretKey => 'Tajný kľúč';

  @override
  String get channels_meshcoreUri => 'URI MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Upozornenie: Každý, kto naskenuje tento QR kód, získa prístup k tomuto kanálu.';

  @override
  String get channels_muteChannel => 'Stlmiť kanál';

  @override
  String get channels_unmuteChannel => 'Zrušiť stlmenie kanála';

  @override
  String get channels_deleteChannel => 'Odstrániť kanál';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Odstrániť \"$name\" aj so všetkými správami? To sa nedá zrušiť.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Kanál \"$name\" sa nepodarilo odstrániť';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Kanál \"$name\" bol odstránený';
  }

  @override
  String get channels_addChannel => 'Pridať kanál';

  @override
  String get channels_channelIndexLabel => 'Index kanála';

  @override
  String get channels_channelName => 'Názov kanálu';

  @override
  String get channels_usePublicChannel => 'Použite verejný kanál';

  @override
  String get channels_standardPublicPsk => 'Štandardný verejný PSK';

  @override
  String get channels_generateRandomPsk => 'Generovať náhodný PSK';

  @override
  String get channels_addChannelConfirmation => 'Chcete pridať tento kanál?';

  @override
  String get channels_noAvailableChannelSlots =>
      'Nie sú voľné miesta pre kanály.';

  @override
  String get appSettings_mentionNotifications => 'Upozornenia na zmienky';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Keď vás niekto spomenie alebo vám odpovie — aj v stlmených kanáloch';

  @override
  String notification_mentionIn(String channelName) {
    return 'Zmienka v $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Kanál \"$name\" pridaný';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Upraviť kanál $index';
  }

  @override
  String get channels_smazCompression => 'Odstránenie kompresie SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Kanál \"$name\" bol aktualizovaný';
  }

  @override
  String get channels_sortBy => 'Triediť podľa';

  @override
  String get channels_sortManual => 'Ručne';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Posledné správy';

  @override
  String get channels_sortUnread => 'Nezriadené';

  @override
  String get channels_createPrivateChannel => 'Vytvorte súkromný kanál';

  @override
  String get channels_createPrivateChannelDesc =>
      'Zabezpečené pomocou tajného kľúča.';

  @override
  String get channels_joinPublicChannel => 'Pripojte sa k verejnému kanálu';

  @override
  String get channels_joinPublicChannelDesc =>
      'Któvek sátó na tutó kanalizovát.';

  @override
  String get channels_scanQrCode => 'Skenujte QR kód';

  @override
  String get channels_scanQrCodeComingSoon => 'Čoskoro';

  @override
  String get channels_keepCapitals => 'Ponechať veľké písmená';

  @override
  String get chat_noMessages => 'Zatiaľ žiadne správy.';

  @override
  String get chat_sendMessage => 'Odoslať správu';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Pošli správu $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Pošlite správu na začiatok';

  @override
  String get chat_originalMessageNotFound => 'Neznámy pôvodný odkaz.';

  @override
  String chat_replyingTo(String name) {
    return 'Odpovedám $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Odpovedať $name';
  }

  @override
  String get chat_location => 'Lokalita';

  @override
  String get common_copiedToClipboard => 'Skopírované do schránky';

  @override
  String get common_copyToClipboard => 'Kopírovať do schránky';

  @override
  String get chat_typeMessage => 'Napište správu...';

  @override
  String get chat_searchMessages => 'Hľadať správy';

  @override
  String get chat_searchNoMatches => 'Žiadne zhody';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Správa je príliš dlhá (max $maxBytes bytov).';
  }

  @override
  String get chat_messageCopied => 'Správa skopírovaná';

  @override
  String get chat_copyPath => 'Kopírovať cestu';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skokov',
      few: '$count skoky',
      one: '1 skok',
    );
    return '$sender → mne, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cesta skopírovaná ($count skokov)',
      few: 'Cesta skopírovaná ($count skoky)',
      one: 'Cesta skopírovaná (1 skok)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Označiť text';

  @override
  String get chat_messageDeleted => 'Posolstvo odstránené';

  @override
  String get chat_sendGif => 'Odoslať GIF';

  @override
  String get chat_reply => 'Odpovedať';

  @override
  String get chat_newMessages => 'NOVÉ SPRÁVY';

  @override
  String get chat_addReaction => 'Pridať Reakciu';

  @override
  String get chat_mention => 'Spomenúť';

  @override
  String get dmChannel_menuLabel => 'Priama správa';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Poslať DM pre $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Skontrolujte kľúč a čas, kedy bol naposledy videný — mená nie sú jedinečné.';

  @override
  String get dmChannel_warningTitle => 'Je to naozaj tá osoba?';

  @override
  String get dmChannel_warningBody =>
      'Mená v kanáloch si každý volí sám a ktokoľvek ich môže napodobniť. Pri čomkoľvek citlivom najprv overte verejný kľúč tohto kontaktu iným spôsobom.';

  @override
  String get dmChannel_dontShowAgain => 'Už nezobrazovať';

  @override
  String get batterySleep_title => 'Udržať MeshTrax v chode';

  @override
  String get batterySleep_bodySamsung =>
      'Telefóny Samsung uspávajú aplikácie, aby šetrili batériu, čo odpojí vaše rádio. Otvorte Nastavenia → Aplikácie → MeshTrax → Batéria a zvoľte Neobmedzené. Skontrolujte aj Batéria → Obmedzenia používania na pozadí a uistite sa, že MeshTrax nie je v zozname Uspané aplikácie ani Aplikácie v hlbokom spánku.';

  @override
  String get batterySleep_bodyGeneric =>
      'Telefón môže MeshTrax na pozadí zastaviť, aby šetril batériu, čo odpojí vaše rádio. Otvorte nastavenia batérie a nastavte MeshTrax na Neobmedzené (alebo Bez obmedzení). Na niektorých telefónoch treba pre MeshTrax zapnúť aj Automatické spúšťanie.';

  @override
  String get batterySleep_openSettings => 'Otvoriť nastavenia';

  @override
  String get batterySleep_notNow => 'Teraz nie';

  @override
  String get batterySleep_settingsTile => 'Udržať MeshTrax v chode na pozadí';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Zabráňte šetriču batérie telefónu uspať MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'DM pre $name zatiaľ nie je možná';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Zatiaľ nemáte kľúč tejto osoby a ona potrebuje váš, aby mohla odpovedať — kľúče sa šíria len v inzerátoch. \"Poslať môj inzerát\" odošle váš priamo odtiaľto. \"Opýtať sa v kanáli\" napíše žiadosť do poľa správy, aby ste ju mohli odoslať.';

  @override
  String get dmChannel_askInChannel => 'Opýtať sa v kanáli';

  @override
  String get dmChannel_sendMyAdvert => 'Poslať môj inzerát';

  @override
  String get dmChannel_askText =>
      'pošli prosím inzerát, nech ti môžem napísať DM';

  @override
  String get dmChannel_watching =>
      'Čakám na inzerát tejto osoby — keď príde, opýtam sa vás tu.';

  @override
  String dmChannel_advertHeard(String name) {
    return 'Kontakt $name je teraz dostupný';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Úroveň priblíženia';

  @override
  String get common_reset => 'Obnoviť';

  @override
  String get chat_reactionsTitle => 'Reakcie';

  @override
  String get chat_reactionUnknownSender => 'Neznámy';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender: reakcia na správu, ktorá nie je v tomto chate';
  }

  @override
  String get chat_me => 'Mne';

  @override
  String get emojiCategorySmileys => 'Emoji';

  @override
  String get emojiCategoryGestures => 'Gestá';

  @override
  String get emojiCategoryHearts => 'Srdcia';

  @override
  String get emojiCategoryObjects => 'Objekty';

  @override
  String get gifPicker_title => 'Vyberte GIF';

  @override
  String get gifPicker_searchHint => 'Vyhľadávajte GIFy...';

  @override
  String get gifPicker_poweredBy => 'Napájané spoločnosťou GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Neboli nájdené žiadne GIFy.';

  @override
  String get gifPicker_failedLoad => 'Nepodarilo sa načítať GIFy';

  @override
  String get gifPicker_failedSearch => 'Nepodarilo sa vyhľadať GIFy';

  @override
  String get gifPicker_noInternet => 'Žiadna internetová konektivita';

  @override
  String get debugLog_appTitle => 'Záznam ladenia aplikácie';

  @override
  String get debugLog_bleTitle => 'Log BLE Debug';

  @override
  String get debugLog_copyLog => 'Kopírovať záznam';

  @override
  String get debugLog_saveLog => 'Uložiť záznam do súboru';

  @override
  String get debugLog_saved => 'Záznam uložený';

  @override
  String get debugLog_saveCancelled => 'Ukladanie zrušené';

  @override
  String get debugLog_filterAll => 'Všetko';

  @override
  String get debugLog_filterWarnings => 'Varovania';

  @override
  String get debugLog_filterErrors => 'Chyby';

  @override
  String get debugLog_clearLog => 'Vymažať záznam';

  @override
  String get debugLog_copied => 'Záznam ladenia skopírovaný';

  @override
  String get debugLog_bleCopied => 'Kopírovaný záznam z BLE.';

  @override
  String get debugLog_noEntries =>
      'Zatiaľ neboli zaznamenané žiadne debug logy.';

  @override
  String get debugLog_enableInSettings =>
      'Povolte ladicové logy v nastaveniach';

  @override
  String get debugLog_frames => 'Rámce';

  @override
  String get debugLog_rawLogRx => 'Raw Log-RX';

  @override
  String get debugLog_noBleActivity => 'Zatiaľ žiadna aktivita BLE.';

  @override
  String debugFrame_length(int count) {
    return 'Dĺžka rámca: $count bajtov';
  }

  @override
  String debugFrame_command(String value) {
    return 'Prikáž: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Textová zvesť:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Cieľový PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Časové označenie: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Žiadne vlajky: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Typ textu: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Príkaz CLI';

  @override
  String get debugFrame_textTypePlain => 'Jednoduché';

  @override
  String debugFrame_text(String text) {
    return '- Text: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex Dump:';

  @override
  String get chat_hopSingular => 'Skok';

  @override
  String get chat_hopPlural => 'Skákať';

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
  String get chat_setCustomPath => 'Nastaviť vlastnú cestu';

  @override
  String get chat_fullPath => 'Celá cesta';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Podrobnosti o ceste zatiaľ dostupné nie sú. Skúste poslať správu na obnovenie.';

  @override
  String get chat_type => 'Napište';

  @override
  String get chat_path => 'Cesta';

  @override
  String get chat_publicKey => 'Verejný kľúč';

  @override
  String get chat_compressOutgoingMessages => 'Komprimovať odoslané správy';

  @override
  String get chat_floodForced => 'Povodňová (nutená)';

  @override
  String get chat_directForced => 'Priame (donútené)';

  @override
  String chat_hopsForced(int count) {
    return '$count skokov (nutené)';
  }

  @override
  String get chat_floodAuto => 'Povod (automaticky)';

  @override
  String get chat_direct => 'Priamo';

  @override
  String get chat_poiShared => 'Zdieľané body záujmu';

  @override
  String chat_unread(int count) {
    return 'Nezriadené: $count';
  }

  @override
  String get chat_openLink => 'Otvoriť odkaz?';

  @override
  String get chat_openLinkConfirmation =>
      'Chcete otvoriť tento odkaz v prehliadači?';

  @override
  String get chat_open => 'Otvoriť';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Nepodarilo sa otvoriť odkaz: $url';
  }

  @override
  String get chat_invalidLink => 'Neplatný formát odkazu';

  @override
  String get map_noNodesWithLocation => 'Žiadne uzly s údajmi o polohe';

  @override
  String get map_nodesNeedGps =>
      'Na mape sa zobrazia len uzly, ktoré zdieľajú GPS';

  @override
  String map_nodesCount(int count) {
    return 'Uzly: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Krúžky: $count';
  }

  @override
  String get map_chat => 'Rozhovor';

  @override
  String get map_repeater => 'Opakovanie';

  @override
  String get map_room => 'Izba';

  @override
  String get map_sensor => 'Senzor';

  @override
  String get map_pinDm => 'Zabudka (DM)';

  @override
  String get map_pinPrivate => 'Zabudka (Osobná)';

  @override
  String get map_pinPublic => 'Zablokovať (verejne)';

  @override
  String get map_lastSeen => 'Posledné zreteľné zobrazenie';

  @override
  String get map_disconnectConfirm =>
      'Ste si istý/á, že chcete odpojiť od tohto zariadenia?';

  @override
  String get map_from => 'Od';

  @override
  String get map_source => 'Zdroj';

  @override
  String get map_flags => 'Zástavy';

  @override
  String get map_shareMarkerHere => 'Zdieľte značku tu';

  @override
  String get map_lastKnown => 'Naposledy známa';

  @override
  String map_lastKnownAt(String time) {
    return 'Naposledy známa · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Začiatok: vaša naposledy známa poloha, môže byť stará';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Začiatok: vaša naposledy známa poloha ($time), môže byť stará';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Začiatok: kde ste boli o $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Začína $distance od miesta štartu, mimo zmapovaných ciest';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax nevie o uzávierkach, vymytých cestách ani o tom, ktoré cesty vyžadujú 4x4. Pred odchodom si overte aktuálny stav.';

  @override
  String route_dataDate(String date) {
    return 'Mapové údaje z $date';
  }

  @override
  String get gps_lastKnown => 'Vaša naposledy známa poloha, môže byť stará';

  @override
  String gps_lastKnownAt(String time) {
    return 'Vaša naposledy známa poloha ($time), môže byť stará';
  }

  @override
  String get map_setAsMyLocation => 'Nastavte ako moju polohu';

  @override
  String get map_pinLabel => 'Označka upozornenia';

  @override
  String get map_label => 'Značka';

  @override
  String get map_pointOfInterest => 'Bod záujmu';

  @override
  String get map_sendToContact => 'Pošleť na kontakt';

  @override
  String get map_sendToChannel => 'Poslať do kanálu';

  @override
  String get map_noChannelsAvailable => 'Неexistujú žiadne kanály.';

  @override
  String get map_publicLocationShare => 'Zdieľiť verejnú lokalitu';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Zdieľať polohu v $channelLabel? Kanál je verejný: uvidí ju každý.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Pripojte sa k zariadeniu na zdieľanie značiek';

  @override
  String get map_filterNodes => 'Filtrovať uzly';

  @override
  String get map_chatNodes => 'Chatové uzly';

  @override
  String get map_repeaters => 'Opakovadlá';

  @override
  String get map_otherNodes => 'Ostatné uzly';

  @override
  String get map_showOverlaps => 'Prekrývanie opakovača kľúča';

  @override
  String get map_keyPrefix => 'Päťciferné predpona';

  @override
  String get map_filterByKeyPrefix => 'Filtrovať podľa predponového kľúča';

  @override
  String get map_publicKeyPrefix => 'Prefix verejného kľúča';

  @override
  String get map_showDiscoveryContacts => 'Zobraziť kontakty objavov';

  @override
  String get map_guessedLocation => 'Odhadnutá lokalita';

  @override
  String get map_whichOne => 'Ktorý z nich?';

  @override
  String get map_lastSeenTime => 'Posledný čas sledovania';

  @override
  String get map_timeFilterPins =>
      'Skryť špendlíky staršie ako „Posledný čas sledovania“';

  @override
  String get map_sharedPin => 'Zdieľaný PIN';

  @override
  String get map_joinRoom => 'Pripojiť miestnosť';

  @override
  String get map_manageRepeater => 'Spravovať Opakovanie';

  @override
  String get map_tapToAdd => 'Kliknite na uzly, aby ste ich pridali k ceste.';

  @override
  String get map_runTrace => 'Spustiť trasovaním cesty';

  @override
  String get map_runTraceWithReturnPath => 'Vráťte sa späť po tej istej ceste.';

  @override
  String get map_removeLast => 'Odstrániť posledný';

  @override
  String get map_pathTraceCancelled => 'Zrušenie stopáže cesty bolo zrušené.';

  @override
  String get time_justNow => 'Príbeh';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes min dozadu';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours h dozadu';
  }

  @override
  String time_daysAgo(int days) {
    return '$days dní dozadu';
  }

  @override
  String get time_hour => 'hodina';

  @override
  String get time_hours => 'hodiny';

  @override
  String get time_day => 'deň';

  @override
  String get time_days => 'dni';

  @override
  String get time_week => 'týždeň';

  @override
  String get time_weeks => 'týždne';

  @override
  String get time_month => 'mesiac';

  @override
  String get time_months => 'mesiace';

  @override
  String get time_minutes => 'minúty';

  @override
  String get time_allTime => 'Všetko Časom';

  @override
  String get dialog_disconnect => 'Odpojiť';

  @override
  String get dialog_disconnectConfirm =>
      'Ste si istý/á, že chcete odpojiť od tohto zariadenia?';

  @override
  String get login_repeaterLogin => 'Opätovné prihlásenie';

  @override
  String get login_roomLogin => 'Prihlásenie do miestnosti';

  @override
  String get login_password => 'Heslo';

  @override
  String get login_enterPassword => 'Zadajte heslo';

  @override
  String get login_savePassword => 'Uložiť heslo';

  @override
  String get login_autoLogin => 'Automatické prihlásenie';

  @override
  String get login_autoLoggingIn => 'Prihlasovanie uloženým heslom…';

  @override
  String get login_cancelAutoLogin => 'Zrušiť automatické prihlásenie';

  @override
  String get login_savePasswordSubtitle =>
      'Heslo bude bezpečne uložené na tomto zariadení.';

  @override
  String get login_repeaterDescription =>
      'Zadajte heslo opakovača, aby ste získali prístup k nastaveniam a stavu.';

  @override
  String get login_roomDescription =>
      'Zadajte heslo do miestnosti na prístup k nastaveniam a stavu.';

  @override
  String get login_login => 'Prihlásiť';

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
    return 'Skúšaj $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Prihlasovanie… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Prihlásené';

  @override
  String get repeater_noAnswer => 'Bez odpovede';

  @override
  String login_failed(String error) {
    return 'Prihlásenie zlyhalo: $error';
  }

  @override
  String get login_failedMessage =>
      'Prihlásenie zlyhalo. Heslo je nesprávne alebo je opakovač nedostupný.';

  @override
  String get common_reload => 'Načítať';

  @override
  String get common_clear => 'Zmazať';

  @override
  String get path_hexPrefixInstructions =>
      'Zadajte 2-miestne hexové predpony pre každú fázu, oddelené čiarkami.';

  @override
  String get path_hexPrefixExample =>
      'A1,F2,3C (každý uzel používa prvý bajt svojho verejného kľúča)';

  @override
  String get path_helperMaxHops =>
      'Max 64 skokov. Každý prefix je 2 hexadecimálne znaky (1 bajt).';

  @override
  String get repeater_management => 'Správa opakérov';

  @override
  String get room_management => 'Správa servera miestnosti';

  @override
  String get repeater_guest => 'Informácie o opakovači';

  @override
  String get repeater_readOnly => 'Informácie o opakovači, len na čítanie';

  @override
  String get room_guest => 'Informácie o serveri';

  @override
  String get repeater_managementTools => 'Nástroje na správu';

  @override
  String get repeater_guestTools => 'Nástroje pre hostí';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Zobraziť stav, štatistiky a susedov repeatera';

  @override
  String get repeater_telemetry => 'Telemetria';

  @override
  String get repeater_telemetrySubtitle =>
      'Zobraziť telemetriu senzorov a systémových štatistík';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Pošlite príkazy opakovaču';

  @override
  String get repeater_neighbors => 'Súsezný';

  @override
  String get repeater_neighborsSubtitle => 'Zobraziť susedné body bez skokov.';

  @override
  String get repeater_settings => 'Nastavenia';

  @override
  String get repeater_settingsSubtitle => 'Konfigurujte parametre opakovača';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Synchronizácia hodiniek po prihlávení';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automaticky posielajte notifikáciu \"synchronizácia času\" po úspešnom prihládení.';

  @override
  String get repeater_statusTitle => 'Status opakého zboru';

  @override
  String get repeater_refresh => 'Obnoviť';

  @override
  String get repeater_statusRequestTimeout => 'Požiadavka stavu zlyhala.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Chyba pri načítaní stavu: $error';
  }

  @override
  String get repeater_systemInformation => 'Informácie o systéme';

  @override
  String get repeater_battery => 'Batéria';

  @override
  String get repeater_clockAtLogin => 'Čas (při přihlášení)';

  @override
  String get repeater_uptime => 'Dostupnosť';

  @override
  String get repeater_queueLength => 'Dĺžka fronty';

  @override
  String get repeater_debugFlags => 'Kontrolné značky';

  @override
  String get repeater_radioStatistics => 'Rádio Štatistiky';

  @override
  String get repeater_lastRssi => 'Posledná RSSI';

  @override
  String get repeater_lastSnr => 'Posledný SNR';

  @override
  String get repeater_noiseFloor => 'Hladina šumu';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Statistiky balíka';

  @override
  String get repeater_sent => 'Odoslané';

  @override
  String get repeater_received => 'Prišlo';

  @override
  String get repeater_duplicates => 'Duplikáty';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days dní ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Celkem: $total, Povodňový režim: $flood, Priamy: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Celkem: $total, Povodňový režim: $flood, Priamy: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Pond: $flood, Priamy: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Celkem: $total';
  }

  @override
  String get repeater_settingsTitle => 'Nastavenia Opakovača';

  @override
  String get repeater_basicSettings => 'Základné nastavenia';

  @override
  String get repeater_repeaterName => 'Opakovacia názov';

  @override
  String get repeater_repeaterNameHelper => 'Zobrazenie názvu tohto opakovača';

  @override
  String get repeater_ownerInfo => 'Údaje o vlastníkovi';

  @override
  String get repeater_ownerInfoHelper =>
      'Kto ho prevádzkuje a ako ho kontaktovať';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Vyžaduje firmvér 1.12 alebo novší';

  @override
  String get repeater_adminPassword => 'Heslo administrátora';

  @override
  String get repeater_adminPasswordHelper => 'Celý prístupový heslo';

  @override
  String get repeater_guestPassword => 'Heslo hosťa';

  @override
  String get repeater_guestPasswordHelper => 'Prístupový heslo iba na čítanie';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Členovia sa týmto heslom prihlasujú a prispievajú';

  @override
  String get repeater_radioSettings => 'Nastavenia rádia';

  @override
  String get repeater_frequencyMhz => 'Frekvencia (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Šírka pásma';

  @override
  String get repeater_spreadingFactor => 'Šírenie faktoru';

  @override
  String get repeater_codingRate => 'Rýchlosť kódovania';

  @override
  String get repeater_locationSettings => 'Nastavenia polohy';

  @override
  String get repeater_latitude => 'Súradnica';

  @override
  String get repeater_latitudeHelper => 'Desatinné zložky (napr. 37.7749)';

  @override
  String get repeater_longitude => 'Dĺžka';

  @override
  String get repeater_longitudeHelper => 'Desatinné zložky (napr. -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Funkcie';

  @override
  String get repeater_packetForwarding => 'Riadenie prienikov';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Povolte opakovač na smerovanie paketov.';

  @override
  String get repeater_guestAccess => 'Prístup pre hostí';

  @override
  String get repeater_guestAccessSubtitle =>
      'Umožniť prístup hosta iba na čítanie.';

  @override
  String get repeater_privacyMode => 'Režim ochrany súkromia';

  @override
  String get repeater_privacyModeSubtitle => 'Skryť meno/poloha v reklamách';

  @override
  String get repeater_advertisementSettings => 'Nastavenia reklamy';

  @override
  String get repeater_localAdvertInterval => 'Lokálna reklamná časová obdoba';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minút';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Interval reklamnej povodňovej reklamy';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours hodín';
  }

  @override
  String get repeater_encryptedAdvertInterval => 'Šifrovaný reklamný interval';

  @override
  String get repeater_dangerZone => 'Nebezpečná zóna';

  @override
  String get repeater_rebootRepeater => 'Restart Repetér';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Resetovať vysielací prístroj';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Ste si istý, že chcete tento opakovač restartovať?';

  @override
  String get repeater_radioChangeTitle => 'Zmeniť nastavenia rádia?';

  @override
  String get repeater_radioChangeBody =>
      'Prejavia sa po reštarte opakovača. Potom ho toto rádio dosiahne len s rovnakými nastaveniami.';

  @override
  String get repeater_regenerateIdentityKey => 'Generovať kľúč identity';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Generovať nový pár verejných/privátnych kľúčov';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Toto vytvorí nový identitu pre opakovač. Pokračovať?';

  @override
  String get repeater_eraseFileSystem => 'Vymažať Systémový Reťazec';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formátovať systém opakujúcich sa súborov';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'VAROVANIE: Toto zmaže všetky dáta na opakovači. To sa nedá zrušiť!';

  @override
  String get repeater_eraseSerialOnly =>
      'Odstránenie je dostupné len cez sériové rozhranie.';

  @override
  String repeater_commandSent(String command) {
    return 'Poforovaný príkaz: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Chyba pri odeslaní príkazu: $error';
  }

  @override
  String get repeater_confirm => 'Potvrdiť';

  @override
  String get repeater_settingsSaved => 'Nastavenia boli uložené úspešne.';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Chyba pri ukladaní nastavení: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Obnoviť základné nastavenia';

  @override
  String get repeater_refreshRadioSettings => 'Obnoviť Nastavenia Rádií';

  @override
  String get repeater_refreshTxPower => 'Obnoviť TX napájanie';

  @override
  String get repeater_refreshLocationSettings => 'Obnoviť Nastavenia Miesta';

  @override
  String get repeater_refreshPacketForwarding => 'Obnoviť smerovanie paketov';

  @override
  String get repeater_refreshGuestAccess => 'Obnoviť prístup hosťa';

  @override
  String get repeater_refreshPrivacyMode => 'Obnoviť Ochranný režim';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Obnoviť nastavenia reklamy';

  @override
  String repeater_refreshed(String label) {
    return '$label sa znova načítalo';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Chyba pri obnovení $label';
  }

  @override
  String get repeater_cliTitle => 'Opakovacia CLI';

  @override
  String get repeater_debugNextCommand => 'Oprava Nasledujúceho Príkaz';

  @override
  String get repeater_commandHelp => 'Pomoc';

  @override
  String get repeater_clearHistory => 'Vymazať históriu';

  @override
  String get repeater_noCommandsSent =>
      'Zatiaľ neboli odeslané žiadne príkazy.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Zadajte príkaz nižšie alebo použite rýchle príkazy';

  @override
  String get repeater_enterCommandHint => 'Zadajte príkaz...';

  @override
  String get repeater_previousCommand => 'Predchádzajúci príkaz';

  @override
  String get repeater_nextCommand => 'Nasledujúci príkaz';

  @override
  String get repeater_enterCommandFirst => 'Zadajte najprv príkaz';

  @override
  String get repeater_cliCommandFrameTitle => 'Rámok Príkaz CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Chyba: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Zísť meno';

  @override
  String get repeater_cliQuickGetRadio => 'Zísť po rádiu';

  @override
  String get repeater_cliQuickGetTx => 'Zísť TX';

  @override
  String get repeater_cliQuickNeighbors => 'Súsezný';

  @override
  String get repeater_cliQuickVersion => 'Verzia';

  @override
  String get repeater_cliQuickAdvertise => 'Reklama';

  @override
  String get repeater_cliQuickClock => 'Hodiny';

  @override
  String get repeater_cliQuickClockSync => 'Synchronizácia hodin';

  @override
  String get repeater_cliQuickDiscovery => 'Objaviť susedov';

  @override
  String get repeater_cliQuickRepeatOn => 'Zapnúť opakovanie';

  @override
  String get repeater_cliQuickRepeatOff => 'Vypnúť opakovanie';

  @override
  String get repeater_cliHelpAdvert => 'Odosiela reklamnú balíček.';

  @override
  String get repeater_cliHelpReboot =>
      'Resetuje zariadenie. (pozor, môže dôjsť k \'Timeoutu\', čo je normálne)';

  @override
  String get repeater_cliHelpClock =>
      'Zobrazuje aktuálny čas podľa hodiniek zariadenia.';

  @override
  String get repeater_cliHelpPassword =>
      'Nastaví nový administrátorský prístupový údaj pre zariadenie.';

  @override
  String get repeater_cliHelpVersion =>
      'Zobrazuje verziu zariadenia a dátum zostavenia firmvéru.';

  @override
  String get repeater_cliHelpClearStats =>
      'Resetuje rôzne štatistické počítadlá na nulu.';

  @override
  String get repeater_cliHelpSetAf => 'Nastavuje časový faktor.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Umožňuje alebo vypína zopakovaný príspevok pre tento uzol.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Server miestnosti) Ak je \'zapnuté\', potom bude povolený prístup s prázdnym heslom, ale nebude možné posielať správu do miestnosti. (iba čítať).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Nastavuje maximálny počet skokov pre vstupný povelový paket (ak je >= max, paket nie je preposlaný)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Nastavuje hranicu ruživeho ladenia (v dB). Predvolené je 14. Nastavením na 0 sa vypne detekcia ruživeho ladenia kanálu.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Nastavuje interval na reštartovanie Auto Gain Controlleru. Nastavenie na 0 vypne funkciu.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Povolí alebo pozastaví funkciiu \"dvojité potvrdenia\".';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Nastavuje interval časovača v minútach na odošle miestny (bezprostredný) reklamný paket. Nastavenie na 0 vypne funkciu.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Nastavuje interval časovača v hodinách na odeslanie reklamnej vlne. Nastavenie na 0 vypne.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Nastavuje/aktualizuje heslo hosťa. (pre opakované pripojenia môžu hosťovské prihlásenia posielať požadanie \"Get Stats\")';

  @override
  String get repeater_cliHelpSetName => 'Nastaví názov reklamy.';

  @override
  String get repeater_cliHelpSetLat =>
      'Nastaví geografickú šírku reklamnej mapy. (desatinné stupne)';

  @override
  String get repeater_cliHelpSetLon =>
      'Nastavuje longitudinu reklamnej mapy. (desatinné stupne)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Nastavuje úplne nové parametre rádia a uloží ich do preferencií. Požaduje príkaz \"reboot\" na aplikáciu.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Nastavenia (experimentálne) základné (musi byť > 1 pre účel) na aplikáciu mierneho onesenia prijatých paketov, na základe signálu/skóre. Nastavenie na 0 vypne.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Nastavuje faktor násobený časom na vzduchu pre paket v režime povodňovej vlny a s náhodným systémom slotov, aby sa oneskorene jeho prenosovanie (s cieľom znížiť pravdepodobnosť kolízii).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Podobne ako txdelay, ale pre aplikáciu náhodného oneskorenia pri preposlaní paketov v režime priameho prenosu.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Aktivovať/Zatvárať most.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Nastaviť odklad pred retransmisiou paketov.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Zvolte, či bude most retransmitovať prijaté alebo vysielané balíčky.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Nastavte sériový link baudrate pre rs232 mosty.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Nastaviť tajomstvo mosta pre eshnow mosty.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Nastavuje vlastný faktor na úpravu nahlásenej batériovej napätia (podporované len na vybraných doskách).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Nastaví dočasné rádiové parametre pre zadaný počet minút, po skončení sa vráti k pôvodným rádiovým parametrom. (nepočuva sa do preferencií).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Zmení ACL. Odstráni zodpovedný záznam (podľa prefixa pubkey), ak je \"permissions\" rovné 0. Pridá nový záznam, ak je pubkey-hex plnej dĺžky a momentálne sa nenachádza v ACL. Aktualizuje záznam podľa zodpovedajúceho prefixa pubkey. Bitové oprávnenia sa líšia podľa funkčnej roly, ale nízke 2 bity sú: 0 (Hostiteľ), 1 (Čítanie len), 2 (Čítanie a zápis), 3 (Správca).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Zísť typ mosta: žiadny, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Začína protokolovanie balíkov do systému súborov.';

  @override
  String get repeater_cliHelpLogStop =>
      'Zastaví protokolovanie paketov do systémového súboru.';

  @override
  String get repeater_cliHelpLogErase =>
      'Odstráni záznamy z balíkov z systému súborov.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Zobrazuje zoznam iných repeaterových uzlov zasielaných cez zero-hop reklamy. Každý riadok je id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Odstráni prvú zhodujúcu položku (podľa prefixu pubkey (hex)) z zoznamu susedov.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'Poznámka: toto je špeciálna multi-príkázová inštancia. Každé nasledujúce príkaza je názov oblasti (zapustený s medzerami na indikáciu hierarchického pomeru, s minimálne jednou medzerou). Ukončené odeslaním prázdnej platnej linky/príkazu.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Hľadá región s daným príponou názvu (alebo \"\\\" pre globálny rozsah). Odpovedá \"-> región-název (rodič-název) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Pridá alebo aktualizuje definíciu regiónu s daným menom.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Odstráni definíciu oblasti s daným názvom. (musí zodpovedať presne a nemala by mať podoblasti)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Nastavuje povolenie \'P\'lávu pre zadanú oblasť. (\'\' pre globálny/dedičský rozsah)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Odstráni povolenie \'F\'lood\' pre zadanú oblasť. (UPOZORNENIE: v tejto fáze nie je odporúčané ho používať na globálnom/dedskom rozsahu!!).';

  @override
  String get repeater_cliHelpRegionHome =>
      'Odpovedá s aktuálnou \'domovskou\' oblasťou. (Poznámka aplikovaná zatiaľ nikde, vyhradené na budúce)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Nastaví \'domovskú\' oblasť.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Uloží zoznam/mapu regiónov do úložiska.';

  @override
  String get repeater_cliHelpGps =>
      'Zobrazuje stav GPS. Ak je GPS vypnutý, odpovedá len \"off\", ak je zapnutý, odpovedá s \"on\", stavom, fixom a počtom satelitov.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Prepínač stavu GPS napájania.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Synchronizuje čas uzla s GPS hodinami.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Nastaví polohu uzla na GPS súradnice a uloží preferencie.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Poskytuje konfiguráciu reklamy pre uzol:\n- žiadna: nezahrňte polohu do reklám\n- zdieľať: zdieľajte GPS polohu (z SensorManager)\n- nastavenia: zobrazujte polohu uloženú v nastaveniach';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Nastavuje konfiguráciu reklamy na zadané miesto.';

  @override
  String get repeater_cliHelpIntro =>
      'Klepnutím na príkaz ho vložíte do poľa, potom nahraďte časti v zložených zátvorkách. Klepnutím na tlačidlo get prečítate dané nastavenie. Toto sú príkazy firmvéru 1.18; starší firmvér nemusí mať všetky.';

  @override
  String get repeater_cliSectionRadio => 'Rádio';

  @override
  String get repeater_cliSectionPower => 'Napájanie';

  @override
  String get repeater_cliSectionRegions => 'Regióny';

  @override
  String get repeater_cliSectionSensors => 'Senzory';

  @override
  String get repeater_cliSectionRoom => 'Server miestnosti';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Odošle inzerát, ktorý počujú len rádiá v priamom dosahu. Opakovače ho ďalej neposielajú.';

  @override
  String get repeater_cliHelpClockSync =>
      'Nastaví hodiny zariadenia podľa času vášho telefónu. Hodiny sa dajú posunúť len dopredu.';

  @override
  String get repeater_cliHelpTime =>
      'Nastaví hodiny na čas Unix v sekundách. Hodiny sa dajú posunúť len dopredu.';

  @override
  String get repeater_cliHelpBoard => 'Zobrazí výrobcu a model dosky.';

  @override
  String get repeater_cliHelpGetRole =>
      'Zobrazí rolu firmvéru, napríklad opakovač alebo server miestnosti.';

  @override
  String get repeater_cliHelpGetPublicKey => 'Zobrazí verejný kľúč zariadenia.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Vráti hodiny späť na máj 2024 a reštartuje zariadenie. Použite to, keď sa hodiny predbiehajú, a potom spustite clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Vypne zariadenie, kým nestlačíte jeho tlačidlo alebo ho neodpojíte a znova nepripojíte k napájaniu. shutdown robí to isté.';

  @override
  String get repeater_cliHelpStartOta =>
      'Spustí bezdrôtovú aktualizáciu firmvéru na doskách, ktoré ju podporujú. Odpoveď povie, ako sa pripojiť.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Uverejní správu v miestnosti priamo zo servera miestnosti.';

  @override
  String get repeater_cliHelpGetFreq => 'Zobrazí frekvenciu rádia v MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Nastaví vysielací výkon LoRa v dBm. Prejaví sa hneď.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Nastaví podiel času, ktorý môže rádio stráviť vysielaním, v percentách. Je to faktor vysielacieho času v iných jednotkách.';

  @override
  String get repeater_cliHelpSetCad =>
      'Zapne alebo vypne detekciu aktivity kanála: rádio pred vysielaním počúva iné signály LoRa.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Zapne alebo vypne zvýšené zosilnenie príjmu na rádiách, ktoré ho majú.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Len rádiá LR2021: počúva aj ďalšie faktory rozprestretia, najviac tri.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Nastaví údaje o vlastníkovi, ktoré zariadenie na požiadanie uvádza spolu so svojím názvom a verziou. Nový riadok zapíšte ako |.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Ako flood.max, ale pre záplavové pakety odoslané bez regiónu.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Ako flood.max, ale pre inzeráty. Predvolená hodnota je 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Nastaví, ako prísne opakovač zahadzuje záplavové pakety, ktoré krúžia v slučke. Predvolená hodnota je minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Nastaví, koľko bajtov pridá každý skok do cesty paketu: 0 pre 1 bajt, 1 pre 2 bajty, 2 pre 3 bajty.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Nahradí identitu zariadenia týmto súkromným kľúčom. Prejaví sa po reštarte. Stará identita sa stratí, ak ste si neuložili jej kľúč.';

  @override
  String get repeater_cliHelpPower =>
      'Zobrazí napätie batérie a či je pripojené napájanie cez USB, solárne alebo iné externé napájanie.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Zobrazí, či je zapnuté šetrenie energie.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Zapne alebo vypne šetrenie energie. Dosky nRF52 začnú šetriť hneď, dosky ESP32 po 2 minútach.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Zobrazí, či má doska správu napájania.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Zobrazí, či zariadenie beží na externé napájanie alebo na batériu.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Zobrazí, prečo sa zariadenie naposledy spustilo a prečo sa naposledy vyplo.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Zobrazí napätie batérie pri poslednom spustení zariadenia.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Zobrazí verziu zavádzača na doskách nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Požiada okolité opakovače o odpoveď, aby sa naplnil zoznam susedov.';

  @override
  String get repeater_cliHelpRegions =>
      'Vypíše regióny a v ktorých z nich je povolená záplava (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Pridá regióny jedným príkazom: každý názov sa zaradí pod predchádzajúci. Napíšte name|parent, ak chcete ďalší názov namiesto toho zaradiť pod tento nadradený región.';

  @override
  String get repeater_cliHelpRegionList =>
      'Vypíše regióny, v ktorých je záplava povolená (allowed) alebo nie (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Zobrazí predvolený región: ten, v ktorom odchádzajú vlastné záplavové pakety tohto zariadenia.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Nastaví predvolený región, alebo <null> pre žiadny. Nový názov sa pridá ako región. Uloží sa hneď.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Zobrazí podrobnosti GPS na hľadanie problémov.';

  @override
  String get repeater_cliHelpSensorList =>
      'Vypíše nastavenia senzorov dosky. Pridajte číslo, ak chcete začať ďalej v zozname.';

  @override
  String get repeater_cliHelpSensorGet => 'Zobrazí jedno nastavenie senzora.';

  @override
  String get repeater_cliHelpSensorSet => 'Zmení jedno nastavenie senzora.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Nastaví kanál Wi-Fi pre mosty ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Zoznam príkazov';

  @override
  String get repeater_commandsListNote =>
      'Poznámka: pre rôzne príkazy \"set ...\" existuje aj príkaz \"get ...\".';

  @override
  String get repeater_general => 'Obecné';

  @override
  String get repeater_settingsCategory => 'Nastavenia';

  @override
  String get repeater_bridge => 'Most';

  @override
  String get repeater_logging => 'Záznamy';

  @override
  String get repeater_neighborsRepeaterOnly => 'Súseznýci (iba opakovač)';

  @override
  String get repeater_regionNote =>
      'Regionové príkazy boli zavádzané na správu regionálnych definícií a oprávnení.';

  @override
  String get repeater_gpsManagement => 'Správa GPS';

  @override
  String get repeater_gpsNote =>
      'GPS príkaz bol zavádzaný na riadenie lokalitných tém.';

  @override
  String get telemetry_requestTimeout => 'Požiadavka telemetrie zlyhala.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Chyba pri načítaní telemetrie: $error';
  }

  @override
  String get telemetry_noData => 'Nejsú dostupné žiadne údaje z telemetrie.';

  @override
  String telemetry_updated(String time) {
    return 'Aktualizované $time';
  }

  @override
  String get telemetry_thisRepeater => 'Tento opakovač';

  @override
  String telemetry_sensor(int channel) {
    return 'Senzor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Vlhkosť';

  @override
  String get telemetry_pressureLabel => 'Tlak';

  @override
  String get telemetry_lightLabel => 'Svetlo';

  @override
  String get telemetry_batteryLabel => 'Batéria';

  @override
  String get telemetry_voltageLabel => 'Napätie';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU teplota';

  @override
  String get telemetry_temperatureLabel => 'Teplota';

  @override
  String get telemetry_currentLabel => 'Aktuálne';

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
  String get neighbors_receivedData => 'Obdielo dáta suseda';

  @override
  String get neighbors_requestTimedOut => 'Súďia žiadajú o časové ukončenie.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Chyba pri načítaní susedov: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Opakovadlá Súsezná';

  @override
  String get neighbors_noData =>
      'Nie je dostupná žiadna informácia o susedoch.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Neznáma $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Počuli sme to: $time dozadu';
  }

  @override
  String get channelPath_title => 'Cesta balíka';

  @override
  String get channelPath_viewMap => 'Zobraziť mapu';

  @override
  String get channelPath_otherObservedPaths => 'Ostatné pozorovacie cesty';

  @override
  String get channelPath_repeaterHops => 'Skoky opakovača';

  @override
  String get channelPath_noHopDetails =>
      'Podrobnosti o balíčku zatiaľ nie sú dostupné.';

  @override
  String get channelPath_messageDetails => 'Podrobnosti o zprávach';

  @override
  String get channelPath_senderLabel => 'Posielateľ';

  @override
  String get channelPath_timeLabel => 'Čas';

  @override
  String get channelPath_repeatsLabel => 'Opakovanie';

  @override
  String channelPath_pathLabel(int index) {
    return 'Cesta $index';
  }

  @override
  String get channelPath_observedLabel => 'Pozorované';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Sledovaný postup $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Žiadne údaje o polohe';

  @override
  String get channelPath_unknownPath => 'Neznáme';

  @override
  String get channelPath_floodPath => 'Povodňová';

  @override
  String get channelPath_directPath => 'Priamo';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'zostáva: $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Príliš dlhá pre MeshTrax: pôjde ako štandardná správa';

  @override
  String get chat_standardMode => 'Štandard';

  @override
  String get chat_switchToStandard =>
      'Posielať tomuto kontaktu štandardné správy';

  @override
  String get chat_switchToMeshTrax =>
      'Posielať tomuto kontaktu správy MeshTrax';

  @override
  String get chat_sentStandard => 'Štandardná správa';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Zachytené cestou, zostávalo: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 z $total skokov';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed z $total skokov';
  }

  @override
  String get channelPath_mapTitle => 'Mapa Trasy';

  @override
  String get channelPath_noRepeaterLocations =>
      'Pre túto cestu nie je dostupných žiadne polohy opakovačov.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Cesta $index (Hlavná)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Cesta';

  @override
  String get channelPath_observedPathHeader => 'Sledovaná cesta';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Pre toto balíček nie sú dostupné údaje o skokoch.';

  @override
  String get channelPath_unknownRepeater => 'Neznáme opakovače';

  @override
  String get community_title => 'Komunita';

  @override
  String get community_create => 'Vytvoriť komunitu';

  @override
  String get community_createDesc =>
      'Vytvorte novú komunitu a zdieľajte cez QR kód.';

  @override
  String get community_join => 'Pripojiť';

  @override
  String get community_joinTitle => 'Pripojiť sa k spoločenstvu';

  @override
  String community_joinConfirmation(String name) {
    return 'Chceš sa pridať do komunity \"$name\"?';
  }

  @override
  String get community_scanQr => 'Skontrolujte komunitný QR kód';

  @override
  String get community_scanInstructions =>
      'Zamerte kameru na komunitný QR kód.';

  @override
  String get community_showQr => 'Zobraziť QR kód';

  @override
  String get community_publicChannel => 'Komunita verejná';

  @override
  String get community_hashtagChannel => 'Komunitný Hashtag';

  @override
  String get community_name => 'Komunita';

  @override
  String get community_enterName => 'Zadajte názov komunity';

  @override
  String community_created(String name) {
    return 'Komunita \"$name\" vytvorená';
  }

  @override
  String community_joined(String name) {
    return 'Pripojená komunita \"$name\"';
  }

  @override
  String get community_qrTitle => 'Zdieľť komunitu';

  @override
  String community_qrInstructions(String name) {
    return 'Skenejte tento QR kód, aby ste sa pripojili k $name.';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Hashtagové kanály komunity sú prístupné len členom komunity';

  @override
  String get community_invalidQrCode => 'Neplatná QR kód komunity.';

  @override
  String get community_alreadyMember => 'Už ste členom.';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Vy ste už členom \"$name\".';
  }

  @override
  String get community_addPublicChannel => 'Pridať verejný komunikačný kanál';

  @override
  String get community_addPublicChannelHint =>
      'Automaticky prida verejný kanál pre túto komunitu.';

  @override
  String get community_noCommunities =>
      'Zatiaľ ste sa nepripojili k žiadnej komunite';

  @override
  String get community_scanOrCreate =>
      'Skene QR kód alebo vytvor komunitu na začiatok.';

  @override
  String get community_manageCommunities => 'Spravovať komunity';

  @override
  String get community_delete => 'Nechajte komunitu';

  @override
  String community_deleteConfirm(String name) {
    return 'Opustiť \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Tým sa tiež vymaže $count kanál/kanálov a ich správy.';
  }

  @override
  String community_deleted(String name) {
    return 'Opustená komunita \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Zobraziť nový tajný kód';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Znovu vygenerovať tajný kľúč pre \"$name\"? Všetci členovia budú musieť skanovať nový QR kód, aby mohli nadviazať komunikáciu.';
  }

  @override
  String get community_regenerate => 'Znovu vygenerovať';

  @override
  String community_secretRegenerated(String name) {
    return 'Záznam pre \"$name\" bol regenerovaný tajne';
  }

  @override
  String get community_updateSecret => 'Aktualizovať tajné heslo';

  @override
  String community_secretUpdated(String name) {
    return 'Zmena tajnej slova pre \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Skáňte nový QR kód na aktualizáciu tajného hesla pre \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Pridať komunitný hashtag';

  @override
  String get community_addHashtagChannelDesc =>
      'Pridajte hashtagový kanál pre túto komunitu.';

  @override
  String get community_selectCommunity => 'Vyberte komunitu';

  @override
  String get community_regularHashtag => 'Zvyčajný hashtag';

  @override
  String get community_regularHashtagDesc =>
      'Veľký hashtag (ktočokoľvek sa môže pridať)';

  @override
  String get community_communityHashtag => 'Komunitný Hashtag';

  @override
  String get community_communityHashtagDesc => 'Špecifické pre členov komunity';

  @override
  String community_forCommunity(String name) {
    return 'Pre $name';
  }

  @override
  String get listFilter_tooltip => 'Filtrovať a triediť';

  @override
  String get listFilter_sortBy => 'Triediť podľa';

  @override
  String get listFilter_latestMessages => 'Posledné správy';

  @override
  String get listFilter_heardRecently => 'Nedávno počuli.';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filtre';

  @override
  String get listFilter_source => 'Zdroj';

  @override
  String get listFilter_saved => 'Uložené';

  @override
  String get listFilter_discovered => 'Objavené';

  @override
  String get listFilter_all => 'Všetko';

  @override
  String get listFilter_favorites => 'Obľúbené';

  @override
  String get listFilter_addToFavorites => 'Pridaj do obľúbených';

  @override
  String get listFilter_removeFromFavorites => 'Odstrániť z označení';

  @override
  String get listFilter_users => 'Používatelia';

  @override
  String get listFilter_repeaters => 'Opakovadlá';

  @override
  String get listFilter_roomServers => 'Servéry miestnosti';

  @override
  String get listFilter_unreadOnly => 'Nezaregistrované len';

  @override
  String get listFilter_newGroup => 'Nová skupina';

  @override
  String get pathTrace_you => 'Vy';

  @override
  String get pathTrace_failed => 'Sledovanie cesty zlyhalo.';

  @override
  String get pathTrace_notAvailable => 'Path trace nie je k dispozícii.';

  @override
  String get pathTrace_refreshTooltip => 'Obnoviť Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Jedna alebo viac chmeľov chýba lokalita!';

  @override
  String get pathTrace_clearTooltip => 'Zmazať cestu';

  @override
  String get pathTrace_tapDestination =>
      'Klepnite na opakovač, ku ktorému sa chcete dostať.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder vybral trasu. Klepnutím na Sledovať ju otestujete.';

  @override
  String get pathTrace_pickWay =>
      'Klepnite na opakovače alebo ich zadajte v poradí.';

  @override
  String get pathTrace_pickNext =>
      'Klepnite na ďalší opakovač alebo ho zadajte, prípadne klepnite na Sledovať.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder zatiaľ nepozná trasu k $name. Klepnite na opakovače alebo ich zadajte v poradí.';
  }

  @override
  String get pathTrace_to => 'Cieľ';

  @override
  String get pathTrace_out => 'Tam';

  @override
  String get pathTrace_back => 'Späť';

  @override
  String get pathTrace_backIsGuess =>
      'Späť tou istou trasou: spätná trasa zatiaľ nie je známa.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Trasa $n od Pathfindera';
  }

  @override
  String pathTrace_likely(int percent) {
    return 'Pravdepodobnosť $percent %';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Tam trasou $n z $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Späť trasou $n z $count';
  }

  @override
  String get pathTrace_otherWays => 'Iné trasy';

  @override
  String get pathTrace_trace => 'Sledovať';

  @override
  String get pathTrace_chooseMyself => 'Vybrať trasu ručne';

  @override
  String get pathTrace_letPathfinder => 'Nech vyberie Pathfinder';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder zatiaľ nepozná trasu k $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Cieľ: $name';
  }

  @override
  String customPath_full(int n) {
    return 'Cesta môže mať najviac $n opakovačov.';
  }

  @override
  String get repeaterBox_label => 'Pridať podľa kódu alebo názvu';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Počet znakov kódu: $chars.';
  }

  @override
  String get repeaterBox_noSuchName => 'Žiadny opakovač nemá taký názov.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Žiadny kontakt nemá kód $code. + ho aj tak pridá.';
  }

  @override
  String get pathTrace_backSameWay => 'Späť tou istou trasou';

  @override
  String get pathTrace_levelStrong => 'Silný';

  @override
  String get pathTrace_levelGood => 'Dobrý';

  @override
  String get pathTrace_levelFair => 'Priemerný';

  @override
  String get pathTrace_levelWeak => 'Slabý';

  @override
  String get pathTrace_levelVeryWeak => 'Zlý';

  @override
  String get pathTrace_waiting => 'Odoslané. Čaká sa na návrat.';

  @override
  String get pathTrace_notSent => 'Neodoslané';

  @override
  String get pathTrace_showOnMap => 'Zobraziť na mape';

  @override
  String get repeaterPing_pinging => 'Pinguje sa…';

  @override
  String get repeaterPing_again => 'Pingnúť znova';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Sledovanie potrebuje 1- alebo 2-bajtové kódy opakovačov. Táto trasa je zapísaná $width-bajtovými kódmi.';
  }

  @override
  String get pathTrace_notSentRefused => 'Rádio neprijalo sledovanie.';

  @override
  String get pathTrace_notSentOffline => 'Nie ste pripojení k rádiu.';

  @override
  String get pathTrace_tracing => 'Sleduje sa…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Pokus $n z $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Skúša sa znova';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Zatiaľ bez odpovede. Každý opakovač pošle sledovanie len raz, takže stačí jedna rušná chvíľa a stratí sa.';

  @override
  String get pathTrace_reached => 'Dosiahnuté';

  @override
  String get pathTrace_noAnswer => 'Bez odpovede';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · prvý pokus';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · pokus $n';
  }

  @override
  String get pathTrace_cameLate => 'Vrátilo sa, až keď sa pokusy ukončili.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pokusov',
      many: '$n pokusu',
      few: '$n pokusy',
      one: '1 pokus',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Tam a späť.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Najslabšie spojenie: $from – $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Sledovanie sa nevrátilo.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Sledovanie sa nevrátilo ani druhou najlepšou trasou Pathfindera.';

  @override
  String get pathTrace_again => 'Sledovať znova';

  @override
  String get pathTrace_changeWay => 'Zmeniť trasu';

  @override
  String get contacts_pathTrace => 'Sledovanie lúčov';

  @override
  String get contacts_ping => 'Pingovať';

  @override
  String get contacts_showOnMap => 'Zobraziť na mape';

  @override
  String get contacts_repeaterPathTrace => 'Sledovanie cesty k opakovaču';

  @override
  String get contacts_repeaterPing => 'Pingovať opakovač';

  @override
  String get contacts_roomPathTrace => 'Sledovanie cesty k serveru miestnosti';

  @override
  String get contacts_roomPing => 'Ping server miestnosti';

  @override
  String get contacts_chatTraceRoute => 'Sledovať trasu lúča';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Sledovať trasu k $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Schránka je prázdna.';

  @override
  String get contacts_invalidAdvertFormat => 'Neplatné kontaktné údaje';

  @override
  String get contacts_contactImported => 'Kontakt bol importovaný.';

  @override
  String get contacts_contactImportFailed =>
      'Kontakt sa nepodarilo importovať.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name už je vo vašich kontaktoch.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Inzerát Zero Hop';

  @override
  String get contacts_floodAdvert => 'Inzerát povodní';

  @override
  String get contacts_copyAdvertToClipboard => 'Kopírovať reklamu do schránky';

  @override
  String get contacts_addContactFromClipboard => 'Pridať kontakt z schránky';

  @override
  String get contacts_ShareContactZeroHop => 'Zdieľať kontakt cez inzerát';

  @override
  String get contacts_shareByAdvertFailed =>
      'Rádio nemohlo zdieľať tento kontakt. Najprv musí počuť jeho inzerát.';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Poslal kontakt cez inzerát.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Zlyhalo odoslanie kontaktu.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Kopírovanie inzerátu do schránky zlyhalo.';

  @override
  String get contacts_addContact => 'Pridať kontakt';

  @override
  String get notification_activityTitle => 'Aktivita MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'správ',
      few: 'správy',
      one: 'správa',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'správ kanálu',
      few: 'správy kanálu',
      one: 'správa kanálu',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nových uzlov',
      few: 'nové uzly',
      one: 'nový uzol',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Nový $contactType objavený';
  }

  @override
  String get notification_receivedNewMessage => 'Prijatá nová správa';

  @override
  String get settings_gpxExportRepeaters =>
      'Exportovať repeater / server miestnosti do GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exportuje repeater / roomserver s lokalitou do súboru GPX.';

  @override
  String get settings_gpxExportContacts => 'Export sprievodcov do GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exportuje sprievodcov s umiestnením do súboru GPX.';

  @override
  String get settings_gpxExportAll => 'Exportovať všetky kontakty do GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exportuje všetky kontakty s lokalitou do súboru GPX.';

  @override
  String get settings_gpxExportSuccess => 'Úspešne exportovaný súbor GPX.';

  @override
  String get settings_gpxExportNoContacts => 'Žiadne kontakty na export.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Nie je podporované na vašom zariadení/operáciomnom systéme';

  @override
  String get settings_gpxExportError => 'Vyskytol sa chyba počas exportu.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Umiestnenia opakovačov a serverov miestností';

  @override
  String get settings_gpxExportChat => 'Lokácie sprievodcov';

  @override
  String get settings_gpxExportAllContacts => 'Všetky kontaktné lokality';

  @override
  String get settings_gpxExportShareText =>
      'Mapové údaje exportované z MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax export dát GPX mapových údajov';

  @override
  String get snrIndicator_nearByRepeaters => 'Miestne opakovače';

  @override
  String get channelLoad_title => 'Vyťaženie kanála pri tomto rádiu';

  @override
  String get channelLoad_measuring => 'Meria sa, asi 2 minúty...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% obsadenosť · $errors% chýb';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'O tomto zozname';

  @override
  String get nearbyHelp_intro =>
      'Opakovače, ktoré vaše rádio počuje priamo, a ktoré z nich počujú vás. Vaše správy vstupujú do siete cez jeden z nich.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Požiada každý opakovač v dosahu o odpoveď. Tie, ktoré odpovedia, vás práve teraz počujú. Opakovač odpovie najviac 4-krát za 2 minúty.';

  @override
  String get nearbyHelp_listHead => 'Zoznam';

  @override
  String get nearbyHelp_answered =>
      'Odpovedal na posledný Discover: počuje vás.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Odpovedal na skorší Discover, nie na posledný.';

  @override
  String get nearbyHelp_heardOnly =>
      'Len počutý: vaše rádio ho počuje, ale neodpovedal.';

  @override
  String get nearbyHelp_shared =>
      'Počutý podľa krátkeho kódu, ktorý zdieľa viacero kontaktov. Názov kurzívou patrí najbližšiemu z nich. Klepnutím na riadok zobrazíte všetky.';

  @override
  String get nearbyHelp_location => 'Jeho poloha je známa.';

  @override
  String get nearbyHelp_regions =>
      'Regióny, ktoré preposiela, zisťované po Discover, ktorý spustíte.';

  @override
  String get nearbyHelp_up =>
      'Hore: ako dobre vás počul. SNR v dB, vyššie je lepšie.';

  @override
  String get nearbyHelp_down =>
      'Dole: ako dobre ho počujete vy. SNR v dB, vyššie je lepšie.';

  @override
  String get nearbyHelp_tap => 'Klepnutím na opakovač sa doň prihlásite.';

  @override
  String get channelLoad_helpTitle => 'Vyťaženie kanála';

  @override
  String get channelLoad_helpBusy =>
      'Obsadenosť je podiel času, keď toto rádio počuje, že sa kanál používa.';

  @override
  String get channelLoad_helpTick =>
      'Pruh ukazuje posledných 5 minút. Značka naprieč ním ukazuje poslednú hodinu.';

  @override
  String get channelLoad_helpLimit =>
      'Rádiá v sieti mesh sa nestriedajú, takže pakety sa začnú zrážať dávno predtým, ako je kanál plný. Nad 25% sa sieť spomalí. Nad 40% sa veľa správ stratí.';

  @override
  String get channelLoad_helpErrors =>
      'Chyby sú pakety, ktoré toto rádio počulo, ale nedokázalo prečítať, väčšinou kvôli zrážkam alebo slabému signálu.';

  @override
  String get channelLoad_helpHere =>
      'Toto všetko je pohľad z vášho rádia, z miesta, kde je práve teraz. Na polohe záleží: presuňte ho a zoznam aj vyťaženie sa zmenia. Opakovač na kopci počuje viac zo siete a môže byť oveľa vyťaženejší.';

  @override
  String get snrIndicator_lastSeen => 'Naposledy videný';

  @override
  String get contactsSettings_title => 'Nastavenia kontaktov';

  @override
  String get contactsSettings_autoAddTitle => 'Automatické zisťovanie';

  @override
  String get contactsSettings_otherTitle =>
      'Ďalšie nastavenia súvisiace s kontaktami';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Automaticky pridávať užívateľov';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Povoliť spoločníkovi automaticky pridávať objavených užívateľov.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Automaticky pridávať opakovače';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Povoliť spoločníkovi automaticky pridávať objavené repeater.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Automaticky pridávať server miestnosti';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Povoliť spoločníkovi automaticky pridať objavené serverové miestnosti.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Automaticky pridávať senzory';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Povoliť spoločníkovi automaticky pridávať objavené senzory.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Prepísať najstaršie';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Keď je zoznam kontaktov plný, bude nahradený najstarší neoznačený kontakt.';

  @override
  String get discoveredContacts_Title => 'Objavené kontakty';

  @override
  String get discoveredContacts_noMatching => 'Žiadne zhodné kontakty';

  @override
  String get listFilter_searchHint => 'Hľadať...';

  @override
  String get discoveredContacts_searchHint => 'Vyhľadať objavené kontakty';

  @override
  String get discoveredContacts_contactAdded => 'Kontakt bol pridaný';

  @override
  String get discoveredContacts_addContact => 'Pridať kontakt';

  @override
  String get discoveredContacts_deleteContact => 'Zmazať kontakt';

  @override
  String get discoveredContacts_deleteContactAll => 'Zmazať objavené kontakty';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Ste si istí, že chcete zmazať všetky objavené kontakty?';

  @override
  String get chat_sendCooldown => 'Prosím, počkajte chvíľu, než zašlete znova.';

  @override
  String get chat_notConnected =>
      'Nie ste pripojení k rádiu. Správa nebola odoslaná.';

  @override
  String get appSettings_jumpToOldestUnread => 'Presk oceň';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Pri otvorení chatu s neprečítanými správami, prejdite do prvého neprečítaného, namiesto poslednej.';

  @override
  String get appSettings_languageHu => 'Maďarský';

  @override
  String get appSettings_languageJa => 'Japonský';

  @override
  String get appSettings_languageKo => 'Kórejský';

  @override
  String get radioStats_screenTitle => 'Štatistiky rádiových vysielaní';

  @override
  String get radioStats_notConnected =>
      'Pripojte sa k zariadeniu, aby ste mohli sledovať štatistiky rádiového vysielania.';

  @override
  String get radioStats_firmwareTooOld =>
      'Statistické údaje z rádia vyžadujú sprievodný softvér verzie v8 alebo novšej.';

  @override
  String get radioStats_waiting => 'Čakám na údaje…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Úroveň hluku: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Posledný údaj RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Posledná hodnota SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Čas vysielania na TX (celkový): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Čas RX (celkový): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Úroveň šumu (dBm) pre posledné vzorky.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Úroveň hluku: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Získavanie údajov o rádiu…';

  @override
  String get radioStats_settingsTile => 'Štatistiky rádiových vysielaní';

  @override
  String get radioStats_settingsSubtitle =>
      'Úroveň hluku, RSSI, SNR a časové rozloženie';

  @override
  String get translation_title => 'Preklad';

  @override
  String get translation_enableTitle => 'Aktivovať preklad';

  @override
  String get translation_enableSubtitle =>
      'Prekladajte prichádzajúce správy a umožnite ich preklad pred odoslaním.';

  @override
  String get translation_composerTitle => 'Preložte pred odeslaním';

  @override
  String get translation_composerSubtitle =>
      'Riadi výchoce stav ikony pre preklad, ktorú používa program.';

  @override
  String get translation_targetLanguage => 'Cieľový jazyk';

  @override
  String get translation_useAppLanguage => 'Použite jazyk aplikácie';

  @override
  String get translation_downloadedModelLabel => 'Stiahnutý model';

  @override
  String get translation_presetModelLabel =>
      'Prednastavený model od Hugging Face';

  @override
  String get translation_manualUrlLabel =>
      'Odkaz na manuál (v elektronickej forme)';

  @override
  String get translation_downloadModel => 'Stiahnuť model';

  @override
  String get translation_downloading => 'Stiahnutie...';

  @override
  String get translation_working => 'Práca...';

  @override
  String get translation_stop => 'Zastavte';

  @override
  String get translation_mergingChunks =>
      'Sliečenie stiahnutých častí do konečného súboru...';

  @override
  String get translation_downloadedModels => 'Stiahnuté modely';

  @override
  String get translation_deleteModel => 'Odstrániť model';

  @override
  String get translation_modelDownloaded => 'Model pre preklad bol stiahnutý.';

  @override
  String get translation_downloadStopped => 'Stiahnutie bolo prerušené.';

  @override
  String translation_downloadFailed(String error) {
    return 'Neúspešné stiahnutie: $error';
  }

  @override
  String get translation_enterUrlFirst =>
      'Najprv zadajte URL pre konkrétny model.';

  @override
  String get scanner_linuxPairingShowPin => 'Zobraziť PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Skryť PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'PIN pre párovanie cez Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Zadajte PIN pre $deviceName (ak neexistuje, nechajte prázdne).';
  }

  @override
  String get translation_messageTranslation => 'Preklad textu';

  @override
  String get translation_translateBeforeSending => 'Preložte pred odeslaním';

  @override
  String get translation_composerEnabledHint =>
      'Správy budú preložené, než budú odoslané.';

  @override
  String get translation_composerDisabledHint =>
      'Posielajte správy v pôvodnej písanom jazyku.';

  @override
  String translation_translateTo(String language) {
    return 'Preložte do $language';
  }

  @override
  String get translation_translationOptions => 'Možnosti prekladania';

  @override
  String get translation_systemLanguage => 'Jazyk systému';

  @override
  String get routing_title => 'Smerovanie';

  @override
  String routing_route(String route) {
    return 'Uložená cesta: $route';
  }

  @override
  String get routing_noRoute =>
      'zatiaľ žiadna — ďalšia správa pôjde záplavou a nejakú sa naučí';

  @override
  String get routing_noRoutePathfinder => 'zatiaľ žiadna';

  @override
  String get routing_auto => 'Automaticky';

  @override
  String get routing_autoSubtitle =>
      'Použiť cestu uloženú v rádiu. Odporúčané.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder zapnutý: najprv skúša naučené trasy';

  @override
  String get routing_flood => 'Vždy záplavou';

  @override
  String get routing_floodSubtitle => 'Každá správa ide do celej siete';

  @override
  String get routing_custom => 'Vlastná cesta';

  @override
  String get routing_customSubtitle => 'Vyberte opakovače sami';

  @override
  String get routing_forget => 'Resetovať cestu';

  @override
  String get routing_forgetDone =>
      'Cesta resetovaná. Ďalšia správa pôjde záplavou a naučí sa novú.';

  @override
  String get routing_forgetDonePathfinder => 'Cesta resetovaná.';

  @override
  String get routing_pathfinder => 'Čo vie Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Opakovače, ktoré počujú vás aj tento kontakt, a naučené trasy tam a späť';

  @override
  String get path_direct => 'Priamo — bez opakovačov';

  @override
  String get path_directSubtitle => 'Len keď kontakt počuje toto rádio priamo';

  @override
  String get chat_kindFlood => 'záplavou';

  @override
  String get chat_kindDirect => 'priamo';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skokov',
      many: 'skoku',
      few: 'skoky',
      one: 'skok',
    );
    return 'trasou ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'Vo fronte';

  @override
  String get chat_channelNoSign => 'Odoslané · nevidno, kto to dostal';

  @override
  String chat_sentByItsClock(String time) {
    return 'odoslané $time podľa hodín odosielateľa';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'Rádio $name posiela krátke kódy opakovačov (1 bajt). Pathfinder sa nemôže naučiť trasy k tomuto kontaktu, kým jeho rádio nebude používať 2-bajtové kódy.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Odosiela sa · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Opakuje sa · $kind · pokus $attempt z $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Prijaté · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Prijaté na $attempt. pokus · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Prijaté neskoro · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Prijaté · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'pokusoch',
      many: 'pokusu',
      few: 'pokusoch',
      one: 'pokuse',
    );
    return 'Zlyhalo po $attempts $_temp0 · klepnutím odošlete znova';
  }

  @override
  String get chat_statusFailedShort => 'Zlyhalo · klepnutím odošlete znova';

  @override
  String get chat_resending => 'Opätovné odosielanie';

  @override
  String get pathfinderHelp_title => 'Čo robí Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'Vaše rádio si pamätá jednu trasu ku každému kontaktu. Keď správa na tejto trase zlyhá, MeshTrax ju namiesto toho pošle záplavou do celej siete. Pathfinder počúva všetko, čo rádio počuje: ohlásenia opakovačov, rozhovory v kanáloch, správy iných ľudí. Z toho si zostavuje mapu: ktoré opakovače sa navzájom počujú, ktoré počujú vás a ktoré počujú jednotlivé vaše kontakty.';

  @override
  String get pathfinderHelp_how =>
      'Keď odošlete správu, Pathfinder najprv skúsi svoju najlepšiu trasu, potom ďalšiu v poradí a záplavou ju pošle až v krajnom prípade. Jantárová ikona cesty označuje správu odoslanú trasou Pathfindera.';

  @override
  String get pathfinderHelp_learning =>
      'Potrebuje čas. Nová mapa ešte nič nevie, takže spočiatku vaše správy odchádzajú záplavou, kým sa nenaučí trasu. Po niekoľkých hodinách počúvania na jednom mieste začne ponúkať trasy a s každým doručením či zlyhaním sa naučí viac. Prvý deň od neho veľa nečakajte a po každom presune na nové miesto opäť menej.';

  @override
  String get pathfinderHelp_discover =>
      'Keď si Pathfinder nie je istý, ktoré opakovače vás tu počujú, pošle jednu krátku požiadavku Discover (najviac raz za 10 minút a len po neúspešnom odoslaní). Ak má rádio GPS, zapamätá si v tomto telefóne, ktoré opakovače vás počuli v každej oblasti s rozmerom asi 500 m, nikdy nie vašu presnú polohu.';

  @override
  String get pathfinderHelp_off =>
      'Keď Pathfinder vypnete, rádio bude smerovať správy presne tak ako predtým.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Už nezobrazovať';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Učí sa trasy zo všetkého, čo rádio počuje, a pri odosielaní DM najprv skúša tie najlepšie. Jantárová ikona cesty označuje správu odoslanú trasou Pathfindera.';

  @override
  String get map_routeAndTrace => 'Trasa a sledovanie';

  @override
  String get map_pathfinderTrace => 'Sledovanie tam a späť';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Tam najlepšou trasou Pathfindera, späť jeho najlepšou spätnou trasou';

  @override
  String get map_routeBackMirrored =>
      'Spätná trasa zatiaľ nie je známa — návrat tou istou cestou';

  @override
  String get map_traceHelpTitle => 'Tlačidlá sledovania cesty';

  @override
  String get map_traceHelpCustom => 'Napíšte alebo vyberte opakovače sami.';

  @override
  String get map_traceHelpRun =>
      'Pošle sledovanie cez opakovače, na ktoré ste klepli, jedným smerom.';

  @override
  String get map_traceHelpThereAndBack => 'Tam a späť';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Pošle sledovanie tam a potom späť cez tie isté opakovače v opačnom poradí.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder vyberie najlepšiu trasu cez posledné dva opakovače, na ktoré ste klepli, a najlepšiu trasu späť k vám. Výsledok naučí Pathfinder, ktoré spojenia naozaj fungujú. Treba klepnúť na dva opakovače.';

  @override
  String get map_traceHelpRemoveLast => 'Odoberie posledný opakovač z cesty.';

  @override
  String get map_traceHelpCancel =>
      'Zastaví vytváranie sledovania. Zobrazí sa, kým neklepnete na žiadny opakovač.';

  @override
  String get chat_resendingByRoute => 'Opätovné odosielanie nastavenou trasou';

  @override
  String get room_mute => 'Stlmiť miestnosť';

  @override
  String get room_unmute => 'Zrušiť stlmenie miestnosti';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'člen';

  @override
  String get room_roleReadOnly => 'len na čítanie';

  @override
  String room_clockOff(int minutes) {
    return 'Hodiny miestnosti sa líšia asi o $minutes min — časy správ môžu byť nesprávne';
  }

  @override
  String get room_fixClock => 'Opraviť hodiny';

  @override
  String get room_clockSyncSent => 'Synchronizácia hodín odoslaná miestnosti';

  @override
  String get room_readOnlyNotice =>
      'Len na čítanie: miestnosť neprijala vaše heslo, vaše správy sa k ostatným členom nedostanú.';

  @override
  String get room_postAnnouncement => 'Uverejniť oznam';

  @override
  String get room_postAnnouncementSubtitle =>
      'Poslať správu v mene miestnosti všetkým členom';

  @override
  String get room_announcementSent => 'Oznam uverejnený';

  @override
  String get room_announcementFailed => 'Uverejnenie oznamu zlyhalo';

  @override
  String get room_users => 'Používatelia miestnosti';

  @override
  String get room_usersSubtitle => 'Zobraziť adminov a nastaviť role';

  @override
  String get room_usersAdminsNote =>
      'Miestnosť uvádza len svojich adminov. Členovia s heslom miestnosti sa nezobrazujú.';

  @override
  String get room_usersLoadFailed => 'Zoznam adminov sa nepodarilo načítať';

  @override
  String get room_setUserRole => 'Nastaviť rolu';

  @override
  String get room_removeAccess => 'Odobrať prístup';

  @override
  String get room_removeOnlyUnknown =>
      'Tento používateľ nie je vo vašich kontaktoch — možno ho len odstrániť, nie zmeniť.';

  @override
  String get room_roleUpdated => 'Rola aktualizovaná';

  @override
  String get room_roleUpdateFailed => 'Zmena roly zlyhala';

  @override
  String get room_postsStored => 'Uložené príspevky';

  @override
  String get room_postsDelivered => 'Doručené príspevky';

  @override
  String get room_reloadPosts => 'Znovu načítať nedávne príspevky';

  @override
  String get room_reloadPostsExplain =>
      'Požiada miestnosť o opätovné odoslanie nedávnych príspevkov (uchováva až 32). Budete požiadaní o heslo miestnosti. Existujúce správy zostanú.';

  @override
  String get room_reloadFailed => 'Miestnosť sa nepodarilo resetovať na rádiu';

  @override
  String get companionCli_title => 'Príkazový riadok';

  @override
  String get companionCli_settingsSubtitle =>
      'Zadávajte textové príkazy pre toto rádio';

  @override
  String get companionCli_rebooting => 'Reštartuje sa rádio…';

  @override
  String get companionCli_cancelled => 'Zrušené';

  @override
  String get companionCli_poweringOff => 'Vypína sa rádio…';

  @override
  String get companionCli_noReply => 'Rádio neodpovedá. Skúste to znova.';

  @override
  String get companionCli_powerOffTitle => 'Vypnúť rádio?';

  @override
  String get companionCli_powerOffBody =>
      'Zostane vypnuté, kým nestlačíte jeho tlačidlo alebo ho nepripojíte k napájaniu.';

  @override
  String get companionCli_powerOff => 'Vypnúť';

  @override
  String get companionCli_quickBoard => 'Doska';

  @override
  String get companionCli_quickWifiStatus => 'Stav WiFi';

  @override
  String get companionCli_quickWifiAddress => 'Adresa WiFi';

  @override
  String get companionCli_helpBoard => 'Zobrazí výrobcu a model dosky.';

  @override
  String get companionCli_helpReboot => 'Reštartuje rádio.';

  @override
  String get companionCli_helpPowerOff => 'Vypne rádio.';

  @override
  String get companionCli_helpSetPin =>
      'Nastaví PIN na párovanie Bluetooth. Platí po reštarte.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Nastaví počet hodín pripočítaných k UTC pre hodiny na vlastnom displeji rádia (-12 až +14).';

  @override
  String get companionCli_helpSetTx =>
      'Nastaví vysielací výkon v dBm. Platí okamžite.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Nastaví prah rušenia v dB. 0 vypne detekciu rušenia.';

  @override
  String get companionCli_helpSetCad =>
      'Pred vysielaním počúva iné rádiá (detekcia aktivity kanála).';

  @override
  String get companionCli_helpSetRxGain =>
      'Zosilnený príjem na rádiách SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bajty na opakovač v trase: 0 = 1 bajt, 1 = 2 bajty, 2 = 3 bajty.';

  @override
  String get companionCli_helpWifiStatus =>
      'Zobrazí, či je rádio v sieti WiFi.';

  @override
  String get companionCli_helpWifiIp => 'Zobrazí adresu rádia v sieti WiFi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Nastaví názov siete WiFi. Platí po reštarte.';

  @override
  String get companionCli_helpWifiPwd =>
      'Nastaví heslo WiFi. Platí po reštarte.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Zapne (1) alebo vypne (0) WiFi. Platí po reštarte.';

  @override
  String get companionCli_helpWifiClear =>
      'Zabudne sieť WiFi. Platí po reštarte.';

  @override
  String get companionCli_remoteNoReply =>
      'Žiadna odpoveď. Druhé rádio potrebuje firmvér 1.18 alebo novší a musí vám povoliť používať svoj príkazový riadok.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Odoslané. Rádio na reštart ani vypnutie neodpovedá.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name: pokus o použitie príkazového riadka vášho rádia: \"$command\". Nebolo to povolené.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Pokus o použitie príkazového riadka vášho rádia: \"$command\". Nebolo to povolené.';
  }

  @override
  String get contact_remoteCli => 'Povoliť vzdialený príkazový riadok';

  @override
  String get contact_remoteCliSubtitle =>
      'Umožní tomuto kontaktu spúšťať príkazy na vašom rádiu';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Dovoliť $name ovládať vaše rádio?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return 'Kontakt $name bude môcť meniť nastavenia vášho rádia, čítať vaše heslo WiFi, premenovať rádio a reštartovať ho alebo vypnúť. Povoľte to len niekomu, komu úplne dôverujete.';
  }

  @override
  String get contact_remoteCliAllow => 'Povoliť';

  @override
  String get connection_secondApp =>
      'K tomuto rádiu je pripojená iná aplikácia. Správy a nastavenia sa môžu pomiešať. Zatvorte druhú aplikáciu.';

  @override
  String get wifi_title => 'WiFi';

  @override
  String get wifi_settingsSubtitle => 'Sieť, heslo a pripojenie';

  @override
  String get wifi_use => 'Používať WiFi';

  @override
  String get wifi_networkName => 'Názov siete';

  @override
  String get wifi_password => 'Heslo';

  @override
  String get wifi_passwordUnchanged => 'Nezmenené';

  @override
  String get wifi_showPassword => 'Zobraziť heslo';

  @override
  String get wifi_nameMissing => 'Zadajte názov siete';

  @override
  String get wifi_nameTooLong =>
      'Názov siete je príliš dlhý (najviac 32 bajtov)';

  @override
  String get wifi_passwordTooLong => 'Heslo je príliš dlhé (najviac 63 bajtov)';

  @override
  String get wifi_savedRestart =>
      'Uložené. Zmeny WiFi sa prejavia po reštarte rádia.';

  @override
  String get wifi_forget => 'Zabudnúť sieť';

  @override
  String get wifi_forgetConfirm =>
      'Zabudnúť túto sieť WiFi? Rádio po reštarte prestane používať WiFi.';

  @override
  String wifi_notAccepted(String reply) {
    return 'Rádio to neprijalo: $reply';
  }

  @override
  String get wifi_noReply => 'Rádio neodpovedá. Skúste to znova.';

  @override
  String get wifi_restartTitle => 'Reštartovať rádio?';

  @override
  String get wifi_later => 'Neskôr';

  @override
  String get wifi_loadFailed =>
      'Nepodarilo sa načítať nastavenia WiFi z rádia.';

  @override
  String wifi_connectedTo(String address) {
    return 'Pripojené · $address';
  }

  @override
  String get wifi_notConnected => 'Nepripojené k WiFi';

  @override
  String wifi_portNote(int port) {
    return 'Aplikácie v tej istej sieti sa môžu pripojiť na porte $port';
  }

  @override
  String get wifi_connectOverWifi => 'Pripojiť cez WiFi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax sa odpojí od tohto rádia a otvorí obrazovku TCP s vyplnenou adresou $address a portom $port. Tam klepnite na \"Pripojiť\".';
  }

  @override
  String get wifi_noteRestart => 'Zmeny sa prejavia po reštarte rádia.';

  @override
  String get wifi_noteSecurity =>
      'Ktokoľvek vo vašej sieti WiFi sa môže pripojiť k rádiu na porte 5000. Nie je na to žiadne heslo.';

  @override
  String get wifi_noteBattery =>
      'WiFi nenechá rádio spať, takže sa batéria vybíja rýchlejšie.';

  @override
  String get wifi_noteWrongPassword =>
      'Ak je heslo nesprávne, rádio to skúša znova každých pár sekúnd. Bluetooth funguje ďalej.';

  @override
  String get room_selfDemoteWarning =>
      'Meníte svoj vlastný prístup. Ak sa vzdáte roly admina, vrátiť vám ju môže len konzola miestnosti.';

  @override
  String get scanner_offlineMaps => 'Offline mapy';

  @override
  String get appSettings_offlineMaps => 'Offline mapy';

  @override
  String get appSettings_offlineMapsNone => 'Nič nestiahnuté';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regiónov',
      many: '$count regiónu',
      few: '$count regióny',
      one: '$count región',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oblastí námorných máp',
      many: '$count oblasti námorných máp',
      few: '$count oblasti námorných máp',
      one: '$count oblasť námorných máp',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dostupných aktualizácií',
      many: '$count dostupnej aktualizácie',
      few: '$count dostupné aktualizácie',
      one: '$count dostupná aktualizácia',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Sťahovať len cez Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Sťahovanie čaká na Wi‑Fi';

  @override
  String get offlineMaps_title => 'Offline mapy';

  @override
  String get offlineMaps_tabMaps => 'Mapy';

  @override
  String get offlineMaps_tabCharts => 'Námorné mapy';

  @override
  String get offlineMaps_chartsNotice => 'Nie na navigáciu · Prečo?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Navrhované · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Oblasti máp podľa pobrežia';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oblastí',
      many: '$count oblasti',
      few: '$count oblasti',
      one: '$count oblasť',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Stiahnuté: $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Vybrané: $count';
  }

  @override
  String get offlineMaps_selectAll => 'Vybrať všetko';

  @override
  String get offlineMaps_clearSelection => 'Vymazať';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Aj v: $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Zatiaľ nedostupné';

  @override
  String get offlineMaps_chartsHint =>
      'Námorné mapy NOAA sa vyberajú podľa pobrežia na karte \"Námorné mapy\".';

  @override
  String offlineMaps_chartsName(String area) {
    return 'Námorné mapy NOAA – $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count oblastí',
      many: '$count oblasti',
      few: '$count oblasti',
      one: '$count oblasť',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Stiahnuté';

  @override
  String get offlineMaps_refresh => 'Hľadať nové mapy';

  @override
  String get offlineMaps_loading => 'Načítavajú sa dostupné mapy…';

  @override
  String get offlineMaps_serverError => 'Server máp je nedostupný';

  @override
  String get offlineMaps_unavailable => 'Zatiaľ nie sú dostupné žiadne mapy';

  @override
  String get offlineMaps_unavailableHint => 'Skúste to znova neskôr.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Zatiaľ nie sú dostupné žiadne námorné mapy NOAA';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Zobrazuje sa zoznam z $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Aktualizujte MeshTrax, aby ste získali najnovšie mapy.';

  @override
  String get offlineMaps_world => 'Svet';

  @override
  String get offlineMaps_suggested => 'Navrhované';

  @override
  String get offlineMaps_regions => 'Regióny';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regióny: $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return 'Vnútri: $count';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size offline máp v tomto zariadení';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size offline máp na SD karte';
  }

  @override
  String get offlineMaps_storeOn => 'Úložisko máp';

  @override
  String get offlineMaps_storeOnCard => 'SD karta';

  @override
  String get offlineMaps_storeOnPhone => 'Tento telefón';

  @override
  String offlineMaps_spaceFree(String size) {
    return 'Voľné: $size';
  }

  @override
  String get offlineMaps_cardNotIn => 'Nie je v telefóne';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Mapy sa presúvajú na SD kartu: $done z $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Mapy sa presúvajú do tohto telefónu: $done z $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Mapy sú skopírované. Zatvorte MeshTrax a znova ho otvorte, aby sa presun dokončil.';

  @override
  String get offlineMaps_moveWaiting =>
      'Mapy sú skopírované. Ak chcete presun dokončiť, nechajte sťahovanie máp dobehnúť alebo ho zrušte, potom zatvorte MeshTrax a znova ho otvorte.';

  @override
  String get offlineMaps_moveReopen =>
      'Zatvorte MeshTrax a znova ho otvorte, aby sa mapy ukladali do tohto telefónu.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Na presun máp nie je dosť miesta: treba $needed, voľné $free.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Na stiahnutie nie je dosť miesta: treba $needed, voľné $free.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Presun máp sa zastavil: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'SD karta s vašimi mapami nie je v telefóne. Vložte ju späť a znova otvorte MeshTrax, alebo ukladajte mapy do tohto telefónu.';

  @override
  String get offlineMaps_cardTakenOut =>
      'SD karta s vašimi mapami bola vybratá. Vložte ju späť, potom zatvorte MeshTrax a znova ho otvorte.';

  @override
  String get offlineMaps_cardBack =>
      'SD karta je späť. Zatvorte MeshTrax a znova ho otvorte, aby ste mohli používať jej mapy.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Sťahovanie čaká: SD karta s vašimi mapami je vybratá.';

  @override
  String offlineMaps_updates(int count) {
    return 'Aktualizácie ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Aktualizovať všetko ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Sťahuje sa';

  @override
  String get offlineMaps_update => 'Aktualizovať';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Stiahnuté $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Dostupná aktualizácia';

  @override
  String get offlineMaps_otherFiles => 'Iné súbory máp';

  @override
  String get offlineMaps_emptyTitle => 'Zatiaľ žiadne offline mapy';

  @override
  String get offlineMaps_emptyBody =>
      'Stiahnite si región a používajte mapu bez pripojenia.';

  @override
  String get offlineMaps_findMaps => 'Nájsť mapy';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Odstrániť $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Uvoľní sa $size. Neskôr ho môžete stiahnuť znova.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Uvoľní sa $size. Nie je v katalógu máp, preto ho nemožno znova stiahnuť.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name odstránené';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done z $total';
  }

  @override
  String get offlineMaps_kindMap => 'Mapa';

  @override
  String get offlineMaps_kindMapDetail =>
      'Ulice, chodníky a miesta z OpenStreetMap';

  @override
  String get offlineMaps_kindContours => 'Vrstevnice';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Výškové čiary, používajú sa aj pre priamu viditeľnosť';

  @override
  String get offlineMaps_kindUsgs => 'Topografická mapa USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Chodníky, potoky, rezervácie';

  @override
  String get offlineMaps_kindTerrain => 'Tieňovanie terénu';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Kopce a hory, vytieňované pod mapou';

  @override
  String get offlineMaps_kindCharts => 'Námorné mapy NOAA';

  @override
  String get offlineMaps_usOnly => 'Len Spojené štáty';

  @override
  String offlineMaps_download(String size) {
    return 'Stiahnuť $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Stiahnuť';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Veľké sťahovanie ($size). Použite Wi‑Fi a nechajte zariadenie nabíjať.';
  }

  @override
  String get offlineMaps_waiting => 'Čaká sa…';

  @override
  String get offlineMaps_checking => 'Kontroluje sa stiahnutý súbor…';

  @override
  String get offlineMaps_retrying => 'Skúša sa znova…';

  @override
  String offlineMaps_failed(String error) {
    return 'Sťahovanie zlyhalo: $error';
  }

  @override
  String get offlineMaps_pause => 'Pozastaviť';

  @override
  String get offlineMaps_resume => 'Pokračovať';

  @override
  String get offlineMaps_deleteRegion => 'Odstrániť región';

  @override
  String get offlineMaps_notInCatalogue => 'Pre tento región nedostupné';

  @override
  String get offlineMaps_notificationRunning => 'Sťahuje sa';

  @override
  String get offlineMaps_notificationPaused => 'Sťahovanie pozastavené';

  @override
  String get offlineMaps_notificationFailed => 'Sťahovanie zlyhalo';

  @override
  String get map_notForNavigation => 'Nie na navigáciu';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax kreslí tieto mapy z údajov NOAA, aby vám pomohol vidieť vodu okolo vašich rádií a plánovať. Nie sú to oficiálne mapy. Neriaďte sa nimi pri plavbe.';

  @override
  String get map_chartsNoticeWhy => 'Prečo:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Zastarávajú. NOAA svoje mapy neustále opravuje; stiahnutá mapa zostáva taká, aká je, kým ju neaktualizujete v \"Offline mapy\".';

  @override
  String get map_chartsNoticeLeftOut =>
      'Niečo vynechávajú. Mnohé symboly, sektory svetiel a poznámky sa nekreslia a niektoré popisy sa zobrazia až po priblížení.';

  @override
  String get map_chartsNoticePositions =>
      'Polohy môžu byť nesprávne alebo staré. GPS sa môže mýliť o 10 m (30 ft) aj viac a uzol je len tam, odkiaľ sa naposledy ozval.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax nie je certifikovaný navigačný ploter.';

  @override
  String get map_chartsNoticeUse =>
      'Na navigáciu používajte oficiálne, aktuálne mapy NOAA (papierové alebo NOAA ENC v certifikovanom plotri) s najnovšími Oznámeniami pre námorníkov.';

  @override
  String get map_downloadForDetail => 'Stiahnite región pre podrobnosti';

  @override
  String get map_noCharts => 'Tu nie sú žiadne námorné mapy';

  @override
  String get map_myLocation => 'Moja poloha';

  @override
  String get map_zoomIn => 'Priblížiť';

  @override
  String get map_zoomOut => 'Oddialiť';

  @override
  String get gps_on => 'GPS zapnuté';

  @override
  String get gps_off => 'GPS vypnuté';

  @override
  String get gps_noPosition =>
      'Zatiaľ žiadna poloha. Vonku môže prvá trvať niekoľko minút.';

  @override
  String get gps_position => 'Poloha';

  @override
  String get gps_altitude => 'Nadmorská výška';

  @override
  String get gps_turnOnTitle => 'Zapnúť GPS?';

  @override
  String get gps_turnOnBody =>
      'GPS rádia je vypnuté. Určenie polohy môže trvať niekoľko minút.';

  @override
  String get gps_turnOn => 'Zapnúť';

  @override
  String get gps_notNow => 'Teraz nie';

  @override
  String get map_zoomInForCharts => 'Priblížte, aby ste videli námorné mapy';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Stiahnuť $region · $size';
  }

  @override
  String get mapLayers_title => 'Vrstvy mapy';

  @override
  String get mapLayers_mapType => 'Typ mapy';

  @override
  String get mapLayers_standard => 'Štandardná';

  @override
  String get mapLayers_usgs => 'Topografická USGS';

  @override
  String get mapLayers_charts => 'Námorné mapy';

  @override
  String get mapLayers_notDownloaded => 'Nestiahnuté';

  @override
  String get mapLayers_details => 'Podrobnosti mapy';

  @override
  String get mapLayers_contours => 'Vrstevnice';

  @override
  String get mapLayers_hillShading => 'Tieňovanie terénu';

  @override
  String get mapLayers_places => 'Miesta';

  @override
  String get mapLayers_parks => 'Parky';

  @override
  String get mapLayers_dark => 'Tmavá mapa';

  @override
  String get mapLayers_downloadedAreas => 'Stiahnuté oblasti';

  @override
  String get mapLayers_nodes => 'Uzly';

  @override
  String get mapLayers_pins => 'Špendlíky';

  @override
  String get mapLayers_guessed => 'Odhadnuté';

  @override
  String get mapLayers_moreFilters => 'Ďalšie filtre';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Naposledy videné, predpona kľúča, prekrytia';

  @override
  String get map_legend => 'Legenda';

  @override
  String get scanner_map => 'Mapa';

  @override
  String get structured_openMap => 'Otvoriť mapu';

  @override
  String get structured_addToCalendar => 'Pridať do kalendára';

  @override
  String get structured_details => 'Podrobnosti';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Udalosť';

  @override
  String get structured_notice => 'Oznam';

  @override
  String get structured_repeaterStatus => 'Stav opakovačov';

  @override
  String get repeaterStatus_stateCritical => 'kritický';

  @override
  String get repeaterStatus_stateVeryLow => 'veľmi nízky';

  @override
  String get repeaterStatus_stateLow => 'nízky';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'čaká na svoj inzerát';

  @override
  String get repeaterStatus_unreachable => 'nedostupný';

  @override
  String get repeaterStatus_noReading => 'bez merania';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'opakovanie zap.';

  @override
  String get repeaterStatus_repeatOff => 'opakovanie vyp.';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count min';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count h';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count d';
  }

  @override
  String repeaterStatus_ago(String time) {
    return 'pred $time';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'ďalšie zisťovanie o $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmeškaných zisťovaní',
      many: '$count zmeškaného zisťovania',
      few: '$count zmeškané zisťovania',
      one: '$count zmeškané zisťovanie',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'bol $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'posledná úroveň $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'pre $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'meranie $value ignorované';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Strana $page z $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Len simulácia';

  @override
  String get structured_allDay => 'Celý deň';

  @override
  String get structured_calendarFailed => 'Kalendár sa nepodarilo otvoriť';

  @override
  String get structured_today => 'Dnes';

  @override
  String get structured_tomorrow => 'Zajtra';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'O $count dní',
      many: 'O $count dňa',
      few: 'O $count dni',
      one: 'O $count deň',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Minulé';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Deň $day z $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dní',
      many: '$count dňa',
      few: '$count dni',
      one: '$count deň',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Dátum konca';

  @override
  String get dialog_eventSameDay => 'V ten istý deň';

  @override
  String get structured_map => 'Mapa';

  @override
  String get structured_navigate => 'Navigovať';

  @override
  String get route_otherApp => 'Otvoriť v inej aplikácii';

  @override
  String get navigate_otherApp => 'Iná aplikácia';

  @override
  String get navigate_showDownload => 'Zobraziť sťahovanie';

  @override
  String get navigate_pickStart => 'Vybrať štart';

  @override
  String navigate_routingMissing(String region) {
    return 'Offline trasy pre $region nie sú v tomto telefóne.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Sťahovanie má $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Pre túto oblasť zatiaľ nie sú offline trasy.';

  @override
  String get navigate_noPosition =>
      'Žiadna poloha GPS. Vyberte štart na mape alebo použite inú aplikáciu.';

  @override
  String get structured_channel => 'Kanál';

  @override
  String get structured_contact => 'Kontakt';

  @override
  String get structured_room => 'Miestnosť';

  @override
  String get structured_repeater => 'Opakovač';

  @override
  String get structured_sensor => 'Senzor';

  @override
  String get structured_joinChannel => 'Pripojiť sa ku kanálu';

  @override
  String get structured_addContact => 'Pridať kontakt';

  @override
  String get structured_addRoom => 'Pridať miestnosť';

  @override
  String get structured_addRepeater => 'Pridať opakovač';

  @override
  String get structured_addSensor => 'Pridať senzor';

  @override
  String get structured_open => 'Otvoriť čet';

  @override
  String get structured_added => 'Pridané';

  @override
  String get tray_add => 'Pridať';

  @override
  String get tray_myLocation => 'Moja poloha';

  @override
  String get tray_pointOnMap => 'Bod na mape';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Udalosť';

  @override
  String get tray_notice => 'Oznam';

  @override
  String get tray_noRadioPosition =>
      'Vaše rádio zatiaľ nemá polohu. Vyberte ju na mape.';

  @override
  String get location_sendPositionOnly => 'Len poloha';

  @override
  String get location_sendWithMotion =>
      'Poloha, smer, rýchlosť a nadmorská výška';

  @override
  String get location_time => 'Čas';

  @override
  String get location_timeNow => 'Teraz';

  @override
  String get location_motionNotKnown => 'Smer a rýchlosť zatiaľ nie sú známe';

  @override
  String get add_title => 'Nový kanál alebo kontakt';

  @override
  String get add_or => 'Alebo';

  @override
  String get add_hashtagRow => 'Pripojiť sa ku kanálu s hashtagom';

  @override
  String get add_hashtagRowHelp => 'Napíšte jeho názov za #';

  @override
  String get add_keyRow => 'Zadať názov a kľúč';

  @override
  String get add_keyRowHelp => 'Tajný kľúč kanála alebo verejný kľúč kontaktu';

  @override
  String get add_name => 'Názov';

  @override
  String get add_key => 'Kľúč';

  @override
  String get add_keyInvalid => 'Kľúč kanála má 32 znakov, kľúč kontaktu 64.';

  @override
  String get add_typePerson => 'Osoba';

  @override
  String get add_box => 'Vložiť alebo napísať';

  @override
  String get add_boxHint =>
      'Odkaz meshcore://, <key:type:name>, #hashtag alebo kľúč';

  @override
  String get add_paste => 'Vložiť';

  @override
  String get add_clipboardEmpty => 'Nie je čo vložiť.';

  @override
  String get add_unreadableTitle => 'Zatiaľ nie je čo pridať';

  @override
  String get add_unreadable =>
      'Pre kontakt: odkaz meshcore://, <key:type:name>, karta kontaktu alebo 64-znakový kľúč. Pre kanál: odkaz meshcore://, #hashtag alebo 32-znakový tajný kľúč s názvom kanála.';

  @override
  String get add_contactName => 'Meno (voliteľné)';

  @override
  String get add_scanInstructions => 'Naskenujte QR kód kontaktu alebo kanála';

  @override
  String get add_scanUnreadable => 'Tento QR kód nie je kontakt ani kanál.';

  @override
  String get copy_link => 'Kopírovať odkaz';

  @override
  String get copy_asText => 'Kopírovať ako text';

  @override
  String get share_asText => 'Ako text';

  @override
  String get dialog_insert => 'Vložiť';

  @override
  String get dialog_eventTitle => 'Názov';

  @override
  String get dialog_eventDate => 'Dátum';

  @override
  String get dialog_eventStart => 'Začiatok';

  @override
  String get dialog_eventEnd => 'Koniec';

  @override
  String get dialog_eventNoEnd => 'Bez času konca';

  @override
  String get dialog_eventPlace => 'Miesto (voliteľné)';

  @override
  String get dialog_pickOnMap => 'Vybrať na mape';

  @override
  String get dialog_sosTitle => 'Poslať SOS';

  @override
  String get dialog_sosText => 'Čo sa stalo?';

  @override
  String get sos_alsoPublic => 'Poslať aj do Public';

  @override
  String get sos_alsoPublicHint =>
      'Ktokoľvek v dosahu ho môže prečítať, aj vašu polohu. Pošle sa raz.';

  @override
  String get sos_askingRadio => 'Zisťuje sa poloha z rádia…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Poloha rádia z $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Žiadna nová poloha. Posledná známa $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown => 'Posledná známa poloha, čas neznámy.';

  @override
  String get sos_positionTyped =>
      'Vaša vlastná poloha: každé opakovanie ju posiela.';

  @override
  String get sos_repeats =>
      'Opakuje sa každé 2 min s vašou polohou, kým ho nezrušíte; po „Rozumiem“ každých 5 min.';

  @override
  String get sos_publicOnce => 'V Public ide raz.';

  @override
  String get sos_traxOnly => 'Režim TRAX: počujú ho iba rádiá TRAX.';

  @override
  String sos_replacesOther(String chat) {
    return 'Týmto sa zruší vaše SOS v $chat.';
  }

  @override
  String get sos_active => 'Vaše SOS je aktívne';

  @override
  String sos_lastSent(String time) {
    return 'Naposledy odoslané $time';
  }

  @override
  String get sos_waitingForRadio => 'Čaká sa na rádio, aby ho odoslalo';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Rozumiem ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Zatiaľ žiadne „Rozumiem“';

  @override
  String get sos_cancel => 'Zrušiť SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Všetci v $chat dostanú „SOS cancelled“.';
  }

  @override
  String get sos_keep => 'Ponechať SOS';

  @override
  String get sos_cancelPending => 'SOS zrušené. Odošle sa po pripojení rádia.';

  @override
  String sos_stopped(String time) {
    return 'SOS sa zastavilo, keď sa MeshTrax zatvoril. Naposledy odoslané $time.';
  }

  @override
  String get sos_sendAgain => 'Poslať znova';

  @override
  String get sos_gotIt => 'Rozumiem';

  @override
  String sos_updated(String time) {
    return 'Aktualizované $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Zrušené $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Odoslané $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Vaše SOS je aktívne · naposledy odoslané $time';
  }

  @override
  String get sos_activeWaiting => 'Vaše SOS je aktívne · čaká sa na rádio';

  @override
  String get sos_stoppedSendAgain => 'Vaše SOS sa zastavilo · Poslať znova';

  @override
  String get sos_cancelledWaiting => 'SOS zrušené · čaká sa na rádio';

  @override
  String get sos_dndStepsSamsung =>
      'Nastavenia sa otvoria na stránke „Nerušiť“. Klepnite na „Upozornenia aplikácií“, potom na „Pridať aplikácie“, vyberte MeshTrax a zapnite len „Upozornenia SOS“.';

  @override
  String get sos_dndStepsOther =>
      'Nastavenia sa otvoria na stránke „Upozornenia SOS“: zapnite „Prepísať režim Nerušiť“. Ak tam váš telefón taký prepínač nemá, otvorte „Nerušiť“, nájdite aplikácie, ktoré môžu vyrušovať, pridajte MeshTrax a zapnite „Upozornenia SOS“.';

  @override
  String get notification_sosChannel => 'Upozornenia SOS';

  @override
  String get notification_sosChannelDescription =>
      'SOS poslané vám alebo do chatu, v ktorom ste';

  @override
  String notification_sosFrom(String name) {
    return 'SOS od $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return '$name zrušil(a) SOS';
  }

  @override
  String get notification_mySosChannel => 'Vaše SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Vaše vlastné SOS, kým je aktívne';

  @override
  String get appSettings_sosAlerts => 'Upozornenia SOS';

  @override
  String get appSettings_sosAlways =>
      'SOS vždy upozorní, aj v stlmenom chate alebo pri vypnutých upozorneniach na správy.';

  @override
  String get appSettings_sosThroughDnd => 'Zaznie aj v režime Nerušiť.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Režim Nerušiť ho stlmí. Ťuknutím ho necháte prejsť.';

  @override
  String get appSettings_sosBlocked =>
      'Telefón má upozornenia SOS vypnuté. Ťuknutím ich zapnete.';

  @override
  String get appSettings_sosApple =>
      'Režimy sústredenia a tichý režim ho na tomto zariadení stále môžu stlmiť.';

  @override
  String get appSettings_sosOff =>
      'Upozornenia sú vypnuté, takže aj upozornenia SOS.';

  @override
  String get dialog_noticeTitle => 'Oznam';

  @override
  String get dialog_noticeText => 'Čo by mali všetci vedieť?';

  @override
  String get dialog_labelTitle => 'Bod na mape';

  @override
  String get dialog_note => 'Poznámka (voliteľné)';

  @override
  String get paste_convertLocation =>
      'Vyzerá to ako odkaz na mapu. Previesť na polohu?';

  @override
  String get paste_convertEvent =>
      'Vyzerá to ako zdieľaná udalosť z kalendára. Previesť na udalosť?';

  @override
  String get paste_convert => 'Previesť';

  @override
  String get paste_resolveFailed => 'Odkaz sa nepodarilo rozbaliť';

  @override
  String get paste_shortLinkNoPosition =>
      'Tento krátky odkaz neobsahuje polohu. Otvorte ho v aplikácii s mapami a skopírujte súradnice.';

  @override
  String get pinned_dismiss => 'Zavrieť';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Pripojiť sa ku kanálu $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Pridať $name do kontaktov?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Už ste v $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Pripojené k $name';
  }

  @override
  String get map_pickPositionHint => 'Klepnutím na mapu vyberte polohu';

  @override
  String get map_legendMesh => 'Sieť mesh';

  @override
  String get chartLegend_title => 'Symboly námorných máp';

  @override
  String get chartLegend_sectionBuoys => 'Bóje a pevné znaky';

  @override
  String get chartLegend_sectionLights => 'Svetlá';

  @override
  String get chartLegend_sectionHazards => 'Nebezpečenstvá';

  @override
  String get chartLegend_sectionTides => 'Slapy a prúdy';

  @override
  String get chartLegend_sectionDepths => 'Hĺbky a dno';

  @override
  String get chartLegend_sectionAreas => 'Oblasti, dráhy a čiary';

  @override
  String get chartLegend_sectionLandmarks => 'Orientačné body';

  @override
  String get chartLegend_sectionAbbreviations => 'Skratky';

  @override
  String get chartLegend_chartNo1 => 'Všetky symboly: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Zelená valcová bója';

  @override
  String get chartLegend_portBuoyHint =>
      'Pri vplávaní z mora ju nechajte vľavo';

  @override
  String get chartLegend_starboardBuoy => 'Červená kužeľová bója';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Pri vplávaní ju nechajte vpravo: pri návrate z mora je červená vpravo';

  @override
  String get chartLegend_junctionBuoy => 'Pruhovaná bója';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Rozvetvenie kanála: riaďte sa farbou jej horného pruhu';

  @override
  String get chartLegend_safeWaterBuoy => 'Červeno-biele pruhy';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Bezpečná voda všade okolo, často pri vjazde do kanála';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Čierno-červené pásy';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Malé nebezpečenstvo s bezpečnou vodou okolo: držte sa ďalej';

  @override
  String get chartLegend_specialBuoy => 'Žltá bója';

  @override
  String get chartLegend_specialBuoyHint =>
      'Zvláštny účel, nie na navigáciu: kotvisko, kábel, výskum';

  @override
  String get chartLegend_cardinalBuoy => 'Čierno-žltá';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Kardinálny znak: obíďte ho zo strany, podľa ktorej je pomenovaný (v USA zriedkavý)';

  @override
  String get chartLegend_mooringBuoy => 'Uväzovacia bója';

  @override
  String get chartLegend_portBeacon => 'Zelený štvorcový denný znak';

  @override
  String get chartLegend_portBeaconHint =>
      'Ako zelená bója: pri vplávaní ho nechajte vľavo';

  @override
  String get chartLegend_starboardBeacon => 'Červený trojuholníkový denný znak';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Ako červená bója: pri vplávaní ho nechajte vpravo';

  @override
  String get chartLegend_otherBeacon => 'Kosoštvorcový denný znak';

  @override
  String get chartLegend_otherBeaconHint =>
      'Informácia alebo varovanie, nie strana kanála';

  @override
  String get chartLegend_beaconTower => 'Svetelná veža alebo konštrukcia znaku';

  @override
  String get chartLegend_topmark => 'Vrcholový znak';

  @override
  String get chartLegend_topmarkHint =>
      'Tvar na vrchu znaku dopĺňa jeho význam';

  @override
  String get chartLegend_light => 'Svetlo';

  @override
  String get chartLegend_lightHint =>
      'Purpurový záblesk označuje svetlo; jeho popis hovorí, ako bliká';

  @override
  String get chartLegend_lightExample => 'Zábleskové zelené, každé 4 sekundy';

  @override
  String get chartLegend_lightExampleHint =>
      'Popis svetla: rytmus, farba, potom perióda';

  @override
  String get chartLegend_lightFixed => 'Stále';

  @override
  String get chartLegend_lightFixedHint => 'Nepretržité svetlo';

  @override
  String get chartLegend_lightFlashing => 'Zábleskové';

  @override
  String get chartLegend_lightFlashingHint =>
      'Krátke záblesky, medzi nimi dlhšia tma';

  @override
  String get chartLegend_lightGroup => 'Skupinové zábleskové';

  @override
  String get chartLegend_lightGroupHint =>
      'Záblesky v skupinách, tu po 2, potom tma';

  @override
  String get chartLegend_lightComposite => 'Zložené skupinové';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 záblesky, potom 1: označuje rozvetvenie kanála';

  @override
  String get chartLegend_lightQuick => 'Rýchle';

  @override
  String get chartLegend_lightQuickHint => 'Asi jeden záblesk za sekundu';

  @override
  String get chartLegend_lightIsophase => 'Izofázové';

  @override
  String get chartLegend_lightIsophaseHint => 'Rovnako dlho svetlo a tma';

  @override
  String get chartLegend_lightOcculting => 'Prerušované';

  @override
  String get chartLegend_lightOccultingHint => 'Svieti dlhšie, než je tma';

  @override
  String get chartLegend_lightMorse => 'Morseovka A';

  @override
  String get chartLegend_lightMorseHint => 'Krátky, dlhý: bezpečná voda';

  @override
  String get chartLegend_lightAlternating => 'Striedavé';

  @override
  String get chartLegend_lightAlternatingHint => 'Mení farbu';

  @override
  String get chartLegend_lightColours => 'Biela, červená, zelená, žltá';

  @override
  String get chartLegend_lightPeriod => 'Perióda';

  @override
  String get chartLegend_lightPeriodHint => 'Sekundy na jeden celý cyklus';

  @override
  String get chartLegend_rock => 'Podvodná skala';

  @override
  String get chartLegend_rockHint => 'Vždy pod vodou, ale môže byť plytko';

  @override
  String get chartLegend_rockAwash => 'Skala na úrovni hladiny';

  @override
  String get chartLegend_rockAwashHint => 'Pri odlive tesne pri hladine';

  @override
  String get chartLegend_rockCovers => 'Skala zaplavovaná a odkrývaná';

  @override
  String get chartLegend_rockCoversHint =>
      'Pri odlive viditeľná, pri prílive pod vodou';

  @override
  String get chartLegend_wreckDangerous => 'Nebezpečný vrak';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Dosť plytko na to, aby ste doň narazili';

  @override
  String get chartLegend_wreck => 'Vrak';

  @override
  String get chartLegend_wreckHint =>
      'Dosť hlboko pre lode na hladine; nekotvite';

  @override
  String get chartLegend_wreckShowing => 'Vyčnievajúci vrak';

  @override
  String get chartLegend_wreckShowingHint => 'Časť z neho trčí nad vodu';

  @override
  String get chartLegend_obstruction => 'Prekážka';

  @override
  String get chartLegend_obstructionHint =>
      'Niečo na dne; jeho hĺbka, ak je známa';

  @override
  String get chartLegend_foulGround => 'Nečisté dno';

  @override
  String get chartLegend_foulGroundHint =>
      'Dá sa nad ním preplávať, ale nekotvite ani nelovte vlečnou sieťou';

  @override
  String get chartLegend_hazardArea => 'Okraj nebezpečnej oblasti';

  @override
  String get chartLegend_hazardAreaHint => 'Vnútri skaly, vraky alebo prekážky';

  @override
  String get chartLegend_pile => 'Kôl alebo stĺpik';

  @override
  String get chartLegend_floodStream => 'Prílivový prúd';

  @override
  String get chartLegend_floodStreamHint => 'Slapový prúd, keď voda stúpa';

  @override
  String get chartLegend_ebbStream => 'Odlivový prúd';

  @override
  String get chartLegend_ebbStreamHint => 'Slapový prúd, keď voda klesá';

  @override
  String get chartLegend_current => 'Prúd';

  @override
  String get chartLegend_currentHint =>
      'Tečie rovnakým smerom bez ohľadu na slapy';

  @override
  String get chartLegend_rips => 'Prúdové vlnenie alebo víry';

  @override
  String get chartLegend_ripsHint => 'Rozbúrená, vírivá voda';

  @override
  String get chartLegend_breakers => 'Príboj';

  @override
  String get chartLegend_breakersHint => 'Vlny lámajúce sa nad plytčinou';

  @override
  String get chartLegend_sounding => 'Hĺbka';

  @override
  String get chartLegend_soundingHint => 'Hĺbka pri priemernom odlive';

  @override
  String get chartLegend_depthContour => 'Izobata';

  @override
  String get chartLegend_depthContourHint => 'Jej popis udáva hĺbku';

  @override
  String get chartLegend_drying => 'Pri odlive vysychá';

  @override
  String get chartLegend_dredged => 'Prehĺbený kanál';

  @override
  String get chartLegend_dredgedHint => 'Udržiavaný na uvedenú hĺbku';

  @override
  String get chartLegend_swept => 'Prečistená oblasť';

  @override
  String get chartLegend_sweptHint => 'Overená ako voľná do uvedenej hĺbky';

  @override
  String get chartLegend_unsurveyed => 'Nezmerané';

  @override
  String get chartLegend_unsurveyedHint => 'Hĺbky neboli merané';

  @override
  String get chartLegend_weed => 'Chaluhy alebo riasy';

  @override
  String get chartLegend_restricted => 'Obmedzená oblasť';

  @override
  String get chartLegend_restrictedHint =>
      'Vstup obmedzený; zúbky smerujú dovnútra';

  @override
  String get chartLegend_regulatedLimit => 'Hranica regulovanej oblasti';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Kotvisko, káblová oblasť, strelnica a ďalšie: pozrite popis';

  @override
  String get chartLegend_greyLimit => 'Výsypisko, lovisko alebo farma';

  @override
  String get chartLegend_anchorage => 'Kotvisko';

  @override
  String get chartLegend_anchorBerth => 'Kotviace miesto';

  @override
  String get chartLegend_noAnchoring => 'Zákaz kotvenia';

  @override
  String get chartLegend_caution => 'Výstražná oblasť';

  @override
  String get chartLegend_cautionHint => 'Tu buďte zvlášť opatrní';

  @override
  String get chartLegend_trafficLane => 'Dopravný pruh';

  @override
  String get chartLegend_trafficLaneHint =>
      'Veľké lode, jedným smerom: križujte v pravom uhle';

  @override
  String get chartLegend_separationZone => 'Deliaca zóna';

  @override
  String get chartLegend_separationZoneHint =>
      'Medzi dopravnými pruhmi: nevplávajte';

  @override
  String get chartLegend_precautionary => 'Oblasť zvýšenej opatrnosti';

  @override
  String get chartLegend_precautionaryHint =>
      'Lode sa tu zbiehajú: dávajte pozor';

  @override
  String get chartLegend_fairway => 'Plavebná dráha';

  @override
  String get chartLegend_fairwayHint => 'Hlavný kanál';

  @override
  String get chartLegend_track => 'Odporúčaná trasa';

  @override
  String get chartLegend_ferry => 'Trasa trajektu';

  @override
  String get chartLegend_leadingLine => 'Vodiaca línia';

  @override
  String get chartLegend_leadingLineHint =>
      'Zarovnajte jej dva znaky do zákrytu, aby ste zostali v kanáli';

  @override
  String get chartLegend_cable => 'Podmorský kábel';

  @override
  String get chartLegend_cableHint => 'Nekotvite';

  @override
  String get chartLegend_pipeline => 'Podmorské potrubie';

  @override
  String get chartLegend_pipelineHint => 'Nekotvite';

  @override
  String get chartLegend_overhead => 'Nadzemný kábel';

  @override
  String get chartLegend_overheadHint => 'Jeho svetlá výška je označená VC';

  @override
  String get chartLegend_tower => 'Veža';

  @override
  String get chartLegend_windTurbine => 'Veterná turbína';

  @override
  String get chartLegend_chimney => 'Komín';

  @override
  String get chartLegend_mast => 'Stožiar alebo anténa';

  @override
  String get chartLegend_church => 'Kostol alebo kostolná veža';

  @override
  String get chartLegend_flagstaff => 'Stožiar na vlajku';

  @override
  String get chartLegend_dome => 'Kupola';

  @override
  String get chartLegend_landmark => 'Iný orientačný bod';

  @override
  String get chartLegend_abbrAnch => 'Kotvisko';

  @override
  String get chartLegend_abbrWk => 'Vrak';

  @override
  String get chartLegend_abbrBr => 'Príboj';

  @override
  String get chartLegend_abbrWd => 'Chaluhy';

  @override
  String get chartLegend_abbrVar => 'Magnetická deklinácia';

  @override
  String get chartLegend_abbrVc => 'Svetlá výška pod mostom alebo káblom';

  @override
  String get chartLegend_abbrTr => 'Veža';

  @override
  String get chartLegend_abbrCh => 'Kostol';

  @override
  String get chartLegend_abbrChy => 'Komín';

  @override
  String get chartLegend_abbrFs => 'Stožiar na vlajku';

  @override
  String get chartLegend_abbrTk => 'Nádrž';

  @override
  String get chartLegend_abbrRBn => 'Rádiomaják';

  @override
  String get chartLegend_abbrCg => 'Stanica pobrežnej stráže';

  @override
  String get chartLegend_abbrRacon => 'Radarový maják: zobrazí sa na radare';

  @override
  String get chartLegend_abbrFog =>
      'Hmlový signál: húkačka, zvon, gong, píšťala alebo siréna';

  @override
  String get chartLegend_abbrVAis => 'Virtuálny znak: zobrazený len v AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from až $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Hlbšie ako $depth';
  }

  @override
  String get parkLegend_title => 'Symboly parkov a chodníkov';

  @override
  String get parkLegend_campsite => 'Kemp';

  @override
  String get parkLegend_picnicSite => 'Miesto na piknik';

  @override
  String get parkLegend_shelter => 'Prístrešok';

  @override
  String get parkLegend_toilets => 'Toalety';

  @override
  String get parkLegend_drinkingWater => 'Pitná voda';

  @override
  String get parkLegend_parking => 'Parkovisko';

  @override
  String get parkLegend_viewpoint => 'Vyhliadka';

  @override
  String get parkLegend_attraction => 'Atrakcia';

  @override
  String get parkLegend_gate => 'Brána';

  @override
  String get parkLegend_telephone => 'Telefón';

  @override
  String get parkLegend_information => 'Informačná tabuľa';

  @override
  String get parkLegend_guidepost => 'Smerovník';

  @override
  String get roadLegend_title => 'Cesty, chodníky a čiary';

  @override
  String get roadLegend_freeway => 'Diaľnica';

  @override
  String get roadLegend_majorRoad => 'Hlavná cesta';

  @override
  String get roadLegend_road => 'Cesta';

  @override
  String get roadLegend_track => 'Nespevnená alebo poľná cesta';

  @override
  String get roadLegend_trail => 'Chodník';

  @override
  String get roadLegend_walkway => 'Peší chodník alebo cyklochodník';

  @override
  String get roadLegend_interstate => 'Diaľnica Interstate';

  @override
  String get roadLegend_usRoute => 'Federálna cesta USA';

  @override
  String get roadLegend_stateRoute => 'Štátna cesta';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Železnica';

  @override
  String get roadLegend_stream => 'Rieka alebo potok';

  @override
  String get roadLegend_contour => 'Vrstevnica';

  @override
  String get roadLegend_park => 'Hranica parku';

  @override
  String get roadLegend_wilderness => 'Divočina alebo národný les';

  @override
  String get roadLegend_boundary => 'Hranica štátu alebo okresu';

  @override
  String get dialog_noticeExpires => 'Vyprší';

  @override
  String get dialog_noticeNoExpiry => 'Nikdy';

  @override
  String get dialog_noticeExpiryRequired =>
      'Vyberte dátum (v miestnosti je povinný)';

  @override
  String get dialog_noticeExpiryTime => 'Čas';

  @override
  String get dialog_noticeEndOfDay => 'Koniec dňa';

  @override
  String structured_until(String when) {
    return 'Platí do $when';
  }

  @override
  String get structured_expired => 'Platnosť vypršala';

  @override
  String get structured_announcement => 'Oznámenie';

  @override
  String structured_locationOf(String name) {
    return 'Poloha: $name';
  }

  @override
  String get reaction_searchHint => 'Hľadať emoji';

  @override
  String get reaction_noResults => 'Nenašli sa žiadne emoji';

  @override
  String get share_qrAndLink => 'Zdieľať QR kód a odkaz';

  @override
  String get share_roomTitle => 'Zdieľať miestnosť';

  @override
  String get share_contactTitle => 'Zdieľať kontakt';

  @override
  String get share_roomInstructions =>
      'Naskenujte kód a pridajte si túto miestnosť. Na prihlásenie budete potrebovať jej heslo.';

  @override
  String get share_contactInstructions =>
      'Naskenujte kód a pridajte si tento kontakt.';

  @override
  String get clearChat_body =>
      'Vymaže správy z tohto chatu v tomto zariadení. Nové správy sem budú naďalej prichádzať.';

  @override
  String get clearChat_olderThanDay => 'Staršie ako 1 deň';

  @override
  String get clearChat_olderThanWeek => 'Staršie ako 1 týždeň';

  @override
  String get clearChat_olderThanMonth => 'Staršie ako 1 mesiac';

  @override
  String get clearChat_everything => 'Všetky správy';

  @override
  String get chats_markAllRead => 'Označiť všetko ako prečítané';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Označiť $count chatov ako prečítané?',
      many: 'Označiť $count chatu ako prečítané?',
      few: 'Označiť $count chaty ako prečítané?',
      one: 'Označiť $count chat ako prečítaný?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Označiť';

  @override
  String get chats_nothingUnread => 'Žiadne neprečítané správy';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Označiť $count zobrazených chatov ako prečítané?',
      many: 'Označiť $count zobrazeného chatu ako prečítané?',
      few: 'Označiť $count zobrazené chaty ako prečítané?',
      one: 'Označiť 1 zobrazený chat ako prečítaný?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Všetky';

  @override
  String get chats_filterUnread => 'Neprečítané';

  @override
  String get chats_filterChannels => 'Kanály';

  @override
  String get chats_filterPeople => 'Ľudia';

  @override
  String get chats_filterRooms => 'Miestnosti';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Žiadne kanály',
      'people': 'Žiadne chaty s ľuďmi',
      'rooms': 'Žiadne miestnosti',
      'other': 'Žiadne chaty',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Žiadne neprečítané kanály',
      'people': 'Žiadne neprečítané chaty s ľuďmi',
      'rooms': 'Žiadne neprečítané miestnosti',
      'other': 'Žiadne neprečítané chaty',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Zobraziť všetky';

  @override
  String get chats_draft => 'Koncept';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Stlmený';

  @override
  String get chats_pin => 'Pripnúť';

  @override
  String get chats_unpin => 'Odopnúť';

  @override
  String get chats_pinned => 'Pripnutý';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Môžete pripnúť najviac $count chatov',
      many: 'Môžete pripnúť najviac $count chatu',
      few: 'Môžete pripnúť najviac $count chaty',
      one: 'Môžete pripnúť 1 chat',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Zmeniť ikonu';

  @override
  String get chatIcon_onlyHere => 'Len v tomto telefóne';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Ikony';

  @override
  String get chatIcon_photo => 'Fotka';

  @override
  String get chatIcon_moreEmoji => 'Viac emoji';

  @override
  String get chatIcon_pickEmoji => 'Vybrať emoji';

  @override
  String get chatIcon_choosePhoto => 'Vybrať fotku';

  @override
  String get chatIcon_takePhoto => 'Odfotiť';

  @override
  String get chatIcon_remove => 'Odstrániť ikonu';

  @override
  String get chatIcon_cropTitle => 'Posunúť a zmeniť veľkosť';

  @override
  String get chatIcon_usePhoto => 'Použiť fotku';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Stožiar';

  @override
  String get chatIconName_radio => 'Rádio';

  @override
  String get chatIconName_test => 'Test';

  @override
  String get chatIconName_signal => 'Signál';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Výstraha';

  @override
  String get chatIconName_medical => 'Zdravotníctvo';

  @override
  String get chatIconName_fire => 'Oheň';

  @override
  String get chatIconName_quake => 'Zemetrasenie';

  @override
  String get chatIconName_power => 'Elektrina';

  @override
  String get chatIconName_weather => 'Počasie';

  @override
  String get chatIconName_sun => 'Slnko';

  @override
  String get chatIconName_snow => 'Sneh';

  @override
  String get chatIconName_mountain => 'Hory';

  @override
  String get chatIconName_forest => 'Les';

  @override
  String get chatIconName_water => 'Voda';

  @override
  String get chatIconName_map => 'Mapa';

  @override
  String get chatIconName_flag => 'Vlajka';

  @override
  String get chatIconName_camp => 'Tábor';

  @override
  String get chatIconName_waves => 'Vlny';

  @override
  String get chatIconName_sailing => 'Plachtenie';

  @override
  String get chatIconName_anchor => 'Kotva';

  @override
  String get chatIconName_hike => 'Turistika';

  @override
  String get chatIconName_vehicle => 'Vozidlo';

  @override
  String get chatIconName_motorcycle => 'Motocykel';

  @override
  String get chatIconName_bicycle => 'Bicykel';

  @override
  String get chatIconName_boat => 'Loď';

  @override
  String get chatIconName_aircraft => 'Lietadlo';

  @override
  String get chatIconName_city => 'Mesto';

  @override
  String get chatIconName_home => 'Domov';

  @override
  String get chatIconName_group => 'Skupina';

  @override
  String get chatIconName_family => 'Rodina';

  @override
  String get chatIconName_heart => 'Srdce';

  @override
  String get chatIconName_star => 'Hviezda';

  @override
  String get chatIconName_chat => 'Chat';

  @override
  String get chatIconName_news => 'Novinky';

  @override
  String get chatIconName_event => 'Udalosť';

  @override
  String get chatIconName_fun => 'Zábava';

  @override
  String get chatIconName_book => 'Kniha';

  @override
  String get chatIconName_code => 'Kód';

  @override
  String get contact_teleBlockedTitle => 'Zablokované vaším rádiom';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Nastavenia súkromia vášho rádia to nezdieľajú s nikým, takže $name to nedostane. Zmeniť ich, aby to dostávali kontakty, ktorým to povolíte?';
  }

  @override
  String get contact_teleNotNow => 'Teraz nie';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Vaše rádio to nezdieľa s nikým ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Vaše rádio to zdieľa so všetkými ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Môže získať vašu polohu';

  @override
  String get pathfinder_meshTitle => 'Iná sieť?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'Väčšina opakovačov počutých od pripojenia je na mape Pathfindera „$other“, nie „$graph“. Prepnúť na ňu?';
  }

  @override
  String get pathfinder_meshSwitch => 'Prepnúť';

  @override
  String get pathfinder_meshKeep => 'Ponechať túto';

  @override
  String get pathfinder_graphNameTitle => 'Názov novej mapy';

  @override
  String get pathfinder_graphNameHint => 'Napríklad Washington';

  @override
  String get pathfinder_graphCreate => 'Vytvoriť';

  @override
  String get route_pathPaved => 'Asfalt';

  @override
  String get route_pathDirt => 'Šotolina';

  @override
  String get route_pathHiking => 'Pešo';

  @override
  String route_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String route_to(String destination) {
    return 'Cieľ: $destination';
  }

  @override
  String get route_clear => 'Zrušiť trasu';

  @override
  String get route_finding => 'Hľadá sa trasa…';

  @override
  String get route_none => 'Nenašla sa žiadna trasa';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Trasa končí $distance pred cieľom $destination, kde sa končí asfalt.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Trasa končí $distance pred cieľom $destination, kde sa končí cesta.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Trasa končí $distance pred cieľom $destination, kde sa končia chodníky.';
  }

  @override
  String get route_directions => 'Popis trasy';

  @override
  String get route_here => 'Trasa sem';

  @override
  String route_destinationNow(String destination) {
    return 'Aktuálny cieľ: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Aktuálny začiatok: $start';
  }

  @override
  String get route_startNowYou => 'Aktuálny začiatok: vaša poloha';

  @override
  String route_from(String start) {
    return 'Začiatok: $start';
  }

  @override
  String get route_fromYou => 'Začiatok: vaša poloha';

  @override
  String get route_useMyPosition => 'Použiť moju polohu';

  @override
  String get route_noHeights => 'Pre túto oblasť chýbajú výškové údaje.';

  @override
  String get route_noHeightsHiking =>
      'Pre túto oblasť chýbajú výškové údaje, preto čas nezahŕňa stúpania.';

  @override
  String get route_options => 'Možnosti trasy';

  @override
  String get route_optionsReset => 'Obnoviť';

  @override
  String get route_prefer => 'Uprednostniť';

  @override
  String get route_dirtFastest => 'Najrýchlejšia';

  @override
  String get route_dirtBalanced => 'Vyvážená';

  @override
  String get route_dirtDirect => 'Najkratšia';

  @override
  String get route_dirtFastestHelp =>
      'Nespevnené cesty len tam, kde sú rýchlejšie.';

  @override
  String get route_dirtBalancedHelp =>
      'Nespevnená cesta, keď výrazne skráti trasu.';

  @override
  String get route_dirtDirectHelp =>
      'Najkratšia trasa, nech sú jej poľné cesty akokoľvek pomalé.';

  @override
  String get route_avoid => 'Vyhnúť sa';

  @override
  String get route_avoidHighways => 'Diaľnice';

  @override
  String get route_avoidTolls => 'Mýto';

  @override
  String get route_avoidFerries => 'Trajekty';

  @override
  String get route_hardestTrail => 'Najvyššia obtiažnosť';

  @override
  String get route_trailT1 => 'T1 Turistika';

  @override
  String get route_trailT2 => 'T2 Horská turistika';

  @override
  String get route_trailT3 => 'T3 Náročná horská turistika';

  @override
  String get route_trailT4 => 'T4 Vysokohorská turistika';

  @override
  String get route_trailT5 => 'T5 Náročná vysokohorská turistika';

  @override
  String get route_trailT6 => 'T6 Ťažká vysokohorská turistika';

  @override
  String get route_climbs => 'Stúpania';

  @override
  String get route_climbsAvoid => 'Vyhnúť sa';

  @override
  String get route_climbsSome => 'Mierne';

  @override
  String get route_climbsAny => 'Nevadia';

  @override
  String get route_pace => 'Tempo';

  @override
  String get route_paceSlow => 'Pomalé';

  @override
  String get route_paceNormal => 'Normálne';

  @override
  String get route_paceFast => 'Rýchle';

  @override
  String get place_nrhp => 'Národný register historických miest';

  @override
  String get place_textCredit => 'Text: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Čítať na Wikipedii';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Hľadať miesta, adresy alebo súradnice';

  @override
  String get search_noPlaces =>
      'Na hľadanie miest si stiahnite „Zaujímavé miesta“. Súradnice fungujú aj bez nich.';

  @override
  String get search_noResults => 'Žiadne výsledky';

  @override
  String search_near(String name) {
    return 'pri $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Desatinné stupne';

  @override
  String get coordFormat_degreesMinutes => 'Stupne a minúty';

  @override
  String get coordFormat_dms => 'Stupne, minúty, sekundy';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Lokátor Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Vrchol';

  @override
  String get poiKind_volcano => 'Sopka';

  @override
  String get poiKind_saddle => 'Sedlo';

  @override
  String get poiKind_pass => 'Priesmyk';

  @override
  String get poiKind_spring => 'Prameň';

  @override
  String get poiKind_hotSpring => 'Termálny prameň';

  @override
  String get poiKind_waterfall => 'Vodopád';

  @override
  String get poiKind_cave => 'Jaskyňa';

  @override
  String get poiKind_arch => 'Skalný oblúk';

  @override
  String get poiKind_glacier => 'Ľadovec';

  @override
  String get poiKind_rock => 'Skala';

  @override
  String get poiKind_cliff => 'Skalná stena';

  @override
  String get poiKind_beach => 'Pláž';

  @override
  String get poiKind_trailhead => 'Začiatok chodníka';

  @override
  String get poiKind_campground => 'Kemp';

  @override
  String get poiKind_picnicSite => 'Miesto na piknik';

  @override
  String get poiKind_hut => 'Horská chata';

  @override
  String get poiKind_shelter => 'Prístrešok';

  @override
  String get poiKind_drinkingWater => 'Pitná voda';

  @override
  String get poiCaveat_spring => 'Môže byť vyschnutý alebo nebezpečný';

  @override
  String get poiCaveat_drinkingWater => 'Môže byť zastavená';

  @override
  String get poiKind_toilets => 'Toalety';

  @override
  String get poiKind_viewpoint => 'Vyhliadka';

  @override
  String get poiKind_attraction => 'Atrakcia';

  @override
  String get poiKind_observatory => 'Observatórium';

  @override
  String get poiKind_zoo => 'Zoologická záhrada';

  @override
  String get poiKind_themePark => 'Zábavný park';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Baňa';

  @override
  String get poiKind_mineShaft => 'Banská šachta';

  @override
  String get poiKind_adit => 'Štôlňa';

  @override
  String get poiKind_ghostTown => 'Mesto duchov';

  @override
  String get poiKind_ruins => 'Ruiny';

  @override
  String get poiKind_monument => 'Pomník';

  @override
  String get poiKind_memorial => 'Pamätník';

  @override
  String get poiKind_fort => 'Pevnosť';

  @override
  String get poiKind_historic => 'Historické miesto';

  @override
  String get poiKind_rangerStation => 'Stanica strážcov parku';

  @override
  String get poiKind_visitorCenter => 'Návštevnícke centrum';

  @override
  String get poiKind_hospital => 'Nemocnica';

  @override
  String get poiKind_police => 'Polícia';

  @override
  String get poiKind_fireStation => 'Hasičská stanica';

  @override
  String get poiKind_emergencyPhone => 'Núdzový telefón';

  @override
  String get poiKind_fuel => 'Čerpacia stanica';

  @override
  String get poiKind_restArea => 'Odpočívadlo';

  @override
  String get poiKind_travelCenter => 'Odpočívadlo so službami';

  @override
  String get poiKind_museum => 'Múzeum';

  @override
  String get poiKind_city => 'Mesto';

  @override
  String get poiKind_town => 'Obec';

  @override
  String get poiKind_locality => 'Lokalita';

  @override
  String get poiKind_lake => 'Jazero';

  @override
  String get poiKind_river => 'Rieka';

  @override
  String get poiKind_valley => 'Údolie';

  @override
  String get poiKind_range => 'Pohorie';

  @override
  String get poiKind_trail => 'Chodník';

  @override
  String get poiKind_dirtRoad => 'Nespevnená cesta';

  @override
  String get poiKind_road => 'Cesta';

  @override
  String get poiKind_address => 'Adresa';

  @override
  String get poiKind_place => 'Miesto';

  @override
  String get offlineMaps_kindRouting => 'Plánovanie trás';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Trasy po chodníkoch, nespevnených aj spevnených cestách';

  @override
  String get offlineMaps_kindPoi => 'Zaujímavé miesta';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Miesta na vyhľadávanie, s Wikipediou';

  @override
  String get offlineMaps_kindAddresses => 'Adresy';

  @override
  String get offlineMaps_kindAddressesDetail => 'Adresy domov na vyhľadávanie';

  @override
  String get offlineMaps_useDrive => 'Použiť disk';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Mapy z disku $name, zo dňa $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Späť na internet';

  @override
  String get offlineMaps_keepOpen =>
      'Inštaluje sa z disku. Nechajte MeshTrax otvorený.';

  @override
  String get offlineMaps_driveRemoved =>
      'Disk bol odpojený. Znova sa zobrazujú mapy z internetu.';

  @override
  String get offlineMaps_readingDrive => 'Číta sa disk…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Nie sú tam mapy MeshTrax. Vyberte na disku priečinok MeshTrax-maps.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Disk sa nedá prečítať: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle => 'Zastaviť inštaláciu z disku?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Čo je už nainštalované, zostane v tomto zariadení.';

  @override
  String get offlineMaps_stopDrive => 'Zastaviť';

  @override
  String get offlineMaps_keepInstalling => 'Pokračovať';

  @override
  String offlineMaps_install(String size) {
    return 'Inštalovať $size';
  }

  @override
  String get offlineMaps_installTotal => 'Inštalovať';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Toto zariadenie má novšie údaje trás ako disk.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Údaje trás na disku nepokrývajú všetky regióny tohto zariadenia.';

  @override
  String get offlineMaps_kindWaterRouting => 'Plánovanie trás po vode';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Trasy po vode';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Trasy po vode. Stiahne sa aj námorná mapa tejto oblasti.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Trasy po vode. Aktualizuje sa aj námorná mapa tejto oblasti.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Pripravuje sa nanovo pre nové námorné mapy';

  @override
  String get map_search => 'Hľadať';

  @override
  String get map_fullScreen => 'Celá obrazovka';

  @override
  String get map_leaveFullScreen => 'Ukončiť celú obrazovku';

  @override
  String get map_fullScreenHintBack =>
      'Celú obrazovku ukončíte tlačidlom Späť alebo klepnutím na to isté tlačidlo.';

  @override
  String get map_fullScreenHintTap =>
      'Celú obrazovku ukončíte klepnutím na to isté tlačidlo.';

  @override
  String get map_fullScreenHintKey =>
      'Celú obrazovku ukončíte klávesom Esc alebo kliknutím na to isté tlačidlo.';

  @override
  String get route_fromHere => 'Trasa odtiaľto';

  @override
  String get route_startSet =>
      'Začiatok trasy je nastavený. Teraz vyberte, kam chcete ísť.';

  @override
  String get route_noStart =>
      'Chýba začiatok trasy. Dlho stlačte mapu a vyberte „Trasa odtiaľto“.';

  @override
  String get route_noData =>
      'Stiahnite si pre tento región „Plánovanie trás“ v Offline mapách.';

  @override
  String get route_pin => 'Umiestnený špendlík';

  @override
  String get water_yourBoat => 'Vaša loď';

  @override
  String get water_yourBoatIntro =>
      'Každá trasa po vode sa riadi týmito údajmi. Neskôr ich zmeníte v Možnostiach trasy.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'ponor $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance od pevniny';
  }

  @override
  String water_boatMast(String height) {
    return 'sťažeň $height';
  }

  @override
  String get water_classRestricted => 'Obmedzená oblasť';

  @override
  String get water_classCaution => 'Výstražná oblasť';

  @override
  String get water_classMilitary => 'Vojenská oblasť';

  @override
  String get water_classAnchorage => 'Kotvisko';

  @override
  String get water_classDumping => 'Výsypisko';

  @override
  String get water_classTrafficLane => 'Dopravný pruh';

  @override
  String get water_classSeparation => 'Deliaca zóna';

  @override
  String get water_classPrecautionary => 'Oblasť zvýšenej opatrnosti';

  @override
  String get water_classInshoreTraffic => 'Zóna pobrežnej plavby';

  @override
  String get water_classMarineFarm => 'Morská farma';

  @override
  String get water_classBridge => 'Most';

  @override
  String get water_classCable => 'Nadzemný kábel';

  @override
  String get water_classPipe => 'Nadzemné potrubie';

  @override
  String get water_classConveyor => 'Dopravník';

  @override
  String get water_classGate => 'Vráta';

  @override
  String get water_movedLand =>
      'ten bod je na pevnine alebo mimo námorných máp';

  @override
  String get water_movedShallow => 'je tam príliš plytko';

  @override
  String get water_movedHazard =>
      'neďaleko je prekážka, nad ktorou je pre loď príliš plytko';

  @override
  String get water_movedNoEntry => 'vplávanie je tam zakázané';

  @override
  String get water_movedMast => 'niečo je tam nižšie ako sťažeň';

  @override
  String water_startMoved(String distance, String why) {
    return 'Trasa začína $distance od vybraného bodu: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Trasa končí $distance od vybraného bodu: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Trasa končí $distance pred cieľom $destination: hĺbka podľa mapy $band. Prejdú lode s ponorom do $draft.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Trasa končí $distance pred cieľom $destination: hĺbka podľa mapy $band, príliš plytko na preplávanie.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Trasa končí $distance pred cieľom $destination: príliš nízko pre sťažeň – $objects.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Trasa končí $distance pred cieľom $destination: na mapách ich nespája žiadna voda.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Trasa končí $distance pred cieľom $destination: na jednu trasu je to príliš ďaleko. Naplánujte ju po častiach.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Najmenšia hĺbka: $depth podľa mapy';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Najnižšia svetlá výška $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Najnižšia svetlá výška $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Plytšie ako $depth';
  }

  @override
  String get water_poorSurvey => 'Nedostatočne zmerané';

  @override
  String get water_needsOpening => 'treba otvoriť';

  @override
  String get water_magneticModelOld =>
      'Azimuty z magnetického modelu platného do roku 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'Bližšie ako $distance od pevniny';
  }

  @override
  String get water_onTheWay => 'Po ceste';

  @override
  String water_stretch(String length, String from) {
    return '$length, po $from od štartu';
  }

  @override
  String get water_speed => 'Rýchlosť';

  @override
  String get water_draft => 'Ponor';

  @override
  String get water_underKeel => 'Rezerva pod kýlom';

  @override
  String get water_preferDepth => 'Uprednostňovaná hĺbka';

  @override
  String get water_none => 'Žiadna';

  @override
  String get water_mastHeight => 'Výška sťažňa';

  @override
  String get water_offLand => 'Vzdialenosť od pevniny';

  @override
  String get water_avoidLanes => 'Dopravné pruhy';

  @override
  String get water_avoidSecurity => 'Bezpečnostné zóny';

  @override
  String get water_avoidOpening => 'Pohyblivé mosty';

  @override
  String get water_notForNavigation => 'Nie na navigáciu';

  @override
  String get water_noData =>
      'Stiahnite si pre túto oblasť námorných máp „Plánovanie trás po vode“ v Offline mapách.';

  @override
  String water_routingMissing(String area) {
    return 'Plánovanie trás po vode pre $area nie je v tomto telefóne.';
  }

  @override
  String get route_onLand => 'Trasa po súši';

  @override
  String get route_onWater => 'Trasa po vode';

  @override
  String get water_noTiles => 'Tu nie je plánovanie trás po vode';

  @override
  String get water_mixedBuilds =>
      'Aktualizujte plánovanie trás po vode v Offline mapách: jeho oblasti sú z rôznych zostavení.';

  @override
  String get water_noWater => 'Tu nie je voda, po ktorej môže loď plávať';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pod $count mostnými poľami bez svetlej výšky uvedenej na mape',
      many: 'Pod $count mostnými poľami bez svetlej výšky uvedenej na mape',
      few: 'Pod $count mostnými poľami bez svetlej výšky uvedenej na mape',
      one: 'Pod 1 mostným poľom bez svetlej výšky uvedenej na mape',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Formát súradníc';

  @override
  String get map_copyPosition => 'Kopírovať polohu';

  @override
  String get sheet_copyKey => 'Kopírovať kľúč';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Chránené územie';

  @override
  String get common_more => 'Viac';

  @override
  String get common_less => 'Menej';

  @override
  String get locationSharing_noPosition =>
      'Vaše rádio ešte nemá polohu, takže ju nikto nevidí';

  @override
  String get locationSharing_adverts => 'Poloha v oznámeniach';

  @override
  String get dialog_positionHint => 'Vložte súradnice alebo odkaz na mapu';

  @override
  String get dialog_positionUnreadable => 'Tu sa nedá prečítať poloha';

  @override
  String get locationSharing_share => 'Zdieľať moju polohu';

  @override
  String get chats_advertise => 'Oznámiť';

  @override
  String get tray_drawing => 'Kresba';

  @override
  String get drawing_tabDraw => 'Kresliť';

  @override
  String get drawing_tabPaste => 'Vložiť';

  @override
  String get drawing_toolPen => 'Pero';

  @override
  String get drawing_toolLine => 'Čiara';

  @override
  String get drawing_toolRect => 'Obdĺžnik';

  @override
  String get drawing_toolCircle => 'Kruh';

  @override
  String get drawing_toolEllipse => 'Elipsa';

  @override
  String get drawing_toolArrow => 'Šípka';

  @override
  String get drawing_undo => 'Vrátiť späť';

  @override
  String get drawing_caption => 'Popis';

  @override
  String get drawing_captionHint => 'Voliteľné, zobrazí sa pod obrázkom';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max bajtov';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bodov',
      many: '$count bodu',
      few: '$count body',
      one: '$count bod',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Všetky nakreslené body sa zachovajú.';

  @override
  String drawing_simplified(String percent) {
    return 'Zjednodušené: čiary sa odchyľujú najviac o $percent % veľkosti kresby.';
  }

  @override
  String get drawing_tooDetailed =>
      'Kresba je príliš podrobná na jednu správu, aj po zjednodušení. Vráťte späť ťah alebo použite tvary, ktoré zaberajú oveľa menej miesta.';

  @override
  String get drawing_empty => 'Kreslite prstom alebo vyberte tvar.';

  @override
  String get drawing_pasteHint =>
      'Vložte súbor SVG alebo údaje cesty, napríklad M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Použiť toto SVG';

  @override
  String get drawing_pasteNote =>
      'Farby a výplne sa neprenášajú: obrázok sa odošle ako čiary vo farbe pera príjemcu.';

  @override
  String get drawing_pasteEmpty => 'Najprv vložte SVG alebo údaje cesty.';

  @override
  String get drawing_pasteTooBig =>
      'Je to príliš veľké alebo príliš podrobné na načítanie. Vložte menšie SVG.';

  @override
  String get drawing_pasteUnreadable =>
      'Toto nie je SVG, ktoré aplikácia dokáže načítať.';

  @override
  String get drawing_pasteNothing =>
      'V tomto SVG nie je nič viditeľné, čo by sa dalo nakresliť.';

  @override
  String get drawing_copySvg => 'Kopírovať SVG';

  @override
  String get appSettings_drawings => 'Kresby';

  @override
  String get appSettings_drawingsSubtitle =>
      'Obrázky posielané ako SVG a ako tu vyzerajú';

  @override
  String get drawingSettings_show => 'Zobraziť kresby';

  @override
  String get drawingSettings_showSubtitle =>
      'Vypnuté zobrazí namiesto nich kód SVG';

  @override
  String get drawingSettings_penColor => 'Farba pera';

  @override
  String get drawingSettings_colorCode => 'Kód farby';

  @override
  String get drawingSettings_lineWidth => 'Hrúbka čiary';

  @override
  String get drawingSettings_glow => 'Žiara';

  @override
  String get drawingSettings_scanlines => 'Riadky obrazovky';

  @override
  String get drawing_toolRoute => 'Trasa';

  @override
  String get drawing_toolX => 'Krížik';

  @override
  String get drawing_routeHint =>
      'Klepnutím pridajte body. Trasu dokončíte opätovným klepnutím na posledný bod.';

  @override
  String get drawing_mapNone => 'Bez mapy';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Kresliť tu';

  @override
  String get drawing_moveMap => 'Posunúť mapu';

  @override
  String get drawing_mapHint =>
      'Posúvaním a približovaním mapy nájdite miesto, potom klepnite na „Kresliť tu“.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, šírka $distance';
  }

  @override
  String get drawing_mapNotDownloaded => 'Táto oblasť nie je stiahnutá';

  @override
  String get listFilter_hopsAway => 'Počet skokov';

  @override
  String get listFilter_lastHeard => 'Naposledy počuté';

  @override
  String get listFilter_heardAnyTime => 'Kedykoľvek';

  @override
  String get listFilter_heardHour => 'Posledná hodina';

  @override
  String get listFilter_heardTwoDays => 'Posledných 48 hodín';

  @override
  String get listFilter_heardWeek => 'Posledných 7 dní';

  @override
  String settings_radioFirmware(String version) {
    return 'Firmvér rádia $version';
  }

  @override
  String get settings_locationTapMap =>
      'Ťuknutím na mapu nastavte polohu alebo zadajte čísla.';

  @override
  String get settings_locationGpsNote =>
      'Pri zapnutom GPS rádio nahradí túto polohu, hneď ako GPS získa polohu.';

  @override
  String get settings_gpsSleep => 'Spánok GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Vždy zapnuté';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prebudí sa každých $count minút',
      many: 'Prebudí sa každých $count minúty',
      few: 'Prebudí sa každé $count minúty',
      one: 'Prebudí sa každú minútu',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Prebudí sa každých $count hodín',
      many: 'Prebudí sa každých $count hodiny',
      few: 'Prebudí sa každé $count hodiny',
      one: 'Prebudí sa každú hodinu',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Šetrí energiu. Poloha môže byť taká stará.';

  @override
  String get settings_gpsSleepFailed => 'Rádio nezmenilo spánok GPS';

  @override
  String get settings_gpsSleepTrax => 'TRAX ho nechá zapnutý, kým neodídete';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skokov',
      many: '$count skoku',
      few: '$count skoky',
      one: '1 skok',
      zero: 'Priamo',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Priama viditeľnosť';

  @override
  String get los_reachFromMe => 'Dosah rádia z mojej polohy';

  @override
  String get los_lineFromMe => 'Priama viditeľnosť z mojej polohy';

  @override
  String get los_reachFromHere => 'Dosah rádia odtiaľto';

  @override
  String los_reachFrom(String name) {
    return 'Dosah rádia: $name';
  }

  @override
  String get los_reach => 'Dosah rádia';

  @override
  String get los_clear => 'Voľno';

  @override
  String get los_marginal => 'Na hrane';

  @override
  String get los_blocked => 'Zakryté';

  @override
  String get los_cantTell => 'Neznáme';

  @override
  String get los_checking => 'Kontroluje sa…';

  @override
  String get los_failed => 'Priamu viditeľnosť sa tu nepodarilo vypočítať.';

  @override
  String get los_pickTarget => 'Klepnite na osobu alebo miesto na mape.';

  @override
  String get los_noPosition =>
      'Vaša poloha zatiaľ nie je známa. Klepnite na mapu a začnite odtiaľ.';

  @override
  String get los_nothingInWay => 'Nič neprekáža.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Terén vo vzdialenosti $distance od vás je $height nad čiarou.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Terén vo vzdialenosti $distance od začiatku je $height nad čiarou.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Terén vo vzdialenosti $distance od vás sa priblíži k čiare na $height.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Terén vo vzdialenosti $distance od začiatku sa priblíži k čiare na $height.';
  }

  @override
  String get los_higherHelps => 'Pomôže vyššie miesto alebo vyššia anténa.';

  @override
  String los_noContours(String length) {
    return 'Na $length tejto čiary chýbajú vrstevnice.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Na $length tejto čiary chýbajú vrstevnice ($regions).';
  }

  @override
  String get los_noContoursArea => 'Pre časť tejto oblasti chýbajú vrstevnice.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Pre časť tejto oblasti chýbajú vrstevnice ($regions).';
  }

  @override
  String get los_noHeightData => 'Pre túto oblasť zatiaľ nie sú údaje o výške.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Stiahnuť vrstevnice: $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Pred cestou si tu stiahnite vrstevnice (treba internet).';

  @override
  String get los_spotBelowLowest => 'Pod hladinou mora: výška neznáma.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name je pod hladinou mora: výška neznáma.';
  }

  @override
  String get los_youBelowLowest =>
      'Ste pod hladinou mora: výška neznáma. So zapnutým GPS sa použije nadmorská výška rádia.';

  @override
  String get los_noLinesNear =>
      'Pri tomto konci nie sú vrstevnice: výška neznáma.';

  @override
  String get los_from => 'Od';

  @override
  String get los_to => 'Do';

  @override
  String get los_thisRadio => 'Toto rádio';

  @override
  String get los_me => 'Ja';

  @override
  String los_meAgo(String age) {
    return 'Ja, $age';
  }

  @override
  String get los_meByHand => 'Ja, poloha zadaná ručne';

  @override
  String get los_meNotYetGps => 'Ja, poloha zatiaľ neaktualizovaná z GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Anténa';

  @override
  String get los_handHeld => 'Ručná';

  @override
  String get los_vehicle => 'Vozidlo';

  @override
  String get los_raised => 'Vyvýšená';

  @override
  String get los_raisedTitle => 'Vyvýšená anténa';

  @override
  String get los_raisedLabel => 'Výška nad zemou';

  @override
  String get los_terrainOnly => 'Len terén, podľa vašich vrstevníc.';

  @override
  String los_credits(String credits) {
    return 'Výšky: $credits';
  }

  @override
  String get los_aboutTitle => 'O priamej viditeľnosti';

  @override
  String get los_helpBody =>
      'Odpoveď vychádza len z terénu, prečítaného zo stiahnutých vrstevníc. Nevie nič o stromoch, budovách, ľuďoch, elektrických vedeniach ani iných anténach a vrchol kopca môže byť až o jednu vrstevnicu vyšší, než je nakreslené.\n\n„Voľno“ znamená, že terén neprekáža. Nezaručuje to, že správa prejde. „Na hrane“ znamená, že sa terén priblíži k čiare. „Zakryté“ znamená, že terén prekáža: správa sa ešte môže dostať cez jeden nízky hrebeň, ale nespoliehajte sa na to.\n\nVyskúšajte to v teréne s vlastnými rádiami, skôr než sa na to budete spoliehať.';

  @override
  String los_reachShaded(String distance) {
    return 'Vyfarbené: terén neprekáža spojeniu s ručným rádiom, do $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Časť terénu nemožno vypočítať (pod hladinou mora), preto nie je vyfarbená.';

  @override
  String get los_reachTapHint =>
      'Klepnite na mapu alebo meno a uvidíte priamu viditeľnosť až tam.';

  @override
  String get los_positionGuessed => 'Odhadnutá poloha';

  @override
  String los_positionGuessedVia(String names) {
    return 'Odhadnutá poloha (cez $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Pozrieť ďalej ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Nikto s polohou do $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Vrstevnice pre priamu viditeľnosť';

  @override
  String get contacts_deleteComesBack =>
      'Rádio si tento druh kontaktu ukladá samo, takže sa vráti, keď ho nabudúce začuje.';

  @override
  String get tray_contact => 'Kontakt';

  @override
  String get shareContact_title => 'Zdieľať kontakt';

  @override
  String get shareContact_myContact => 'Môj kontakt';

  @override
  String get regions_title => 'Regióny';

  @override
  String get regions_settingsSubtitle => 'Správy kanála len v jednej oblasti';

  @override
  String get regions_intro =>
      'Región drží správy kanála pri opakovačoch, ktoré obsluhujú jednu oblasť. Opakovač, ktorý región nepozná, správu neodovzdá ďalej, preto používajte názvy, ktoré používajú opakovače vo vašej oblasti.';

  @override
  String get regions_yourRegions => 'Vaše regióny';

  @override
  String get regions_empty =>
      'Zatiaľ žiadne regióny. Pridajte názov, ktorý používajú opakovače vo vašej oblasti.';

  @override
  String get regions_add => 'Pridať región';

  @override
  String get regions_nameLabel => 'Názov regiónu';

  @override
  String get regions_nameHelp =>
      'Na veľkosti písmen záleží: SF a sf sú dva rôzne regióny.';

  @override
  String get regions_nameBadCharacter =>
      'Medzery, bodky, čiarky a väčšina interpunkcie nie sú povolené.';

  @override
  String get regions_nameTooLong => 'Príliš dlhý: najviac 30 bajtov.';

  @override
  String get regions_nameExists => 'Už je vo vašom zozname.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Používa ho $count kanálov',
      many: 'Používa ho $count kanála',
      few: 'Používajú ho $count kanály',
      one: 'Používa ho 1 kanál',
      zero: 'Nepoužíva ho žiadny kanál',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Odstrániť $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanálov používa tento región. Zostanú bez regiónu.',
      many: '$count kanála používa tento región. Zostanú bez regiónu.',
      few: '$count kanály používajú tento región. Zostanú bez regiónu.',
      one: '1 kanál používa tento región. Zostane bez regiónu.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Predvolený región rádia';

  @override
  String get regions_radioDefaultHelp =>
      'Uložený v rádiu. Používajú ho kanály bez vlastného regiónu, priame správy a adverty, z akejkoľvek aplikácie.';

  @override
  String get regions_none => 'Žiadny';

  @override
  String get regions_radioNoAnswer => 'Rádio zmenu neprijalo. Skúste to znova.';

  @override
  String get regions_inQr => 'Región v QR kódoch kanálov';

  @override
  String get regions_inQrSubtitle =>
      'Zapnuté: QR kód kanála nesie jeho región a naskenovaný kód nastaví región, ktorý nesie.';

  @override
  String get regions_unsupported =>
      'Firmvér tohto rádia je pre regióny príliš starý.';

  @override
  String get channelRegion_title => 'Región';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Žiadny (predvolený v rádiu: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Všade (bez regiónu)';

  @override
  String get channelRegion_help =>
      'Správy tohto kanála idú len cez opakovače, ktoré poznajú jeho región.';

  @override
  String get channelRegion_manage => 'Spravovať regióny';

  @override
  String channelRegion_qrLine(String name) {
    return 'Región: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Ktoré regióny tento opakovač odovzdáva';

  @override
  String get repeaterRegions_reading => 'Čítanie regiónov opakovača…';

  @override
  String get repeaterRegions_tooOld =>
      'Firmvér tohto opakovača je príliš starý na správu jeho regiónov tu. Potrebuje 1.15 alebo novší.';

  @override
  String get repeaterRegions_noAnswer =>
      'Opakovač neodpovedal. Skúste to znova.';

  @override
  String get repeaterRegions_noRegion => 'Opakovať správy bez regiónu';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Väčšina posiela bez regiónu. Po vypnutí tento opakovač prestane odovzdávať ich správy.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Prestať opakovať správy bez regiónu?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Nikoho v okolí, kto nepoužíva región, už tento opakovač nebude opakovať.';

  @override
  String get repeaterRegions_turnOff => 'Vypnúť';

  @override
  String get repeaterRegions_own => 'Vlastný región opakovača';

  @override
  String get repeaterRegions_ownHelp =>
      'Používajú ho jeho adverty a aj jeho odpovede, keď nevie, v ktorom regióne prišla požiadavka.';

  @override
  String get repeaterRegions_onRepeater => 'Regióny na tomto opakovači';

  @override
  String get repeaterRegions_empty =>
      'Zatiaľ žiadne regióny. Správa s regiónom sa tu opakuje, až keď sa jej región pridá.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'Zoznam opakovača je dlhý a jeho odpoveď bola orezaná, takže tu môžu chýbať regióny.';

  @override
  String get repeaterRegions_repeated => 'Opakuje sa';

  @override
  String get repeaterRegions_notRepeated => 'Neopakuje sa';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Odstrániť $name z opakovača?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Opakovač má pod týmto regiónom ešte ďalšie regióny. Najprv odstráňte tie.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Opakovač odpovedal: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Z vašich regiónov';

  @override
  String get repeaterRegions_alreadyThere => 'Už je na tomto opakovači.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Zahrnúť región $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Len v blízkosti (bez opakovačov)';

  @override
  String get channelRegion_nearby => 'Len v blízkosti';

  @override
  String get channelRegion_nearbyHelp =>
      'Počujú to len rádiá v dosahu. Odošle sa raz, bez opakovaní.';

  @override
  String get channelRegion_nearbyTrip =>
      'Hlásenia TRAX v tomto kanáli nebudú ostatné rádiá preposielať.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regióny: $names a správy bez regiónu';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regióny: len $names, nie správy bez regiónu';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Žiadne regióny';

  @override
  String get nearbyRegions_nothing =>
      'Neopakuje nič: ani regióny, ani správy bez regiónu';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · pred $ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opakovačov v blízkosti',
      many: '$count opakovača v blízkosti',
      few: '$count opakovače v blízkosti',
      one: '1 opakovač v blízkosti',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier =>
      'Žiadny opakovač v blízkosti ho nenesie';

  @override
  String get regions_heardNearby => 'Počuté od opakovačov v blízkosti';

  @override
  String regions_nearbySpelling(String name) {
    return 'Opakovače v blízkosti ho píšu $name';
  }

  @override
  String get regions_useSpelling => 'Použiť';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Neznámy pre vás (kód $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Odoslané v $region · žiadna stopa, kto to dostal. Opakovače, ktoré nepoznajú $region, to zahodia.';
  }

  @override
  String get myLocation_title => 'Moja poloha';

  @override
  String get myLocation_onlyYou => 'Len vy';

  @override
  String get myLocation_people => 'Ľudia, ktorých ste vybrali, sa môžu opýtať';

  @override
  String get myLocation_everyone =>
      'Každý uložený vo vašom rádiu sa môže opýtať';

  @override
  String get myLocation_adverts => 'Vo vašich inzerátoch';

  @override
  String get myLocation_gpsNoFix => 'GPS zapnuté, zatiaľ bez polohy';

  @override
  String get myLocation_radioGps => 'GPS rádia';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Poloha spred $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Zatiaľ bez polohy.';

  @override
  String get myLocation_offSaves => 'Vypnuté šetrí batériu.';

  @override
  String myLocation_lastFix(String time) {
    return 'Posledná poloha: $time.';
  }

  @override
  String get myLocation_inAdverts => 'V mojich inzerátoch';

  @override
  String get myLocation_advertsHint => 'Každý, kto počuje vaše rádio';

  @override
  String get myLocation_advertsInfo =>
      'Vaše inzeráty nesú vašu polohu každému, kto ich počuje: polohu z GPS, alebo pri vypnutom GPS poslednú určenú polohu či zadanú polohu. Odchádzajú len vtedy, keď nejaký pošlete vy alebo TRAX.';

  @override
  String get myLocation_peopleWho => 'Ľudia, ktorí sa môžu opýtať';

  @override
  String get myLocation_nobody => 'Nikto';

  @override
  String myLocation_allSaved(int count) {
    return 'Všetci uložení vo vašom rádiu ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Namiesto toho vybrať ľudí';

  @override
  String get myLocation_batterySensors => 'Batéria a senzory';

  @override
  String get myLocation_peopleHint =>
      'Môžu sa vášho rádia opýtať, kde je, a na jeho batériu.';

  @override
  String get myLocation_addSomeone => 'Pridať niekoho';

  @override
  String myLocation_search(int count) {
    return 'Hľadať v kontaktoch ($count)';
  }

  @override
  String get myLocation_recent => 'Nedávne správy';

  @override
  String get myLocation_canAsk => 'Môže sa opýtať';

  @override
  String get myLocation_gpsFix => 'Poloha GPS';

  @override
  String get myLocation_fix3d => 'Poloha 3D';

  @override
  String get myLocation_fix2d => 'Poloha 2D';

  @override
  String get myLocation_fixNow => 'Určená';

  @override
  String get myLocation_noFixNow => 'Bez polohy';

  @override
  String get myLocation_satellitesLabel => 'Použité satelity';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satelitov',
      many: '$count satelitu',
      few: '$count satelity',
      one: '1 satelit',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Hľadanie polohy';

  @override
  String myLocation_searching(String time) {
    return 'Hľadá už $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Interval GPS';

  @override
  String myLocation_every(String time) {
    return 'Raz za $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Ďalšia poloha';

  @override
  String myLocation_nextFix(String time) {
    return 'Ďalšia poloha o $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Vypínač GPS';

  @override
  String get myLocation_switchedOff => 'Vypnutý v rádiu';

  @override
  String get myLocation_locateNow => 'Určiť polohu teraz';

  @override
  String get myLocation_locateFailed => 'GPS sa nezobudil';

  @override
  String get iconHelp_title => 'Čo znamenajú ikony';

  @override
  String get iconHelp_tap => 'Klepnutím na ikonu na lište ju otvoríte.';

  @override
  String get iconHelp_radio => 'Rádio';

  @override
  String get iconHelp_battery => 'Batéria rádia';

  @override
  String get iconHelp_batteryText => 'Klepnutím zobrazíte napätie.';

  @override
  String get iconHelp_signal => 'Signál';

  @override
  String get iconHelp_signalText =>
      'Ako dobre vaše rádio počuje najlepší opakovač vo vašom okolí. Klepnutím zobrazíte zoznam.';

  @override
  String get iconHelp_repeaters => 'Počuté opakovače';

  @override
  String get iconHelp_repeatersText => 'Koľko · kód najlepšieho · ako dávno';

  @override
  String get iconHelp_traxOff => 'Režim TRAX vypnutý';

  @override
  String get iconHelp_traxOn => 'Režim TRAX zapnutý';

  @override
  String get iconHelp_traxOnText => 'Vaše rádio je na frekvencii skupiny.';

  @override
  String get iconHelp_who => 'Moja poloha: kto ju vidí';

  @override
  String get iconHelp_people => 'Vami vybraní ľudia';

  @override
  String get iconHelp_peopleText => 'Môžu sa vášho rádia opýtať, kde je.';

  @override
  String get iconHelp_advertsText => 'Každý, kto počuje vaše rádio.';

  @override
  String get iconHelp_gps => 'Moja poloha: GPS rádia';

  @override
  String get iconHelp_filled => 'Vyplnená: GPS zapnuté';

  @override
  String get iconHelp_outline => 'Obrys: GPS vypnuté';

  @override
  String get iconHelp_dashed => 'Prerušovaná: zatiaľ bez polohy z GPS';

  @override
  String get iconHelp_red => 'Červená: bez polohy a niekto ju vidí';

  @override
  String get traxGuide_title => 'Ako funguje TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX zdieľa, kde kto je, len cez vaše rádiá: bez mobilného signálu, bez opakovačov. Povedzme, že idete vpredu, priatelia sú za vami a zajtra sa pridajú ďalší.';

  @override
  String get traxGuide_beforeTitle => 'Pred odchodom';

  @override
  String get traxGuide_before =>
      'Vytvorte súkromný kanál pre výlet. Každý sa k nemu pripojí, pridá si ostatných do kontaktov a raz doň niečo napíše.';

  @override
  String get traxGuide_trailheadTitle => 'Na začiatku trasy';

  @override
  String get traxGuide_trailhead =>
      'Keď má rádio polohu z GPS, klepnite na odtlačok topánky a na „Prepnúť na TRAX“. Vaše rádio prejde na frekvenciu skupiny a ostatní dostanú otázku „Prepnúť aj vás?“.';

  @override
  String get traxGuide_trailTitle => 'Na trase';

  @override
  String get traxGuide_trail =>
      'Každý telefón posiela polohu svojho rádia do kanála výletu každú minútu či dve a z času na čas aj svoju stopu. Tlačidlo s tromi postavami na mape zobrazí všetkých: ako ďaleko, ktorým smerom, kedy ich bolo počuť.';

  @override
  String get traxGuide_behindTitle => 'Priatelia za vami';

  @override
  String get traxGuide_behind =>
      'Každé rádio posiela ďalej správy ostatných, takže ich správy sa cez vás dostanú dopredu. Na mape vás vidia ako vašu ikonu; klepnutie ukáže vašu stopu, po ktorej môžu ísť.';

  @override
  String get traxGuide_quietTitle => 'Niekto mlčí?';

  @override
  String get traxGuide_quiet =>
      'Na karte tejto osoby vidno, kedy ju bolo naposledy počuť. Opýtajte sa jej rádia: odpovie samo, aj pri vypnutom telefóne.';

  @override
  String get traxGuide_joinTitle => 'Pripojenie na druhý deň';

  @override
  String get traxGuide_join =>
      'Pridajte si kanál výletu. V nastaveniach TRAX ho vyberte spolu s koncom výletu a aj „Veľký dosah“, ak ho skupina používa. Potom prepnite. Stopy všetkých za posledné 2 dni prichádzajú postupne.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'V chate výletu klepnite na + a potom na SOS. Skupina dostáva vašu polohu každé 2 minúty, kým to nezrušíte.';

  @override
  String get traxGuide_endTitle => 'Keď sa výlet skončí';

  @override
  String get traxGuide_end =>
      'MeshTrax vás požiada, aby ste TRAX opustili. Kým to neurobíte, bežná sieť mesh vás nepočuje.';

  @override
  String get traxGuide_iconsTitle => 'Ikony';

  @override
  String get traxGuide_member => 'Člen so svojou vybranou ikonou';

  @override
  String get traxGuide_memberText => 'Svoju nájdete v nastaveniach TRAX.';

  @override
  String get traxGuide_old => 'Sivá: poloha GPS môže byť stará';

  @override
  String get traxGuide_you => 'Vy';

  @override
  String get traxGuide_yourTrack => 'Vaša stopa';

  @override
  String get traxGuide_theirTrack => 'Stopa člena, kým je otvorená jeho karta';

  @override
  String get traxGuide_tripChannel => 'Kanál výletu';

  @override
  String get traxGuide_tripChannelText =>
      'Prvý v Chatoch, kým je TRAX zapnutý.';

  @override
  String get traxGuide_dontShowAgain => 'Už nezobrazovať';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importovať';

  @override
  String get trex_importing => 'Importuje sa…';

  @override
  String get trex_empty => 'Zatiaľ žiadne TREX';

  @override
  String get trex_emptyHint =>
      'Importujte súbory GPX alebo ich zip, aby ste ich videli na mape a mohli ich sledovať.';

  @override
  String get trex_search => 'Hľadať TREX';

  @override
  String get trex_sort => 'Zoradiť';

  @override
  String get trex_sortNearMe => 'Najbližšie';

  @override
  String get trex_sortName => 'Názov';

  @override
  String get trex_sortNewest => 'Najnovšie';

  @override
  String get trex_sortLength => 'Dĺžka';

  @override
  String trex_importAdded(int count) {
    return 'Importované TREX: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Už v TREX: $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obnovených $count fotiek',
      many: 'Obnovené $count fotky',
      few: 'Obnovené $count fotky',
      one: 'Obnovená 1 fotka',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotiek sa nedalo prečítať',
      many: '$count fotky sa nedalo prečítať',
      few: '$count fotky sa nedali prečítať',
      one: '1 fotka sa nedala prečítať',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count súborov bez čiary',
      many: '$count súboru bez čiary',
      few: '$count súbory bez čiary',
      one: '1 súbor bez čiary',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count súborov sa nedalo prečítať',
      many: '$count súboru sa nedalo prečítať',
      few: '$count súbory sa nedali prečítať',
      one: '1 súbor sa nedal prečítať',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Nie je čo importovať';

  @override
  String trex_away(String distance) {
    return '$distance odtiaľto';
  }

  @override
  String trex_climbFact(String height) {
    return 'stúpanie $height';
  }

  @override
  String get trex_descent => 'Klesanie';

  @override
  String trex_atLeast(String value) {
    return 'aspoň $value';
  }

  @override
  String get trex_noContours =>
      'Bez výšok: pre túto oblasť nie sú stiahnuté vrstevnice.';

  @override
  String get trex_downloadContours => 'Stiahnuť vrstevnice';

  @override
  String get trex_workingOutHeights => 'Počítajú sa výšky…';

  @override
  String get trex_caveat =>
      'MeshTrax nevie o uzávierkach, vymytých cestách ani o tom, ktoré poľné cesty vyžadujú 4x4.';

  @override
  String get trex_waypoints => 'Trasové body';

  @override
  String trex_offLine(String distance) {
    return '$distance mimo TREX';
  }

  @override
  String get trex_follow => 'Sledovať';

  @override
  String get trex_stopFollowing => 'Prestať sledovať';

  @override
  String get trex_exportGpx => 'Exportovať GPX';

  @override
  String get trex_showOnMap => 'Zobraziť na mape';

  @override
  String get trex_rename => 'Premenovať';

  @override
  String get trex_colour => 'Farba';

  @override
  String get trex_select => 'Vybrať';

  @override
  String trex_selected(int count) {
    return 'Vybrané: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odstrániť $count TREX?',
      one: 'Odstrániť tento TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Nedá sa to vrátiť späť.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odstráni sa aj $count fotiek. Nedá sa to vrátiť späť.',
      many: 'Odstráni sa aj $count fotky. Nedá sa to vrátiť späť.',
      few: 'Odstránia sa aj $count fotky. Nedá sa to vrátiť späť.',
      one: 'Odstráni sa aj jeho fotka. Nedá sa to vrátiť späť.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Neexportované';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Sledovať od konca';

  @override
  String get trex_turnAround => 'Otočiť smer';

  @override
  String get trex_waitingForPosition =>
      'Čaká sa na polohu z GPS vášho rádia. Potrebuje voľný výhľad na oblohu.';

  @override
  String get trex_offWarning => 'Upozorniť pri odchýlení od TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Tón, vibrácia a upozornenie, keď ste 30 s ďalej ako $distance od neho';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Späť na trase: $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Pre $distance tohto TREX nie je stiahnutá mapa';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Pre $distance tohto TREX nie sú vrstevnice';
  }

  @override
  String get trex_download => 'Stiahnuť';

  @override
  String get trex_saveMyTrack => 'Uložiť moju stopu ako TREX';

  @override
  String get trex_saveTrackTitle => 'Uložiť vašu stopu ako TREX?';

  @override
  String get trex_saveTrackText =>
      'Čiara za vami, aby ste po nej mohli ísť znova alebo ju zdieľať. Prerušenia v nej zostanú medzerami.';

  @override
  String get trex_sinceTrax => 'Od zapnutia režimu TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Posledných $hours hodín',
      many: 'Posledných $hours hodiny',
      few: 'Posledné $hours hodiny',
      one: 'Posledná hodina',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Celá, posledných $hours hodín';
  }

  @override
  String get trex_noTrackYet => 'Zatiaľ niet stopy na uloženie';

  @override
  String trex_trackName(String when) {
    return 'Stopa $when';
  }

  @override
  String get trex_alreadyKept => 'Už je v TREX';

  @override
  String trex_savedAs(String name) {
    return 'Uložené ako $name';
  }

  @override
  String get trex_open => 'Otvoriť';

  @override
  String get trex_fromTrax => 'Z vašej stopy TRAX';

  @override
  String get trex_edit => 'Upraviť';

  @override
  String get trex_editTitle => 'Upraviť TREX';

  @override
  String get trex_undo => 'Späť';

  @override
  String get trex_redo => 'Znova';

  @override
  String get trex_editHint =>
      'Klepnutím na bod ho zmeníte, klepnutím na čiaru pridáte nový, dlhým stlačením pridáte trasový bod.';

  @override
  String get trex_pointHint => 'Klepnite na mapu, kam sa má bod presunúť.';

  @override
  String get trex_startHere => 'Začiatok tu';

  @override
  String get trex_endHere => 'Koniec tu';

  @override
  String get trex_splitHere => 'Rozdeliť tu';

  @override
  String get trex_deletePoint => 'Odstrániť bod';

  @override
  String get trex_keepTwoPoints => 'Čiara potrebuje dva body';

  @override
  String trex_splitTitle(String name) {
    return 'Rozdeliť $name tu?';
  }

  @override
  String get trex_splitText =>
      'Časť za týmto bodom sa stane samostatným TREX. Vaše doterajšie zmeny sa pritom uložia a potom ich už nebude možné vrátiť späť.';

  @override
  String get trex_split => 'Rozdeliť';

  @override
  String trex_splitPartName(String name) {
    return '$name, časť 2';
  }

  @override
  String get trex_splitDone => 'Rozdelené na dva';

  @override
  String get trex_join => 'Pripojiť iný TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Pripojiť $name na koniec?';
  }

  @override
  String get trex_joinStraight => 'S rovným úsekom medzi nimi';

  @override
  String get trex_joinGap => 'S medzerou medzi nimi';

  @override
  String get trex_joinButton => 'Pripojiť';

  @override
  String get trex_waypoint => 'Trasový bod';

  @override
  String get trex_waypointName => 'Názov';

  @override
  String get trex_waypointNote => 'Poznámka';

  @override
  String get trex_change => 'Zmeniť';

  @override
  String get trex_move => 'Presunúť';

  @override
  String get trex_waypointMoveHint =>
      'Klepnite na mapu, kam patrí trasový bod.';

  @override
  String get trex_leaveTitle => 'Odísť bez uloženia?';

  @override
  String trex_leaveText(String name) {
    return 'Zmeny v $name sa stratia.';
  }

  @override
  String get trex_keepEditing => 'Upravovať ďalej';

  @override
  String get trex_leave => 'Odísť';

  @override
  String get trex_new => 'Nový TREX';

  @override
  String get trex_newTitle => 'Nový TREX';

  @override
  String get trex_newName => 'Nový TREX';

  @override
  String get trex_nameTitle => 'Pomenujte tento TREX';

  @override
  String get trex_noRouteHere => 'Tu nevedie žiadna cesta: rovný úsek';

  @override
  String get trex_findingWay => 'Hľadá sa cesta…';

  @override
  String get trex_buildFirstHint => 'Klepnite na mapu tam, kde začína.';

  @override
  String get trex_buildNextHint => 'Klepnite na mapu pre ďalší bod.';

  @override
  String get trex_noRoutingData =>
      'Nie sú stiahnuté údaje na plánovanie trás, preto sú úseky rovné.';

  @override
  String trex_offPaths(String distance) {
    return '$distance mimo ciest';
  }

  @override
  String get trex_straight => 'Rovno';

  @override
  String get trex_backToStart => 'Späť na začiatok';

  @override
  String get trex_returnSameWay => 'Späť tou istou cestou';

  @override
  String get trex_saveFailed => 'TREX sa nepodarilo uložiť. Skúste to znova.';

  @override
  String trex_redoLastAs(String type) {
    return 'Posledný úsek znova: $type';
  }

  @override
  String get trex_leaveNewText => 'Tento nový TREX sa stratí.';

  @override
  String get trex_saveRoute => 'Uložiť ako TREX';

  @override
  String trex_routeName(String destination) {
    return 'Cieľ: $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Tlačidlami nižšie zvolíte, ako sa tam dostane.';

  @override
  String get trex_share => 'Zdieľať';

  @override
  String get trex_shareOn => 'Zdieľať v kanáli';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Zdieľať $name v $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paketov',
      many: '$packets paketu',
      few: '$packets pakety',
      one: '1 paket',
    );
    return '$_temp0, asi ako fotka. Každý v kanáli, kto má MeshTrax, si ho môže uložiť. Jeho poznámky a fotky zostanú v tomto telefóne.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel je kanál s hashtagom: ktokoľvek, kto pozná jeho názov, si môže prečítať túto trasu aj s jej začiatkom, cieľom a trasovými bodmi. Zobrazuje ju len MeshTrax, takže väčšina ľudí ju tam neuvidí, ale každý opakovač ju celú odošle znova.';
  }

  @override
  String get trex_noChannel =>
      'TREX sa posielajú v súkromných kanáloch a v kanáloch s hashtagom. Pridajte si taký kanál a zdieľajte.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Posledných $count trasových bodov sa nezmestí, preto sa nepošlú.',
      many: 'Posledného $count trasového bodu sa nezmestí, preto sa nepošle.',
      few: 'Posledné $count trasové body sa nezmestia, preto sa nepošlú.',
      one: 'Posledný trasový bod sa nezmestí, preto sa nepošle.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Na zdieľanie pripojte rádio';

  @override
  String get trex_radioTooOld =>
      'Firmvér tohto rádia je príliš starý na zdieľanie TREX. Potrebuje verziu 1.15 alebo novšiu.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Paket $packet z $packets';
  }

  @override
  String get trex_notSent => 'Neodoslané';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trasových bodov',
      many: '$count trasového bodu',
      few: '$count trasové body',
      one: '1 trasový bod',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Od $name';
  }

  @override
  String get trex_saved => 'Uložené';

  @override
  String get trex_cantRead => 'Tento TREX sa nedá prečítať';

  @override
  String get trex_waitTitle => 'Počkajte so zdieľaním';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Počkajte $minutes minút',
      many: 'Počkajte $minutes minúty',
      few: 'Počkajte $minutes minúty',
      one: 'Počkajte minútu',
    );
    return '$_temp0: na frekvenciách MeshCore sa fotky a TREX posielané cez opakovače delia o éter.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX od $name: $have z $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance pred vami na TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance za vami na TREX';
  }

  @override
  String get trex_withYou => 'S vami na TREX';

  @override
  String get trex_gpsOff =>
      'GPS vášho rádia je vypnuté, preto nie je vidieť postup';

  @override
  String get trex_notConnectedFollow => 'Na sledovanie pripojte rádio';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Rádio nepripojené · posledná poloha: $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Posledná poloha: $time';
  }

  @override
  String trex_toGo(String distance) {
    return '$distance do cieľa';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance za vami';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$name o $distance';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Smer: $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Mimo TREX: $distance od $name. Smer: $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Sledovanie ukončené: $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Sledujete opačným smerom: $name';
  }

  @override
  String trex_followingName(String name) {
    return 'Sledujete: $name';
  }

  @override
  String get trex_whatIs => 'TRAX sú stopy za vami. TREX sú trasy pred vami.';

  @override
  String get trexGuide_title => 'Ako funguje TREX';

  @override
  String get trexGuide_lead =>
      'TRAX sú stopy, ktoré ľudia nechávajú za sebou. TREX sú trasy, po ktorých idú: čiara na mape, jej trasové body a výšky.';

  @override
  String get trexGuide_getTitle => 'Ako ho získať';

  @override
  String get trexGuide_get =>
      'Importujte súbory GPX alebo ich zip, uložte svoju stopu TRAX, zostavte ho bod po bode cez „Nový TREX“ alebo uložte TREX, ktorý zdieľal priateľ v chate.';

  @override
  String get trexGuide_followTitle => 'Sledovanie';

  @override
  String get trexGuide_follow =>
      'Klepnite na TREX a potom na „Sledovať“. Lišta nad mapou ukazuje, koľko zostáva, a ďalší trasový bod. „Sledovať od konca“ vás vedie opačným smerom.';

  @override
  String get trexGuide_offTitle => 'Mimo TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Keď ste 30 s ďalej ako $distance od neho, telefón vás upozorní a povie, ktorým smerom je. Riadi sa GPS vášho rádia: pri vypnutom GPS alebo starej polohe to lišta povie a neupozorňuje.';
  }

  @override
  String get trexGuide_straightTitle => 'Prerušované úseky';

  @override
  String get trexGuide_straight =>
      'Prerušovaný úsek vedie rovno, mimo ciest: cez suché koryto, duny alebo otvorený terén. Nič nehovorí, že sa tadiaľ dá prejsť.';

  @override
  String get trexGuide_heightsTitle => 'Výšky';

  @override
  String get trexGuide_shareOn =>
      '„Zdieľať“ pošle TREX cez rádio v súkromnom kanáli alebo v kanáli s hashtagom, v niekoľkých paketoch, tempom fotky. V kanáli s hashtagom si trasu môže prečítať ktokoľvek, kto pozná jeho názov.';

  @override
  String get trexGuide_heights =>
      'Stúpanie a výškový profil pochádzajú z vašich stiahnutých vrstevníc, nie zo súboru, takže každý TREX sa meria rovnako.';

  @override
  String get trexGuide_shareTitle => 'Zdieľanie';

  @override
  String get trexGuide_photosTitle => 'Fotky';

  @override
  String get trexGuide_photos =>
      'Fotky pridáte k TREX z jeho karty, umiestnené tam, kde vznikli. Fotka odfotená v MeshTrax sa uloží aj do fotiek v telefóne. Do záloh sa nedostanú: export GPX s fotkami ich uchová spolu s TREX.';

  @override
  String get trex_sendAgain => 'Poslať znova';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX od $name neprišiel celý ($have z $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Zdieľať TREX';

  @override
  String get trex_openTrex => 'Otvoriť TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$name: $distance po trase';
  }

  @override
  String get trex_selectAll => 'Vybrať všetko';

  @override
  String trex_importCouldntRead(String names) {
    return 'Nepodarilo sa prečítať: $names';
  }

  @override
  String get trex_symbolPlace => 'Miesto';

  @override
  String get trex_symbolFlag => 'Vlajka';

  @override
  String get trex_symbolCamp => 'Tábor';

  @override
  String get trex_symbolWater => 'Voda';

  @override
  String get trex_symbolLodge => 'Chata alebo útulňa';

  @override
  String get trex_symbolMine => 'Baňa';

  @override
  String get trex_symbolInfo => 'Informácie';

  @override
  String get trex_colourPurple => 'Fialová';

  @override
  String get trex_colourPink => 'Ružová';

  @override
  String get trex_colourTeal => 'Modrozelená';

  @override
  String get trex_colourBrown => 'Hnedá';

  @override
  String get trex_colourOlive => 'Olivová';

  @override
  String get trex_colourIndigo => 'Indigová';

  @override
  String get trex_photos => 'Fotky';

  @override
  String get trex_addPhoto => 'Pridať fotku';

  @override
  String get trex_photoUntitled => 'Fotka';

  @override
  String get trex_openPhoto => 'Otvoriť fotku';

  @override
  String get trex_takePhoto => 'Odfotiť';

  @override
  String get trex_fromPhotos => 'Z vašich fotiek';

  @override
  String get trex_placePhotoTitle => 'Kde bola odfotená?';

  @override
  String get trex_placeTaken => 'Z údajov fotky';

  @override
  String get trex_placeHere => 'Kde som';

  @override
  String get trex_placeOnMap => 'Vybrať na mape';

  @override
  String trex_alongTrex(String distance) {
    return '$distance po TREX';
  }

  @override
  String get trex_photoCaption => 'Popis';

  @override
  String get trex_add => 'Pridať';

  @override
  String get trex_next => 'Ďalej';

  @override
  String get trex_photoBackupHint =>
      'Fotky sa nezálohujú: uchová ich export GPX s fotkami.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Pridané $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance po trase';
  }

  @override
  String get trex_photoAdded => 'Fotka pridaná';

  @override
  String get trex_photoAddedSaved =>
      'Fotka pridaná a uložená aj vo fotkách telefónu';

  @override
  String get trex_photoNotKept => 'Fotku sa nepodarilo uložiť';

  @override
  String get trex_photoMissing => 'Fotka nie je v tomto telefóne';

  @override
  String get trex_photoMissingHint =>
      'Fotky sa nezálohujú. Uchová ich export GPX s fotkami.';

  @override
  String get trex_photoBringBack =>
      'Ak ju chcete obnoviť, importujte zip z exportu GPX s fotkami.';

  @override
  String get trex_coverSet => 'Nastaviť ako titulnú';

  @override
  String get trex_coverIs => 'Titulná fotka';

  @override
  String get trex_movePhoto => 'Presunúť';

  @override
  String get trex_deletePhotoTitle => 'Odstrániť túto fotku?';

  @override
  String get trex_deletePhotoBody => 'Zmizne z TREX aj z tohto telefónu.';

  @override
  String get trex_placePickHint =>
      'Klepnite na mapu tam, kde bola fotka odfotená.';

  @override
  String get trex_placeHereButton => 'Umiestniť sem';

  @override
  String get trex_exportGpxOnly => 'Len GPX';

  @override
  String get trex_exportWithPhotos => 'GPX s fotkami';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$name: $distance po trase · pridané $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Kontrolovať u pozorovateľov v regióne $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Pýta sa pozorovateľov, či bolo počuť každé odoslanie tu';

  @override
  String get channelRegion_observersOff =>
      'Bez kontroly u pozorovateľov a bez ďalšieho odoslania, keď správu počul len jeden opakovač';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Žiadny pozorovateľ tu nepočul posledné odoslania ($count). Ďalší pokus: $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Náhľady YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Zobrazí obrázok pre odkazy na YouTube v chatoch, stiahnutý z YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Automaticky prehrávať GIFy';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Vypnuté: GIF zobrazuje prvý obrázok, kým naň neklepnete';

  @override
  String get alert_warning => 'Meteorologická výstraha';

  @override
  String get alert_watch => 'Predbežná výstraha';

  @override
  String get alert_advisory => 'Meteorologické upozornenie';

  @override
  String get alert_statement => 'Meteorologická informácia';

  @override
  String get alert_general => 'Výstraha';

  @override
  String alert_updated(String time) {
    return 'Aktualizované $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Zrušené $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Zrušenie od $name, neoverené';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Aktualizácia od $name, neoverená';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Od $source · preposlané';
  }

  @override
  String get alert_relayed => 'Preposlaná výstraha';

  @override
  String get weather_report => 'Počasie';

  @override
  String weather_forecast(String period) {
    return 'Predpoveď · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'jasno',
      'sunny': 'slnečno',
      'fair': 'takmer jasno',
      'partly': 'polooblačno',
      'cloudy': 'oblačno',
      'overcast': 'zamračené',
      'fog': 'hmla',
      'frz_fog': 'mrznúca hmla',
      'mist': 'dymno',
      'haze': 'zákal',
      'smoke': 'dym',
      'dust': 'prach',
      'sand': 'piesok',
      'ash': 'popol',
      'drizzle': 'mrholenie',
      'rain': 'dážď',
      'showers': 'prehánky',
      'tstorm': 'búrka',
      'snow': 'sneženie',
      'blsnow': 'zvírený sneh',
      'sleet': 'dážď so snehom',
      'frz_rain': 'mrznúci dážď',
      'hail': 'krupobitie',
      'wind': 'vietor',
      'funnel': 'lievikovitý oblak',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky slabej intenzity';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky silnej intenzity';
  }

  @override
  String get weather_skyLabel => 'Obloha';

  @override
  String get weather_temperature => 'Teplota';

  @override
  String weather_feelsLike(String value) {
    return 'Pocitovo $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Rosný bod $value';
  }

  @override
  String weather_high(String value) {
    return 'Najvyššia $value';
  }

  @override
  String weather_low(String value) {
    return 'Najnižšia $value';
  }

  @override
  String weather_sea(String value) {
    return 'More $value';
  }

  @override
  String get weather_humidity => 'Vlhkosť';

  @override
  String get weather_wind => 'Vietor';

  @override
  String weather_gusts(String speed) {
    return 'nárazy $speed';
  }

  @override
  String get weather_pressure => 'Tlak';

  @override
  String get weather_visibility => 'Viditeľnosť';

  @override
  String get weather_cloud => 'Oblačnosť';

  @override
  String get weather_rain => 'Dážď';

  @override
  String get weather_snow => 'Sneh';

  @override
  String get weather_rainChance => 'Pravdepodobnosť dažďa alebo snehu';

  @override
  String get weather_uv => 'UV index';

  @override
  String get weather_airQuality => 'Kvalita ovzdušia';

  @override
  String get weather_lightning => 'Najbližší blesk za posledných 15 minút';

  @override
  String get weather_waves => 'Vlny';

  @override
  String get weather_tide => 'Príliv a odliv';

  @override
  String get weather_river => 'Hladina rieky / povodňová hladina';

  @override
  String get weather_space => 'Kozmické počasie';

  @override
  String get weather_sun => 'Východ a západ slnka';

  @override
  String get weather_station => 'Stanica';

  @override
  String get weather_alertInForce => 'Platná výstraha';

  @override
  String get tray_voice => 'Hlasová správa';

  @override
  String get voice_settingsTitle => 'Hlasové správy';

  @override
  String voice_enableHint(String size) {
    return 'Nahrávajte, posielajte a prehrávajte hlasové správy cez rádio. Vyžaduje hlasový model ($size) v tomto telefóne.';
  }

  @override
  String get voice_modelTitle => 'Hlasový model';

  @override
  String voice_modelNeeded(String size) {
    return 'Potrebný na nahrávanie a prehrávanie hlasových správ: $size';
  }

  @override
  String get voice_downloadModel => 'Stiahnuť hlasový model';

  @override
  String get voice_deleteModel => 'Odstrániť hlasový model';

  @override
  String get voice_deleteModelTitle => 'Odstrániť hlasový model?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Hlasové správy nebude možné nahrávať ani prehrávať, kým ho znova nestiahnete ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Hlasový model ($index z $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licencia hlasového modelu ($index z $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licencie';
  }

  @override
  String get voice_licencesTitle => 'Licencie hlasového modelu';

  @override
  String get voice_licencesIntro =>
      'Hlasové správy sa kódujú pomocou Mimi od Kyutai (CC BY 4.0) a RNNoise od Xiph (BSD-3-Clause) z nich odstraňuje šum v pozadí. Toto sú oznámenia a licencie, ktoré k nim patria.';

  @override
  String get voice_licencesMissing =>
      'Texty licencií sa stiahnu spolu s hlasovým modelom.';

  @override
  String get voice_noiseFilter => 'Filter šumu';

  @override
  String get voice_noiseFilterHint =>
      'Pred odoslaním správy odstráni šum v pozadí';

  @override
  String get voice_quality => 'Kvalita zvuku';

  @override
  String get voice_qualityLow => 'Nízka';

  @override
  String get voice_qualityMedium => 'Stredná';

  @override
  String get voice_qualityHigh => 'Vysoká';

  @override
  String get voice_qualityDrops =>
      'Dlhšia správa prejde na nižšiu kvalitu, aby sa zmestila';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Asi $seconds s reči v každom pakete';
  }

  @override
  String get voice_title => 'Hlasová správa';

  @override
  String get voice_cantRead => 'Táto hlasová správa sa nedá prečítať';

  @override
  String get voice_newer =>
      'Táto hlasová správa vyžaduje novšiu verziu MeshTrax';

  @override
  String get voice_playOnPhone => 'Prehrajte si ju v telefóne';

  @override
  String get voice_getVoice => 'Zapnúť hlasové správy';

  @override
  String voice_getVoiceHint(String size) {
    return 'Na jej prehratie potrebuje tento telefón hlasový model: $size.';
  }

  @override
  String get voice_offHint => 'Hlasové správy sú v tomto telefóne vypnuté.';

  @override
  String get voice_getVoiceTitle => 'Zapnúť hlasové správy?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax stiahne hlasový model, $size, aby mohol nahrávať a prehrávať hlasové správy. Nechajte MeshTrax otvorený, kým sa sťahovanie nedokončí; priebeh je vidno aj v Nastaveniach aplikácie, v časti Správy, Hlasové správy.';
  }

  @override
  String get voice_play => 'Prehrať';

  @override
  String get voice_stop => 'Zastaviť';

  @override
  String get voice_preparing => 'Pripravuje sa…';

  @override
  String voice_partial(int have, int count) {
    return '$have z $count paketov';
  }

  @override
  String get voice_noMemory =>
      'Nie je dosť voľnej pamäte. Zatvorte iné aplikácie a skúste to znova.';

  @override
  String get voice_playFailed => 'Nepodarilo sa ju prehrať';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Hlasová správa od $name: $have z $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Hlasová správa od $name neprišla celá ($have z $count)';
  }

  @override
  String get voice_playWhatCame => 'Prehrať, čo prišlo';

  @override
  String get voice_notConnected =>
      'Na odoslanie hlasovej správy pripojte rádio';

  @override
  String get voice_radioTooOld =>
      'Firmvér tohto rádia je príliš starý na posielanie hlasových správ. Potrebuje verziu 1.15 alebo novšiu.';

  @override
  String get voice_waitTitle => 'Počkajte s odoslaním';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Počkajte $minutes minút',
      many: 'Počkajte $minutes minúty',
      few: 'Počkajte $minutes minúty',
      one: 'Počkajte minútu',
    );
    return '$_temp0: na frekvenciách MeshCore sa fotky, TREX a hlasové správy posielané cez opakovače delia o éter.';
  }

  @override
  String get voice_starting => 'Pripravuje sa…';

  @override
  String get voice_recording => 'Nahrávanie';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · zostáva asi $left';
  }

  @override
  String get voice_recordHint =>
      'Pauzy sa skracujú. Keď je správa plná, nahrávanie sa zastaví samo.';

  @override
  String get voice_finishing => 'Dokončuje sa…';

  @override
  String get voice_full => 'Správa je plná';

  @override
  String voice_droppedTo(String quality) {
    return '$quality kvalita, aby sa zmestila';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paketoch',
      many: '$packets paketu',
      few: '$packets paketoch',
      one: '1 pakete',
    );
    return '$length v $_temp0 + opravný paket';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Potom fotky, TREX a hlasové správy posielané cez opakovače čakajú $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return 'Kanál $channel je otvorený: ktokoľvek, kto sa k nemu pripojí, to môže počuť.';
  }

  @override
  String get voice_send => 'Odoslať';

  @override
  String get voice_listen => 'Vypočuť';

  @override
  String get voice_again => 'Nahrať znova';

  @override
  String get voice_nothingHeard => 'Nezachytila sa žiadna reč';

  @override
  String get voice_noMicrophone =>
      'MeshTrax nemôže používať mikrofón. Povoľte to v nastaveniach telefónu.';

  @override
  String get voice_failed => 'Nahrávanie sa zastavilo';

  @override
  String get repair_settingsTitle => 'Pomáhať ostatným získať zvyšok';

  @override
  String get repair_settingsHint =>
      'Keď niekomu chýba časť fotky, hlasovej správy alebo TREX, ktoré máte, váš telefón mu ju môže poslať. Ako prvý posiela telefón najbližšie k tej osobe.';

  @override
  String get repair_offerTitle => 'Pomáhať ostatným získať zvyšok?';

  @override
  String repair_offerBody(String channel) {
    return 'Fotky, hlasové správy a TREX putujú cez sieť po malých kúskoch. Niekedy sa kúsok stratí a ten, komu chýba, ťukne na Vyžiadať zvyšok.\n\nNiekto v $channel práve o to požiadal a váš telefón má kúsky, ktoré mu chýbajú.\n\nZapnite to a váš telefón mu bude môcť tieto kúsky poslať. Ako prvý posiela telefón najbližšie k tej osobe, takže zvyčajne posiela len jeden.\n\nObčas to zaberie trochu vysielacieho času vášho rádia. Kedykoľvek to môžete zmeniť v Nastaveniach.';
  }

  @override
  String get repair_notNow => 'Teraz nie';

  @override
  String get repair_turnOn => 'Zapnúť';

  @override
  String keyClash_strip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontaktov v rádiu má rovnaký začiatok kľúča',
      many: '$count kontaktu v rádiu má rovnaký začiatok kľúča',
      few: '$count kontakty v rádiu majú rovnaký začiatok kľúča',
    );
    return '$_temp0';
  }

  @override
  String get keyClash_title => 'Konflikt kľúčov v rádiu';

  @override
  String get keyClash_risk =>
      'Štandardné DM môžu ísť nesprávnemu kontaktu alebo sa zobraziť v nesprávnom chate';

  @override
  String keyClash_messaged(String when) {
    return 'Naposledy ste písali: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Nikdy ste nepísali';

  @override
  String get keyClash_removeOthers => 'Odstrániť ostatné z rádia';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Odstrániť $names z rádia? Vaše chaty s nimi sa tiež vymažú.';
  }

  @override
  String keyClash_with(String names) {
    return 'Konflikt kľúča s $names';
  }

  @override
  String get gif_cantLoad => 'GIF sa nedá načítať\nKlepnutím to skúste znova';

  @override
  String get gif_tapToLoad => 'Klepnutím načítate GIF';

  @override
  String get contacts_clockCorrected =>
      'Hodiny odosielateľa idú nesprávne — zobrazuje sa čas prijatia';

  @override
  String get appSettings_privacy => 'Súkromie';

  @override
  String get appSettings_termsOfUse => 'Podmienky používania';

  @override
  String get appSettings_noBlocked =>
      'Žiadni zablokovaní používatelia. Podržte správu, ak chcete odosielateľa zablokovať alebo nahlásiť.';

  @override
  String get appSettings_blockedContact => 'Zablokovaný kontakt';

  @override
  String get appSettings_blockedChannelSender =>
      'Zablokovaný odosielateľ v kanáli';

  @override
  String get appSettings_unblock => 'Odblokovať';

  @override
  String get appSettings_connection => 'Pripojenie';

  @override
  String get appSettings_autoConnect => 'Automaticky pripojiť pri spustení';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Po otvorení aplikácie sa automaticky pripojí k poslednému zariadeniu Bluetooth. Ak chcete vybrať iné zariadenie, odpojte sa v ponuke.';

  @override
  String get appSettings_autoFavorite =>
      'Automaticky pridať k obľúbeným pri chate';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Pri začatí chatu automaticky označí kontakt ako obľúbený. Rádio môže prepísať kontakt, ktorý nie je obľúbený, preto odporúčame nechať to zapnuté.';

  @override
  String get appSettings_autoFavoriteOn => 'Automatické obľúbené zapnuté';

  @override
  String get appSettings_autoFavoriteOff => 'Automatické obľúbené vypnuté';

  @override
  String get appSettings_inlineGifs => 'GIFy v chate';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Zobrazí odkazy Giphy v chate ako animované GIFy';

  @override
  String get appSettings_gifsAsLinks => 'Posielať GIFy ako odkazy';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Namiesto kódu g: pošle https odkaz na Giphy. Ľudia s aplikáciami, ktoré kódy g: nevedia prečítať, si GIF pozrú klepnutím na odkaz.';

  @override
  String get signal_wait => 'Čakajte';

  @override
  String notification_reacted(String emoji) {
    return 'Reakcia: $emoji';
  }

  @override
  String get notification_sentGif => 'Poslal(a) GIF';

  @override
  String get notification_sentDrawing => 'Poslal(a) kresbu';

  @override
  String get background_title => 'MeshTrax beží';

  @override
  String get background_text => 'Udržiava rádio pripojené';

  @override
  String get background_channelName => 'MeshTrax na pozadí';

  @override
  String get background_channelDescription =>
      'Udržiava MeshTrax v chode na pozadí.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Odstráni objavené kontakty z tohto zariadenia.';

  @override
  String get discoveredContacts_includeRepeaters => 'Vrátane opakovačov';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Staršie ako $days dní',
      few: 'Staršie ako $days dni',
      one: 'Staršie ako 1 deň',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Objavené kontakty staršie ako $days dní boli zmazané.',
      few: 'Objavené kontakty staršie ako $days dni boli zmazané.',
      one: 'Objavené kontakty staršie ako 1 deň boli zmazané.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Všetky objavené kontakty';

  @override
  String get discoveredContacts_deletedAll =>
      'Všetky objavené kontakty boli zmazané.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: 'Zlyhalo $failed z $total: $first',
      few: 'Zlyhali $failed z $total: $first',
      one: 'Zlyhala 1 z $total: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Opakuje sa ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'cez $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Neznámy [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'napr. ab12';

  @override
  String get common_unknown => 'Neznámy';

  @override
  String get backup_abortedNotConnected =>
      'Záloha prerušená: rádio nie je pripojené';

  @override
  String backup_abortedTimeout(String step) {
    return 'Záloha prerušená: $step sa nedokončila včas';
  }

  @override
  String get backup_stepChannelSync => 'synchronizácia kanálov';

  @override
  String get backup_stepContactSync => 'synchronizácia kontaktov';

  @override
  String get backup_stepFullContactSync => 'úplná synchronizácia kontaktov';

  @override
  String get restore_identityNotAccepted => 'Kľúč identity rádia nebol prijatý';

  @override
  String restore_notAccepted(String what) {
    return 'Neprijaté: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'Príkaz „$command“ nebol prijatý';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Na príkaz „$command“ neprišla odpoveď';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Kanál „$name“ nebol prijatý';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Slot kanála $slot nebol prijatý';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Slot kanála $slot nebol vyprázdnený';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Kontakt „$name“ nebol prijatý';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Rádio včas nepotvrdilo obnovenú identitu';

  @override
  String get restore_contactsStillSyncing =>
      'Zoznam kontaktov sa ešte synchronizoval, keď sa obnova skončila';

  @override
  String channelHealth_noName(int slot) {
    return 'Slot $slot má kľúč, ale nemá názov.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Duplicitný kanál: sloty $slots majú rovnaký kľúč ($name). Odstráňte nadbytočný slot.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Kanály $names majú rovnaký vysielací hash — doručovanie funguje, ale dekódovanie je pomalšie a pre odpočúvajúcich vyzerá prevádzka rovnako.';
  }

  @override
  String get restore_whyNotInBackup => 'nie je v zálohe';

  @override
  String get restore_whyUnsupported => 'firmvér tohto rádia to nepodporuje';

  @override
  String get restore_whyOnOffOnly =>
      'toto rádio ho vie iba zapnúť alebo vypnúť a záloha povoľuje niektoré typy, iné nie';

  @override
  String get restore_whyNoWifi => 'toto rádio nemá WiFi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Opakovanie klientom bolo vypnuté: uložená frekvencia opakovanie nepovoľuje';

  @override
  String get restore_wifiPasswordNote =>
      'Heslo WiFi (zálohy ho nikdy neuchovávajú: zadajte ho v nastaveniach WiFi a potom reštartujte rádio)';

  @override
  String get restore_labelRadioSettings => 'Nastavenia rádia';

  @override
  String get restore_labelTxPower => 'Vysielací výkon';

  @override
  String get restore_labelPathHashSize => 'Veľkosť hashu cesty';

  @override
  String get restore_labelTelemetryAdvert => 'Nastavenia telemetrie a oznámení';

  @override
  String get restore_labelAutoAddSettings =>
      'Nastavenia automatického pridávania kontaktov';

  @override
  String get restore_labelFloodScope => 'Predvolený región záplavových paketov';

  @override
  String get restore_labelTuning => 'Nastavenia ladenia';

  @override
  String restore_labelSetting(String key) {
    return 'Nastavenie $key';
  }

  @override
  String get restore_labelClientRepeat => 'Opakovanie klientom';

  @override
  String get restore_labelTelemetrySharing => 'Zdieľanie telemetrie';

  @override
  String get restore_labelAutoAdd => 'Automatické pridávanie kontaktov';

  @override
  String get restore_labelAutoAddHops =>
      'Limit skokov pre automatické pridávanie';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Nastavenia rádia $names';
  }

  @override
  String get restore_labelCliSettings => 'Nastavenia príkazového riadku';

  @override
  String get restore_labelWifi => 'WiFi';

  @override
  String get backup_notSavedTelemetry => 'zdieľanie telemetrie';

  @override
  String get backup_notSavedAdvertLocation => 'poloha v oznámeniach';

  @override
  String get backup_notSavedMultiAcks => 'viacnásobné potvrdenia';

  @override
  String get backup_notSavedAutoAdd => 'automatické pridávanie kontaktov';

  @override
  String get backup_notSavedAutoAddHops =>
      'limit skokov pre automatické pridávanie';

  @override
  String get backup_notSavedClientRepeat => 'opakovanie klientom';

  @override
  String get backup_notSavedPathHash => 'veľkosť hashu cesty';

  @override
  String get backup_notSavedFloodScope =>
      'predvolený región záplavových paketov';

  @override
  String get backup_notSavedTuning => 'ladenie';

  @override
  String get backup_notSavedCli => 'nastavenia príkazového riadku';

  @override
  String get settings_infoFirmwareVersion => 'Verzia firmvéru';

  @override
  String get settings_infoProtocolVersion => 'Verzia protokolu';

  @override
  String get settings_infoTransportType => 'Typ pripojenia';

  @override
  String get settings_infoCurrentTxPower => 'Aktuálny vysielací výkon';

  @override
  String get settings_infoMaxTxPower => 'Maximálny vysielací výkon';

  @override
  String get settings_infoFrequency => 'Frekvencia';

  @override
  String get settings_infoSpreadingFactor => 'Rozptylový faktor (SF)';

  @override
  String get settings_infoCodingRate => 'Kódovací pomer (CR)';

  @override
  String get settings_pathHashSize => 'Veľkosť hashu cesty';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Nastavte veľkosť hashu cesty (1 – 2 bajty)';

  @override
  String get settings_forgetRoutes => 'Zabudnúť všetky trasy';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Každú trasu sa naučí znova pri aktuálnej veľkosti hashu cesty. Ďalšia správa každému kontaktu raz pôjde záplavou.';

  @override
  String get settings_purgeContacts => 'Vyčistiť kontakty';

  @override
  String get settings_purgeContactsSubtitle =>
      'Odstrániť zo zariadenia kontakty, ktoré nie sú obľúbené';

  @override
  String get settings_backUp => 'Zálohovať toto rádio';

  @override
  String get settings_backUpSubtitle =>
      'Uložiť do súboru identitu, nastavenia, kanály a kontakty rádia aj nastavenia aplikácie';

  @override
  String get settings_restore => 'Obnoviť toto rádio';

  @override
  String get settings_restoreSubtitle => 'Nastaviť rádio zo súboru zálohy';

  @override
  String get settings_noLearnedRoutes => 'Rádio nemá žiadne naučené trasy.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'Rádio uchováva $routes naučených trás',
      many: 'Rádio uchováva $routes naučenej trasy',
      few: 'Rádio uchováva $routes naučené trasy',
      one: 'Rádio uchováva 1 naučenú trasu',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bajtmi',
      many: '$bytes bajtu',
      few: '$bytes bajtmi',
      one: '1 bajtom',
    );
    return '$_temp0, každú s veľkosťou hashu, s akou sa ju naučilo. Ak ich zabudnete, ďalšia správa každému kontaktu raz pôjde záplavou a trasu sa naučí znova s $_temp1.';
  }

  @override
  String get settings_forget => 'Zabudnúť';

  @override
  String get settings_forgettingRoutes => 'Zabúdanie trás…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zabudnutých $count trás.',
      many: 'Zabudnutých $count trasy.',
      few: 'Zabudnuté $count trasy.',
      one: 'Zabudnutá 1 trasa.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Vyberte počet bajtov na skok. Väčší hash znižuje kolízie, ale aj maximálny počet skokov (1 bajt ≈ 64 skokov, 2 bajty ≈ 32 skokov).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajtov',
      many: '$count bajtu',
      few: '$count bajty',
      one: '1 bajt',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Veľkosť hashu cesty bola aktualizovaná.';

  @override
  String get settings_purgeContactsConfirm =>
      'Týmto sa odstránia kontakty z pamäte zariadenia. Bez zálohy sa to nedá vrátiť späť.';

  @override
  String get settings_purgeIncludeFavorites => 'Vrátane obľúbených';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Ak je začiarknuté, odstránia sa aj kontakty s hviezdičkou.';

  @override
  String get settings_purge => 'Vyčistiť';

  @override
  String get settings_backUpConfirmTitle => 'Zálohovať toto rádio?';

  @override
  String get settings_backUpConfirm =>
      'Záloha ukladá identitu, názov, nastavenia rádia, kanály a kontakty rádia a tiež nastavenia tejto aplikácie.\n\nSúbor obsahuje súkromný kľúč rádia, kľúče kanálov a uložené heslá opakovačov. Ktokoľvek so súborom môže čítať vaše správy a odosielať ako toto rádio, preto ho uložte na bezpečné miesto.\n\nUkladajú sa len nastavenia, ktoré hlási firmvér tohto rádia. Nastavenia, ktoré existujú len na vlastnej obrazovke rádia (napríklad bzučiak), zahrnuté nie sú.';

  @override
  String get settings_backUpAction => 'Zálohovať';

  @override
  String get settings_backupReadingSettings =>
      'Načítavajú sa nastavenia rádia...';

  @override
  String get settings_backingUp => 'Zálohovanie';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Načítava sa kontakt $done z $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Zálohovanie zlyhalo: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Záloha uložená do: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'neznáma verzia';

  @override
  String get settings_backupSavedNoKey => 'Záloha uložená bez kľúča identity';

  @override
  String get settings_backupSaved => 'Záloha uložená';

  @override
  String get settings_backupNoKeyExplained =>
      'Firmvér tohto rádia nedovoľuje exportovať kľúč identity. Obnovenie tejto zálohy nastaví rádio s novou identitou a vaše kontakty ho budú musieť najprv počuť, kým mu budú môcť písať.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Firmvér tohto rádia ($firmware) tieto nastavenia nehlási, preto sa neuložili: $settings. Obnovenie tejto zálohy ich ponechá tak, ako sú v rádiu.';
  }

  @override
  String get settings_backupParseFailed =>
      'Údaje zálohy sa nepodarilo načítať. Skontrolujte, či ide o platný súbor zálohy MeshTrax.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obnovuje sa $count kontaktov...',
      many: 'Obnovuje sa $count kontaktu...',
      few: 'Obnovujú sa $count kontakty...',
      one: 'Obnovuje sa 1 kontakt...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Kontakty boli úspešne obnovené.';

  @override
  String get settings_restoreConfirmTitle => 'Obnoviť toto rádio?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontaktmi',
      many: '$contacts kontaktu',
      few: '$contacts kontaktmi',
      one: '1 kontaktom',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanálmi',
      many: '$channels kanála',
      few: '$channels kanálmi',
      one: '1 kanálom',
    );
    return 'Záloha „$name“ s $_temp0 a $_temp1.';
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
      other: '$contacts kontaktmi',
      many: '$contacts kontaktu',
      few: '$contacts kontaktmi',
      one: '1 kontaktom',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanálmi',
      many: '$channels kanála',
      few: '$channels kanálmi',
      one: '1 kanálom',
    );
    return 'Záloha „$name“ z $made s $_temp0 a $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Toto nahradí všetko v pripojenom rádiu — identitu, názov, nastavenia rádia, kanály a kontakty. Nedá sa to vrátiť späť.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Toto nahradí všetko v pripojenom rádiu — identitu, názov, nastavenia rádia, kanály a kontakty. Nastavenia tejto aplikácie môžete tiež prepísať tými zo zálohy. Nedá sa to vrátiť späť.';

  @override
  String get settings_restoreNoIdentity =>
      'Táto záloha nemá kľúč identity, preto si rádio ponechá súčasnú identitu.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Záloha pochádza z rádia s novším firmvérom ($backup) než toto ($radio). Nastavenia, ktoré toto rádio nemá, zostanú bez zmeny.';
  }

  @override
  String get settings_restoreRadioOnly => 'Len rádio';

  @override
  String get settings_restoreRadioAndApp => 'Rádio + nastavenia aplikácie';

  @override
  String get settings_restoreAction => 'Obnoviť';

  @override
  String get settings_restoreStarting => 'Spúšťa sa...';

  @override
  String get settings_restoring => 'Obnovovanie';

  @override
  String get settings_restoreStepIdentity => 'Obnovuje sa identita...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Zapisujú sa nastavenia ($done z $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Zapisujú sa kanály ($done z $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Odstraňujú sa kontakty, ktoré nie sú v zálohe ($done z $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Zapisujú sa kontakty ($done z $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Rádio sa načítava znova...';

  @override
  String settings_restoreFailed(String error) {
    return 'Obnova zlyhala: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontaktov',
      many: '$contacts kontaktu',
      few: '$contacts kontakty',
      one: '1 kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanálov',
      many: '$channels kanála',
      few: '$channels kanály',
      one: '1 kanál',
    );
    return 'Obnovené: $_temp0 a $_temp1.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'Rádio teraz používa identitu zo zálohy. Ak je pôvodné rádio stále nastavené, nechajte zapnuté iba jedno z nich.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Firmvér tohto rádia nedovoľuje importovať kľúč identity, preto si ponechá vlastnú identitu.';

  @override
  String get settings_restoreIdentityMissing =>
      'Záloha nemá kľúč identity, preto si rádio ponechá vlastnú identitu.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Z rádia bolo odstránených $count kontaktov, ktoré neboli v zálohe.',
      many: 'Z rádia bolo odstránených $count kontaktu, ktoré neboli v zálohe.',
      few: 'Z rádia boli odstránené $count kontakty, ktoré neboli v zálohe.',
      one: 'Z rádia bol odstránený 1 kontakt, ktorý nebol v zálohe.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanálov sa do tohto rádia nezmestilo a bolo vynechaných.',
      many: '$count kanála sa do tohto rádia nezmestilo a bolo vynechaných.',
      few: '$count kanály sa do tohto rádia nezmestili a boli vynechané.',
      one: '1 kanál sa do tohto rádia nezmestil a bol vynechaný.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problémy:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Ponechané bez zmeny:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Reštartujte aplikáciu, aby sa použili všetky obnovené nastavenia.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Obnova sa skončila s problémami';

  @override
  String get settings_restoreComplete => 'Obnova dokončená';

  @override
  String get settings_restoreRestartRadio => 'Reštartovať rádio';

  @override
  String get settings_restoreDone => 'Hotovo';

  @override
  String get nearby_listening => 'Počúva sa...';

  @override
  String get nearby_repeater => 'Opakovač';

  @override
  String get nearby_up => '↑ Hore';

  @override
  String get nearby_down => '↓ Dole';

  @override
  String get nearby_waiting => 'Čaká sa na odpovede...';

  @override
  String get nearby_noneHeard => 'Zatiaľ nebol počuť žiadny opakovač.';

  @override
  String get nearby_asking => 'Pýtajú sa opakovače, ktoré vás počujú...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zatiaľ odpovedalo $count opakovačov...',
      many: 'Zatiaľ odpovedalo $count opakovača...',
      few: 'Zatiaľ odpovedali $count opakovače...',
      one: 'Zatiaľ odpovedal 1 opakovač...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Ťuknite na Discover a zistite, ktoré opakovače vás práve počujú.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Neodpovedal žiadny opakovač (pred $ago). Opakovače odpovedajú najviac 4-krát za 2 minúty, preto to skúste o chvíľu znova.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odpovedalo $count opakovačov (pred $ago)',
      many: 'Odpovedalo $count opakovača (pred $ago)',
      few: 'Odpovedali $count opakovače (pred $ago)',
      one: 'Odpovedal 1 opakovač (pred $ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'odpovedal pred $ago';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'počutý pred $ago';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count zdieľa $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'najbližší $distance';
  }

  @override
  String get nearby_noPosition => 'bez polohy';

  @override
  String get nearby_notInContacts => 'Nie je v kontaktoch';

  @override
  String nearby_ambiguous(int count) {
    return 'Tento kód zdieľa $count kontaktov — nedá sa určiť ktorý';
  }

  @override
  String get nearby_codeOnly =>
      'Známy je len jeho kód — prihláste sa cez Discover';

  @override
  String contacts_autoAdded(String name) {
    return '$name bol automaticky pridaný do kontaktov.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '$name sa nepodarilo uložiť do kontaktov.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Kamera nie je podporovaná.\nPoužite tlačidlo galérie.';

  @override
  String get qr_cameraPermissionDenied =>
      'Prístup ku kamere bol zamietnutý.\nPovoľte prístup ku kamere v nastaveniach.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Kamera nie je na tomto zariadení podporovaná.';

  @override
  String qr_cameraFailed(String details) {
    return 'Kameru sa nepodarilo spustiť.\n$details';
  }

  @override
  String get map_failedToLoad => 'Mapu sa nepodarilo načítať.';

  @override
  String get offlineMaps_startFailed => 'Sťahovanie sa nepodarilo spustiť';

  @override
  String get offlineMaps_restartFailed => 'Sťahovanie sa nepodarilo obnoviť';

  @override
  String get offlineMaps_installFailed => 'Mapu sa nepodarilo nainštalovať';

  @override
  String get offlineMaps_copyDriveRemoved => 'Jednotka bola odpojená';

  @override
  String get terms_title => 'Pravidlá komunity';

  @override
  String get terms_body =>
      'MeshTrax vám umožňuje vymieňať si správy cez decentralizovanú sieť LoRa mesh. Pokračovaním súhlasíte s našimi Podmienkami používania:\n\n• Žiadny nevhodný, urážlivý, obťažujúci ani nezákonný obsah.\n• Voči takému obsahu a správaniu platí nulová tolerancia.\n• Z každej správy môžete nahlásiť obsah a zablokovať používateľa.\n\nObsah putuje priamo medzi zariadeniami; vývojár ho nehostí ani nekontroluje, ale na nahlásenia reaguje. Úplné podmienky nájdete v Nastavenia → Súkromie.';

  @override
  String get terms_decline => 'Odmietnuť';

  @override
  String get terms_agree => 'Súhlasím';

  @override
  String get report_noEmailApp =>
      'Nie je k dispozícii žiadna e-mailová aplikácia na odoslanie nahlásenia.';

  @override
  String get offlineMaps_fileMissing => 'Stiahnutý súbor chýba';

  @override
  String get offlineMaps_checkFailed => 'Súbor neprešiel kontrolou';

  @override
  String get offlineMaps_notOnDrive => 'Súbor nie je na jednotke';

  @override
  String get offlineMaps_copyFailed => 'Z jednotky sa nepodarilo kopírovať';

  @override
  String get offlineMaps_couldNotCheck =>
      'Stiahnutý súbor sa nepodarilo skontrolovať';

  @override
  String get offlineMaps_noConnection => 'Žiadne pripojenie k serveru';

  @override
  String get offlineMaps_storageOrNetworkError => 'Chyba úložiska alebo siete';

  @override
  String get offlineMaps_badAddress => 'Neplatná adresa na stiahnutie';

  @override
  String get offlineMaps_resumeFailed =>
      'V sťahovaní sa nepodarilo pokračovať tam, kde sa zastavilo';

  @override
  String get offlineMaps_unknownError => 'Neznáma chyba';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Stiahnutý súbor sa nepodarilo nainštalovať';

  @override
  String get healthRule_radioNameTitle => 'Rádio má stále predvolený názov';

  @override
  String get healthRule_radioNameWhy =>
      'Vaše rádio stále používa predvolený názov, reťazec písmen a číslic, takže nikto nevie, kto ste.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Rádio nepoužíva regionálnu predvoľbu';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Nastavenia rádia nezodpovedajú žiadnej regionálnej predvoľbe v aplikácii. Ak vaša miestna sieť používa predvoľbu, možno ju nebudete počuť alebo ona nebude počuť vás.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Rádio je stále na výrobnej frekvencii';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Mimo EÚ, Spojeného kráľovstva a Švajčiarska si vyberte predvoľbu svojho regiónu, aby ste počuli miestnu sieť a ona počula vás. Ak to už zodpovedá vašej miestnej sieti, ťuknite na „Už nezobrazovať“.';

  @override
  String get healthRule_radioPositionTitle => 'Rádio nemá polohu';

  @override
  String get healthRule_radioGpsTitle => 'GPS je vypnuté';

  @override
  String get healthRule_radioGpsFix => 'Zapnúť GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Automatické pridávanie používateľov je vypnuté';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Ľudia, ktorých počujete, sa do rádia neukladajú a rádio dokáže čítať priame správy len od uložených kontaktov. Niekto nový sa k vám nedostane, kým ho nepridáte.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Zapnúť automatické pridávanie používateľov.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Automatické pridávanie opakovačov je zapnuté';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Každý opakovač, ktorý počujete, zaberie miesto v obmedzenom zozname kontaktov rádia, takže zostane menej miesta pre ľudí. Aplikácia tie, ktoré počuje, aj tak zobrazuje, takže môžete jeden pridať, keď ho budete potrebovať.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Vypnúť automatické pridávanie opakovačov.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Automatické pridávanie serverov miestností je zapnuté';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Každý server miestnosti, ktorý počujete, zaberie miesto v obmedzenom zozname kontaktov rádia, takže zostane menej miesta pre ľudí. Aplikácia tie, ktoré počuje, aj tak zobrazuje, takže môžete pridať tie, ktoré používate.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Vypnúť automatické pridávanie serverov miestností.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Automatické pridávanie senzorov je zapnuté';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Každý senzor, ktorý počujete, zaberie miesto v obmedzenom zozname kontaktov rádia, takže zostane menej miesta pre ľudí. Aplikácia tie, ktoré počuje, aj tak zobrazuje, takže môžete pridať tie, ktoré používate.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Vypnúť automatické pridávanie senzorov.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Prepisovanie najstaršieho kontaktu je vypnuté';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Keď je zoznam kontaktov plný, nové kontakty sa neukladajú. Toto nastavenie uvoľní miesto tak, že nahradí najstarší kontakt, ktorý nie je obľúbený. Nahradený kontakt zmizne z vašich četov, keď sú jeho správy prečítané, a správy zostanú. Odpoveď ho pridá späť.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Zapnúť prepisovanie najstaršieho kontaktu.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Toto rádio opakuje prevádzku iných';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Opakovanie klientom je zapnuté. Rádio pripojené k telefónu, ktoré opakuje, pridáva do siete šum a rýchlejšie vybíja batériu.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Rádio používa 1-bajtové kódy opakovačov';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder sa nemôže učiť z 1-bajtových kódov, pretože príliš veľa opakovačov má rovnaký, takže nebude fungovať správne. Prejdite na 2-bajtové kódy. Opakovače s firmvérom starším ako 1.14 ich ďalej neposielajú.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Prepnúť toto rádio na 2-bajtové kódy opakovačov.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Firmvér rádia je starší ako $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Novší firmvér opravuje chyby a pridáva funkcie, ktoré táto aplikácia vie využiť. Na aktualizáciu potrebujete počítač s Chrome alebo Edge.';

  @override
  String get healthRule_firmwareFlasher =>
      'Otvoriť nástroj na nahratie firmvéru';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Toto rádio nedokáže preposielať, takže režim TRAX nebude fungovať';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Režim TRAX potrebuje, aby rádio preposielalo pre skupinu, a na to treba firmvér 1.13 alebo novší. V teréne nie je internet na aktualizáciu, takže ho aktualizujte pred výletom.';

  @override
  String get healthRule_radioClockTitle => 'Hodiny rádia idú veľmi nepresne';

  @override
  String get healthRule_radioClockWhy =>
      'Rádio dáva vlastný čas na svoje oznámenia a na údaj, kedy naposledy počulo každý kontakt. Keď hodiny idú veľmi nepresne, iné rádiá môžu pri vás ukazovať nesprávny čas a môžu ignorovať vaše oznámenia.';

  @override
  String get healthRule_radioClockFix =>
      'Nastaviť hodiny rádia podľa tohto zariadenia.';

  @override
  String get healthRule_radioClockAhead =>
      'Hodiny rádia sa oproti tomuto zariadeniu predchádzajú. Firmvér hodiny späť neposúva, takže aplikácia to nedokáže opraviť.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Tabuľka kontaktov je takmer plná';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Keď je zoznam kontaktov rádia plný, nedokáže pridať nikoho nového, iba ak prepíše najstarší kontakt, ktorý nie je obľúbený.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'Úložisko rádia je takmer plné';

  @override
  String get healthRule_radioStorageFullWhy =>
      'Rádio uchováva kontakty a nastavenia v malej pamäti flash. Keď sa zaplní, ukladanie môže zlyhať.';

  @override
  String get healthRule_radioBatteryLowTitle => 'Batéria rádia je slabá';

  @override
  String get healthRule_radioChannelsTitle =>
      'Sloty kanálov si vyžadujú pozornosť';

  @override
  String get healthRule_radioChannelsWhy =>
      'Dva sloty majú rovnaký kľúč, slot s kľúčom nemá názov alebo dva kanály vyzerajú vo vysielaní rovnako. Podrobnosti sú nižšie.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Zdá sa, že toto rádio používa iná aplikácia';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Správy a nastavenia sa môžu pomiešať. Zatvorte druhú aplikáciu. Toto upozornenie zostane, kým sa znova nepripojíte.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Opakovače v okolí opakujú len správy s regiónom';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Opakovače, ktoré nedávno odpovedali na váš Discover, neposielajú ďalej správy bez regiónu, napríklad Public. Dajte svoje kanály do regiónu, ktorý nesú: Nastavenia → Regióny ich zobrazia.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'Región kanála sa v okolí nenesie';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Žiadny opakovač, ktorý nedávno odpovedal na váš Discover, tieto regióny nenesie, takže správy týchto kanálov sa nedostanú ďalej ako k rádiám v dosahu.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Sťahovanie je povolené cez mobilné dáta';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Sťahovať len cez Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Motív mapy';

  @override
  String get healthRule_appMapThemeFix => 'Použiť svetlý motív mapy.';

  @override
  String get healthRule_appNotificationsOffTitle => 'Upozornenia sú vypnuté';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'O nových správach sa nedozviete, kým nie je aplikácia otvorená.';

  @override
  String get healthRule_appNotificationsOffFix => 'Zapnúť upozornenia.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Toto zariadenie blokuje upozornenia';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Upozornenia sú v MeshTrax zapnuté, ale toto zariadenie nepovoľuje všetky, takže niektoré alebo všetky sa nezobrazia.';

  @override
  String get healthRule_appSosDndTitle =>
      'Upozornenia SOS sa nedostanú cez režim Nerušiť';

  @override
  String get healthRule_appSosDndWhy =>
      'Ak niekto z vašej skupiny pošle v noci SOS, keď je tento telefón v režime Nerušiť, telefón ho stíši alebo ho vôbec nezobrazí, takže vás nezobudí. Povoľte upozorneniam SOS obísť režim Nerušiť.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Hlasitosť budíka je vypnutá alebo nízka';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Upozornenie SOS zvoní hlasitosťou budíka tohto telefónu, tou, ktorú používa jeho budík, nie hlasitosťou zvonenia ani médií. Ak je vypnutá alebo nízka, SOS v noci vás nemusí zobudiť.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Upozornenia na priame správy sú vypnuté';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Nedozviete sa, že vám niekto poslal priamu správu, kým nie je aplikácia otvorená.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Zapnúť upozornenia na priame správy.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Upozornenia na správy v kanáloch sú vypnuté';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'O nových správach vo vašich kanáloch sa nedozviete, kým nie je aplikácia otvorená. Ak je kanál príliš rušný, stlmte radšej tento kanál.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Zapnúť upozornenia na správy v kanáloch.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Upozornenia na zmienky sú vypnuté';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Nedozviete sa, keď vás niekto spomenie alebo vám odpovie. Keď sú zapnuté, dozviete sa o tom aj v kanáloch, ktoré ste stlmili.';

  @override
  String get healthRule_appNotifyMentionFix => 'Zapnúť upozornenia na zmienky.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Upozornenia na oznámenia sú zapnuté';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Upozornenie dostanete zakaždým, keď je počuť nové rádio alebo opakovač, a v rušnej sieti sa to rýchlo nazbiera.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Vypnúť upozornenia na oznámenia.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Kanál Public vám posiela upozornenia';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Do Public môže písať každý v sieti, takže vás môže upozorňovať často. Stlmte ho a nechajte upozornenia na zmienky zapnuté: stále sa dozviete, keď sa s vami alebo o vás niekto rozpráva.';

  @override
  String get healthRule_appNotifyPublicChannelFix => 'Stlmiť kanál Public.';

  @override
  String get healthRule_appMessageTracingTitle => 'Sledovanie správ je vypnuté';

  @override
  String get healthRule_appMessageTracingFix => 'Zapnúť sledovanie správ.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Priame správy majú príliš málo pokusov';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Pri menej ako 4 pokusoch dostane priama správa jeden pokus po trase, kým ju aplikácia pošle záplavou do celej siete. Pri 4 alebo 5 môže najprv dostať druhý pokus po trase, ak má aplikácia nejakú na vyskúšanie, takže viac správ dorazí bez záplavy. Ak nie, ďalší pokus ide záplavou.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Nastaviť pokusy pre priame správy na 4.';

  @override
  String get healthRule_appChannelRetriesTitle => 'Opakovania správ v kanáloch';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Nastaviť opakovania správ v kanáloch na 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Dať nepočutým správam v kanáloch viac pokusov';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Keď vaše rádio nepočuje žiadny opakovač posielať ďalej správu v kanáli, MeshTrax ju pošle znova najviac raz. So zapnutým „Kontrolovať odoslanie u pozorovateľov“ sa najprv opýta servera pozorovateľov a nikdy znova nepošle správu, ktorú pozorovateľ počul, takže ďalšie pokusy idú len správam, ktoré naozaj nevyšli. „Opraviť“ nastaví opakovania v kanáloch na 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Nastaviť opakovania správ v kanáloch na 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Nové čety sa neoznačujú ako obľúbené';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Keď je zoznam kontaktov plný, rádio môže prepísať kontakt, ktorý nie je obľúbený. Ak ľudí označíte ako obľúbených, keď s nimi začnete čet, zostanú v rádiu.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Automaticky označovať nové čety ako obľúbené.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Čety sa otvárajú pri najnovšej správe';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Čet s neprečítanými správami sa otvorí pri najnovšej, takže tie predtým môžete prehliadnuť. Skok na najstaršiu neprečítanú vás privedie k prvej, ktorú ste ešte nečítali.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Zapnúť skok na najstaršiu neprečítanú správu.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Všetci odosielatelia v kanáli majú rovnakú farbu mena';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Keď má každý odosielateľ vlastnú farbu, v rušnom kanáli ľahšie vidíte, kto čo povedal.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Zapnúť farebné mená odosielateľov.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'Formátovanie textu je vypnuté';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Správy ukazujú surové znaky, napríklad **tučné**, namiesto formátovania, ktoré predstavujú.';

  @override
  String get healthRule_appTextFormattingFix => 'Zapnúť formátovanie textu.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Automatické pripojenie k poslednému rádiu je vypnuté';

  @override
  String get healthRule_appAutoConnectFix =>
      'Zapnúť automatické pripojenie k poslednému rádiu.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Kontakty sa pri každom pripojení sťahujú celé';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Pri každom pripojení aplikácia stiahne celý váš zoznam kontaktov, čo môže pri niekoľkých stovkách kontaktov trvať 25 sekúnd. Prírastková synchronizácia sa pýta len na zmeny, takže opätovné pripojenie je oveľa rýchlejšie.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Zapnúť prírastkovú synchronizáciu kontaktov.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder je vypnutý';

  @override
  String get healthRule_appPathfinderWhy =>
      'Vaše rádio si pamätá jednu trasu ku každému kontaktu a zaplaví celú sieť, keď táto trasa zlyhá. Pathfinder sa učí trasy zo všetkého, čo rádio počuje, najprv skúša tie najlepšie a záplavu používa len ako poslednú možnosť. Kým začne pomáhať, potrebuje niekoľko hodín počúvania, a kým sa trasu nenaučí, správy pre tento kontakt idú záplavou.';

  @override
  String get healthRule_appPathfinderFix => 'Zapnúť Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'Ladiaci denník aplikácie je zapnutý';

  @override
  String get healthRule_appDebugLogWhy =>
      'Ladiaci denník uchováva až 20 000 riadkov, v pamäti a v súbore. Vypnite ho, ak práve nehľadáte príčinu problému.';

  @override
  String get healthRule_appDebugLogFix => 'Vypnúť ladiaci denník.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Váš telefón môže MeshTrax uspávať';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Tento telefón môže zastavovať aplikácie na pozadí, aby šetril batériu, a tým odpojí vaše rádio. Pri vypnutej obrazovke môžu správy prestať prichádzať.';
}
