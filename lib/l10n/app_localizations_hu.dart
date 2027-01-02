// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hungarian (`hu`).
class AppLocalizationsHu extends AppLocalizations {
  AppLocalizationsHu([String locale = 'hu']) : super(locale);

  @override
  String get tray_photo => 'Fotó';

  @override
  String get photo_settingsTitle => 'Fotók';

  @override
  String photo_enableHint(String size) {
    return 'Fotók küldése és megtekintése a rádión keresztül. Ehhez a fotómodell ($size) kell ezen a telefonon.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Fotó ide: $channel';
  }

  @override
  String get photo_squareIntro =>
      'Válasszon egy fotót, majd az elküldendő négyzetet.';

  @override
  String get photo_takePhoto => 'Fotó készítése';

  @override
  String get photo_choosePhoto => 'Fotó kiválasztása';

  @override
  String get photo_chooseAnother => 'Másik fotó kiválasztása';

  @override
  String get photo_cropHint =>
      'Mozgassa és nagyítsa, amíg a lényeg ki nem tölti a négyzetet.';

  @override
  String get photo_preview => 'Előnézet';

  @override
  String get photo_changeCrop => 'Kivágás módosítása';

  @override
  String get photo_checkingAndCoding => 'A fotó ellenőrzése és kódolása…';

  @override
  String get photo_modelMissing =>
      'A fotómodell nincs ezen az eszközön. A letöltéséhez kapcsolja be a Fotók lehetőséget az Alkalmazási beállítások, Üzenetek küldése részben.';

  @override
  String get photo_previewNoMemory =>
      'Itt nincs elég memória annak megjelenítéséhez, amit a többiek látni fognak. Ettől még elküldheti.';

  @override
  String get photo_rebuildingPreview =>
      'Annak rekonstruálása, amit látni fognak… kb. 20 másodperc';

  @override
  String photo_prepareFailed(String error) {
    return 'Nem sikerült előkészíteni a fotót: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Ez a fotó nem küldhető el: a biztonsági ellenőrzés megjelölte.';

  @override
  String get photo_tagTitle => 'Címke (nem kötelező)';

  @override
  String get photo_blurFaces => 'Arcok elmosása';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arc elmosva',
      one: '1 arc elmosva',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count arc szürkével letakarva: elmosással a fotó nem ment át a biztonsági ellenőrzésen',
      one: '1 arc szürkével letakarva: elmosással a fotó nem ment át a biztonsági ellenőrzésen',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Helyzet csatolása';

  @override
  String get photo_noPosition => 'A rádiójának nincs helyzete';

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
    return '$position, kb. $distance pontossággal';
  }

  @override
  String get photo_zeroHop => 'Ugrás nélkül';

  @override
  String get photo_subjectOnly => 'Csak a lényeg';

  @override
  String get photo_autoCrop => 'Automatikus kivágás';

  @override
  String get photo_tapWhatMatters =>
      'Koppintson a lényegre. További dolgokat koppintással adhat hozzá.';

  @override
  String get photo_outlining => 'Körvonalazás…';

  @override
  String get photo_clearTaps => 'Törlés';

  @override
  String get photo_nothingThere =>
      'Ott nincs mit körvonalazni. Koppintson a közepére.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Ez a csatorna „Csak a közelben” módban van';

  @override
  String get photo_repairPacket => 'Javítócsomag';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets csomag',
      one: '1 csomag',
    );
    return '$_temp0 · a küldés kb. $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'MeshCore-frekvenciákon egy rádió $gap percenként egy fotót küld repeatereken keresztül. A következőt repeatereken keresztül $minutes perc múlva küldheti el, vagy most egyet ugrás nélkül.';
  }

  @override
  String get photo_send => 'Küldés';

  @override
  String get photo_sending => 'Küldés…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return '$sent. csomag ($total közül)';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return '$sent. csomag ($total közül, javító)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return '$sent. csomag ($total közül) újra';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return '$sent. csomag ($total közül): megfigyelők kérdezése';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return '$sent. csomag ($total közül): várakozás egy repeaterre, amely hallja ezt a rádiót';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Következő fotó repeatereken át $minutes perc múlva';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'MeshCore-frekvenciákon a fotók mindenkivel osztoznak az éteren: egy $packets csomagos, repeatereken át küldött fotó után a következő $gap percet vár. Az ugrás nélküli fotó csak a közeli rádiókhoz jut el, és most is mehet.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Repeatereken át az utolsó fotója után várni kell';

  @override
  String photo_getPhotosHint(String size) {
    return 'A megtekintéséhez ennek a telefonnak kell a fotómodell: $size.';
  }

  @override
  String get photo_photosOffHint =>
      'A fotók ki vannak kapcsolva ezen a telefonon.';

  @override
  String get photo_getPhotos => 'Fotók bekapcsolása';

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
  String get photo_getPhotosTitle => 'Bekapcsolja a fotókat?';

  @override
  String photo_getPhotosBody(String size) {
    return 'A MeshTrax letölti a fotómodellt ($size), hogy megjeleníthesse a kapott fotókat. Tartsa nyitva a MeshTraxot, amíg be nem fejeződik; az Alkalmazási beállítások, Üzenetek küldése, Fotók részben is látszik.';
  }

  @override
  String get photo_getPhotosWifi => 'A letöltés Wi‑Fi-re vár.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got/$total csomag';
  }

  @override
  String photo_receivingLost(int lost) {
    return '$lost elveszett';
  }

  @override
  String get photo_askForRest => 'A többi kérése';

  @override
  String photo_askIn(String time) {
    return 'Kérés $time múlva';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count csomag kérve',
      one: '1 csomag kérve',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Kérés…';

  @override
  String get photo_othersAsked => 'Valaki már kérte; várakozás';

  @override
  String get photo_askFailed => 'Nem sikerült kérni a többit';

  @override
  String get photo_waitingToSend => 'Küldésre vár';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Elküldve · a repeaterek $heard/$total csomagját adták tovább';
  }

  @override
  String get photo_stopSending => 'Küldés leállítása';

  @override
  String get photo_sendStopped => 'Leállítva';

  @override
  String photo_notSent(String error) {
    return 'Nem ment el: $error';
  }

  @override
  String get photo_errorNotConnected => 'nincs csatlakoztatott rádió';

  @override
  String get photo_errorNoAnswer => 'a rádió nem válaszolt';

  @override
  String get photo_errorUnheard =>
      'egyetlen repeater sem hallotta ezt a rádiót';

  @override
  String photo_errorRefused(int code) {
    return 'a rádió elutasított egy csomagot (hibakód: $code)';
  }

  @override
  String get photo_confirmTitle => 'Fotó küldése';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Fotók itt: $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Itt a legtöbben nem fogják látni: csak a MeshTrax jelenít meg fotókat.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Ez a fotó $airtime adásidőt foglal, annyit, mint $messages szöveges üzenet.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Minden repeater, amely továbbadja, újra elküldi az egészet, egy olyan frekvencián, amelyen a környékén mindenki osztozik.';

  @override
  String get photo_openChannelBetter =>
      'Jobb: ugrás nélkül, ha az emberek közel vannak, vagy egy privát csatorna azokkal, akik fotókat szeretnének. Vágja ki szorosan: az egyszerűbb kép kevesebb csomag.';

  @override
  String get photo_dontShowAgain => 'Ne jelenjen meg többé';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets csomag, $airtime adásidő: annyi, mint $messages szöveges üzenet.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'A(z) $channel csatornán mindenki láthatja, aki MeshTraxot használ. Más alkalmazások nem jelenítenek meg fotókat.';
  }

  @override
  String get photo_confirmFlood =>
      'Minden repeater, amely hallja, újra elküldi.';

  @override
  String get photo_confirmZeroHop =>
      'Ugrás nélkül: csak a közvetlen hatótávon belüli rádiók kapják meg.';

  @override
  String get photo_label => 'AI által rekonstruált';

  @override
  String get photo_tapToView => 'Koppintson a megtekintéshez';

  @override
  String get photo_enhance => 'Feljavítás 4×';

  @override
  String get photo_enhancing => 'Feljavítás…';

  @override
  String get photo_save => 'Mentés';

  @override
  String get photo_saved => 'Mentve a fotói közé';

  @override
  String get photo_saveFailed => 'Nem sikerült menteni a fotót.';

  @override
  String get photo_details => 'A fotóról';

  @override
  String photo_caption(int bytes) {
    return 'Egy AI-modell rekonstruálta $bytes bájtból. A finom részletek generáltak, nem átküldöttek: a táblák és a szövegek nem jutnak át. Nem dokumentálja, mi volt ott.';
  }

  @override
  String get photo_enlargedNote =>
      '4×-es feljavítás ezen a telefonon: a finom részletek kitaláltak lehetnek.';

  @override
  String get photo_enlargeNoMemory =>
      'Most nincs elég szabad memória a nagyításhoz. Zárjon be más alkalmazásokat, majd próbálja újra.';

  @override
  String get photo_enlargeFlagged =>
      'A nagyított kép nem ment át a biztonsági ellenőrzésen, ezért nem jelenik meg.';

  @override
  String get photo_enlargeFailed => 'Nem sikerült nagyítani a fotót.';

  @override
  String get photo_enlargeAutomatically => 'Fotók automatikus nagyítása';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Ki: koppintson egy teljes képernyős fotóra a 4×-es nagyításhoz. Be: megnyitáskor nagyítódik.';

  @override
  String get photo_liftWaits => 'Vészhelyzet: nincs várakozás a fotók között';

  @override
  String get photo_liftWaitsHint =>
      'Egy órán át a fotói az utolsó után várakozás nélkül mennek át repeatereken. Utána ismét várni kell.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Bekapcsolva: még $minutes perc, utána ismét várni kell';
  }

  @override
  String get photo_liftWaitsTitle => 'Feloldja a fotók közötti várakozást?';

  @override
  String get photo_liftWaitsBody =>
      'MeshCore-frekvenciákon a fotók mindenkivel osztoznak az éteren, és a köztük lévő várakozás helyet hagy az üzeneteknek. Csak vészhelyzetben oldja fel: a következő órában a fotói várakozás nélkül mennek át repeatereken. Utána ismét várni kell.';

  @override
  String get photo_liftWaitsOn => 'Bekapcsolás';

  @override
  String get photo_rebuilding => 'Rekonstruálás… kb. 20 s';

  @override
  String get photo_hiddenFlagged =>
      'Kép elrejtve: nem megfelelőként megjelölve';

  @override
  String get photo_hiddenReported => 'Fotó elrejtve: Ön jelentette';

  @override
  String get photo_noMemory =>
      'Most nincs elég memória ennek a fotónak a rekonstruálásához. Zárjon be más alkalmazásokat, vagy indítsa újra a MeshTraxot, majd próbálja újra.';

  @override
  String get photo_rebuildFailed => 'Ezt a fotót nem sikerült rekonstruálni.';

  @override
  String get photo_report => 'Jelentés';

  @override
  String photo_block(String name) {
    return '$name letiltása';
  }

  @override
  String photo_blockedSender(String name) {
    return '$name letiltva';
  }

  @override
  String get photo_reportTitle => 'A fotó jelentése';

  @override
  String get photo_reportBody =>
      'A fotó ezen a telefonon azonnal és végleg elrejtődik, az alkalmazás pedig jelentést küld a MeshTrax fejlesztőjének, most vagy amikor lesz internet. Semmi más nem megy el a telefonjáról.';

  @override
  String get photo_reportInclude => 'A fotó csatolása';

  @override
  String get photo_reportIncludeHint =>
      'A kódja, néhány száz bájt, amelyből rekonstruálható. Nem maga a kép.';

  @override
  String get photo_reportReason => 'Mi a gond? (nem kötelező)';

  @override
  String get photo_reportedSent =>
      'Fotó elrejtve, a jelentés elküldve. Köszönjük.';

  @override
  String get photo_reportedQueued =>
      'Fotó elrejtve. A jelentés akkor megy el, amikor lesz internet.';

  @override
  String photo_reportPending(String name) {
    return 'Fotójelentés: $name';
  }

  @override
  String get photo_reportPendingHint => 'Internetre vár a küldéshez';

  @override
  String get photo_reportStillWaiting =>
      'Még mindig nincs internet. Később megy el.';

  @override
  String get photo_autoRebuild => 'Fogadott fotók automatikus rekonstruálása';

  @override
  String get photo_autoRebuildHint =>
      'Ki: koppintson egy fotóra a rekonstruálásához. Be: minden fotó rekonstruálódik, amint megérkezik, amíg a MeshTrax nyitva van, és a telefonnak van hozzá elég memóriája.';

  @override
  String get photo_modelTitle => 'Fotómodell';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get photo_modelChecking => 'Letöltés ellenőrzése…';

  @override
  String get photo_modelRetrying => 'Újrapróbálás…';

  @override
  String get photo_modelPaused => 'Szüneteltetve';

  @override
  String get photo_modelWaitingWifi =>
      'Várakozás: a letöltések Wi‑Fi-re várnak';

  @override
  String get photo_modelWaiting => 'Várakozás…';

  @override
  String photo_modelInstalled(String size) {
    return 'Ezen az eszközön ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Sikertelen letöltés: $error';
  }

  @override
  String get photo_modelNoReason => 'nincs megadott ok';

  @override
  String photo_modelNeeded(String size) {
    return 'A fotók küldéséhez és rekonstruálásához szükséges: $size';
  }

  @override
  String get photo_keepOpen =>
      'Tartsa nyitva a MeshTraxot, amíg a letöltés be nem fejeződik. Az előrehaladás az Offline térképeknél is látható.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licencek';
  }

  @override
  String get photo_cancelDownload => 'Letöltés megszakítása';

  @override
  String get photo_downloadModel => 'Fotómodell letöltése';

  @override
  String get photo_tryAgain => 'Próbálja újra';

  @override
  String get photo_deleteModel => 'Fotómodell törlése';

  @override
  String get photo_downloadLicences => 'Licencszövegek letöltése';

  @override
  String get photo_deleteModelTitle => 'Törli a fotómodellt?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Amíg újra le nem tölti ($size), nem lehet fotókat küldeni vagy rekonstruálni.';
  }

  @override
  String get photo_keep => 'Megtartás';

  @override
  String photo_downloadName(int index, int count) {
    return 'Fotómodell ($index/$count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Fotómodell-licenc ($index/$count)';
  }

  @override
  String get photo_licencesTitle => 'Fotómodell-licencek';

  @override
  String get photo_licencesIntro =>
      'A fotókat rekonstruáló modell a Stability AI SD-Turbo modelljére épül, az AEIC képkodekkel és az AdcSR dekóderével; a biztonsági ellenőrzés egy SwiftFormer alapú képosztályozót használ. Ezek a hozzájuk tartozó közlemény és licencek.';

  @override
  String get photo_licencesMissing =>
      'A licencszövegek a fotómodellel együtt töltődnek le.';

  @override
  String photo_message(String id) {
    return '📷 Fotó $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Fotó $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Fotó $id hiányos: $got/$total csomag';
  }

  @override
  String get photo_incompleteTitle => 'Hiányos fotó';

  @override
  String photo_unreadable(String id) {
    return '📷 Fotó $id: nem sikerült beolvasni';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Fotó $id: újabb MeshTrax kell hozzá';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Csomópont $id';
  }

  @override
  String get photo_chatPhoto => '📷 Fotó';

  @override
  String get photo_cameraDenied =>
      'A MeshTrax nem tudja használni a kamerát. Ezt a telefon beállításaiban engedélyezheti.';

  @override
  String photo_pickFailed(String error) {
    return 'Nincs fotó: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Csevegések';

  @override
  String get chats_title => 'Csevegések';

  @override
  String get newChat_title => 'Kapcsolat kiválasztása';

  @override
  String newChat_contactCount(int count) {
    return '$count kapcsolat';
  }

  @override
  String get newChat_myContacts => 'Saját kapcsolatok';

  @override
  String get newChat_discovered => 'Felfedezett';

  @override
  String get repeaters_title => 'Repeaterek kezelése';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeater',
      one: '1 repeater',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaterből',
      one: '1 repeaterből',
    );
    return '$_temp0 $shown';
  }

  @override
  String get repeaters_deleteTitle => 'Repeaterek törlése';

  @override
  String get repeaters_olderThan => 'Régebbiek, mint';

  @override
  String get repeaters_anyAge => 'Bármilyen régi';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours ó ($days nap)';
  }

  @override
  String get repeaters_favoritesKept => 'A kedvencek megmaradnak.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeater törölve',
      one: '1 repeater törölve',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Kapcsolatok';

  @override
  String get nav_channels => 'Csatornák';

  @override
  String get nav_map => 'Térkép';

  @override
  String get common_cancel => 'Mégse';

  @override
  String get common_syncing_device_info => 'Eszközadatok beolvasása...';

  @override
  String get common_syncing_contacts => 'Kapcsolatok beolvasása...';

  @override
  String get common_syncing_channels => 'Csatornák beolvasása...';

  @override
  String get common_syncing_messages => 'Üzenetek beolvasása...';

  @override
  String get common_ok => 'Rendben';

  @override
  String get common_experimental => 'KÍSÉRLETI';

  @override
  String get common_connect => 'Kapcsolódj';

  @override
  String get common_unknownDevice => 'Tudatlan eszköz';

  @override
  String get common_save => 'Mentés';

  @override
  String get common_delete => 'Töröl';

  @override
  String get common_deleteAll => 'Minden törlés';

  @override
  String get common_close => 'Bezárás';

  @override
  String get common_edit => 'Szerkesztés';

  @override
  String get common_add => 'Hozzáad';

  @override
  String get common_settings => 'Beállítások';

  @override
  String get common_disconnect => 'Csatlakozást megszakasztani';

  @override
  String get common_connected => 'Kapcsolódó';

  @override
  String get common_disconnected => 'Elválasztva';

  @override
  String get common_connectionLost =>
      'A kapcsolat megszakadt. Újracsatlakozás...';

  @override
  String get common_reconnecting => 'Újracsatlakozás...';

  @override
  String get common_create => 'Készítsd';

  @override
  String get common_continue => 'Folytatás';

  @override
  String get common_share => 'Ossza meg';

  @override
  String get common_copy => 'Másolat';

  @override
  String get common_retry => 'Újrapróbálja';

  @override
  String get common_hide => 'Elrejt';

  @override
  String get common_remove => 'Eltávolít';

  @override
  String get common_enable => 'Engedélyezés';

  @override
  String get common_disable => 'Leteteszt';

  @override
  String get common_reboot => 'Újraindítás';

  @override
  String get common_loading => 'Betöltés...';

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
  String get scanner_title => 'MeshCore nyitott';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpScreenTitle => 'TCP-n keresztül kapcsolódjon';

  @override
  String get tcpHostLabel => 'IP-cím';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Múzeum';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected =>
      'Adja meg a célpontot, majd kapcsolja össze.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Kapcsolat a $endpoint-hez...';
  }

  @override
  String get tcpErrorHostRequired => 'Az IP-címet meg kell adni.';

  @override
  String get tcpErrorPortInvalid => 'Az érték 1 és 65535 között kell lennie.';

  @override
  String get tcpErrorUnsupported =>
      'A TCP-protokoll nem támogatott ez a platformon.';

  @override
  String get tcpErrorTimedOut => 'A TCP-kapcsolat időtúllépett.';

  @override
  String tcpConnectionFailed(String error) {
    return 'A TCP-kapcsolat sikertelen: $error';
  }

  @override
  String get usbScreenTitle => 'USB-en keresztül csatlakoztassuk';

  @override
  String get usbScreenSubtitle =>
      'Válasszon egy azonosított soros eszközt, és közvetlenül csatlakoztassa a MeshCore-hoz.';

  @override
  String get usbScreenStatus => 'Válasszon egy USB-es eszközt';

  @override
  String get usbScreenNote =>
      'Az USB-es soros kommunikáció a támogatott Android eszközökön és asztali rendszereken is elérhető.';

  @override
  String get usbScreenEmptyState =>
      'Nincs USB eszköz megtalálva. Csatlakoztasson egyet, majd frissítse a rendszert.';

  @override
  String get usbErrorPermissionDenied => 'A USB-es hozzáférés megtagadva.';

  @override
  String get usbErrorDeviceMissing =>
      'Az kiválasztott USB eszköz már nem elérhető.';

  @override
  String get usbErrorInvalidPort => 'Válasszon egy érvényes USB-eszközt.';

  @override
  String get usbErrorBusy =>
      'Egy másik USB-csatlakozás kérése már folyamatban van.';

  @override
  String get usbErrorNotConnected => 'Nincs csatlakoztatott USB eszköz.';

  @override
  String get usbErrorOpenFailed =>
      'Nem sikerült megnyitni a kiválasztott USB-eszközöt.';

  @override
  String get usbErrorConnectFailed =>
      'Nem sikerült kapcsolatot létesíteni a kiválasztott USB-eszközhöz.';

  @override
  String get usbErrorUnsupported =>
      'Ez a platform nem támogat USB-es soros kommunikációt.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Ebből a verzióból hiányzik az USB soros könyvtár, ezért az USB-eszközök nem nyithatók meg. Telepítse újra a MeshTraxot, vagy jelezze, hogy ez a verzió hibás.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Ez a böngésző nem támogatja a Web Serialt. Használjon Chrome-ot vagy Edge-et HTTPS-en (vagy localhoston) keresztül.';

  @override
  String get usbErrorAlreadyActive => 'Az USB-kapcsolat már be van állítva.';

  @override
  String get usbErrorNoDeviceSelected => 'Nincs kiválasztva USB eszköz.';

  @override
  String get usbErrorPortClosed => 'Az USB-kapcsolat nem aktív.';

  @override
  String get usbErrorConnectTimedOut =>
      'Kapcsolódás sikertelen. Ellenőrizze, hogy a eszköz rendelkezik-e USB-hez tartozó firmware-rel.';

  @override
  String get usbFallbackDeviceName => 'Soros USB-eszköz';

  @override
  String get usbStatus_notConnected => 'Válasszon egy USB-es eszközt';

  @override
  String get usbStatus_connecting => 'USB eszközhez való csatlakozás...';

  @override
  String get usbStatus_searching => 'USB eszközök keresése...';

  @override
  String usbConnectionFailed(String error) {
    return 'USB-kapcsolat sikertelen: $error';
  }

  @override
  String get scanner_scanning => 'Készülékek keresése...';

  @override
  String get scanner_connecting => 'Kapcsolódás...';

  @override
  String get scanner_disconnecting => 'Kapcsolat megszakad...';

  @override
  String get scanner_notConnected => 'Nem csatlakozva';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Kapcsolódik a $deviceName-hez';
  }

  @override
  String get scanner_showAllDevices => 'Minden Bluetooth-eszköz megjelenítése';

  @override
  String get scanner_showMeshCoreOnly => 'Csak MeshCore rádiók megjelenítése';

  @override
  String get scanner_radioNotResponding =>
      'A rádió nem válaszol. Lehet, hogy párosítani kell: nyissa meg a Bluetooth-beállításokat, adja hozzá a rádiót, és írja be a PIN-kódját, majd próbálja újra.';

  @override
  String get scanner_pairingFailed =>
      'A Bluetooth-párosítás megszakadt vagy sikertelen volt. Ellenőrizze, hogy semmi más (például a telefonja) ne csatlakozzon a rádióhoz, majd próbálja újra, és írja be a PIN-kódját.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Kapcsolódás sikertelen: $error';
  }

  @override
  String get scanner_stop => 'Megállj';

  @override
  String get scanner_scan => 'Szkenálás';

  @override
  String get scanner_scanFromImage => 'Beolvasás képről';

  @override
  String get scanner_noQrFoundInImage =>
      'Nem található érvényes QR-kód a képen';

  @override
  String get scanner_bluetoothOff => 'A Bluetooth kikapcsolva';

  @override
  String get scanner_bluetoothOffMessage =>
      'Kérjük, kapcsolja be a Bluetooth-ot, hogy eszközök keresése lehessen.';

  @override
  String get scanner_chromeRequired => 'Chrome böngésző szükséges';

  @override
  String get scanner_chromeRequiredMessage =>
      'Ez az alkalmazás a Bluetooth funkcióhoz Google Chrome-ot vagy Chromium alapú böngészőt igényel.';

  @override
  String get scanner_enableBluetooth => 'Engedje be a Bluetooth funkciót';

  @override
  String get device_quickSwitch => 'Gyors váltás';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Állapotfelmérés';

  @override
  String get healthCheck_subtitle =>
      'Az alkalmazás és a rádió beállításainak ellenőrzése';

  @override
  String get healthCheck_running => 'Beállítások ellenőrzése…';

  @override
  String get healthCheck_waitingForSync =>
      'A rádió még szinkronizál. Az ellenőrzés akkor indul, amikor végzett.';

  @override
  String get healthCheck_noRadio =>
      'Nincs csatlakoztatott rádió, ezért a beállításait nem ellenőriztük.';

  @override
  String get healthCheck_partial =>
      'A rádió néhány beállítását nem sikerült kiolvasni, ezért ezek az eredmények elavultak lehetnek. Ellenőrizze újra egy kis idő múlva.';

  @override
  String get healthCheck_allClear => 'Minden rendben van.';

  @override
  String get healthCheck_problems => 'Problémák';

  @override
  String get healthCheck_suggestions => 'Javaslatok';

  @override
  String get healthCheck_tips => 'Tippek';

  @override
  String healthCheck_passed(int count) {
    return 'Sikeres ellenőrzések: $count';
  }

  @override
  String get healthCheck_runAgain => 'Újraellenőrzés';

  @override
  String get healthCheck_fix => 'Javítás';

  @override
  String get healthCheck_fixFailed =>
      'A módosítás nem sikerült. Ellenőrizze a rádiókapcsolatot, és próbálja újra.';

  @override
  String get healthCheck_openFailed =>
      'Ezt a beállítási oldalt nem sikerült megnyitni. Módosítsa az eszköz beállításaiban.';

  @override
  String get healthCheck_hide => 'Ne jelenjen meg többé';

  @override
  String healthCheck_showHidden(int count) {
    return 'Rejtett találatok megjelenítése: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Összes javítása ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Elvégzi ezeket a módosításokat?';

  @override
  String get healthCheck_promptTitle => 'Futtat állapotfelmérést?';

  @override
  String get healthCheck_promptBody =>
      'Nézze meg, mi működhetne jobban az alkalmazás és a rádió beállításaiban, például hogyan kaphat kevesebb értesítést.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Nézze meg, mi működhetne jobban az alkalmazás és a rádió beállításaiban.';

  @override
  String get healthCheck_promptRun => 'Felmérés indítása';

  @override
  String get healthCheck_promptLater => 'Most nem';

  @override
  String get settings_title => 'Beállítások';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'A TRAX mód be van kapcsolva';

  @override
  String get trax_isOff => 'A TRAX mód ki van kapcsolva';

  @override
  String get trax_intro =>
      'A rádióját a csoport frekvenciájára állítja. A szokásos mesh hálózat nem hallja, amíg ki nem lép.';

  @override
  String get trax_now => 'Most';

  @override
  String get trax_inTrax => 'TRAX módban';

  @override
  String get trax_repeatOn => '„Autonóm rendszer újra” bekapcsolva';

  @override
  String get trax_savedNote =>
      'A „Kilépés a TRAX-ból” visszaállítja a beállításait.';

  @override
  String trax_until(String time) {
    return 'Eddig: $time';
  }

  @override
  String get trax_noEnd => 'Adja meg a túra végét a TRAX beállításokban.';

  @override
  String get trax_tellsNot => 'Nem szól a csoportnak.';

  @override
  String get trax_noChannel =>
      'Válasszon túracsatornát a TRAX beállításokban, vagy kapcsolja ki a „Szólj a csoportnak” lehetőséget.';

  @override
  String get trax_trailhead =>
      'A kiindulópontnál váltson, amint a rádiónak van GPS-pozíciója.';

  @override
  String get trax_settings => 'TRAX beállítások';

  @override
  String get trax_switch => 'Váltás TRAX-ra';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hallható a TRAX-on ($count): $names',
      zero: 'Még senki sem hallható a TRAX-on',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Ellenőrzés újra';

  @override
  String get trax_noSaved =>
      'Nincs mentett beállítás ezen a telefonon: a „Kilépés a TRAX-ból” megkérdezi, melyik előbeállításra térjen vissza.';

  @override
  String get trax_leave => 'Kilépés a TRAX-ból';

  @override
  String get trax_unsupported =>
      'A rádió firmware-e nem tud továbbítani másoknak. Frissítse a TRAX mód használatához.';

  @override
  String get trax_stepTelling => 'Szólás a csoportnak…';

  @override
  String get trax_stepSwitching => 'Váltás…';

  @override
  String get trax_stepChecking => 'Csoportellenőrzés küldése…';

  @override
  String get trax_stepLeaving => 'Kilépés…';

  @override
  String get trax_errorBusy =>
      'A rádió még elfoglalt. Próbálja újra egy pillanat múlva.';

  @override
  String get trax_errorRefused =>
      'A rádió nem fogadta el a beállításokat. Semmi sem változott.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Ez a rádió nem tud továbbítani $mhz MHz-en.';
  }

  @override
  String get trax_unconfirmed =>
      'A TRAX üzenet nincs megerősítve. Szóljon a csoportnak más módon.';

  @override
  String get trax_preset => 'Előbeállítás';

  @override
  String get trax_presetMesh => 'A mesh hálózaté';

  @override
  String get trax_presetLongRange => 'Nagy hatótáv';

  @override
  String get trax_presetLongRangeHint =>
      'Valamivel messzebbre ér; az üzenetek ~3× tovább tartanak.';

  @override
  String get trax_tripChannel => 'Túracsatorna';

  @override
  String get trax_tripChannelHint => 'Csak privát csatornák';

  @override
  String get trax_none => 'Nincs';

  @override
  String get trax_tripEnds => 'A túra vége';

  @override
  String get trax_notSet => 'Nincs megadva';

  @override
  String get trax_tellGroup => 'Szólj a csoportnak';

  @override
  String get trax_tellGroupHint =>
      'Közzéteszi a túracsatornán; a többiek egy koppintással követik.';

  @override
  String get trax_keepTrack => 'Nyomvonalam megőrzése';

  @override
  String get trax_keepTrackHint =>
      'Milyen messzire nyúlik vissza a vonala, Önnek és a túrának. A régebbi részek minden telefonon törlődnek.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours óra';
  }

  @override
  String get trax_keepTrackWeek => '1 hét';

  @override
  String get trax_icon => 'Az Ön ikonja';

  @override
  String get trax_iconHint => 'Így látja Önt a túra a térképen.';

  @override
  String get trax_iconHike => 'Túrázás';

  @override
  String get trax_iconVehicle => 'Jármű';

  @override
  String get trax_iconBoat => 'Hajó';

  @override
  String get trax_iconMotorcycle => 'Motorkerékpár';

  @override
  String get trax_iconBicycle => 'Kerékpár';

  @override
  String get trax_iconAircraft => 'Repülő';

  @override
  String get trax_iconCamp => 'Tábor';

  @override
  String trax_followBody(String name, String time) {
    return '$name TRAX módra váltott eddig: $time. Ön is vált?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'A rádióját erre állítja: $settings. A szokásos mesh hálózat nem hallja, amíg ki nem lép.';
  }

  @override
  String get trax_switchToo => 'Én is váltok';

  @override
  String get trax_notNow => 'Most nem';

  @override
  String trax_leaveBody(String name) {
    return '$name kilép a TRAX módból. Ön is kilép?';
  }

  @override
  String get trax_leaveToo => 'Én is kilépek';

  @override
  String get trax_stillOn => 'Még TRAX módban van. Kilép?';

  @override
  String get trax_pickPreset => 'Melyik előbeállításra térjen vissza?';

  @override
  String get trax_pickPresetHint =>
      'Ezen a telefonon nincs mentett beállítás ehhez a rádióhoz: egy másik telefon váltotta át.';

  @override
  String trax_cardOn(String name) {
    return '$name TRAX módra váltott';
  }

  @override
  String trax_cardOff(String name) {
    return '$name kilép a TRAX módból';
  }

  @override
  String get trax_cardYouOn => 'TRAX módra váltott';

  @override
  String get trax_cardYouOff => 'Kilépett a TRAX módból';

  @override
  String get trax_youreOn => 'Ön a TRAX-on van';

  @override
  String get trax_ended => 'Véget ért';

  @override
  String get trax_notificationText =>
      'A szokásos mesh hálózat nem hallja. Nyissa meg a MeshTraxot a kilépéshez.';

  @override
  String get trax_endedTitle => 'A túrája véget ért';

  @override
  String get trax_endedText =>
      'Még TRAX módban van: a szokásos mesh hálózat nem hallja.';

  @override
  String get trip_members => 'A túra tagjai';

  @override
  String get trip_pickChannel => 'Válasszon túracsatornát: aki ott ír, tag.';

  @override
  String get trip_noPosts => 'A túracsatornán még senki sem írt.';

  @override
  String get trip_notContact => 'Nem kapcsolat ezen a rádión';

  @override
  String get trip_canAsk => 'Megkérdezheti a rádióját';

  @override
  String get trip_addMember => 'Tag hozzáadása';

  @override
  String get trip_askMyRadio => 'A tagok megkérdezhetik a rádiómat';

  @override
  String get trip_askMyRadioHint =>
      'Hol van, és az akkuja. Bekapcsolja a GPS-t. Akkor ér véget, amikor a túra után kilép a TRAX-ból.';

  @override
  String trip_shareOff(String setting) {
    return 'A(z) $setting ki van kapcsolva: a tagok nem kérdezhetnek.';
  }

  @override
  String get trip_advertsHint =>
      'TRAX módban. Bárki a hatótávon belül elolvashatja.';

  @override
  String get trip_sosTitle => 'Szóljon az SOS Ne zavarjanak módban is?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on/$total a TRAX-on';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: még nem hallható';
  }

  @override
  String trip_asking(String name) {
    return '$name: a rádiója megkérdezése…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: nincs válasz';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'A helyzete $minutes percenként megy a túrának.';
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
      'A rádió firmware-e nem tudja elküldeni a helyzetét a túrának. Frissítse.';

  @override
  String get trax_locationsNoChannel =>
      'Válasszon túracsatornát a TRAX beállításokban a helyzetek megosztásához.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: még nincs helyzet';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Frissítse a MeshTraxot, hogy lássa: $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Frissítse a MeshTraxot, hogy lásson valakit ezen a túrán';

  @override
  String get trax_mayBeOld => 'lehet, hogy régi';

  @override
  String get trax_askTrack => 'Nyomvonal kérése';

  @override
  String trax_trackAsked(String time) {
    return 'Nyomvonal kérve: $time';
  }

  @override
  String get trax_group => 'TRAX csoport';

  @override
  String get trax_tripChannelLocation =>
      'TRAX módban a helyzete erre a csatornára megy.';

  @override
  String get map_lastHeard => 'Utoljára hallva';

  @override
  String get map_fromYou => 'Öntől';

  @override
  String get map_heading => 'Irány';

  @override
  String get map_speed => 'Sebesség';

  @override
  String get map_notMoving => 'Nem mozog';

  @override
  String map_notMovingSince(String time, int minutes) {
    return '$time óta ($minutes perc)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Nem mozog $minutes perce';
  }

  @override
  String get map_elevation => 'Magasság';

  @override
  String get map_radioBattery => 'A rádió akkuja';

  @override
  String get settings_deviceInfo => 'A készülék információi';

  @override
  String get settings_appSettings => 'Alkalmazási beállítások';

  @override
  String get settings_appSettingsSubtitle =>
      'Értesítések, üzenetküldés és térképi beállítások';

  @override
  String get settings_nodeSettings => 'Műközép beállítások';

  @override
  String get settings_nodeName => 'Vonal neve';

  @override
  String get settings_nodeNameNotSet => 'Nem megállapított';

  @override
  String get settings_nodeNameHint => 'Adja meg a csomópont nevét';

  @override
  String get settings_nodeNameUpdated => 'Neve frissítve';

  @override
  String get blePin_title => 'Bluetooth PIN-kód';

  @override
  String get blePin_default => 'A rádió alapértelmezése';

  @override
  String get blePin_defaultSubtitle =>
      'Véletlenszerű a kijelzőjén, vagy 123456, ha nincs kijelzője';

  @override
  String get blePin_fixed => 'Rögzített PIN-kód';

  @override
  String get blePin_hint => '6 számjegy';

  @override
  String get blePin_noLeadingZero => 'Nem kezdődhet 0-val';

  @override
  String get blePin_rebootNote => 'A rádió újraindítás után használja.';

  @override
  String get blePin_saved =>
      'PIN-kód mentve. A rádió újraindítás után használja.';

  @override
  String get blePin_failed => 'Nem sikerült menteni a PIN-kódot';

  @override
  String get bleName_title => 'Bluetooth-név';

  @override
  String get bleName_label => 'Név';

  @override
  String get bleName_help =>
      'Ezen a néven látszik a rádió, amikor Bluetooth-on keresi. Hagyja üresen, ha a rádió alapértelmezett nevét szeretné. A rádió újraindítás után használja. Egy saját nevű rádió csak bekapcsolt szűrőgombbal jelenik meg a keresésben.';

  @override
  String get bleName_badChars =>
      'A név nem tartalmazhat [ ] \\ : , ? vagy * karaktert';

  @override
  String get bleName_tooLong => 'Ez a név túl hosszú';

  @override
  String get bleName_saved => 'Név mentve. A rádió újraindítás után használja.';

  @override
  String get bleName_failed => 'A rádió nem fogadta el a nevet';

  @override
  String get buzzer_title => 'Hangjelző';

  @override
  String get buzzer_subtitle =>
      'A rádió sípol, ha üzenet jön, amíg nincs hozzá csatlakozva alkalmazás';

  @override
  String get buzzer_failed => 'A rádió nem módosította a hangjelzőt';

  @override
  String get settings_radioSettings => 'Rádióbeállítások';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frekvencia, teljesítmény, szélesítési tényező';

  @override
  String get settings_traxSettingsSubtitle =>
      'Hálózaton kívüli előbeállítás, túracsatorna, a túra vége';

  @override
  String get settings_radioSettingsUpdated => 'A rádió beállítások frissítve';

  @override
  String get settings_location => 'Helyszín';

  @override
  String get settings_locationSubtitle => 'GPS koordináták';

  @override
  String get settings_locationUpdated =>
      'A helyzet és a GPS beállítások frissítve';

  @override
  String get settings_locationBothRequired =>
      'Kérjük, adja meg a földrajzi szélességet és hosszúságot.';

  @override
  String get settings_locationInvalid =>
      'Érvénytelen szélesszög vagy hosszszög.';

  @override
  String get settings_locationGPSEnable => 'GPS engedélyezve';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Lehetővé teszi, hogy a GPS automatikusan frissítse a helyzetet.';

  @override
  String get settings_latitude => 'Nyugat-–––––––––––––––––––––––––––––––';

  @override
  String get settings_longitude => 'hosszúság';

  @override
  String get settings_contactSettings => 'Kapcsolat beállítások';

  @override
  String get settings_contactSettingsSubtitle =>
      'Beállítások, amelyek meghatározzák, hogyan lehet új kapcsolatokat hozzáadni.';

  @override
  String get settings_privacyMode => 'Adatvédelem mód';

  @override
  String get settings_privacyModeSubtitle =>
      'Elrejtsük a nevét/a helyszínt az űrianyagokban';

  @override
  String get settings_privacyModeToggle =>
      'Engedje be a privát üzemmódot, hogy elrejtse a nevét és a helyét az online hirdetésekben.';

  @override
  String get settings_privacyModeEnabled => 'Adatvédelem mód beállítva';

  @override
  String get settings_privacyModeDisabled => 'Adatvédelem mód kikapcsolva';

  @override
  String get settings_privacy => 'Adatvédelem beállítások';

  @override
  String get settings_privacySubtitle =>
      'Ellenőrizd, hogy milyen információkat osztanak meg.';

  @override
  String get settings_privacySettingsDescription =>
      'Válassza ki, hogy az eszközének melyik információkat oszt meg másokkal.';

  @override
  String get settings_denyAll => 'Elutasítom';

  @override
  String get settings_allowByContact =>
      'Lehetővé teszi a kapcsolatok kezelését';

  @override
  String get settings_allowAll => 'Engedje meg mindent';

  @override
  String get settings_telemetryBaseMode => 'Adatkapcsolati alapállapot';

  @override
  String get settings_telemetryLocationMode => 'Adatkapcsolási helyszín mód';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Adatkapcsolati környezeti mód';

  @override
  String get settings_advertLocation => 'Reklám megjelenési hely';

  @override
  String get settings_advertLocationSubtitle =>
      'A hirdetés tartalmazza a helyszínt.';

  @override
  String get settings_telemetryModeUpdated => 'A telemetriamód frissítve';

  @override
  String get settings_actions => 'Tevékenységek';

  @override
  String get settings_sendAdvertisement => 'Hirdetés küldése';

  @override
  String get settings_sendAdvertisementSubtitle => 'A nyilvános megjelenés';

  @override
  String get settings_advertisementSent => 'Hirdetés elküldve';

  @override
  String get settings_syncTime => 'Szinkronizációs idő';

  @override
  String get settings_syncTimeSubtitle =>
      'Állítsa a készülék időzítését a telefon időjére';

  @override
  String get settings_timeSynchronized => 'Időben szinkronizált';

  @override
  String get settings_refreshContacts => 'Újraindítsd a kapcsolatok listát';

  @override
  String get settings_refreshContactsSubtitle =>
      'Újra töltse a kontaktlista-adatokat a készülékről';

  @override
  String get settings_rebootDevice => 'Újraindítás';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Indítsa újra a MeshCore eszközt.';

  @override
  String get settings_rebootDeviceConfirm =>
      'Biztosan szeretné újraindítani a készüléket? Ebben az esetben a kapcsolat megszűnik.';

  @override
  String get settings_debug => 'Hibakeresés';

  @override
  String get settings_bleDebugLog => 'BLE hibaelhárítási napló';

  @override
  String get settings_bleDebugLogSubtitle =>
      'BLE parancsok, válaszok és alapvető adatok';

  @override
  String get settings_appDebugLog => 'App-debug log';

  @override
  String get settings_appDebugLogSubtitle => 'Programozási hibajelzések';

  @override
  String get settings_exportDatabase => 'Üzenetadatbázis exportálása';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Az összes csevegés és kapcsolat másolata hibakereséshez. Tartsa privátként.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Adatbázis mentve ide: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Az exportálás sikertelen: $error';
  }

  @override
  String get settings_about => 'Ról';

  @override
  String get remoteBench_pill => 'Távoli tesztpad';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax $version verzió';
  }

  @override
  String get settings_aboutLegalese =>
      '2026-os MeshCore nyílt forráskódú projekt';

  @override
  String get settings_aboutDescription =>
      'Egy nyílt forráskódú Flutter kliens a MeshCore LoRa hálózati eszközök számára.';

  @override
  String get settings_reportBug => 'Hiba bejelentése';

  @override
  String get settings_reportBugSubtitle => 'Hibajelentést nyit a GitHubon';

  @override
  String get settings_infoName => 'Név';

  @override
  String get settings_infoId => 'Az azonosító';

  @override
  String get settings_infoStatus => 'Állapot';

  @override
  String get settings_infoBattery => 'Akku';

  @override
  String get settings_infoPublicKey => 'Nyelvkönyv';

  @override
  String get settings_infoContactsCount => 'Kapcsolatok száma';

  @override
  String get settings_infoChannelCount => 'Csatorna száma';

  @override
  String get settings_presets => 'Előre beállított beállítások';

  @override
  String get settings_presetSaveAs => 'Mentés előbeállításként';

  @override
  String get settings_presetName => 'Név';

  @override
  String get settings_presetNameTaken => 'Már van ilyen nevű előbeállítás';

  @override
  String get settings_presetDelete => 'Előbeállítás törlése';

  @override
  String get settings_frequency => 'Frekvencia (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 – 2500,0';

  @override
  String get settings_frequencyInvalid =>
      'Érvénytelen frekvencia (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Kapacitás';

  @override
  String get settings_spreadingFactor => 'Terjesztési tényező';

  @override
  String get settings_codingRate => 'Kódolási sebesség';

  @override
  String get settings_txPower => 'TX teljesítmény (dBm)';

  @override
  String get settings_txPowerInvalid => 'Érvénytelen TX teljesítmény';

  @override
  String get settings_clientRepeat => 'Autonóm rendszer újra';

  @override
  String get settings_clientRepeatSubtitle =>
      'Engedje, hogy ez a eszköz mások számára is ismételje a hálózati csomagokat.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'A hálózat nélküli kommunikációhoz 433, 869 vagy 918 MHz frekvenciát igényel.';

  @override
  String settings_error(String message) {
    return 'Hiba: $message';
  }

  @override
  String get appSettings_title => 'Alkalmazási beállítások';

  @override
  String get appSettings_appearance => 'Megjelenés';

  @override
  String get appSettings_theme => 'Téma';

  @override
  String get appSettings_themeSystem => 'Alapértékek';

  @override
  String get appSettings_themeLight => 'Világítás';

  @override
  String get appSettings_themeDark => 'Sötét';

  @override
  String get appSettings_language => 'Nyelv';

  @override
  String get appSettings_languageSystem => 'Alapértékek';

  @override
  String get appSettings_languageEn => 'Angol';

  @override
  String get appSettings_languageFr => 'Francia';

  @override
  String get appSettings_languageEs => 'Spanyol';

  @override
  String get appSettings_languageDe => 'Német';

  @override
  String get appSettings_languagePl => 'Lengyel';

  @override
  String get appSettings_languageSl => 'szlovén nyelv';

  @override
  String get appSettings_languagePt => 'Portugál';

  @override
  String get appSettings_languageIt => 'Olasz';

  @override
  String get appSettings_languageZh => 'Kínai';

  @override
  String get appSettings_languageSv => 'Svéd';

  @override
  String get appSettings_languageNl => 'Hollandi';

  @override
  String get appSettings_languageSk => 'Szlovén nyelvre fordítás';

  @override
  String get appSettings_languageBg => 'Bulgár';

  @override
  String get appSettings_languageRu => 'Orosz';

  @override
  String get appSettings_languageUk => 'Украинский';

  @override
  String get appSettings_enableMessageTracing =>
      'Engedje meg a üzenetek nyomon követését';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Adja meg a üzenetek részletes útvonal- és időzítési adatokat.';

  @override
  String get appSettings_senderNameColors => 'Színes feladónevek';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Minden csatornán küldő saját névszínt kap. Kikapcsolva mindenki a téma színét kapja.';

  @override
  String get appSettings_mutedCount =>
      'Olvasatlanok száma némított csevegéseknél';

  @override
  String get colorName_red => 'Piros';

  @override
  String get colorName_grey => 'Szürke';

  @override
  String get colorName_blue => 'Kék';

  @override
  String get colorName_teal => 'Kékeszöld';

  @override
  String get colorName_green => 'Zöld';

  @override
  String get colorName_amber => 'Borostyánsárga';

  @override
  String get colorName_orange => 'Narancssárga';

  @override
  String get colorName_pink => 'Rózsaszín';

  @override
  String get colorName_purple => 'Lila';

  @override
  String get colorName_indigo => 'Indigó';

  @override
  String get colorName_brown => 'Barna';

  @override
  String get appSettings_showTextFormatting => 'Szövegformázás megjelenítése';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown az üzenetekben: **félkövér**, *dőlt*, ||spoiler||, címsorok, listák és linkek. Más MeshCore alkalmazások a nyers karaktereket mutatják.';

  @override
  String get appSettings_notifications => 'Értesítések';

  @override
  String get appSettings_enableNotifications => 'Engedélyezze az értesítéseket';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Kapjon értesítéseket üzenetekről és hirdetésekről.';

  @override
  String get appSettings_notificationPermissionDenied =>
      'A értesítési engedély megtagadva';

  @override
  String get appSettings_notificationsEnabled =>
      'A figyelmeztetések engedélyezve';

  @override
  String get appSettings_notificationsDisabled =>
      'A figyelmeztetések kikapcsolva';

  @override
  String get appSettings_messageNotifications => 'Üzenet értesítések';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'A figyelmeztetést megjelenítve, amikor új üzenet érkezik';

  @override
  String get appSettings_channelMessageNotifications =>
      'Csatorna-üzenetek értesítése';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'A figyelmeztetést megjelenítve, amikor új üzenet érkezik a csatornáról';

  @override
  String get appSettings_advertisementNotifications => 'Reklám értesítések';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'A figyelmeztetést megjelenítve, amikor új csomópontok kerülnek felfedezésre.';

  @override
  String get appSettings_messaging => 'Üzenetek küldése';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Közvetlen üzenet max. kísérletszáma';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Küldési kísérletek, mielőtt egy közvetlen üzenet vagy szobabejegyzés sikertelennek minősül. Az első kísérletek az ismert útvonalakon mennek; a többi elárasztással.';

  @override
  String get appSettings_messageWaitLimit => 'Várakozás repeaterre';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Mennyi ideig várjon egy közvetlen üzenet olyan repeaterre, amely hallja a rádióját, mielőtt sikertelen lesz.';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count perc';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count óra';
  }

  @override
  String get appSettings_maxChannelMessageRetries =>
      'Csatornaüzenet max. újraküldése';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Ennyiszer próbálja újra, amíg legalább egy ismétlést nem hall';

  @override
  String get appSettings_heardCheck => 'Küldések ellenőrzése megfigyelőknél';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Csatornaüzenet újraküldése előtt megkérdez egy megfigyelő szervert, hogy hallották-e';

  @override
  String get appSettings_heardServer => 'Megfigyelő szerver';

  @override
  String get appSettings_heardServerNotSet => 'Nincs beállítva';

  @override
  String get appSettings_heardServerAbout =>
      'A megfigyelők olyan rádiók, amelyek jelentik egy szervernek, amit hallanak. A MeshTrax minden elküldött csatornaüzenetből egy ujjlenyomatot küld ennek a szervernek, a szövegét soha. A szerver látja az internetcímedet és azt, hogy mikor küldtél.';

  @override
  String get appSettings_heardServerOther => 'Más cím';

  @override
  String get appSettings_heardServerAddress => 'Szerver címe';

  @override
  String get appSettings_heardServerChecking => 'Szerver ellenőrzése…';

  @override
  String get appSettings_heardServerNoAnswer => 'Nincs válasz erről a címről';

  @override
  String get appSettings_heardServerSaveAnyway => 'Mentés mégis';

  @override
  String get appSettings_heardServerAnswered => 'A szerver válaszolt';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Megváltozott a megfigyelő szerver';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Az észak-kaliforniai megfigyelő szerver új címe: $server. A MeshTrax mostantól ott ellenőrzi a küldéseidet. Más nem változik.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count megfigyelő hallotta',
      one: '1 megfigyelő hallotta',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'közvetlenül';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count átjátszón át',
      one: '1 átjátszón át',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Akku';

  @override
  String get appSettings_batteryChemistry => 'Aakkum töltés kémia';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Beállítások $deviceName-hez';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Csatlakozzon egy eszközhez, hogy kiválassza';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2 V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6–3,65 V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2 V)';

  @override
  String get appSettings_mapDisplay => 'Térkép megjelenítése';

  @override
  String get appSettings_showRepeaters => 'Megismétlés';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'A térképen megjelenítsük a repeater-eket.';

  @override
  String get appSettings_showChatNodes => 'Megjeleníts kommunikációs pontokat';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'A chat-szobákat megjelenítsük a térképen';

  @override
  String get appSettings_showOtherNodes => 'Mutasson további csomópontokat';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Mutassa meg a többi hálózati elemet a térképen';

  @override
  String get appSettings_timeFilter => 'Időbeli szűrés';

  @override
  String get appSettings_timeFilterShowAll =>
      'Mutassa meg az összes csomópontot';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Mutasson az utolsó $hours órából származó adatokat.';
  }

  @override
  String get appSettings_mapTimeFilter => 'Térkép időszűrő';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Megjeleníts olyan węzveket, amelyek a következő területen lettek felfedezve:';

  @override
  String get appSettings_allTime => 'Minden időpont';

  @override
  String get appSettings_lastHour => 'Az utolsó óra';

  @override
  String get appSettings_last6Hours => 'Az utóban 6 óra';

  @override
  String get appSettings_last24Hours => 'Az utóbbi 24 óra';

  @override
  String get appSettings_lastWeek => 'A múlt héten';

  @override
  String get appSettings_unitsTitle => 'Egységek';

  @override
  String get appSettings_unitsMetric => 'Méter (m / kilométer)';

  @override
  String get appSettings_unitsImperial => 'Királyi (láb / mérföld)';

  @override
  String get appSettings_debugCard => 'Hibakeresés';

  @override
  String get appSettings_appDebugLogging =>
      'App-ban történő hibakereséshez használt naplózás';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Log alkalmazás hibaelhárítási üzenetek';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Az alkalmazás hibaelhárítási naplózás engedélyezve';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Az alkalmazás hibaelhárítási naplózatának bekapcsolása kiküszöbölve';

  @override
  String get appSettings_incrementalContactSync =>
      'Növekményes kapcsolatszinkronizálás';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Újracsatlakozáskor csak a legutóbb óta megváltozott kapcsolatokat kéri le a rádiótól';

  @override
  String get contacts_title => 'Kapcsolatok';

  @override
  String get contacts_noContacts => 'Jelenleg még nincs kapcsolat.';

  @override
  String get contacts_shareMyQrCode => 'Saját QR-kód megosztása';

  @override
  String get contacts_shareQrCodeDesc =>
      'Mások beolvashatják, hogy felvegyék Önt kapcsolatként';

  @override
  String get contacts_contactsWillAppear =>
      'A kapcsolatok megjelennek, amikor a eszközök hirdetnek.';

  @override
  String get contacts_unread => 'Olvasatlan';

  @override
  String get contacts_searchContactsNoNumber => 'Kapcsolatok keresése...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Keresés $number-ban $str…';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Keresés $number$str... Kedvencek';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Search $number$str Users...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Keresés $number-on, $str típusú adóállomások között...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Keresés $number-ban $str...';
  }

  @override
  String get contacts_noUnreadContacts => 'Nincs olvasatlan üzenetek';

  @override
  String get contacts_noContactsFound =>
      'Nincs megtalálva semmilyen kapcsolat vagy csoport.';

  @override
  String get contacts_deleteContact => 'Kapcsolattól töröl';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Biztosan törölni szeretné: $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return '$contactName kapcsolat törölve.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Nem sikerült törölni: $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Egy kapcsolat sem felel meg a szűrőnek.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Hogy töröljem a $contactName nevű személyt a kontaktlistából?';
  }

  @override
  String get contacts_manageRepeater => 'Ellenőriző eszköz kezelése';

  @override
  String get contacts_manageRoom => 'A szobai szerver kezelése';

  @override
  String get contacts_roomLogin => 'Szoba szerverbe való bejelentkezés';

  @override
  String get contacts_openChat => 'Nyitott beszélgetés';

  @override
  String get contacts_editGroup => 'Edit csoport';

  @override
  String get contacts_deleteGroup => 'Csoport törlése';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Hogy töröljem a \"$groupName\"-t?';
  }

  @override
  String get contacts_newGroup => 'Új csoport';

  @override
  String get contacts_groupName => 'Csoport neve';

  @override
  String get contacts_groupNameRequired =>
      'A csoportnak meg kell adni a nevét.';

  @override
  String get contacts_groupNameReserved => 'Ez a csoportnév foglalt';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'A \"$name\" nevű csoport már létezik.';
  }

  @override
  String get contacts_filterContacts => 'Szűrj kontaktokat...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Nincs találat a megadott szűrés alapján.';

  @override
  String get contacts_noMembers => 'Nincsenek tagok';

  @override
  String get contacts_lastSeenNow => 'utóbbi időben';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes perc';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Kb. 1 óra';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours óra';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Kb. 1 nap';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days days';
  }

  @override
  String get contact_info => 'Kapcsolattartási információk';

  @override
  String get contact_settings => 'Kapcsolat beállítások';

  @override
  String get contact_telemetry => 'Adatvisszaadás';

  @override
  String radioAsk_title(String name) {
    return '$name rádiójának lekérdezése';
  }

  @override
  String get radioAsk_menuSubtitle => 'Kikapcsolt telefonnal is működik';

  @override
  String get radioAsk_waiting => 'Várakozás egy másik lekérdezésre';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Lekérdezés… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Újra ellenőrzés… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Újra ellenőrzés: $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return '$name rádiója · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Nincs GPS-pozíció';

  @override
  String get radioAsk_noFix => 'Lehet, hogy régi: nincs GPS-jel';

  @override
  String get radioAsk_unchanged =>
      'Lehet, hogy régi: 1 perc alatt nem változott';

  @override
  String get radioAsk_notChecked => 'A második lekérdezés nem sikerült';

  @override
  String get radioAsk_noAnswer => 'Nincs válasz';

  @override
  String get radioAsk_showOnMap => 'Megjelenítés a térképen';

  @override
  String get radioAsk_askAgain => 'Újra lekérdezés';

  @override
  String get radioAsk_trackAsked =>
      'A telefonjától is kértük a nyomvonalát; megjelenik a térképen.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return '$name rádiója · $time';
  }

  @override
  String get contact_nickname => 'Becenév';

  @override
  String get contact_fullName => 'Teljes név';

  @override
  String get contact_note => 'Jegyzet';

  @override
  String get contact_nameAndNoteHint =>
      'Ezen az eszközön és a rádió mentéseiben marad. Soha nem kerül elküldésre.';

  @override
  String get contact_lastSeen => 'Utoljára, amikor látták';

  @override
  String get contact_clearChat => 'Csevegés törlése';

  @override
  String get contact_teleBase => 'Adatgyűjtő központ';

  @override
  String get contact_teleBaseSubtitle =>
      'Engedje meg a akkumulátor töltöttségi szintjének és alapvető adatoknak megosztását.';

  @override
  String get contact_teleLoc => 'Adatkapcsolati helyszín';

  @override
  String get contact_teleLocSubtitle => 'Engedje meg a helyadatok megosztását';

  @override
  String get contact_teleEnv => 'Adatkapcsolati környezet';

  @override
  String get contact_teleEnvSubtitle =>
      'Engedje meg az érzékelő adatok megosztását';

  @override
  String get contacts_publicKey => 'Nyilvános kulcs';

  @override
  String get channels_title => 'Csatornák';

  @override
  String get channels_noChannelsConfigured => 'Nincs konfigurált csatorna.';

  @override
  String get channels_addPublicChannel => 'Hozzon létre nyilvános csatornát';

  @override
  String get channels_searchChannels => 'Keresési opciók...';

  @override
  String get channels_noChannelsFound => 'Nincs megtalálható csatorna';

  @override
  String channels_channelIndex(int index) {
    return '$index-os csatorna';
  }

  @override
  String get channels_hashtagChannel => 'Hashtag-ok közössége';

  @override
  String get channels_public => 'A nyilvánosság számára';

  @override
  String get channels_private => 'Személyes';

  @override
  String get channels_publicChannel => 'Össztávos csatorna';

  @override
  String get channels_privateChannel => 'Személyes csatorna';

  @override
  String get channels_editChannel => 'Csatorna szerkesztése';

  @override
  String get channels_shareChannel => 'Csatorna megosztása';

  @override
  String get channels_shareChannelInstructions =>
      'Olvassa be a QR-kódot a csatorna hozzáadásához.';

  @override
  String get channels_secretKey => 'Titkos kulcs';

  @override
  String get channels_meshcoreUri => 'MeshCore-URI';

  @override
  String get channels_shareChannelWarning =>
      'Figyelem: aki beolvassa ezt a QR-kódot, hozzáfér ehhez a csatornához.';

  @override
  String get channels_muteChannel => 'Csendes csatorna';

  @override
  String get channels_unmuteChannel => 'Engedje be a hangot';

  @override
  String get channels_deleteChannel => 'Mozdony törlése';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Biztosan törli a(z) \"$name\" csatornát és az összes üzenetét? Ez nem visszafordítható.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Nem sikerült törölni a \"$name\" nevű csatornát.';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'A \"$name\" nevű csatorna törölve';
  }

  @override
  String get channels_addChannel => 'Csatorna hozzáadása';

  @override
  String get channels_channelIndexLabel => 'Csatorna index';

  @override
  String get channels_channelName => 'Csatorna neve';

  @override
  String get channels_usePublicChannel => 'Használja a nyilvános csatornát';

  @override
  String get channels_standardPublicPsk =>
      'Általános, állami által finanszírozott PSK';

  @override
  String get channels_generateRandomPsk => 'Véletlenszerűen generáljon PSK-t';

  @override
  String get channels_addChannelConfirmation =>
      'Hozzá szeretné adni a következő csatornát?';

  @override
  String get channels_noAvailableChannelSlots => 'Nincs szabad csatornahely.';

  @override
  String get appSettings_mentionNotifications => 'Említési értesítések';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Ha valaki megemlíti Önt vagy válaszol Önnek — némított csatornákon is';

  @override
  String notification_mentionIn(String channelName) {
    return 'Említés itt: $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'A \"$name\" csatorna hozzáadva';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Módosítsd a csatornát $index';
  }

  @override
  String get channels_smazCompression => 'SMAZ kompresszió';

  @override
  String channels_channelUpdated(String name) {
    return 'A $name csatorna frissítve';
  }

  @override
  String get channels_sortBy => 'Szűrés';

  @override
  String get channels_sortManual => 'Használati útmutató';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Legfrissebb üzenetek';

  @override
  String get channels_sortUnread => 'Olvasatlan';

  @override
  String get channels_createPrivateChannel => 'Létrehoz egy privát csatornát';

  @override
  String get channels_createPrivateChannelDesc =>
      'Titkos kulcs segítségével védelem.';

  @override
  String get channels_joinPublicChannel =>
      'Csatlakozzon a nyilvános csatornához';

  @override
  String get channels_joinPublicChannelDesc =>
      'Bárki csatlakozhat ehhez a csatornához.';

  @override
  String get channels_scanQrCode => 'Scanned egy QR-kódot';

  @override
  String get channels_scanQrCodeComingSoon => 'Hamarosan';

  @override
  String get channels_keepCapitals => 'Nagybetűk megtartása';

  @override
  String get chat_noMessages => 'Még nincs üzenet.';

  @override
  String get chat_sendMessage => 'Üzenet küldése';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Küldj üzenetet $contactName-nek';
  }

  @override
  String get chat_sendMessageToStart => 'Küldj egy üzenetet, hogy elindulj!';

  @override
  String get chat_originalMessageNotFound => 'A eredeti üzenet nem található.';

  @override
  String chat_replyingTo(String name) {
    return 'Replying to $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Reply to $name';
  }

  @override
  String get chat_location => 'Helyszín';

  @override
  String get common_copiedToClipboard => 'Vágólapra másolva';

  @override
  String get common_copyToClipboard => 'Másolás a vágólapra';

  @override
  String get chat_typeMessage => 'Írjon üzenetet...';

  @override
  String get chat_searchMessages => 'Üzenetek keresése';

  @override
  String get chat_searchNoMatches => 'Nincs találat';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'A üzenet túl hosszú (a maximális $maxBytes bájt).';
  }

  @override
  String get chat_messageCopied => 'Üzenet másolva';

  @override
  String get chat_copyPath => 'Útvonal másolása';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ugrás',
      one: '1 ugrás',
    );
    return '$sender → nekem, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Útvonal másolva ($count ugrás)',
      one: 'Útvonal másolva (1 ugrás)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Szöveg kijelölése';

  @override
  String get chat_messageDeleted => 'Üzenet törölve';

  @override
  String get chat_sendGif => 'Küldj GIF-ot';

  @override
  String get chat_reply => 'Válasz';

  @override
  String get chat_newMessages => 'ÚJ ÜZENETEK';

  @override
  String get chat_addReaction => 'Hozzon létre reakciót';

  @override
  String get chat_mention => 'Említés';

  @override
  String get dmChannel_menuLabel => 'Közvetlen üzenet';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'DM küldése: $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Ellenőrizze a kulcsot és az utolsó észlelés idejét — a nevek nem egyediek.';

  @override
  String get dmChannel_warningTitle => 'Biztosan ő az?';

  @override
  String get dmChannel_warningBody =>
      'A csatornaneveket mindenki maga választja, és bárki utánozhatja őket. Bármi bizalmas előtt ellenőrizze ennek a kapcsolatnak a nyilvános kulcsát más úton.';

  @override
  String get dmChannel_dontShowAgain => 'Ne jelenjen meg újra';

  @override
  String get batterySleep_title => 'MeshTrax futásban tartása';

  @override
  String get batterySleep_bodySamsung =>
      'A Samsung telefonok az akkumulátor kímélése érdekében elaltatják az alkalmazásokat, ami megszakítja a kapcsolatot a rádióval. Nyissa meg a Beállítások → Alkalmazások → MeshTrax → Akkumulátor menüt, és válassza a Korlátlan lehetőséget. Ellenőrizze az Akkumulátor → Háttérhasználati korlátok részt is, és győződjön meg róla, hogy a MeshTrax nem szerepel az Alvó alkalmazások vagy a Mélyen alvó alkalmazások között.';

  @override
  String get batterySleep_bodyGeneric =>
      'A telefon az akkumulátor kímélése érdekében leállíthatja a MeshTraxot a háttérben, ami megszakítja a kapcsolatot a rádióval. Nyissa meg az akkumulátor-beállításokat, és állítsa a MeshTraxot Korlátlan (vagy Nincs korlátozás) módra. Egyes telefonokon az Automatikus indítást is be kell kapcsolni a MeshTraxhoz.';

  @override
  String get batterySleep_openSettings => 'Beállítások megnyitása';

  @override
  String get batterySleep_notNow => 'Most nem';

  @override
  String get batterySleep_settingsTile => 'MeshTrax futtatása a háttérben';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Ne engedje, hogy a telefon energiatakarékos módja elaltassa a MeshTraxot';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Még nem küldhet DM-et: $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Még nincs meg a kulcsa, és neki is szüksége lesz az Önére a válaszhoz — a kulcsok csak hirdetésekben utaznak. A „Hirdetésem küldése” innen sugározza az Önét. A „Kérés a csatornán” egy kérést ír az üzenetmezőbe, amelyet Ön küldhet el.';

  @override
  String get dmChannel_askInChannel => 'Kérés a csatornán';

  @override
  String get dmChannel_sendMyAdvert => 'Hirdetésem küldése';

  @override
  String get dmChannel_askText =>
      'kérlek, küldj egy hirdetést, hogy DM-et írhassak neked';

  @override
  String get dmChannel_watching =>
      'Figyeljük a hirdetését — itt kérdezzük meg, amikor megérkezik.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name most már elérhető';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Nagyítási szint';

  @override
  String get common_reset => 'Visszaállítás';

  @override
  String get chat_reactionsTitle => 'Reakciók';

  @override
  String get chat_reactionUnknownSender => 'Ismeretlen';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender egy olyan üzenetre reagált, amely nincs ebben a csevegésben';
  }

  @override
  String get chat_me => 'Én';

  @override
  String get emojiCategorySmileys => 'Emoji';

  @override
  String get emojiCategoryGestures => 'Testmozgások';

  @override
  String get emojiCategoryHearts => 'Szívak';

  @override
  String get emojiCategoryObjects => 'Tárgyak';

  @override
  String get gifPicker_title => 'Válasszon egy GIF-et';

  @override
  String get gifPicker_searchHint => 'GIF-ek keresése...';

  @override
  String get gifPicker_poweredBy => 'Forrás: GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Nincsenek GIF-ek megtalálva.';

  @override
  String get gifPicker_failedLoad => 'Nem sikerült betölteni a GIF-fájlokat.';

  @override
  String get gifPicker_failedSearch => 'Nem sikerült a GIF-eket megtalálni.';

  @override
  String get gifPicker_noInternet => 'Nincs internetkapcsolat.';

  @override
  String get debugLog_appTitle => 'App-debug log';

  @override
  String get debugLog_bleTitle => 'BLE hibajelentő napló';

  @override
  String get debugLog_copyLog => 'Másolat napló';

  @override
  String get debugLog_saveLog => 'Napló mentése fájlba';

  @override
  String get debugLog_saved => 'Napló mentve';

  @override
  String get debugLog_saveCancelled => 'Mentés megszakítva';

  @override
  String get debugLog_filterAll => 'Mind';

  @override
  String get debugLog_filterWarnings => 'Figyelmeztetések';

  @override
  String get debugLog_filterErrors => 'Hibák';

  @override
  String get debugLog_clearLog => 'Jelzett napló';

  @override
  String get debugLog_copied => 'Hibajelentő napló másolva';

  @override
  String get debugLog_bleCopied => 'BLE-log másolva';

  @override
  String get debugLog_noEntries =>
      'Jelenleg még nem léteznek hibaelhárítási naplókat.';

  @override
  String get debugLog_enableInSettings =>
      'Engedje be az alkalmazás hibaelhárítási naplózását a beállítások menüben.';

  @override
  String get debugLog_frames => 'Keretek';

  @override
  String get debugLog_rawLogRx => 'Az eredeti Log-RX';

  @override
  String get debugLog_noBleActivity =>
      'Jelenleg nincs BLE-hez kapcsolódó tevékenység.';

  @override
  String debugFrame_length(int count) {
    return 'Keret hossza: $count bájt';
  }

  @override
  String debugFrame_command(String value) {
    return 'Parancs: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Címzett:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Célhely: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Időbélyeg: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Jelvények: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Tartalom típusa: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'Parancssori felület (CLI)';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI-parancs';

  @override
  String get debugFrame_textTypePlain => 'Egyszerű, alap, hagyományos';

  @override
  String debugFrame_text(String text) {
    return '- Tartalom: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex-dump:';

  @override
  String get chat_hopSingular => 'ugor';

  @override
  String get chat_hopPlural => 'babér';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ugrások',
      one: 'ugrás',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => 'Beállítsd a saját útvonalat';

  @override
  String get chat_fullPath => 'Teljes elérési út';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Az útvonal részletei még nem elérhetők. Próbálja meg küldeni egy üzenetet, hogy frissítse az információkat.';

  @override
  String get chat_type => 'Típus';

  @override
  String get chat_path => 'Út';

  @override
  String get chat_publicKey => 'Nyelvkönyv';

  @override
  String get chat_compressOutgoingMessages => 'A küldött üzenetek tömörítése';

  @override
  String get chat_floodForced => 'Áradás (kényszerített)';

  @override
  String get chat_directForced => 'Közvetlen (erélyes)';

  @override
  String chat_hopsForced(int count) {
    return '$count ánusz (erővel)';
  }

  @override
  String get chat_floodAuto => 'Vízosztás (autó)';

  @override
  String get chat_direct => 'Közvetlen';

  @override
  String get chat_poiShared => 'Közös erőforrás';

  @override
  String chat_unread(int count) {
    return 'Olvasatlan: $count';
  }

  @override
  String get chat_openLink => 'Nyisd meg a linket?';

  @override
  String get chat_openLinkConfirmation =>
      'Szeretnéd megnyitni ezt a linket a böngésződben?';

  @override
  String get chat_open => 'Nyitott';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Nem sikerült megnyitni a hivat: $url';
  }

  @override
  String get chat_invalidLink => 'Érvénytelen hivatkozás formátum';

  @override
  String get map_noNodesWithLocation =>
      'Nincs olyan adatpont, amelyhez helyszín-információk tartoznak.';

  @override
  String get map_nodesNeedGps =>
      'Csak a GPS-t megosztó csomópontok jelennek meg a térképen';

  @override
  String map_nodesCount(int count) {
    return 'Csúcsok: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Csapok: $count';
  }

  @override
  String get map_chat => 'Csevegés';

  @override
  String get map_repeater => 'Ismétlő';

  @override
  String get map_room => 'szoba';

  @override
  String get map_sensor => 'Érzékelő';

  @override
  String get map_pinDm => 'Jel (DM)';

  @override
  String get map_pinPrivate => 'Titkos (privát)';

  @override
  String get map_pinPublic => 'Jelmez (nyilvános)';

  @override
  String get map_lastSeen => 'Utoljára látva';

  @override
  String get map_disconnectConfirm =>
      'Biztosan szeretné kiírni ezt a készüléket?';

  @override
  String get map_from => 'Attól';

  @override
  String get map_source => 'Forrás';

  @override
  String get map_flags => 'Zászló';

  @override
  String get map_shareMarkerHere => 'Osztja ezt a tartalmat itt';

  @override
  String get map_lastKnown => 'Utolsó ismert';

  @override
  String map_lastKnownAt(String time) {
    return 'Utolsó ismert · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Kiindulópont: az Ön utolsó ismert helyzete, lehet, hogy régi';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Kiindulópont: az Ön utolsó ismert helyzete ($time), lehet, hogy régi';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Kiindulópont: ahol ekkor volt: $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Az útvonal a kiindulóponttól $distance távolságra kezdődik, térképezett úton kívül';
  }

  @override
  String get route_conditionsCaveat =>
      'A MeshTrax nem tud a lezárásokról, a kimosott utakról, és arról, mely utakhoz kell 4x4. Indulás előtt ellenőrizze az aktuális állapotot.';

  @override
  String route_dataDate(String date) {
    return 'Térképadatok: $date';
  }

  @override
  String get gps_lastKnown => 'Az Ön utolsó ismert helyzete, lehet, hogy régi';

  @override
  String gps_lastKnownAt(String time) {
    return 'Az Ön utolsó ismert helyzete ($time), lehet, hogy régi';
  }

  @override
  String get map_setAsMyLocation => 'Állítsa be a jelenlegi helyzetemként';

  @override
  String get map_pinLabel => 'Címkét ragasztani';

  @override
  String get map_label => 'Címke';

  @override
  String get map_pointOfInterest => 'Érdekes hely';

  @override
  String get map_sendToContact => 'Kapcsolatfelvételi űrlap';

  @override
  String get map_sendToChannel => 'Küldés a csatornán';

  @override
  String get map_noChannelsAvailable => 'Nincs elérhető csatorna.';

  @override
  String get map_publicLocationShare => 'Térköz, nyilvános hely';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Helyszín megosztása itt: $channelLabel? Nyilvános: bárki láthatja.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Kapcsolódjon egy eszközhöz, hogy megoszthassa a vonalzókat.';

  @override
  String get map_filterNodes => 'Szűrési pontok';

  @override
  String get map_chatNodes => 'Csevegési pontok';

  @override
  String get map_repeaters => 'Újraküldők';

  @override
  String get map_otherNodes => 'Egyéb csomópontok';

  @override
  String get map_showOverlaps => 'Az ismétlő kulcsok ütköznek';

  @override
  String get map_keyPrefix => 'Kulcsfontosságú előtag';

  @override
  String get map_filterByKeyPrefix => 'Szűrj a kulcsos előtér szerint';

  @override
  String get map_publicKeyPrefix => 'Névfelhasználó kulc-prefix';

  @override
  String get map_showDiscoveryContacts =>
      'Megjelenítse a Discovery-nál elérhet kontaktokat';

  @override
  String get map_guessedLocation => 'Tippolt hely';

  @override
  String get map_whichOne => 'Melyik?';

  @override
  String get map_lastSeenTime => 'Utoljára megjelent idő';

  @override
  String get map_timeFilterPins =>
      'Az „Utoljára megjelent idő”-nél régebbi jelölők elrejtése';

  @override
  String get map_sharedPin => 'Gemeinsames PIN-kód';

  @override
  String get map_joinRoom => 'Csatlakozás a szobához';

  @override
  String get map_manageRepeater => 'Ellenőriző eszköz kezelése';

  @override
  String get map_tapToAdd =>
      'Nyomj meg a csomópontokhoz, hogy hozzáadd őket az útvonalhoz.';

  @override
  String get map_runTrace => 'Útvonal követés';

  @override
  String get map_runTraceWithReturnPath => 'Visszaforduljon az eredeti úton.';

  @override
  String get map_removeLast => 'Törölj utolsó';

  @override
  String get map_pathTraceCancelled => 'Az útvonal követés megszakadt.';

  @override
  String get time_justNow => 'Most';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes perckel ezelőtt';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours óva';
  }

  @override
  String time_daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get time_hour => 'óra';

  @override
  String get time_hours => 'órák';

  @override
  String get time_day => 'nap';

  @override
  String get time_days => 'napok';

  @override
  String get time_week => 'het';

  @override
  String get time_weeks => 'het, hetek';

  @override
  String get time_month => 'hónap';

  @override
  String get time_months => 'hónapok';

  @override
  String get time_minutes => 'percek';

  @override
  String get time_allTime => 'Bármely időpont';

  @override
  String get dialog_disconnect => 'Csatlakozást megszakasztani';

  @override
  String get dialog_disconnectConfirm =>
      'Biztosan szeretné kiírni ezt a készüléket?';

  @override
  String get login_repeaterLogin => 'Ismételt bejelentkezés';

  @override
  String get login_roomLogin => 'Szoba szerverbe való bejelentkezés';

  @override
  String get login_password => 'Jelszó';

  @override
  String get login_enterPassword => 'Adja meg a jelszót';

  @override
  String get login_savePassword => 'Mentse el a jelszót';

  @override
  String get login_autoLogin => 'Automatikus bejelentkezés';

  @override
  String get login_autoLoggingIn => 'Bejelentkezés a mentett jelszóval…';

  @override
  String get login_cancelAutoLogin => 'Automatikus bejelentkezés megszakítása';

  @override
  String get login_savePasswordSubtitle =>
      'A jelszó biztonságosan tárolódik ezen a készüléken.';

  @override
  String get login_repeaterDescription =>
      'Adja meg a repeater (ismétítő) jelszót, hogy hozzáférhessen a beállításokhoz és az állapot információkhoz.';

  @override
  String get login_roomDescription =>
      'Adja meg a belépési kódot, hogy hozzáférhessen a beállításokhoz és az állapot információkhoz.';

  @override
  String get login_login => 'Bejelentkezés';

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
    return 'Megpróbálás $current/$max-adik';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Bejelentkezés… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Bejelentkezve';

  @override
  String get repeater_noAnswer => 'Nincs válasz';

  @override
  String login_failed(String error) {
    return 'Belépés sikertelen: $error';
  }

  @override
  String get login_failedMessage =>
      'Belépés sikertelen. Vagy a jelszó helytelen, vagy a hálózati kapcsolat nem létesül.';

  @override
  String get common_reload => 'Újra töltés';

  @override
  String get common_clear => 'Egyértelmű';

  @override
  String get path_hexPrefixInstructions =>
      'Adja meg a 2 karakteres hexadecimális előtagokat minden lépéshez, tagolva kommával.';

  @override
  String get path_hexPrefixExample =>
      'Példa: A1, F2, 3C (minden csomó az első részét használja a nyilvános kulcsából)';

  @override
  String get path_helperMaxHops =>
      'A maximális hossz 64 karakter. Minden előző rész 2 hatos számjegyből áll (1 bájt).';

  @override
  String get repeater_management => 'Adatkapcsolás kezelése';

  @override
  String get room_management => 'Szoba-szerver kezelés';

  @override
  String get repeater_guest => 'Adatok a repeaterről';

  @override
  String get repeater_readOnly => 'Adatok a repeaterről, csak olvasható';

  @override
  String get room_guest => 'Szoba szerver információk';

  @override
  String get repeater_managementTools => 'Menedzsmentes eszközök';

  @override
  String get repeater_guestTools => 'Vendégek számára elérhető eszközök';

  @override
  String get repeater_status => 'Állapot';

  @override
  String get repeater_statusSubtitle =>
      'Megtekintheted a repeater állapotát, statisztikáit és a környező eszközök adatait.';

  @override
  String get repeater_telemetry => 'Adatvisszaadás';

  @override
  String get repeater_telemetrySubtitle =>
      'Tekintsük a szenzorok és a rendszer állapotának adatát';

  @override
  String get repeater_cli => 'Parancssori felület (CLI)';

  @override
  String get repeater_cliSubtitle => 'Küldj parancsokat a repeaternek.';

  @override
  String get repeater_neighbors => 'Szomszédok';

  @override
  String get repeater_neighborsSubtitle =>
      'Tekintsük a nullás lépésű szomszédokat.';

  @override
  String get repeater_settings => 'Beállítások';

  @override
  String get repeater_settingsSubtitle => 'Állítsa be a repeater paramétereket';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Óra szinkronizálás bejelentkezés után';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatikusan küldje el a \"óra szinkronizálás\" üzenetet a sikeres bejelentkezés után.';

  @override
  String get repeater_statusTitle => 'Adatkapcsolódás állapot';

  @override
  String get repeater_refresh => 'Újrafriszol';

  @override
  String get repeater_statusRequestTimeout => 'Az állapotkérés időtúlt.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Hiba a státusz betöltés közben: $error';
  }

  @override
  String get repeater_systemInformation => 'Rendszerinformációk';

  @override
  String get repeater_battery => 'Akku';

  @override
  String get repeater_clockAtLogin => 'Óra (bejelentkezéskor)';

  @override
  String get repeater_uptime => 'A rendszer elérhetősége';

  @override
  String get repeater_queueLength => 'Várakozási sor hossza';

  @override
  String get repeater_debugFlags => 'Hibakeresési beállítások';

  @override
  String get repeater_radioStatistics => 'Rádió statisztika';

  @override
  String get repeater_lastRssi => 'Utolsó RSSI érték';

  @override
  String get repeater_lastSnr => 'Utolsó SNR';

  @override
  String get repeater_noiseFloor => 'Háttérzaj szint';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Csomagok statisztikája';

  @override
  String get repeater_sent => 'Elküldve';

  @override
  String get repeater_received => 'Megérkezett';

  @override
  String get repeater_duplicates => 'Duplák';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days days ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Összesen: $total, Árvíz: $flood, Közvetlen: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Összesen: $total, Árvíz: $flood, Közvetlen: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Áradás: $flood, Közvetlen: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Összesen: $total';
  }

  @override
  String get repeater_settingsTitle => 'Adatátvisszaadási beállítások';

  @override
  String get repeater_basicSettings => 'Alapbeállítások';

  @override
  String get repeater_repeaterName => 'Adóállomás neve';

  @override
  String get repeater_repeaterNameHelper => 'Ez a repeater neve';

  @override
  String get repeater_ownerInfo => 'Tulajdonosi adatok';

  @override
  String get repeater_ownerInfoHelper => 'Ki üzemelteti, és hogyan érhető el';

  @override
  String get repeater_ownerInfoUnsupported =>
      '1.12-es vagy újabb firmware kell';

  @override
  String get repeater_adminPassword => 'Adminisztrátori jelszó';

  @override
  String get repeater_adminPasswordHelper => 'Teljes jogosultságú jelszó';

  @override
  String get repeater_guestPassword => 'Vendég felhasználói név/jelszó';

  @override
  String get repeater_guestPasswordHelper =>
      'Csak olvasási jogosítást biztosító jelszó';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'A tagok ezzel a jelszóval lépnek be és írnak';

  @override
  String get repeater_radioSettings => 'Rádióbeállítások';

  @override
  String get repeater_frequencyMhz => 'Frekvencia (MHz)';

  @override
  String get repeater_frequencyHelper => '300–2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Adatkapacitás';

  @override
  String get repeater_spreadingFactor => 'Terjesztési tényező';

  @override
  String get repeater_codingRate => 'Kódolási sebesség';

  @override
  String get repeater_locationSettings => 'Helyszínbeállítások';

  @override
  String get repeater_latitude => 'Nyugat–keleti szélesség';

  @override
  String get repeater_latitudeHelper => 'Desztes fokok (pl. 37,7749)';

  @override
  String get repeater_longitude => 'hosszúság';

  @override
  String get repeater_longitudeHelper => 'Desztes fokok (pl. -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Jellemzők';

  @override
  String get repeater_packetForwarding => 'Csomagok továbbítás';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Engedje, hogy a repeater továbbítsa a csomagokat.';

  @override
  String get repeater_guestAccess => 'Vendégek számára elérhető';

  @override
  String get repeater_guestAccessSubtitle =>
      'Engedje meg a vendégek számára, hogy csak olvassák a tartalmat';

  @override
  String get repeater_privacyMode => 'Adatvédelem mód';

  @override
  String get repeater_privacyModeSubtitle =>
      'Elrejtse a nevét/a helyszínt az űrlapon';

  @override
  String get repeater_advertisementSettings => 'Reklámbeállítások';

  @override
  String get repeater_localAdvertInterval => 'Helyi hirdetés időtartama';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes perc';
  }

  @override
  String get repeater_floodAdvertInterval => 'Vízosztály-hirdetés időtartama';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours óra';
  }

  @override
  String get repeater_encryptedAdvertInterval => 'Kódolt hirdetés-szünet';

  @override
  String get repeater_dangerZone => 'Veszélyzóna';

  @override
  String get repeater_rebootRepeater => 'Újraindítás';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Indítsa újra a repeater-t.';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Biztosan szeretné újraindítani ezt a repeatert?';

  @override
  String get repeater_radioChangeTitle => 'Módosítja a rádióbeállításokat?';

  @override
  String get repeater_radioChangeBody =>
      'A repeater újraindulásakor lépnek életbe. Ezután ez a rádió csak ugyanezekkel a beállításokkal éri el.';

  @override
  String get repeater_regenerateIdentityKey =>
      'Újra generálja az azonosító kulcsot';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Új nyilvános/személyes kulcs-párt generáljon';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Ez új azonosítást fog létrehozni a repeater számára. Folytatni?';

  @override
  String get repeater_eraseFileSystem => 'Törölje a fájlrendszert';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formázza a duplázó fájlrendszert.';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'FIGYELEM: Ez törli az összes adatot a repeater-en. Ez nem visszafordítható!';

  @override
  String get repeater_eraseSerialOnly =>
      'Az Erase funkció csak a soros konzolon érhető el.';

  @override
  String repeater_commandSent(String command) {
    return 'Parancs elküldve: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Hibás parancs küldés: $error';
  }

  @override
  String get repeater_confirm => 'Beküldve';

  @override
  String get repeater_settingsSaved => 'Beállítások sikeresen mentve';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Hibás beállítások mentése: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Visszaállítás az alapértékekre';

  @override
  String get repeater_refreshRadioSettings => 'Frissítse a rádió beállításait';

  @override
  String get repeater_refreshTxPower => 'Újraindítás TX-támogatással';

  @override
  String get repeater_refreshLocationSettings =>
      'Újraindítás helyszín beállításokkal';

  @override
  String get repeater_refreshPacketForwarding =>
      'Csomagok továbbításának frissítése';

  @override
  String get repeater_refreshGuestAccess => 'Újraindítás vendégHozzáférés';

  @override
  String get repeater_refreshPrivacyMode =>
      'Visszaállítás a magánéletvédő módra';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Újraindítás hirdetés beállítások';

  @override
  String repeater_refreshed(String label) {
    return '$label frissítve';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Hiba a $label frissítés közben';
  }

  @override
  String get repeater_cliTitle => 'CLI (parancssori felület)';

  @override
  String get repeater_debugNextCommand => 'Hibakeresés, következő parancs';

  @override
  String get repeater_commandHelp => 'Segítség';

  @override
  String get repeater_clearHistory => 'Egyértelmű történet';

  @override
  String get repeater_noCommandsSent => 'Még egyik parancsot sem küldtünk.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Írja be a parancsot alább, vagy használja a gyors parancsokat.';

  @override
  String get repeater_enterCommandHint => 'Írja be a parancsot...';

  @override
  String get repeater_previousCommand => 'Előző parancs';

  @override
  String get repeater_nextCommand => 'Következő parancs';

  @override
  String get repeater_enterCommandFirst => 'Add meg először egy parancsot';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI parancssor felépítése';

  @override
  String repeater_cliCommandError(String error) {
    return 'Hiba: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Kapcsold össze a nevet';

  @override
  String get repeater_cliQuickGetRadio => 'Szerezd a rádiót';

  @override
  String get repeater_cliQuickGetTx => 'Szerezd a TX-t';

  @override
  String get repeater_cliQuickNeighbors => 'Szomszédok';

  @override
  String get repeater_cliQuickVersion => 'Verzió';

  @override
  String get repeater_cliQuickAdvertise => 'Hirdetés';

  @override
  String get repeater_cliQuickClock => 'óra';

  @override
  String get repeater_cliQuickClockSync => 'Óra szinkronizálás';

  @override
  String get repeater_cliQuickDiscovery => 'Fedezd fel a szomszédokat';

  @override
  String get repeater_cliQuickRepeatOn => 'Továbbítás be';

  @override
  String get repeater_cliQuickRepeatOff => 'Továbbítás ki';

  @override
  String get repeater_cliHelpAdvert => 'Elküldi egy hirdetési csomagot';

  @override
  String get repeater_cliHelpReboot =>
      'Újraindítja a készüléket. (Kérjük, vegye figyelembe, hogy valószínűleg \"Időhiba\" üzenetet fog kapni, ami normális)';

  @override
  String get repeater_cliHelpClock =>
      'A jelenlegi időt mutatja az egyes eszközök karórája alapján.';

  @override
  String get repeater_cliHelpPassword =>
      'Új adminisztrációs jelszót állít be a eszköz számára.';

  @override
  String get repeater_cliHelpVersion =>
      'Megjeleníti a készülék verzióját és a szoftver verziószámát.';

  @override
  String get repeater_cliHelpClearStats =>
      'Visszaállítja a különböző statisztikai mérőszámokat a nullára.';

  @override
  String get repeater_cliHelpSetAf => 'Beállítja az idő-szabályozási tényezőt.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Engedélyezi vagy tiltja meg a repeater szerepet ezen a csomón.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Szoba szerver) Ha \"igen\", akkor üres jelszóval történő bejelentkezés engedélyezett lesz, de nem lehet üzeneteket küldeni a szobában. (Csak olvasási funkció)';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Beállítja a bejövő adatcsomagok maximális számát (ha ez a érték nagyobb vagy egyenlő a maximális értékkel, a csomag nem továbbítódik).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Beállítja az interferencia határértéket (dB-ben). Az alapérték 14. Ha 0-ra állítja, kiküntheti a csatornák közötti interferencia detektálást.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Beállítja az intervallumot, amely a \"Automatikus gain\" szabályozó újraindításához szükséges. Beállítás értéke 0, ha a funkciót le kell tiltani.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Engedélyezi vagy kikapcsolja a „dupla visszaigazolás” funkciót.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Beállítja az időzítő intervallumot percenként, hogy egy helyi (nincs átjáró) hirdetési csomagot küldjen. Beállítás értéke 0, ha a funkciót le szeretné tiltani.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Beállítja az időzítő intervallumot órában, hogy egy \"áramló\" hirdetési üzenetet küldjön. Beállítás értéke 0, ha a funkciót kikapcsolni kell.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Beállítja/frissíti a vendég felhasználói fiókot. (Ez lehetővé teszi a visszatérő felhasználók számára, hogy a \"Statistika lekérdezése\" kérést elküldjék)';

  @override
  String get repeater_cliHelpSetName => 'Megadja az űrlap neve.';

  @override
  String get repeater_cliHelpSetLat =>
      'Beállítja az hirdetés térképen megjelenő pont koordinátájának (tizedes fokokban) a latitude-ját.';

  @override
  String get repeater_cliHelpSetLon =>
      'Beállítja az hirdetés térképen megjelenő hosszúság koordinátát (tizedes fokokban).';

  @override
  String get repeater_cliHelpSetRadio =>
      'Teljesen új rádióparamétereket állít be, és azokat a beállításokba menti. Az alkalmazásához \"újraindítás\" parancs szükséges.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Beállítások (kísérleti): Alapérték (legalább 1 értékre kell állítani, hogy hatás legyen), amely alapján a fogadott csomagokhoz enyhe késést alkalmazunk, a jelet ereje/pontszám alapján. 0-ra állítva a funkciót lekapcsoljuk.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Beállítja egy tényezőt, amely a légköri idővel szorozva, egy áramlás-üzem módú csomaghoz, valamint egy véletlenszerű slot-rendszerhez, hogy késleltesse a továbbítását. (az ütközések valószínűségének csökkentése érdekében)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Hasonló a txdelay-hez, de ebben az esetben egy véletlenszerű késést alkalmazunk a közvetlen módú csomagok továbbításakor.';

  @override
  String get repeater_cliHelpSetBridgeEnabled =>
      'Engedélyez/Tiltás a híd funkciójának.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Állíts be egy késleztatást a csomagok újbóli továbbításakor.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Döntse el, hogy a híd fogadott vagy elküldött csomagokat fogja-e továbbítani.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Állítsa be a soros kommunikáció sebességét az RS232 hídok számára.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Állítsa be a titkos kapcsolatot az ESPNOW hídokhoz.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Lehetővé teszi a felhasználónak, hogy egyedi tényezőt állíts be a riportolt akkumulátor feszültségének módosításához (ez csak bizonyos alkatrészeken támogatott).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Időjárás szerinti rádióparamétereket állít be a megadott időtartamra, majd visszaállítja az eredeti beállításokat. (Nem menti a beállításokat a beállítások részben).';

  @override
  String get repeater_cliHelpSetPerm =>
      'A ACL-t módosítja. Ha a \"permissions\" érték 0, akkor eltávolítja a megfelelő bejegyzést (a pubkey előtag alapján). Új bejegyzést hoz létre, ha a pubkey-hex teljes hossza, és jelenleg nem szerepel az ACL-ben. A bejegyzést frissíti a megfelelő pubkey előtag alapján. A engedélyek különbözőek a különböző firmware szerepek között, de az alsó 2 bit a következő értékeket képviseli: 0 (Vendég), 1 (Csak olvasás), 2 (Olvasás és írás), 3 (Adminisztrátor)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Kapcsolatok: hid típusú, RS232, ESPNOW';

  @override
  String get repeater_cliHelpLogStart =>
      'Elindítja a csomagok naplózását a fájlrendszerbe.';

  @override
  String get repeater_cliHelpLogStop =>
      'Megállítja a csomagok naplózását a fájlrendszerbe.';

  @override
  String get repeater_cliHelpLogErase =>
      'Törli a fájlrendszerből a csomagok log-fájljait.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Mutat egy listát, amely tartalmazza a más repeater-ek által hallott adatok listáját, amelyek 0-hop hirdetések révén érhetők el. Minden sor az alábbi formát követi: id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Törli az első, a megadott kulcs-prefix (hexadecimális formában) alapján megegyező bejegyzést a szomszédok listájából.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'FIGYELEM: ez egy speciális, több parancsot tartalmazó futtatás. Minden következő parancs egy területtel kapcsolatos, amely egyenletes szóközökkel (a szülő-gyermek kapcsolatot jelző) megkülönböztethető. A parancs végrehajtása egy üres sor/parancs küldésével történik.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Keresések egy adott név előtérrel (vagy \"*\" globális hatókörre). Válasz: \"-> region-név (szülő-név) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Hozzáad vagy frissíti egy régió definíciót megadott néven.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Eltávolítja a megadott nevet használó régió-definíciót. (pontosan meg kell egyeznie, és nem lehet gyermekrégiója)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Beállítja a megadott területre vonatkozó \"víz\" jogosultságot. (A globális/régi beállítások esetén a \"*\" jelölő)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Eltávolítja a megadott területre vonatkozó \"F\"lood (víz) engedélyt. (FIGYELEM: jelenleg nem javasolt ezt a globális/régi verzióban használni!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Visszaállítja a jelenlegi „otthoni” régiót. (Ez a beállítás még nem került alkalmazásra, csak jövőbeli használatra fenyelve)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Beállítja a \"házi\" régiót.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Megőrzi a régió listát/térképet a tárolóban.';

  @override
  String get repeater_cliHelpGps =>
      'Megadja a GPS állapotát. Ha a GPS kikapcsolva van, akkor csak \"ki\" választot ad, ha be van, akkor \"be\", \"állapot\", \"pozíció\", \"satellitok száma\" értékeket ad.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Engedi a GPS működés állapotát.';

  @override
  String get repeater_cliHelpGpsSync =>
      'A hálózati időt az GPS óra időjével szinkronizálja.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Beállítja a węsz pozícióját GPS koordináták alapján, és menti a beállításokat.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Adja meg a hirdetés konfigurációjának helyszín-információját:\n- none: ne tartalmazza a helyszínt a hirdetésekben\n- share: megosztja a GPS-helyszínt (SensorManager-ből)\n- prefs: hirdeti a beállításokban tárolt helyszínt';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Beállítja a hirdetés helyszín-specifikus beállításait.';

  @override
  String get repeater_cliHelpIntro =>
      'Koppintson egy parancsra, hogy bekerüljön a mezőbe, majd cserélje ki a kapcsos zárójelben lévő részeket. Egy get gombra koppintva kiolvashatja az adott beállítást. Ezek az 1.18-as firmware parancsai; a régebbi firmware-ekben nem biztos, hogy mind megvan.';

  @override
  String get repeater_cliSectionRadio => 'Rádió';

  @override
  String get repeater_cliSectionPower => 'Tápellátás';

  @override
  String get repeater_cliSectionRegions => 'Régiók';

  @override
  String get repeater_cliSectionSensors => 'Érzékelők';

  @override
  String get repeater_cliSectionRoom => 'Szobaszerver';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Olyan hirdetést küld, amelyet csak a közvetlen hatótávon belüli rádiók hallanak. A repeaterek nem adják tovább.';

  @override
  String get repeater_cliHelpClockSync =>
      'A készülék óráját a telefonja idejére állítja. Az óra csak előre állítható.';

  @override
  String get repeater_cliHelpTime =>
      'Az órát egy másodpercben megadott Unix-időre állítja. Az óra csak előre állítható.';

  @override
  String get repeater_cliHelpBoard =>
      'Megmutatja az alaplap gyártóját és típusát.';

  @override
  String get repeater_cliHelpGetRole =>
      'Megmutatja a firmware szerepét, például repeater vagy szobaszerver.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Megmutatja a készülék nyilvános kulcsát.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Az órát 2024 májusára állítja vissza, és újraindít. Akkor használja, ha az óra siet, utána futtassa a clock sync parancsot.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Kikapcsolja a készüléket, amíg meg nem nyomják a gombját, vagy ki-be nem kapcsolják az áramellátását. A shutdown ugyanezt teszi.';

  @override
  String get repeater_cliHelpStartOta =>
      'Vezeték nélküli firmware-frissítést indít azokon az alaplapokon, amelyek támogatják. A válasz megmondja, hogyan csatlakozzon.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Üzenetet tesz közzé a szobában magának a szobaszervernek a nevében.';

  @override
  String get repeater_cliHelpGetFreq =>
      'Megmutatja a rádiófrekvenciát MHz-ben.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Beállítja a LoRa adóteljesítményét dBm-ben. Azonnal érvényes.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Beállítja, hogy a rádió az idő hány százalékában adhat. Ugyanaz, mint az adásidő-tényező, csak más mértékegységben.';

  @override
  String get repeater_cliHelpSetCad =>
      'Be- vagy kikapcsolja a csatornaaktivitás-észlelést: a rádió adás előtt figyeli, vannak-e más LoRa-jelek.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Be- vagy kikapcsolja a megnövelt vételi erősítést azokon a rádiókon, amelyeken van ilyen.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Csak LR2021 rádiók: legfeljebb három további szórási tényezőt is figyel.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Beállítja a tulajdonosi adatokat, amelyeket a készülék kérésre a nevével és verziójával együtt megad. Új sorhoz használja a | jelet.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Mint a flood.max, de a régió nélkül küldött elárasztásos csomagokra.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Mint a flood.max, de a hirdetésekre. Az alapérték 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Beállítja, milyen szigorúan dobja el a repeater a körbe járó elárasztásos csomagokat. Az alapérték: minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Beállítja, hány bájtot ad hozzá minden ugrás a csomag útvonalához: 0: 1 bájt, 1: 2 bájt, 2: 3 bájt.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Lecseréli a készülék identitását erre a privát kulcsra. Újraindítás után lép életbe. A régi identitás elvész, hacsak nem mentette el a kulcsát.';

  @override
  String get repeater_cliHelpPower =>
      'Megmutatja az akkumulátor feszültségét, és hogy csatlakozik-e USB-, napelemes vagy más külső tápellátás.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Megmutatja, hogy be van-e kapcsolva az energiatakarékos mód.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Be- vagy kikapcsolja az energiatakarékos módot. Az nRF52 alaplapok azonnal, az ESP32 alaplapok 2 perc után kezdenek takarékoskodni.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Megmutatja, hogy az alaplapon van-e energiagazdálkodás.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Megmutatja, hogy a készülék külső tápról vagy akkumulátorról működik.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Megmutatja, miért indult el és miért kapcsolt ki legutóbb a készülék.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Megmutatja az akkumulátor feszültségét a készülék legutóbbi indulásakor.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Megmutatja a bootloader verzióját nRF52 alaplapokon.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Megkéri a közeli repeatereket, hogy válaszoljanak, így feltölti a szomszédlistát.';

  @override
  String get repeater_cliHelpRegions =>
      'Listázza a régiókat, és hogy melyikekben szabad elárasztani (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Egy paranccsal több régiót ad hozzá: minden név az előtte lévő alá kerül. Írjon name|parent alakot, ha a következő nevet inkább ez alá a szülő alá szeretné tenni.';

  @override
  String get repeater_cliHelpRegionList =>
      'Listázza azokat a régiókat, amelyekben szabad (allowed) vagy nem szabad (denied) elárasztani.';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Megmutatja az alapértelmezett régiót: azt, amelyben a készülék saját elárasztásos csomagjai kimennek.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Beállítja az alapértelmezett régiót, vagy <null> esetén egyiket sem. Az új név régióként adódik hozzá. Azonnal mentődik.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'GPS-részleteket mutat a hibakereséshez.';

  @override
  String get repeater_cliHelpSensorList =>
      'Listázza az alaplap érzékelőbeállításait. Adjon meg egy számot, ha lejjebb szeretné kezdeni a listát.';

  @override
  String get repeater_cliHelpSensorGet => 'Megmutat egy érzékelőbeállítást.';

  @override
  String get repeater_cliHelpSensorSet => 'Módosít egy érzékelőbeállítást.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Beállítja a Wi-Fi-csatornát az ESP-NOW hidakhoz.';

  @override
  String get repeater_commandsListTitle => 'Parancsok listája';

  @override
  String get repeater_commandsListNote =>
      'FIGYELEM: a különböző \"set ...\" parancsok mellett létezik egy \"get ...\" parancs is.';

  @override
  String get repeater_general => 'Általános';

  @override
  String get repeater_settingsCategory => 'Beállítások';

  @override
  String get repeater_bridge => 'Híd';

  @override
  String get repeater_logging => 'Naplózás';

  @override
  String get repeater_neighborsRepeaterOnly =>
      'Szomszédok (Csak ismétlő funkció)';

  @override
  String get repeater_regionNote =>
      'Region-specifikus parancsokat vezettek be a régiók definiálására és a hozzájuk tartozó engedélyek kezelésére.';

  @override
  String get repeater_gpsManagement => 'GPS-vezérlés';

  @override
  String get repeater_gpsNote =>
      'Az GPS-al kapcsolatos funkciók lehetővé teszik a helyszín-személyesítéssel kapcsolatos feladatok kezelését.';

  @override
  String get telemetry_requestTimeout => 'Az adatkapcsolati kérés sikertelen.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Hiba az adatok begyűjtésében: $error';
  }

  @override
  String get telemetry_noData => 'Nincsenek elérhető telemetriadatok.';

  @override
  String telemetry_updated(String time) {
    return 'Frissítve: $time';
  }

  @override
  String get telemetry_thisRepeater => 'Ez a repeater';

  @override
  String telemetry_sensor(int channel) {
    return '$channel. érzékelő';
  }

  @override
  String get telemetry_humidityLabel => 'Páratartalom';

  @override
  String get telemetry_pressureLabel => 'Légnyomás';

  @override
  String get telemetry_lightLabel => 'Fény';

  @override
  String get telemetry_batteryLabel => 'Akku';

  @override
  String get telemetry_voltageLabel => 'Feszültség';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU hőmérséklet';

  @override
  String get telemetry_temperatureLabel => 'Hőmérséklet';

  @override
  String get telemetry_currentLabel => 'Jelenlegi';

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
    return '$celsius °C / $fahrenheit °F';
  }

  @override
  String get neighbors_receivedData => 'Kapott szomszédok adatait';

  @override
  String get neighbors_requestTimedOut =>
      'A szomszédok kérik, hogy tiltsák le a kamerát.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Hiba a szomszédok betöltésében: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Ismétlő eszközök, szomszédok';

  @override
  String get neighbors_noData => 'Nincsenek elérhető szomszédokról adatok.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Tudatlan $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Értsd: $time sitten';
  }

  @override
  String get channelPath_title => 'Csomagok útvonala';

  @override
  String get channelPath_viewMap => 'Megtekinthető térkép';

  @override
  String get channelPath_otherObservedPaths => 'Egyéb megfigyelt utak';

  @override
  String get channelPath_repeaterHops => 'Adat továbbító lépések';

  @override
  String get channelPath_noHopDetails =>
      'Ez a csomag nem tartalmaz részletes információkat a \"hop\" (vagy más hasonló) szót használó kifejezésekről.';

  @override
  String get channelPath_messageDetails => 'Üzenet részletei';

  @override
  String get channelPath_senderLabel => 'Megküldő';

  @override
  String get channelPath_timeLabel => 'Idő';

  @override
  String get channelPath_repeatsLabel => 'Ismétli';

  @override
  String channelPath_pathLabel(int index) {
    return 'Útvonal $index';
  }

  @override
  String get channelPath_observedLabel => 'Megfigyelt';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Megfigyelt útvonal: $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Nincs helyszínadat.';

  @override
  String get channelPath_unknownPath => 'Megfejt';

  @override
  String get channelPath_floodPath => 'Árvíz';

  @override
  String get channelPath_directPath => 'Közvetlen';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '$count maradt';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Túl hosszú a MeshTraxhoz: normál üzenetként megy';

  @override
  String get chat_standardMode => 'Normál';

  @override
  String get chat_switchToStandard =>
      'Normál üzenetek küldése ennek a kapcsolatnak';

  @override
  String get chat_switchToMeshTrax =>
      'MeshTrax üzenetek küldése ennek a kapcsolatnak';

  @override
  String get chat_sentStandard => 'Normál üzenet';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Útközben fogadva, még hátravolt: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0-ból $total';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed of $total hops';
  }

  @override
  String get channelPath_mapTitle => 'Útvonal térkép';

  @override
  String get channelPath_noRepeaterLocations =>
      'Ez a útvonal nem támogat repeater-t.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Útvonal $index (Elsődleges)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Út';

  @override
  String get channelPath_observedPathHeader => 'Megfigyelt útvonal';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Ez a csomag nem tartalmaz részletes információkat a szállításhoz.';

  @override
  String get channelPath_unknownRepeater => 'Tudatlan erősítő';

  @override
  String get community_title => 'Helyi közösség';

  @override
  String get community_create => 'Teremtsd meg a közösséget';

  @override
  String get community_createDesc =>
      'Légyon létre egy új közösséget, és osszák meg QR-kód segítségével.';

  @override
  String get community_join => 'Csatlakozjon';

  @override
  String get community_joinTitle => 'Csatlakozzon a közösséghez';

  @override
  String community_joinConfirmation(String name) {
    return 'Szeretne csatlakozni a közösséghez, $name?';
  }

  @override
  String get community_scanQr => 'QR-kód olvasó a közösség számára';

  @override
  String get community_scanInstructions =>
      'Fordítsa a kamerát egy közösségi QR-kód irányába.';

  @override
  String get community_showQr => 'Megjelenítse a QR-kódot';

  @override
  String get community_publicChannel => 'Összetartó, közösségi';

  @override
  String get community_hashtagChannel => 'Helyi hashtaget';

  @override
  String get community_name => 'Helyi közösség neve';

  @override
  String get community_enterName => 'Kérjük, a közösség nevét írja be.';

  @override
  String community_created(String name) {
    return 'A \"$name\" nevű közösség létrehozva';
  }

  @override
  String community_joined(String name) {
    return 'Csatlakozott a $name közösséghez';
  }

  @override
  String get community_qrTitle => 'Osszpontosítás a közösségben';

  @override
  String community_qrInstructions(String name) {
    return 'Scanned this QR-kódot, hogy csatlakozhat a $name csoporthoz.';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'A közösségi hashtagekhez tartozó csatornák csak a közösség tagjai számára érhetők el.';

  @override
  String get community_invalidQrCode => 'Érvénytelen közösségi QR-kód';

  @override
  String get community_alreadyMember => 'Már tag vagy';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Már tagja $name-nek.';
  }

  @override
  String get community_addPublicChannel =>
      'Hozzon létre egy közösségi nyilvános csatornát';

  @override
  String get community_addPublicChannelHint =>
      'Automatikusan hozzon létre ezt a csatornát a közösség számára.';

  @override
  String get community_noCommunities => 'Még egyik közösség sem csatlakozott.';

  @override
  String get community_scanOrCreate =>
      'Scelle egy QR-kódot, vagy hozzon létre egy közösséget, hogy elinduljon.';

  @override
  String get community_manageCommunities => 'Közösségek kezelése';

  @override
  String get community_delete => 'Hagyományos közösségi élet';

  @override
  String community_deleteConfirm(String name) {
    return 'Hagyom $name-et?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Ezem törli is $count csatornát és a hozzá tartozó üzeneteket.';
  }

  @override
  String community_deleted(String name) {
    return 'A közösség, amely $name';
  }

  @override
  String get community_regenerateSecret => 'Titkos visszaállítás';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Újra kell generálni a titkos kulcsot $name számára? Minden tagnak be kell szkennelnie az új QR-kódot, hogy továbbra is kommunikálhasson.';
  }

  @override
  String get community_regenerate => 'Újraalakítás';

  @override
  String community_secretRegenerated(String name) {
    return 'Titkos kulcs megújult $name számára.';
  }

  @override
  String get community_updateSecret => 'Frissítési titok';

  @override
  String community_secretUpdated(String name) {
    return 'Titkos információ frissítve $name számára';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scanned a új QR-kódot, hogy frissítsük a $name számára megőrzött titkos információt.';
  }

  @override
  String get community_addHashtagChannel => 'Adjon egy közösségi hashtaget';

  @override
  String get community_addHashtagChannelDesc =>
      'Hozz létre egy hashtage-os csatornát ennek a közösségnek';

  @override
  String get community_selectCommunity => 'Válasszon közösséget';

  @override
  String get community_regularHashtag => 'Rendszeres hashtag';

  @override
  String get community_regularHashtagDesc =>
      'Önmagas szintű hashtaget (bárki csatlakozhat)';

  @override
  String get community_communityHashtag => 'Helyi hashtaget';

  @override
  String get community_communityHashtagDesc => 'Csak a közösség tagjai számára';

  @override
  String community_forCommunity(String name) {
    return '$name számára';
  }

  @override
  String get listFilter_tooltip => 'Szűrés és rendezés';

  @override
  String get listFilter_sortBy => 'Szűrés';

  @override
  String get listFilter_latestMessages => 'Legfrissebb üzenetek';

  @override
  String get listFilter_heardRecently => 'Úgy hallottam, hogy...';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Szűrők';

  @override
  String get listFilter_source => 'Forrás';

  @override
  String get listFilter_saved => 'Mentett';

  @override
  String get listFilter_discovered => 'Felfedezett';

  @override
  String get listFilter_all => 'Mind';

  @override
  String get listFilter_favorites => 'Kedvencek';

  @override
  String get listFilter_addToFavorites => 'Megerősítés kívánságlistára';

  @override
  String get listFilter_removeFromFavorites => 'Törölj a kedvencekből';

  @override
  String get listFilter_users => 'Felhasználók';

  @override
  String get listFilter_repeaters => 'Újraküldők';

  @override
  String get listFilter_roomServers => 'Szoba-szolgálatok';

  @override
  String get listFilter_unreadOnly => 'Csak olvasatlan';

  @override
  String get listFilter_newGroup => 'Új csoport';

  @override
  String get pathTrace_you => 'Te';

  @override
  String get pathTrace_failed => 'A útvonal követése sikertelen.';

  @override
  String get pathTrace_notAvailable =>
      'Az útvonal követési funkció nem elérhető.';

  @override
  String get pathTrace_refreshTooltip => 'Út mentesség frissítése.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Egy vagy több búzavirág hiányozik a helyszínéről!';

  @override
  String get pathTrace_clearTooltip => 'Egyértelmű út.';

  @override
  String get pathTrace_tapDestination =>
      'Koppintson arra a repeaterre, amelyet el szeretne érni.';

  @override
  String get pathTrace_pathfinderPicked =>
      'A Pathfinder kiválasztotta az útvonalat. Koppintson a „Követés” gombra a kipróbálásához.';

  @override
  String get pathTrace_pickWay =>
      'Koppintson a repeaterekre, vagy írja be őket sorban.';

  @override
  String get pathTrace_pickNext =>
      'Koppintson a következő repeaterre vagy írja be, vagy koppintson a „Követés” gombra.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'A Pathfinder még nem ismer útvonalat ide: $name. Koppintson a repeaterekre, vagy írja be őket sorban.';
  }

  @override
  String get pathTrace_to => 'Cél';

  @override
  String get pathTrace_out => 'Oda';

  @override
  String get pathTrace_back => 'Vissza';

  @override
  String get pathTrace_backIsGuess =>
      'Vissza ugyanazon az úton: visszafelé még nem ismert útvonal.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'A Pathfinder $n. útvonala';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% esély';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Oda: $n. útvonal ($count közül)';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Vissza: $n. útvonal ($count közül)';
  }

  @override
  String get pathTrace_otherWays => 'Más útvonalak';

  @override
  String get pathTrace_trace => 'Követés';

  @override
  String get pathTrace_chooseMyself => 'Magam választom az útvonalat';

  @override
  String get pathTrace_letPathfinder => 'A Pathfinder válasszon';

  @override
  String pathTrace_noWayShort(String name) {
    return 'A Pathfinder még nem ismer útvonalat ide: $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Cél: $name';
  }

  @override
  String customPath_full(int n) {
    return 'Egy útvonalban legfeljebb $n repeater lehet.';
  }

  @override
  String get repeaterBox_label => 'Hozzáadás kód vagy név alapján';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Minden kód $chars karakteres.';
  }

  @override
  String get repeaterBox_noSuchName => 'Nincs ilyen nevű repeater.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Egyik kapcsolatnak sincs $code kódja. A + így is hozzáadja.';
  }

  @override
  String get pathTrace_backSameWay => 'Vissza ugyanazon az úton';

  @override
  String get pathTrace_levelStrong => 'Erős';

  @override
  String get pathTrace_levelGood => 'Jó';

  @override
  String get pathTrace_levelFair => 'Közepes';

  @override
  String get pathTrace_levelWeak => 'Gyenge';

  @override
  String get pathTrace_levelVeryWeak => 'Rossz';

  @override
  String get pathTrace_waiting => 'Elküldve. Várjuk, hogy visszaérjen.';

  @override
  String get pathTrace_notSent => 'Nem ment el';

  @override
  String get pathTrace_showOnMap => 'Megjelenítés a térképen';

  @override
  String get repeaterPing_pinging => 'Pingelés…';

  @override
  String get repeaterPing_again => 'Pingelés újra';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'A követéshez 1 vagy 2 bájtos repeaterkódok kellenek. Ez az útvonal $width bájtos kódokkal van megadva.';
  }

  @override
  String get pathTrace_notSentRefused => 'A rádió nem fogadta el a követést.';

  @override
  String get pathTrace_notSentOffline => 'Nincs kapcsolat a rádióval.';

  @override
  String get pathTrace_tracing => 'Követés…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Kísérlet: $n/$total';
  }

  @override
  String get pathTrace_tryingAgain => 'Újrapróbálás';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Még nincs válasz. A követést minden repeater csak egyszer küldi tovább, így egyetlen foglalt pillanat miatt elveszhet.';

  @override
  String get pathTrace_reached => 'Célba ért';

  @override
  String get pathTrace_noAnswer => 'Nincs válasz';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · első kísérletre';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · $n. kísérlet';
  }

  @override
  String get pathTrace_cameLate =>
      'Azután ért vissza, hogy a kísérletek leálltak.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n kísérlet',
      one: '1 kísérlet',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Oda-vissza.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'A leggyengébb szakasz $from és $to között van.';
  }

  @override
  String get pathTrace_didNotComeBack => 'A követés nem ért vissza.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'A követés a Pathfinder következő legjobb útvonalán sem ért vissza.';

  @override
  String get pathTrace_again => 'Követés újra';

  @override
  String get pathTrace_changeWay => 'Útvonal módosítása';

  @override
  String get contacts_pathTrace => 'Útvonal követése';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_showOnMap => 'Megjelenítés a térképen';

  @override
  String get contacts_repeaterPathTrace => 'Az útvonal követése a repeaterig';

  @override
  String get contacts_repeaterPing => 'Ping-szinkronizáló';

  @override
  String get contacts_roomPathTrace => 'Kapcsolat a szobai szerverrel';

  @override
  String get contacts_roomPing => 'Ping-szolgáló szerver';

  @override
  String get contacts_chatTraceRoute => 'Útvonal meghatározása';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Keresse meg a $name címét.';
  }

  @override
  String get contacts_clipboardEmpty => 'A kiválasztott szöveg üres.';

  @override
  String get contacts_invalidAdvertFormat => 'Érvénytelen kontaktinformáció';

  @override
  String get contacts_contactImported => 'Kapcsolat létrejött.';

  @override
  String get contacts_contactImportFailed =>
      'Nem sikerült a kapcsolatot importálni.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name már szerepel a névjegyeid között.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Zero Hop reklám';

  @override
  String get contacts_floodAdvert => 'Árvízre vonatkozó hirdetés';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Másolja a hirdetést a kiválasztási ablakba';

  @override
  String get contacts_addContactFromClipboard =>
      'Adjon hozzá egy kapcsolatot a kiválasztott listából';

  @override
  String get contacts_ShareContactZeroHop =>
      'Ossza meg a kapcsolatot hirdetés segítségével';

  @override
  String get contacts_shareByAdvertFailed =>
      'A rádió nem tudta megosztani ezt a kapcsolatot. Előbb hallania kell a hirdetését.';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Kapcsolatot a hirdetésen keresztül.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Nem sikerült a kapcsolatot elküldeni.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Az hirdetés másolása a vágólapra sikertelen.';

  @override
  String get contacts_addContact => 'Kapcsolat hozzáadása';

  @override
  String get notification_activityTitle => 'MeshCore tevékenységek';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'üzenetek',
      one: 'üzenet',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'csatornaüzenetek',
      one: 'csatornaüzenet',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'új csomópontok',
      one: 'új csomópont',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Új $contactType megtalálva';
  }

  @override
  String get notification_receivedNewMessage => 'Új üzenetet kaptam';

  @override
  String get settings_gpxExportRepeaters =>
      'Külső eszközök / helyi szerver a GPX formátumba';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exportálható repeater/szobaterm-szerver, amely egy GPX fájlban tárolja a helyzetet.';

  @override
  String get settings_gpxExportContacts => 'GPX export funkciók';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Az export funkció lehetővé teszi, hogy a GPS fájlban megadott helyszínen is megőrizzük az útvonalat.';

  @override
  String get settings_gpxExportAll =>
      'Exportálja az összes kapcsolatot GPX formátumban.';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Az összes elérhetőséget, amelyekhez egy helyszín tartozik, egy GPX fájlba exportálja.';

  @override
  String get settings_gpxExportSuccess =>
      'A GPX fájl sikeresen exportálva lett.';

  @override
  String get settings_gpxExportNoContacts => 'Nincs exportálható kapcsolatok.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Nem támogatott a jelenlegi eszközön/rendszeren.';

  @override
  String get settings_gpxExportError => 'Hiba történt az export során.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Adatátvisszaadó eszközök és helyiségi szerverek helyei';

  @override
  String get settings_gpxExportChat => 'Kapcsolódó helyszínek';

  @override
  String get settings_gpxExportAllContacts => 'Az összes kapcsolat helyszíne';

  @override
  String get settings_gpxExportShareText =>
      'A MeshTrax-ból exportált térkéadatumok';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax GPX formátumú térképi adatok export';

  @override
  String get snrIndicator_nearByRepeaters => 'Helyszíni erősítők';

  @override
  String get channelLoad_title => 'Csatornaterhelés ennél a rádiónál';

  @override
  String get channelLoad_measuring => 'Mérés, kb. 2 perc...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% foglalt · $errors% hiba';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes perc';
  }

  @override
  String get nearbyHelp_tooltip => 'A listáról';

  @override
  String get nearbyHelp_intro =>
      'A repeaterek, amelyeket a rádiója közvetlenül hall, és hogy közülük melyek hallják Önt. Az üzenetei ezek egyikén keresztül jutnak be a hálózatba.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Megkér minden hatótávon belüli repeatert, hogy válaszoljon. Amelyek válaszolnak, most hallják Önt. Egy repeater 2 percenként legfeljebb 4-szer válaszol.';

  @override
  String get nearbyHelp_listHead => 'A lista';

  @override
  String get nearbyHelp_answered =>
      'Válaszolt a legutóbbi Discoverre: hallja Önt.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Egy korábbi Discoverre válaszolt, a legutóbbira nem.';

  @override
  String get nearbyHelp_heardOnly =>
      'Csak hallható: a rádiója hallja, de nem válaszolt.';

  @override
  String get nearbyHelp_shared =>
      'Rövid kód alapján hallva, amelyen több kapcsolat osztozik. A dőlt betűs név a legközelebbi közülük. Koppintson a sorra, hogy mindet lássa.';

  @override
  String get nearbyHelp_location => 'A helyzete ismert.';

  @override
  String get nearbyHelp_regions =>
      'Az általa továbbított régiók, egy Ön által indított Discover után lekérdezve.';

  @override
  String get nearbyHelp_up =>
      'Fel: mennyire jól hallotta Önt. SNR dB-ben, a magasabb a jobb.';

  @override
  String get nearbyHelp_down =>
      'Le: mennyire jól hallja Ön. SNR dB-ben, a magasabb a jobb.';

  @override
  String get nearbyHelp_tap => 'Koppintson egy repeaterre a bejelentkezéshez.';

  @override
  String get channelLoad_helpTitle => 'Csatornaterhelés';

  @override
  String get channelLoad_helpBusy =>
      'A „foglalt” azt mutatja, az idő mekkora részében hallja ez a rádió a csatornát használatban.';

  @override
  String get channelLoad_helpTick =>
      'A sáv az utolsó 5 percet mutatja. A rajta átmenő jel az utolsó órát.';

  @override
  String get channelLoad_helpLimit =>
      'A mesh hálózat rádiói nem várják ki egymást, ezért a csomagok már jóval a csatorna megtelte előtt ütközni kezdenek. 25% felett a hálózat lelassul. 40% felett sok üzenet elvész.';

  @override
  String get channelLoad_helpErrors =>
      'A hibák olyan csomagok, amelyeket ez a rádió hallott, de nem tudott elolvasni, többnyire ütközések vagy gyenge jel miatt.';

  @override
  String get channelLoad_helpHere =>
      'Mindez a rádiója nézőpontja onnan, ahol most van. A hely számít: vigye máshová, és a lista meg a terhelés is változik. Egy dombon álló repeater többet hall a hálózatból, és sokkal leterheltebb lehet.';

  @override
  String get snrIndicator_lastSeen => 'Utoljára, amikor látták';

  @override
  String get contactsSettings_title => 'Kapcsolatok beállításai';

  @override
  String get contactsSettings_autoAddTitle => 'Automatikus felfedezés';

  @override
  String get contactsSettings_otherTitle =>
      'Egyéb kapcsolattal kapcsolatos beállítások';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Automatikus felhasználói hozzáadás';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Engedje, hogy a segítő automatikusan hozzáadja az új felhasználókat.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Automatikus visszatöltés';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Engedje, hogy a segítő eszköz automatikusan hozzáadja az új, megtalált jelzőállomásokat.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Automatikus szobák szerverek hozzáadása';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Engedje, hogy a segítő automatikusan hozzáadja az új, megtalált hálózati szervereket.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Automatikus érzékelők hozzáadása';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Engedje, hogy a kísérő automatikusan hozzáadja az új, megtalált szenzorokat.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Felülírja a legrégebbet';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Amikor a névsor telítődik, a legidősebb, de még nem kedvencként jelölt személyt helyettesíti egy újabb.';

  @override
  String get discoveredContacts_Title => 'Megtalált kapcsolatok';

  @override
  String get discoveredContacts_noMatching => 'Nincs megegyező kapcsolat.';

  @override
  String get listFilter_searchHint => 'Keresés...';

  @override
  String get discoveredContacts_searchHint => 'Keress új kapcsolatokat';

  @override
  String get discoveredContacts_contactAdded => 'Kapcsolat hozzáadva';

  @override
  String get discoveredContacts_addContact => 'Adjon személyhez';

  @override
  String get discoveredContacts_deleteContact =>
      'Törölj a feltalált kapcsolatot';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Megtalált kapcsolatok törlése';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Biztos, hogy szeretné törölni az összes eddig megtalált kapcsolatot?';

  @override
  String get chat_sendCooldown =>
      'Kérjük, várjon egy pillanatot, mielőtt újra elküldené.';

  @override
  String get chat_notConnected =>
      'Nincs rádióhoz csatlakozva. Az üzenet nem lett elküldve.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Jelentkezzen az legörebb, olvasatlan üzenetre';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Amikor egy új csevet indítunk, amelyben vannak olvashatatlan üzenetek, görgessük a listát, hogy a legelső, olvashatatlan üzenet megjelenjen, nem pedig az utolsó.';

  @override
  String get appSettings_languageHu => 'Magyar';

  @override
  String get appSettings_languageJa => 'Japán';

  @override
  String get appSettings_languageKo => 'Koreai';

  @override
  String get radioStats_screenTitle => 'Rádió statisztikák';

  @override
  String get radioStats_notConnected =>
      'Csatlakozzon egy eszközhöz, hogy megtekinthesse a rádió adatok statisztikáit.';

  @override
  String get radioStats_firmwareTooOld =>
      'A rádió statisztikákhoz v8 vagy újabb verziójú szoftver szükséges.';

  @override
  String get radioStats_waiting => 'Adatokra vár…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Háttérzaj szint: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Utolsó RSSI érték: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Utolsó SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX-es idő (összesen): $seconds másodperc';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'RX használat időtartama (összesen): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Háttérzaj szint (dBm) a legutóbbi minták alapján.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Háttérzaj szint: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Rádió adatok begyűjtése…';

  @override
  String get radioStats_settingsTile => 'Rádió statisztikák';

  @override
  String get radioStats_settingsSubtitle =>
      'Háttérzaj, RSSI, zaj-sűrűség, és a használat időtartama';

  @override
  String get translation_title => 'Fordítás';

  @override
  String get translation_enableTitle => 'Engedje meg a fordítást';

  @override
  String get translation_enableSubtitle =>
      'Fordítsa az érkező üzeneteket, és lehetővé tegye a küldés előtti fordítást.';

  @override
  String get translation_composerTitle => 'Fordítsa el, mielőtt elküldi';

  @override
  String get translation_composerSubtitle =>
      'Ellenőrzi a zeneszerző fordítási ikon alapértékét.';

  @override
  String get translation_targetLanguage => 'Célnyelv';

  @override
  String get translation_useAppLanguage =>
      'Használja az alkalmazás nyelvének beállítását.';

  @override
  String get translation_downloadedModelLabel => 'Letöltött modell';

  @override
  String get translation_presetModelLabel =>
      'Előre definiált Hugging Face-modell';

  @override
  String get translation_manualUrlLabel => 'Manuális modell URL';

  @override
  String get translation_downloadModel => 'Letöltés';

  @override
  String get translation_downloading => 'Letöltés...';

  @override
  String get translation_working => 'Munkában vagyok...';

  @override
  String get translation_stop => 'Halt';

  @override
  String get translation_mergingChunks =>
      'A letöltött részek összeállítása a végleges fájlba...';

  @override
  String get translation_downloadedModels => 'Letöltött modelok';

  @override
  String get translation_deleteModel => 'Törölje a modellt';

  @override
  String get translation_modelDownloaded => 'Fordítási modell letöltve.';

  @override
  String get translation_downloadStopped => 'A letöltés leállt.';

  @override
  String translation_downloadFailed(String error) {
    return 'Letöltés sikertelen: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Addon először egy modell URL-t.';

  @override
  String get scanner_linuxPairingShowPin => 'Megjelenítse a PIN-kódot';

  @override
  String get scanner_linuxPairingHidePin => 'Rejtse el a PIN-kódot';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth párosítási PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Adja meg a(z) $deviceName PIN-kódját (hagyja üresen, ha nincs).';
  }

  @override
  String get translation_messageTranslation => 'Üzenet fordítása';

  @override
  String get translation_translateBeforeSending =>
      'Fordítsa el, mielőtt elküldi';

  @override
  String get translation_composerEnabledHint =>
      'A üzenetek fordítását a küldés előtt elvégezzük.';

  @override
  String get translation_composerDisabledHint =>
      'Küldj üzeneteket az eredeti, nyomtatott nyelven.';

  @override
  String translation_translateTo(String language) {
    return 'Fordítás $language-ra';
  }

  @override
  String get translation_translationOptions => 'Fordítási lehetőségek';

  @override
  String get translation_systemLanguage => 'Rendszer nyelvé';

  @override
  String get routing_title => 'Útvonalválasztás';

  @override
  String routing_route(String route) {
    return 'Tárolt útvonal: $route';
  }

  @override
  String get routing_noRoute =>
      'még nincs — a következő üzenet elárasztással megy, és tanul egyet';

  @override
  String get routing_noRoutePathfinder => 'még nincs';

  @override
  String get routing_auto => 'Automatikus';

  @override
  String get routing_autoSubtitle =>
      'A rádió tárolt útvonalát használja. Ajánlott.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder bekapcsolva: először a tanult útvonalakat próbálja';

  @override
  String get routing_flood => 'Mindig elárasztás';

  @override
  String get routing_floodSubtitle => 'Minden üzenet az egész hálózatra kimegy';

  @override
  String get routing_custom => 'Egyéni útvonal';

  @override
  String get routing_customSubtitle => 'A repeatereket Ön választja ki';

  @override
  String get routing_forget => 'Útvonal törlése';

  @override
  String get routing_forgetDone =>
      'Útvonal törölve. A következő üzenet elárasztással megy, és újat tanul.';

  @override
  String get routing_forgetDonePathfinder => 'Útvonal törölve.';

  @override
  String get routing_pathfinder => 'Amit a Pathfinder tud';

  @override
  String get routing_pathfinderSubtitle =>
      'Repeaterek, amelyek Önt és őt hallják, valamint tanult útvonalak oda és vissza';

  @override
  String get path_direct => 'Közvetlen — repeaterek nélkül';

  @override
  String get path_directSubtitle =>
      'Csak ha a kapcsolat közvetlenül hallja ezt a rádiót';

  @override
  String get chat_kindFlood => 'elárasztás';

  @override
  String get chat_kindDirect => 'közvetlen';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ugrás',
      one: 'ugrás',
    );
    return 'útvonal ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'Sorban áll';

  @override
  String get chat_channelNoSign => 'Elküldve · nincs jele, ki kapta meg';

  @override
  String chat_sentByItsClock(String time) {
    return 'elküldve $time, a küldő órája szerint';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return '$name rádiója rövid repeaterkódokat küld (1 bájt). A Pathfinder addig nem tud útvonalat tanulni hozzá, amíg a rádiója nem használ 2 bájtos kódokat.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Küldés · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Újrapróbálás · $kind · $attempt. kísérlet ($max közül)';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Megérkezett · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Megérkezett, $attempt. kísérlet · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Későn érkezett meg · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Megérkezett · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'kísérlet',
      one: 'kísérlet',
    );
    return 'Sikertelen $attempts $_temp0 után · koppintson az újraküldéshez';
  }

  @override
  String get chat_statusFailedShort =>
      'Sikertelen · koppintson az újraküldéshez';

  @override
  String get chat_resending => 'Újraküldés';

  @override
  String get pathfinderHelp_title => 'Mit csinál a Pathfinder?';

  @override
  String get pathfinderHelp_what =>
      'A rádiója minden kapcsolatához egyetlen útvonalat jegyez meg. Ha egy üzenet ezen az útvonalon nem ér célba, a MeshTrax helyette az egész hálózatra kiküldi. A Pathfinder mindent figyel, amit a rádió hall: a repeaterek hirdetményeit, a csatornákon folyó csevegést, mások üzeneteit. Ebből térképet készít arról, mely repeaterek hallják egymást, melyek hallják Önt, és melyek hallják az egyes kapcsolatait.';

  @override
  String get pathfinderHelp_how =>
      'Üzenetküldéskor a Pathfinder először a legjobb útvonalát próbálja, aztán a következő legjobbat, és csak végső megoldásként küldi az üzenetet az egész hálózatra. A borostyánsárga útvonal-ikon a Pathfinder-útvonalon küldött üzenetet jelöli.';

  @override
  String get pathfinderHelp_learning =>
      'Időre van szüksége. Egy friss térkép még semmit sem tud, ezért eleinte az üzenetei az egész hálózatra mennek ki, amíg meg nem tanul egy útvonalat. Miután néhány órán át egy helyen figyelt, elkezd útvonalakat ajánlani, és minden sikeres vagy sikertelen kézbesítésből tovább tanul. Az első napon ne várjon tőle sokat, és akkor sem, amikor új helyre megy.';

  @override
  String get pathfinderHelp_discover =>
      'Ha nem biztos benne, mely repeaterek hallják Önt az adott helyen, a Pathfinder egyetlen rövid Discover-kérést küld (legfeljebb 10 percenként egyszer, és csak sikertelen küldés után), és ha a rádióban van GPS, ezen a telefonon megjegyzi, mely repeaterek hallották Önt az egyes, kb. 500 m-es területeken – a pontos helyét azonban soha.';

  @override
  String get pathfinderHelp_off =>
      'Ha kikapcsolja a Pathfindert, a rádió pontosan úgy választ útvonalat, mint korábban.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Ne jelenjen meg többé';

  @override
  String get pathfinderHelp_ok => 'Rendben';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Útvonalakat tanul mindenből, amit a rádió hall, és DM küldésekor először a legjobbakat próbálja. A borostyánsárga útvonal-ikon a Pathfinder-útvonalon küldött üzenetet jelöli.';

  @override
  String get map_routeAndTrace => 'Útvonal és követés';

  @override
  String get map_pathfinderTrace => 'Követés oda-vissza';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Oda a Pathfinder legjobb útvonalán, vissza a legjobb visszaúton';

  @override
  String get map_routeBackMirrored =>
      'Még nincs ismert visszaút — ugyanazon az úton jön vissza';

  @override
  String get map_traceHelpTitle => 'Útvonalkövetés gombjai';

  @override
  String get map_traceHelpCustom =>
      'Írja be vagy válassza ki a repeatereket saját maga.';

  @override
  String get map_traceHelpRun =>
      'Követést küld a megérintett repeatereken át, egy irányba.';

  @override
  String get map_traceHelpThereAndBack => 'Oda-vissza';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Elküldi a követést, majd fordított sorrendben ugyanazokon a repeatereken hozza vissza.';

  @override
  String get map_traceHelpPathfinder =>
      'A Pathfinder kiválasztja a legjobb útvonalat az utoljára megérintett két repeateren át, és a legjobb visszautat Önhöz. Az eredményből a Pathfinder megtanulja, mely összeköttetések működnek valóban. Két megérintett repeater kell hozzá.';

  @override
  String get map_traceHelpRemoveLast =>
      'Leveszi az utolsó repeatert az útvonalról.';

  @override
  String get map_traceHelpCancel =>
      'Leállítja a követés összeállítását. Addig látszik, amíg nem érint meg egy repeatert sem.';

  @override
  String get chat_resendingByRoute => 'Újraküldés a beállított útvonalon';

  @override
  String get room_mute => 'Szoba némítása';

  @override
  String get room_unmute => 'Szoba némításának feloldása';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'tag';

  @override
  String get room_roleReadOnly => 'csak olvasás';

  @override
  String room_clockOff(int minutes) {
    return 'A szoba órája kb. $minutes perccel eltér — az üzenetek időpontjai hibásak lehetnek';
  }

  @override
  String get room_fixClock => 'Óra igazítása';

  @override
  String get room_clockSyncSent => 'Órajel-szinkron elküldve a szobának';

  @override
  String get room_readOnlyNotice =>
      'Csak olvasás: a szoba nem fogadta el a jelszavad, az üzeneteid nem jutnak el a többi taghoz.';

  @override
  String get room_postAnnouncement => 'Közlemény küldése';

  @override
  String get room_postAnnouncementSubtitle =>
      'Üzenet küldése a szoba nevében minden tagnak';

  @override
  String get room_announcementSent => 'Közlemény közzétéve';

  @override
  String get room_announcementFailed => 'A közlemény közzététele nem sikerült';

  @override
  String get room_users => 'Szoba felhasználói';

  @override
  String get room_usersSubtitle =>
      'Adminok megtekintése és szerepek beállítása';

  @override
  String get room_usersAdminsNote =>
      'A szoba csak az adminjait listázza. A szobajelszóval belépett tagok nem jelennek meg.';

  @override
  String get room_usersLoadFailed => 'Az adminlista betöltése nem sikerült';

  @override
  String get room_setUserRole => 'Szerep beállítása';

  @override
  String get room_removeAccess => 'Hozzáférés megvonása';

  @override
  String get room_removeOnlyUnknown =>
      'Ez a felhasználó nincs a névjegyeid között — csak eltávolítani lehet, módosítani nem.';

  @override
  String get room_roleUpdated => 'Szerep frissítve';

  @override
  String get room_roleUpdateFailed => 'A szerep módosítása nem sikerült';

  @override
  String get room_postsStored => 'Tárolt bejegyzések';

  @override
  String get room_postsDelivered => 'Kézbesített bejegyzések';

  @override
  String get room_reloadPosts => 'Friss bejegyzések újratöltése';

  @override
  String get room_reloadPostsExplain =>
      'Megkéri a szobát, hogy küldje el újra a friss bejegyzéseket (legfeljebb 32-t tárol). A szoba jelszavát kérni fogja. A meglévő üzenetek megmaradnak.';

  @override
  String get room_reloadFailed =>
      'A szobát nem sikerült visszaállítani a rádión';

  @override
  String get companionCli_title => 'Parancssor';

  @override
  String get companionCli_settingsSubtitle =>
      'Szöveges parancsok ennek a rádiónak';

  @override
  String get companionCli_rebooting => 'A rádió újraindul…';

  @override
  String get companionCli_cancelled => 'Megszakítva';

  @override
  String get companionCli_poweringOff => 'A rádió kikapcsol…';

  @override
  String get companionCli_noReply => 'Nem válaszol a rádió. Próbálja újra.';

  @override
  String get companionCli_powerOffTitle => 'Kikapcsolja a rádiót?';

  @override
  String get companionCli_powerOffBody =>
      'Kikapcsolva marad, amíg meg nem nyomja a gombját, vagy áramra nem köti.';

  @override
  String get companionCli_powerOff => 'Kikapcsolás';

  @override
  String get companionCli_quickBoard => 'Alaplap';

  @override
  String get companionCli_quickWifiStatus => 'Wi‑Fi-állapot';

  @override
  String get companionCli_quickWifiAddress => 'Wi‑Fi-cím';

  @override
  String get companionCli_helpBoard =>
      'Megmutatja az alaplap gyártóját és típusát.';

  @override
  String get companionCli_helpReboot => 'Újraindítja a rádiót.';

  @override
  String get companionCli_helpPowerOff => 'Kikapcsolja a rádiót.';

  @override
  String get companionCli_helpSetPin =>
      'Beállítja a Bluetooth-párosítás PIN-kódját. Újraindítás után lép életbe.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Beállítja, hány órát adjon az UTC-hez a rádió saját kijelzőjén lévő óra (-12 és +14 között).';

  @override
  String get companionCli_helpSetTx =>
      'Beállítja az adóteljesítményt dBm-ben. Azonnal érvényes.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Beállítja az interferenciaküszöböt dB-ben. A 0 kikapcsolja az interferenciaészlelést.';

  @override
  String get companionCli_helpSetCad =>
      'Adás előtt figyeli, adnak-e más rádiók (csatornaaktivitás-észlelés).';

  @override
  String get companionCli_helpSetRxGain =>
      'Megnövelt vételi erősítés SX126x rádiókon.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bájt repeaterenként egy útvonalban: 0 = 1 bájt, 1 = 2 bájt, 2 = 3 bájt.';

  @override
  String get companionCli_helpWifiStatus =>
      'Megmutatja, hogy a rádió csatlakozik-e a Wi‑Fi-hálózathoz.';

  @override
  String get companionCli_helpWifiIp =>
      'Megmutatja a rádió címét a Wi‑Fi-hálózaton.';

  @override
  String get companionCli_helpWifiSsid =>
      'Beállítja a Wi‑Fi-hálózat nevét. Újraindítás után lép életbe.';

  @override
  String get companionCli_helpWifiPwd =>
      'Beállítja a Wi‑Fi-jelszót. Újraindítás után lép életbe.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Be- (1) vagy kikapcsolja (0) a Wi‑Fi-t. Újraindítás után lép életbe.';

  @override
  String get companionCli_helpWifiClear =>
      'Elfelejti a Wi‑Fi-hálózatot. Újraindítás után lép életbe.';

  @override
  String get companionCli_remoteNoReply =>
      'Nincs válasz. A másik rádiónak 1.18-as vagy újabb firmware kell, és engedélyeznie kell, hogy Ön használja a parancssorát.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Elküldve. A rádió nem válaszol újraindításra vagy kikapcsolásra.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name megpróbálta használni a rádiója parancssorát: „$command”. Nem volt engedélyezve.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Megpróbálta használni a rádiója parancssorát: „$command”. Nem volt engedélyezve.';
  }

  @override
  String get contact_remoteCli => 'Távoli parancssor engedélyezése';

  @override
  String get contact_remoteCliSubtitle =>
      'Ez a kapcsolat parancsokat futtathat az Ön rádióján';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Engedi, hogy $name irányítsa a rádióját?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name módosíthatja a rádió beállításait, kiolvashatja a Wi‑Fi-jelszavát, átnevezheti a rádióját, valamint újraindíthatja vagy kikapcsolhatja. Csak olyannak engedélyezze, akiben teljesen megbízik.';
  }

  @override
  String get contact_remoteCliAllow => 'Engedélyezés';

  @override
  String get connection_secondApp =>
      'Egy másik alkalmazás is csatlakozik ehhez a rádióhoz. Az üzenetek és a beállítások összekeveredhetnek. Zárja be a másik alkalmazást.';

  @override
  String get wifi_title => 'Wi‑Fi';

  @override
  String get wifi_settingsSubtitle => 'Hálózat, jelszó és kapcsolat';

  @override
  String get wifi_use => 'Wi‑Fi használata';

  @override
  String get wifi_networkName => 'Hálózat neve';

  @override
  String get wifi_password => 'Jelszó';

  @override
  String get wifi_passwordUnchanged => 'Változatlan';

  @override
  String get wifi_showPassword => 'Jelszó megjelenítése';

  @override
  String get wifi_nameMissing => 'Adja meg a hálózat nevét';

  @override
  String get wifi_nameTooLong =>
      'A hálózat neve túl hosszú (legfeljebb 32 bájt)';

  @override
  String get wifi_passwordTooLong => 'A jelszó túl hosszú (legfeljebb 63 bájt)';

  @override
  String get wifi_savedRestart =>
      'Mentve. A Wi‑Fi-módosítások a rádió újraindítása után lépnek életbe.';

  @override
  String get wifi_forget => 'Hálózat elfelejtése';

  @override
  String get wifi_forgetConfirm =>
      'Elfelejti ezt a Wi‑Fi-hálózatot? A rádió újraindítás után nem használja tovább a Wi‑Fi-t.';

  @override
  String wifi_notAccepted(String reply) {
    return 'A rádió ezt nem fogadta el: $reply';
  }

  @override
  String get wifi_noReply => 'Nem válaszol a rádió. Próbálja újra.';

  @override
  String get wifi_restartTitle => 'Újraindítja a rádiót?';

  @override
  String get wifi_later => 'Később';

  @override
  String get wifi_loadFailed =>
      'Nem sikerült beolvasni a Wi‑Fi-beállításokat a rádióról.';

  @override
  String wifi_connectedTo(String address) {
    return 'Csatlakozva · $address';
  }

  @override
  String get wifi_notConnected => 'Nincs Wi‑Fi-kapcsolat';

  @override
  String wifi_portNote(int port) {
    return 'Az azonos hálózaton lévő alkalmazások ezen a porton csatlakozhatnak: $port';
  }

  @override
  String get wifi_connectOverWifi => 'Csatlakozás Wi‑Fi-n';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'A MeshTrax bontja a kapcsolatot ezzel a rádióval, és megnyitja a TCP képernyőt kitöltött címmel ($address) és porttal ($port). Ott koppintson a „Kapcsolódj” gombra.';
  }

  @override
  String get wifi_noteRestart =>
      'A módosítások a rádió újraindítása után lépnek életbe.';

  @override
  String get wifi_noteSecurity =>
      'A Wi‑Fi-hálózatán bárki csatlakozhat a rádióhoz az 5000-es porton. Ehhez nincs jelszó.';

  @override
  String get wifi_noteBattery =>
      'A Wi‑Fi ébren tartja a rádiót, így az akkumulátor gyorsabban lemerül.';

  @override
  String get wifi_noteWrongPassword =>
      'Ha a jelszó hibás, a rádió néhány másodpercenként újrapróbálkozik. A Bluetooth továbbra is működik.';

  @override
  String get room_selfDemoteWarning =>
      'A saját hozzáférésedet módosítod. Ha lemondasz az admin szerepről, csak a szoba saját konzolja adhatja vissza.';

  @override
  String get scanner_offlineMaps => 'Offline térképek';

  @override
  String get appSettings_offlineMaps => 'Offline térképek';

  @override
  String get appSettings_offlineMapsNone => 'Nincs letöltve';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count régió',
      one: '1 régió',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tengeri térképterület',
      one: '1 tengeri térképterület',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count frissítés érhető el',
      one: '1 frissítés érhető el',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Letöltés csak Wi‑Fi-n';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'A letöltések Wi‑Fi-re várnak';

  @override
  String get offlineMaps_title => 'Offline térképek';

  @override
  String get offlineMaps_tabMaps => 'Térképek';

  @override
  String get offlineMaps_tabCharts => 'Tengeri';

  @override
  String get offlineMaps_chartsNotice => 'Navigációra nem alkalmas · Miért?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Javasolt · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast =>
      'Tengeri térképterületek partszakaszonként';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terület',
      one: '1 terület',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '$count letöltve';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '$count kijelölve';
  }

  @override
  String get offlineMaps_selectAll => 'Az összes kijelölése';

  @override
  String get offlineMaps_clearSelection => 'Törlés';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Itt is: $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Még nem érhető el';

  @override
  String get offlineMaps_chartsHint =>
      'A NOAA tengeri térképei partszakasz szerint választhatók ki, a Tengeri lapon.';

  @override
  String offlineMaps_chartsName(String area) {
    return '$area – NOAA tengeri térképek';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terület',
      one: '1 terület',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Letöltött';

  @override
  String get offlineMaps_refresh => 'Új térképek keresése';

  @override
  String get offlineMaps_loading => 'Elérhető térképek betöltése…';

  @override
  String get offlineMaps_serverError => 'A térképszerver nem érhető el';

  @override
  String get offlineMaps_unavailable => 'Még nincsenek elérhető térképek';

  @override
  String get offlineMaps_unavailableHint => 'Nézzen vissza később.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Még nincsenek elérhető NOAA tengeri térképek';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'A lista állapota: $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Frissítse a MeshTraxot a legújabb térképekhez.';

  @override
  String get offlineMaps_world => 'Világ';

  @override
  String get offlineMaps_suggested => 'Javasolt';

  @override
  String get offlineMaps_regions => 'Régiók';

  @override
  String offlineMaps_regionsIn(String name) {
    return '$name régiói';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count benne';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size offline térkép ezen az eszközön';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size offline térkép az SD-kártyán';
  }

  @override
  String get offlineMaps_storeOn => 'Térképek helye';

  @override
  String get offlineMaps_storeOnCard => 'SD-kártya';

  @override
  String get offlineMaps_storeOnPhone => 'Ez a telefon';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size szabad';
  }

  @override
  String get offlineMaps_cardNotIn => 'Nincs a telefonban';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Térképek áthelyezése az SD-kártyára: $done/$total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Térképek áthelyezése erre a telefonra: $done/$total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'A térképek átmásolva. Zárja be a MeshTraxot, és nyissa meg újra az áthelyezés befejezéséhez.';

  @override
  String get offlineMaps_moveWaiting =>
      'A térképek átmásolva. Az áthelyezés befejezéséhez várja meg, amíg a térképletöltések befejeződnek, vagy szakítsa meg őket, majd zárja be a MeshTraxot, és nyissa meg újra.';

  @override
  String get offlineMaps_moveReopen =>
      'Zárja be a MeshTraxot, és nyissa meg újra, hogy a térképeket ezen a telefonon tárolja.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Nincs elég hely a térképek áthelyezéséhez: $needed kell, $free szabad.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Nincs elég hely a letöltéshez: $needed kell, $free szabad.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'A térképek áthelyezése leállt: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'A térképeit tartalmazó SD-kártya nincs a telefonban. Tegye vissza, és nyissa meg újra a MeshTraxot, vagy tárolja a térképeket ezen a telefonon.';

  @override
  String get offlineMaps_cardTakenOut =>
      'A térképeit tartalmazó SD-kártyát kivették. Tegye vissza, majd zárja be a MeshTraxot, és nyissa meg újra.';

  @override
  String get offlineMaps_cardBack =>
      'Az SD-kártya visszakerült. Zárja be a MeshTraxot, és nyissa meg újra a rajta lévő térképek használatához.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'A letöltések várnak: a térképeit tartalmazó SD-kártya nincs a helyén.';

  @override
  String offlineMaps_updates(int count) {
    return 'Frissítések ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Összes frissítése $size';
  }

  @override
  String get offlineMaps_downloading => 'Letöltés';

  @override
  String get offlineMaps_update => 'Frissítés';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Letöltve: $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Frissítés érhető el';

  @override
  String get offlineMaps_otherFiles => 'Egyéb térképfájlok';

  @override
  String get offlineMaps_emptyTitle => 'Még nincsenek offline térképek';

  @override
  String get offlineMaps_emptyBody =>
      'Töltsön le egy régiót, hogy kapcsolat nélkül is használhassa a térképet.';

  @override
  String get offlineMaps_findMaps => 'Térképek keresése';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Törli: $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Ez $size helyet szabadít fel. Később újra letöltheti.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Ezzel $size szabadul fel. Nincs benne a térképkatalógusban, ezért nem tölthető le újra.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name törölve';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done / $total';
  }

  @override
  String get offlineMaps_kindMap => 'Térkép';

  @override
  String get offlineMaps_kindMapDetail =>
      'OpenStreetMap utcák, ösvények, helyek';

  @override
  String get offlineMaps_kindContours => 'Szintvonalak';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Magassági vonalak, a rálátás számításához is';

  @override
  String get offlineMaps_kindUsgs => 'USGS topográfiai térkép';

  @override
  String get offlineMaps_kindUsgsDetail =>
      'Ösvények, patakok, védett területek';

  @override
  String get offlineMaps_kindTerrain => 'Domborzatárnyékolás';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Dombok és hegyek, árnyékolva a térkép alatt';

  @override
  String get offlineMaps_kindCharts => 'NOAA tengeri térképek';

  @override
  String get offlineMaps_usOnly => 'Csak az Egyesült Államok';

  @override
  String offlineMaps_download(String size) {
    return 'Letöltés $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Letöltés';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Nagy letöltés ($size). Használjon Wi‑Fi-t, és tartsa töltőn az eszközt.';
  }

  @override
  String get offlineMaps_waiting => 'Várakozás…';

  @override
  String get offlineMaps_checking => 'Letöltés ellenőrzése…';

  @override
  String get offlineMaps_retrying => 'Újrapróbálás…';

  @override
  String offlineMaps_failed(String error) {
    return 'Sikertelen letöltés: $error';
  }

  @override
  String get offlineMaps_pause => 'Szünet';

  @override
  String get offlineMaps_resume => 'Folytatás';

  @override
  String get offlineMaps_deleteRegion => 'Régió törlése';

  @override
  String get offlineMaps_notInCatalogue => 'Ehhez a régióhoz nem érhető el';

  @override
  String get offlineMaps_notificationRunning => 'Letöltés';

  @override
  String get offlineMaps_notificationPaused => 'Letöltés szüneteltetve';

  @override
  String get offlineMaps_notificationFailed => 'Sikertelen letöltés';

  @override
  String get map_notForNavigation => 'Navigációra nem alkalmas';

  @override
  String get map_chartsNoticeIntro =>
      'A MeshTrax a NOAA tengeri térképadataiból rajzolja ezeket a térképeket, hogy lássa a vizet a rádiói körül, és tervezni tudjon. Ezek nem hivatalos tengeri térképek. Ne navigáljon ezek alapján.';

  @override
  String get map_chartsNoticeWhy => 'Miért:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Elavulnak. A NOAA folyamatosan javítja a térképeit; a letöltött térkép változatlan marad, amíg nem frissíti az Offline térképek alatt.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Kimaradnak dolgok. Sok térképjel, fényszektor és megjegyzés nincs megrajzolva, és egyes feliratok csak nagyításkor jelennek meg.';

  @override
  String get map_chartsNoticePositions =>
      'A pozíciók hibásak vagy elavultak lehetnek. A GPS 10 m (30 ft) vagy nagyobb hibával is mérhet, és egy csomópont csak ott van, ahonnan utoljára jelentkezett.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'A MeshTrax nem tanúsított térképplotter.';

  @override
  String get map_chartsNoticeUse =>
      'Navigációhoz hivatalos, naprakész NOAA tengeri térképeket használjon (papíron, vagy NOAA ENC-ket tanúsított térképplotteren) a legfrissebb hajózási hirdetményekkel.';

  @override
  String get map_downloadForDetail => 'Töltsön le egy régiót a részletekhez';

  @override
  String get map_noCharts => 'Itt nincs tengeri térkép';

  @override
  String get map_myLocation => 'Saját helyzet';

  @override
  String get map_zoomIn => 'Nagyítás';

  @override
  String get map_zoomOut => 'Kicsinyítés';

  @override
  String get gps_on => 'GPS be';

  @override
  String get gps_off => 'GPS ki';

  @override
  String get gps_noPosition =>
      'Még nincs pozíció. Szabad ég alatt az első néhány percig is eltarthat.';

  @override
  String get gps_position => 'Pozíció';

  @override
  String get gps_altitude => 'Magasság';

  @override
  String get gps_turnOnTitle => 'Bekapcsolja a GPS-t?';

  @override
  String get gps_turnOnBody =>
      'A rádió GPS-e ki van kapcsolva. A pozíció megtalálása néhány percig tarthat.';

  @override
  String get gps_turnOn => 'Bekapcsolás';

  @override
  String get gps_notNow => 'Most nem';

  @override
  String get map_zoomInForCharts =>
      'Nagyítson rá a tengeri térképek megtekintéséhez';

  @override
  String map_downloadRegion(String region, String size) {
    return '$region letöltése · $size';
  }

  @override
  String get mapLayers_title => 'Térképrétegek';

  @override
  String get mapLayers_mapType => 'Térképtípus';

  @override
  String get mapLayers_standard => 'Normál';

  @override
  String get mapLayers_usgs => 'USGS topográfiai';

  @override
  String get mapLayers_charts => 'Tengeri térképek';

  @override
  String get mapLayers_notDownloaded => 'Nincs letöltve';

  @override
  String get mapLayers_details => 'Térkép részletei';

  @override
  String get mapLayers_contours => 'Szintvonalak';

  @override
  String get mapLayers_hillShading => 'Domborzatárnyékolás';

  @override
  String get mapLayers_places => 'Helyek';

  @override
  String get mapLayers_parks => 'Parkok';

  @override
  String get mapLayers_dark => 'Sötét térkép';

  @override
  String get mapLayers_downloadedAreas => 'Letöltött területek';

  @override
  String get mapLayers_nodes => 'Csomópontok';

  @override
  String get mapLayers_pins => 'Jelölők';

  @override
  String get mapLayers_guessed => 'Becsült';

  @override
  String get mapLayers_moreFilters => 'További szűrők';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Utoljára látva, kulcselőtag, átfedések';

  @override
  String get map_legend => 'Jelmagyarázat';

  @override
  String get scanner_map => 'Térkép';

  @override
  String get structured_openMap => 'Térkép megnyitása';

  @override
  String get structured_addToCalendar => 'Hozzáadás a naptárhoz';

  @override
  String get structured_details => 'Részletek';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Esemény';

  @override
  String get structured_notice => 'Közlemény';

  @override
  String get structured_repeaterStatus => 'Átjátszók állapota';

  @override
  String get repeaterStatus_stateCritical => 'kritikus';

  @override
  String get repeaterStatus_stateVeryLow => 'nagyon alacsony';

  @override
  String get repeaterStatus_stateLow => 'alacsony';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'a hirdetésére vár';

  @override
  String get repeaterStatus_unreachable => 'nem elérhető';

  @override
  String get repeaterStatus_noReading => 'nincs mérés';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'továbbítás be';

  @override
  String get repeaterStatus_repeatOff => 'továbbítás ki';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count perc';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count óra';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count nap';
  }

  @override
  String repeaterStatus_ago(String time) {
    return '$time ezelőtt';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'következő lekérdezés $time múlva';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kihagyott lekérdezés',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'korábban $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'utolsó szint $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return '$name miatt';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return '$value mérés figyelmen kívül hagyva';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return '$page. oldal / $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Csak szimuláció';

  @override
  String get structured_allDay => 'Egész nap';

  @override
  String get structured_calendarFailed => 'Nem sikerült megnyitni a naptárt';

  @override
  String get structured_today => 'Ma';

  @override
  String get structured_tomorrow => 'Holnap';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nap múlva',
      one: '1 nap múlva',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Elmúlt';

  @override
  String structured_dayOfDays(int day, int total) {
    return '$day. nap ($total közül)';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nap',
      one: '1 nap',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Befejezés dátuma';

  @override
  String get dialog_eventSameDay => 'Ugyanaznap';

  @override
  String get structured_map => 'Térkép';

  @override
  String get structured_navigate => 'Navigálás';

  @override
  String get route_otherApp => 'Megnyitás másik alkalmazásban';

  @override
  String get navigate_otherApp => 'Másik alkalmazás';

  @override
  String get navigate_showDownload => 'Letöltés megnyitása';

  @override
  String get navigate_pickStart => 'Kezdőpont választása';

  @override
  String navigate_routingMissing(String region) {
    return 'A(z) $region offline útvonaladatai nincsenek ezen a telefonon.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'A letöltés mérete $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Ehhez a területhez még nincs offline útvonaltervezés.';

  @override
  String get navigate_noPosition =>
      'Nincs GPS-pozíció. Válasszon kezdőpontot a térképen, vagy használjon másik alkalmazást.';

  @override
  String get structured_channel => 'Csatorna';

  @override
  String get structured_contact => 'Kapcsolat';

  @override
  String get structured_room => 'Szoba';

  @override
  String get structured_repeater => 'Repeater';

  @override
  String get structured_sensor => 'Érzékelő';

  @override
  String get structured_joinChannel => 'Csatlakozás a csatornához';

  @override
  String get structured_addContact => 'Kapcsolat hozzáadása';

  @override
  String get structured_addRoom => 'Szoba hozzáadása';

  @override
  String get structured_addRepeater => 'Repeater hozzáadása';

  @override
  String get structured_addSensor => 'Érzékelő hozzáadása';

  @override
  String get structured_open => 'Csevegés megnyitása';

  @override
  String get structured_added => 'Hozzáadva';

  @override
  String get tray_add => 'Hozzáadás';

  @override
  String get tray_myLocation => 'Saját helyzet';

  @override
  String get tray_pointOnMap => 'Pont a térképen';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Esemény';

  @override
  String get tray_notice => 'Közlemény';

  @override
  String get tray_noRadioPosition =>
      'A rádiójának még nincs pozíciója. Válasszon egyet a térképen.';

  @override
  String get location_sendPositionOnly => 'Csak a pozíció';

  @override
  String get location_sendWithMotion => 'Pozíció, irány, sebesség és magasság';

  @override
  String get location_time => 'Időpont';

  @override
  String get location_timeNow => 'Most';

  @override
  String get location_motionNotKnown => 'Az irány és a sebesség még nem ismert';

  @override
  String get add_title => 'Új csatorna vagy kapcsolat';

  @override
  String get add_or => 'Vagy';

  @override
  String get add_hashtagRow => 'Csatlakozás hashtag-csatornához';

  @override
  String get add_hashtagRowHelp => 'Írja be a nevét a # után';

  @override
  String get add_keyRow => 'Név és kulcs megadása';

  @override
  String get add_keyRowHelp =>
      'Egy csatorna titkos kulcsa vagy egy kapcsolat nyilvános kulcsa';

  @override
  String get add_name => 'Név';

  @override
  String get add_key => 'Kulcs';

  @override
  String get add_keyInvalid =>
      'Egy csatorna kulcsa 32 karakter, egy kapcsolaté 64.';

  @override
  String get add_typePerson => 'Személy';

  @override
  String get add_box => 'Illessze be vagy írja be';

  @override
  String get add_boxHint =>
      'Egy meshcore:// link, <key:type:name>, #hashtag vagy egy kulcs';

  @override
  String get add_paste => 'Beillesztés';

  @override
  String get add_clipboardEmpty => 'Nincs mit beilleszteni.';

  @override
  String get add_unreadableTitle => 'Még nincs mit hozzáadni';

  @override
  String get add_unreadable =>
      'Kapcsolathoz: egy meshcore:// link, <key:type:name>, egy névjegy vagy egy 64 karakteres kulcs. Csatornához: egy meshcore:// link, egy #hashtag vagy egy 32 karakteres titkos kulcs a nevével.';

  @override
  String get add_contactName => 'Név (nem kötelező)';

  @override
  String get add_scanInstructions =>
      'Olvassa be egy kapcsolat vagy csatorna QR-kódját';

  @override
  String get add_scanUnreadable => 'Ez a QR-kód nem kapcsolat és nem csatorna.';

  @override
  String get copy_link => 'Link másolása';

  @override
  String get copy_asText => 'Másolás szövegként';

  @override
  String get share_asText => 'Szövegként';

  @override
  String get dialog_insert => 'Beszúrás';

  @override
  String get dialog_eventTitle => 'Cím';

  @override
  String get dialog_eventDate => 'Dátum';

  @override
  String get dialog_eventStart => 'Kezdés';

  @override
  String get dialog_eventEnd => 'Befejezés';

  @override
  String get dialog_eventNoEnd => 'Nincs befejezési idő';

  @override
  String get dialog_eventPlace => 'Helyszín (nem kötelező)';

  @override
  String get dialog_pickOnMap => 'Kiválasztás a térképen';

  @override
  String get dialog_sosTitle => 'SOS küldése';

  @override
  String get dialog_sosText => 'Mi történt?';

  @override
  String get sos_alsoPublic => 'Küldés a Public csatornára is';

  @override
  String get sos_alsoPublicHint =>
      'Hatótávon belül bárki elolvashatja, a pozíciójával együtt. Egyszer megy el.';

  @override
  String get sos_askingRadio => 'A rádió pozíciójának lekérése…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'A rádió pozíciója: $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Nincs új pozíció. Utolsó ismert: $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Utolsó ismert pozíció, kora ismeretlen.';

  @override
  String get sos_positionTyped => 'Saját pozíció: minden ismétlés ezt küldi.';

  @override
  String get sos_repeats =>
      '2 percenként ismétlődik a pozíciójával, amíg vissza nem vonja; egy „Megkaptam” után 5 percenként.';

  @override
  String get sos_publicOnce => 'A Public csatornán egyszer megy el.';

  @override
  String get sos_traxOnly => 'TRAX mód: csak a TRAX rádiók hallják.';

  @override
  String sos_replacesOther(String chat) {
    return 'Ez visszavonja az SOS-t itt: $chat.';
  }

  @override
  String get sos_active => 'Az SOS aktív';

  @override
  String sos_lastSent(String time) {
    return 'Utoljára elküldve: $time';
  }

  @override
  String get sos_waitingForRadio => 'Várakozás a rádióra a küldéshez';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Megkapták ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Még nincs „Megkaptam”';

  @override
  String get sos_cancel => 'SOS visszavonása';

  @override
  String sos_cancelBody(String chat) {
    return 'Mindenki itt: $chat megkapja: „SOS cancelled”.';
  }

  @override
  String get sos_keep => 'SOS megtartása';

  @override
  String get sos_cancelPending =>
      'SOS visszavonva. Elmegy, amint a rádió csatlakozik.';

  @override
  String sos_stopped(String time) {
    return 'Az SOS a MeshTrax bezárásakor leállt. Utoljára elküldve: $time.';
  }

  @override
  String get sos_sendAgain => 'Újraküldés';

  @override
  String get sos_gotIt => 'Megkaptam';

  @override
  String sos_updated(String time) {
    return 'Frissítve: $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Visszavonva: $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Elküldve: $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Az SOS aktív · utoljára elküldve: $time';
  }

  @override
  String get sos_activeWaiting => 'Az SOS aktív · várakozás a rádióra';

  @override
  String get sos_stoppedSendAgain => 'Az SOS leállt · Újraküldés';

  @override
  String get sos_cancelledWaiting => 'SOS visszavonva · várakozás a rádióra';

  @override
  String get sos_dndStepsSamsung =>
      'A Beállítások a Ne zavarjanak oldalon nyílnak meg. Koppintson az Alkalmazásértesítések, majd az Alkalmazások hozzáadása elemre, válassza ki a MeshTraxot, és csak az SOS-riasztásokat kapcsolja be.';

  @override
  String get sos_dndStepsOther =>
      'A Beállítások az SOS-riasztásoknál nyílnak meg: kapcsolja be a Ne zavarjanak mód felülbírálása kapcsolót. Ha a telefonján ott nincs ilyen kapcsoló, nyissa meg a Ne zavarjanak beállítást, keresse meg a megszakításra jogosult alkalmazásokat, adja hozzá a MeshTraxot, és kapcsolja be az SOS-riasztásokat.';

  @override
  String get notification_sosChannel => 'SOS-riasztások';

  @override
  String get notification_sosChannelDescription =>
      'Önnek vagy egy csevegésébe küldött SOS';

  @override
  String notification_sosFrom(String name) {
    return 'SOS tőle: $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return '$name visszavonta az SOS-t';
  }

  @override
  String get notification_mySosChannel => 'Saját SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Az Ön által küldött SOS, amíg aktív';

  @override
  String get appSettings_sosAlerts => 'SOS-riasztások';

  @override
  String get appSettings_sosAlways =>
      'Az SOS mindig riaszt, némított csevegésben és kikapcsolt üzenetértesítéseknél is.';

  @override
  String get appSettings_sosThroughDnd =>
      'A Ne zavarjanak módban is megszólal.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'A Ne zavarjanak mód elnémítja. Koppintson az átengedéséhez.';

  @override
  String get appSettings_sosBlocked =>
      'A telefonon ki vannak kapcsolva az SOS-riasztások. Koppintson a bekapcsoláshoz.';

  @override
  String get appSettings_sosApple =>
      'A Fókusz és a néma mód ezen az eszközön továbbra is elnémíthatja.';

  @override
  String get appSettings_sosOff =>
      'Az értesítések ki vannak kapcsolva, így az SOS-riasztások is.';

  @override
  String get dialog_noticeTitle => 'Közlemény';

  @override
  String get dialog_noticeText => 'Mit kell mindenkinek tudnia?';

  @override
  String get dialog_labelTitle => 'Pont a térképen';

  @override
  String get dialog_note => 'Megjegyzés (nem kötelező)';

  @override
  String get paste_convertLocation =>
      'Térképlinknek tűnik. Átalakítja Helyszínné?';

  @override
  String get paste_convertEvent =>
      'Naptármegosztásnak tűnik. Átalakítja Eseménnyé?';

  @override
  String get paste_convert => 'Átalakítás';

  @override
  String get paste_resolveFailed => 'Nem sikerült feloldani a linket';

  @override
  String get paste_shortLinkNoPosition =>
      'Ez a rövid link nem tartalmaz pozíciót. Nyissa meg a térképalkalmazásában, és másolja ki a koordinátákat.';

  @override
  String get pinned_dismiss => 'Elvetés';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Csatlakozik ehhez a csatornához: $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Hozzáadja a névjegyeihez: $name?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Már tagja ennek a csatornának: $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Csatlakozott: $name';
  }

  @override
  String get map_pickPositionHint =>
      'Koppintson a térképre egy pozíció kiválasztásához';

  @override
  String get map_legendMesh => 'Mesh-hálózat';

  @override
  String get chartLegend_title => 'Tengeri térképjelek';

  @override
  String get chartLegend_sectionBuoys => 'Bóják és fix jelek';

  @override
  String get chartLegend_sectionLights => 'Fények';

  @override
  String get chartLegend_sectionHazards => 'Veszélyek';

  @override
  String get chartLegend_sectionTides => 'Árapály és áramlások';

  @override
  String get chartLegend_sectionDepths => 'Mélységek és tengerfenék';

  @override
  String get chartLegend_sectionAreas => 'Területek, sávok és vonalak';

  @override
  String get chartLegend_sectionLandmarks => 'Tájékozódási pontok';

  @override
  String get chartLegend_sectionAbbreviations => 'Rövidítések';

  @override
  String get chartLegend_chartNo1 => 'Az összes térképjel: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Zöld hengeres bója';

  @override
  String get chartLegend_portBuoyHint =>
      'Tengerről befelé jövet tartsa a bal oldalán';

  @override
  String get chartLegend_starboardBuoy => 'Piros kúpos bója';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Befelé jövet tartsa a jobb oldalán: hazatérve a piros jobbra marad';

  @override
  String get chartLegend_junctionBuoy => 'Sávos bója';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Hajóút-elágazás: a felső sáv színe szerint kezelje';

  @override
  String get chartLegend_safeWaterBuoy => 'Piros-fehér csíkos';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Körös-körül biztonságos víz, gyakran hajóút bejáratánál';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Fekete-piros sávos';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Kis veszély, körülötte biztonságos víz: kerülje el';

  @override
  String get chartLegend_specialBuoy => 'Sárga bója';

  @override
  String get chartLegend_specialBuoyHint =>
      'Különleges célú, nem irányjelző: horgonyzóhely, kábel, kutatás';

  @override
  String get chartLegend_cardinalBuoy => 'Fekete-sárga';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Kardinális jel: azon az oldalán haladjon el, amelyről a nevét kapta (az USA-ban ritka)';

  @override
  String get chartLegend_mooringBuoy => 'Kikötőbója';

  @override
  String get chartLegend_portBeacon => 'Zöld négyzetes nappali jel';

  @override
  String get chartLegend_portBeaconHint =>
      'Mint a zöld bója: befelé jövet tartsa a bal oldalán';

  @override
  String get chartLegend_starboardBeacon => 'Piros háromszögű nappali jel';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Mint a piros bója: befelé jövet tartsa a jobb oldalán';

  @override
  String get chartLegend_otherBeacon => 'Rombusz alakú nappali jel';

  @override
  String get chartLegend_otherBeaconHint =>
      'Tájékoztatás vagy figyelmeztetés, nem a hajóút oldalát jelzi';

  @override
  String get chartLegend_beaconTower => 'Világítótorony vagy jelzőépítmény';

  @override
  String get chartLegend_topmark => 'Csúcsjel';

  @override
  String get chartLegend_topmarkHint =>
      'A jel tetején lévő forma kiegészíti a jelentését';

  @override
  String get chartLegend_light => 'Fény';

  @override
  String get chartLegend_lightHint =>
      'A magenta fényjel egy fényt jelöl; a felirata megmondja, hogyan villan';

  @override
  String get chartLegend_lightExample => 'Zöld villanó, 4 másodpercenként';

  @override
  String get chartLegend_lightExampleHint =>
      'A fény felirata: ritmus, szín, majd periódus';

  @override
  String get chartLegend_lightFixed => 'Állandó';

  @override
  String get chartLegend_lightFixedHint => 'Folyamatos fény';

  @override
  String get chartLegend_lightFlashing => 'Villanó';

  @override
  String get chartLegend_lightFlashingHint =>
      'Rövid villanások, köztük hosszabb sötét szakasz';

  @override
  String get chartLegend_lightGroup => 'Csoportos villanó';

  @override
  String get chartLegend_lightGroupHint =>
      'Csoportokban villan, itt 2-esével, utána sötét';

  @override
  String get chartLegend_lightComposite => 'Összetett csoport';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 villanás, majd 1: hajóút-elágazást jelöl';

  @override
  String get chartLegend_lightQuick => 'Gyors';

  @override
  String get chartLegend_lightQuickHint => 'Kb. másodpercenként egy villanás';

  @override
  String get chartLegend_lightIsophase => 'Izofázisos';

  @override
  String get chartLegend_lightIsophaseHint => 'Egyforma hosszú fény és sötét';

  @override
  String get chartLegend_lightOcculting => 'Elsötétülő';

  @override
  String get chartLegend_lightOccultingHint =>
      'Tovább világít, mint ameddig sötét';

  @override
  String get chartLegend_lightMorse => 'Morse-kód A';

  @override
  String get chartLegend_lightMorseHint => 'Rövid, hosszú: biztonságos víz';

  @override
  String get chartLegend_lightAlternating => 'Váltakozó';

  @override
  String get chartLegend_lightAlternatingHint => 'Színt vált';

  @override
  String get chartLegend_lightColours => 'Fehér, piros, zöld, sárga';

  @override
  String get chartLegend_lightPeriod => 'Periódus';

  @override
  String get chartLegend_lightPeriodHint => 'Egy teljes ciklus másodpercben';

  @override
  String get chartLegend_rock => 'Víz alatti szikla';

  @override
  String get chartLegend_rockHint => 'Mindig víz borítja, de sekélyen lehet';

  @override
  String get chartLegend_rockAwash => 'Vízszinten lévő szikla';

  @override
  String get chartLegend_rockAwashHint => 'Apálykor a felszín közelében van';

  @override
  String get chartLegend_rockCovers => 'Időnként szárazra kerülő szikla';

  @override
  String get chartLegend_rockCoversHint =>
      'Apálykor kilátszik, dagálykor víz borítja';

  @override
  String get chartLegend_wreckDangerous => 'Veszélyes roncs';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Elég sekélyen van ahhoz, hogy nekimenjen';

  @override
  String get chartLegend_wreck => 'Roncs';

  @override
  String get chartLegend_wreckHint =>
      'Elég mélyen van a felszíni hajóknak; ne horgonyozzon';

  @override
  String get chartLegend_wreckShowing => 'Kiálló roncs';

  @override
  String get chartLegend_wreckShowingHint => 'Egy része kilátszik a vízből';

  @override
  String get chartLegend_obstruction => 'Akadály';

  @override
  String get chartLegend_obstructionHint =>
      'Valami a fenéken; ha ismert, a mélységével';

  @override
  String get chartLegend_foulGround => 'Akadályos fenék';

  @override
  String get chartLegend_foulGroundHint =>
      'Át lehet haladni felette, de ne horgonyozzon és ne halásszon vonóhálóval';

  @override
  String get chartLegend_hazardArea => 'Veszélyes terület széle';

  @override
  String get chartLegend_hazardAreaHint =>
      'Belül sziklák, roncsok vagy akadályok';

  @override
  String get chartLegend_pile => 'Cölöp vagy oszlop';

  @override
  String get chartLegend_floodStream => 'Dagályáram';

  @override
  String get chartLegend_floodStreamHint => 'Árapályáram, amíg a víz emelkedik';

  @override
  String get chartLegend_ebbStream => 'Apályáram';

  @override
  String get chartLegend_ebbStreamHint => 'Árapályáram, amíg a víz apad';

  @override
  String get chartLegend_current => 'Áramlás';

  @override
  String get chartLegend_currentHint =>
      'Az árapálytól függetlenül mindig ugyanarra folyik';

  @override
  String get chartLegend_rips => 'Áramlási hullámzás vagy örvények';

  @override
  String get chartLegend_ripsHint => 'Háborgó, örvénylő víz';

  @override
  String get chartLegend_breakers => 'Törőhullámok';

  @override
  String get chartLegend_breakersHint => 'Sekélyes felett megtörő hullámok';

  @override
  String get chartLegend_sounding => 'Mélységadat';

  @override
  String get chartLegend_soundingHint => 'Mélység átlagos apálykor';

  @override
  String get chartLegend_depthContour => 'Mélységvonal';

  @override
  String get chartLegend_depthContourHint => 'A felirata adja meg a mélységet';

  @override
  String get chartLegend_drying => 'Apálykor szárazra kerül';

  @override
  String get chartLegend_dredged => 'Kotort hajóút';

  @override
  String get chartLegend_dredgedHint => 'A feltüntetett mélységen tartják';

  @override
  String get chartLegend_swept => 'Átvizsgált terület';

  @override
  String get chartLegend_sweptHint =>
      'A feltüntetett mélységig akadálymentesnek ellenőrizve';

  @override
  String get chartLegend_unsurveyed => 'Felméretlen';

  @override
  String get chartLegend_unsurveyedHint => 'Nincs mért mélység';

  @override
  String get chartLegend_weed => 'Moszat vagy hínár';

  @override
  String get chartLegend_restricted => 'Korlátozott terület';

  @override
  String get chartLegend_restrictedHint =>
      'Korlátozott belépés; a vonalkák befelé mutatnak';

  @override
  String get chartLegend_regulatedLimit => 'Szabályozott terület határa';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Horgonyzóhely, kábelterület, lőtér és más: lásd a feliratát';

  @override
  String get chartLegend_greyLimit =>
      'Kotrási lerakóhely, halászterület vagy haltenyészet';

  @override
  String get chartLegend_anchorage => 'Horgonyzóhely';

  @override
  String get chartLegend_anchorBerth => 'Kijelölt horgonyhely';

  @override
  String get chartLegend_noAnchoring => 'Horgonyozni tilos';

  @override
  String get chartLegend_caution => 'Figyelmeztető terület';

  @override
  String get chartLegend_cautionHint => 'Itt legyen különösen óvatos';

  @override
  String get chartLegend_trafficLane => 'Forgalmi sáv';

  @override
  String get chartLegend_trafficLaneHint =>
      'Nagy hajók, egy irányban: derékszögben keresztezze';

  @override
  String get chartLegend_separationZone => 'Elválasztó zóna';

  @override
  String get chartLegend_separationZoneHint =>
      'A forgalmi sávok között: ne hajózzon be';

  @override
  String get chartLegend_precautionary => 'Elővigyázatossági terület';

  @override
  String get chartLegend_precautionaryHint =>
      'Itt hajók futnak össze: legyen óvatos';

  @override
  String get chartLegend_fairway => 'Hajóút';

  @override
  String get chartLegend_fairwayHint => 'Fő hajózási útvonal';

  @override
  String get chartLegend_track => 'Ajánlott útirány';

  @override
  String get chartLegend_ferry => 'Kompútvonal';

  @override
  String get chartLegend_leadingLine => 'Vezetővonal';

  @override
  String get chartLegend_leadingLineHint =>
      'Hozza fedésbe a két jelét, hogy a hajóútban maradjon';

  @override
  String get chartLegend_cable => 'Tenger alatti kábel';

  @override
  String get chartLegend_cableHint => 'Ne horgonyozzon';

  @override
  String get chartLegend_pipeline => 'Tenger alatti csővezeték';

  @override
  String get chartLegend_pipelineHint => 'Ne horgonyozzon';

  @override
  String get chartLegend_overhead => 'Légkábel';

  @override
  String get chartLegend_overheadHint =>
      'Szabad magassága VC jelöléssel szerepel';

  @override
  String get chartLegend_tower => 'Torony';

  @override
  String get chartLegend_windTurbine => 'Szélturbina';

  @override
  String get chartLegend_chimney => 'Kémény';

  @override
  String get chartLegend_mast => 'Árboc vagy antenna';

  @override
  String get chartLegend_church => 'Templom vagy templomtorony';

  @override
  String get chartLegend_flagstaff => 'Zászlórúd';

  @override
  String get chartLegend_dome => 'Kupola';

  @override
  String get chartLegend_landmark => 'Egyéb tájékozódási pont';

  @override
  String get chartLegend_abbrAnch => 'Horgonyzóhely';

  @override
  String get chartLegend_abbrWk => 'Roncs';

  @override
  String get chartLegend_abbrBr => 'Törőhullámok';

  @override
  String get chartLegend_abbrWd => 'Hínár';

  @override
  String get chartLegend_abbrVar => 'Mágneses elhajlás';

  @override
  String get chartLegend_abbrVc => 'Szabad magasság híd vagy kábel alatt';

  @override
  String get chartLegend_abbrTr => 'Torony';

  @override
  String get chartLegend_abbrCh => 'Templom';

  @override
  String get chartLegend_abbrChy => 'Kémény';

  @override
  String get chartLegend_abbrFs => 'Zászlórúd';

  @override
  String get chartLegend_abbrTk => 'Tartály';

  @override
  String get chartLegend_abbrRBn => 'Rádiójeladó';

  @override
  String get chartLegend_abbrCg => 'Parti őrség állomása';

  @override
  String get chartLegend_abbrRacon => 'Radarjeladó: megjelenik a radaron';

  @override
  String get chartLegend_abbrFog =>
      'Ködjelző: kürt, harang, gong, síp vagy sziréna';

  @override
  String get chartLegend_abbrVAis => 'Virtuális jel: csak AIS-en látható';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from–$to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return '$depth felett';
  }

  @override
  String get parkLegend_title => 'Park- és túrajelek';

  @override
  String get parkLegend_campsite => 'Kemping';

  @override
  String get parkLegend_picnicSite => 'Piknikező hely';

  @override
  String get parkLegend_shelter => 'Menedékhely';

  @override
  String get parkLegend_toilets => 'Mosdó';

  @override
  String get parkLegend_drinkingWater => 'Ivóvíz';

  @override
  String get parkLegend_parking => 'Parkoló';

  @override
  String get parkLegend_viewpoint => 'Kilátópont';

  @override
  String get parkLegend_attraction => 'Látnivaló';

  @override
  String get parkLegend_gate => 'Kapu';

  @override
  String get parkLegend_telephone => 'Telefon';

  @override
  String get parkLegend_information => 'Információs tábla';

  @override
  String get parkLegend_guidepost => 'Útjelző tábla';

  @override
  String get roadLegend_title => 'Utak, ösvények és vonalak';

  @override
  String get roadLegend_freeway => 'Autópálya';

  @override
  String get roadLegend_majorRoad => 'Autóút vagy főút';

  @override
  String get roadLegend_road => 'Út';

  @override
  String get roadLegend_track => 'Földút vagy dűlőút';

  @override
  String get roadLegend_trail => 'Ösvény';

  @override
  String get roadLegend_walkway => 'Gyalogút vagy kerékpárút';

  @override
  String get roadLegend_interstate => 'Interstate autópálya';

  @override
  String get roadLegend_usRoute => 'US-főút';

  @override
  String get roadLegend_stateRoute => 'Állami út';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Vasút';

  @override
  String get roadLegend_stream => 'Folyó vagy patak';

  @override
  String get roadLegend_contour => 'Szintvonal';

  @override
  String get roadLegend_park => 'Park határa';

  @override
  String get roadLegend_wilderness => 'Vadonterület vagy nemzeti erdő';

  @override
  String get roadLegend_boundary => 'Állam- vagy megyehatár';

  @override
  String get dialog_noticeExpires => 'Lejárat';

  @override
  String get dialog_noticeNoExpiry => 'Nincs lejárati dátum';

  @override
  String get dialog_noticeExpiryRequired =>
      'Válasszon dátumot (szobában kötelező)';

  @override
  String get dialog_noticeExpiryTime => 'Időpont';

  @override
  String get dialog_noticeEndOfDay => 'A nap végén';

  @override
  String structured_until(String when) {
    return 'Lejár: $when';
  }

  @override
  String get structured_expired => 'Lejárt';

  @override
  String get structured_announcement => 'Bejelentés';

  @override
  String structured_locationOf(String name) {
    return '$name helyzete';
  }

  @override
  String get reaction_searchHint => 'Emoji keresése';

  @override
  String get reaction_noResults => 'Nincs találat';

  @override
  String get share_qrAndLink => 'QR-kód és link megosztása';

  @override
  String get share_roomTitle => 'Szoba megosztása';

  @override
  String get share_contactTitle => 'Kapcsolat megosztása';

  @override
  String get share_roomInstructions =>
      'Olvassa be a kódot a szoba hozzáadásához. A bejelentkezéshez szüksége lesz a szoba jelszavára.';

  @override
  String get share_contactInstructions =>
      'Olvassa be a kódot a kapcsolat hozzáadásához.';

  @override
  String get clearChat_body =>
      'Üzenetek törlése ebből a csevegésből ezen az eszközön. Az új üzenetek továbbra is ide érkeznek.';

  @override
  String get clearChat_olderThanDay => '1 napnál régebbiek';

  @override
  String get clearChat_olderThanWeek => '1 hétnél régebbiek';

  @override
  String get clearChat_olderThanMonth => '1 hónapnál régebbiek';

  @override
  String get clearChat_everything => 'Az összes üzenet';

  @override
  String get chats_markAllRead => 'Összes megjelölése olvasottként';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count csevegés megjelölése olvasottként?',
      one: '1 csevegés megjelölése olvasottként?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Megjelölés';

  @override
  String get chats_nothingUnread => 'Nincs olvasatlan üzenet';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A látható $count csevegés megjelölése olvasottként?',
      one: 'A látható 1 csevegés megjelölése olvasottként?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Mind';

  @override
  String get chats_filterUnread => 'Olvasatlan';

  @override
  String get chats_filterChannels => 'Csatornák';

  @override
  String get chats_filterPeople => 'Személyek';

  @override
  String get chats_filterRooms => 'Szobák';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Nincs csatorna',
      'people': 'Nincs csevegés személyekkel',
      'rooms': 'Nincs szoba',
      'other': 'Nincs csevegés',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Nincs olvasatlan csatorna',
      'people': 'Nincs olvasatlan csevegés személyekkel',
      'rooms': 'Nincs olvasatlan szoba',
      'other': 'Nincs olvasatlan csevegés',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Összes megjelenítése';

  @override
  String get chats_draft => 'Piszkozat';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Némítva';

  @override
  String get chats_pin => 'Kitűzés';

  @override
  String get chats_unpin => 'Kitűzés megszüntetése';

  @override
  String get chats_pinned => 'Kitűzve';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Legfeljebb $count csevegést tűzhet ki',
      one: '1 csevegést tűzhet ki',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Ikon módosítása';

  @override
  String get chatIcon_onlyHere => 'Csak ezen a telefonon';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Ikonok';

  @override
  String get chatIcon_photo => 'Fotó';

  @override
  String get chatIcon_moreEmoji => 'Több emoji';

  @override
  String get chatIcon_pickEmoji => 'Emoji kiválasztása';

  @override
  String get chatIcon_choosePhoto => 'Fotó kiválasztása';

  @override
  String get chatIcon_takePhoto => 'Fotó készítése';

  @override
  String get chatIcon_remove => 'Ikon eltávolítása';

  @override
  String get chatIcon_cropTitle => 'Mozgatás és méretezés';

  @override
  String get chatIcon_usePhoto => 'Fotó használata';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Torony';

  @override
  String get chatIconName_radio => 'Rádió';

  @override
  String get chatIconName_test => 'Teszt';

  @override
  String get chatIconName_signal => 'Jel';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Figyelmeztetés';

  @override
  String get chatIconName_medical => 'Egészségügy';

  @override
  String get chatIconName_fire => 'Tűz';

  @override
  String get chatIconName_quake => 'Földrengés';

  @override
  String get chatIconName_power => 'Áram';

  @override
  String get chatIconName_weather => 'Időjárás';

  @override
  String get chatIconName_sun => 'Nap';

  @override
  String get chatIconName_snow => 'Hó';

  @override
  String get chatIconName_mountain => 'Hegyek';

  @override
  String get chatIconName_forest => 'Erdő';

  @override
  String get chatIconName_water => 'Víz';

  @override
  String get chatIconName_map => 'Térkép';

  @override
  String get chatIconName_flag => 'Zászló';

  @override
  String get chatIconName_camp => 'Tábor';

  @override
  String get chatIconName_waves => 'Hullámok';

  @override
  String get chatIconName_sailing => 'Vitorlázás';

  @override
  String get chatIconName_anchor => 'Horgony';

  @override
  String get chatIconName_hike => 'Túrázás';

  @override
  String get chatIconName_vehicle => 'Jármű';

  @override
  String get chatIconName_motorcycle => 'Motorkerékpár';

  @override
  String get chatIconName_bicycle => 'Kerékpár';

  @override
  String get chatIconName_boat => 'Hajó';

  @override
  String get chatIconName_aircraft => 'Repülő';

  @override
  String get chatIconName_city => 'Város';

  @override
  String get chatIconName_home => 'Otthon';

  @override
  String get chatIconName_group => 'Csoport';

  @override
  String get chatIconName_family => 'Család';

  @override
  String get chatIconName_heart => 'Szív';

  @override
  String get chatIconName_star => 'Csillag';

  @override
  String get chatIconName_chat => 'Csevegés';

  @override
  String get chatIconName_news => 'Hírek';

  @override
  String get chatIconName_event => 'Esemény';

  @override
  String get chatIconName_fun => 'Szórakozás';

  @override
  String get chatIconName_book => 'Könyv';

  @override
  String get chatIconName_code => 'Kód';

  @override
  String get contact_teleBlockedTitle => 'A rádiója letiltja';

  @override
  String contact_teleBlockedBody(String name) {
    return 'A rádiója adatvédelmi beállításai ezt senkivel nem osztják meg, így $name nem kapja meg. Módosítja őket, hogy az engedélyezett partnerei megkapják?';
  }

  @override
  String get contact_teleNotNow => 'Most nem';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'A rádiója ezt senkivel nem osztja meg ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'A rádiója ezt mindenkivel megosztja ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Lekérheti a helyzetét';

  @override
  String get pathfinder_meshTitle => 'Másik hálózat?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'A csatlakozás óta hallott repeaterek többsége a(z) „$other” Pathfinder-térképen van, nem a(z) „$graph” térképen. Átvált rá?';
  }

  @override
  String get pathfinder_meshSwitch => 'Átváltás';

  @override
  String get pathfinder_meshKeep => 'Ez marad';

  @override
  String get pathfinder_graphNameTitle => 'Az új térkép neve';

  @override
  String get pathfinder_graphNameHint => 'Például Washington';

  @override
  String get pathfinder_graphCreate => 'Létrehozás';

  @override
  String get route_pathPaved => 'Aszfalt';

  @override
  String get route_pathDirt => 'Földút';

  @override
  String get route_pathHiking => 'Túrázás';

  @override
  String route_minutes(int minutes) {
    return '$minutes perc';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours ó $minutes perc';
  }

  @override
  String route_to(String destination) {
    return 'Cél: $destination';
  }

  @override
  String get route_clear => 'Útvonal elvetése';

  @override
  String get route_finding => 'Útvonal keresése…';

  @override
  String get route_none => 'Nem található útvonal';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Az útvonal ott ér véget, ahol elfogy az aszfalt. $destination még $distance távolságra van.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Az útvonal ott ér véget, ahol elfogy az út. $destination még $distance távolságra van.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Az útvonal ott ér véget, ahol elfogynak az ösvények. $destination még $distance távolságra van.';
  }

  @override
  String get route_directions => 'Útleírás';

  @override
  String get route_here => 'Útvonal ide';

  @override
  String route_destinationNow(String destination) {
    return 'Jelenlegi cél: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Jelenlegi kiindulópont: $start';
  }

  @override
  String get route_startNowYou => 'Jelenlegi kiindulópont: az Ön helyzete';

  @override
  String route_from(String start) {
    return 'Kiindulópont: $start';
  }

  @override
  String get route_fromYou => 'Kiindulópont: az Ön helyzete';

  @override
  String get route_useMyPosition => 'Saját helyzet használata';

  @override
  String get route_noHeights =>
      'Ehhez a területhez nincsenek magassági adatok.';

  @override
  String get route_noHeightsHiking =>
      'Ehhez a területhez nincsenek magassági adatok, ezért a menetidő nem veszi figyelembe az emelkedőket.';

  @override
  String get route_options => 'Útvonal-beállítások';

  @override
  String get route_optionsReset => 'Visszaállítás';

  @override
  String get route_prefer => 'Szempont';

  @override
  String get route_dirtFastest => 'Leggyorsabb';

  @override
  String get route_dirtBalanced => 'Középút';

  @override
  String get route_dirtDirect => 'Legrövidebb';

  @override
  String get route_dirtFastestHelp => 'Földút csak ott, ahol gyorsabb.';

  @override
  String get route_dirtBalancedHelp => 'Földút, ha érdemben rövidít.';

  @override
  String get route_dirtDirectHelp =>
      'A legrövidebb út, akkor is, ha lassú földutakon vezet.';

  @override
  String get route_avoid => 'Kerülendő';

  @override
  String get route_avoidHighways => 'Autópályák';

  @override
  String get route_avoidTolls => 'Fizetős utak';

  @override
  String get route_avoidFerries => 'Kompok';

  @override
  String get route_hardestTrail => 'Legnehezebb ösvény';

  @override
  String get route_trailT1 => 'T1 Túrázás';

  @override
  String get route_trailT2 => 'T2 Hegyi túrázás';

  @override
  String get route_trailT3 => 'T3 Nehéz hegyi túrázás';

  @override
  String get route_trailT4 => 'T4 Alpesi túrázás';

  @override
  String get route_trailT5 => 'T5 Nehéz alpesi túrázás';

  @override
  String get route_trailT6 => 'T6 Nagyon nehéz alpesi túrázás';

  @override
  String get route_climbs => 'Emelkedők';

  @override
  String get route_climbsAvoid => 'Kerülendő';

  @override
  String get route_climbsSome => 'Néhány';

  @override
  String get route_climbsAny => 'Mindegy';

  @override
  String get route_pace => 'Tempó';

  @override
  String get route_paceSlow => 'Lassú';

  @override
  String get route_paceNormal => 'Normál';

  @override
  String get route_paceFast => 'Gyors';

  @override
  String get place_nrhp => 'Történelmi Helyek Nemzeti Nyilvántartása';

  @override
  String get place_textCredit => 'Szöveg: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Tovább a Wikipedián';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Fotó: $author, $licence';
  }

  @override
  String get search_hint => 'Helyek, címek vagy koordináták keresése';

  @override
  String get search_noPlaces =>
      'A helyek kereséséhez töltse le az Érdekes helyeket. Koordinátákra enélkül is kereshet.';

  @override
  String get search_noResults => 'Nincs találat';

  @override
  String search_near(String name) {
    return '$name közelében';
  }

  @override
  String get coordFormat_decimalDegrees => 'Tizedes fok';

  @override
  String get coordFormat_degreesMinutes => 'Fok és perc';

  @override
  String get coordFormat_dms => 'Fok, perc, másodperc';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Maidenhead-lokátor';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Csúcs';

  @override
  String get poiKind_volcano => 'Vulkán';

  @override
  String get poiKind_saddle => 'Hegynyereg';

  @override
  String get poiKind_pass => 'Hágó';

  @override
  String get poiKind_spring => 'Forrás';

  @override
  String get poiKind_hotSpring => 'Hőforrás';

  @override
  String get poiKind_waterfall => 'Vízesés';

  @override
  String get poiKind_cave => 'Barlang';

  @override
  String get poiKind_arch => 'Sziklaív';

  @override
  String get poiKind_glacier => 'Gleccser';

  @override
  String get poiKind_rock => 'Szikla';

  @override
  String get poiKind_cliff => 'Sziklafal';

  @override
  String get poiKind_beach => 'Strand';

  @override
  String get poiKind_trailhead => 'Túraútvonal kezdőpontja';

  @override
  String get poiKind_campground => 'Kemping';

  @override
  String get poiKind_picnicSite => 'Piknikező hely';

  @override
  String get poiKind_hut => 'Menedékház';

  @override
  String get poiKind_shelter => 'Menedékhely';

  @override
  String get poiKind_drinkingWater => 'Ivóvíz';

  @override
  String get poiCaveat_spring => 'Kiszáradhatott vagy nem biztonságos';

  @override
  String get poiCaveat_drinkingWater => 'Elzárhatták';

  @override
  String get poiKind_toilets => 'Mosdó';

  @override
  String get poiKind_viewpoint => 'Kilátópont';

  @override
  String get poiKind_attraction => 'Látnivaló';

  @override
  String get poiKind_observatory => 'Csillagvizsgáló';

  @override
  String get poiKind_zoo => 'Állatkert';

  @override
  String get poiKind_themePark => 'Vidámpark';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Bánya';

  @override
  String get poiKind_mineShaft => 'Bányaakna';

  @override
  String get poiKind_adit => 'Táró';

  @override
  String get poiKind_ghostTown => 'Szellemváros';

  @override
  String get poiKind_ruins => 'Romok';

  @override
  String get poiKind_monument => 'Emlékmű';

  @override
  String get poiKind_memorial => 'Emlékhely';

  @override
  String get poiKind_fort => 'Erőd';

  @override
  String get poiKind_historic => 'Történelmi hely';

  @override
  String get poiKind_rangerStation => 'Parkőrállomás';

  @override
  String get poiKind_visitorCenter => 'Látogatóközpont';

  @override
  String get poiKind_hospital => 'Kórház';

  @override
  String get poiKind_police => 'Rendőrség';

  @override
  String get poiKind_fireStation => 'Tűzoltóság';

  @override
  String get poiKind_emergencyPhone => 'Segélyhívó telefon';

  @override
  String get poiKind_fuel => 'Benzinkút';

  @override
  String get poiKind_restArea => 'Pihenőhely';

  @override
  String get poiKind_travelCenter => 'Szolgáltató pihenőhely';

  @override
  String get poiKind_museum => 'Múzeum';

  @override
  String get poiKind_city => 'Város';

  @override
  String get poiKind_town => 'Település';

  @override
  String get poiKind_locality => 'Terület';

  @override
  String get poiKind_lake => 'Tó';

  @override
  String get poiKind_river => 'Folyó';

  @override
  String get poiKind_valley => 'Völgy';

  @override
  String get poiKind_range => 'Hegyvonulat';

  @override
  String get poiKind_trail => 'Ösvény';

  @override
  String get poiKind_dirtRoad => 'Földút';

  @override
  String get poiKind_road => 'Út';

  @override
  String get poiKind_address => 'Cím';

  @override
  String get poiKind_place => 'Hely';

  @override
  String get offlineMaps_kindRouting => 'Terepi útvonaltervezés';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Útvonalak ösvényeken, földutakon és aszfaltutakon';

  @override
  String get offlineMaps_kindPoi => 'Érdekes helyek';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Kereshető helyek Wikipedia-leírásokkal';

  @override
  String get offlineMaps_kindAddresses => 'Címek';

  @override
  String get offlineMaps_kindAddressesDetail => 'Kereshető címek házszámmal';

  @override
  String get offlineMaps_useDrive => 'Meghajtó használata';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Térképek a(z) $name meghajtóról, $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Vissza az internethez';

  @override
  String get offlineMaps_keepOpen =>
      'Telepítés a meghajtóról. Tartsa nyitva a MeshTraxot.';

  @override
  String get offlineMaps_driveRemoved =>
      'A meghajtót eltávolították. Ismét az internetes térképek látszanak.';

  @override
  String get offlineMaps_readingDrive => 'A meghajtó olvasása…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Ott nincsenek MeshTrax-térképek. Válassza a meghajtón a MeshTrax-maps mappát.';

  @override
  String offlineMaps_driveError(String error) {
    return 'A meghajtó nem olvasható: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      'Leállítja a telepítést a meghajtóról?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Ami már telepítve van, az ezen az eszközön marad.';

  @override
  String get offlineMaps_stopDrive => 'Leállítás';

  @override
  String get offlineMaps_keepInstalling => 'Telepítés folytatása';

  @override
  String offlineMaps_install(String size) {
    return 'Telepítés: $size';
  }

  @override
  String get offlineMaps_installTotal => 'Telepítés';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Ezen az eszközön újabb útvonaladatok vannak, mint a meghajtón.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'A meghajtó útvonaladatai nem fedik le az eszköz összes régióját.';

  @override
  String get offlineMaps_kindWaterRouting => 'Vízi útvonaltervezés';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Útvonalak a vízen';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Útvonalak a vízen. A tengeri térkép is letöltődik vele.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Útvonalak a vízen. A tengeri térkép is frissül vele.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Újraépítés alatt az új tengeri térképekhez';

  @override
  String get map_search => 'Keresés';

  @override
  String get map_fullScreen => 'Teljes képernyő';

  @override
  String get map_leaveFullScreen => 'Kilépés a teljes képernyőből';

  @override
  String get map_fullScreenHintBack =>
      'A teljes képernyőből a Vissza gombbal vagy ugyanezzel a gombbal léphet ki.';

  @override
  String get map_fullScreenHintTap =>
      'A teljes képernyőből ugyanezzel a gombbal léphet ki.';

  @override
  String get map_fullScreenHintKey =>
      'A teljes képernyőből az Esc billentyűvel vagy ugyanezzel a gombbal léphet ki.';

  @override
  String get route_fromHere => 'Útvonal innen';

  @override
  String get route_startSet =>
      'Kiindulópont beállítva. Most válassza ki, hová szeretne menni.';

  @override
  String get route_noStart =>
      'Nincs kiindulópont. Nyomjon hosszan a térképre, és válassza az „Útvonal innen” lehetőséget.';

  @override
  String get route_noData =>
      'Töltse le ehhez a régióhoz a Terepi útvonaltervezést az Offline térképek alatt.';

  @override
  String get route_pin => 'Kijelölt pont';

  @override
  String get water_yourBoat => 'Az Ön hajója';

  @override
  String get water_yourBoatIntro =>
      'Minden vízi útvonal ezekhez igazodik. Később az Útvonal-beállításokban módosíthatja őket.';

  @override
  String water_boatDraft(String draft, String keel) {
    return '$draft merülés + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance a parttól';
  }

  @override
  String water_boatMast(String height) {
    return '$height árboc';
  }

  @override
  String get water_classRestricted => 'Korlátozott terület';

  @override
  String get water_classCaution => 'Figyelmeztető terület';

  @override
  String get water_classMilitary => 'Katonai terület';

  @override
  String get water_classAnchorage => 'Horgonyzóhely';

  @override
  String get water_classDumping => 'Lerakóhely';

  @override
  String get water_classTrafficLane => 'Forgalmi sáv';

  @override
  String get water_classSeparation => 'Elválasztó zóna';

  @override
  String get water_classPrecautionary => 'Elővigyázatossági terület';

  @override
  String get water_classInshoreTraffic => 'Parti forgalmi zóna';

  @override
  String get water_classMarineFarm => 'Haltenyészet';

  @override
  String get water_classBridge => 'Híd';

  @override
  String get water_classCable => 'Légkábel';

  @override
  String get water_classPipe => 'Légi csővezeték';

  @override
  String get water_classConveyor => 'Szállítószalag';

  @override
  String get water_classGate => 'Zsilipkapu';

  @override
  String get water_movedLand =>
      'az a pont szárazföldön vagy a tengeri térképeken kívül van';

  @override
  String get water_movedShallow => 'ott túl sekély a víz';

  @override
  String get water_movedHazard =>
      'olyan veszély közelében van, amely túl sekélyen van a hajónak';

  @override
  String get water_movedNoEntry => 'oda tilos a behajózás';

  @override
  String get water_movedMast => 'ott valami alacsonyabb az árbocnál';

  @override
  String water_startMoved(String distance, String why) {
    return 'Az útvonal a kiválasztott ponttól $distance távolságra kezdődik: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Az útvonal a kiválasztott ponttól $distance távolságra ér véget: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Az útvonal $destination előtt $distance távolságra véget ér: a térkép szerint $band mély. Legfeljebb $draft merülésű hajók jutnak át.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Az útvonal $destination előtt $distance távolságra véget ér: a térkép szerint $band mély, túl sekély az áthaladáshoz.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Az útvonal $destination előtt $distance távolságra véget ér: $objects túl alacsony az árbochoz.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Az útvonal $destination előtt $distance távolságra véget ér: a térképen nincs összekötő víz.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Az útvonal $destination előtt $distance távolságra véget ér: túl hosszú egyetlen útvonalhoz. Tervezze meg részletekben.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Legkisebb mélység: a térkép szerint $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Legkisebb szabad magasság $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Legkisebb szabad magasság $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Sekélyebb, mint $depth';
  }

  @override
  String get water_poorSurvey => 'Hiányosan felmért';

  @override
  String get water_needsOpening => 'nyitni kell';

  @override
  String get water_magneticModelOld =>
      'Irányszögek egy 2030-ig érvényes mágneses modellből';

  @override
  String water_couldntKeep(String distance) {
    return 'A parthoz közelebb, mint $distance';
  }

  @override
  String get water_onTheWay => 'Útközben';

  @override
  String water_stretch(String length, String from) {
    return '$length, $from megtétele után';
  }

  @override
  String get water_speed => 'Sebesség';

  @override
  String get water_draft => 'Merülés';

  @override
  String get water_underKeel => 'Szabad víz a gerinc alatt';

  @override
  String get water_preferDepth => 'Kívánt mélység';

  @override
  String get water_none => 'Nincs';

  @override
  String get water_mastHeight => 'Árbocmagasság';

  @override
  String get water_offLand => 'Távolság a parttól';

  @override
  String get water_avoidLanes => 'Forgalmi sávok';

  @override
  String get water_avoidSecurity => 'Biztonsági zónák';

  @override
  String get water_avoidOpening => 'Nyitható hidak';

  @override
  String get water_notForNavigation => 'Navigációra nem alkalmas';

  @override
  String get water_noData =>
      'Töltse le ehhez a tengeri térképterülethez a Vízi útvonaltervezést az Offline térképek alatt.';

  @override
  String water_routingMissing(String area) {
    return 'A(z) $area vízi útvonaladatai nincsenek ezen a telefonon.';
  }

  @override
  String get route_onLand => 'Útvonal szárazföldön';

  @override
  String get route_onWater => 'Útvonal vízen';

  @override
  String get water_noTiles => 'Itt nincs vízi útvonaltervezés';

  @override
  String get water_mixedBuilds =>
      'Frissítse a Vízi útvonaltervezést az Offline térképek alatt: a területei különböző kiadásúak.';

  @override
  String get water_noWater => 'Itt nincs a hajó számára használható víz';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hídnyílás alatt, a térképen jelöletlen szabad magassággal',
      one: '1 hídnyílás alatt, a térképen jelöletlen szabad magassággal',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Koordinátaformátum';

  @override
  String get map_copyPosition => 'Pozíció másolása';

  @override
  String get sheet_copyKey => 'Kulcs másolása';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Védett terület';

  @override
  String get common_more => 'Több';

  @override
  String get common_less => 'Kevesebb';

  @override
  String get locationSharing_noPosition =>
      'A rádiójának még nincs helyzete, így senki sem láthatja';

  @override
  String get locationSharing_adverts => 'Helyzet a bejelentésekben';

  @override
  String get dialog_positionHint =>
      'Illesszen be koordinátákat vagy térképlinket';

  @override
  String get dialog_positionUnreadable => 'Itt nem olvasható ki pozíció';

  @override
  String get locationSharing_share => 'Helyzetem megosztása';

  @override
  String get chats_advertise => 'Bejelentés';

  @override
  String get tray_drawing => 'Rajz';

  @override
  String get drawing_tabDraw => 'Rajzolás';

  @override
  String get drawing_tabPaste => 'Beillesztés';

  @override
  String get drawing_toolPen => 'Toll';

  @override
  String get drawing_toolLine => 'Vonal';

  @override
  String get drawing_toolRect => 'Téglalap';

  @override
  String get drawing_toolCircle => 'Kör';

  @override
  String get drawing_toolEllipse => 'Ellipszis';

  @override
  String get drawing_toolArrow => 'Nyíl';

  @override
  String get drawing_undo => 'Visszavonás';

  @override
  String get drawing_caption => 'Képaláírás';

  @override
  String get drawing_captionHint => 'Nem kötelező, a kép alatt jelenik meg';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max bájt';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pont',
      one: '1 pont',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Minden megrajzolt pont megmarad.';

  @override
  String drawing_simplified(String percent) {
    return 'Egyszerűsítve: a vonalak eltérése legfeljebb a rajz méretének $percent%-a.';
  }

  @override
  String get drawing_tooDetailed =>
      'Egyszerűsítve is túl részletes egy üzenethez. Vonjon vissza egy vonást, vagy használjon alakzatokat, amelyek sokkal kevesebb helyet foglalnak.';

  @override
  String get drawing_empty =>
      'Rajzoljon az ujjával, vagy válasszon egy alakzatot.';

  @override
  String get drawing_pasteHint =>
      'Illesszen be egy SVG-fájlt vagy útvonaladatot, például: M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'SVG használata';

  @override
  String get drawing_pasteNote =>
      'Színek és kitöltések nélkül, vonalakként megy el, és az olvasó tollszínében jelenik meg.';

  @override
  String get drawing_pasteEmpty =>
      'Előbb illesszen be SVG-t vagy útvonaladatot.';

  @override
  String get drawing_pasteTooBig =>
      'Ez túl nagy vagy túl részletes a beolvasáshoz. Illesszen be egy kisebb SVG-t.';

  @override
  String get drawing_pasteUnreadable =>
      'Ez nem olyan SVG, amelyet az alkalmazás be tud olvasni.';

  @override
  String get drawing_pasteNothing =>
      'Ebben az SVG-ben nincs semmi látható, amit ki lehetne rajzolni.';

  @override
  String get drawing_copySvg => 'SVG másolása';

  @override
  String get appSettings_drawings => 'Rajzok';

  @override
  String get appSettings_drawingsSubtitle =>
      'SVG-ként küldött képek, és hogyan jelennek meg itt';

  @override
  String get drawingSettings_show => 'Rajzok megjelenítése';

  @override
  String get drawingSettings_showSubtitle =>
      'Kikapcsolva helyettük az SVG-kód jelenik meg';

  @override
  String get drawingSettings_penColor => 'Tollszín';

  @override
  String get drawingSettings_colorCode => 'Színkód';

  @override
  String get drawingSettings_lineWidth => 'Vonalvastagság';

  @override
  String get drawingSettings_glow => 'Ragyogás';

  @override
  String get drawingSettings_scanlines => 'Csíkozás';

  @override
  String get drawing_toolRoute => 'Útvonal';

  @override
  String get drawing_toolX => 'X-jel';

  @override
  String get drawing_routeHint =>
      'Koppintson a pontok hozzáadásához. A befejezéshez koppintson újra az utolsó pontra.';

  @override
  String get drawing_mapNone => 'Nincs';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Rajzolás itt';

  @override
  String get drawing_moveMap => 'Térkép mozgatása';

  @override
  String get drawing_mapHint =>
      'Keresse meg a helyet a térkép mozgatásával és nagyításával, majd koppintson a „Rajzolás itt” gombra.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance széles terület';
  }

  @override
  String get drawing_mapNotDownloaded => 'Ez a terület nincs letöltve';

  @override
  String get listFilter_hopsAway => 'Ugrások száma';

  @override
  String get listFilter_lastHeard => 'Utoljára hallva';

  @override
  String get listFilter_heardAnyTime => 'Bármikor';

  @override
  String get listFilter_heardHour => 'Az utolsó óra';

  @override
  String get listFilter_heardTwoDays => 'Utolsó 48 óra';

  @override
  String get listFilter_heardWeek => 'Utolsó 7 nap';

  @override
  String settings_radioFirmware(String version) {
    return 'Rádió firmware $version';
  }

  @override
  String get settings_locationTapMap =>
      'Koppints a térképre a pozíció megadásához, vagy írd be a számokat.';

  @override
  String get settings_locationGpsNote =>
      'Bekapcsolt GPS mellett a rádió lecseréli ezt a pozíciót, amint a GPS helyzetet talál.';

  @override
  String get settings_gpsSleep => 'GPS-alvás';

  @override
  String get settings_gpsSleepAlwaysOn => 'Mindig bekapcsolva';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count percenként ébred',
      one: 'Percenként ébred',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count óránként ébred',
      one: 'Óránként ébred',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Energiát takarít meg. A helyzet ennyire régi lehet.';

  @override
  String get settings_gpsSleepFailed => 'A rádió nem módosította a GPS-alvást';

  @override
  String get settings_gpsSleepTrax =>
      'A TRAX bekapcsolva tartja, amíg ki nem lépsz';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ugrás',
      one: '1 ugrás',
      zero: 'Közvetlen',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Rálátás';

  @override
  String get los_reachFromMe => 'Rádiós hatótáv a pozíciómból';

  @override
  String get los_lineFromMe => 'Rálátás a pozíciómból';

  @override
  String get los_reachFromHere => 'Rádiós hatótáv innen';

  @override
  String los_reachFrom(String name) {
    return 'Rádiós hatótáv: $name';
  }

  @override
  String get los_reach => 'Rádiós hatótáv';

  @override
  String get los_clear => 'Szabad';

  @override
  String get los_marginal => 'Határeset';

  @override
  String get los_blocked => 'Takarva';

  @override
  String get los_cantTell => 'Nincs adat';

  @override
  String get los_checking => 'Ellenőrzés…';

  @override
  String get los_failed => 'A rálátást itt nem sikerült kiszámítani.';

  @override
  String get los_pickTarget =>
      'Koppintson egy személyre vagy egy helyre a térképen.';

  @override
  String get los_noPosition =>
      'A pozíciója még nem ismert. Koppintson a térképre, hogy onnan induljon.';

  @override
  String get los_nothingInWay => 'Nincs akadály.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Öntől $distance távolságra a terep $height magasan a vonal felett van.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'A kezdőponttól $distance távolságra a terep $height magasan a vonal felett van.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Öntől $distance távolságra a terep mindössze $height mélyen van a vonal alatt.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'A kezdőponttól $distance távolságra a terep mindössze $height mélyen van a vonal alatt.';
  }

  @override
  String get los_higherHelps => 'Magasabb hely vagy magasabb antenna segít.';

  @override
  String los_noContours(String length) {
    return 'A vonal $length hosszú szakaszán nincsenek szintvonalak.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'A vonal $length hosszú szakaszán nincsenek szintvonalak ($regions).';
  }

  @override
  String get los_noContoursArea =>
      'A terület egy részén nincsenek szintvonalak.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'A terület egy részén nincsenek szintvonalak ($regions).';
  }

  @override
  String get los_noHeightData =>
      'Ehhez a területhez még nincsenek magassági adatok.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Szintvonalak letöltése: $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Töltse le itt a szintvonalakat a túra előtt (internet kell).';

  @override
  String get los_spotBelowLowest => 'Tengerszint alatt: a magasság ismeretlen.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name tengerszint alatt van: a magasság ismeretlen.';
  }

  @override
  String get los_youBelowLowest =>
      'Ön tengerszint alatt van: a magasság ismeretlen. Bekapcsolt GPS mellett a rádió magasságát használja.';

  @override
  String get los_noLinesNear =>
      'E vég közelében nincs szintvonal: a magasság ismeretlen.';

  @override
  String get los_from => 'Honnan';

  @override
  String get los_to => 'Hová';

  @override
  String get los_thisRadio => 'Ez a rádió';

  @override
  String get los_me => 'Én';

  @override
  String los_meAgo(String age) {
    return 'Én, $age';
  }

  @override
  String get los_meByHand => 'Én, kézzel megadott pozíció';

  @override
  String get los_meNotYetGps => 'Én, a pozíciót a GPS még nem frissítette';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antenna';

  @override
  String get los_handHeld => 'Kézi';

  @override
  String get los_vehicle => 'Jármű';

  @override
  String get los_raised => 'Magasított';

  @override
  String get los_raisedTitle => 'Magasított antenna';

  @override
  String get los_raisedLabel => 'Magasság a talaj felett';

  @override
  String get los_terrainOnly => 'Csak terep, a letöltött szintvonalakból.';

  @override
  String los_credits(String credits) {
    return 'Magasságok: $credits';
  }

  @override
  String get los_aboutTitle => 'A rálátásról';

  @override
  String get los_helpBody =>
      'A válasz csak a terepen alapul, amelyet a letöltött szintvonalakból olvas ki. Nem tud fákról, épületekről, emberekről, villanyvezetékekről vagy más antennákról, és egy dombtető akár egy szintvonallal magasabb is lehet, mint ami ki van rajzolva.\n\nA „Szabad” azt jelenti, hogy a terep nincs útban. Ez nem garantálja, hogy egy üzenet átjut. A „Határeset” azt jelenti, hogy a terep közel kerül a vonalhoz. A „Takarva” azt jelenti, hogy a terep útban van: egy üzenet még átjuthat egy alacsony gerincen, de ne számítson rá.\n\nPróbálja ki terepen a saját rádióival, mielőtt megbízna benne.';

  @override
  String los_reachShaded(String distance) {
    return 'Színezett: a terep nem takarja a kézi rádiót, $distance távolságig.';
  }

  @override
  String get los_reachUnknownPart =>
      'A terep egy része nem számítható ki (tengerszint alatt), ezért nincs színezve.';

  @override
  String get los_reachTapHint =>
      'Koppintson a térképre vagy egy névre, hogy lássa a rálátást odáig.';

  @override
  String get los_positionGuessed => 'Becsült pozíció';

  @override
  String los_positionGuessedVia(String names) {
    return 'Becsült pozíció ($names közvetítésével)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Messzebbre ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Nincs senki pozícióval $distance távolságon belül.';
  }

  @override
  String get offlineMaps_losContours => 'Szintvonalak a rálátáshoz';

  @override
  String get contacts_deleteComesBack =>
      'A rádió magától elmenti az ilyen típusú névjegyet, ezért visszakerül, amikor legközelebb hallja.';

  @override
  String get tray_contact => 'Névjegy';

  @override
  String get shareContact_title => 'Névjegy megosztása';

  @override
  String get shareContact_myContact => 'Saját névjegy';

  @override
  String get regions_title => 'Régiók';

  @override
  String get regions_settingsSubtitle =>
      'Egy csatorna üzenetei egy területen maradnak';

  @override
  String get regions_intro =>
      'A régió egy csatorna üzeneteit azoknál a jelismétlőknél tartja, amelyek egy területet szolgálnak ki. Az a jelismétlő, amely nem ismeri a régiót, nem adja tovább az üzenetet, ezért a környéked jelismétlői által használt neveket használd.';

  @override
  String get regions_yourRegions => 'A régióid';

  @override
  String get regions_empty =>
      'Még nincs régió. Add hozzá a nevet, amelyet a környéked jelismétlői használnak.';

  @override
  String get regions_add => 'Régió hozzáadása';

  @override
  String get regions_nameLabel => 'A régió neve';

  @override
  String get regions_nameHelp =>
      'A kis- és nagybetű számít: az SF és az sf két különböző régió.';

  @override
  String get regions_nameBadCharacter =>
      'Szóköz, pont, vessző és a legtöbb írásjel nem megengedett.';

  @override
  String get regions_nameTooLong => 'Túl hosszú: legfeljebb 30 bájt.';

  @override
  String get regions_nameExists => 'Már szerepel a listádon.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count csatorna használja',
      one: '1 csatorna használja',
      zero: 'Egy csatorna sem használja',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Törlöd: $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count csatorna használja ezt a régiót. Régió nélkül maradnak.',
      one: '1 csatorna használja ezt a régiót. Régió nélkül marad.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'A rádió alapértelmezett régiója';

  @override
  String get regions_radioDefaultHelp =>
      'A rádión tárolódik. A saját régió nélküli csatornák, a közvetlen üzenetek és a hirdetések használják, bármelyik alkalmazásból.';

  @override
  String get regions_none => 'Nincs';

  @override
  String get regions_radioNoAnswer =>
      'A rádió nem fogadta el a változást. Próbáld újra.';

  @override
  String get regions_inQr => 'Régió a csatornák QR-kódjában';

  @override
  String get regions_inQrSubtitle =>
      'Bekapcsolva: a csatorna QR-kódja tartalmazza a régióját, és egy beolvasott kód beállítja a benne lévő régiót.';

  @override
  String get regions_unsupported =>
      'Ennek a rádiónak a firmware-e túl régi a régiókhoz.';

  @override
  String get channelRegion_title => 'Régió';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Nincs (a rádió alapértelmezése: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Mindenhol (régió nélkül)';

  @override
  String get channelRegion_help =>
      'Ennek a csatornának az üzenetei csak a régióját ismerő jelismétlőkön mennek át.';

  @override
  String get channelRegion_manage => 'Régiók kezelése';

  @override
  String channelRegion_qrLine(String name) {
    return 'Régió: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Mely régiókat adja tovább ez a jelismétlő';

  @override
  String get repeaterRegions_reading => 'A jelismétlő régióinak olvasása…';

  @override
  String get repeaterRegions_tooOld =>
      'Ennek a jelismétlőnek a firmware-e túl régi ahhoz, hogy itt kezeld a régióit. 1.15 vagy újabb kell.';

  @override
  String get repeaterRegions_noAnswer =>
      'A jelismétlő nem válaszolt. Próbáld újra.';

  @override
  String get repeaterRegions_noRegion => 'Régió nélküli üzenetek ismétlése';

  @override
  String get repeaterRegions_noRegionHelp =>
      'A legtöbben régió nélkül küldenek. Kikapcsolva ez a jelismétlő nem adja tovább az üzeneteiket.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Leállítod a régió nélküli üzenetek ismétlését?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'A közelben senkit, aki nem használ régiót, nem ismétel többé ez a jelismétlő.';

  @override
  String get repeaterRegions_turnOff => 'Kikapcsolás';

  @override
  String get repeaterRegions_own => 'A jelismétlő saját régiója';

  @override
  String get repeaterRegions_ownHelp =>
      'A hirdetései ezt használják, és a válaszai is, ha nem tudja, melyik régióban jött egy kérés.';

  @override
  String get repeaterRegions_onRepeater => 'Régiók ezen a jelismétlőn';

  @override
  String get repeaterRegions_empty =>
      'Még nincs régió. Egy régióval küldött üzenetet itt csak akkor ismétel, ha a régióját hozzáadtad.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'A jelismétlő listája hosszú, és a válaszát levágta, ezért itt hiányozhatnak régiók.';

  @override
  String get repeaterRegions_repeated => 'Ismétli';

  @override
  String get repeaterRegions_notRepeated => 'Nem ismétli';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Eltávolítod $name régiót a jelismétlőről?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'A jelismétlőn még vannak régiók e régió alatt. Előbb azokat távolítsa el.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'A jelismétlő válasza: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'A te régióidból';

  @override
  String get repeaterRegions_alreadyThere => 'Már szerepel ezen a jelismétlőn.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'A(z) $name régió belefoglalása';
  }

  @override
  String get channelRegion_nearbyOption =>
      'Csak a közelben (jelismétlők nélkül)';

  @override
  String get channelRegion_nearby => 'Csak a közelben';

  @override
  String get channelRegion_nearbyHelp =>
      'Csak a hatótávon belüli rádiók hallják. Egyszer küldi, újrapróbálás nélkül.';

  @override
  String get channelRegion_nearbyTrip =>
      'A csatornán küldött TRAX jelentéseket más rádiók nem adják tovább.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Régiók: $names, és a régió nélküli üzenetek';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Régiók: csak $names, a régió nélküli üzenetek nem';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Nincs régió';

  @override
  String get nearbyRegions_nothing =>
      'Semmit sem ismétel: se régiót, se régió nélküli üzenetet';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago ezelőtt';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count közeli jelismétlő',
      one: '1 közeli jelismétlő',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Egy közeli jelismétlő sem viszi';

  @override
  String get regions_heardNearby => 'Közeli jelismétlőktől hallva';

  @override
  String regions_nearbySpelling(String name) {
    return 'A közeli jelismétlők így írják: $name';
  }

  @override
  String get regions_useSpelling => 'Ezt használom';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Egy, amit nem ismersz (kód $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Elküldve itt: $region · semmi jel arra, ki kapta meg. Azok a jelismétlők, amelyek nem ismerik ezt: $region, eldobják.';
  }

  @override
  String get myLocation_title => 'Saját helyzet';

  @override
  String get myLocation_onlyYou => 'Csak Ön';

  @override
  String get myLocation_people => 'Az Ön által kiválasztottak megkérdezhetik';

  @override
  String get myLocation_everyone => 'A rádióján mentett mindenki megkérdezheti';

  @override
  String get myLocation_adverts => 'A hirdetéseiben';

  @override
  String get myLocation_gpsNoFix => 'GPS be, még nincs pozíció';

  @override
  String get myLocation_radioGps => 'A rádió GPS-e';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Pozíció $ago ezelőtt · $position';
  }

  @override
  String get myLocation_noFix => 'Még nincs pozíció.';

  @override
  String get myLocation_offSaves => 'Kikapcsolva kíméli az akkumulátort.';

  @override
  String myLocation_lastFix(String time) {
    return 'Utolsó pozíció: $time.';
  }

  @override
  String get myLocation_inAdverts => 'A hirdetéseimben';

  @override
  String get myLocation_advertsHint => 'Bárki, aki hallja a rádióját';

  @override
  String get myLocation_advertsInfo =>
      'A hirdetései mindenkihez eljuttatják a helyzetét, aki hallja őket: a GPS-pozíciót, vagy kikapcsolt GPS mellett az utolsó pozíciót vagy egy beírt helyzetet. Csak akkor mennek ki, amikor Ön küld egyet, vagy a TRAX küld.';

  @override
  String get myLocation_peopleWho => 'Akik megkérdezhetik';

  @override
  String get myLocation_nobody => 'Senki';

  @override
  String myLocation_allSaved(int count) {
    return 'A rádióján mentett mindenki ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Inkább személyek kiválasztása';

  @override
  String get myLocation_batterySensors => 'Akku és érzékelők';

  @override
  String get myLocation_peopleHint =>
      'Megkérdezhetik a rádióját, hol van, és milyen az akkuja.';

  @override
  String get myLocation_addSomeone => 'Valaki hozzáadása';

  @override
  String myLocation_search(int count) {
    return 'Keresés $count kapcsolat között';
  }

  @override
  String get myLocation_recent => 'Legutóbbi üzenetek';

  @override
  String get myLocation_canAsk => 'Megkérdezheti';

  @override
  String get myLocation_gpsFix => 'GPS-pozíció';

  @override
  String get myLocation_fix3d => '3D pozíció';

  @override
  String get myLocation_fix2d => '2D pozíció';

  @override
  String get myLocation_fixNow => 'Van pozíció';

  @override
  String get myLocation_noFixNow => 'Nincs pozíció';

  @override
  String get myLocation_satellitesLabel => 'Használt műholdak';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count műhold',
      one: '1 műhold',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Pozíciókeresés';

  @override
  String myLocation_searching(String time) {
    return 'Keresés $time óta';
  }

  @override
  String get myLocation_gpsPeriod => 'GPS-időköz';

  @override
  String myLocation_every(String time) {
    return '$time időközönként';
  }

  @override
  String get myLocation_nextFixLabel => 'Következő pozíció';

  @override
  String myLocation_nextFix(String time) {
    return 'Következő pozíció $time múlva';
  }

  @override
  String get myLocation_gpsSwitch => 'GPS-kapcsoló';

  @override
  String get myLocation_switchedOff => 'Kikapcsolva a rádión';

  @override
  String get myLocation_locateNow => 'Helymeghatározás most';

  @override
  String get myLocation_locateFailed => 'A GPS nem ébredt fel';

  @override
  String get iconHelp_title => 'Mit jelentenek az ikonok';

  @override
  String get iconHelp_tap => 'Koppintson egy ikonra a sávon a megnyitásához.';

  @override
  String get iconHelp_radio => 'Rádió';

  @override
  String get iconHelp_battery => 'A rádió akkuja';

  @override
  String get iconHelp_batteryText =>
      'Koppintson a feszültség megjelenítéséhez.';

  @override
  String get iconHelp_signal => 'Jel';

  @override
  String get iconHelp_signalText =>
      'Milyen jól hallja a rádiója a legjobb közeli repeatert. Koppintson a listáért.';

  @override
  String get iconHelp_repeaters => 'Hallott repeaterek';

  @override
  String get iconHelp_repeatersText =>
      'Hány darab · a legjobb kódja · mennyi ideje';

  @override
  String get iconHelp_traxOff => 'TRAX mód ki';

  @override
  String get iconHelp_traxOn => 'TRAX mód be';

  @override
  String get iconHelp_traxOnText => 'A rádiója a csoport frekvenciáján van.';

  @override
  String get iconHelp_who => 'Saját helyzet: ki láthatja';

  @override
  String get iconHelp_people => 'Az Ön által kiválasztottak';

  @override
  String get iconHelp_peopleText => 'Megkérdezhetik a rádióját, hol van.';

  @override
  String get iconHelp_advertsText => 'Bárki, aki hallja a rádióját.';

  @override
  String get iconHelp_gps => 'Saját helyzet: a rádió GPS-e';

  @override
  String get iconHelp_filled => 'Kitöltött: GPS be';

  @override
  String get iconHelp_outline => 'Körvonal: GPS ki';

  @override
  String get iconHelp_dashed => 'Szaggatott: még nincs GPS-pozíció';

  @override
  String get iconHelp_red => 'Piros: nincs pozíció, és valaki láthatja';

  @override
  String get traxGuide_title => 'Hogyan működik a TRAX';

  @override
  String get traxGuide_lead =>
      'A TRAX csak a rádiókon keresztül osztja meg, ki hol van: mobilhálózat és repeaterek nélkül. Tegyük fel, hogy Ön elöl halad, a barátai Ön mögött jönnek, holnap pedig még többen csatlakoznak.';

  @override
  String get traxGuide_beforeTitle => 'Indulás előtt';

  @override
  String get traxGuide_before =>
      'Hozzon létre egy privát csatornát a túrához. Mindenki csatlakozik hozzá, felveszik egymást kapcsolatként, és egyszer írnak rá.';

  @override
  String get traxGuide_trailheadTitle => 'A kiindulópontnál';

  @override
  String get traxGuide_trailhead =>
      'Amint a rádiójának van GPS-pozíciója, koppintson a bakancsnyomra, majd a Váltás TRAX-ra gombra. A rádiója a csoport frekvenciájára áll, a többiek pedig megkapják az „Ön is vált?” kérdést.';

  @override
  String get traxGuide_trailTitle => 'Az ösvényen';

  @override
  String get traxGuide_trail =>
      'Minden telefon egy-két percenként elküldi a rádiója helyzetét a túracsatornára, és időnként a nyomvonalát is. A térképen a három emberkét ábrázoló gomb mindenkit listáz: milyen messze vannak, merre, mikor hallották őket.';

  @override
  String get traxGuide_behindTitle => 'Barátok Ön mögött';

  @override
  String get traxGuide_behind =>
      'Minden rádió továbbadja a többiek üzeneteit, így az övéik Önön keresztül jutnak el az élre. A térképen az Ön ikonjaként látják Önt; egy koppintás megmutatja a nyomvonalát, amelyet követhetnek.';

  @override
  String get traxGuide_quietTitle => 'Valaki hallgat?';

  @override
  String get traxGuide_quiet =>
      'A kártyáján látszik, mikor hallották utoljára. Kérdezze le a rádióját: magától válaszol, akkor is, ha a telefonja ki van kapcsolva.';

  @override
  String get traxGuide_joinTitle => 'Csatlakozás másnap';

  @override
  String get traxGuide_join =>
      'Vegye fel a túracsatornát. A TRAX beállításokban válassza ki, adja meg a túra végét, és válassza a Nagy hatótávot, ha a csoport azt használja. Aztán váltson. Mindenki elmúlt 2 napi nyomvonala apránként érkezik meg.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'A túracsatorna csevegésében koppintson a + gombra, majd az SOS-re. A csoport 2 percenként megkapja a helyzetét, amíg vissza nem vonja.';

  @override
  String get traxGuide_endTitle => 'Amikor a túra véget ér';

  @override
  String get traxGuide_end =>
      'A MeshTrax megkéri, hogy lépjen ki. Amíg ki nem lép, a szokásos mesh hálózat nem hallja Önt.';

  @override
  String get traxGuide_iconsTitle => 'Az ikonok';

  @override
  String get traxGuide_member => 'Egy tag, az általa választott ikonnal';

  @override
  String get traxGuide_memberText => 'Az Önét a TRAX beállításokban találja.';

  @override
  String get traxGuide_old => 'Szürke: a GPS-pozíciója lehet, hogy régi';

  @override
  String get traxGuide_you => 'Ön';

  @override
  String get traxGuide_yourTrack => 'Az Ön nyomvonala';

  @override
  String get traxGuide_theirTrack =>
      'Az ő nyomvonala, amíg a kártyája nyitva van';

  @override
  String get traxGuide_tripChannel => 'A túracsatorna';

  @override
  String get traxGuide_tripChannelText =>
      'Első a Csevegések között, amíg a TRAX be van kapcsolva.';

  @override
  String get traxGuide_dontShowAgain => 'Ne jelenjen meg többé';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importálás';

  @override
  String get trex_importing => 'Importálás…';

  @override
  String get trex_empty => 'Még nincs TREX';

  @override
  String get trex_emptyHint =>
      'Importáljon GPX-fájlokat vagy egy zipet belőlük, hogy lássa őket a térképen, és követhesse őket.';

  @override
  String get trex_search => 'Keresés a TREX-ek között';

  @override
  String get trex_sort => 'Rendezés';

  @override
  String get trex_sortNearMe => 'Legközelebbi';

  @override
  String get trex_sortName => 'Név';

  @override
  String get trex_sortNewest => 'Legújabb';

  @override
  String get trex_sortLength => 'Hossz';

  @override
  String trex_importAdded(int count) {
    return '$count TREX importálva';
  }

  @override
  String trex_importDuplicates(int count) {
    return '$count már megvolt a TREX-ben';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotó visszaállítva',
      one: '1 fotó visszaállítva',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotó nem olvasható',
      one: '1 fotó nem olvasható',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fájlban nem volt vonal',
      one: '1 fájlban nem volt vonal',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fájl nem olvasható',
      one: '1 fájl nem olvasható',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Nincs mit importálni';

  @override
  String trex_away(String distance) {
    return '$distance távolságra';
  }

  @override
  String trex_climbFact(String height) {
    return '$height szintemelkedés';
  }

  @override
  String get trex_descent => 'Ereszkedés';

  @override
  String trex_atLeast(String value) {
    return 'legalább $value';
  }

  @override
  String get trex_noContours =>
      'Nincs magassági adat: ehhez a területhez nincsenek letöltve szintvonalak.';

  @override
  String get trex_downloadContours => 'Szintvonalak letöltése';

  @override
  String get trex_workingOutHeights => 'Magasságok számítása…';

  @override
  String get trex_caveat =>
      'A MeshTrax nem tud a lezárásokról, a kimosott utakról, és arról, mely földutakhoz kell 4x4.';

  @override
  String get trex_waypoints => 'Útpontok';

  @override
  String trex_offLine(String distance) {
    return '$distance a TREX-en kívül';
  }

  @override
  String get trex_follow => 'Követés';

  @override
  String get trex_stopFollowing => 'Követés leállítása';

  @override
  String get trex_exportGpx => 'GPX exportálása';

  @override
  String get trex_showOnMap => 'Megjelenítés a térképen';

  @override
  String get trex_rename => 'Átnevezés';

  @override
  String get trex_colour => 'Szín';

  @override
  String get trex_select => 'Kijelölés';

  @override
  String trex_selected(int count) {
    return '$count kijelölve';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Töröl $count TREX-et?',
      one: 'Törli ezt a TREX-et?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Ez nem vonható vissza.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotó is törlődik. Ez nem vonható vissza.',
      one: 'A fotója is törlődik. Ez nem vonható vissza.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Nem sikerült exportálni';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Követés a végéről';

  @override
  String get trex_turnAround => 'Irányváltás';

  @override
  String get trex_waitingForPosition =>
      'Várakozás a rádió GPS-pozíciójára. Szabad kilátás kell az égre.';

  @override
  String get trex_offWarning => 'Figyelmeztetés a TREX-ről letérve';

  @override
  String trex_offWarningHint(String distance) {
    return 'Hang, rezgés és értesítés, ha 30 s-ig több mint $distance távolságra van tőle';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Újra az útvonalon: $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Nincs letöltött térkép a TREX $distance hosszú részéhez';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Nincsenek szintvonalak a TREX $distance hosszú részéhez';
  }

  @override
  String get trex_download => 'Letöltés';

  @override
  String get trex_saveMyTrack => 'Nyomvonalam mentése TREX-ként';

  @override
  String get trex_saveTrackTitle => 'Menti a nyomvonalát TREX-ként?';

  @override
  String get trex_saveTrackText =>
      'A vonal Ön mögött, hogy újra követhesse vagy megoszthassa. A megszakítások hézagok maradnak.';

  @override
  String get trex_sinceTrax => 'A TRAX mód indítása óta';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Az utolsó $hours óra',
      one: 'Az utolsó óra',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Az egész, az utolsó $hours óra';
  }

  @override
  String get trex_noTrackYet => 'Még nincs menthető nyomvonal';

  @override
  String trex_trackName(String when) {
    return 'Nyomvonal $when';
  }

  @override
  String get trex_alreadyKept => 'Már megvan a TREX-ben';

  @override
  String trex_savedAs(String name) {
    return 'Mentve ezen a néven: $name';
  }

  @override
  String get trex_open => 'Megnyitás';

  @override
  String get trex_fromTrax => 'Az Ön TRAX-nyomvonalából';

  @override
  String get trex_edit => 'Szerkesztés';

  @override
  String get trex_editTitle => 'TREX szerkesztése';

  @override
  String get trex_undo => 'Visszavonás';

  @override
  String get trex_redo => 'Újra';

  @override
  String get trex_editHint =>
      'Koppintson egy pontra a módosításához, a vonalra egy új pont hozzáadásához, vagy nyomjon hosszan egy útpont hozzáadásához.';

  @override
  String get trex_pointHint => 'Koppintson a térképre a pont áthelyezéséhez.';

  @override
  String get trex_startHere => 'Kezdet itt';

  @override
  String get trex_endHere => 'Vége itt';

  @override
  String get trex_splitHere => 'Kettévágás itt';

  @override
  String get trex_deletePoint => 'Pont törlése';

  @override
  String get trex_keepTwoPoints => 'Egy vonalhoz két pont kell';

  @override
  String trex_splitTitle(String name) {
    return 'Kettévágja itt: $name?';
  }

  @override
  String get trex_splitText =>
      'Az e pont utáni rész önálló TREX lesz. Az eddigi módosításai ezzel együtt mentésre kerülnek, és utána nem vonhatók vissza.';

  @override
  String get trex_split => 'Kettévágás';

  @override
  String trex_splitPartName(String name) {
    return '$name, 2. rész';
  }

  @override
  String get trex_splitDone => 'Kettévágva';

  @override
  String get trex_join => 'Másik TREX hozzáfűzése';

  @override
  String trex_joinTitle(String name) {
    return 'Hozzáfűzi a végéhez: $name?';
  }

  @override
  String get trex_joinStraight => 'Egyenes szakasszal köztük';

  @override
  String get trex_joinGap => 'Hézaggal köztük';

  @override
  String get trex_joinButton => 'Hozzáfűzés';

  @override
  String get trex_waypoint => 'Útpont';

  @override
  String get trex_waypointName => 'Név';

  @override
  String get trex_waypointNote => 'Jegyzet';

  @override
  String get trex_change => 'Módosítás';

  @override
  String get trex_move => 'Áthelyezés';

  @override
  String get trex_waypointMoveHint =>
      'Koppintson a térképre oda, ahová az útpont kerüljön.';

  @override
  String get trex_leaveTitle => 'Kilép mentés nélkül?';

  @override
  String trex_leaveText(String name) {
    return 'A(z) $name módosításai elvesznek.';
  }

  @override
  String get trex_keepEditing => 'Szerkesztés folytatása';

  @override
  String get trex_leave => 'Kilépés';

  @override
  String get trex_new => 'Új TREX';

  @override
  String get trex_newTitle => 'Új TREX';

  @override
  String get trex_newName => 'Új TREX';

  @override
  String get trex_nameTitle => 'Nevezze el ezt a TREX-et';

  @override
  String get trex_noRouteHere => 'Itt nincs út: egyenes szakasz';

  @override
  String get trex_findingWay => 'Útkeresés…';

  @override
  String get trex_buildFirstHint => 'Koppintson a térképre ott, ahol kezdődik.';

  @override
  String get trex_buildNextHint => 'Koppintson a térképre a következő ponthoz.';

  @override
  String get trex_noRoutingData =>
      'Nincsenek letöltve útvonaltervezési adatok, így a szakaszok egyenesek.';

  @override
  String trex_offPaths(String distance) {
    return '$distance úton kívül';
  }

  @override
  String get trex_straight => 'Egyenes';

  @override
  String get trex_backToStart => 'Vissza a kezdethez';

  @override
  String get trex_returnSameWay => 'Vissza ugyanazon az úton';

  @override
  String get trex_saveFailed =>
      'Nem sikerült menteni a TREX-et. Próbálja újra.';

  @override
  String trex_redoLastAs(String type) {
    return 'Utolsó szakasz újra: $type';
  }

  @override
  String get trex_leaveNewText => 'Ez az új TREX elvész.';

  @override
  String get trex_saveRoute => 'Mentés TREX-ként';

  @override
  String trex_routeName(String destination) {
    return 'Cél: $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Az alábbi gombokkal választhatja ki, hogyan jusson oda.';

  @override
  String get trex_share => 'Megosztás';

  @override
  String get trex_shareOn => 'Megosztás csatornán';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Megosztja a(z) $name TREX-et a(z) $channel csatornán?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets csomag',
      one: '1 csomag',
    );
    return '$_temp0, nagyjából mint egy fotó. A csatornán bárki elmentheti, aki MeshTraxot használ. A jegyzetei és fotói ezen a telefonon maradnak.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return 'A(z) $channel hashtag-csatorna: bárki, aki ismeri a nevét, elolvashatja ezt az útvonalat a kezdő- és végpontjával, valamint az útpontjaival együtt. Csak a MeshTrax jeleníti meg, így ott a legtöbben nem fogják látni, de minden repeater újra elküldi az egészet.';
  }

  @override
  String get trex_noChannel =>
      'A TREX-ek privát és hashtag-csatornákon mennek. A megosztáshoz vegyen fel egyet.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Az utolsó $count útpont nem fér bele, ezért nem mennek el.',
      one: 'Az utolsó útpont nem fér bele, ezért nem megy el.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'A megosztáshoz csatlakoztasson rádiót';

  @override
  String get trex_radioTooOld =>
      'A rádió firmware-e túl régi a TREX megosztásához. 1.15-ös vagy újabb kell.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return '$packet. csomag ($packets közül)';
  }

  @override
  String get trex_notSent => 'Nem ment el';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count útpont',
      one: '1 útpont',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Küldte: $name';
  }

  @override
  String get trex_saved => 'Mentve';

  @override
  String get trex_cantRead => 'Ez a TREX nem olvasható';

  @override
  String get trex_waitTitle => 'Várjon a megosztással';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Várjon $minutes percet',
      one: 'Várjon egy percet',
    );
    return '$_temp0: MeshCore-frekvenciákon a repeatereken át küldött fotók és TREX-ek osztoznak az éteren.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return '$name TREX-e: $count közül $have';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance távolságra Ön előtt a TREX-en';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance távolságra Ön mögött a TREX-en';
  }

  @override
  String get trex_withYou => 'Önnel együtt a TREX-en';

  @override
  String get trex_gpsOff => 'A rádió GPS-e ki van kapcsolva, így nincs haladás';

  @override
  String get trex_notConnectedFollow =>
      'A követéshez csatlakoztassa a rádióját';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'A rádió nincs csatlakoztatva · utolsó pozíció: $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Utolsó pozíció: $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Még $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance megtéve';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance után: $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Irány: $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Letért a TREX-ről: $name $distance távolságra van. Irány: $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return '$name követése leállítva';
  }

  @override
  String trex_followingOtherWay(String name) {
    return '$name követése visszafelé';
  }

  @override
  String trex_followingName(String name) {
    return '$name követése';
  }

  @override
  String get trex_whatIs =>
      'A TRAX az Ön mögötti nyomvonal. A TREX az Ön előtti útvonal.';

  @override
  String get trexGuide_title => 'Hogyan működik a TREX';

  @override
  String get trexGuide_lead =>
      'A TRAX az emberek mögötti nyomvonal. A TREX az útvonal, amelyet követnek: egy vonal a térképen, az útpontjai és a magasságai.';

  @override
  String get trexGuide_getTitle => 'Beszerzés';

  @override
  String get trexGuide_get =>
      'Importáljon GPX-fájlokat vagy egy zipet belőlük, mentse el a TRAX-nyomvonalát, építsen egyet pontról pontra az „Új TREX” gombbal, vagy mentsen el egyet, amelyet egy barátja osztott meg egy csevegésben.';

  @override
  String get trexGuide_followTitle => 'Követés';

  @override
  String get trexGuide_follow =>
      'Koppintson egy TREX-re, majd a „Követés” gombra. A térkép feletti sáv mutatja, mennyi van hátra, és a következő útpontot. A „Követés a végéről” a másik irányba vezet.';

  @override
  String get trexGuide_offTitle => 'Letérés a TREX-ről';

  @override
  String trexGuide_off(String distance) {
    return 'Ha 30 s-ig több mint $distance távolságra van tőle, a telefon figyelmezteti, és megmondja, merre van. A rádió GPS-e alapján működik: kikapcsolt GPS vagy régi pozíció esetén a sáv ezt jelzi, és nem figyelmeztet.';
  }

  @override
  String get trexGuide_straightTitle => 'Szaggatott szakaszok';

  @override
  String get trexGuide_straight =>
      'A szaggatott szakasz egyenesen, úton kívül halad: száraz mederen, dűnéken vagy nyílt terepen át. Semmi sem mondja, hogy ott át lehet jutni.';

  @override
  String get trexGuide_heightsTitle => 'Magasságok';

  @override
  String get trexGuide_shareOn =>
      'A „Megosztás” rádión küldi el a TREX-et egy privát vagy hashtag-csatornán, néhány csomagban, egy fotó ütemében. Hashtag-csatornán bárki elolvashatja az útvonalat, aki ismeri a csatorna nevét.';

  @override
  String get trexGuide_heights =>
      'A szintemelkedés és a magassági profil a letöltött szintvonalakból származik, nem a fájlból, így minden TREX ugyanúgy mérődik.';

  @override
  String get trexGuide_shareTitle => 'Megosztás';

  @override
  String get trexGuide_photosTitle => 'Fotók';

  @override
  String get trexGuide_photos =>
      'Fotókat a TREX adatlapjáról adhat hozzá, oda helyezve, ahol készültek. A MeshTraxban készített fotó a telefon fotói közé is bekerül. A biztonsági mentésekbe nem kerülnek bele: a GPX exportálása fotókkal megőrzi őket a TREX-szel együtt.';

  @override
  String get trex_sendAgain => 'Újraküldés';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return '$name TREX-e nem érkezett meg teljesen ($count közül $have)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'TREX megosztása';

  @override
  String get trex_openTrex => 'TREX megnyitása';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$name: $distance a nyomvonalon';
  }

  @override
  String get trex_selectAll => 'Az összes kijelölése';

  @override
  String trex_importCouldntRead(String names) {
    return 'Nem sikerült beolvasni: $names';
  }

  @override
  String get trex_symbolPlace => 'Hely';

  @override
  String get trex_symbolFlag => 'Zászló';

  @override
  String get trex_symbolCamp => 'Tábor';

  @override
  String get trex_symbolWater => 'Víz';

  @override
  String get trex_symbolLodge => 'Menedékház vagy kunyhó';

  @override
  String get trex_symbolMine => 'Bánya';

  @override
  String get trex_symbolInfo => 'Információ';

  @override
  String get trex_colourPurple => 'Lila';

  @override
  String get trex_colourPink => 'Rózsaszín';

  @override
  String get trex_colourTeal => 'Kékeszöld';

  @override
  String get trex_colourBrown => 'Barna';

  @override
  String get trex_colourOlive => 'Olívazöld';

  @override
  String get trex_colourIndigo => 'Indigó';

  @override
  String get trex_photos => 'Fotók';

  @override
  String get trex_addPhoto => 'Fotó hozzáadása';

  @override
  String get trex_photoUntitled => 'Fotó';

  @override
  String get trex_openPhoto => 'Fotó megnyitása';

  @override
  String get trex_takePhoto => 'Fotó készítése';

  @override
  String get trex_fromPhotos => 'A fotói közül';

  @override
  String get trex_placePhotoTitle => 'Hol készült?';

  @override
  String get trex_placeTaken => 'A fotó adataiból';

  @override
  String get trex_placeHere => 'Ahol vagyok';

  @override
  String get trex_placeOnMap => 'Kiválasztás a térképen';

  @override
  String trex_alongTrex(String distance) {
    return '$distance a TREX-en';
  }

  @override
  String get trex_photoCaption => 'Képaláírás';

  @override
  String get trex_add => 'Hozzáadás';

  @override
  String get trex_next => 'Tovább';

  @override
  String get trex_photoBackupHint =>
      'A fotók nem kerülnek a biztonsági mentésekbe: a GPX exportálása fotókkal megőrzi őket.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Hozzáadva: $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance a nyomvonalon';
  }

  @override
  String get trex_photoAdded => 'Fotó hozzáadva';

  @override
  String get trex_photoAddedSaved =>
      'Fotó hozzáadva, és a telefon fotói közé is mentve';

  @override
  String get trex_photoNotKept => 'A fotót nem sikerült menteni';

  @override
  String get trex_photoMissing => 'A fotó nincs ezen a telefonon';

  @override
  String get trex_photoMissingHint =>
      'A fotók nem kerülnek a biztonsági mentésekbe. A GPX exportálása fotókkal megőrzi őket.';

  @override
  String get trex_photoBringBack =>
      'A visszaállításhoz importálja a „GPX fotókkal” exportálásakor készült zipet.';

  @override
  String get trex_coverSet => 'Beállítás borítóként';

  @override
  String get trex_coverIs => 'Borítókép';

  @override
  String get trex_movePhoto => 'Áthelyezés';

  @override
  String get trex_deletePhotoTitle => 'Törli ezt a fotót?';

  @override
  String get trex_deletePhotoBody =>
      'Lekerül a TREX-ről és erről a telefonról.';

  @override
  String get trex_placePickHint =>
      'Koppintson a térképre ott, ahol a fotó készült.';

  @override
  String get trex_placeHereButton => 'Elhelyezés itt';

  @override
  String get trex_exportGpxOnly => 'Csak GPX';

  @override
  String get trex_exportWithPhotos => 'GPX fotókkal';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$name: $distance a nyomvonalon · hozzáadva: $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Ellenőrzés megfigyelőknél itt: $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Megkérdezi a megfigyelőket, hogy minden itteni küldést hallottak-e';

  @override
  String get channelRegion_observersOff =>
      'Itt nincs ellenőrzés megfigyelőknél, és nincs extra küldés, ha csak egy jelismétlő hallotta';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Egy megfigyelő sem hallotta az utolsó $count itteni küldést. Újrapróbálás: $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'YouTube-bélyegképek';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Képet mutat a YouTube-linkekhez a csevegésekben, a YouTube-ról letöltve';

  @override
  String get appSettings_autoPlayGifs => 'GIF-ek automatikus lejátszása';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Ki: a GIF az első képét mutatja, amíg rá nem koppint';

  @override
  String get alert_warning => 'Időjárási riasztás';

  @override
  String get alert_watch => 'Időjárási figyelmeztetés';

  @override
  String get alert_advisory => 'Időjárási figyelemfelhívás';

  @override
  String get alert_statement => 'Időjárási közlemény';

  @override
  String get alert_general => 'Riasztás';

  @override
  String alert_updated(String time) {
    return 'Frissítve: $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Visszavonva: $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Visszavonás tőle: $name, nem ellenőrzött';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Frissítés tőle: $name, nem ellenőrzött';
  }

  @override
  String get alert_test => 'Teszt';

  @override
  String alert_relayedFrom(String source) {
    return 'Forrás: $source · továbbítva';
  }

  @override
  String get alert_relayed => 'Továbbított riasztás';

  @override
  String get weather_report => 'Időjárás';

  @override
  String weather_forecast(String period) {
    return 'Előrejelzés · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'derült',
      'sunny': 'napos',
      'fair': 'gyengén felhős',
      'partly': 'részben felhős',
      'cloudy': 'felhős',
      'overcast': 'borult',
      'fog': 'köd',
      'frz_fog': 'zúzmarás köd',
      'mist': 'párásság',
      'haze': 'légköri homály',
      'smoke': 'füst',
      'dust': 'por',
      'sand': 'homok',
      'ash': 'hamu',
      'drizzle': 'szitálás',
      'rain': 'eső',
      'showers': 'zápor',
      'tstorm': 'zivatar',
      'snow': 'havazás',
      'blsnow': 'hófúvás',
      'sleet': 'fagyott eső',
      'frz_rain': 'ónos eső',
      'hail': 'jégeső',
      'wind': 'szél',
      'funnel': 'tölcsérfelhő',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return 'gyenge $sky';
  }

  @override
  String weather_heavy(String sky) {
    return 'erős $sky';
  }

  @override
  String get weather_skyLabel => 'Égbolt';

  @override
  String get weather_temperature => 'Hőmérséklet';

  @override
  String weather_feelsLike(String value) {
    return 'Hőérzet: $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Harmatpont: $value';
  }

  @override
  String weather_high(String value) {
    return 'Maximum: $value';
  }

  @override
  String weather_low(String value) {
    return 'Minimum: $value';
  }

  @override
  String weather_sea(String value) {
    return 'Tenger: $value';
  }

  @override
  String get weather_humidity => 'Páratartalom';

  @override
  String get weather_wind => 'Szél';

  @override
  String weather_gusts(String speed) {
    return 'széllökés $speed';
  }

  @override
  String get weather_pressure => 'Légnyomás';

  @override
  String get weather_visibility => 'Látótávolság';

  @override
  String get weather_cloud => 'Felhőzet';

  @override
  String get weather_rain => 'Eső';

  @override
  String get weather_snow => 'Hó';

  @override
  String get weather_rainChance => 'Eső vagy hó valószínűsége';

  @override
  String get weather_uv => 'UV-index';

  @override
  String get weather_airQuality => 'Levegőminőség';

  @override
  String get weather_lightning => 'A legközelebbi villám az elmúlt 15 percben';

  @override
  String get weather_waves => 'Hullámok';

  @override
  String get weather_tide => 'Árapály';

  @override
  String get weather_river => 'Folyó vízállása / árvízi szint';

  @override
  String get weather_space => 'Űridőjárás';

  @override
  String get weather_sun => 'Napkelte és napnyugta';

  @override
  String get weather_station => 'Állomás';

  @override
  String get weather_alertInForce => 'Érvényes riasztás';

  @override
  String get tray_voice => 'Hangüzenet';

  @override
  String get voice_settingsTitle => 'Hangüzenetek';

  @override
  String voice_enableHint(String size) {
    return 'Hangüzenetek felvétele, küldése és lejátszása a rádión keresztül. Ehhez a hangmodell ($size) kell ezen a telefonon.';
  }

  @override
  String get voice_modelTitle => 'Hangmodell';

  @override
  String voice_modelNeeded(String size) {
    return 'A hangüzenetek felvételéhez és lejátszásához kell: $size';
  }

  @override
  String get voice_downloadModel => 'Hangmodell letöltése';

  @override
  String get voice_deleteModel => 'Hangmodell törlése';

  @override
  String get voice_deleteModelTitle => 'Törli a hangmodellt?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Amíg újra le nem tölti ($size), nem lehet hangüzeneteket felvenni vagy lejátszani.';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Hangmodell ($index/$count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Hangmodell-licenc ($index/$count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licencek';
  }

  @override
  String get voice_licencesTitle => 'Hangmodell-licencek';

  @override
  String get voice_licencesIntro =>
      'A hangüzeneteket a Kyutai Mimi modellje (CC BY 4.0) kódolja, a háttérzajt pedig a Xiph RNNoise könyvtára (BSD-3-Clause) szűri ki belőlük. Ezek a hozzájuk tartozó közlemények és licencek.';

  @override
  String get voice_licencesMissing =>
      'A licencszövegek a hangmodellel együtt töltődnek le.';

  @override
  String get voice_noiseFilter => 'Zajszűrő';

  @override
  String get voice_noiseFilterHint => 'Küldés előtt kiszűri a háttérzajt';

  @override
  String get voice_quality => 'Hangminőség';

  @override
  String get voice_qualityLow => 'Alacsony';

  @override
  String get voice_qualityMedium => 'Közepes';

  @override
  String get voice_qualityHigh => 'Magas';

  @override
  String get voice_qualityDrops =>
      'A hosszabb üzenet alacsonyabb minőségre vált, hogy beleférjen';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Csomagonként kb. $seconds s beszéd';
  }

  @override
  String get voice_title => 'Hangüzenet';

  @override
  String get voice_cantRead => 'Ez a hangüzenet nem olvasható';

  @override
  String get voice_newer => 'Ehhez a hangüzenethez újabb MeshTrax kell';

  @override
  String get voice_playOnPhone => 'Játssza le a telefonján';

  @override
  String get voice_getVoice => 'Hangüzenetek bekapcsolása';

  @override
  String voice_getVoiceHint(String size) {
    return 'A lejátszásához ennek a telefonnak kell a hangmodell: $size.';
  }

  @override
  String get voice_offHint =>
      'A hangüzenetek ki vannak kapcsolva ezen a telefonon.';

  @override
  String get voice_getVoiceTitle => 'Bekapcsolja a hangüzeneteket?';

  @override
  String voice_getVoiceBody(String size) {
    return 'A MeshTrax letölti a hangmodellt ($size), hogy hangüzeneteket vehessen fel és játszhasson le. Tartsa nyitva a MeshTraxot, amíg be nem fejeződik; az Alkalmazási beállítások, Üzenetek küldése, Hangüzenetek részben is látszik.';
  }

  @override
  String get voice_play => 'Lejátszás';

  @override
  String get voice_stop => 'Leállítás';

  @override
  String get voice_preparing => 'Előkészítés…';

  @override
  String voice_partial(int have, int count) {
    return '$have/$count csomag';
  }

  @override
  String get voice_noMemory =>
      'Nincs elég szabad memória. Zárjon be más alkalmazásokat, majd próbálja újra.';

  @override
  String get voice_playFailed => 'Nem sikerült lejátszani';

  @override
  String voice_incoming(String name, int have, int count) {
    return '$name hangüzenete: $count közül $have';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return '$name hangüzenete nem érkezett meg teljesen ($count közül $have)';
  }

  @override
  String get voice_playWhatCame => 'A megérkezett rész lejátszása';

  @override
  String get voice_notConnected =>
      'Hangüzenet küldéséhez csatlakoztasson rádiót';

  @override
  String get voice_radioTooOld =>
      'A rádió firmware-e túl régi a hangüzenetek küldéséhez. 1.15-ös vagy újabb kell.';

  @override
  String get voice_waitTitle => 'Várjon a küldéssel';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Várjon $minutes percet',
      one: 'Várjon egy percet',
    );
    return '$_temp0: MeshCore-frekvenciákon a repeatereken át küldött fotók, TREX-ek és hangüzenetek osztoznak az éteren.';
  }

  @override
  String get voice_starting => 'Előkészítés…';

  @override
  String get voice_recording => 'Felvétel';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · még kb. $left';
  }

  @override
  String get voice_recordHint =>
      'A szünetek lerövidülnek. Ha az üzenet megtelik, a felvétel magától leáll.';

  @override
  String get voice_finishing => 'Befejezés…';

  @override
  String get voice_full => 'Az üzenet megtelt';

  @override
  String voice_droppedTo(String quality) {
    return '$quality minőség, hogy beleférjen';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets csomagban',
      one: '1 csomagban',
    );
    return '$length, $_temp0 + javító csomag';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Utána a repeatereken át küldött fotók, TREX-ek és hangüzenetek $minutes percet várnak';
  }

  @override
  String voice_openChannel(String channel) {
    return 'A(z) $channel csatorna nyitott: bárki, aki csatlakozik hozzá, hallhatja ezt.';
  }

  @override
  String get voice_send => 'Küldés';

  @override
  String get voice_listen => 'Meghallgatás';

  @override
  String get voice_again => 'Újrafelvétel';

  @override
  String get voice_nothingHeard => 'Nem hallatszott beszéd';

  @override
  String get voice_noMicrophone =>
      'A MeshTrax nem használhatja a mikrofont. Engedélyezze a telefon beállításaiban.';

  @override
  String get voice_failed => 'A felvétel leállt';

  @override
  String get repair_settingsTitle => 'Segítség másoknak a hiányzó részekkel';

  @override
  String get repair_settingsHint =>
      'Ha valakinek hiányzik egy része egy Ön által megkapott fotónak, hangüzenetnek vagy TREX-nek, a telefonja elküldheti neki. A hozzá legközelebbi telefon küld először.';

  @override
  String get repair_offerTitle => 'Segít másoknak a hiányzó részekkel?';

  @override
  String repair_offerBody(String channel) {
    return 'A fotók, a hangüzenetek és a TREX-ek kis darabokban utaznak a hálózaton. Néha egy darab elveszik, és akinek hiányzik, megérinti A többi kérése gombot.\n\nValaki a(z) $channel csatornán épp kérte, és az Ön telefonján megvannak a hiányzó darabok.\n\nHa bekapcsolja, a telefonja elküldheti neki ezeket a darabokat. A hozzá legközelebbi telefon küld először, így általában csak egy telefon küld.\n\nEz időnként a rádió adásidejének egy kis részét használja. Bármikor módosíthatja a Beállításokban.';
  }

  @override
  String get repair_notNow => 'Most nem';

  @override
  String get repair_turnOn => 'Bekapcsolás';

  @override
  String keyClash_strip(int count) {
    return 'A rádión $count kapcsolat kulcsa ugyanúgy kezdődik';
  }

  @override
  String get keyClash_title => 'Kulcsütközés a rádión';

  @override
  String get keyClash_risk =>
      'A normál DM-ek rossz kapcsolathoz kerülhetnek, vagy rossz csevegésben jelenhetnek meg';

  @override
  String keyClash_messaged(String when) {
    return 'Utolsó üzenet neki: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Még nem írt neki';

  @override
  String get keyClash_removeOthers => 'A többiek eltávolítása a rádióról';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Eltávolítja a rádióról: $names? A velük folytatott csevegések is törlődnek.';
  }

  @override
  String keyClash_with(String names) {
    return 'Kulcsütközés: $names';
  }

  @override
  String get gif_cantLoad =>
      'A GIF nem tölthető be\nKoppintson az újrapróbáláshoz';

  @override
  String get gif_tapToLoad => 'Koppintson a GIF betöltéséhez';

  @override
  String get contacts_clockCorrected =>
      'A feladó órája rosszul jár – a fogadás ideje látható';

  @override
  String get appSettings_privacy => 'Adatvédelem';

  @override
  String get appSettings_termsOfUse => 'Felhasználási feltételek';

  @override
  String get appSettings_noBlocked =>
      'Nincs letiltott felhasználó. Tartson nyomva egy üzenetet a feladó letiltásához vagy jelentéséhez.';

  @override
  String get appSettings_blockedContact => 'Letiltott kapcsolat';

  @override
  String get appSettings_blockedChannelSender => 'Letiltott csatornafeladó';

  @override
  String get appSettings_unblock => 'Letiltás feloldása';

  @override
  String get appSettings_connection => 'Kapcsolat';

  @override
  String get appSettings_autoConnect => 'Automatikus csatlakozás indításkor';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Az alkalmazás megnyitásakor automatikusan csatlakozik az utoljára használt Bluetooth-eszközhöz. Másik eszköz választásához bontsa a kapcsolatot a menüből.';

  @override
  String get appSettings_autoFavorite => 'Automatikus kedvenc csevegéskor';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Csevegés indításakor automatikusan kedvencnek jelöli a kapcsolatot. A rádió felülírhatja a nem kedvenc kapcsolatokat, ezért ajánlott bekapcsolva hagyni.';

  @override
  String get appSettings_autoFavoriteOn => 'Automatikus kedvenc bekapcsolva';

  @override
  String get appSettings_autoFavoriteOff => 'Automatikus kedvenc kikapcsolva';

  @override
  String get appSettings_inlineGifs => 'GIF-ek a csevegésben';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'A Giphy-linkeket animált GIF-ként jeleníti meg a csevegésben';

  @override
  String get appSettings_gifsAsLinks => 'GIF-ek küldése linkként';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'g: kód helyett https Giphy-linket küld. Akiknek az alkalmazása nem tudja értelmezni a g: kódokat, a linkre koppintva láthatják a GIF-et.';

  @override
  String get signal_wait => 'Várjon';

  @override
  String notification_reacted(String emoji) {
    return 'Reagált: $emoji';
  }

  @override
  String get notification_sentGif => 'GIF-et küldött';

  @override
  String get notification_sentDrawing => 'Rajzot küldött';

  @override
  String get background_title => 'A MeshTrax fut';

  @override
  String get background_text => 'Fenntartja a kapcsolatot a rádióval';

  @override
  String get background_channelName => 'MeshTrax a háttérben';

  @override
  String get background_channelDescription =>
      'A MeshTrax futva tartása a háttérben.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Eltávolítja a megtalált kapcsolatokat erről az eszközről.';

  @override
  String get discoveredContacts_includeRepeaters => 'Átjátszókkal együtt';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days napnál régebbiek',
      one: '1 napnál régebbiek',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'A(z) $days napnál régebbi megtalált kapcsolatok törölve.',
      one: 'Az 1 napnál régebbi megtalált kapcsolatok törölve.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Összes megtalált kapcsolat';

  @override
  String get discoveredContacts_deletedAll =>
      'Minden megtalált kapcsolat törölve.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$total közül $failed sikertelen: $first',
      one: '$total közül 1 sikertelen: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Újrapróbálás ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return '$path útján';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Ismeretlen [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'pl. ab12';

  @override
  String get common_unknown => 'Ismeretlen';

  @override
  String get backup_abortedNotConnected =>
      'A mentés megszakadt: a rádió nincs csatlakoztatva';

  @override
  String backup_abortedTimeout(String step) {
    return 'A mentés megszakadt: $step nem fejeződött be időben';
  }

  @override
  String get backup_stepChannelSync => 'a csatornák szinkronizálása';

  @override
  String get backup_stepContactSync => 'a kapcsolatok szinkronizálása';

  @override
  String get backup_stepFullContactSync =>
      'a kapcsolatok teljes szinkronizálása';

  @override
  String get restore_identityNotAccepted =>
      'A rádió nem fogadta el az azonosító kulcsot';

  @override
  String restore_notAccepted(String what) {
    return 'A rádió nem fogadta el: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'A rádió nem fogadta el: „$command”';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Nem jött válasz erre: „$command”';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'A rádió nem fogadta el a csatornát: „$name”';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'A rádió nem fogadta el a csatornahelyet: $slot';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Nem sikerült kiüríteni a csatornahelyet: $slot';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'A rádió nem fogadta el a kapcsolatot: „$name”';
  }

  @override
  String get restore_identityNotConfirmed =>
      'A rádió nem igazolta időben a visszaállított azonosítót';

  @override
  String get restore_contactsStillSyncing =>
      'A kapcsolatlista még szinkronizált, amikor a visszaállítás befejeződött';

  @override
  String channelHealth_noName(int slot) {
    return '$slot. hely: van kulcsa, de nincs neve.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Ismétlődő csatorna: ezeknek a helyeknek azonos a kulcsa: $slots ($name). Törölje a felesleges helyet.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Ezeknek a csatornáknak azonos az adási hash-e: $names. A kézbesítés működik, de lassabb a dekódolás, és a lehallgatók számára a forgalom egyformának látszik.';
  }

  @override
  String get restore_whyNotInBackup => 'nincs a mentésben';

  @override
  String get restore_whyUnsupported => 'a rádió firmware-e nem támogatja';

  @override
  String get restore_whyOnOffOnly =>
      'ez a rádió csak be- vagy kikapcsolni tudja, a mentés pedig egyes típusokat enged, másokat nem';

  @override
  String get restore_whyNoWifi => 'ennek a rádiónak nincs Wi‑Fi-je';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'A kliens általi ismétlés ki lett kapcsolva: a mentett frekvencián nem szabad ismételni';

  @override
  String get restore_wifiPasswordNote =>
      'Wi‑Fi-jelszó (a mentések sosem tárolják: adja meg a Wi‑Fi-beállításokban, majd indítsa újra a rádiót)';

  @override
  String get restore_labelRadioSettings => 'Rádióbeállítások';

  @override
  String get restore_labelTxPower => 'Adóteljesítmény';

  @override
  String get restore_labelPathHashSize => 'Útvonal-hash mérete';

  @override
  String get restore_labelTelemetryAdvert =>
      'Telemetria- és bejelentésbeállítások';

  @override
  String get restore_labelAutoAddSettings =>
      'Kapcsolatok automatikus hozzáadásának beállításai';

  @override
  String get restore_labelFloodScope => 'Alapértelmezett elárasztási régió';

  @override
  String get restore_labelTuning => 'Finomhangolási beállítások';

  @override
  String restore_labelSetting(String key) {
    return '$key beállítás';
  }

  @override
  String get restore_labelClientRepeat => 'Kliens általi ismétlés';

  @override
  String get restore_labelTelemetrySharing => 'Telemetria megosztása';

  @override
  String get restore_labelAutoAdd => 'Kapcsolatok automatikus hozzáadása';

  @override
  String get restore_labelAutoAddHops =>
      'Ugráskorlát az automatikus hozzáadáshoz';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Rádióbeállítások: $names';
  }

  @override
  String get restore_labelCliSettings => 'Parancssori beállítások';

  @override
  String get restore_labelWifi => 'Wi‑Fi';

  @override
  String get backup_notSavedTelemetry => 'telemetria megosztása';

  @override
  String get backup_notSavedAdvertLocation => 'helyzet a bejelentésekben';

  @override
  String get backup_notSavedMultiAcks => 'többszörös nyugták';

  @override
  String get backup_notSavedAutoAdd => 'kapcsolatok automatikus hozzáadása';

  @override
  String get backup_notSavedAutoAddHops =>
      'ugráskorlát az automatikus hozzáadáshoz';

  @override
  String get backup_notSavedClientRepeat => 'kliens általi ismétlés';

  @override
  String get backup_notSavedPathHash => 'útvonal-hash mérete';

  @override
  String get backup_notSavedFloodScope => 'alapértelmezett elárasztási régió';

  @override
  String get backup_notSavedTuning => 'finomhangolás';

  @override
  String get backup_notSavedCli => 'parancssori beállítások';

  @override
  String get settings_infoFirmwareVersion => 'Firmware-verzió';

  @override
  String get settings_infoProtocolVersion => 'Protokollverzió';

  @override
  String get settings_infoTransportType => 'Kapcsolat típusa';

  @override
  String get settings_infoCurrentTxPower => 'Jelenlegi adóteljesítmény';

  @override
  String get settings_infoMaxTxPower => 'Legnagyobb adóteljesítmény';

  @override
  String get settings_infoFrequency => 'Frekvencia';

  @override
  String get settings_infoSpreadingFactor => 'Szórási tényező (SF)';

  @override
  String get settings_infoCodingRate => 'Kódolási arány (CR)';

  @override
  String get settings_pathHashSize => 'Útvonal-hash mérete';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Az útvonal-hash méretének beállítása (1–2 bájt)';

  @override
  String get settings_forgetRoutes => 'Összes útvonal elfelejtése';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Minden útvonalat újratanul a jelenlegi hash-mérettel. A következő üzenet minden kapcsolathoz egyszer elárasztással megy.';

  @override
  String get settings_purgeContacts => 'Kapcsolatok törlése';

  @override
  String get settings_purgeContactsSubtitle =>
      'A nem kedvenc kapcsolatok eltávolítása az eszközről';

  @override
  String get settings_backUp => 'A rádió mentése';

  @override
  String get settings_backUpSubtitle =>
      'A rádió azonosítójának, beállításainak, csatornáinak, kapcsolatainak és az alkalmazás beállításainak mentése fájlba';

  @override
  String get settings_restore => 'A rádió visszaállítása';

  @override
  String get settings_restoreSubtitle => 'A rádió beállítása mentésfájlból';

  @override
  String get settings_noLearnedRoutes => 'A rádióban nincs megtanult útvonal.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'A rádió $routes megtanult útvonalat tárol',
      one: 'A rádió 1 megtanult útvonalat tárol',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bájttal',
      one: '1 bájttal',
    );
    return '$_temp0, mindegyiket azzal a hash-mérettel, amellyel megtanulta. Ha elfelejti őket, a következő üzenet minden kapcsolathoz egyszer elárasztással megy, és az útvonalat $_temp1 tanulja újra.';
  }

  @override
  String get settings_forget => 'Elfelejtés';

  @override
  String get settings_forgettingRoutes => 'Útvonalak elfelejtése…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count útvonal elfelejtve.',
      one: '1 útvonal elfelejtve.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Válassza ki az ugrásonkénti bájtok számát. A nagyobb hash kevesebb ütközést okoz, de csökkenti az ugrások legnagyobb számát (1 bájt ≈ 64 ugrás, 2 bájt ≈ 32 ugrás).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bájt',
      one: '1 bájt',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Az útvonal-hash mérete frissítve.';

  @override
  String get settings_purgeContactsConfirm =>
      'Ez kapcsolatokat töröl az eszköz memóriájából. Mentés nélkül nem vonható vissza.';

  @override
  String get settings_purgeIncludeFavorites => 'Kedvencekkel együtt';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Ha be van jelölve, a csillagozott kapcsolatok is törlődnek.';

  @override
  String get settings_purge => 'Törlés';

  @override
  String get settings_backUpConfirmTitle => 'Menti a rádiót?';

  @override
  String get settings_backUpConfirm =>
      'A mentés tartalmazza a rádió azonosítóját, nevét, rádióbeállításait, csatornáit és kapcsolatait, valamint ennek az alkalmazásnak a beállításait.\n\nA fájlban benne van a rádió privát kulcsa, a csatornák kulcsai és a mentett átjátszójelszavak. Aki hozzájut a fájlhoz, elolvashatja az üzeneteit, és ennek a rádiónak a nevében küldhet, ezért tartsa biztonságos helyen.\n\nCsak azok a beállítások kerülnek mentésre, amelyeket a rádió firmware-e jelent. A csak a rádió saját kijelzőjén elérhető beállítások (például a hangjelző) nincsenek benne.';

  @override
  String get settings_backUpAction => 'Mentés';

  @override
  String get settings_backupReadingSettings => 'Rádióbeállítások olvasása...';

  @override
  String get settings_backingUp => 'Mentés folyamatban';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Kapcsolat olvasása: $done/$total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'A mentés nem sikerült: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'A mentés helye: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'ismeretlen verzió';

  @override
  String get settings_backupSavedNoKey =>
      'A mentés azonosító kulcs nélkül készült el';

  @override
  String get settings_backupSaved => 'A mentés elkészült';

  @override
  String get settings_backupNoKeyExplained =>
      'A rádió firmware-e nem engedi az azonosító kulcs exportálását. A mentés visszaállítása új azonosítóval állítja be a rádiót, és a kapcsolatainak előbb hallaniuk kell róla, mielőtt üzenhetnének neki.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'A rádió firmware-e ($firmware) nem jelenti ezeket a beállításokat, ezért nem kerültek mentésre: $settings. A mentés visszaállítása úgy hagyja őket, ahogy a rádión vannak.';
  }

  @override
  String get settings_backupParseFailed =>
      'A mentés adatai nem olvashatók. Ellenőrizze, hogy érvényes MeshTrax-mentésfájlról van-e szó.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kapcsolat visszaállítása...',
      one: '1 kapcsolat visszaállítása...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored =>
      'A kapcsolatok visszaállítása sikerült.';

  @override
  String get settings_restoreConfirmTitle => 'Visszaállítja a rádiót?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kapcsolattal',
      one: '1 kapcsolattal',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels csatornával',
      one: '1 csatornával',
    );
    return '„$name” mentése, $_temp0 és $_temp1.';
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
      other: '$contacts kapcsolattal',
      one: '1 kapcsolattal',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels csatornával',
      one: '1 csatornával',
    );
    return '„$name” mentése ($made), $_temp0 és $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Ez mindent lecserél a csatlakoztatott rádión – az azonosítóját, nevét, rádióbeállításait, csatornáit és kapcsolatait. Nem vonható vissza.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Ez mindent lecserél a csatlakoztatott rádión – az azonosítóját, nevét, rádióbeállításait, csatornáit és kapcsolatait. Az alkalmazás beállításait is felülírhatja a mentésben lévőkkel. Nem vonható vissza.';

  @override
  String get settings_restoreNoIdentity =>
      'Ebben a mentésben nincs azonosító kulcs, ezért a rádió megtartja a jelenlegi azonosítóját.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'A mentés újabb firmware-ű rádióról ($backup) származik, mint ez ($radio). Az ebből a rádióból hiányzó beállítások változatlanok maradnak.';
  }

  @override
  String get settings_restoreRadioOnly => 'Csak a rádió';

  @override
  String get settings_restoreRadioAndApp => 'Rádió + alkalmazásbeállítások';

  @override
  String get settings_restoreAction => 'Visszaállítás';

  @override
  String get settings_restoreStarting => 'Indítás...';

  @override
  String get settings_restoring => 'Visszaállítás folyamatban';

  @override
  String get settings_restoreStepIdentity => 'Azonosító visszaállítása...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Beállítások írása ($done/$total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Csatornák írása ($done/$total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'A mentésben nem szereplő kapcsolatok eltávolítása ($done/$total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Kapcsolatok írása ($done/$total)...';
  }

  @override
  String get settings_restoreStepResync => 'A rádió újraolvasása...';

  @override
  String settings_restoreFailed(String error) {
    return 'A visszaállítás nem sikerült: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kapcsolat',
      one: '1 kapcsolat',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels csatorna',
      one: '1 csatorna',
    );
    return '$_temp0 és $_temp1 visszaállítva.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'A rádió mostantól a mentett azonosítót használja. Ha az eredeti rádió még be van állítva, egyszerre csak az egyiket tartsa bekapcsolva.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'A rádió firmware-e nem engedi azonosító kulcs importálását, ezért megtartja a saját azonosítóját.';

  @override
  String get settings_restoreIdentityMissing =>
      'A mentésben nincs azonosító kulcs, ezért a rádió megtartja a saját azonosítóját.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kapcsolat, amely nem volt a mentésben, törlődött a rádióról.',
      one: '1 kapcsolat, amely nem volt a mentésben, törlődött a rádióról.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count csatorna nem fért el ezen a rádión, ezért kimaradt.',
      one: '1 csatorna nem fért el ezen a rádión, ezért kimaradt.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problémák:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Változatlanul maradt:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Indítsa újra az alkalmazást, hogy minden visszaállított beállítás érvénybe lépjen.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'A visszaállítás problémákkal fejeződött be';

  @override
  String get settings_restoreComplete => 'A visszaállítás kész';

  @override
  String get settings_restoreRestartRadio => 'Rádió újraindítása';

  @override
  String get settings_restoreDone => 'Kész';

  @override
  String get nearby_listening => 'Figyelés...';

  @override
  String get nearby_repeater => 'Átjátszó';

  @override
  String get nearby_up => '↑ Fel';

  @override
  String get nearby_down => '↓ Le';

  @override
  String get nearby_waiting => 'Válaszokra vár...';

  @override
  String get nearby_noneHeard => 'Még nem hallatszott átjátszó.';

  @override
  String get nearby_asking => 'Az Önt halló átjátszók megkérdezése...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eddig $count átjátszó válaszolt...',
      one: 'Eddig 1 átjátszó válaszolt...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Koppintson a Discover gombra, hogy megtudja, mely átjátszók hallják most.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Egy átjátszó sem válaszolt ($ago ezelőtt). Az átjátszók 2 percenként legfeljebb 4-szer válaszolnak, ezért próbálja újra kicsit később.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count átjátszó válaszolt ($ago ezelőtt)',
      one: '1 átjátszó válaszolt ($ago ezelőtt)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return '$ago ezelőtt válaszolt';
  }

  @override
  String nearby_rowHeard(String ago) {
    return '$ago ezelőtt hallatszott';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count osztozik ezen: $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'a legközelebbi $distance';
  }

  @override
  String get nearby_noPosition => 'nincs helyzet';

  @override
  String get nearby_notInContacts => 'Nincs a kapcsolatok között';

  @override
  String nearby_ambiguous(int count) {
    return '$count kapcsolat osztozik ezen a kódon – nem tudni, melyik';
  }

  @override
  String get nearby_codeOnly =>
      'Csak a kódja ismert – a belépéshez használja a Discover gombot';

  @override
  String contacts_autoAdded(String name) {
    return '$name automatikusan bekerült a kapcsolatok közé.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '$name nem menthető a kapcsolatok közé.';
  }

  @override
  String get qr_cameraNotSupported =>
      'A kamera nem támogatott.\nHasználja a galéria gombot.';

  @override
  String get qr_cameraPermissionDenied =>
      'A kamera használata nincs engedélyezve.\nEngedélyezze a kamerát a beállításokban.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'A kamera ezen az eszközön nem támogatott.';

  @override
  String qr_cameraFailed(String details) {
    return 'A kamera nem indítható el.\n$details';
  }

  @override
  String get map_failedToLoad => 'A térképet nem sikerült betölteni.';

  @override
  String get offlineMaps_startFailed => 'A letöltést nem sikerült elindítani';

  @override
  String get offlineMaps_restartFailed => 'A letöltést nem sikerült folytatni';

  @override
  String get offlineMaps_installFailed => 'A térképet nem sikerült telepíteni';

  @override
  String get offlineMaps_copyDriveRemoved => 'A meghajtót eltávolították';

  @override
  String get terms_title => 'Közösségi irányelvek';

  @override
  String get terms_body =>
      'A MeshTraxszal decentralizált LoRa-hálózaton válthat üzeneteket. A folytatással elfogadja a Felhasználási feltételeinket:\n\n• Tilos a kifogásolható, sértő, zaklató vagy jogellenes tartalom.\n• Az ilyen tartalommal és viselkedéssel szemben nincs tolerancia.\n• Bármelyik üzenetnél jelentheti a tartalmat és letilthatja a felhasználót.\n\nA tartalom közvetlenül az eszközök között halad; a fejlesztő nem tárolja és nem ellenőrzi, de a jelentések alapján intézkedik. A teljes feltételeket a Beállítások → Adatvédelem alatt találja.';

  @override
  String get terms_decline => 'Elutasítom';

  @override
  String get terms_agree => 'Elfogadom';

  @override
  String get report_noEmailApp =>
      'Nincs e-mail-alkalmazás a jelentés elküldéséhez.';

  @override
  String get offlineMaps_fileMissing => 'A letöltött fájl hiányzik';

  @override
  String get offlineMaps_checkFailed => 'A fájl nem ment át az ellenőrzésen';

  @override
  String get offlineMaps_notOnDrive => 'A fájl nincs a meghajtón';

  @override
  String get offlineMaps_copyFailed => 'Nem sikerült másolni a meghajtóról';

  @override
  String get offlineMaps_couldNotCheck =>
      'A letöltött fájlt nem sikerült ellenőrizni';

  @override
  String get offlineMaps_noConnection => 'Nincs kapcsolat a szerverrel';

  @override
  String get offlineMaps_storageOrNetworkError => 'Tárhely- vagy hálózati hiba';

  @override
  String get offlineMaps_badAddress => 'Érvénytelen letöltési cím';

  @override
  String get offlineMaps_resumeFailed =>
      'A letöltést nem sikerült ott folytatni, ahol megállt';

  @override
  String get offlineMaps_unknownError => 'Ismeretlen hiba';

  @override
  String get offlineMaps_fileInstallFailed =>
      'A letöltött fájlt nem sikerült telepíteni';

  @override
  String get healthRule_radioNameTitle =>
      'A rádió még az alapértelmezett nevét használja';

  @override
  String get healthRule_radioNameWhy =>
      'A rádiója még mindig az alapértelmezett nevét használja, egy betűkből és számokból álló sort, így senki sem tudja, ki Ön.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'A rádió nem regionális előbeállításon van';

  @override
  String get healthRule_radioFrequencyWhy =>
      'A rádió beállításai egyetlen regionális előbeállításnak sem felelnek meg az alkalmazásban. Ha a helyi hálózata előbeállítást használ, lehet, hogy nem hallja, vagy az nem hallja Önt.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'A rádió még a gyári frekvencián van';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Az EU-n, az Egyesült Királyságon és Svájcon kívül válassza ki a régiója előbeállítását, hogy hallja a helyi hálózatot, és az is hallja Önt. Ha ez már megfelel a helyi hálózatának, koppintson a „Ne jelenjen meg többé” gombra.';

  @override
  String get healthRule_radioPositionTitle => 'A rádiónak nincs pozíciója';

  @override
  String get healthRule_radioGpsTitle => 'A GPS ki van kapcsolva';

  @override
  String get healthRule_radioGpsFix => 'GPS bekapcsolása.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'A felhasználók automatikus hozzáadása ki van kapcsolva';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Akiket hall, azokat nem menti el a rádió, és csak mentett kapcsolatoktól tud közvetlen üzeneteket olvasni. Egy új személy nem éri el Önt, amíg fel nem veszi.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'A felhasználók automatikus hozzáadásának bekapcsolása.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'A repeaterek automatikus hozzáadása be van kapcsolva';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Minden hallott repeater helyet foglal a rádió korlátozott kapcsolatlistáján, így kevesebb hely marad az embereknek. Az alkalmazás így is listázza a hallottakat, így felvehet egyet, amikor szüksége van rá.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'A repeaterek automatikus hozzáadásának kikapcsolása.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'A szobaszerverek automatikus hozzáadása be van kapcsolva';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Minden hallott szobaszerver helyet foglal a rádió korlátozott kapcsolatlistáján, így kevesebb hely marad az embereknek. Az alkalmazás így is listázza a hallottakat, így felveheti azokat, amelyeket használ.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'A szobaszerverek automatikus hozzáadásának kikapcsolása.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Az érzékelők automatikus hozzáadása be van kapcsolva';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Minden hallott érzékelő helyet foglal a rádió korlátozott kapcsolatlistáján, így kevesebb hely marad az embereknek. Az alkalmazás így is listázza a hallottakat, így felveheti azokat, amelyeket használ.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Az érzékelők automatikus hozzáadásának kikapcsolása.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'A legrégebbi kapcsolat felülírása ki van kapcsolva';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Ha a kapcsolatlista megtelt, az új kapcsolatok nem mentődnek el. Ez a beállítás helyet csinál úgy, hogy lecseréli a legrégebbi kapcsolatot, amely nem kedvenc. A lecserélt kapcsolat eltűnik a csevegései közül, amint az üzenetei olvasottak, és az üzenetek megmaradnak. Egy válasz visszaveszi.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'A legrégebbi kapcsolat felülírásának bekapcsolása.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Ez a rádió mások forgalmát ismétli';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'A kliensismétlés be van kapcsolva. Egy telefonhoz csatlakoztatott, ismétlő rádió zajt visz a hálózatba, és gyorsabban meríti az akkumulátorát.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'A rádió 1 bájtos repeaterkódokat használ';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'A Pathfinder nem tud tanulni az 1 bájtos kódokból, mert túl sok repeater osztozik ugyanazon, ezért nem fog megfelelően működni. Váltson 2 bájtos kódokra. Az 1.14-nél régebbi firmware-t futtató repeaterek nem továbbítják őket.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'A rádió átállítása 2 bájtos repeaterkódokra.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'A rádió firmware-e régebbi, mint $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Az újabb firmware hibákat javít, és olyan funkciókat hoz, amelyeket ez az alkalmazás használni tud. A frissítéshez Chrome-ot vagy Edge-et futtató számítógép kell.';

  @override
  String get healthRule_firmwareFlasher => 'A firmware-frissítő megnyitása';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Ez a rádió nem tud továbbítani, ezért a TRAX mód nem fog működni';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'A TRAX módhoz a rádiónak továbbítania kell a csoport számára, ehhez 1.13-as vagy újabb firmware kell. Terepen nincs internet a frissítéshez, ezért frissítsen az út előtt.';

  @override
  String get healthRule_radioClockTitle => 'A rádió órája nagyon pontatlan';

  @override
  String get healthRule_radioClockWhy =>
      'A rádió a saját idejét teszi a bejelentéseire, és arra is, mikor hallotta utoljára az egyes kapcsolatokat. Ha az óra nagyon pontatlan, más rádiók rossz időt mutathatnak Önnél, és figyelmen kívül hagyhatják a bejelentéseit.';

  @override
  String get healthRule_radioClockFix =>
      'A rádió órájának beállítása erről az eszközről.';

  @override
  String get healthRule_radioClockAhead =>
      'A rádió órája siet ehhez az eszközhöz képest. A firmware nem állít vissza órát, ezért az alkalmazás ezt nem tudja kijavítani.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'A kapcsolattábla majdnem megtelt';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Ha a rádió kapcsolatlistája megtelt, nem tud új személyt felvenni, csak ha felülírja a legrégebbi kapcsolatot, amely nem kedvenc.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'A rádió tárhelye majdnem megtelt';

  @override
  String get healthRule_radioStorageFullWhy =>
      'A rádió egy kis flash-tárolóban tartja a kapcsolatokat és a beállításokat. Ha megtelik, a mentések meghiúsulhatnak.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'A rádió akkumulátora lemerülőben van';

  @override
  String get healthRule_radioChannelsTitle =>
      'A csatornahelyek figyelmet igényelnek';

  @override
  String get healthRule_radioChannelsWhy =>
      'Két hely ugyanazt a kulcsot használja, egy kulccsal rendelkező helynek nincs neve, vagy két csatorna ugyanúgy néz ki az éterben. A részletek lent láthatók.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Úgy tűnik, egy másik alkalmazás használja ezt a rádiót';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Az üzenetek és a beállítások összekeveredhetnek. Zárja be a másik alkalmazást. Ez a figyelmeztetés az újracsatlakozásig megmarad.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'A közeli repeaterek csak régióval ellátott üzeneteket ismételnek';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'A Discoverre nemrég válaszoló repeaterek nem továbbítják a régió nélküli üzeneteket, például a Public üzeneteit. Tegye a csatornáit egy olyan régióba, amelyet továbbítanak: a Beállítások → Régiók felsorolja őket.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'Egy csatorna régióját a közelben nem továbbítják';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'A Discoverre nemrég válaszoló repeaterek egyike sem továbbítja ezeket a régiókat, így ezeknek a csatornáknak az üzenetei nem jutnak tovább a hatótávon belüli rádióknál.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Letöltés mobiladat-kapcsolaton engedélyezve';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Letöltés csak Wi-Fi-n.';

  @override
  String get healthRule_appMapThemeTitle => 'Térképtéma';

  @override
  String get healthRule_appMapThemeFix => 'A világos térképtéma használata.';

  @override
  String get healthRule_appNotificationsOffTitle =>
      'Az értesítések ki vannak kapcsolva';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Nem értesül az új üzenetekről, amíg az alkalmazás nincs megnyitva.';

  @override
  String get healthRule_appNotificationsOffFix => 'Értesítések bekapcsolása.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Ez az eszköz letiltja az értesítéseket';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Az értesítések be vannak kapcsolva a MeshTraxban, de ez az eszköz nem engedi mindet, így néhány vagy mind nem jelenik meg.';

  @override
  String get healthRule_appSosDndTitle =>
      'Az SOS-riasztások nem jutnak át a Ne zavarjanak módon';

  @override
  String get healthRule_appSosDndWhy =>
      'Ha valaki a csoportjából éjjel SOS-t küld, miközben ez a telefon Ne zavarjanak módban van, a telefon némán tartja, vagy meg sem jeleníti, így nem ébreszti fel Önt. Engedélyezze, hogy az SOS-riasztások felülbírálják a Ne zavarjanak módot.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Az ébresztő hangereje ki van kapcsolva vagy alacsony';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Az SOS-riasztás a telefon ébresztési hangerején szól, azon, amelyet az ébresztőóra használ, nem a csengőhang vagy a média hangerején. Ha ki van kapcsolva vagy alacsony, egy éjszakai SOS talán nem ébreszti fel.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'A közvetlen üzenetek értesítései ki vannak kapcsolva';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Nem tudja meg, hogy valaki közvetlen üzenetet küldött Önnek, amíg az alkalmazás nincs megnyitva.';

  @override
  String get healthRule_appNotifyDmFix =>
      'A közvetlen üzenetek értesítéseinek bekapcsolása.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'A csatornaüzenetek értesítései ki vannak kapcsolva';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Nem értesül a csatornái új üzeneteiről, amíg az alkalmazás nincs megnyitva. Ha egy csatorna túl forgalmas, inkább azt a csatornát némítsa.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'A csatornaüzenetek értesítéseinek bekapcsolása.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Az említések értesítései ki vannak kapcsolva';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Nem tudja meg, ha valaki megemlíti vagy válaszol Önnek. Ha be vannak kapcsolva, még a némított csatornákon is értesül róla.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Az említések értesítéseinek bekapcsolása.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'A bejelentések értesítései be vannak kapcsolva';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Minden alkalommal értesítést kap, amikor egy új rádió vagy repeater hallható, és ez egy forgalmas hálózaton gyorsan összeadódik.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'A bejelentések értesítéseinek kikapcsolása.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'A Public csatorna értesítéseket küld Önnek';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'A hálózaton bárki írhat a Public csatornára, ezért gyakran értesítheti Önt. Némítsa el, és hagyja bekapcsolva az említések értesítéseit: így is tudni fogja, ha valaki Önhöz vagy Önről beszél.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'A Public csatorna némítása.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Az üzenetkövetés ki van kapcsolva';

  @override
  String get healthRule_appMessageTracingFix =>
      'Az üzenetkövetés bekapcsolása.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'A közvetlen üzenetek túl kevés próbálkozást kapnak';

  @override
  String get healthRule_appDmRetriesWhy =>
      '4-nél kevesebb próbálkozással egy közvetlen üzenet egy próbát kap egy útvonalon, mielőtt az alkalmazás elárasztással az egész hálózatra küldi. 4 vagy 5 próbálkozással előbb kaphat egy második próbát egy útvonalon, ha az alkalmazásnak van mit kipróbálnia, így több üzenet érkezik meg elárasztás nélkül. Ha nincs, a további próba elárasztással megy.';

  @override
  String get healthRule_appDmRetriesFix =>
      'A közvetlen üzenetek próbálkozásainak beállítása 4-re.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Csatornaüzenetek újrapróbálásai';

  @override
  String get healthRule_appChannelRetriesFix =>
      'A csatornaüzenetek újrapróbálásainak beállítása 1-re.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Több próbálkozás a meg nem hallott csatornaüzeneteknek';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Ha a rádiója nem hall egyetlen repeatert sem továbbítani egy csatornaüzenetet, a MeshTrax legfeljebb egyszer küldi el újra. Bekapcsolt „Küldések ellenőrzése megfigyelőknél” mellett előbb a megfigyelőszervert kérdezi meg, és soha nem küld újra olyan üzenetet, amelyet egy megfigyelő hallott, így a további próbálkozások csak a valóban ki nem jutott üzenetekre mennek. A „Javítás” 2-re állítja a csatornák újrapróbálásait.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'A csatornaüzenetek újrapróbálásainak beállítása 2-re.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Az új csevegések nem lesznek kedvencek';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Ha a kapcsolatlista megtelt, a rádió felülírhat egy olyan kapcsolatot, amely nem kedvenc. Ha a csevegés indításakor kedvencnek jelöli az embereket, a rádión maradnak.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Az új csevegések automatikus kedvencnek jelölése.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'A csevegések a legújabb üzenetnél nyílnak meg';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Az olvasatlan üzeneteket tartalmazó csevegés a legújabbnál nyílik meg, így lemaradhat a korábbiakról. A legrégebbi olvasatlanra ugrás az első olyan üzenetnél kezd, amelyet még nem olvasott.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'A legrégebbi olvasatlanra ugrás bekapcsolása.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'A csatorna minden feladója ugyanolyan színű nevet kap';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Ha minden feladó saját színt kap, egy forgalmas csatornán könnyebb látni, ki mit mondott.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'A színes feladónevek bekapcsolása.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'A szövegformázás ki van kapcsolva';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Az üzenetek a nyers karaktereket mutatják, például **félkövér**, a formázás helyett, amelyet jelölnek.';

  @override
  String get healthRule_appTextFormattingFix =>
      'A szövegformázás bekapcsolása.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Az automatikus csatlakozás az utolsó rádióhoz ki van kapcsolva';

  @override
  String get healthRule_appAutoConnectFix =>
      'Az automatikus csatlakozás bekapcsolása az utolsó rádióhoz.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'A kapcsolatok minden csatlakozáskor teljesen letöltődnek';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Az alkalmazás minden csatlakozáskor letölti a teljes kapcsolatlistáját, ami néhány száz kapcsolatnál 25 másodpercig is tarthat. A növekményes szinkronizálás csak a változásokat kéri, így az újracsatlakozás sokkal gyorsabb.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'A növekményes kapcsolatszinkronizálás bekapcsolása.';

  @override
  String get healthRule_appPathfinderTitle => 'A Pathfinder ki van kapcsolva';

  @override
  String get healthRule_appPathfinderWhy =>
      'A rádiója minden kapcsolathoz egy útvonalat jegyez meg, és elárasztja az egész hálózatot, ha az az útvonal nem működik. A Pathfinder mindenből útvonalakat tanul, amit a rádió hall, először a legjobbakat próbálja, és csak végső esetben használ elárasztást. Néhány óra hallgatásra van szüksége, mielőtt segít, és amíg meg nem tanul egy útvonalat, az adott kapcsolatnak szóló üzenetek elárasztással mennek.';

  @override
  String get healthRule_appPathfinderFix => 'A Pathfinder bekapcsolása.';

  @override
  String get healthRule_appDebugLogTitle =>
      'Az alkalmazás hibakeresési naplója be van kapcsolva';

  @override
  String get healthRule_appDebugLogWhy =>
      'A hibakeresési napló legfeljebb 20 000 sort tárol, a memóriában és egy fájlban. Kapcsolja ki, hacsak nem éppen egy hibát keres.';

  @override
  String get healthRule_appDebugLogFix => 'A hibakeresési napló kikapcsolása.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'A telefonja altathatja a MeshTraxot';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Ez a telefon az akkumulátor kímélése érdekében leállíthatja a háttérben futó alkalmazásokat, ami megszakítja a kapcsolatot a rádióval. Kikapcsolt képernyőnél előfordulhat, hogy nem érkeznek üzenetek.';
}
