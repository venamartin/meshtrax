// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Slovenian (`sl`).
class AppLocalizationsSl extends AppLocalizations {
  AppLocalizationsSl([String locale = 'sl']) : super(locale);

  @override
  String get tray_photo => 'Fotografija';

  @override
  String get photo_settingsTitle => 'Fotografije';

  @override
  String photo_enableHint(String size) {
    return 'Pošiljajte in glejte fotografije prek radia. Potreben je model za fotografije ($size) v tem telefonu.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Fotografija za $channel';
  }

  @override
  String get photo_squareIntro =>
      'Izberite fotografijo, nato kvadrat, ki ga želite poslati.';

  @override
  String get photo_takePhoto => 'Posnemi fotografijo';

  @override
  String get photo_choosePhoto => 'Izberi fotografijo';

  @override
  String get photo_chooseAnother => 'Izberi drugo fotografijo';

  @override
  String get photo_cropHint =>
      'Premikajte in povečujte, dokler tisto, kar je pomembno, ne zapolni kvadrata.';

  @override
  String get photo_preview => 'Predogled';

  @override
  String get photo_changeCrop => 'Spremeni obrez';

  @override
  String get photo_checkingAndCoding => 'Preverjanje in kodiranje fotografije…';

  @override
  String get photo_modelMissing =>
      'Modela za fotografije ni v tej napravi. Za prenos vklopite »Fotografije« v Nastavitvah aplikacije, v razdelku Komuniciranje.';

  @override
  String get photo_previewNoMemory =>
      'Tu ni dovolj pomnilnika za prikaz tega, kar bodo videli drugi. Fotografijo lahko vseeno pošljete.';

  @override
  String get photo_rebuildingPreview =>
      'Rekonstruiranje tega, kar bodo videli drugi… približno 20 sekund';

  @override
  String photo_prepareFailed(String error) {
    return 'Fotografije ni bilo mogoče pripraviti: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Te fotografije ni mogoče poslati: varnostni pregled jo je označil.';

  @override
  String get photo_tagTitle => 'Oznaka (neobvezno)';

  @override
  String get photo_blurFaces => 'Zamegli obraze';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zamegljenih je $count obrazov',
      few: 'Zamegljeni so $count obrazi',
      two: 'Zamegljena sta $count obraza',
      one: 'Zamegljen je $count obraz',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'S sivo je prekritih $count obrazov: zamegljena fotografija ni prestala varnostnega pregleda',
      few:
          'S sivo so prekriti $count obrazi: zamegljena fotografija ni prestala varnostnega pregleda',
      two:
          'S sivo sta prekrita $count obraza: zamegljena fotografija ni prestala varnostnega pregleda',
      one:
          'S sivo je prekrit $count obraz: zamegljena fotografija ni prestala varnostnega pregleda',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Priloži lokacijo';

  @override
  String get photo_noPosition => 'Vaš radio nima lokacije';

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
    return '$position, z natančnostjo približno $distance';
  }

  @override
  String get photo_zeroHop => 'Brez posrednikov';

  @override
  String get photo_subjectOnly => 'Samo motiv';

  @override
  String get photo_autoCrop => 'Samodejni obrez';

  @override
  String get photo_tapWhatMatters =>
      'Tapnite tisto, kar je pomembno. Tapnite še druge stvari, da jih dodate.';

  @override
  String get photo_outlining => 'Obrisovanje…';

  @override
  String get photo_clearTaps => 'Počisti';

  @override
  String get photo_nothingThere =>
      'Tam ni česa obrisati. Tapnite sredino predmeta.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Ta kanal je nastavljen na »Samo v bližini«';

  @override
  String get photo_repairPacket => 'Popravni paket';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paketov',
      few: '$packets paketi',
      two: '$packets paketa',
      one: '$packets paket',
    );
    return '$_temp0 · pošiljanje približno $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Na frekvencah MeshCore radio pošilja eno fotografijo prek ponoviteljev vsakih $gap minut. Naslednjo prek ponoviteljev lahko pošljete čez $minutes min ali pa eno brez posrednikov že zdaj.';
  }

  @override
  String get photo_send => 'Pošlji';

  @override
  String get photo_sending => 'Pošiljanje…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Paket $sent od $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Paket $sent od $total (popravni)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Paket $sent od $total znova';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Paket $sent od $total: poizvedba pri opazovalcih';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Paket $sent od $total: čakanje na ponovitelj, ki sliši ta radio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Naslednja fotografija prek ponoviteljev čez $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Na frekvencah MeshCore si fotografije eter delijo z vsemi: po fotografiji iz $packets paketov prek ponoviteljev naslednja čaka $gap minut. Fotografija brez posrednikov doseže le radie v vaši bližini in lahko gre takoj.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Fotografije prek ponoviteljev po vaši zadnji čakajo';

  @override
  String photo_getPhotosHint(String size) {
    return 'Za ogled potrebuje ta telefon model za fotografije: $size.';
  }

  @override
  String get photo_photosOffHint =>
      'Fotografije so v tem telefonu izklopljene.';

  @override
  String get photo_getPhotos => 'Vklopi fotografije';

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
  String get photo_getPhotosTitle => 'Želite vklopiti fotografije?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax prenese model za fotografije, $size, da lahko prikaže fotografije, ki jih prejmete. Pustite MeshTrax odprt, dokler se prenos ne konča; viden je tudi v Nastavitvah aplikacije, v razdelku Komuniciranje, Fotografije.';
  }

  @override
  String get photo_getPhotosWifi => 'Prenos čaka na Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got od $total paketov';
  }

  @override
  String photo_receivingLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost izgubljenih',
      few: '$lost izgubljeni',
      two: '$lost izgubljena',
      one: '$lost izgubljen',
    );
    return '$_temp0';
  }

  @override
  String get photo_askForRest => 'Zahtevaj preostanek';

  @override
  String photo_askIn(String time) {
    return 'Zahtevaj čez $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zahtevanih $count paketov',
      few: 'Zahtevani $count paketi',
      two: 'Zahtevana $count paketa',
      one: 'Zahtevan $count paket',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Zahtevanje…';

  @override
  String get photo_othersAsked => 'Nekdo je že zahteval; čakanje';

  @override
  String get photo_askFailed => 'Preostanka ni bilo mogoče zahtevati';

  @override
  String get photo_waitingToSend => 'Čaka na pošiljanje';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Poslano · ponovitelji so posredovali $heard od $total paketov';
  }

  @override
  String get photo_stopSending => 'Ustavi pošiljanje';

  @override
  String get photo_sendStopped => 'Ustavljeno';

  @override
  String photo_notSent(String error) {
    return 'Ni poslano: $error';
  }

  @override
  String get photo_errorNotConnected => 'ni povezave z radiem';

  @override
  String get photo_errorNoAnswer => 'radio se ni odzval';

  @override
  String get photo_errorUnheard => 'noben ponovitelj ni slišal tega radia';

  @override
  String photo_errorRefused(int code) {
    return 'radio je zavrnil paket (napaka $code)';
  }

  @override
  String get photo_confirmTitle => 'Pošlji fotografijo';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Fotografije v kanalu $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Večina ljudi tukaj je ne bo videla: fotografije prikazuje samo MeshTrax.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Ta fotografija zasede $airtime časa oddajanja, kar ustreza $messages besedilnim sporočilom.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Vsak ponovitelj, ki jo posreduje, jo v celoti pošlje znova, na frekvenci, ki si jo delijo vsi okoli vas.';

  @override
  String get photo_openChannelBetter =>
      'Bolje: brez posrednikov, ko so ljudje blizu, ali zasebni kanal z ljudmi, ki želijo fotografije. Obrežite tesno: preprostejša slika pomeni manj paketov.';

  @override
  String get photo_dontShowAgain => 'Ne prikaži več';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return 'Paketi: $packets, čas oddajanja: $airtime, kar ustreza $messages besedilnim sporočilom.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Vsak v kanalu $channel, ki uporablja MeshTrax, jo lahko vidi. Druge aplikacije fotografij ne prikazujejo.';
  }

  @override
  String get photo_confirmFlood =>
      'Vsak ponovitelj, ki jo sliši, jo pošlje znova.';

  @override
  String get photo_confirmZeroHop =>
      'Brez posrednikov: prejmejo jo samo radii v neposrednem dosegu.';

  @override
  String get photo_label => 'Rekonstruirano z AI';

  @override
  String get photo_tapToView => 'Tapnite za ogled';

  @override
  String get photo_enhance => 'Povečaj 4×';

  @override
  String get photo_enhancing => 'Povečevanje…';

  @override
  String get photo_save => 'Shrani';

  @override
  String get photo_saved => 'Shranjeno v galerijo';

  @override
  String get photo_saveFailed => 'Fotografije ni bilo mogoče shraniti.';

  @override
  String get photo_details => 'O tej fotografiji';

  @override
  String photo_caption(int bytes) {
    return 'Fotografijo je rekonstruiral model AI iz $bytes bajtov. Drobne podrobnosti so ustvarjene, ne poslane: znaki in besedilo se ne prenesejo. To ni zapis tega, kar je bilo tam.';
  }

  @override
  String get photo_enlargedNote =>
      'Povečano 4× v tem telefonu: drobne podrobnosti so lahko izmišljene.';

  @override
  String get photo_enlargeNoMemory =>
      'Ni dovolj prostega pomnilnika, da bi jo zdaj povečali. Zaprite druge aplikacije in poskusite znova.';

  @override
  String get photo_enlargeFlagged =>
      'Povečana slika ni prestala varnostnega pregleda, zato ni prikazana.';

  @override
  String get photo_enlargeFailed => 'Fotografije ni bilo mogoče povečati.';

  @override
  String get photo_enlargeAutomatically => 'Samodejno povečaj fotografije';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Izklopljeno: tapnite fotografijo na celem zaslonu, da jo povečate 4×. Vklopljeno: poveča se ob odprtju.';

  @override
  String get photo_liftWaits => 'V sili: brez čakanja med fotografijami';

  @override
  String get photo_liftWaitsHint =>
      'Eno uro gredo vaše fotografije prek ponoviteljev brez čakanja po vaši zadnji. Nato spet čakajo.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Vklopljeno: še $minutes min, nato spet čakanje';
  }

  @override
  String get photo_liftWaitsTitle =>
      'Želite odpraviti čakanje med fotografijami?';

  @override
  String get photo_liftWaitsBody =>
      'Na frekvencah MeshCore si fotografije eter delijo z vsemi, čakanje med njimi pa pušča prostor za sporočila. Odpravite ga le v sili: naslednjo uro gredo vaše fotografije prek ponoviteljev brez čakanja. Nato spet čakajo.';

  @override
  String get photo_liftWaitsOn => 'Vklopi';

  @override
  String get photo_rebuilding => 'Rekonstruiranje… približno 20 s';

  @override
  String get photo_hiddenFlagged => 'Slika skrita: označena kot neprimerna';

  @override
  String get photo_hiddenReported => 'Fotografija skrita: prijavili ste jo';

  @override
  String get photo_noMemory =>
      'Trenutno ni dovolj pomnilnika za rekonstrukcijo te fotografije. Zaprite druge aplikacije ali znova zaženite MeshTrax, nato poskusite znova.';

  @override
  String get photo_rebuildFailed =>
      'Te fotografije ni bilo mogoče rekonstruirati.';

  @override
  String get photo_report => 'Prijavi';

  @override
  String photo_block(String name) {
    return 'Blokiraj $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Blokirano: $name';
  }

  @override
  String get photo_reportTitle => 'Prijavi to fotografijo';

  @override
  String get photo_reportBody =>
      'Fotografija se v tem telefonu takoj in za vedno skrije, aplikacija pa razvijalcu MeshTrax pošlje prijavo, zdaj ali ko bo na voljo internet. Nič drugega iz vašega telefona se ne pošlje.';

  @override
  String get photo_reportInclude => 'Priloži fotografijo';

  @override
  String get photo_reportIncludeHint =>
      'Njena koda, nekaj sto bajtov, iz katere jo je mogoče rekonstruirati. Ne slika sama.';

  @override
  String get photo_reportReason => 'Kaj je narobe? (neobvezno)';

  @override
  String get photo_reportedSent =>
      'Fotografija je skrita in prijava poslana. Hvala.';

  @override
  String get photo_reportedQueued =>
      'Fotografija je skrita. Prijava bo poslana, ko bo na voljo internet.';

  @override
  String photo_reportPending(String name) {
    return 'Prijava fotografije: $name';
  }

  @override
  String get photo_reportPendingHint => 'Čaka na internet, da se pošlje';

  @override
  String get photo_reportStillWaiting =>
      'Še vedno ni interneta. Poslano bo pozneje.';

  @override
  String get photo_autoRebuild => 'Samodejno rekonstruiraj prejete fotografije';

  @override
  String get photo_autoRebuildHint =>
      'Izklopljeno: tapnite fotografijo, da jo rekonstruirate. Vklopljeno: vsaka fotografija se rekonstruira ob prejemu, dokler je MeshTrax odprt in ima telefon dovolj pomnilnika.';

  @override
  String get photo_modelTitle => 'Model za fotografije';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done od $total';
  }

  @override
  String get photo_modelChecking => 'Preverjanje prenosa…';

  @override
  String get photo_modelRetrying => 'Ponovni poskus…';

  @override
  String get photo_modelPaused => 'Začasno ustavljeno';

  @override
  String get photo_modelWaitingWifi => 'Čakanje: prenosi čakajo na Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Čakanje…';

  @override
  String photo_modelInstalled(String size) {
    return 'V tej napravi ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Prenos ni uspel: $error';
  }

  @override
  String get photo_modelNoReason => 'razlog ni naveden';

  @override
  String photo_modelNeeded(String size) {
    return 'Potreben za pošiljanje in rekonstrukcijo fotografij: $size';
  }

  @override
  String get photo_keepOpen =>
      'Pustite MeshTrax odprt, dokler se prenos ne konča. Napredek je viden tudi v Zemljevidih brez povezave.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licence';
  }

  @override
  String get photo_cancelDownload => 'Prekliči prenos';

  @override
  String get photo_downloadModel => 'Prenesi model za fotografije';

  @override
  String get photo_tryAgain => 'Poskusi znova';

  @override
  String get photo_deleteModel => 'Izbriši model za fotografije';

  @override
  String get photo_downloadLicences => 'Prenesi besedila licenc';

  @override
  String get photo_deleteModelTitle => 'Želite izbrisati model za fotografije?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Fotografij ne bo mogoče pošiljati ali rekonstruirati, dokler ga znova ne prenesete ($size).';
  }

  @override
  String get photo_keep => 'Obdrži';

  @override
  String photo_downloadName(int index, int count) {
    return 'Model za fotografije ($index od $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licenca modela za fotografije ($index od $count)';
  }

  @override
  String get photo_licencesTitle => 'Licence modela za fotografije';

  @override
  String get photo_licencesIntro =>
      'Model, ki rekonstruira fotografije, temelji na SD-Turbo podjetja Stability AI, s slikovnim kodekom AEIC in dekoderjem iz AdcSR; varnostni pregled uporablja klasifikator slik, ki temelji na SwiftFormer. To so obvestilo in licence, ki jih spremljajo.';

  @override
  String get photo_licencesMissing =>
      'Besedila licenc se prenesejo skupaj z modelom za fotografije.';

  @override
  String photo_message(String id) {
    return '📷 Fotografija $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Fotografija $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Fotografija $id ni popolna: $got od $total paketov';
  }

  @override
  String get photo_incompleteTitle => 'Nepopolna fotografija';

  @override
  String photo_unreadable(String id) {
    return '📷 Fotografije $id ni bilo mogoče prebrati';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Fotografija $id zahteva novejšo različico MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Vozlišče $id';
  }

  @override
  String get photo_chatPhoto => '📷 Fotografija';

  @override
  String get photo_cameraDenied =>
      'MeshTrax ne more uporabljati kamere. To lahko dovolite v nastavitvah telefona.';

  @override
  String photo_pickFailed(String error) {
    return 'Ni fotografije: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Klepeti';

  @override
  String get chats_title => 'Klepeti';

  @override
  String get newChat_title => 'Izberite stik';

  @override
  String newChat_contactCount(int count) {
    return 'Stiki: $count';
  }

  @override
  String get newChat_myContacts => 'Moji stiki';

  @override
  String get newChat_discovered => 'Odkriti';

  @override
  String get repeaters_title => 'Upravljanje ponoviteljev';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ponoviteljev',
      few: '$count ponovitelji',
      two: '$count ponovitelja',
      one: '$count ponovitelj',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ponoviteljev',
      few: '$count ponoviteljev',
      two: '$count ponoviteljev',
      one: '$count ponovitelja',
    );
    return '$shown od $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Izbriši ponovitelje';

  @override
  String get repeaters_olderThan => 'Starejši od';

  @override
  String get repeaters_anyAge => 'Poljubne starosti';

  @override
  String repeaters_age(int hours, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days dni',
      few: '$days dnevi',
      two: '$days dneva',
      one: '$days dan',
    );
    return '$hours h ($_temp0)';
  }

  @override
  String get repeaters_favoritesKept => 'Priljubljeni ostanejo.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Izbrisanih $count ponoviteljev',
      few: 'Izbrisani $count ponovitelji',
      two: 'Izbrisana $count ponovitelja',
      one: 'Izbrisan $count ponovitelj',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Stiki';

  @override
  String get nav_channels => 'Kanali';

  @override
  String get nav_map => 'Karta';

  @override
  String get common_cancel => 'Prekliči';

  @override
  String get common_syncing_device_info => 'Branje podatkov o napravi...';

  @override
  String get common_syncing_contacts => 'Branje stikov...';

  @override
  String get common_syncing_channels => 'Branje kanalov...';

  @override
  String get common_syncing_messages => 'Branje sporočil...';

  @override
  String get common_ok => 'V redu';

  @override
  String get common_experimental => 'EKSPERIMENTALNO';

  @override
  String get common_connect => 'Poveži se';

  @override
  String get common_unknownDevice => 'Nepoznano naprave';

  @override
  String get common_save => 'Shrani';

  @override
  String get common_delete => 'Izbrisati';

  @override
  String get common_deleteAll => 'Izbriši vse';

  @override
  String get common_close => 'Zapri';

  @override
  String get common_edit => 'Uredi';

  @override
  String get common_add => 'Dodaj';

  @override
  String get common_settings => 'Nastavitve';

  @override
  String get common_disconnect => 'Odklopiti';

  @override
  String get common_connected => 'Povezano';

  @override
  String get common_disconnected => 'Odprto';

  @override
  String get common_connectionLost =>
      'Povezava prekinjena. Ponovno povezovanje...';

  @override
  String get common_reconnecting => 'Ponovno povezovanje...';

  @override
  String get common_create => 'Ustvari';

  @override
  String get common_continue => 'Poudarki';

  @override
  String get common_share => 'Deliti';

  @override
  String get common_copy => 'Kopiraj';

  @override
  String get common_retry => 'Ponoviti';

  @override
  String get common_hide => 'Skrita';

  @override
  String get common_remove => 'Izbrisati';

  @override
  String get common_enable => 'Omogoči';

  @override
  String get common_disable => 'Izklopiti';

  @override
  String get common_reboot => 'Ponoviti';

  @override
  String get common_loading => 'Naložanje...';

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
  String get tcpScreenTitle => 'Komunicirajte preko protokola TCP';

  @override
  String get tcpHostLabel => 'IP naslov';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Vrata';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Vnesite končni naslov in se povežite';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Povezava z $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Potrebna je IP-naslov.';

  @override
  String get tcpErrorPortInvalid => 'Port mora biti med 1 in 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Transport preko protokola TCP ni podprt na tej platformi.';

  @override
  String get tcpErrorTimedOut => 'Povezava TCP je presegla časovno obdobje.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Napaka pri povezavi TCP: $error';
  }

  @override
  String get usbScreenTitle => 'Povežite preko USB';

  @override
  String get usbScreenSubtitle =>
      'Izberite zaznano serijsko napravo in se neposredno povežite z vašo MeshCore napravo.';

  @override
  String get usbScreenStatus => 'Izberite USB naprave';

  @override
  String get usbScreenNote =>
      'USB serijska povezava je aktivna na podprtih napravah Android in na desktop platformah.';

  @override
  String get usbScreenEmptyState =>
      'Niti en USB naprave niso najdeni. Povežite eno in posodobite.';

  @override
  String get usbErrorPermissionDenied =>
      'Dovoljenje za dostop preko USB-ja je bilo zavrnjeno.';

  @override
  String get usbErrorDeviceMissing => 'Izbrani USB napravej je več ne.';

  @override
  String get usbErrorInvalidPort => 'Izberite veljavno USB naprave.';

  @override
  String get usbErrorBusy => 'Že je v teku zahteva za povezavo preko USB.';

  @override
  String get usbErrorNotConnected => 'Ni priklopljenih USB naprave.';

  @override
  String get usbErrorOpenFailed =>
      'Uspešno ni bilo mogo, da se odpre izbran naprave USB.';

  @override
  String get usbErrorConnectFailed =>
      'Niso bilo mogoče uskladiti povezave z izbranim USB napom.';

  @override
  String get usbErrorUnsupported =>
      'USB serijska komunikacija ni podprta na tej platformi.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Tej različici manjka knjižnica za serijska vrata USB, zato naprav USB ni mogoče odpreti. Znova namestite MeshTrax ali prijavite to različico kot pokvarjeno.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Ta brskalnik ne podpira Web Serial. Uporabite Chrome ali Edge prek HTTPS (ali localhost).';

  @override
  String get usbErrorAlreadyActive => 'USB povezava je že aktivirana.';

  @override
  String get usbErrorNoDeviceSelected => 'Ni bilo izbranega USB naprave.';

  @override
  String get usbErrorPortClosed => 'USB povezava ni aktivirana.';

  @override
  String get usbErrorConnectTimedOut =>
      'Vzpostavitve ni bilo mogo. Prosimo, da se prepričate, da ima naprave trenutno nameštan firmware USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Serijska naprava USB';

  @override
  String get usbStatus_notConnected => 'Izberite USB naprave.';

  @override
  String get usbStatus_connecting => 'Povezava z USB napravo...';

  @override
  String get usbStatus_searching => 'Iskanje USB naprav...';

  @override
  String usbConnectionFailed(String error) {
    return 'Napaka pri povezavi preko USB: $error';
  }

  @override
  String get scanner_scanning => 'Skeniram za naprave...';

  @override
  String get scanner_connecting => 'Povezujem se...';

  @override
  String get scanner_disconnecting => 'Odklapljam se...';

  @override
  String get scanner_notConnected => 'Nezavezan';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Povezan s $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Prikaži vse naprave Bluetooth';

  @override
  String get scanner_showMeshCoreOnly => 'Prikaži samo radie MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'Radio se ne odziva. Morda ga je treba seznaniti: odprite nastavitve Bluetooth, dodajte radio in vnesite njegov PIN, nato poskusite znova.';

  @override
  String get scanner_pairingFailed =>
      'Seznanjanje Bluetooth je bilo preklicano ali ni uspelo. Prepričajte se, da z radiem ni povezano nič drugega (na primer vaš telefon), nato poskusite znova in vnesite njegov PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Pošlo je z povezavo: $error';
  }

  @override
  String get scanner_stop => 'Prekliči';

  @override
  String get scanner_scan => 'Skeniraj';

  @override
  String get scanner_scanFromImage => 'Skeniraj iz slike';

  @override
  String get scanner_noQrFoundInImage => 'Na sliki ni veljavne QR kode';

  @override
  String get scanner_bluetoothOff => 'Bluetooth je izklopljen';

  @override
  String get scanner_bluetoothOffMessage =>
      'Prosimo, vklopite Bluetooth, da lahko poiščete naprave.';

  @override
  String get scanner_chromeRequired => 'Zahtevan brskalnik Chrome';

  @override
  String get scanner_chromeRequiredMessage =>
      'Ta spletna aplikacija za podporo Bluetooth zahteva Google Chrome ali brskalnik na osnovi Chromiuma.';

  @override
  String get scanner_enableBluetooth => 'Omogočite Bluetooth';

  @override
  String get device_quickSwitch => 'Hitro preklop';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Pregled stanja';

  @override
  String get healthCheck_subtitle => 'Preverite nastavitve aplikacije in radia';

  @override
  String get healthCheck_running => 'Preverjanje nastavitev…';

  @override
  String get healthCheck_waitingForSync =>
      'Radio se še sinhronizira. Preverjanje se bo začelo, ko bo končano.';

  @override
  String get healthCheck_noRadio =>
      'Noben radio ni povezan, zato njegove nastavitve niso bile preverjene.';

  @override
  String get healthCheck_partial =>
      'Nekaterih nastavitev radia ni bilo mogoče prebrati, zato ti rezultati morda niso ažurni. Čez trenutek preverite znova.';

  @override
  String get healthCheck_allClear => 'Vse je videti v redu.';

  @override
  String get healthCheck_problems => 'Težave';

  @override
  String get healthCheck_suggestions => 'Predlogi';

  @override
  String get healthCheck_tips => 'Nasveti';

  @override
  String healthCheck_passed(int count) {
    return 'Uspešna preverjanja: $count';
  }

  @override
  String get healthCheck_runAgain => 'Preveri znova';

  @override
  String get healthCheck_fix => 'Popravi';

  @override
  String get healthCheck_fixFailed =>
      'Sprememba ni bila uveljavljena. Preverite povezavo z radiem in poskusite znova.';

  @override
  String get healthCheck_openFailed =>
      'Te strani z nastavitvami ni bilo mogoče odpreti. Spremenite to v nastavitvah naprave.';

  @override
  String get healthCheck_hide => 'Ne prikaži več';

  @override
  String healthCheck_showHidden(int count) {
    return 'Prikaži skrite rezultate: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Popravi vse ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Želite izvesti te spremembe?';

  @override
  String get healthCheck_promptTitle => 'Želite zagnati pregled stanja?';

  @override
  String get healthCheck_promptBody =>
      'Oglejte si, kaj bi lahko bolje delovalo v nastavitvah aplikacije in radia, tudi kako prejemati manj obvestil.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Oglejte si, kaj bi lahko bolje delovalo v nastavitvah aplikacije in radia.';

  @override
  String get healthCheck_promptRun => 'Zaženi pregled';

  @override
  String get healthCheck_promptLater => 'Ne zdaj';

  @override
  String get settings_title => 'Nastavitve';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'Način TRAX je vklopljen';

  @override
  String get trax_isOff => 'Način TRAX je izklopljen';

  @override
  String get trax_intro =>
      'Premakne vaš radio na frekvenco skupine. Običajno omrežje mesh vas ne sliši, dokler TRAX ne zapustite.';

  @override
  String get trax_now => 'Zdaj';

  @override
  String get trax_inTrax => 'V načinu TRAX';

  @override
  String get trax_repeatOn => '»Neovadno ponavljanje« vklopljeno';

  @override
  String get trax_savedNote => '»Zapusti TRAX« povrne nastavitve.';

  @override
  String trax_until(String time) {
    return 'Do $time';
  }

  @override
  String get trax_noEnd => 'Konec izleta nastavite v nastavitvah TRAX.';

  @override
  String get trax_tellsNot => 'Skupini ne sporoči.';

  @override
  String get trax_noChannel =>
      'Izberite kanal izleta v nastavitvah TRAX ali izklopite »Sporoči skupini«.';

  @override
  String get trax_trailhead =>
      'Preklopite na izhodišču, ko ima radio položaj GPS.';

  @override
  String get trax_settings => 'Nastavitve TRAX';

  @override
  String get trax_switch => 'Preklopi na TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slišani na TRAX ($count): $names',
      zero: 'Na TRAX še nikogar ni slišati',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Preveri znova';

  @override
  String get trax_noSaved =>
      'V tem telefonu ni shranjenih nastavitev: »Zapusti TRAX« vpraša, na katero prednastavitev se vrniti.';

  @override
  String get trax_leave => 'Zapusti TRAX';

  @override
  String get trax_unsupported =>
      'Vdelana programska oprema tega radia ne more posredovati za druge. Posodobite jo za uporabo načina TRAX.';

  @override
  String get trax_stepTelling => 'Obveščanje skupine…';

  @override
  String get trax_stepSwitching => 'Preklapljanje…';

  @override
  String get trax_stepChecking => 'Pošiljanje preverjanja skupine…';

  @override
  String get trax_stepLeaving => 'Zapuščanje…';

  @override
  String get trax_errorBusy =>
      'Radio je še zaseden. Poskusite znova čez trenutek.';

  @override
  String get trax_errorRefused =>
      'Radio ni sprejel nastavitev. Nič se ni spremenilo.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Ta radio ne more posredovati na $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Sporočilo TRAX ni potrjeno. Skupini sporočite drugače.';

  @override
  String get trax_preset => 'Prednastavitev';

  @override
  String get trax_presetMesh => 'Tista iz omrežja mesh';

  @override
  String get trax_presetLongRange => 'Velik doseg';

  @override
  String get trax_presetLongRangeHint =>
      'Seže malo dlje; sporočila trajajo ~3× dlje.';

  @override
  String get trax_tripChannel => 'Kanal izleta';

  @override
  String get trax_tripChannelHint => 'Samo zasebni kanali';

  @override
  String get trax_none => 'Brez';

  @override
  String get trax_tripEnds => 'Konec izleta';

  @override
  String get trax_notSet => 'Ni nastavljeno';

  @override
  String get trax_tellGroup => 'Sporoči skupini';

  @override
  String get trax_tellGroupHint =>
      'Objavi sporočilo v kanalu izleta; drugi sledijo z enim dotikom.';

  @override
  String get trax_keepTrack => 'Hrani mojo sled';

  @override
  String get trax_keepTrackHint =>
      'Kako daleč nazaj sega vaša črta, pri vas in pri članih izleta. Starejši deli se izbrišejo na vsakem telefonu.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours ur';
  }

  @override
  String get trax_keepTrackWeek => '1 teden';

  @override
  String get trax_icon => 'Vaša ikona';

  @override
  String get trax_iconHint => 'Tako vas na zemljevidu vidijo člani izleta.';

  @override
  String get trax_iconHike => 'Pohod';

  @override
  String get trax_iconVehicle => 'Vozilo';

  @override
  String get trax_iconBoat => 'Čoln';

  @override
  String get trax_iconMotorcycle => 'Motorno kolo';

  @override
  String get trax_iconBicycle => 'Kolo';

  @override
  String get trax_iconAircraft => 'Letalo';

  @override
  String get trax_iconCamp => 'Tabor';

  @override
  String trax_followBody(String name, String time) {
    return '$name je preklopil v način TRAX do $time. Preklopite tudi vi?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Premakne vaš radio na $settings. Običajno omrežje mesh vas ne sliši, dokler TRAX ne zapustite.';
  }

  @override
  String get trax_switchToo => 'Preklopi tudi jaz';

  @override
  String get trax_notNow => 'Ne zdaj';

  @override
  String trax_leaveBody(String name) {
    return '$name zapušča način TRAX. Zapustite tudi vi?';
  }

  @override
  String get trax_leaveToo => 'Zapusti tudi jaz';

  @override
  String get trax_stillOn => 'Še vedno v načinu TRAX. Zapustim?';

  @override
  String get trax_pickPreset => 'Na katero prednastavitev se vrniti?';

  @override
  String get trax_pickPresetHint =>
      'Ta telefon nima shranjenih nastavitev za ta radio: preklopil ga je drug telefon.';

  @override
  String trax_cardOn(String name) {
    return '$name je preklopil v način TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name zapušča način TRAX';
  }

  @override
  String get trax_cardYouOn => 'Preklopili ste v način TRAX';

  @override
  String get trax_cardYouOff => 'Zapustili ste način TRAX';

  @override
  String get trax_youreOn => 'Ste na TRAX';

  @override
  String get trax_ended => 'Končano';

  @override
  String get trax_notificationText =>
      'Običajno omrežje mesh vas ne sliši. Odprite MeshTrax, da zapustite način.';

  @override
  String get trax_endedTitle => 'Vaš izlet se je končal';

  @override
  String get trax_endedText =>
      'Še vedno v načinu TRAX: običajno omrežje mesh vas ne sliši.';

  @override
  String get trip_members => 'Člani izleta';

  @override
  String get trip_pickChannel =>
      'Izberite kanal izleta: kdor tam piše, je član.';

  @override
  String get trip_noPosts => 'Na kanalu izleta še nihče ni pisal.';

  @override
  String get trip_notContact => 'Ni stik na tem radiu';

  @override
  String get trip_canAsk => 'Lahko vpraša vaš radio';

  @override
  String get trip_addMember => 'Dodaj člana';

  @override
  String get trip_askMyRadio => 'Člani lahko vprašajo moj radio';

  @override
  String get trip_askMyRadioHint =>
      'Kje je in njegova baterija. Vklopi GPS. Konča se, ko po izletu zapustite TRAX.';

  @override
  String trip_shareOff(String setting) {
    return '»$setting« je izklopljeno: člani ne morejo vprašati.';
  }

  @override
  String get trip_advertsHint =>
      'V načinu TRAX. Prebere jo lahko vsakdo v dosegu.';

  @override
  String get trip_sosTitle => 'Naj SOS zazvoni tudi v načinu Ne moti?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on od $total na TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: še ni slišati';
  }

  @override
  String trip_asking(String name) {
    return '$name: sprašujem njegov radio…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: ni odgovora';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Vaša lokacija se pošlje izletu vsakih $minutes min.';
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
      'Vdelana programska oprema tega radia ne more poslati vaše lokacije izletu. Posodobite jo.';

  @override
  String get trax_locationsNoChannel =>
      'Za deljenje lokacij izberite kanal izleta v nastavitvah TRAX.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: še brez lokacije';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Posodobite MeshTrax, da vidite $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Posodobite MeshTrax, da vidite nekoga na tem izletu';

  @override
  String get trax_mayBeOld => 'morda je stara';

  @override
  String get trax_askTrack => 'Zahtevaj sled';

  @override
  String trax_trackAsked(String time) {
    return 'Sled zahtevana ob $time';
  }

  @override
  String get trax_group => 'Skupina TRAX';

  @override
  String get trax_tripChannelLocation =>
      'V načinu TRAX se vaša lokacija pošilja v ta kanal.';

  @override
  String get map_lastHeard => 'Nazadnje slišan';

  @override
  String get map_fromYou => 'Od vas';

  @override
  String get map_heading => 'Smer';

  @override
  String get map_speed => 'Hitrost';

  @override
  String get map_notMoving => 'Miruje';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'od $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Miruje $minutes min';
  }

  @override
  String get map_elevation => 'Nadmorska višina';

  @override
  String get map_radioBattery => 'Baterija radia';

  @override
  String get settings_deviceInfo => 'Informacije o napravei';

  @override
  String get settings_appSettings => 'Nastavitve aplikacije';

  @override
  String get settings_appSettingsSubtitle =>
      'Obveščanja, sporoščanje in zemljevidi.';

  @override
  String get settings_nodeSettings => 'Nastavitev časa';

  @override
  String get settings_nodeName => 'Ime node-a';

  @override
  String get settings_nodeNameNotSet => 'Ni nastavljeno';

  @override
  String get settings_nodeNameHint => 'Vnesite ime node-a';

  @override
  String get settings_nodeNameUpdated => 'Ime posodobljeno';

  @override
  String get blePin_title => 'PIN za Bluetooth';

  @override
  String get blePin_default => 'Privzeti PIN radia';

  @override
  String get blePin_defaultSubtitle =>
      'Naključen na njegovem zaslonu ali 123456, če zaslona nima';

  @override
  String get blePin_fixed => 'Stalni PIN';

  @override
  String get blePin_hint => '6 števk';

  @override
  String get blePin_noLeadingZero => 'Ne sme se začeti z 0';

  @override
  String get blePin_rebootNote => 'Radio ga uporabi po ponovnem zagonu.';

  @override
  String get blePin_saved =>
      'PIN je shranjen. Radio ga uporabi po ponovnem zagonu.';

  @override
  String get blePin_failed => 'PIN-a ni bilo mogoče shraniti';

  @override
  String get bleName_title => 'Ime za Bluetooth';

  @override
  String get bleName_label => 'Ime';

  @override
  String get bleName_help =>
      'Ime, ki ga ta radio pokaže, ko ga iščete prek Bluetootha. Pustite prazno, če naj radio uporablja svoje privzeto ime. Radio ga uporabi po ponovnem zagonu. Radio z lastnim imenom se pri iskanju prikaže samo z vklopljenim gumbom za filter.';

  @override
  String get bleName_badChars => 'Ime ne sme vsebovati [ ] \\ : , ? ali *';

  @override
  String get bleName_tooLong => 'To ime je predolgo';

  @override
  String get bleName_saved =>
      'Ime je shranjeno. Radio ga uporabi po ponovnem zagonu.';

  @override
  String get bleName_failed => 'Radio ni sprejel imena';

  @override
  String get buzzer_title => 'Brenčač';

  @override
  String get buzzer_subtitle =>
      'Radio zapiska ob sporočilu, dokler nanj ni povezana nobena aplikacija';

  @override
  String get buzzer_failed => 'Radio ni spremenil nastavitve brenčača';

  @override
  String get settings_radioSettings => 'Nastavitve radija';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frekvenca, moč, razširitveni faktor';

  @override
  String get settings_traxSettingsSubtitle =>
      'Prednastavitev zunaj omrežja, kanal in konec izleta';

  @override
  String get settings_radioSettingsUpdated => 'Radio nastavitve posodobljene';

  @override
  String get settings_location => 'Lokacija';

  @override
  String get settings_locationSubtitle => 'GPS koordinate';

  @override
  String get settings_locationUpdated => 'Lokacija posodobljena';

  @override
  String get settings_locationBothRequired => 'Vnesite širino in dolžino.';

  @override
  String get settings_locationInvalid =>
      'Neveljavna zemeljska širina ali dolžina.';

  @override
  String get settings_locationGPSEnable => 'Omogoči GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Omogoči samodejno posodabljanje lokacije z GPS-jem.';

  @override
  String get settings_latitude => 'Širina';

  @override
  String get settings_longitude => 'Dolžina';

  @override
  String get settings_contactSettings => 'Nastavitve stika';

  @override
  String get settings_contactSettingsSubtitle =>
      'Nastavitve za dodajanje stikov.';

  @override
  String get settings_privacyMode => 'Zasebnost';

  @override
  String get settings_privacyModeSubtitle => 'Skrita imena/lokacije v oglasih';

  @override
  String get settings_privacyModeToggle =>
      'Omogoči način zasebnosti, da skrijemo tvoje ime in lokacijo v oglasih.';

  @override
  String get settings_privacyModeEnabled => 'Privatni način je omogočen.';

  @override
  String get settings_privacyModeDisabled => 'Privatni način je onemogočen.';

  @override
  String get settings_privacy => 'Nastavitve zasebnosti';

  @override
  String get settings_privacySubtitle =>
      'Kontrolirajte, katere informacije so deljene.';

  @override
  String get settings_privacySettingsDescription =>
      'Izberite, katere informacije vaš naprava deli z drugimi.';

  @override
  String get settings_denyAll => 'Zavrniti vse';

  @override
  String get settings_allowByContact => 'Dovoli po kontaktnih zastavah';

  @override
  String get settings_allowAll => 'Dovoli vse';

  @override
  String get settings_telemetryBaseMode => 'Osnovni način telemetrije';

  @override
  String get settings_telemetryLocationMode => 'Način delovanja telemetrije';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Način delovanja okolja telemetrije';

  @override
  String get settings_advertLocation => 'Lokacija oglasa';

  @override
  String get settings_advertLocationSubtitle => 'Vključi lokacijo v oglas.';

  @override
  String get settings_telemetryModeUpdated => 'Način telemetrije posodobljen';

  @override
  String get settings_actions => 'Akcije';

  @override
  String get settings_sendAdvertisement => 'Pošlji Oglas';

  @override
  String get settings_sendAdvertisementSubtitle =>
      'Trenutna prisotnost v oddajah';

  @override
  String get settings_advertisementSent => 'Oglas poslan';

  @override
  String get settings_syncTime => 'Nastavi uro';

  @override
  String get settings_syncTimeSubtitle => 'Nastavi uro naprave na čas telefona';

  @override
  String get settings_timeSynchronized => 'Ura sinhronizirana';

  @override
  String get settings_refreshContacts => 'Ponovno obišči kontakte';

  @override
  String get settings_refreshContactsSubtitle =>
      'Ponovno naloži seznam stikov v napravi';

  @override
  String get settings_rebootDevice => 'Ponovni zagon naprave';

  @override
  String get settings_rebootDeviceSubtitle => 'Ponovno zaženi MeshCore napravo';

  @override
  String get settings_rebootDeviceConfirm =>
      'Ste prepričani, da želite ponovno zagnati napravo? Povezava bo prekinjena.';

  @override
  String get settings_debug => 'Debug';

  @override
  String get settings_bleDebugLog => 'BLE debug log (razhroščevanje)';

  @override
  String get settings_bleDebugLogSubtitle =>
      'BLE ukazi, odgovori in surovi podatki';

  @override
  String get settings_appDebugLog => 'Logi aplikacije';

  @override
  String get settings_appDebugLogSubtitle => 'Debug sporočila aplikacije';

  @override
  String get settings_exportDatabase => 'Izvozi bazo sporočil';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Kopija vseh klepetov in stikov za odpravljanje napak. Hranite jo zasebno.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Baza shranjena v: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Izvoz ni uspel: $error';
  }

  @override
  String get settings_about => 'Oglejte si';

  @override
  String get remoteBench_pill => 'Oddaljeno testiranje';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'Odprtokodni projekt MeshCore 2024';

  @override
  String get settings_aboutDescription =>
      'Odprtokodni Flutter klient za naprave za LoRa omrežje MeshCore.';

  @override
  String get settings_reportBug => 'Prijavi napako';

  @override
  String get settings_reportBugSubtitle => 'Odpre prijavo napake na GitHubu';

  @override
  String get settings_infoName => 'Ime';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Baterija';

  @override
  String get settings_infoPublicKey => 'Javni ključ';

  @override
  String get settings_infoContactsCount => 'Število stikov';

  @override
  String get settings_infoChannelCount => 'Število kanalov';

  @override
  String get settings_presets => 'Prednastavitve';

  @override
  String get settings_presetSaveAs => 'Shrani kot prednastavitev';

  @override
  String get settings_presetName => 'Ime';

  @override
  String get settings_presetNameTaken =>
      'Prednastavitev s tem imenom že obstaja';

  @override
  String get settings_presetDelete => 'Izbriši prednastavitev';

  @override
  String get settings_frequency => 'Frekvenca (MHz)';

  @override
  String get settings_frequencyHelper => '300,00 - 2500,00';

  @override
  String get settings_frequencyInvalid => 'Neveljavna frekvenca (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Pasovna širina';

  @override
  String get settings_spreadingFactor => 'Razširitveni faktor';

  @override
  String get settings_codingRate => 'Programska hitrost';

  @override
  String get settings_txPower => 'TX Moč (dBm)';

  @override
  String get settings_txPowerInvalid => 'Neveljavna TX moč';

  @override
  String get settings_clientRepeat => 'Neovadno ponavljanje';

  @override
  String get settings_clientRepeatSubtitle =>
      'Omogočite temu naprave, da ponavlja paketne sporočila za druge.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Za ponovni prenos na brezžični način so potrebne frekvence 433, 869 ali 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Napaka: $message';
  }

  @override
  String get appSettings_title => 'Nastavitve aplikacije';

  @override
  String get appSettings_appearance => 'Prikaži';

  @override
  String get appSettings_theme => 'Tema';

  @override
  String get appSettings_themeSystem => 'Sistemska tema';

  @override
  String get appSettings_themeLight => 'Svetlo';

  @override
  String get appSettings_themeDark => 'Temno';

  @override
  String get appSettings_language => 'Jezik';

  @override
  String get appSettings_languageSystem => 'Sistemska privzeta vrednost';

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
  String get appSettings_languageRu => 'Ruščina';

  @override
  String get appSettings_languageUk => 'Ukrajinsko';

  @override
  String get appSettings_enableMessageTracing => 'Omogoči sledenje sporočilom';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Prikaži podrobne metapodatke o usmerjanju in časovnem usklajevanju sporočil';

  @override
  String get appSettings_senderNameColors => 'Barvna imena pošiljateljev';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Vsak pošiljatelj v kanalu dobi svojo barvo imena. Izklopljeno pomeni barvo teme za vse.';

  @override
  String get appSettings_mutedCount =>
      'Število neprebranih pri utišanih klepetih';

  @override
  String get colorName_red => 'Rdeča';

  @override
  String get colorName_grey => 'Siva';

  @override
  String get colorName_blue => 'Modra';

  @override
  String get colorName_teal => 'Modrozelena';

  @override
  String get colorName_green => 'Zelena';

  @override
  String get colorName_amber => 'Jantarna';

  @override
  String get colorName_orange => 'Oranžna';

  @override
  String get colorName_pink => 'Rožnata';

  @override
  String get colorName_purple => 'Vijolična';

  @override
  String get colorName_indigo => 'Indigo';

  @override
  String get colorName_brown => 'Rjava';

  @override
  String get appSettings_showTextFormatting => 'Prikaži oblikovanje besedila';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown v sporočilih: **krepko**, *ležeče*, ||spojlerji||, naslovi, seznami in povezave. Druge aplikacije MeshCore prikažejo surove znake.';

  @override
  String get appSettings_notifications => 'Obvestila';

  @override
  String get appSettings_enableNotifications => 'Omogoči obvestila';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Prejmite obvestila o sporočilih in oglasih';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Odobritev obvestila zavrnjena';

  @override
  String get appSettings_notificationsEnabled => 'Obvestila omogočena';

  @override
  String get appSettings_notificationsDisabled => 'Obvestila so izklopljena';

  @override
  String get appSettings_messageNotifications => 'Obvestila';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Pokaži obvestilo ob prejemu novih sporočil.';

  @override
  String get appSettings_channelMessageNotifications =>
      'Obvestila o sporočilih kanala';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Pokaži obvestilo ob prejemanju sporočil kanala';

  @override
  String get appSettings_advertisementNotifications => 'Opozorila o oglasih';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Pokaži obvestilo, ko so najdene nove naprave.';

  @override
  String get appSettings_messaging => 'Komuniciranje';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Največ poskusov neposrednega sporočila';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Število poskusov pošiljanja, preden je neposredno sporočilo ali objava v sobi označena kot neuspela. Prvi poskusi gredo po znanih poteh, ostali poplavno.';

  @override
  String get appSettings_messageWaitLimit => 'Čakanje na ponovitelj';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Kako dolgo neposredno sporočilo čaka na ponovitelj, ki sliši vaš radio, preden ne uspe.';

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
      'Največ ponovitev sporočil v kanalu';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Ponavlja tolikokrat, dokler ne sliši vsaj ene ponovitve';

  @override
  String get appSettings_heardCheck => 'Preverjaj pošiljanje pri opazovalcih';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Pred ponovnim pošiljanjem sporočila v kanal vpraša strežnik opazovalcev, ali je bilo slišano';

  @override
  String get appSettings_heardServer => 'Strežnik opazovalcev';

  @override
  String get appSettings_heardServerNotSet => 'Ni nastavljeno';

  @override
  String get appSettings_heardServerAbout =>
      'Opazovalci so radijske postaje, ki strežniku sporočajo, kaj slišijo. MeshTrax temu strežniku pošlje prstni odtis vsakega sporočila, ki ga pošljete v kanal, nikoli njegovega besedila. Strežnik vidi vaš internetni naslov in čas pošiljanja.';

  @override
  String get appSettings_heardServerOther => 'Drug naslov';

  @override
  String get appSettings_heardServerAddress => 'Naslov strežnika';

  @override
  String get appSettings_heardServerChecking => 'Preverjanje strežnika…';

  @override
  String get appSettings_heardServerNoAnswer => 'Ni odgovora s tega naslova';

  @override
  String get appSettings_heardServerSaveAnyway => 'Vseeno shrani';

  @override
  String get appSettings_heardServerAnswered => 'Strežnik je odgovoril';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Strežnik opazovalcev je spremenjen';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Strežnik opazovalcev za severno Kalifornijo se je preselil na $server. MeshTrax zdaj tam preverja vaša pošiljanja. Nič drugega se ne spremeni.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slišalo $count opazovalcev',
      few: 'Slišali $count opazovalci',
      two: 'Slišala $count opazovalca',
      one: 'Slišal $count opazovalec',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'neposredno';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'prek $count repetitorjev',
      few: 'prek $count repetitorjev',
      two: 'prek $count repetitorjev',
      one: 'prek $count repetitorja',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Baterija';

  @override
  String get appSettings_batteryChemistry => 'Kemija baterije';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Nastavitev za napravo ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Za izbiro se poveži z napravo';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6–3,65 V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_mapDisplay => 'Prikaz zemljevida';

  @override
  String get appSettings_showRepeaters => 'Prikaži repetitorje';

  @override
  String get appSettings_showRepeatersSubtitle => 'Prikaži repetitorje na mapi';

  @override
  String get appSettings_showChatNodes => 'Prikaži naprave za klepet';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Prikaži naprave na zemljevidu';

  @override
  String get appSettings_showOtherNodes => 'Pokaži druge naprave';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Pokaži druge vrste naprav na zemljevidu.';

  @override
  String get appSettings_timeFilter => 'Filter po času';

  @override
  String get appSettings_timeFilterShowAll => 'Pokaži vse naprave';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Pokaži naprave v zadnjih $hours urah';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filter časa na zemljevidu';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Pokaži naprave odkrite v:';

  @override
  String get appSettings_allTime => 'Brez omejitev';

  @override
  String get appSettings_lastHour => 'V zadnji uri';

  @override
  String get appSettings_last6Hours => 'Zadnjih 6 ur';

  @override
  String get appSettings_last24Hours => 'Zadnjih 24 ur';

  @override
  String get appSettings_lastWeek => 'Prejšnji teden';

  @override
  String get appSettings_unitsTitle => 'Enote';

  @override
  String get appSettings_unitsMetric => 'Metrična (m/km)';

  @override
  String get appSettings_unitsImperial => 'Imperialno (ft / mi)';

  @override
  String get appSettings_debugCard => 'Razhroščevanje';

  @override
  String get appSettings_appDebugLogging => 'Programski dnevnik';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Dnevnik debug sporočil za odpravljanje težav';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Beleženje napak v aplikaciji omogočeno';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Beleženje napak v aplikacije onemogočeno.';

  @override
  String get appSettings_incrementalContactSync =>
      'Postopna sinhronizacija stikov';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Ob ponovni povezavi od radia zahtevaj samo stike, spremenjene od zadnjič';

  @override
  String get contacts_title => 'Stiki';

  @override
  String get contacts_noContacts => 'Ni stikov.';

  @override
  String get contacts_shareMyQrCode => 'Deli mojo QR kodo';

  @override
  String get contacts_shareQrCodeDesc =>
      'Naj jo drugi skenirajo in vas dodajo kot stik';

  @override
  String get contacts_contactsWillAppear =>
      'Stiki se bodo prikazali, ko se naprave oglasijo.';

  @override
  String get contacts_unread => 'Neprebrano';

  @override
  String get contacts_searchContactsNoNumber => 'Iskanje stikov...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Iskanje stikov...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Iskanje $number$str priljubljenih...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Išči $number$str uporabnikov...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Išči $number$str ponavljalnike...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Išči $number$str strežnikov sob...';
  }

  @override
  String get contacts_noUnreadContacts => 'Ne prebrani stiki.';

  @override
  String get contacts_noContactsFound => 'Stiki niso najdeni.';

  @override
  String get contacts_deleteContact => 'Izbriši stik';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Ali res želite izbrisati $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Stik $contactName izbrisan.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Brisanje $contactName ni uspelo.';
  }

  @override
  String get contacts_noMatchingContacts => 'Noben stik ne ustreza filtru.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Izbrišem $contactName iz stikov?';
  }

  @override
  String get contacts_manageRepeater => 'Upravljaj Ponovitve';

  @override
  String get contacts_manageRoom => 'Upravljajte strežnik sobe';

  @override
  String get contacts_roomLogin => 'Prijava v sobo';

  @override
  String get contacts_openChat => 'Odpri klepet';

  @override
  String get contacts_editGroup => 'Uredi skupino';

  @override
  String get contacts_deleteGroup => 'Izbriši skupino';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Izbriši $groupName?';
  }

  @override
  String get contacts_newGroup => 'Nova skupina';

  @override
  String get contacts_groupName => 'Ime skupine';

  @override
  String get contacts_groupNameRequired => 'Ime skupine je obvezno.';

  @override
  String get contacts_groupNameReserved => 'To ime skupine je rezervirano';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Skupina \"$name\" že obstaja';
  }

  @override
  String get contacts_filterContacts => 'Filtriraj stik\\,...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Noben stik ne ustreza vašemu kriteriju.';

  @override
  String get contacts_noMembers => 'Ni članov.';

  @override
  String get contacts_lastSeenNow => 'Nazadnje viden zdaj';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Zadnjič viden pred $minutes minutami';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Zadnjič viden pred 1 uro.';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Zadnjič viden pred $hours urami';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Zadnjič viden pred 1 dnem';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Zadnjič viden pred $days dnem';
  }

  @override
  String get contact_info => 'Kontaktni podatki';

  @override
  String get contact_settings => 'Nastavitve stika';

  @override
  String get contact_telemetry => 'Telemetrija';

  @override
  String radioAsk_title(String name) {
    return 'Vprašaj radio $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Deluje tudi z izklopljenim telefonom';

  @override
  String get radioAsk_waiting => 'Čaka na drugo vprašanje';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Sprašuje… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Znova preverja… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Znova preveri ob $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Radio $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Ni GPS-položaja';

  @override
  String get radioAsk_noFix => 'Morda je star: ni GPS-signala';

  @override
  String get radioAsk_unchanged => 'Morda je star: brez spremembe v 1 min';

  @override
  String get radioAsk_notChecked => 'Drugo vprašanje ni uspelo';

  @override
  String get radioAsk_noAnswer => 'Ni odgovora';

  @override
  String get radioAsk_showOnMap => 'Pokaži na zemljevidu';

  @override
  String get radioAsk_askAgain => 'Vprašaj znova';

  @override
  String get radioAsk_trackAsked =>
      'Za sled je bil vprašan tudi telefon te osebe; prikaže se na zemljevidu.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Radio $name · $time';
  }

  @override
  String get contact_nickname => 'Vzdevek';

  @override
  String get contact_fullName => 'Polno ime';

  @override
  String get contact_note => 'Opomba';

  @override
  String get contact_nameAndNoteHint =>
      'Ostane na tej napravi in v varnostnih kopijah radia. Nikoli se ne pošlje.';

  @override
  String get contact_lastSeen => 'Zadnjič videno';

  @override
  String get contact_clearChat => 'Počisti klepet';

  @override
  String get contact_teleBase => 'Baza telemetrije';

  @override
  String get contact_teleBaseSubtitle =>
      'Dovoli deljenje stanja baterije in osnovne telemetrije';

  @override
  String get contact_teleLoc => 'Lokacija telemetrije';

  @override
  String get contact_teleLocSubtitle => 'Dovoli deljenje podatkov o lokaciji';

  @override
  String get contact_teleEnv => 'Okolje telemetrije';

  @override
  String get contact_teleEnvSubtitle =>
      'Dovoli deljenje podatkov okoljskih senzorjev';

  @override
  String get contacts_publicKey => 'Javni ključ';

  @override
  String get channels_title => 'Kanali';

  @override
  String get channels_noChannelsConfigured => 'Kanali še niso konfigurirani';

  @override
  String get channels_addPublicChannel => 'Dodaj javni kanal';

  @override
  String get channels_searchChannels => 'Poišči kanale...';

  @override
  String get channels_noChannelsFound => 'Ne najdem kanalov.';

  @override
  String channels_channelIndex(int index) {
    return 'Kanal $index';
  }

  @override
  String get channels_hashtagChannel => 'Hashtag kanal';

  @override
  String get channels_public => 'Javni';

  @override
  String get channels_private => 'Zasebni';

  @override
  String get channels_publicChannel => 'Javni kanal';

  @override
  String get channels_privateChannel => 'Zasebni kanal';

  @override
  String get channels_editChannel => 'Uredi kanal';

  @override
  String get channels_shareChannel => 'Deli kanal';

  @override
  String get channels_shareChannelInstructions =>
      'Skenirajte QR kodo za dodajanje kanala.';

  @override
  String get channels_secretKey => 'Skrivni ključ';

  @override
  String get channels_meshcoreUri => 'URI MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Opozorilo: Kdor skenira to QR kodo, bo imel dostop do tega kanala.';

  @override
  String get channels_muteChannel => 'Utišaj kanal';

  @override
  String get channels_unmuteChannel => 'Vklopi obvestila kanala';

  @override
  String get channels_deleteChannel => 'Pošlji kanal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Izbrišem \"$name\" in vsa njegova sporočila? To se ne da povrniti.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Kanala $name ni bilo mogoče izbrisati';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Kanal \"$name\" izbrisan.';
  }

  @override
  String get channels_addChannel => 'Dodaj Kanal';

  @override
  String get channels_channelIndexLabel => 'Indeks kanala';

  @override
  String get channels_channelName => 'Ime kanala';

  @override
  String get channels_usePublicChannel => 'Uporabi javni kanal';

  @override
  String get channels_standardPublicPsk => 'Standardni javni PSK';

  @override
  String get channels_generateRandomPsk => 'Generiraj naključni PSK';

  @override
  String get channels_addChannelConfirmation => 'Ali želite dodati ta kanal?';

  @override
  String get channels_noAvailableChannelSlots => 'Ni prostih mest za kanale.';

  @override
  String get appSettings_mentionNotifications => 'Obvestila o omembah';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Ko vas kdo omeni ali vam odgovori — tudi v utišanih kanalih';

  @override
  String notification_mentionIn(String channelName) {
    return 'Omemba v $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Kanal \"$name\" dodan';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Uredi Kanal $index';
  }

  @override
  String get channels_smazCompression => 'Kompresija SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Kanal $name je bil posodobljen';
  }

  @override
  String get channels_sortBy => 'Sortiraj po';

  @override
  String get channels_sortManual => 'Ročno';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Najnovejše sporočilo';

  @override
  String get channels_sortUnread => 'Nerešeno';

  @override
  String get channels_createPrivateChannel => 'Ustvari zasebno kanal.';

  @override
  String get channels_createPrivateChannelDesc =>
      'Varno zaklenjeno s skrivnim ključem.';

  @override
  String get channels_joinPublicChannel => 'Pridružite se javnemu kanalu';

  @override
  String get channels_joinPublicChannelDesc =>
      'Kdor karkoli je, lahko se pridruži tej skupini.';

  @override
  String get channels_scanQrCode => 'Skeniraj QR kodo';

  @override
  String get channels_scanQrCodeComingSoon => 'Prihajajoča';

  @override
  String get channels_keepCapitals => 'Ohrani velike črke';

  @override
  String get chat_noMessages => 'Še ni sporočil.';

  @override
  String get chat_sendMessage => 'Pošlji sporočilo';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Pošlji sporočilo $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Pošlji sporočilo za začetek.';

  @override
  String get chat_originalMessageNotFound =>
      'Opozorilo: Sporočilo ni bilo najdeno';

  @override
  String chat_replyingTo(String name) {
    return 'Odgovarjanje $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Odpošlji odgovor $name';
  }

  @override
  String get chat_location => 'Lokacija';

  @override
  String get common_copiedToClipboard => 'Kopirano v odložišče';

  @override
  String get common_copyToClipboard => 'Kopiraj v odložišče';

  @override
  String get chat_typeMessage => 'Vnesi sporočilo...';

  @override
  String get chat_searchMessages => 'Iskanje sporočil';

  @override
  String get chat_searchNoMatches => 'Ni zadetkov';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Pošiljanje sporočila je onemogočeno, saj je preveliko (maksimalno $maxBytes byte-ov).';
  }

  @override
  String get chat_messageCopied => 'Sporočilo poslano';

  @override
  String get chat_copyPath => 'Kopiraj pot';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skokov',
      few: '$count skoki',
      two: '$count skoka',
      one: '$count skok',
    );
    return '$sender → meni, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pot kopirana ($count skokov)',
      few: 'Pot kopirana ($count skoki)',
      two: 'Pot kopirana ($count skoka)',
      one: 'Pot kopirana ($count skok)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Izberi besedilo';

  @override
  String get chat_messageDeleted => 'Sporočilo izbrisano';

  @override
  String get chat_sendGif => 'Pošlji GIF';

  @override
  String get chat_reply => 'Odgovori';

  @override
  String get chat_newMessages => 'NOVA SPOROČILA';

  @override
  String get chat_addReaction => 'Dodaj reakcijo';

  @override
  String get chat_mention => 'Omeni';

  @override
  String get dmChannel_menuLabel => 'Zasebno sporočilo';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Zasebno sporočilo za $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Preverite ključ in čas, ko je bil nazadnje viden — imena niso edinstvena.';

  @override
  String get dmChannel_warningTitle => 'Je to res ta oseba?';

  @override
  String get dmChannel_warningBody =>
      'Imena v kanalih si vsak izbere sam in jih lahko kdorkoli posnema. Pri čemer koli občutljivem najprej po drugi poti preverite javni ključ tega stika.';

  @override
  String get dmChannel_dontShowAgain => 'Ne prikaži več';

  @override
  String get batterySleep_title => 'Naj MeshTrax deluje';

  @override
  String get batterySleep_bodySamsung =>
      'Telefoni Samsung uspavajo aplikacije, da varčujejo z baterijo, kar prekine povezavo z vašim radiem. Odprite Nastavitve → Aplikacije → MeshTrax → Baterija in izberite Neomejeno. Preverite tudi Baterija → Omejitve uporabe v ozadju in se prepričajte, da MeshTrax ni na seznamu Aplikacije v mirovanju ali Aplikacije v globokem mirovanju.';

  @override
  String get batterySleep_bodyGeneric =>
      'Telefon lahko MeshTrax v ozadju ustavi, da varčuje z baterijo, kar prekine povezavo z vašim radiem. Odprite nastavitve baterije in za MeshTrax nastavite Neomejeno (ali Brez omejitev). Na nekaterih telefonih morate za MeshTrax vklopiti tudi Samodejni zagon.';

  @override
  String get batterySleep_openSettings => 'Odpri nastavitve';

  @override
  String get batterySleep_notNow => 'Ne zdaj';

  @override
  String get batterySleep_settingsTile => 'Naj MeshTrax deluje v ozadju';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Preprečite, da bi varčevanje z baterijo uspavalo MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Zasebnega sporočila za $name še ni mogoče poslati';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Ključa te osebe še nimate, ona pa za odgovor potrebuje vašega — ključi potujejo samo v oglasih. \"Pošlji moj oglas\" odda vašega kar od tu. \"Vprašaj v kanalu\" v polje za sporočilo napiše prošnjo, ki jo nato pošljete.';

  @override
  String get dmChannel_askInChannel => 'Vprašaj v kanalu';

  @override
  String get dmChannel_sendMyAdvert => 'Pošlji moj oglas';

  @override
  String get dmChannel_askText =>
      'prosim, pošlji oglas, da ti lahko pišem zasebno';

  @override
  String get dmChannel_watching =>
      'Čakam na oglas te osebe — ko prispe, boste tukaj dobili vprašanje.';

  @override
  String dmChannel_advertHeard(String name) {
    return 'Stik $name je zdaj dosegljiv';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Raven povečave';

  @override
  String get common_reset => 'Ponastavi';

  @override
  String get chat_reactionsTitle => 'Odzivi';

  @override
  String get chat_reactionUnknownSender => 'Neznan';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender: odziv na sporočilo, ki ga ni v tem klepetu';
  }

  @override
  String get chat_me => 'jaz';

  @override
  String get emojiCategorySmileys => 'Emoji';

  @override
  String get emojiCategoryGestures => 'Gestikulacije';

  @override
  String get emojiCategoryHearts => 'Srce';

  @override
  String get emojiCategoryObjects => 'Predmeti';

  @override
  String get gifPicker_title => 'Izberi GIF';

  @override
  String get gifPicker_searchHint => 'Išči GIF-e...';

  @override
  String get gifPicker_poweredBy => 'Napredno z GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Ne najdem GIF-ov.';

  @override
  String get gifPicker_failedLoad => 'Neuspešno nalaganje GIF-a';

  @override
  String get gifPicker_failedSearch => 'Iskanje neuspešno.';

  @override
  String get gifPicker_noInternet => 'Ni internetne povezave';

  @override
  String get debugLog_appTitle => 'Log zapiske aplikacije';

  @override
  String get debugLog_bleTitle => 'Log zapis BLE';

  @override
  String get debugLog_copyLog => 'Kopiraj dnevnik';

  @override
  String get debugLog_saveLog => 'Shrani dnevnik v datoteko';

  @override
  String get debugLog_saved => 'Dnevnik shranjen';

  @override
  String get debugLog_saveCancelled => 'Shranjevanje preklicano';

  @override
  String get debugLog_filterAll => 'Vse';

  @override
  String get debugLog_filterWarnings => 'Opozorila';

  @override
  String get debugLog_filterErrors => 'Napake';

  @override
  String get debugLog_clearLog => 'Briši log';

  @override
  String get debugLog_copied => 'Beležka kopirana.';

  @override
  String get debugLog_bleCopied => 'Kopirana beležka iz BLE';

  @override
  String get debugLog_noEntries => 'Ni ustvarjenih debug zapisov.';

  @override
  String get debugLog_enableInSettings =>
      'Omogoči beleženje napak v nastavitvah aplikacije';

  @override
  String get debugLog_frames => 'Okvirji';

  @override
  String get debugLog_rawLogRx => 'Svež Log-RX';

  @override
  String get debugLog_noBleActivity => 'Ni BLE aktivnosti.';

  @override
  String debugFrame_length(int count) {
    return 'Izhodni rob: $count bajtov';
  }

  @override
  String debugFrame_command(String value) {
    return 'Navodilo: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Obvestilo:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destinirano Ključno Besedilo: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Časovnik: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Ploki: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Tip besedila: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Ukaz CLI';

  @override
  String get debugFrame_textTypePlain => 'Preprosto';

  @override
  String debugFrame_text(String text) {
    return '- Tekst: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex Dump:';

  @override
  String get chat_hopSingular => 'skok';

  @override
  String get chat_hopPlural => 'skokov';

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
  String get chat_setCustomPath => 'Nastavi Prilozeno Pot';

  @override
  String get chat_fullPath => 'Polna pot';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Podrobnosti poti zaenkrat niso na voljo. Poskusite poslati sporočilo za osvežitev.';

  @override
  String get chat_type => 'Vnesite';

  @override
  String get chat_path => 'Pot';

  @override
  String get chat_publicKey => 'Ključ javnega tipa';

  @override
  String get chat_compressOutgoingMessages => 'Stisnite izhodne sporočila';

  @override
  String get chat_floodForced => 'Porolni (nasilje).';

  @override
  String get chat_directForced => 'Nezglašen (nasilje)';

  @override
  String chat_hopsForced(int count) {
    return '$count skoki (nasilje)';
  }

  @override
  String get chat_floodAuto => 'Preplavljenje (avtomatizirano)';

  @override
  String get chat_direct => 'Neposredni';

  @override
  String get chat_poiShared => 'Deljeno točke MN';

  @override
  String chat_unread(int count) {
    return 'Nerešeno: $count';
  }

  @override
  String get chat_openLink => 'Odpreti povezavo?';

  @override
  String get chat_openLinkConfirmation =>
      'Ali želite odpreti to povezavo v brskalniku?';

  @override
  String get chat_open => 'Odpri';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Povezave ni bilo mogoče odpreti: $url';
  }

  @override
  String get chat_invalidLink => 'Neveljavna oblika povezave';

  @override
  String get map_noNodesWithLocation =>
      'Nihče od notranjih elementov nima podatkov o lokaciji.';

  @override
  String get map_nodesNeedGps =>
      'Na zemljevidu so prikazane le naprave, ki delijo GPS';

  @override
  String map_nodesCount(int count) {
    return 'Omize: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Žigovi: $count';
  }

  @override
  String get map_chat => 'Čistemar';

  @override
  String get map_repeater => 'Ponovitelj';

  @override
  String get map_room => 'Soba';

  @override
  String get map_sensor => 'Senzor';

  @override
  String get map_pinDm => 'Zavežite (DM)';

  @override
  String get map_pinPrivate => 'Zasebno označit';

  @override
  String get map_pinPublic => 'Oznaka (javna)';

  @override
  String get map_lastSeen => 'Zadnjič Zazet';

  @override
  String get map_disconnectConfirm =>
      'Ste prepričani, da želite se odklopiti s tega naprave?';

  @override
  String get map_from => 'Od';

  @override
  String get map_source => 'Vir';

  @override
  String get map_flags => 'Zapestnice';

  @override
  String get map_shareMarkerHere => 'Delite točke tukaj.';

  @override
  String get map_lastKnown => 'Zadnji znani';

  @override
  String map_lastKnownAt(String time) {
    return 'Zadnji znani · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Začetek: vaš zadnji znani položaj, morda je star';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Začetek: vaš zadnji znani položaj ($time), morda je star';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Začetek: kjer ste bili ob $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Začne se $distance od začetne točke, zunaj kartiranih poti';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax ne ve za zapore, odnesene ceste ali katere ceste zahtevajo 4x4. Pred odhodom preverite trenutne razmere.';

  @override
  String route_dataDate(String date) {
    return 'Podatki zemljevida z dne $date';
  }

  @override
  String get gps_lastKnown => 'Vaš zadnji znani položaj, morda je star';

  @override
  String gps_lastKnownAt(String time) {
    return 'Vaš zadnji znani položaj ($time), morda je star';
  }

  @override
  String get map_setAsMyLocation => 'Nastavite to kot mojo lokacijo';

  @override
  String get map_pinLabel => 'Oznaka za pritrditev';

  @override
  String get map_label => 'Oznaka';

  @override
  String get map_pointOfInterest => 'Točka zanimivosti';

  @override
  String get map_sendToContact => 'Pošlji v kontakt';

  @override
  String get map_sendToChannel => 'Pošlji v kanal';

  @override
  String get map_noChannelsAvailable => 'Nihče kanalov na voljo.';

  @override
  String get map_publicLocationShare => 'Deljenje javne lokacije';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Deliti lokacijo v $channelLabel? Kanal je javen: vidi jo lahko vsak.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Povežite se z napravo za deljenje oznak.';

  @override
  String get map_filterNodes => 'Filtirirajte člene';

  @override
  String get map_chatNodes => 'Čuti zvezde';

  @override
  String get map_repeaters => 'Ponovljalniki';

  @override
  String get map_otherNodes => 'Druge vozlišča';

  @override
  String get map_showOverlaps => 'Prekrivanje ključa ponovnega predvajanja';

  @override
  String get map_keyPrefix => 'Predpona ključa';

  @override
  String get map_filterByKeyPrefix => 'Filtri po predpomniku ključa';

  @override
  String get map_publicKeyPrefix => 'Predifika javnega ključa';

  @override
  String get map_showDiscoveryContacts => 'Prikaži odkritja kontaktov';

  @override
  String get map_guessedLocation => 'Predpostavljena lokacija';

  @override
  String get map_whichOne => 'Kateri?';

  @override
  String get map_lastSeenTime => 'Datum zadnjega vpogleda';

  @override
  String get map_timeFilterPins =>
      'Skrij žebljičke, starejše od »Datum zadnjega vpogleda«';

  @override
  String get map_sharedPin => 'Deljeno naslovno geslo';

  @override
  String get map_joinRoom => 'Pridružiti sobo';

  @override
  String get map_manageRepeater => 'Upravljajte Ponovitve';

  @override
  String get map_tapToAdd => 'Pritisnite na vozlišča, da jih dodate poti.';

  @override
  String get map_runTrace => 'Zaženi sledenje poti';

  @override
  String get map_runTraceWithReturnPath => 'Vrni se nazaj po isti poti.';

  @override
  String get map_removeLast => 'Odstrani Zadnji';

  @override
  String get map_pathTraceCancelled => 'Spremljanje poti je prekinjeno.';

  @override
  String get time_justNow => 'Takoj';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minut nazaj';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h nazaj';
  }

  @override
  String time_daysAgo(int days) {
    return '$days dni nazaj';
  }

  @override
  String get time_hour => 'ure';

  @override
  String get time_hours => 'ure';

  @override
  String get time_day => 'dan';

  @override
  String get time_days => 'dani';

  @override
  String get time_week => 'teden';

  @override
  String get time_weeks => 'tedne';

  @override
  String get time_month => 'mesec';

  @override
  String get time_months => 'mesi';

  @override
  String get time_minutes => 'minute';

  @override
  String get time_allTime => 'Vse časovno obdobje';

  @override
  String get dialog_disconnect => 'Odklopiti';

  @override
  String get dialog_disconnectConfirm =>
      'Ste prepričani, da želite se odklopiti s tega naprave?';

  @override
  String get login_repeaterLogin => 'Ponovni vnos';

  @override
  String get login_roomLogin => 'Vnos v sobo';

  @override
  String get login_password => 'Geslo';

  @override
  String get login_enterPassword => 'Vnesite geslo';

  @override
  String get login_savePassword => 'Shrani geslo';

  @override
  String get login_autoLogin => 'Samodejna prijava';

  @override
  String get login_autoLoggingIn => 'Prijava s shranjenim geslom…';

  @override
  String get login_cancelAutoLogin => 'Prekliči samodejno prijavo';

  @override
  String get login_savePasswordSubtitle =>
      'Geslo bo shranjeno varno na tem pripravem.';

  @override
  String get login_repeaterDescription =>
      'Vnesite geslo za ponovljalnik, da dostopite do nastavitev in statusa.';

  @override
  String get login_roomDescription =>
      'Vnesite geslo v sobo za dostop do nastavitev in statusa.';

  @override
  String get login_login => 'Prijava';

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
    return 'Poskušajo $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Prijava… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Prijavljeno';

  @override
  String get repeater_noAnswer => 'Ni odgovora';

  @override
  String login_failed(String error) {
    return 'Prijava je bila neuspešna: $error';
  }

  @override
  String get login_failedMessage =>
      'Prijava je bila neuspešna. Geslo je napačno ali pa je repetitor nedosegljiv.';

  @override
  String get common_reload => 'Ponovno naloži';

  @override
  String get common_clear => 'Ponoviti';

  @override
  String get path_hexPrefixInstructions =>
      'Vnesite 2-karakterne heksadecimalne prefixe za vsako skopo, ločeno z zvezekami.';

  @override
  String get path_hexPrefixExample =>
      'Primer: A1,F2,3C (vsak notranji element uporablja prvi bajt svojega javnega ključa)';

  @override
  String get path_helperMaxHops =>
      'Maksimalno 64 skokov. Vsak prefiks je 2 heksadecimalna znamenja (1 bajt).';

  @override
  String get repeater_management => 'Upravljanje ponovitve';

  @override
  String get room_management => 'Upravljanje stremlišča';

  @override
  String get repeater_guest => 'Informacije o ponovljalniku';

  @override
  String get repeater_readOnly => 'Informacije o ponovitelju, samo za branje';

  @override
  String get room_guest => 'Informacije o strežniku';

  @override
  String get repeater_managementTools => 'Upravne orodje';

  @override
  String get repeater_guestTools => 'Naložila za goste';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Pogledati stanje, statistike in sosede repeatera';

  @override
  String get repeater_telemetry => 'Telemetrija';

  @override
  String get repeater_telemetrySubtitle =>
      'Pogledate telemetrijo senzorjev in sistemske statistike';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle =>
      'Pošlji ukazne povelje na ponovitveno enoto.';

  @override
  String get repeater_neighbors => 'Sosedi';

  @override
  String get repeater_neighborsSubtitle => 'Pogledati nič sosednjih hopjev.';

  @override
  String get repeater_settings => 'Nastavitve';

  @override
  String get repeater_settingsSubtitle =>
      'Konfigurirajte parametre ponovitelja';

  @override
  String get repeater_clockSyncAfterLogin => 'Sinhronizacija ure po prijavi';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Samodejno po uspešnem vstopu pošljite obvestilo o sinhronizaciji časa.';

  @override
  String get repeater_statusTitle => 'Status ponovitelja';

  @override
  String get repeater_refresh => 'Ponovno obnavljati';

  @override
  String get repeater_statusRequestTimeout => 'Zahtev statusa je iztekla.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Napaka pri obnašanju: $error';
  }

  @override
  String get repeater_systemInformation => 'Informacije o sistemu';

  @override
  String get repeater_battery => 'Baterija';

  @override
  String get repeater_clockAtLogin => 'Ure (pri prijavi)';

  @override
  String get repeater_uptime => 'Čas delovanja';

  @override
  String get repeater_queueLength => 'Dolžina čakalne vrste';

  @override
  String get repeater_debugFlags => 'Nastavitve odpravilnosti';

  @override
  String get repeater_radioStatistics => 'Radio Statistika';

  @override
  String get repeater_lastRssi => 'Potredno RSSI';

  @override
  String get repeater_lastSnr => 'Nazadnje zabeležena SNR';

  @override
  String get repeater_noiseFloor => 'Šumovita raven';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Statistika paketa';

  @override
  String get repeater_sent => 'Pošljeno';

  @override
  String get repeater_received => 'Prejeto';

  @override
  String get repeater_duplicates => 'Duplikati';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days dni ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Skupno: $total, Poplava: $flood, Neposredno: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Skupno: $total, Poplava: $flood, Neposredno: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Prah: $flood, Neposredni: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Skupno: $total';
  }

  @override
  String get repeater_settingsTitle => 'Nastavitve ponovitelja';

  @override
  String get repeater_basicSettings => 'Osnovne nastavitve';

  @override
  String get repeater_repeaterName => 'Ime ponovitelja';

  @override
  String get repeater_repeaterNameHelper => 'Prikaz imena za ta ponovitelj.';

  @override
  String get repeater_ownerInfo => 'Podatki o lastniku';

  @override
  String get repeater_ownerInfoHelper => 'Kdo ga upravlja in kako ga doseči';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Potrebna je vdelana programska oprema 1.12 ali novejša';

  @override
  String get repeater_adminPassword => 'Admin geslo';

  @override
  String get repeater_adminPasswordHelper => 'Polni dostopno geslo';

  @override
  String get repeater_guestPassword => 'Geslo gostača';

  @override
  String get repeater_guestPasswordHelper => 'Odpovedni dostopni geslo';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Člani se s tem geslom prijavijo in objavljajo';

  @override
  String get repeater_radioSettings => 'Nastavitve Radija';

  @override
  String get repeater_frequencyMhz => 'Frekvenca (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Moč';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Pasovna širina';

  @override
  String get repeater_spreadingFactor => 'Razširitveni faktor';

  @override
  String get repeater_codingRate => 'Programska hitrost';

  @override
  String get repeater_locationSettings => 'Nastavitve lokacije';

  @override
  String get repeater_latitude => 'Širina';

  @override
  String get repeater_latitudeHelper => 'Desetbinske protiure (npr. 37.7749)';

  @override
  String get repeater_longitude => 'Dolžina';

  @override
  String get repeater_longitudeHelper =>
      'Desetbinske protiure (npr. -122,4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Značilnosti';

  @override
  String get repeater_packetForwarding => 'Usmerjanje paketa';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Omogoči ponovitelja za usmerjanje paketov.';

  @override
  String get repeater_guestAccess => 'Prijemnik';

  @override
  String get repeater_guestAccessSubtitle =>
      'Omogoči dostop gostom v samo bralni načinu.';

  @override
  String get repeater_privacyMode => 'Privatni način';

  @override
  String get repeater_privacyModeSubtitle => 'Skrita imena/lokacije v oglasih';

  @override
  String get repeater_advertisementSettings => 'Nastavitve oglasnika';

  @override
  String get repeater_localAdvertInterval => 'Lokalen Oglasovni Razpon';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minut';
  }

  @override
  String get repeater_floodAdvertInterval => 'Razpon Obvestil o Poplavah';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours ur';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Šifrirana Oglasovalska Trajanje';

  @override
  String get repeater_dangerZone => 'Opozorilo';

  @override
  String get repeater_rebootRepeater => 'Ponovni zagon Repeaterja';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Ponovni zagon ponovitelja.';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Ste prepričani, da želite ponovno zagon tega ponovitelja?';

  @override
  String get repeater_radioChangeTitle => 'Želite spremeniti nastavitve radia?';

  @override
  String get repeater_radioChangeBody =>
      'Začnejo veljati, ko se ponovitelj znova zažene. Nato ga ta radio doseže le z enakimi nastavitvami.';

  @override
  String get repeater_regenerateIdentityKey => 'Ponovite Ključ Identnosti';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Ustvarite novo par javnih/zasebnih ključev';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'To bo ustvaril novo identiteto za ponavljalnik. Prijavite se?';

  @override
  String get repeater_eraseFileSystem => 'Počisti Sustav Vajah';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Oblikuj datoteko ponovitve sistema';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'OPOZORILO: To bo izbrisal/a vsa dejstva na ponovilu. To ni mogoče povzvrniti!';

  @override
  String get repeater_eraseSerialOnly =>
      'Brisanje je na voljo samo preko serijske konzole.';

  @override
  String repeater_commandSent(String command) {
    return 'Navodilo poslano: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Napaka pri pošiljanju ukaznega: $error';
  }

  @override
  String get repeater_confirm => 'Potrdit';

  @override
  String get repeater_settingsSaved => 'Nastavitve so shranjene uspešno.';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Napaka pri shranjevanju nastavitev: $error';
  }

  @override
  String get repeater_refreshBasicSettings =>
      'Ponovno nastavi osnovne nastavitve';

  @override
  String get repeater_refreshRadioSettings => 'Ponovno Nastavitve Radija';

  @override
  String get repeater_refreshTxPower => 'Ponovno nastavi TX moč';

  @override
  String get repeater_refreshLocationSettings =>
      'Ponovno Nastavi Nastavitve Lokacije';

  @override
  String get repeater_refreshPacketForwarding =>
      'Ponovno nastavitve usmerjevanja paketa';

  @override
  String get repeater_refreshGuestAccess => 'Ponovno nastavitve dostopa gostov';

  @override
  String get repeater_refreshPrivacyMode =>
      'Ponovno aktiviraj način zasebnosti';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Ponovno nastavi Oglede Oglasi';

  @override
  String repeater_refreshed(String label) {
    return '$label je bil/a posodobljen/a';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Napaka pri osveževanju $label';
  }

  @override
  String get repeater_cliTitle => 'Ponovitelj CLI';

  @override
  String get repeater_debugNextCommand => 'Popravi naslednje ukazne možnosti';

  @override
  String get repeater_commandHelp => 'Pomoc';

  @override
  String get repeater_clearHistory => 'Ponovi zgodovino';

  @override
  String get repeater_noCommandsSent =>
      'Niti ena ukazne povratne informacije še ni poslana.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Vnesite ukaz spodaj ali uporabite hitre ukaze';

  @override
  String get repeater_enterCommandHint => 'Vnesite ukaz...';

  @override
  String get repeater_previousCommand => 'Prejšnji ukaz';

  @override
  String get repeater_nextCommand => 'Naslednja ukazna';

  @override
  String get repeater_enterCommandFirst => 'Vnesite ukaz najprej';

  @override
  String get repeater_cliCommandFrameTitle => 'Okno ukazne vrstice';

  @override
  String repeater_cliCommandError(String error) {
    return 'Napaka: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Pridobi ime';

  @override
  String get repeater_cliQuickGetRadio => 'Dobiti Radiopravo';

  @override
  String get repeater_cliQuickGetTx => 'Pridobi TX';

  @override
  String get repeater_cliQuickNeighbors => 'Sosedi';

  @override
  String get repeater_cliQuickVersion => 'Različica';

  @override
  String get repeater_cliQuickAdvertise => 'Oglasite';

  @override
  String get repeater_cliQuickClock => 'Ura';

  @override
  String get repeater_cliQuickClockSync => 'Usklajevanje ure';

  @override
  String get repeater_cliQuickDiscovery => 'Odkrijte sosede';

  @override
  String get repeater_cliQuickRepeatOn => 'Vklopi ponavljanje';

  @override
  String get repeater_cliQuickRepeatOff => 'Izklopi ponavljanje';

  @override
  String get repeater_cliHelpAdvert => 'Pošlje paket oglasov';

  @override
  String get repeater_cliHelpReboot =>
      'Ponastavi naprave. (Opomba, lahko pride do \'Timeouta\', kar je normalno)';

  @override
  String get repeater_cliHelpClock => 'Prikaže trenutno uro po uri naprave.';

  @override
  String get repeater_cliHelpPassword =>
      'Nastavi novo administracijsko geslo za naprave.';

  @override
  String get repeater_cliHelpVersion =>
      'Prikaže različico naprave in datum izrabe strojne opreme.';

  @override
  String get repeater_cliHelpClearStats =>
      'Ponastavi različne statistične števke na nič.';

  @override
  String get repeater_cliHelpSetAf => 'Nastavi časovni koeficient.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Omogoči ali onemogoči vlogo ponovitelja za tono.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Osebni strežnik) Če je \'vklopljeno\', potem bo dovoljeno prijavo z praznim geslom, vendar ne bo mogoče objaviti v sobo. (samo branje).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Nastavi največjo število skokov za vstopne poplave (če je >= maks, paket ni usmerjen)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Nastavi Prag Interferencij (v dB). Privzeto je 14. Nastavi na 0 za onemogočitev zaznavanja interferenc kanalov.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Nastavi časovno razdaljo za ponovni zagon nadzornika Avtomatske uteži. Nastavi na 0 za onemogočanje.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Omogoči ali onemogoči funkcijo \"dvojakih potrdil\".';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Nastavi časovno obmesto v minutah za pošiljanje lokalnega (brezposrednega) napovednega paketa. Nastavi na 0 za onemogočiti.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Nastavi časovno obmesto v urah za pošiljanje plovilnega oglasnega paketa. Nastavi na 0 za onemogočanje.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Nastavi/posodobi geslo gosta. (za ponovitve lahko gostov prijavi pošiljajo zahtevo \"Get Stats\")';

  @override
  String get repeater_cliHelpSetName => 'Nastavi ime oglasnika.';

  @override
  String get repeater_cliHelpSetLat =>
      'Nastavi zemljepisno širino oglaševalskega zemljevida (desetdeljne).';

  @override
  String get repeater_cliHelpSetLon =>
      'Nastavi zemljevidno širino oglasnika. (desetdelne stopnje)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Nastavi popolnoma nove radijske parametre in jih shranjuje v nastavitve. Za uporabo je potrebna \"restart\" ukaz.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Nastavitve (eksperimentalne) osnova (mora biti > 1 za učinkovanje) za uporabo rahle zakasnitve prejetih paketov, glede na moč signala/rezultat. Nastavite na 0 za onemogočanje.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Nastavi faktor, ki se množi s časom delovanja za paket v načinu poplavnega režima in z randomiziranim sistemom slotov, da odvrne njegovo posredovanje. (da se zmanjša verjetnost kolizij)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Ima podobno vrednost kot txdelay, vendar jo lahko uporabite za dodajanje naknadnega zamika pri posredovanju paketov v režimu neposredne prevodi.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Omogoči/Preklopi most.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Nastavi zamik pred ponovnim poslanjem paketov.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Izberite, ali bodo most ponavljali prejeto ali poslan paket.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Nastavi hitrost serijske povezave za mostove rs232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Nastavi skrivni dostop za mostove ESPNOW.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Nastavi prilagoditev faktorja za prilagoditev poravnalnega napetosti baterije (podprt le na izbranih ploščah).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Nastavi začasne radio parametre za določeno časovno obdobje, kar po preteku časa vrne originalne radio parametre. (ne shranjuje v preferencije).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modificira ACL. Odstrani ustrezen vnos (po predponi pubkeyja), če je \"permissions\" enako nič. Dodaja nov vnos, če je pubkey-hex v celoti in trenutno ni v ACL. Posodobi vnos po ustreznem predponi pubkeyja. Bitje dovoljenj se razlikuje glede na firmware vlogo, vendar so prvi dve bitki: 0 (Gost), 1 (Lezenje samo), 2 (Lezenje in pisanje), 3 (Administrator).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Dobrodošli pri izbiri vrste mostu: brez, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Začnete beleženje paketov v datotekovni sistem.';

  @override
  String get repeater_cliHelpLogStop =>
      'Ustavite beleženje paketov v datotečno sistem.';

  @override
  String get repeater_cliHelpLogErase =>
      'Izbriše pakete zapisov iz datotek sistema.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Prikaže seznam drugih ponovnih knopov, do katerih je prišlo preko brezposrednih oglasov. Vsaka vrstica je id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Izbriše prvo ustreznu postavko (po predpomnilku pubkey (heks),) iz seznama sosedov.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'Opomba: to je posebna več ukazna pozivna operacija. Vsak naslednji ukaz je ime regije (z lezijami za prikaz hierarhije, z enim ustvarjenim razmislom). Zaključena s pošiljanjem praznega reda/ukaza.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Išče regijo s podanimi imenimi prefiksom (ali \"\\\" za globalni obseg). Odgovori se s \"-> regija-ime (rodič-ime) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Dodaja ali posodobi regijsko definicijo s podanim imenom.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Izbriše definicijo regije s podanim imenom. (mora se popolnoma ujemati in ne sme imeti podregij)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Nastavi dovoljenje \'Nere\' za podano regijo. (\'\' za globalni/dedni obseg)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Odstrani dovoljenje \'F\'lood\' za podano regijo. (OPOZORILO: na tem koraku ni priporočljivo ga uporabljati na globalnem/dednem obsegu!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Odgovori z trenutnim \'domovim\' območjem. (Opomba je bila še nujno uporabljena, rezervirano za prihodnost)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Nastavi regijo \'domov\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Shrani seznam/ zemljevzemi regij v shranjevanje.';

  @override
  String get repeater_cliHelpGps =>
      'Pokaže status GPS-ja. Če je GPS izklopljen, odgovarja samo \"off\", če je vklopljen, odgovarja z \"on\", statusom, \"fix\" in štetjem satelitiv.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Omogoči/onameni GPS način delovanja.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Sinhronizira čas časa ničala z gps uro.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Nastavi položaj časa na GPS koordinate in shranjevanje preferencij.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Omogoča konfiguracijo oglasi za notranjost člana:\n- none: ne vključevati lokacije v oglasih\n- share: deliti gps lokacijo (iz SensorManager)\n- prefs: oglaševati lokacijo shranjeno v preferencah';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Nastavi konfiguracijo oglasa na določenem mestu.';

  @override
  String get repeater_cliHelpIntro =>
      'Tapnite ukaz, da ga vstavite v polje, nato zamenjajte dele v zavitih oklepajih. Tapnite gumb get, da preberete to nastavitev. To so ukazi vdelane programske opreme 1.18; starejše različice morda nimajo vseh.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Napajanje';

  @override
  String get repeater_cliSectionRegions => 'Regije';

  @override
  String get repeater_cliSectionSensors => 'Senzorji';

  @override
  String get repeater_cliSectionRoom => 'Strežnik sobe';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Pošlje oglas, ki ga slišijo samo radii v neposrednem dosegu. Ponovitelji ga ne posredujejo.';

  @override
  String get repeater_cliHelpClockSync =>
      'Nastavi uro naprave na čas vašega telefona. Uro je mogoče premakniti samo naprej.';

  @override
  String get repeater_cliHelpTime =>
      'Nastavi uro na čas Unix v sekundah. Uro je mogoče premakniti samo naprej.';

  @override
  String get repeater_cliHelpBoard => 'Prikaže proizvajalca in model plošče.';

  @override
  String get repeater_cliHelpGetRole =>
      'Prikaže vlogo vdelane programske opreme, na primer ponovitelj ali strežnik sobe.';

  @override
  String get repeater_cliHelpGetPublicKey => 'Prikaže javni ključ naprave.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Nastavi uro nazaj na maj 2024 in znova zažene napravo. Uporabite, ko ura prehiteva, nato zaženite clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Izklopi napravo, dokler ne pritisnete njenega gumba ali ji ne izklopite in znova vklopite napajanja. shutdown naredi isto.';

  @override
  String get repeater_cliHelpStartOta =>
      'Zažene brezžično posodobitev vdelane programske opreme na ploščah, ki to podpirajo. Odgovor pove, kako se povezati.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Objavi sporočilo v sobi v imenu samega strežnika sobe.';

  @override
  String get repeater_cliHelpGetFreq => 'Prikaže frekvenco radia v MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Nastavi oddajno moč LoRa v dBm. Učinkuje takoj.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Nastavi delež časa, ki ga radio sme porabiti za oddajanje, v odstotkih. To je faktor časa oddajanja v drugih enotah.';

  @override
  String get repeater_cliHelpSetCad =>
      'Vklopi ali izklopi zaznavanje dejavnosti kanala: radio pred oddajanjem posluša druge signale LoRa.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Vklopi ali izklopi povečano ojačanje sprejema na radiih, ki ga imajo.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Samo radii LR2021: posluša tudi do tri dodatne faktorje razširitve.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Nastavi podatke o lastniku, ki jih naprava na zahtevo poda skupaj s svojim imenom in različico. Za novo vrstico uporabite |.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Kot flood.max, a za poplavne pakete, poslane brez regije.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Kot flood.max, a za oglase. Privzeto je 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Nastavi, kako strogo ponovitelj zavrže poplavne pakete, ki krožijo v zanki. Privzeto je minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Nastavi, koliko bajtov vsak skok doda poti paketa: 0 za 1 bajt, 1 za 2 bajta, 2 za 3 bajte.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Zamenja identiteto naprave s tem zasebnim ključem. Za uveljavitev znova zaženite napravo. Stara identiteta se izgubi, razen če ste shranili njen ključ.';

  @override
  String get repeater_cliHelpPower =>
      'Prikaže napetost baterije in ali je priključeno napajanje prek USB, sončno ali drugo zunanje napajanje.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Prikaže, ali je varčevanje z energijo vklopljeno.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Vklopi ali izklopi varčevanje z energijo. Plošče nRF52 začnejo varčevati takoj, plošče ESP32 po 2 minutah.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Prikaže, ali ima plošča upravljanje napajanja.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Prikaže, ali naprava deluje na zunanje napajanje ali na baterijo.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Prikaže, zakaj se je naprava nazadnje zagnala in zakaj se je nazadnje izklopila.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Prikaže napetost baterije ob zadnjem zagonu naprave.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Prikaže različico zagonskega nalagalnika na ploščah nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Prosi bližnje ponovitelje za odgovor, da se napolni seznam sosedov.';

  @override
  String get repeater_cliHelpRegions =>
      'Izpiše regije in v katerih je dovoljeno poplavno pošiljanje (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Doda regije z enim ukazom: vsako ime gre pod prejšnje. Napišite name|parent, da naslednje ime namesto tega postavite pod to nadrejeno regijo.';

  @override
  String get repeater_cliHelpRegionList =>
      'Izpiše regije, v katerih je poplavno pošiljanje dovoljeno (allowed) ali ne (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Prikaže privzeto regijo: tisto, v kateri odhajajo lastni poplavni paketi te naprave.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Nastavi privzeto regijo ali <null> za nobeno. Novo ime se doda kot regija. Shrani se takoj.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Prikaže podrobnosti GPS za iskanje težav.';

  @override
  String get repeater_cliHelpSensorList =>
      'Izpiše nastavitve senzorjev plošče. Dodajte številko, da začnete nižje na seznamu.';

  @override
  String get repeater_cliHelpSensorGet => 'Prikaže eno nastavitev senzorja.';

  @override
  String get repeater_cliHelpSensorSet => 'Spremeni eno nastavitev senzorja.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Nastavi kanal Wi-Fi za mostove ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Seznam ukazov';

  @override
  String get repeater_commandsListNote =>
      'Opomba: za različne ukaze \"nastavi ...\" obstaja tudi ukaz \"dobi ...\".';

  @override
  String get repeater_general => 'Općenito';

  @override
  String get repeater_settingsCategory => 'Nastavitve';

  @override
  String get repeater_bridge => 'Most';

  @override
  String get repeater_logging => 'Logiranje';

  @override
  String get repeater_neighborsRepeaterOnly => 'Sosedi (le za repetitorje)';

  @override
  String get repeater_regionNote =>
      'Regionske ukazi so bili uvedeni za upravljanje z regijskimi definicijami in dovolili.';

  @override
  String get repeater_gpsManagement => 'Upravljanje GPS';

  @override
  String get repeater_gpsNote =>
      'GPS ukaz je bil uveden za upravljanje z vprašanji, povezanimi z lokacijo.';

  @override
  String get telemetry_requestTimeout => 'Zahtev telemetrije je iztekla.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Napaka pri obnašanju telemetrije: $error';
  }

  @override
  String get telemetry_noData => 'Niso na voljo podatki o telemetriji.';

  @override
  String telemetry_updated(String time) {
    return 'Posodobljeno $time';
  }

  @override
  String get telemetry_thisRepeater => 'Ta repetitor';

  @override
  String telemetry_sensor(int channel) {
    return 'Senzor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Vlažnost';

  @override
  String get telemetry_pressureLabel => 'Tlak';

  @override
  String get telemetry_lightLabel => 'Svetloba';

  @override
  String get telemetry_batteryLabel => 'Baterija';

  @override
  String get telemetry_voltageLabel => 'Napetost';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU Temperatura';

  @override
  String get telemetry_temperatureLabel => 'Temperatura';

  @override
  String get telemetry_currentLabel => 'Trenutno';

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
  String get neighbors_receivedData => 'Prejeto podatke o sosedih';

  @override
  String get neighbors_requestTimedOut =>
      'Sosedi zahtevajo izklop po dogovoru.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Napaka pri obnašanju sosedov: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Ponovitve Sosedi';

  @override
  String get neighbors_noData => 'Niso na voljo podatki o sosedih.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Nepoznano $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Udeleženec je prejel sporočilo $time nazaj.';
  }

  @override
  String get channelPath_title => 'Pot do paketa';

  @override
  String get channelPath_viewMap => 'Prikaži zemljeznico';

  @override
  String get channelPath_otherObservedPaths => 'Drugi opazovani poti';

  @override
  String get channelPath_repeaterHops => 'Skoki ponovitelja';

  @override
  String get channelPath_noHopDetails =>
      'Podrobnosti o paketu za dostavo niso navedene.';

  @override
  String get channelPath_messageDetails => 'Podrobnosti sporočila';

  @override
  String get channelPath_senderLabel => 'Pošiljatelj';

  @override
  String get channelPath_timeLabel => 'Ura';

  @override
  String get channelPath_repeatsLabel => 'Ponovitve';

  @override
  String channelPath_pathLabel(int index) {
    return 'Pot $index';
  }

  @override
  String get channelPath_observedLabel => 'Opazovani';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Opazovana pot $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Nihče ni določil lokacije.';

  @override
  String get channelPath_unknownPath => 'Neznano';

  @override
  String get channelPath_floodPath => 'Prebivalstvo';

  @override
  String get channelPath_directPath => 'Neposredni';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'še $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Predolgo za MeshTrax: gre kot standardno sporočilo';

  @override
  String get chat_standardMode => 'Standardno';

  @override
  String get chat_switchToStandard =>
      'Temu stiku pošiljaj standardna sporočila';

  @override
  String get chat_switchToMeshTrax => 'Temu stiku pošiljaj sporočila MeshTrax';

  @override
  String get chat_sentStandard => 'Standardno sporočilo';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Prejeto na poti, preostalo: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 iz $total skokov';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed iz $total skokov';
  }

  @override
  String get channelPath_mapTitle => 'Potni zemljevid';

  @override
  String get channelPath_noRepeaterLocations =>
      'Ni na voljo nobenih lokacij za ponovitelja za to pot.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Pot $index (Glavni)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Pot';

  @override
  String get channelPath_observedPathHeader => 'Opazovana pot';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Niso na voljo podrobnosti o letu.';

  @override
  String get channelPath_unknownRepeater => 'Nepoznati ponovitelj';

  @override
  String get community_title => 'Skupnost';

  @override
  String get community_create => 'Ustvari skupnost';

  @override
  String get community_createDesc =>
      'Ustvari novo skupnost in jo deli preko QR kode.';

  @override
  String get community_join => 'Pridružiti se';

  @override
  String get community_joinTitle => 'Pridružite se skupnosti';

  @override
  String community_joinConfirmation(String name) {
    return 'Želiš se pridružiti skupnosti \"$name\"?';
  }

  @override
  String get community_scanQr => 'Skeniraj QR kode skupnosti';

  @override
  String get community_scanInstructions =>
      'Nasmerite kamero s skupnostnim QR kodom.';

  @override
  String get community_showQr => 'Pokaži QR kodo';

  @override
  String get community_publicChannel => 'Skupnostna javna';

  @override
  String get community_hashtagChannel => 'Skupnostni hashtag';

  @override
  String get community_name => 'Komunitarne ime';

  @override
  String get community_enterName => 'Vnesite ime skupnosti';

  @override
  String community_created(String name) {
    return 'Skupnost \"$name\" je bila ustvarila.';
  }

  @override
  String community_joined(String name) {
    return 'Prilojen k skupnosti \"$name\"';
  }

  @override
  String get community_qrTitle => 'Delite skupnost';

  @override
  String community_qrInstructions(String name) {
    return 'Skenirajte to QR kodo za vključitev $name.';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Hashtag kanali skupnosti so dostopni samo članom skupnosti';

  @override
  String get community_invalidQrCode => 'Neveljaven QR koden skupnosti';

  @override
  String get community_alreadyMember => 'Že član';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Kljub temu ste že član/ka $name.';
  }

  @override
  String get community_addPublicChannel => 'Dodaj Objavni Kanal Komunitarja';

  @override
  String get community_addPublicChannelHint =>
      'Samodejno dodaj javni kanal za to skupnost.';

  @override
  String get community_noCommunities => 'Še nobena skupnost se ni pridružila.';

  @override
  String get community_scanOrCreate =>
      'Skeniraj QR kodo ali ustvari skupnost za začetek.';

  @override
  String get community_manageCommunities => 'Upravljanje skupnosti';

  @override
  String get community_delete => 'Opusti skupnost';

  @override
  String community_deleteConfirm(String name) {
    return 'Zapusti \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'To bo izbrisalo tudi $count kanal/kanalov in njihova sporočila.';
  }

  @override
  String community_deleted(String name) {
    return 'Zapustil skupnost \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Ponovno ustvari geslo';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Preberite novo tajno geslo za \"$name\"? Vsi članici morajo prebrati novo QR kodo, da lahko nadaljujejo s komunikacijo.';
  }

  @override
  String get community_regenerate => 'Preberi znova';

  @override
  String community_secretRegenerated(String name) {
    return 'Geslo za \"$name\" ponovno ustvarjeno';
  }

  @override
  String get community_updateSecret => 'Ažuriraj ključ';

  @override
  String community_secretUpdated(String name) {
    return 'Skrivnostno spremembo za \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Skeniraj novo QR kodo za posodabljanje ključa za $name';
  }

  @override
  String get community_addHashtagChannel => 'Dodaj hashtag kanal';

  @override
  String get community_addHashtagChannelDesc =>
      'Dodajte hashtag kanal za to skupnost.';

  @override
  String get community_selectCommunity => 'Izberi skupnost';

  @override
  String get community_regularHashtag => 'Oznaka s hashtagom';

  @override
  String get community_regularHashtagDesc =>
      'javna oznaka (kdorkoli lahko sodeluje)';

  @override
  String get community_communityHashtag => 'Skupnostni hashtag';

  @override
  String get community_communityHashtagDesc =>
      'Izključeno za uporabnike skupnosti';

  @override
  String community_forCommunity(String name) {
    return 'Za $name';
  }

  @override
  String get listFilter_tooltip => 'Filtri in vrstiči';

  @override
  String get listFilter_sortBy => 'Sortiraj po';

  @override
  String get listFilter_latestMessages => 'Najnovejše sporočilo';

  @override
  String get listFilter_heardRecently => 'Nedavno slišan';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filtri';

  @override
  String get listFilter_source => 'Vir';

  @override
  String get listFilter_saved => 'Shranjeni';

  @override
  String get listFilter_discovered => 'Odkriti';

  @override
  String get listFilter_all => 'Vse';

  @override
  String get listFilter_favorites => 'Priljubljene';

  @override
  String get listFilter_addToFavorites => 'Dodaj v priljubljene';

  @override
  String get listFilter_removeFromFavorites => 'Odstrani iz priljubljenih';

  @override
  String get listFilter_users => 'Uporabniki';

  @override
  String get listFilter_repeaters => 'Ponovitve';

  @override
  String get listFilter_roomServers => 'Smeti za prostore';

  @override
  String get listFilter_unreadOnly => 'Nezbrani samo';

  @override
  String get listFilter_newGroup => 'Nova skupina';

  @override
  String get pathTrace_you => 'Ti';

  @override
  String get pathTrace_failed => 'Sledenje poti ni uspelo.';

  @override
  String get pathTrace_notAvailable => 'Potni sled ni na voljo.';

  @override
  String get pathTrace_refreshTooltip => 'Osveži Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Ena ali več hmelju manjka lokacija!';

  @override
  String get pathTrace_clearTooltip => 'Počisti pot';

  @override
  String get pathTrace_tapDestination =>
      'Tapnite ponovitelj, ki ga želite doseči.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder je izbral pot. Tapnite Sledi, da jo preizkusite.';

  @override
  String get pathTrace_pickWay => 'Tapnite ali vnesite ponovitelje po vrsti.';

  @override
  String get pathTrace_pickNext =>
      'Tapnite ali vnesite naslednji ponovitelj ali tapnite Sledi.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder še ne pozna poti do $name. Tapnite ali vnesite ponovitelje po vrsti.';
  }

  @override
  String get pathTrace_to => 'Do';

  @override
  String get pathTrace_out => 'Tja';

  @override
  String get pathTrace_back => 'Nazaj';

  @override
  String get pathTrace_backIsGuess =>
      'Nazaj po isti poti: povratna pot še ni znana.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Pot $n Pathfinderja';
  }

  @override
  String pathTrace_likely(int percent) {
    return 'Verjetnost $percent %';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Tja po poti $n od $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Nazaj po poti $n od $count';
  }

  @override
  String get pathTrace_otherWays => 'Druge poti';

  @override
  String get pathTrace_trace => 'Sledi';

  @override
  String get pathTrace_chooseMyself => 'Izberi pot ročno';

  @override
  String get pathTrace_letPathfinder => 'Naj izbere Pathfinder';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder še ne pozna poti do $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Za $name';
  }

  @override
  String customPath_full(int n) {
    return 'Pot ima lahko največ $n ponoviteljev.';
  }

  @override
  String get repeaterBox_label => 'Dodaj po kodi ali imenu';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Število znakov v kodi: $chars.';
  }

  @override
  String get repeaterBox_noSuchName => 'Noben ponovitelj nima tega imena.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Noben stik nima kode $code. + jo vseeno doda.';
  }

  @override
  String get pathTrace_backSameWay => 'Nazaj po isti poti';

  @override
  String get pathTrace_levelStrong => 'Močan';

  @override
  String get pathTrace_levelGood => 'Dober';

  @override
  String get pathTrace_levelFair => 'Zmeren';

  @override
  String get pathTrace_levelWeak => 'Šibek';

  @override
  String get pathTrace_levelVeryWeak => 'Slab';

  @override
  String get pathTrace_waiting => 'Poslano. Čakanje na vrnitev.';

  @override
  String get pathTrace_notSent => 'Ni poslano';

  @override
  String get pathTrace_showOnMap => 'Pokaži na zemljevidu';

  @override
  String get repeaterPing_pinging => 'Pinganje…';

  @override
  String get repeaterPing_again => 'Pingaj znova';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Sledenje potrebuje 1- ali 2-bajtne kode ponoviteljev. Ta pot uporablja $width-bajtne kode.';
  }

  @override
  String get pathTrace_notSentRefused => 'Radio ni sprejel sledenja.';

  @override
  String get pathTrace_notSentOffline => 'Ni povezave z radiem.';

  @override
  String get pathTrace_tracing => 'Sledenje…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Poskus $n od $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Ponovni poskus';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Še ni odgovora. Vsak ponovitelj sledenje pošlje le enkrat, zato ga lahko izgubi že en sam zaseden trenutek.';

  @override
  String get pathTrace_reached => 'Doseženo';

  @override
  String get pathTrace_noAnswer => 'Ni odgovora';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · prvi poskus';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · poskus $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Vrnilo se je, ko so bili poskusi že opuščeni.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n poskusov',
      few: '$n poskusi',
      two: '$n poskusa',
      one: '$n poskus',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Tja in nazaj.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Najšibkejša povezava: $from – $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Sledenje se ni vrnilo.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Sledenje se ni vrnilo niti po drugi najboljši poti Pathfinderja.';

  @override
  String get pathTrace_again => 'Sledi znova';

  @override
  String get pathTrace_changeWay => 'Spremeni pot';

  @override
  String get contacts_pathTrace => 'Sledenje poti';

  @override
  String get contacts_ping => 'Pingati';

  @override
  String get contacts_showOnMap => 'Pokaži na zemljevidu';

  @override
  String get contacts_repeaterPathTrace => 'Sledi poti do ponavljalnika';

  @override
  String get contacts_repeaterPing => 'Pinguj ponavljalnik';

  @override
  String get contacts_roomPathTrace => 'Sledenje poti do strežnika sobe';

  @override
  String get contacts_roomPing => 'Ping strežnik sobe';

  @override
  String get contacts_chatTraceRoute => 'Slediti poti žarkov';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Trace route to $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Odložišče je prazno.';

  @override
  String get contacts_invalidAdvertFormat => 'Neveljavni kontaktne podatke';

  @override
  String get contacts_contactImported => 'Kontakt je bil uvožen.';

  @override
  String get contacts_contactImportFailed => 'Kontakt ni bil uspešno uvožen.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name je že med vašimi stiki.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Reklama brez posrednikov';

  @override
  String get contacts_floodAdvert => 'Poplavna oglás';

  @override
  String get contacts_copyAdvertToClipboard => 'Kopiraj oglas v odložišče';

  @override
  String get contacts_addContactFromClipboard => 'Dodaj stik iz odložišča';

  @override
  String get contacts_ShareContactZeroHop => 'Deliti kontakt prek oglasa';

  @override
  String get contacts_shareByAdvertFailed =>
      'Radio ni mogel deliti tega kontakta. Najprej mora slišati njegov oglas.';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Poslano po oglasu.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Pošiljanje kontakta ni uspelo.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Kopiranje oglasa v odložišče je spodletelo.';

  @override
  String get contacts_addContact => 'Dodaj stik';

  @override
  String get notification_activityTitle => 'Aktivnost MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sporočil',
      few: 'sporočila',
      two: 'sporočili',
      one: 'sporočilo',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'sporočil kanala',
      few: 'sporočila kanala',
      two: 'sporočili kanala',
      one: 'sporočilo kanala',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'novih vozlišč',
      few: 'nova vozlišča',
      two: 'novi vozlišči',
      one: 'novo vozlišče',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Odkrito novo $contactType';
  }

  @override
  String get notification_receivedNewMessage => 'Prejeto novo sporočilo';

  @override
  String get settings_gpxExportRepeaters =>
      'Izvoz ponoviteljev / strežnika sobe v GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Izvozi ponovljene oddajnike / strežnik sobe z lokacijo v datoteko GPX.';

  @override
  String get settings_gpxExportContacts => 'Izvoz spremljevalcev v GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Izvozi spremljevalce z lokacijo v datoteko GPX.';

  @override
  String get settings_gpxExportAll => 'Izvozi vse kontakte v GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Izvozi vse kontakte z lokacijo v datoteko GPX.';

  @override
  String get settings_gpxExportSuccess => 'Uspešno izvoz GPX datoteke.';

  @override
  String get settings_gpxExportNoContacts => 'Ni stikov za izvoz.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Ni podprto na vašem napravi/operacijskem sistemu';

  @override
  String get settings_gpxExportError => 'Pri izvozu je prišlo do napake.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Lokacije ponovljivca in strežnika sobe';

  @override
  String get settings_gpxExportChat => 'Lokacije spremljevalcev';

  @override
  String get settings_gpxExportAllContacts => 'Lokacije vseh stikov';

  @override
  String get settings_gpxExportShareText => 'Podatki kart izvoženi iz MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax izvoz podatkov GPX karte';

  @override
  String get snrIndicator_nearByRepeaters => 'Bližnji ponovitelji';

  @override
  String get channelLoad_title => 'Obremenitev kanala pri tem radiu';

  @override
  String get channelLoad_measuring => 'Merjenje, približno 2 minuti...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% zasedenosti · $errors% napak';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'O tem seznamu';

  @override
  String get nearbyHelp_intro =>
      'Ponovitelji, ki jih vaš radio sliši neposredno, in kateri od njih slišijo vas. Vaša sporočila vstopijo v omrežje prek enega od njih.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Prosi vsak ponovitelj v dosegu za odgovor. Tisti, ki odgovorijo, vas ta trenutek slišijo. Ponovitelj odgovori največ 4-krat na 2 minuti.';

  @override
  String get nearbyHelp_listHead => 'Seznam';

  @override
  String get nearbyHelp_answered =>
      'Odgovoril je na zadnji Discover: sliši vas.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Odgovoril je na prejšnji Discover, ne na zadnji.';

  @override
  String get nearbyHelp_heardOnly =>
      'Samo slišan: vaš radio ga sliši, a ni odgovoril.';

  @override
  String get nearbyHelp_shared =>
      'Slišan po kratki kodi, ki si jo deli več stikov. Ime v ležeči pisavi pripada najbližjemu med njimi. Tapnite vrstico, da vidite vse.';

  @override
  String get nearbyHelp_location => 'Njegova lokacija je znana.';

  @override
  String get nearbyHelp_regions =>
      'Regije, ki jih posreduje, poizvedene po Discover, ki ga zaženete.';

  @override
  String get nearbyHelp_up =>
      'Gor: kako dobro vas je slišal. SNR v dB, višje je bolje.';

  @override
  String get nearbyHelp_down =>
      'Dol: kako dobro ga slišite vi. SNR v dB, višje je bolje.';

  @override
  String get nearbyHelp_tap => 'Tapnite ponovitelj, da se prijavite vanj.';

  @override
  String get channelLoad_helpTitle => 'Obremenitev kanala';

  @override
  String get channelLoad_helpBusy =>
      'Zasedenost je delež časa, ko ta radio sliši, da je kanal v uporabi.';

  @override
  String get channelLoad_helpTick =>
      'Trak prikazuje zadnjih 5 minut. Črtica prek njega prikazuje zadnjo uro.';

  @override
  String get channelLoad_helpLimit =>
      'Radii v omrežju mesh se ne izmenjujejo, zato paketi začnejo trkati že dolgo preden je kanal poln. Nad 25% se omrežje upočasni. Nad 40% se izgubi veliko sporočil.';

  @override
  String get channelLoad_helpErrors =>
      'Napake so paketi, ki jih je ta radio slišal, a jih ni mogel prebrati, večinoma zaradi trkov ali šibkih signalov.';

  @override
  String get channelLoad_helpHere =>
      'Vse to je pogled z vašega radia, tam, kjer je zdaj. Lokacija je pomembna: premaknite ga in seznam ter obremenitev se spremenita. Ponovitelj na hribu sliši več omrežja in je lahko precej bolj obremenjen.';

  @override
  String get snrIndicator_lastSeen => 'Zadnjič videno';

  @override
  String get contactsSettings_title => 'Nastavitve stikov';

  @override
  String get contactsSettings_autoAddTitle => 'Avtomatsko odkrivanje';

  @override
  String get contactsSettings_otherTitle => 'Druge nastavitve v zvezi s stiki';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Avtomatsko dodaj uporabnike';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Dovoli spremljevalcu, da samodejno doda odkrite uporabnike.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Avtomatsko dodaj ponovitelje';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Dovoli spremljevalcu, da samodejno doda odkrite ponovitelje.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Avtomatsko dodaj strežnike sob';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Dovoli spremljevalcu, da samodejno doda odkrite strežnike sob.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Avtomatsko dodaj senzorje';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Dovoli spremljevalcu, da samodejno doda odkrite senzorje.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Prepiši najstarejše';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Ko je seznam stikov poln, bo najstarejši nestarševski stik zamenjan.';

  @override
  String get discoveredContacts_Title => 'Odkriti stiki';

  @override
  String get discoveredContacts_noMatching => 'Ni ujemajočih stikov';

  @override
  String get listFilter_searchHint => 'Iskanje...';

  @override
  String get discoveredContacts_searchHint => 'Najdeni stiki po iskanju';

  @override
  String get discoveredContacts_contactAdded => 'Kontakt dodan';

  @override
  String get discoveredContacts_addContact => 'Dodaj stik';

  @override
  String get discoveredContacts_deleteContact => 'Izbriši stik';

  @override
  String get discoveredContacts_deleteContactAll => 'Izbriši odkrite stike';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Ste prepričani, da želite izbrisati vse odkrite kontakte?';

  @override
  String get chat_sendCooldown =>
      'Prosimo, počakajte trenutek, preden pošljete ponovno.';

  @override
  String get chat_notConnected =>
      'Ni povezave z radiem. Sporočilo ni bilo poslano.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Pritisnite za najstarejše nepročitano sporočilo';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Ko odpirate klepet z neprebranimi sporočili, se premaknite na prvo neprebrano sporočilo, namesto najnovejšega.';

  @override
  String get appSettings_languageHu => 'Madžarski';

  @override
  String get appSettings_languageJa => 'Japonski';

  @override
  String get appSettings_languageKo => 'Korejski';

  @override
  String get radioStats_screenTitle => 'Radijske statistike';

  @override
  String get radioStats_notConnected =>
      'Povežite se z napravo, da si ogledate statistiko o radiju.';

  @override
  String get radioStats_firmwareTooOld =>
      'Statistika za radio zahteva združljivo programsko opremo v8 ali kasnejše.';

  @override
  String get radioStats_waiting => 'Čakam na podatke…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Število šuma: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Najkasnejše vrednost RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Najkasnejše vrednost SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Čas na TX (skupno): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Čas, namenjen RX-ju (skupno): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Ravnovredna raven šuma (dBm) za nedavne vzorce.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Število šuma: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Prejemanje statistike o radiju…';

  @override
  String get radioStats_settingsTile => 'Radijske statistike';

  @override
  String get radioStats_settingsSubtitle =>
      'Število šumov, RSSI, SNR in čas, ki ga je napolnila oprema';

  @override
  String get translation_title => 'Prevod';

  @override
  String get translation_enableTitle => 'Omogočite prevod';

  @override
  String get translation_enableSubtitle =>
      'Prevedite vstopne sporočila in omogočite predhodno prevajanje.';

  @override
  String get translation_composerTitle => 'Preprištejte, preden pošljete';

  @override
  String get translation_composerSubtitle =>
      'Ureja privzeto stanje ikone za prevod, ki jo uporablja avtor.';

  @override
  String get translation_targetLanguage => 'Ciljna jezika';

  @override
  String get translation_useAppLanguage => 'Uporabite jezik aplikacije';

  @override
  String get translation_downloadedModelLabel => 'Naložen model';

  @override
  String get translation_presetModelLabel =>
      'Prednastavljeni model Hugging Face';

  @override
  String get translation_manualUrlLabel => 'URL za ročni model';

  @override
  String get translation_downloadModel => 'Prenesite model';

  @override
  String get translation_downloading => 'Izvajanje...';

  @override
  String get translation_working => 'Delo...';

  @override
  String get translation_stop => 'Prekliji';

  @override
  String get translation_mergingChunks =>
      'Sklapljanje prenesenih delov v končni datoteko...';

  @override
  String get translation_downloadedModels => 'Naloženi modeli';

  @override
  String get translation_deleteModel => 'Izbrisati model';

  @override
  String get translation_modelDownloaded =>
      'Model za prevajanje je bil naložen.';

  @override
  String get translation_downloadStopped => 'Prenos je bil prekinjen.';

  @override
  String translation_downloadFailed(String error) {
    return 'Izgovoritev ni bila uspešna: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Najprej vnesite URL model.';

  @override
  String get scanner_linuxPairingShowPin => 'Prikaži PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Skrij PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth PIN za seznanjanje';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Vnesite PIN za $deviceName (pustite prazno, če ga ni).';
  }

  @override
  String get translation_messageTranslation => 'Prevod sporočila';

  @override
  String get translation_translateBeforeSending =>
      'Preprištejte, preden pošljete';

  @override
  String get translation_composerEnabledHint =>
      'Vsebina sporočil bo prevedena, preden jih pošljemo.';

  @override
  String get translation_composerDisabledHint =>
      'Pošljite sporočila v originalnem tipkanem jeziku.';

  @override
  String translation_translateTo(String language) {
    return 'Prevesti v $language';
  }

  @override
  String get translation_translationOptions => 'Možnosti prevoda';

  @override
  String get translation_systemLanguage => 'Jezik sistema';

  @override
  String get routing_title => 'Usmerjanje';

  @override
  String routing_route(String route) {
    return 'Shranjena pot: $route';
  }

  @override
  String get routing_noRoute =>
      'še nobene — naslednje sporočilo gre poplavno in se jo nauči';

  @override
  String get routing_noRoutePathfinder => 'še nobene';

  @override
  String get routing_auto => 'Samodejno';

  @override
  String get routing_autoSubtitle =>
      'Uporabi pot, shranjeno v radiu. Priporočeno.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder vklopljen: najprej poskusi naučene poti';

  @override
  String get routing_flood => 'Vedno poplavno';

  @override
  String get routing_floodSubtitle => 'Vsako sporočilo gre v celotno omrežje';

  @override
  String get routing_custom => 'Pot po meri';

  @override
  String get routing_customSubtitle => 'Ponovitelje izberite sami';

  @override
  String get routing_forget => 'Ponastavi pot';

  @override
  String get routing_forgetDone =>
      'Pot ponastavljena. Naslednje sporočilo gre poplavno in se nauči novo.';

  @override
  String get routing_forgetDonePathfinder => 'Pot ponastavljena.';

  @override
  String get routing_pathfinder => 'Kaj ve Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Ponovitelji, ki slišijo vas in ta stik, ter naučene poti tja in nazaj';

  @override
  String get path_direct => 'Neposredno — brez ponoviteljev';

  @override
  String get path_directSubtitle => 'Samo ko stik neposredno sliši ta radio';

  @override
  String get chat_kindFlood => 'poplavno';

  @override
  String get chat_kindDirect => 'neposredno';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'skokov',
      few: 'skoki',
      two: 'skoka',
      one: 'skok',
    );
    return 'po poti ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'V čakalni vrsti';

  @override
  String get chat_channelNoSign => 'Poslano · ni znaka, kdo je prejel';

  @override
  String chat_sentByItsClock(String time) {
    return 'poslano $time po uri pošiljatelja';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'Radio $name pošilja kratke kode ponoviteljev (1 bajt). Pathfinder se ne more naučiti poti do tega stika, dokler njegov radio ne uporablja 2-bajtnih kod.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Pošiljanje · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Ponovni poskus · $kind · poskus $attempt od $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Prejeto · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Prejeto v $attempt. poskusu · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Prejeto pozno · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Prejeto · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'poskusih',
      few: 'poskusih',
      two: 'poskusih',
      one: 'poskusu',
    );
    return 'Ni uspelo po $attempts $_temp0 · tapnite za ponovno pošiljanje';
  }

  @override
  String get chat_statusFailedShort =>
      'Ni uspelo · tapnite za ponovno pošiljanje';

  @override
  String get chat_resending => 'Ponovno pošiljanje';

  @override
  String get pathfinderHelp_title => 'Kaj počne Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'Vaš radio si za vsak stik zapomni eno pot. Ko sporočilo po tej poti ne prispe, ga MeshTrax namesto tega pošlje poplavno v celotno omrežje. Pathfinder posluša vse, kar radio sliši: oglašanje ponoviteljev, klepet na kanalih, sporočila drugih ljudi. Iz tega sestavlja zemljevid: kateri ponovitelji slišijo drug drugega, kateri slišijo vas in kateri slišijo posamezne vaše stike.';

  @override
  String get pathfinderHelp_how =>
      'Ko pošljete sporočilo, Pathfinder najprej poskusi svojo najboljšo pot, nato naslednjo najboljšo, poplavno pa ga pošlje šele v skrajnem primeru. Jantarna ikona poti označuje sporočilo, poslano po poti Pathfinderja.';

  @override
  String get pathfinderHelp_learning =>
      'Potrebuje čas. Nov zemljevid še ne ve ničesar, zato vaša sporočila sprva odhajajo poplavno, dokler se ne nauči poti. Po nekaj urah poslušanja na enem mestu začne ponujati poti in se z vsako dostavo ali neuspehom nauči več. Prvi dan od njega ne pričakujte veliko, po vsakem premiku na novo mesto pa spet manj.';

  @override
  String get pathfinderHelp_discover =>
      'Ko Pathfinder ni prepričan, kateri ponovitelji vas tukaj slišijo, pošlje eno kratko poizvedbo Discover (največ enkrat na 10 minut in le po neuspelem pošiljanju). Če ima radio GPS, si v tem telefonu zapomni, kateri ponovitelji so vas slišali na vsakem območju velikosti približno 500 m, nikoli pa vašega točnega položaja.';

  @override
  String get pathfinderHelp_off =>
      'Če Pathfinder izklopite, radio usmerja sporočila natanko tako kot prej.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Ne prikaži več';

  @override
  String get pathfinderHelp_ok => 'V redu';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Uči se poti iz vsega, kar radio sliši, in ko pošljete zasebno sporočilo, najprej poskusi najboljše. Jantarna ikona poti označuje sporočilo, poslano po poti Pathfinderja.';

  @override
  String get map_routeAndTrace => 'Pot in sledenje';

  @override
  String get map_pathfinderTrace => 'Sledenje tja in nazaj';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Tja po najboljši poti Pathfinderja, nazaj po njegovi najboljši povratni poti';

  @override
  String get map_routeBackMirrored =>
      'Povratna pot še ni znana — vrnitev po isti poti';

  @override
  String get map_traceHelpTitle => 'Gumbi za sledenje poti';

  @override
  String get map_traceHelpCustom => 'Ponovitelje vnesite ali izberite sami.';

  @override
  String get map_traceHelpRun =>
      'Pošlje sledenje prek ponoviteljev, ki ste jih tapnili, v eno smer.';

  @override
  String get map_traceHelpThereAndBack => 'Tja in nazaj';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Pošlje sledenje tja, nato nazaj prek istih ponoviteljev v obratnem vrstnem redu.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder izbere najboljšo pot prek zadnjih dveh tapnjenih ponoviteljev in najboljšo pot nazaj do vas. Rezultat Pathfinderja nauči, katere povezave res delujejo. Treba je tapniti dva ponovitelja.';

  @override
  String get map_traceHelpRemoveLast => 'Odstrani zadnji ponovitelj s poti.';

  @override
  String get map_traceHelpCancel =>
      'Ustavi sestavljanje sledenja. Prikazan je, preden tapnete katerikoli ponovitelj.';

  @override
  String get chat_resendingByRoute => 'Ponovno pošiljanje po nastavljeni poti';

  @override
  String get room_mute => 'Utišaj sobo';

  @override
  String get room_unmute => 'Prekliči utišanje sobe';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'član';

  @override
  String get room_roleReadOnly => 'samo za branje';

  @override
  String room_clockOff(int minutes) {
    return 'Ura sobe odstopa za približno $minutes min — časi sporočil so lahko napačni';
  }

  @override
  String get room_fixClock => 'Popravi uro';

  @override
  String get room_clockSyncSent => 'Sinhronizacija ure poslana sobi';

  @override
  String get room_readOnlyNotice =>
      'Samo za branje: soba ni sprejela vašega gesla, vaša sporočila ne bodo dosegla drugih članov.';

  @override
  String get room_postAnnouncement => 'Objavi obvestilo';

  @override
  String get room_postAnnouncementSubtitle =>
      'Pošlji sporočilo v imenu sobe vsem članom';

  @override
  String get room_announcementSent => 'Obvestilo objavljeno';

  @override
  String get room_announcementFailed => 'Objava obvestila ni uspela';

  @override
  String get room_users => 'Uporabniki sobe';

  @override
  String get room_usersSubtitle => 'Oglej si admine in nastavi vloge';

  @override
  String get room_usersAdminsNote =>
      'Soba navaja le svoje admine. Člani z geslom sobe niso prikazani.';

  @override
  String get room_usersLoadFailed => 'Seznama adminov ni bilo mogoče naložiti';

  @override
  String get room_setUserRole => 'Nastavi vlogo';

  @override
  String get room_removeAccess => 'Odstrani dostop';

  @override
  String get room_removeOnlyUnknown =>
      'Tega uporabnika ni med vašimi stiki — lahko ga le odstranite, ne spremenite.';

  @override
  String get room_roleUpdated => 'Vloga posodobljena';

  @override
  String get room_roleUpdateFailed => 'Sprememba vloge ni uspela';

  @override
  String get room_postsStored => 'Shranjene objave';

  @override
  String get room_postsDelivered => 'Dostavljene objave';

  @override
  String get room_reloadPosts => 'Znova naloži nedavne objave';

  @override
  String get room_reloadPostsExplain =>
      'Prosi sobo, naj znova pošlje nedavne objave (hrani do 32). Vprašani boste za geslo sobe. Obstoječa sporočila ostanejo.';

  @override
  String get room_reloadFailed => 'Sobe ni bilo mogoče ponastaviti na radiu';

  @override
  String get companionCli_title => 'Ukazna vrstica';

  @override
  String get companionCli_settingsSubtitle =>
      'Vnašajte besedilne ukaze za ta radio';

  @override
  String get companionCli_rebooting => 'Ponovni zagon radia…';

  @override
  String get companionCli_cancelled => 'Preklicano';

  @override
  String get companionCli_poweringOff => 'Izklapljanje radia…';

  @override
  String get companionCli_noReply => 'Radio se ne odziva. Poskusite znova.';

  @override
  String get companionCli_powerOffTitle => 'Želite izklopiti radio?';

  @override
  String get companionCli_powerOffBody =>
      'Ostane izklopljen, dokler ne pritisnete njegovega gumba ali ga ne priključite.';

  @override
  String get companionCli_powerOff => 'Izklopi';

  @override
  String get companionCli_quickBoard => 'Plošča';

  @override
  String get companionCli_quickWifiStatus => 'Stanje WiFi';

  @override
  String get companionCli_quickWifiAddress => 'Naslov WiFi';

  @override
  String get companionCli_helpBoard => 'Prikaže proizvajalca in model plošče.';

  @override
  String get companionCli_helpReboot => 'Znova zažene radio.';

  @override
  String get companionCli_helpPowerOff => 'Izklopi radio.';

  @override
  String get companionCli_helpSetPin =>
      'Nastavi PIN za seznanjanje Bluetooth. Velja po ponovnem zagonu.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Nastavi število ur, prištetih k UTC, za uro na lastnem zaslonu radia (-12 do +14).';

  @override
  String get companionCli_helpSetTx =>
      'Nastavi oddajno moč v dBm. Velja takoj.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Nastavi prag motenj v dB. 0 izklopi zaznavanje motenj.';

  @override
  String get companionCli_helpSetCad =>
      'Pred oddajanjem prisluhne drugim radiem (zaznavanje aktivnosti kanala).';

  @override
  String get companionCli_helpSetRxGain => 'Ojačan sprejem na radiih SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bajti na ponovitelja v poti: 0 = 1 bajt, 1 = 2 bajta, 2 = 3 bajti.';

  @override
  String get companionCli_helpWifiStatus =>
      'Prikaže, ali je radio v omrežju WiFi.';

  @override
  String get companionCli_helpWifiIp => 'Prikaže naslov radia v omrežju WiFi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Nastavi ime omrežja WiFi. Velja po ponovnem zagonu.';

  @override
  String get companionCli_helpWifiPwd =>
      'Nastavi geslo WiFi. Velja po ponovnem zagonu.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Vklopi (1) ali izklopi (0) WiFi. Velja po ponovnem zagonu.';

  @override
  String get companionCli_helpWifiClear =>
      'Pozabi omrežje WiFi. Velja po ponovnem zagonu.';

  @override
  String get companionCli_remoteNoReply =>
      'Ni odgovora. Drugi radio potrebuje firmware 1.18 ali novejši in vam mora dovoliti uporabo svoje ukazne vrstice.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Poslano. Radio na ponovni zagon ali izklop ne odgovori.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name: poskus uporabe ukazne vrstice vašega radia: \"$command\". Ni bilo dovoljeno.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Poskus uporabe ukazne vrstice vašega radia: \"$command\". Ni bilo dovoljeno.';
  }

  @override
  String get contact_remoteCli => 'Dovoli oddaljeno ukazno vrstico';

  @override
  String get contact_remoteCliSubtitle =>
      'Temu stiku dovoli izvajanje ukazov na vašem radiu';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Dovolite, da $name upravlja vaš radio?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return 'Stik $name bo lahko spreminjal nastavitve vašega radia, bral vaše geslo WiFi, preimenoval radio ter ga znova zagnal ali izklopil. Dovolite to samo nekomu, ki mu popolnoma zaupate.';
  }

  @override
  String get contact_remoteCliAllow => 'Dovoli';

  @override
  String get connection_secondApp =>
      'S tem radiem je povezana druga aplikacija. Sporočila in nastavitve se lahko pomešajo. Zaprite drugo aplikacijo.';

  @override
  String get wifi_title => 'WiFi';

  @override
  String get wifi_settingsSubtitle => 'Omrežje, geslo in povezava';

  @override
  String get wifi_use => 'Uporabi WiFi';

  @override
  String get wifi_networkName => 'Ime omrežja';

  @override
  String get wifi_password => 'Geslo';

  @override
  String get wifi_passwordUnchanged => 'Nespremenjeno';

  @override
  String get wifi_showPassword => 'Prikaži geslo';

  @override
  String get wifi_nameMissing => 'Vnesite ime omrežja';

  @override
  String get wifi_nameTooLong => 'Ime omrežja je predolgo (največ 32 bajtov)';

  @override
  String get wifi_passwordTooLong => 'Geslo je predolgo (največ 63 bajtov)';

  @override
  String get wifi_savedRestart =>
      'Shranjeno. Spremembe WiFi začnejo veljati po ponovnem zagonu radia.';

  @override
  String get wifi_forget => 'Pozabi omrežje';

  @override
  String get wifi_forgetConfirm =>
      'Želite pozabiti to omrežje WiFi? Radio po ponovnem zagonu preneha uporabljati WiFi.';

  @override
  String wifi_notAccepted(String reply) {
    return 'Radio tega ni sprejel: $reply';
  }

  @override
  String get wifi_noReply => 'Radio se ne odziva. Poskusite znova.';

  @override
  String get wifi_restartTitle => 'Želite znova zagnati radio?';

  @override
  String get wifi_later => 'Pozneje';

  @override
  String get wifi_loadFailed =>
      'Nastavitev WiFi ni bilo mogoče prebrati iz radia.';

  @override
  String wifi_connectedTo(String address) {
    return 'Povezano · $address';
  }

  @override
  String get wifi_notConnected => 'Ni povezave z WiFi';

  @override
  String wifi_portNote(int port) {
    return 'Aplikacije v istem omrežju se lahko povežejo na vratih $port';
  }

  @override
  String get wifi_connectOverWifi => 'Poveži se prek WiFi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax bo prekinil povezavo s tem radiem in odprl zaslon TCP z izpolnjenim naslovom $address in vrati $port. Tam tapnite \"Poveži se\".';
  }

  @override
  String get wifi_noteRestart =>
      'Spremembe začnejo veljati po ponovnem zagonu radia.';

  @override
  String get wifi_noteSecurity =>
      'Kdorkoli v vašem omrežju WiFi se lahko poveže z radiem na vratih 5000. Za to ni gesla.';

  @override
  String get wifi_noteBattery =>
      'WiFi ne pusti radiu spati, zato se baterija hitreje prazni.';

  @override
  String get wifi_noteWrongPassword =>
      'Če je geslo napačno, radio poskuša znova vsakih nekaj sekund. Bluetooth še naprej deluje.';

  @override
  String get room_selfDemoteWarning =>
      'Spreminjate svoj lastni dostop. Če se odpoveste vlogi admina, vam jo lahko vrne le konzola sobe.';

  @override
  String get scanner_offlineMaps => 'Zemljevidi brez povezave';

  @override
  String get appSettings_offlineMaps => 'Zemljevidi brez povezave';

  @override
  String get appSettings_offlineMapsNone => 'Nič preneseno';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regij',
      few: '$count regije',
      two: '$count regiji',
      one: '$count regija',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count območij pomorskih kart',
      few: '$count območja pomorskih kart',
      two: '$count območji pomorskih kart',
      one: '$count območje pomorskih kart',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na voljo je $count posodobitev',
      few: 'Na voljo so $count posodobitve',
      two: 'Na voljo sta $count posodobitvi',
      one: 'Na voljo je $count posodobitev',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Prenašaj samo prek Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Prenosi čakajo na Wi‑Fi';

  @override
  String get offlineMaps_title => 'Zemljevidi brez povezave';

  @override
  String get offlineMaps_tabMaps => 'Zemljevidi';

  @override
  String get offlineMaps_tabCharts => 'Pomorske karte';

  @override
  String get offlineMaps_chartsNotice => 'Ni za navigacijo · Zakaj?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Predlagano · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Območja kart po obalah';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count območij',
      few: '$count območja',
      two: '$count območji',
      one: '$count območje',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Preneseno: $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Izbrano: $count';
  }

  @override
  String get offlineMaps_selectAll => 'Izberi vse';

  @override
  String get offlineMaps_clearSelection => 'Počisti';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Tudi v: $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Še ni na voljo';

  @override
  String get offlineMaps_chartsHint =>
      'Pomorske karte NOAA izberete po obalah na zavihku \"Pomorske karte\".';

  @override
  String offlineMaps_chartsName(String area) {
    return 'Pomorske karte NOAA – $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count območij',
      few: '$count območja',
      two: '$count območji',
      one: '$count območje',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Preneseno';

  @override
  String get offlineMaps_refresh => 'Preveri nove zemljevide';

  @override
  String get offlineMaps_loading => 'Nalaganje razpoložljivih zemljevidov…';

  @override
  String get offlineMaps_serverError => 'Strežnik zemljevidov ni dosegljiv';

  @override
  String get offlineMaps_unavailable => 'Zemljevidi še niso na voljo';

  @override
  String get offlineMaps_unavailableHint => 'Poskusite znova pozneje.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Pomorske karte NOAA še niso na voljo';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Prikazan je seznam z dne $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Posodobite MeshTrax za najnovejše zemljevide.';

  @override
  String get offlineMaps_world => 'Svet';

  @override
  String get offlineMaps_suggested => 'Predlagano';

  @override
  String get offlineMaps_regions => 'Regije';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regije: $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return 'Znotraj: $count';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size zemljevidov brez povezave v tej napravi';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size zemljevidov brez povezave na kartici SD';
  }

  @override
  String get offlineMaps_storeOn => 'Shramba zemljevidov';

  @override
  String get offlineMaps_storeOnCard => 'Kartica SD';

  @override
  String get offlineMaps_storeOnPhone => 'Ta telefon';

  @override
  String offlineMaps_spaceFree(String size) {
    return 'Prosto: $size';
  }

  @override
  String get offlineMaps_cardNotIn => 'Ni v telefonu';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Premikanje zemljevidov na kartico SD: $done od $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Premikanje zemljevidov v ta telefon: $done od $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Zemljevidi so kopirani. Zaprite MeshTrax in ga znova odprite, da dokončate premik.';

  @override
  String get offlineMaps_moveWaiting =>
      'Zemljevidi so kopirani. Za dokončanje premika počakajte, da se prenosi zemljevidov končajo, ali jih prekličite, nato zaprite MeshTrax in ga znova odprite.';

  @override
  String get offlineMaps_moveReopen =>
      'Zaprite MeshTrax in ga znova odprite, da boste zemljevide shranjevali v ta telefon.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Ni dovolj prostora za premik zemljevidov: potrebno $needed, prosto $free.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Ni dovolj prostora za prenos: potrebno $needed, prosto $free.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Premik zemljevidov se je ustavil: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'Kartice SD z vašimi zemljevidi ni v telefonu. Vstavite jo nazaj in znova odprite MeshTrax ali pa zemljevide shranjujte v ta telefon.';

  @override
  String get offlineMaps_cardTakenOut =>
      'Kartica SD z vašimi zemljevidi je bila odstranjena. Vstavite jo nazaj, nato zaprite MeshTrax in ga znova odprite.';

  @override
  String get offlineMaps_cardBack =>
      'Kartica SD je spet vstavljena. Zaprite MeshTrax in ga znova odprite, da boste uporabljali njene zemljevide.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Prenosi čakajo: kartica SD z vašimi zemljevidi je odstranjena.';

  @override
  String offlineMaps_updates(int count) {
    return 'Posodobitve ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Posodobi vse ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Prenašanje';

  @override
  String get offlineMaps_update => 'Posodobi';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Preneseno $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Na voljo je posodobitev';

  @override
  String get offlineMaps_otherFiles => 'Druge datoteke zemljevidov';

  @override
  String get offlineMaps_emptyTitle => 'Še ni zemljevidov brez povezave';

  @override
  String get offlineMaps_emptyBody =>
      'Prenesite regijo, da boste zemljevid lahko uporabljali brez povezave.';

  @override
  String get offlineMaps_findMaps => 'Poišči zemljevide';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Želite izbrisati $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'S tem sprostite $size. Pozneje jo lahko znova prenesete.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'S tem sprostite $size. Ni v katalogu zemljevidov, zato ga ni mogoče znova prenesti.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name izbrisano';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done od $total';
  }

  @override
  String get offlineMaps_kindMap => 'Zemljevid';

  @override
  String get offlineMaps_kindMapDetail =>
      'Ulice, poti in kraji iz OpenStreetMap';

  @override
  String get offlineMaps_kindContours => 'Plastnice';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Višinske črte, uporabljajo se tudi za neposredno vidljivost';

  @override
  String get offlineMaps_kindUsgs => 'Topografski zemljevid USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Poti, potoki, rezervati';

  @override
  String get offlineMaps_kindTerrain => 'Senčenje reliefa';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Hribi in gore, osenčeni pod zemljevidom';

  @override
  String get offlineMaps_kindCharts => 'Pomorske karte NOAA';

  @override
  String get offlineMaps_usOnly => 'Samo Združene države';

  @override
  String offlineMaps_download(String size) {
    return 'Prenesi $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Prenesi';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Velik prenos ($size). Uporabite Wi‑Fi in pustite napravo na polnjenju.';
  }

  @override
  String get offlineMaps_waiting => 'Čakanje…';

  @override
  String get offlineMaps_checking => 'Preverjanje prenosa…';

  @override
  String get offlineMaps_retrying => 'Ponovni poskus…';

  @override
  String offlineMaps_failed(String error) {
    return 'Prenos ni uspel: $error';
  }

  @override
  String get offlineMaps_pause => 'Začasno ustavi';

  @override
  String get offlineMaps_resume => 'Nadaljuj';

  @override
  String get offlineMaps_deleteRegion => 'Izbriši regijo';

  @override
  String get offlineMaps_notInCatalogue => 'Ni na voljo za to regijo';

  @override
  String get offlineMaps_notificationRunning => 'Prenašanje';

  @override
  String get offlineMaps_notificationPaused => 'Prenos začasno ustavljen';

  @override
  String get offlineMaps_notificationFailed => 'Prenos ni uspel';

  @override
  String get map_notForNavigation => 'Ni za navigacijo';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax te karte izriše iz podatkov NOAA, da lažje vidite vodo okoli svojih radiev in načrtujete. To niso uradne karte. Ne plujte po njih.';

  @override
  String get map_chartsNoticeWhy => 'Zakaj:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Zastarijo. NOAA svoje karte nenehno popravlja; prenesena karta ostane taka, dokler je ne posodobite v \"Zemljevidi brez povezave\".';

  @override
  String get map_chartsNoticeLeftOut =>
      'Nekaj izpustijo. Veliko simbolov, sektorjev luči in opomb ni izrisanih, nekatere oznake pa se pokažejo šele ob povečavi.';

  @override
  String get map_chartsNoticePositions =>
      'Položaji so lahko napačni ali stari. GPS se lahko zmoti za 10 m (30 ft) ali več, vozlišče pa je samo tam, kjer se je nazadnje javilo.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax ni certificiran kartni ploter.';

  @override
  String get map_chartsNoticeUse =>
      'Za navigacijo uporabljajte uradne, posodobljene karte NOAA (papirnate ali NOAA ENC v certificiranem kartnem ploterju) z najnovejšimi Obvestili pomorščakom.';

  @override
  String get map_downloadForDetail => 'Prenesite regijo za podrobnosti';

  @override
  String get map_noCharts => 'Tu ni pomorskih kart';

  @override
  String get map_myLocation => 'Moja lokacija';

  @override
  String get map_zoomIn => 'Povečaj';

  @override
  String get map_zoomOut => 'Pomanjšaj';

  @override
  String get gps_on => 'GPS vklopljen';

  @override
  String get gps_off => 'GPS izklopljen';

  @override
  String get gps_noPosition =>
      'Položaja še ni. Na prostem lahko prvi traja nekaj minut.';

  @override
  String get gps_position => 'Položaj';

  @override
  String get gps_altitude => 'Nadmorska višina';

  @override
  String get gps_turnOnTitle => 'Želite vklopiti GPS?';

  @override
  String get gps_turnOnBody =>
      'GPS radia je izklopljen. Določitev položaja lahko traja nekaj minut.';

  @override
  String get gps_turnOn => 'Vklopi';

  @override
  String get gps_notNow => 'Ne zdaj';

  @override
  String get map_zoomInForCharts => 'Povečajte za prikaz pomorskih kart';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Prenesi $region · $size';
  }

  @override
  String get mapLayers_title => 'Plasti zemljevida';

  @override
  String get mapLayers_mapType => 'Vrsta zemljevida';

  @override
  String get mapLayers_standard => 'Standardni';

  @override
  String get mapLayers_usgs => 'Topografski USGS';

  @override
  String get mapLayers_charts => 'Pomorske karte';

  @override
  String get mapLayers_notDownloaded => 'Ni preneseno';

  @override
  String get mapLayers_details => 'Podrobnosti zemljevida';

  @override
  String get mapLayers_contours => 'Plastnice';

  @override
  String get mapLayers_hillShading => 'Senčenje reliefa';

  @override
  String get mapLayers_places => 'Kraji';

  @override
  String get mapLayers_parks => 'Parki';

  @override
  String get mapLayers_dark => 'Temni zemljevid';

  @override
  String get mapLayers_downloadedAreas => 'Prenesena območja';

  @override
  String get mapLayers_nodes => 'Vozlišča';

  @override
  String get mapLayers_pins => 'Žebljički';

  @override
  String get mapLayers_guessed => 'Predpostavljeni';

  @override
  String get mapLayers_moreFilters => 'Več filtrov';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Nazadnje viden, predpona ključa, prekrivanja';

  @override
  String get map_legend => 'Legenda';

  @override
  String get scanner_map => 'Zemljevid';

  @override
  String get structured_openMap => 'Odpri zemljevid';

  @override
  String get structured_addToCalendar => 'Dodaj v koledar';

  @override
  String get structured_details => 'Podrobnosti';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Dogodek';

  @override
  String get structured_notice => 'Obvestilo';

  @override
  String get structured_repeaterStatus => 'Stanje repetitorjev';

  @override
  String get repeaterStatus_stateCritical => 'kritičen';

  @override
  String get repeaterStatus_stateVeryLow => 'zelo nizek';

  @override
  String get repeaterStatus_stateLow => 'nizek';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'čaka na svoj oglas';

  @override
  String get repeaterStatus_unreachable => 'nedosegljiv';

  @override
  String get repeaterStatus_noReading => 'ni meritve';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'ponavljanje vklop.';

  @override
  String get repeaterStatus_repeatOff => 'ponavljanje izklop.';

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
    return 'naslednje poizvedovanje čez $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zgrešenih poizvedovanj',
      few: '$count zgrešena poizvedovanja',
      two: '$count zgrešeni poizvedovanji',
      one: '$count zgrešeno poizvedovanje',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'bil $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'zadnja stopnja $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'za $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'meritev $value prezrta';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Stran $page od $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Samo simulacija';

  @override
  String get structured_allDay => 'Ves dan';

  @override
  String get structured_calendarFailed => 'Koledarja ni bilo mogoče odpreti';

  @override
  String get structured_today => 'Danes';

  @override
  String get structured_tomorrow => 'Jutri';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Čez $count dni',
      few: 'Čez $count dni',
      two: 'Čez $count dneva',
      one: 'Čez $count dan',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Preteklo';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Dan $day od $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dni',
      few: '$count dni',
      two: '$count dneva',
      one: '$count dan',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Datum konca';

  @override
  String get dialog_eventSameDay => 'Isti dan';

  @override
  String get structured_map => 'Zemljevid';

  @override
  String get structured_navigate => 'Navigiraj';

  @override
  String get route_otherApp => 'Odpri v drugi aplikaciji';

  @override
  String get navigate_otherApp => 'Druga aplikacija';

  @override
  String get navigate_showDownload => 'Pokaži prenos';

  @override
  String get navigate_pickStart => 'Izberi začetek';

  @override
  String navigate_routingMissing(String region) {
    return 'Poti brez povezave za $region niso v tem telefonu.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Prenos je velik $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Za to območje še ni poti brez povezave.';

  @override
  String get navigate_noPosition =>
      'Ni položaja GPS. Izberite začetek na zemljevidu ali uporabite drugo aplikacijo.';

  @override
  String get structured_channel => 'Kanal';

  @override
  String get structured_contact => 'Stik';

  @override
  String get structured_room => 'Soba';

  @override
  String get structured_repeater => 'Ponovitelj';

  @override
  String get structured_sensor => 'Senzor';

  @override
  String get structured_joinChannel => 'Pridruži se kanalu';

  @override
  String get structured_addContact => 'Dodaj stik';

  @override
  String get structured_addRoom => 'Dodaj sobo';

  @override
  String get structured_addRepeater => 'Dodaj ponovitelja';

  @override
  String get structured_addSensor => 'Dodaj senzor';

  @override
  String get structured_open => 'Odpri klepet';

  @override
  String get structured_added => 'Dodano';

  @override
  String get tray_add => 'Dodaj';

  @override
  String get tray_myLocation => 'Moja lokacija';

  @override
  String get tray_pointOnMap => 'Točka na zemljevidu';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Dogodek';

  @override
  String get tray_notice => 'Obvestilo';

  @override
  String get tray_noRadioPosition =>
      'Vaš radio še nima položaja. Izberite ga na zemljevidu.';

  @override
  String get location_sendPositionOnly => 'Samo položaj';

  @override
  String get location_sendWithMotion =>
      'Položaj, smer, hitrost in nadmorska višina';

  @override
  String get location_time => 'Čas';

  @override
  String get location_timeNow => 'Zdaj';

  @override
  String get location_motionNotKnown => 'Smer in hitrost še nista znani';

  @override
  String get add_title => 'Nov kanal ali stik';

  @override
  String get add_or => 'Ali';

  @override
  String get add_hashtagRow => 'Pridruži se hashtag kanalu';

  @override
  String get add_hashtagRowHelp => 'Vpišite njegovo ime za #';

  @override
  String get add_keyRow => 'Vnesi ime in ključ';

  @override
  String get add_keyRowHelp => 'Skrivni ključ kanala ali javni ključ stika';

  @override
  String get add_name => 'Ime';

  @override
  String get add_key => 'Ključ';

  @override
  String get add_keyInvalid => 'Ključ kanala ima 32 znakov, ključ stika 64.';

  @override
  String get add_typePerson => 'Oseba';

  @override
  String get add_box => 'Prilepi ali vpiši';

  @override
  String get add_boxHint =>
      'Povezava meshcore://, <key:type:name>, #hashtag ali ključ';

  @override
  String get add_paste => 'Prilepi';

  @override
  String get add_clipboardEmpty => 'Ni česa prilepiti.';

  @override
  String get add_unreadableTitle => 'Zaenkrat ni česa dodati';

  @override
  String get add_unreadable =>
      'Za stik: povezava meshcore://, <key:type:name>, kartica stika ali 64-mestni ključ. Za kanal: povezava meshcore://, #hashtag ali 32-mestni skrivni ključ z imenom kanala.';

  @override
  String get add_contactName => 'Ime (neobvezno)';

  @override
  String get add_scanInstructions => 'Skenirajte QR kodo stika ali kanala';

  @override
  String get add_scanUnreadable => 'Ta QR koda ni ne stik ne kanal.';

  @override
  String get copy_link => 'Kopiraj povezavo';

  @override
  String get copy_asText => 'Kopiraj kot besedilo';

  @override
  String get share_asText => 'Kot besedilo';

  @override
  String get dialog_insert => 'Vstavi';

  @override
  String get dialog_eventTitle => 'Naslov';

  @override
  String get dialog_eventDate => 'Datum';

  @override
  String get dialog_eventStart => 'Začetek';

  @override
  String get dialog_eventEnd => 'Konec';

  @override
  String get dialog_eventNoEnd => 'Brez časa konca';

  @override
  String get dialog_eventPlace => 'Kraj (neobvezno)';

  @override
  String get dialog_pickOnMap => 'Izberi na zemljevidu';

  @override
  String get dialog_sosTitle => 'Pošlji SOS';

  @override
  String get dialog_sosText => 'Kaj se je zgodilo?';

  @override
  String get sos_alsoPublic => 'Pošlji tudi v Public';

  @override
  String get sos_alsoPublicHint =>
      'Vsak v dosegu ga lahko prebere, tudi vaš položaj. Pošlje se enkrat.';

  @override
  String get sos_askingRadio => 'Radio sprašujemo za položaj…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Položaj radia od $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Ni novega položaja. Zadnji znani $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown => 'Zadnji znani položaj, čas neznan.';

  @override
  String get sos_positionTyped =>
      'Vaš lastni položaj: vsaka ponovitev ga pošlje.';

  @override
  String get sos_repeats =>
      'Ponavlja se vsaki 2 min z vašim položajem, dokler ga ne prekličete; po »Razumem« vsakih 5 min.';

  @override
  String get sos_publicOnce => 'V Public gre enkrat.';

  @override
  String get sos_traxOnly => 'Način TRAX: slišijo ga le radii TRAX.';

  @override
  String sos_replacesOther(String chat) {
    return 'S tem se prekliče vaš SOS v $chat.';
  }

  @override
  String get sos_active => 'Vaš SOS je aktiven';

  @override
  String sos_lastSent(String time) {
    return 'Nazadnje poslano $time';
  }

  @override
  String get sos_waitingForRadio => 'Čaka na radio, da ga pošlje';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Razumem ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Še nobenega »Razumem«';

  @override
  String get sos_cancel => 'Prekliči SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Vsi v $chat dobijo »SOS cancelled«.';
  }

  @override
  String get sos_keep => 'Obdrži SOS';

  @override
  String get sos_cancelPending =>
      'SOS preklican. Pošlje se, ko se radio poveže.';

  @override
  String sos_stopped(String time) {
    return 'SOS se je ustavil, ko se je MeshTrax zaprl. Nazadnje poslano $time.';
  }

  @override
  String get sos_sendAgain => 'Pošlji znova';

  @override
  String get sos_gotIt => 'Razumem';

  @override
  String sos_updated(String time) {
    return 'Posodobljeno $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Preklicano $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Poslano $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Vaš SOS je aktiven · nazadnje poslano $time';
  }

  @override
  String get sos_activeWaiting => 'Vaš SOS je aktiven · čaka na radio';

  @override
  String get sos_stoppedSendAgain => 'Vaš SOS se je ustavil · Pošlji znova';

  @override
  String get sos_cancelledWaiting => 'SOS preklican · čaka na radio';

  @override
  String get sos_dndStepsSamsung =>
      'Nastavitve se odprejo na strani »Ne moti«. Tapnite »Obvestila aplikacij«, nato »Dodaj aplikacije«, izberite MeshTrax in vklopite samo »Opozorila SOS«.';

  @override
  String get sos_dndStepsOther =>
      'Nastavitve se odprejo na strani »Opozorila SOS«: vklopite »Preglasi način Ne moti«. Če vaš telefon tam nima takega stikala, odprite »Ne moti«, poiščite aplikacije, ki lahko prekinjajo, dodajte MeshTrax in vklopite »Opozorila SOS«.';

  @override
  String get notification_sosChannel => 'Opozorila SOS';

  @override
  String get notification_sosChannelDescription =>
      'SOS, poslan vam ali v klepet, v katerem ste';

  @override
  String notification_sosFrom(String name) {
    return 'SOS od $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return '$name je preklical(a) SOS';
  }

  @override
  String get notification_mySosChannel => 'Vaš SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Vaš lastni SOS, dokler je aktiven';

  @override
  String get appSettings_sosAlerts => 'Opozorila SOS';

  @override
  String get appSettings_sosAlways =>
      'SOS vedno opozori, tudi v utišanem klepetu ali z izklopljenimi obvestili o sporočilih.';

  @override
  String get appSettings_sosThroughDnd => 'Zazvoni tudi v načinu Ne moti.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Način Ne moti ga utiša. Tapnite, da ga prepustite.';

  @override
  String get appSettings_sosBlocked =>
      'Telefon ima opozorila SOS izklopljena. Tapnite, da jih vklopite.';

  @override
  String get appSettings_sosApple =>
      'Načini zbranosti in tihi način ga na tej napravi še vedno lahko utišajo.';

  @override
  String get appSettings_sosOff =>
      'Obvestila so izklopljena, zato tudi opozorila SOS.';

  @override
  String get dialog_noticeTitle => 'Obvestilo';

  @override
  String get dialog_noticeText => 'Kaj morajo vsi vedeti?';

  @override
  String get dialog_labelTitle => 'Točka na zemljevidu';

  @override
  String get dialog_note => 'Opomba (neobvezno)';

  @override
  String get paste_convertLocation =>
      'Videti je kot povezava do zemljevida. Jo želite pretvoriti v lokacijo?';

  @override
  String get paste_convertEvent =>
      'Videti je kot dogodek, deljen iz koledarja. Ga želite pretvoriti v dogodek?';

  @override
  String get paste_convert => 'Pretvori';

  @override
  String get paste_resolveFailed => 'Povezave ni bilo mogoče razrešiti';

  @override
  String get paste_shortLinkNoPosition =>
      'Ta kratka povezava ne vsebuje položaja. Odprite jo v aplikaciji za zemljevide in kopirajte koordinate.';

  @override
  String get pinned_dismiss => 'Zapri';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Se želite pridružiti kanalu $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Želite dodati $name med stike?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Že ste v $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Pridružili ste se $name';
  }

  @override
  String get map_pickPositionHint => 'Tapnite zemljevid, da izberete položaj';

  @override
  String get map_legendMesh => 'Omrežje mesh';

  @override
  String get chartLegend_title => 'Simboli pomorskih kart';

  @override
  String get chartLegend_sectionBuoys => 'Boje in stalne oznake';

  @override
  String get chartLegend_sectionLights => 'Luči';

  @override
  String get chartLegend_sectionHazards => 'Nevarnosti';

  @override
  String get chartLegend_sectionTides => 'Plimovanje in tokovi';

  @override
  String get chartLegend_sectionDepths => 'Globine in dno';

  @override
  String get chartLegend_sectionAreas => 'Območja, pasovi in črte';

  @override
  String get chartLegend_sectionLandmarks => 'Orientacijske točke';

  @override
  String get chartLegend_sectionAbbreviations => 'Okrajšave';

  @override
  String get chartLegend_chartNo1 => 'Vsi simboli: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Zelena valjasta boja';

  @override
  String get chartLegend_portBuoyHint =>
      'Ob vplutju z morja jo pustite na levi';

  @override
  String get chartLegend_starboardBuoy => 'Rdeča stožčasta boja';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Ob vplutju jo pustite na desni: ob vračanju z morja je rdeča desno';

  @override
  String get chartLegend_junctionBuoy => 'Boja s pasovi';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Razcep kanala: upoštevajte barvo njenega zgornjega pasu';

  @override
  String get chartLegend_safeWaterBuoy => 'Rdeče-beli pasovi';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Varna voda vse naokoli, pogosto ob vhodu v kanal';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Črno-rdeči pasovi';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Majhna nevarnost z varno vodo okoli: ostanite stran';

  @override
  String get chartLegend_specialBuoy => 'Rumena boja';

  @override
  String get chartLegend_specialBuoyHint =>
      'Posebni namen, ne za plovbo: sidrišče, kabel, raziskave';

  @override
  String get chartLegend_cardinalBuoy => 'Črno-rumena';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Kardinalna oznaka: obplujte jo na strani, po kateri je poimenovana (v ZDA redka)';

  @override
  String get chartLegend_mooringBuoy => 'Privezna boja';

  @override
  String get chartLegend_portBeacon => 'Zelena kvadratna dnevna oznaka';

  @override
  String get chartLegend_portBeaconHint =>
      'Kot zelena boja: ob vplutju jo pustite na levi';

  @override
  String get chartLegend_starboardBeacon => 'Rdeča trikotna dnevna oznaka';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Kot rdeča boja: ob vplutju jo pustite na desni';

  @override
  String get chartLegend_otherBeacon => 'Rombasta dnevna oznaka';

  @override
  String get chartLegend_otherBeaconHint =>
      'Informacija ali opozorilo, ne stran kanala';

  @override
  String get chartLegend_beaconTower =>
      'Svetilniški stolp ali konstrukcija oznake';

  @override
  String get chartLegend_topmark => 'Vršna oznaka';

  @override
  String get chartLegend_topmarkHint =>
      'Oblika na vrhu oznake dopolni njen pomen';

  @override
  String get chartLegend_light => 'Luč';

  @override
  String get chartLegend_lightHint =>
      'Škrlatni blisk označuje luč; njena oznaka pove, kako utripa';

  @override
  String get chartLegend_lightExample => 'Bliskajoča zelena, vsake 4 sekunde';

  @override
  String get chartLegend_lightExampleHint =>
      'Oznaka luči: ritem, barva, nato perioda';

  @override
  String get chartLegend_lightFixed => 'Stalna';

  @override
  String get chartLegend_lightFixedHint => 'Neprekinjena luč';

  @override
  String get chartLegend_lightFlashing => 'Bliskajoča';

  @override
  String get chartLegend_lightFlashingHint => 'Kratki bliski, vmes daljša tema';

  @override
  String get chartLegend_lightGroup => 'Skupinsko bliskajoča';

  @override
  String get chartLegend_lightGroupHint =>
      'Bliski v skupinah, tukaj po 2, nato tema';

  @override
  String get chartLegend_lightComposite => 'Sestavljena skupinska';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 bliska, nato 1: označuje razcep kanala';

  @override
  String get chartLegend_lightQuick => 'Hitra';

  @override
  String get chartLegend_lightQuickHint => 'Približno en blisk na sekundo';

  @override
  String get chartLegend_lightIsophase => 'Izofazna';

  @override
  String get chartLegend_lightIsophaseHint => 'Enako dolgo svetloba in tema';

  @override
  String get chartLegend_lightOcculting => 'Prekinjajoča';

  @override
  String get chartLegend_lightOccultingHint => 'Dlje sveti, kot je temno';

  @override
  String get chartLegend_lightMorse => 'Morsejeva koda A';

  @override
  String get chartLegend_lightMorseHint => 'Kratko, dolgo: varna voda';

  @override
  String get chartLegend_lightAlternating => 'Izmenična';

  @override
  String get chartLegend_lightAlternatingHint => 'Menja barvo';

  @override
  String get chartLegend_lightColours => 'Bela, rdeča, zelena, rumena';

  @override
  String get chartLegend_lightPeriod => 'Perioda';

  @override
  String get chartLegend_lightPeriodHint => 'Sekunde za en cel cikel';

  @override
  String get chartLegend_rock => 'Podvodna skala';

  @override
  String get chartLegend_rockHint => 'Vedno pod vodo, a je lahko plitvo';

  @override
  String get chartLegend_rockAwash => 'Skala v višini gladine';

  @override
  String get chartLegend_rockAwashHint => 'Ob oseki tik pod površjem';

  @override
  String get chartLegend_rockCovers => 'Skala, ki jo voda zaliva in odkriva';

  @override
  String get chartLegend_rockCoversHint => 'Ob oseki vidna, ob plimi pod vodo';

  @override
  String get chartLegend_wreckDangerous => 'Nevarna razbitina';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Dovolj plitvo, da vanjo zadenete';

  @override
  String get chartLegend_wreck => 'Razbitina';

  @override
  String get chartLegend_wreckHint =>
      'Dovolj globoko za plovila na površju; ne sidrajte';

  @override
  String get chartLegend_wreckShowing => 'Štrleča razbitina';

  @override
  String get chartLegend_wreckShowingHint => 'Del je nad vodo';

  @override
  String get chartLegend_obstruction => 'Ovira';

  @override
  String get chartLegend_obstructionHint =>
      'Nekaj na dnu; njena globina, če je znana';

  @override
  String get chartLegend_foulGround => 'Nečisto dno';

  @override
  String get chartLegend_foulGroundHint =>
      'Varno za prehod, a ne sidrajte in ne lovite z vlečno mrežo';

  @override
  String get chartLegend_hazardArea => 'Rob nevarnega območja';

  @override
  String get chartLegend_hazardAreaHint =>
      'V njem so skale, razbitine ali ovire';

  @override
  String get chartLegend_pile => 'Kol ali steber';

  @override
  String get chartLegend_floodStream => 'Plimni tok';

  @override
  String get chartLegend_floodStreamHint => 'Plimovalni tok, ko voda narašča';

  @override
  String get chartLegend_ebbStream => 'Osečni tok';

  @override
  String get chartLegend_ebbStreamHint => 'Plimovalni tok, ko voda upada';

  @override
  String get chartLegend_current => 'Tok';

  @override
  String get chartLegend_currentHint =>
      'Teče v isto smer ne glede na plimovanje';

  @override
  String get chartLegend_rips => 'Tokovno valovanje ali vrtinci';

  @override
  String get chartLegend_ripsHint => 'Razburkana, vrtinčasta voda';

  @override
  String get chartLegend_breakers => 'Lomeči se valovi';

  @override
  String get chartLegend_breakersHint => 'Valovi, ki se lomijo nad plitvino';

  @override
  String get chartLegend_sounding => 'Globina';

  @override
  String get chartLegend_soundingHint => 'Globina ob povprečni oseki';

  @override
  String get chartLegend_depthContour => 'Izobata';

  @override
  String get chartLegend_depthContourHint => 'Njena oznaka pove globino';

  @override
  String get chartLegend_drying => 'Ob oseki suho';

  @override
  String get chartLegend_dredged => 'Poglobljen kanal';

  @override
  String get chartLegend_dredgedHint => 'Vzdrževan na prikazani globini';

  @override
  String get chartLegend_swept => 'Preiskano območje';

  @override
  String get chartLegend_sweptHint => 'Preverjeno prosto do prikazane globine';

  @override
  String get chartLegend_unsurveyed => 'Neizmerjeno';

  @override
  String get chartLegend_unsurveyedHint => 'Globine niso izmerjene';

  @override
  String get chartLegend_weed => 'Alge ali morska trava';

  @override
  String get chartLegend_restricted => 'Omejeno območje';

  @override
  String get chartLegend_restrictedHint =>
      'Vstop omejen; zobci kažejo navznoter';

  @override
  String get chartLegend_regulatedLimit => 'Meja reguliranega območja';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Sidrišče, kabelsko območje, strelišče in drugo: glejte oznako';

  @override
  String get chartLegend_greyLimit =>
      'Odlagališče, ribolovno območje ali gojišče';

  @override
  String get chartLegend_anchorage => 'Sidrišče';

  @override
  String get chartLegend_anchorBerth => 'Sidrno mesto';

  @override
  String get chartLegend_noAnchoring => 'Prepovedano sidranje';

  @override
  String get chartLegend_caution => 'Opozorilno območje';

  @override
  String get chartLegend_cautionHint => 'Tu bodite še posebej previdni';

  @override
  String get chartLegend_trafficLane => 'Plovni pas';

  @override
  String get chartLegend_trafficLaneHint =>
      'Velike ladje, v eno smer: prečkajte pod pravim kotom';

  @override
  String get chartLegend_separationZone => 'Ločilni pas';

  @override
  String get chartLegend_separationZoneHint =>
      'Med plovnimi pasovi: ne vplujte';

  @override
  String get chartLegend_precautionary => 'Območje posebne previdnosti';

  @override
  String get chartLegend_precautionaryHint =>
      'Ladje se tu zbližujejo: bodite previdni';

  @override
  String get chartLegend_fairway => 'Plovna pot';

  @override
  String get chartLegend_fairwayHint => 'Glavni kanal';

  @override
  String get chartLegend_track => 'Priporočena smer plovbe';

  @override
  String get chartLegend_ferry => 'Trajektna linija';

  @override
  String get chartLegend_leadingLine => 'Smernica';

  @override
  String get chartLegend_leadingLineHint =>
      'Poravnajte njeni dve oznaki, da ostanete v kanalu';

  @override
  String get chartLegend_cable => 'Podmorski kabel';

  @override
  String get chartLegend_cableHint => 'Ne sidrajte';

  @override
  String get chartLegend_pipeline => 'Podmorski cevovod';

  @override
  String get chartLegend_pipelineHint => 'Ne sidrajte';

  @override
  String get chartLegend_overhead => 'Nadzemni kabel';

  @override
  String get chartLegend_overheadHint =>
      'Njegova svetla višina je označena z VC';

  @override
  String get chartLegend_tower => 'Stolp';

  @override
  String get chartLegend_windTurbine => 'Vetrna turbina';

  @override
  String get chartLegend_chimney => 'Dimnik';

  @override
  String get chartLegend_mast => 'Drog ali antena';

  @override
  String get chartLegend_church => 'Cerkev ali zvonik';

  @override
  String get chartLegend_flagstaff => 'Drog za zastavo';

  @override
  String get chartLegend_dome => 'Kupola';

  @override
  String get chartLegend_landmark => 'Druga orientacijska točka';

  @override
  String get chartLegend_abbrAnch => 'Sidrišče';

  @override
  String get chartLegend_abbrWk => 'Razbitina';

  @override
  String get chartLegend_abbrBr => 'Lomeči se valovi';

  @override
  String get chartLegend_abbrWd => 'Alge';

  @override
  String get chartLegend_abbrVar => 'Magnetna deklinacija';

  @override
  String get chartLegend_abbrVc => 'Svetla višina pod mostom ali kablom';

  @override
  String get chartLegend_abbrTr => 'Stolp';

  @override
  String get chartLegend_abbrCh => 'Cerkev';

  @override
  String get chartLegend_abbrChy => 'Dimnik';

  @override
  String get chartLegend_abbrFs => 'Drog za zastavo';

  @override
  String get chartLegend_abbrTk => 'Rezervoar';

  @override
  String get chartLegend_abbrRBn => 'Radijski svetilnik';

  @override
  String get chartLegend_abbrCg => 'Postaja obalne straže';

  @override
  String get chartLegend_abbrRacon => 'Radarski odzivnik: viden na radarju';

  @override
  String get chartLegend_abbrFog =>
      'Signal za meglo: hupa, zvon, gong, piščal ali sirena';

  @override
  String get chartLegend_abbrVAis => 'Navidezna oznaka: vidna samo v AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return 'od $from do $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Globlje od $depth';
  }

  @override
  String get parkLegend_title => 'Simboli parkov in poti';

  @override
  String get parkLegend_campsite => 'Kamp';

  @override
  String get parkLegend_picnicSite => 'Prostor za piknik';

  @override
  String get parkLegend_shelter => 'Zavetje';

  @override
  String get parkLegend_toilets => 'Stranišča';

  @override
  String get parkLegend_drinkingWater => 'Pitna voda';

  @override
  String get parkLegend_parking => 'Parkirišče';

  @override
  String get parkLegend_viewpoint => 'Razgledišče';

  @override
  String get parkLegend_attraction => 'Znamenitost';

  @override
  String get parkLegend_gate => 'Vrata';

  @override
  String get parkLegend_telephone => 'Telefon';

  @override
  String get parkLegend_information => 'Informacijska tabla';

  @override
  String get parkLegend_guidepost => 'Smerokaz';

  @override
  String get roadLegend_title => 'Ceste, poti in črte';

  @override
  String get roadLegend_freeway => 'Avtocesta';

  @override
  String get roadLegend_majorRoad => 'Hitra ali glavna cesta';

  @override
  String get roadLegend_road => 'Cesta';

  @override
  String get roadLegend_track => 'Makadamska cesta ali kolovoz';

  @override
  String get roadLegend_trail => 'Pot';

  @override
  String get roadLegend_walkway => 'Pešpot ali kolesarska steza';

  @override
  String get roadLegend_interstate => 'Avtocesta Interstate';

  @override
  String get roadLegend_usRoute => 'Magistralna cesta ZDA';

  @override
  String get roadLegend_stateRoute => 'Cesta zvezne države';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Železnica';

  @override
  String get roadLegend_stream => 'Reka ali potok';

  @override
  String get roadLegend_contour => 'Plastnica';

  @override
  String get roadLegend_park => 'Meja parka';

  @override
  String get roadLegend_wilderness => 'Divjina ali narodni gozd';

  @override
  String get roadLegend_boundary => 'Meja zvezne države ali okrožja';

  @override
  String get dialog_noticeExpires => 'Poteče';

  @override
  String get dialog_noticeNoExpiry => 'Nikoli';

  @override
  String get dialog_noticeExpiryRequired =>
      'Izberite datum (v sobi je obvezen)';

  @override
  String get dialog_noticeExpiryTime => 'Ura';

  @override
  String get dialog_noticeEndOfDay => 'Konec dneva';

  @override
  String structured_until(String when) {
    return 'Velja do $when';
  }

  @override
  String get structured_expired => 'Poteklo';

  @override
  String get structured_announcement => 'Oznanilo';

  @override
  String structured_locationOf(String name) {
    return 'Lokacija: $name';
  }

  @override
  String get reaction_searchHint => 'Iskanje emojijev';

  @override
  String get reaction_noResults => 'Ni najdenih emojijev';

  @override
  String get share_qrAndLink => 'Deli QR kodo in povezavo';

  @override
  String get share_roomTitle => 'Deli sobo';

  @override
  String get share_contactTitle => 'Deli stik';

  @override
  String get share_roomInstructions =>
      'Skenirajte kodo, da dodate to sobo. Za prijavo boste potrebovali njeno geslo.';

  @override
  String get share_contactInstructions => 'Skenirajte kodo, da dodate ta stik.';

  @override
  String get clearChat_body =>
      'Izbriše sporočila iz tega klepeta v tej napravi. Nova sporočila bodo še naprej prihajala sem.';

  @override
  String get clearChat_olderThanDay => 'Starejša od 1 dneva';

  @override
  String get clearChat_olderThanWeek => 'Starejša od 1 tedna';

  @override
  String get clearChat_olderThanMonth => 'Starejša od 1 meseca';

  @override
  String get clearChat_everything => 'Vsa sporočila';

  @override
  String get chats_markAllRead => 'Označi vse kot prebrano';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Želite označiti $count klepetov kot prebrane?',
      few: 'Želite označiti $count klepete kot prebrane?',
      two: 'Želite označiti $count klepeta kot prebrana?',
      one: 'Želite označiti $count klepet kot prebran?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Označi';

  @override
  String get chats_nothingUnread => 'Ni neprebranih sporočil';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Želite označiti $count prikazanih klepetov kot prebrane?',
      few: 'Želite označiti $count prikazane klepete kot prebrane?',
      two: 'Želite označiti $count prikazana klepeta kot prebrana?',
      one: 'Želite označiti $count prikazani klepet kot prebran?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Vse';

  @override
  String get chats_filterUnread => 'Neprebrano';

  @override
  String get chats_filterChannels => 'Kanali';

  @override
  String get chats_filterPeople => 'Osebe';

  @override
  String get chats_filterRooms => 'Sobe';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Ni kanalov',
      'people': 'Ni klepetov z osebami',
      'rooms': 'Ni sob',
      'other': 'Ni klepetov',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Ni neprebranih kanalov',
      'people': 'Ni neprebranih klepetov z osebami',
      'rooms': 'Ni neprebranih sob',
      'other': 'Ni neprebranih klepetov',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Pokaži vse';

  @override
  String get chats_draft => 'Osnutek';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Utišan';

  @override
  String get chats_pin => 'Pripni';

  @override
  String get chats_unpin => 'Odpni';

  @override
  String get chats_pinned => 'Pripet';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pripnete lahko največ $count klepetov',
      few: 'Pripnete lahko največ $count klepete',
      two: 'Pripnete lahko največ $count klepeta',
      one: 'Pripnete lahko največ $count klepet',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Spremeni ikono';

  @override
  String get chatIcon_onlyHere => 'Samo v tem telefonu';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Ikone';

  @override
  String get chatIcon_photo => 'Fotografija';

  @override
  String get chatIcon_moreEmoji => 'Več emojijev';

  @override
  String get chatIcon_pickEmoji => 'Izberi emoji';

  @override
  String get chatIcon_choosePhoto => 'Izberi fotografijo';

  @override
  String get chatIcon_takePhoto => 'Posnemi fotografijo';

  @override
  String get chatIcon_remove => 'Odstrani ikono';

  @override
  String get chatIcon_cropTitle => 'Premakni in spremeni velikost';

  @override
  String get chatIcon_usePhoto => 'Uporabi fotografijo';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Stolp';

  @override
  String get chatIconName_radio => 'Radio';

  @override
  String get chatIconName_test => 'Test';

  @override
  String get chatIconName_signal => 'Signal';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Opozorilo';

  @override
  String get chatIconName_medical => 'Medicina';

  @override
  String get chatIconName_fire => 'Ogenj';

  @override
  String get chatIconName_quake => 'Potres';

  @override
  String get chatIconName_power => 'Elektrika';

  @override
  String get chatIconName_weather => 'Vreme';

  @override
  String get chatIconName_sun => 'Sonce';

  @override
  String get chatIconName_snow => 'Sneg';

  @override
  String get chatIconName_mountain => 'Gore';

  @override
  String get chatIconName_forest => 'Gozd';

  @override
  String get chatIconName_water => 'Voda';

  @override
  String get chatIconName_map => 'Zemljevid';

  @override
  String get chatIconName_flag => 'Zastava';

  @override
  String get chatIconName_camp => 'Tabor';

  @override
  String get chatIconName_waves => 'Valovi';

  @override
  String get chatIconName_sailing => 'Jadranje';

  @override
  String get chatIconName_anchor => 'Sidro';

  @override
  String get chatIconName_hike => 'Pohodništvo';

  @override
  String get chatIconName_vehicle => 'Vozilo';

  @override
  String get chatIconName_motorcycle => 'Motorno kolo';

  @override
  String get chatIconName_bicycle => 'Kolo';

  @override
  String get chatIconName_boat => 'Čoln';

  @override
  String get chatIconName_aircraft => 'Letalo';

  @override
  String get chatIconName_city => 'Mesto';

  @override
  String get chatIconName_home => 'Dom';

  @override
  String get chatIconName_group => 'Skupina';

  @override
  String get chatIconName_family => 'Družina';

  @override
  String get chatIconName_heart => 'Srce';

  @override
  String get chatIconName_star => 'Zvezda';

  @override
  String get chatIconName_chat => 'Klepet';

  @override
  String get chatIconName_news => 'Novice';

  @override
  String get chatIconName_event => 'Dogodek';

  @override
  String get chatIconName_fun => 'Zabava';

  @override
  String get chatIconName_book => 'Knjiga';

  @override
  String get chatIconName_code => 'Koda';

  @override
  String get contact_teleBlockedTitle => 'Blokira vaš radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Nastavitve zasebnosti vašega radia tega ne delijo z nikomer, zato $name tega ne dobi. Jih spremenite, da bodo to dobili stiki, ki jim to dovolite?';
  }

  @override
  String get contact_teleNotNow => 'Ne zdaj';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Vaš radio tega ne deli z nikomer ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Vaš radio to deli z vsemi ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Lahko pridobi vašo lokacijo';

  @override
  String get pathfinder_meshTitle => 'Drugo omrežje?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'Večina ponoviteljev, slišanih od povezave, je na zemljevidu Pathfinderja »$other«, ne »$graph«. Preklopite nanj?';
  }

  @override
  String get pathfinder_meshSwitch => 'Preklopi';

  @override
  String get pathfinder_meshKeep => 'Obdrži tega';

  @override
  String get pathfinder_graphNameTitle => 'Ime novega zemljevida';

  @override
  String get pathfinder_graphNameHint => 'Na primer Washington';

  @override
  String get pathfinder_graphCreate => 'Ustvari';

  @override
  String get route_pathPaved => 'Asfalt';

  @override
  String get route_pathDirt => 'Gramoz';

  @override
  String get route_pathHiking => 'Peš';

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
    return 'Cilj: $destination';
  }

  @override
  String get route_clear => 'Odstrani pot';

  @override
  String get route_finding => 'Iskanje poti…';

  @override
  String get route_none => 'Poti ni bilo mogoče najti';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Konča se $distance pred ciljem $destination, kjer zmanjka asfalta.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Konča se $distance pred ciljem $destination, kjer zmanjka ceste.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Konča se $distance pred ciljem $destination, kjer zmanjka poti.';
  }

  @override
  String get route_directions => 'Navodila za pot';

  @override
  String get route_here => 'Pot do tukaj';

  @override
  String route_destinationNow(String destination) {
    return 'Trenutni cilj: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Trenutni začetek: $start';
  }

  @override
  String get route_startNowYou => 'Trenutni začetek: vaš položaj';

  @override
  String route_from(String start) {
    return 'Začetek: $start';
  }

  @override
  String get route_fromYou => 'Začetek: vaš položaj';

  @override
  String get route_useMyPosition => 'Uporabi moj položaj';

  @override
  String get route_noHeights => 'Za to območje ni podatkov o višinah.';

  @override
  String get route_noHeightsHiking =>
      'Za to območje ni podatkov o višinah, zato čas ne upošteva vzponov.';

  @override
  String get route_options => 'Možnosti poti';

  @override
  String get route_optionsReset => 'Ponastavi';

  @override
  String get route_prefer => 'Prednost';

  @override
  String get route_dirtFastest => 'Najhitrejša';

  @override
  String get route_dirtBalanced => 'Srednje';

  @override
  String get route_dirtDirect => 'Najkrajša';

  @override
  String get route_dirtFastestHelp =>
      'Makadamske ceste samo tam, kjer so hitrejše.';

  @override
  String get route_dirtBalancedHelp =>
      'Makadamska cesta, kadar občutno skrajša pot.';

  @override
  String get route_dirtDirectHelp =>
      'Najkrajša pot, četudi po počasnih kolovozih.';

  @override
  String get route_avoid => 'Izogibaj se';

  @override
  String get route_avoidHighways => 'Avtoceste';

  @override
  String get route_avoidTolls => 'Cestnine';

  @override
  String get route_avoidFerries => 'Trajekti';

  @override
  String get route_hardestTrail => 'Najtežja pot';

  @override
  String get route_trailT1 => 'T1 Pohodništvo';

  @override
  String get route_trailT2 => 'T2 Gorsko pohodništvo';

  @override
  String get route_trailT3 => 'T3 Zahtevno gorsko pohodništvo';

  @override
  String get route_trailT4 => 'T4 Alpsko pohodništvo';

  @override
  String get route_trailT5 => 'T5 Zahtevno alpsko pohodništvo';

  @override
  String get route_trailT6 => 'T6 Težko alpsko pohodništvo';

  @override
  String get route_climbs => 'Vzponi';

  @override
  String get route_climbsAvoid => 'Čim manj';

  @override
  String get route_climbsSome => 'Zmerno';

  @override
  String get route_climbsAny => 'Vseeno';

  @override
  String get route_pace => 'Tempo';

  @override
  String get route_paceSlow => 'Počasen';

  @override
  String get route_paceNormal => 'Običajen';

  @override
  String get route_paceFast => 'Hiter';

  @override
  String get place_nrhp => 'Nacionalni register zgodovinskih krajev';

  @override
  String get place_textCredit => 'Besedilo: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Preberi na Wikipedii';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Iskanje krajev, naslovov ali koordinat';

  @override
  String get search_noPlaces =>
      'Za iskanje krajev prenesite »Zanimive točke«. Koordinate delujejo tudi brez njih.';

  @override
  String get search_noResults => 'Ni zadetkov';

  @override
  String search_near(String name) {
    return 'blizu $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Decimalne stopinje';

  @override
  String get coordFormat_degreesMinutes => 'Stopinje in minute';

  @override
  String get coordFormat_dms => 'Stopinje, minute, sekunde';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Lokator Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Vrh';

  @override
  String get poiKind_volcano => 'Ognjenik';

  @override
  String get poiKind_saddle => 'Sedlo';

  @override
  String get poiKind_pass => 'Prelaz';

  @override
  String get poiKind_spring => 'Izvir';

  @override
  String get poiKind_hotSpring => 'Termalni izvir';

  @override
  String get poiKind_waterfall => 'Slap';

  @override
  String get poiKind_cave => 'Jama';

  @override
  String get poiKind_arch => 'Naravni most';

  @override
  String get poiKind_glacier => 'Ledenik';

  @override
  String get poiKind_rock => 'Skala';

  @override
  String get poiKind_cliff => 'Pečina';

  @override
  String get poiKind_beach => 'Plaža';

  @override
  String get poiKind_trailhead => 'Izhodišče poti';

  @override
  String get poiKind_campground => 'Kamp';

  @override
  String get poiKind_picnicSite => 'Prostor za piknik';

  @override
  String get poiKind_hut => 'Koča';

  @override
  String get poiKind_shelter => 'Zavetje';

  @override
  String get poiKind_drinkingWater => 'Pitna voda';

  @override
  String get poiCaveat_spring => 'Lahko je presahnjen ali nevaren';

  @override
  String get poiCaveat_drinkingWater => 'Lahko je zaprta';

  @override
  String get poiKind_toilets => 'Stranišča';

  @override
  String get poiKind_viewpoint => 'Razgledišče';

  @override
  String get poiKind_attraction => 'Znamenitost';

  @override
  String get poiKind_observatory => 'Observatorij';

  @override
  String get poiKind_zoo => 'Živalski vrt';

  @override
  String get poiKind_themePark => 'Zabaviščni park';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Rudnik';

  @override
  String get poiKind_mineShaft => 'Rudniški jašek';

  @override
  String get poiKind_adit => 'Rudniški rov';

  @override
  String get poiKind_ghostTown => 'Mesto duhov';

  @override
  String get poiKind_ruins => 'Ruševine';

  @override
  String get poiKind_monument => 'Spomenik';

  @override
  String get poiKind_memorial => 'Spominsko obeležje';

  @override
  String get poiKind_fort => 'Utrdba';

  @override
  String get poiKind_historic => 'Zgodovinski kraj';

  @override
  String get poiKind_rangerStation => 'Postaja nadzornikov';

  @override
  String get poiKind_visitorCenter => 'Center za obiskovalce';

  @override
  String get poiKind_hospital => 'Bolnišnica';

  @override
  String get poiKind_police => 'Policija';

  @override
  String get poiKind_fireStation => 'Gasilska postaja';

  @override
  String get poiKind_emergencyPhone => 'Telefon za klic v sili';

  @override
  String get poiKind_fuel => 'Bencinski servis';

  @override
  String get poiKind_restArea => 'Počivališče';

  @override
  String get poiKind_travelCenter => 'Počivališče s storitvami';

  @override
  String get poiKind_museum => 'Muzej';

  @override
  String get poiKind_city => 'Mesto';

  @override
  String get poiKind_town => 'Naselje';

  @override
  String get poiKind_locality => 'Območje';

  @override
  String get poiKind_lake => 'Jezero';

  @override
  String get poiKind_river => 'Vodotok';

  @override
  String get poiKind_valley => 'Dolina';

  @override
  String get poiKind_range => 'Gorovje';

  @override
  String get poiKind_trail => 'Pot';

  @override
  String get poiKind_dirtRoad => 'Makadamska cesta';

  @override
  String get poiKind_road => 'Cesta';

  @override
  String get poiKind_address => 'Naslov';

  @override
  String get poiKind_place => 'Kraj';

  @override
  String get offlineMaps_kindRouting => 'Načrtovanje poti';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Po pohodniških poteh, makadamskih in asfaltiranih cestah';

  @override
  String get offlineMaps_kindPoi => 'Zanimive točke';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Kraji za iskanje, z opisi iz Wikipedie';

  @override
  String get offlineMaps_kindAddresses => 'Naslovi';

  @override
  String get offlineMaps_kindAddressesDetail => 'Hišni naslovi za iskanje';

  @override
  String get offlineMaps_useDrive => 'Uporabi pogon';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Zemljevidi s pogona $name, z dne $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Nazaj na internet';

  @override
  String get offlineMaps_keepOpen =>
      'Nameščanje s pogona. Pustite MeshTrax odprt.';

  @override
  String get offlineMaps_driveRemoved =>
      'Pogon je bil odstranjen. Spet so prikazani zemljevidi z interneta.';

  @override
  String get offlineMaps_readingDrive => 'Branje pogona…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Tam ni zemljevidov MeshTrax. Izberite mapo MeshTrax-maps na pogonu.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Pogona ni mogoče prebrati: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      'Želite ustaviti nameščanje s pogona?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Kar je že nameščeno, ostane v tej napravi.';

  @override
  String get offlineMaps_stopDrive => 'Ustavi';

  @override
  String get offlineMaps_keepInstalling => 'Nadaljuj';

  @override
  String offlineMaps_install(String size) {
    return 'Namesti $size';
  }

  @override
  String get offlineMaps_installTotal => 'Namesti';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Ta naprava ima novejše podatke o poteh kot pogon.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Podatki o poteh na pogonu ne pokrivajo vseh regij te naprave.';

  @override
  String get offlineMaps_kindWaterRouting => 'Načrtovanje poti po vodi';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Poti po vodi';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Poti po vodi. Prenese se tudi pomorska karta tega območja.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Poti po vodi. Posodobi se tudi pomorska karta tega območja.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'V pripravi za nove pomorske karte';

  @override
  String get map_search => 'Iskanje';

  @override
  String get map_fullScreen => 'Celozaslonski način';

  @override
  String get map_leaveFullScreen => 'Izhod iz celozaslonskega načina';

  @override
  String get map_fullScreenHintBack =>
      'Za izhod iz celozaslonskega načina pritisnite Nazaj ali tapnite isti gumb.';

  @override
  String get map_fullScreenHintTap =>
      'Za izhod iz celozaslonskega načina tapnite isti gumb.';

  @override
  String get map_fullScreenHintKey =>
      'Za izhod iz celozaslonskega načina pritisnite Esc ali kliknite isti gumb.';

  @override
  String get route_fromHere => 'Pot od tukaj';

  @override
  String get route_startSet =>
      'Začetek poti je nastavljen. Zdaj izberite cilj.';

  @override
  String get route_noStart =>
      'Ni začetnega položaja. Dolgo pritisnite na zemljevid in izberite »Pot od tukaj«.';

  @override
  String get route_noData =>
      'Prenesite »Načrtovanje poti« za to regijo v razdelku »Zemljevidi brez povezave«.';

  @override
  String get route_pin => 'Označena točka';

  @override
  String get water_yourBoat => 'Vaše plovilo';

  @override
  String get water_yourBoatIntro =>
      'Vsaka pot po vodi upošteva te nastavitve. Pozneje jih lahko spremenite v Možnostih poti.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'ugrez $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance od kopnega';
  }

  @override
  String water_boatMast(String height) {
    return 'jambor $height';
  }

  @override
  String get water_classRestricted => 'Omejeno območje';

  @override
  String get water_classCaution => 'Opozorilno območje';

  @override
  String get water_classMilitary => 'Vojaško območje';

  @override
  String get water_classAnchorage => 'Sidrišče';

  @override
  String get water_classDumping => 'Odlagališče';

  @override
  String get water_classTrafficLane => 'Plovni pas';

  @override
  String get water_classSeparation => 'Ločilni pas';

  @override
  String get water_classPrecautionary => 'Območje posebne previdnosti';

  @override
  String get water_classInshoreTraffic => 'Območje obalne plovbe';

  @override
  String get water_classMarineFarm => 'Morsko gojišče';

  @override
  String get water_classBridge => 'Most';

  @override
  String get water_classCable => 'Nadzemni kabel';

  @override
  String get water_classPipe => 'Nadzemni cevovod';

  @override
  String get water_classConveyor => 'Tekoči trak';

  @override
  String get water_classGate => 'Vrata';

  @override
  String get water_movedLand =>
      'ta točka je na kopnem ali zunaj pomorskih kart';

  @override
  String get water_movedShallow => 'tam je preplitvo';

  @override
  String get water_movedHazard =>
      'v bližini je ovira, nad katero je za plovilo preplitvo';

  @override
  String get water_movedNoEntry => 'vplutje je tam prepovedano';

  @override
  String get water_movedMast => 'nekaj je tam nižje od jambora';

  @override
  String water_startMoved(String distance, String why) {
    return 'Pot se začne $distance od izbrane točke: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Pot se konča $distance od izbrane točke: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Pot se konča $distance pred ciljem $destination: globina po karti $band. Skozi pridejo plovila z ugrezom do $draft.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Pot se konča $distance pred ciljem $destination: globina po karti $band, preplitvo za prehod.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Pot se konča $distance pred ciljem $destination: prenizko za jambor – $objects.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Pot se konča $distance pred ciljem $destination: na kartah ju ne povezuje nobena voda.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Pot se konča $distance pred ciljem $destination: predolga je za eno pot. Načrtujte jo po delih.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Najmanjša globina: $depth po karti';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Najnižja svetla višina $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Najnižja svetla višina $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Plitveje od $depth';
  }

  @override
  String get water_poorSurvey => 'Slabo izmerjeno';

  @override
  String get water_needsOpening => 'treba odpreti';

  @override
  String get water_magneticModelOld =>
      'Smeri iz magnetnega modela, veljavnega do leta 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'Bližje kot $distance od kopnega';
  }

  @override
  String get water_onTheWay => 'Na poti';

  @override
  String water_stretch(String length, String from) {
    return '$length, po $from od začetka';
  }

  @override
  String get water_speed => 'Hitrost';

  @override
  String get water_draft => 'Ugrez';

  @override
  String get water_underKeel => 'Prostor pod kobilico';

  @override
  String get water_preferDepth => 'Želena globina';

  @override
  String get water_none => 'Brez';

  @override
  String get water_mastHeight => 'Višina jambora';

  @override
  String get water_offLand => 'Razdalja od kopnega';

  @override
  String get water_avoidLanes => 'Plovni pasovi';

  @override
  String get water_avoidSecurity => 'Varnostna območja';

  @override
  String get water_avoidOpening => 'Premični mostovi';

  @override
  String get water_notForNavigation => 'Ni za navigacijo';

  @override
  String get water_noData =>
      'Prenesite »Načrtovanje poti po vodi« za to območje pomorskih kart v razdelku »Zemljevidi brez povezave«.';

  @override
  String water_routingMissing(String area) {
    return 'Načrtovanja poti po vodi za $area ni v tem telefonu.';
  }

  @override
  String get route_onLand => 'Pot po kopnem';

  @override
  String get route_onWater => 'Pot po vodi';

  @override
  String get water_noTiles => 'Tu ni načrtovanja poti po vodi';

  @override
  String get water_mixedBuilds =>
      'Posodobite načrtovanje poti po vodi v Zemljevidih brez povezave: njegova območja so iz različnih različic.';

  @override
  String get water_noWater => 'Tu ni vode, po kateri bi plovilo lahko plulo';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pod $count razponi brez svetle višine na karti',
      few: 'Pod $count razponi brez svetle višine na karti',
      two: 'Pod $count razponoma brez svetle višine na karti',
      one: 'Pod $count razponom brez svetle višine na karti',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Oblika koordinat';

  @override
  String get map_copyPosition => 'Kopiraj položaj';

  @override
  String get sheet_copyKey => 'Kopiraj ključ';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Zavarovano območje';

  @override
  String get common_more => 'Več';

  @override
  String get common_less => 'Manj';

  @override
  String get locationSharing_noPosition =>
      'Vaš radio še nima lokacije, zato je nihče ne vidi';

  @override
  String get locationSharing_adverts => 'Lokacija v objavah';

  @override
  String get dialog_positionHint =>
      'Prilepite koordinate ali povezavo do zemljevida';

  @override
  String get dialog_positionUnreadable => 'Tukaj ni mogoče prebrati položaja';

  @override
  String get locationSharing_share => 'Deli mojo lokacijo';

  @override
  String get chats_advertise => 'Objavi';

  @override
  String get tray_drawing => 'Risba';

  @override
  String get drawing_tabDraw => 'Riši';

  @override
  String get drawing_tabPaste => 'Prilepi';

  @override
  String get drawing_toolPen => 'Pero';

  @override
  String get drawing_toolLine => 'Črta';

  @override
  String get drawing_toolRect => 'Pravokotnik';

  @override
  String get drawing_toolCircle => 'Krog';

  @override
  String get drawing_toolEllipse => 'Elipsa';

  @override
  String get drawing_toolArrow => 'Puščica';

  @override
  String get drawing_undo => 'Razveljavi';

  @override
  String get drawing_caption => 'Napis';

  @override
  String get drawing_captionHint => 'Neobvezno, prikaže se pod sliko';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max bajtov';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count točk',
      few: '$count točke',
      two: '$count točki',
      one: '$count točka',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Vse narisane točke so ohranjene.';

  @override
  String drawing_simplified(String percent) {
    return 'Poenostavljeno: črte odstopajo za največ $percent % velikosti risbe.';
  }

  @override
  String get drawing_tooDetailed =>
      'Preveč podrobno za eno sporočilo, tudi po poenostavitvi. Razveljavite potezo ali uporabite oblike, ki zasedejo veliko manj prostora.';

  @override
  String get drawing_empty => 'Rišite s prstom ali izberite obliko.';

  @override
  String get drawing_pasteHint =>
      'Prilepite datoteko SVG ali podatke poti, na primer M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Uporabi ta SVG';

  @override
  String get drawing_pasteNote =>
      'Barve in polnila se ne prenesejo: SVG se pošlje kot črte v prejemnikovi barvi peresa.';

  @override
  String get drawing_pasteEmpty => 'Najprej prilepite SVG ali podatke poti.';

  @override
  String get drawing_pasteTooBig =>
      'To je preveliko ali preveč podrobno za branje. Prilepite manjši SVG.';

  @override
  String get drawing_pasteUnreadable =>
      'To ni SVG, ki bi ga aplikacija znala prebrati.';

  @override
  String get drawing_pasteNothing =>
      'Ta SVG ne vsebuje ničesar vidnega za izris.';

  @override
  String get drawing_copySvg => 'Kopiraj SVG';

  @override
  String get appSettings_drawings => 'Risbe';

  @override
  String get appSettings_drawingsSubtitle =>
      'Slike, poslane kot SVG, in kako so videti tukaj';

  @override
  String get drawingSettings_show => 'Prikaži risbe';

  @override
  String get drawingSettings_showSubtitle =>
      'Ko je izklopljeno, se namesto risb prikaže koda SVG';

  @override
  String get drawingSettings_penColor => 'Barva peresa';

  @override
  String get drawingSettings_colorCode => 'Barvna koda';

  @override
  String get drawingSettings_lineWidth => 'Debelina črte';

  @override
  String get drawingSettings_glow => 'Žarenje';

  @override
  String get drawingSettings_scanlines => 'Vrstice zaslona';

  @override
  String get drawing_toolRoute => 'Pot';

  @override
  String get drawing_toolX => 'Križec';

  @override
  String get drawing_routeHint =>
      'Tapnite, da dodate točke. Za konec še enkrat tapnite zadnjo.';

  @override
  String get drawing_mapNone => 'Brez';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Riši tukaj';

  @override
  String get drawing_moveMap => 'Premakni zemljevid';

  @override
  String get drawing_mapHint =>
      'S premikanjem in povečavo poiščite želeno območje, nato tapnite »Riši tukaj«.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, širina $distance';
  }

  @override
  String get drawing_mapNotDownloaded => 'To območje ni preneseno';

  @override
  String get listFilter_hopsAway => 'Število skokov';

  @override
  String get listFilter_lastHeard => 'Nazadnje slišan';

  @override
  String get listFilter_heardAnyTime => 'Kadarkoli';

  @override
  String get listFilter_heardHour => 'V zadnji uri';

  @override
  String get listFilter_heardTwoDays => 'Zadnjih 48 ur';

  @override
  String get listFilter_heardWeek => 'Zadnjih 7 dni';

  @override
  String settings_radioFirmware(String version) {
    return 'Strojna programska oprema radia $version';
  }

  @override
  String get settings_locationTapMap =>
      'Tapnite zemljevid, da nastavite položaj, ali vnesite številke.';

  @override
  String get settings_locationGpsNote =>
      'Ko je GPS vklopljen, radio zamenja ta položaj, takoj ko GPS določi lokacijo.';

  @override
  String get settings_gpsSleep => 'Spanje GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Vedno vklopljen';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zbudi se vsakih $count minut',
      few: 'Zbudi se vsake $count minute',
      two: 'Zbudi se vsaki $count minuti',
      one: 'Zbudi se vsako $count minuto',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zbudi se vsakih $count ur',
      few: 'Zbudi se vsake $count ure',
      two: 'Zbudi se vsaki $count uri',
      one: 'Zbudi se vsako $count uro',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Varčuje z energijo. Položaj je lahko tako star.';

  @override
  String get settings_gpsSleepFailed => 'Radio ni spremenil spanja GPS';

  @override
  String get settings_gpsSleepTrax =>
      'TRAX ga pusti vklopljenega, dokler ne izstopite';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skokov',
      few: '$count skoki',
      two: '$count skoka',
      one: '$count skok',
      zero: 'Neposredno',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Neposredna vidljivost';

  @override
  String get los_reachFromMe => 'Doseg radia z mojega položaja';

  @override
  String get los_lineFromMe => 'Neposredna vidljivost z mojega položaja';

  @override
  String get los_reachFromHere => 'Doseg radia od tod';

  @override
  String los_reachFrom(String name) {
    return 'Doseg radia: $name';
  }

  @override
  String get los_reach => 'Doseg radia';

  @override
  String get los_clear => 'Prosto';

  @override
  String get los_marginal => 'Na meji';

  @override
  String get los_blocked => 'Zakrito';

  @override
  String get los_cantTell => 'Neznano';

  @override
  String get los_checking => 'Preverjanje…';

  @override
  String get los_failed =>
      'Neposredne vidljivosti tukaj ni bilo mogoče izračunati.';

  @override
  String get los_pickTarget => 'Tapnite osebo ali kraj na zemljevidu.';

  @override
  String get los_noPosition =>
      'Vaš položaj še ni znan. Tapnite zemljevid, da začnete od tam.';

  @override
  String get los_nothingInWay => 'Nič ne ovira.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Teren na razdalji $distance od vas je $height nad črto.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Teren na razdalji $distance od začetka je $height nad črto.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Teren na razdalji $distance od vas se črti približa na $height.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Teren na razdalji $distance od začetka se črti približa na $height.';
  }

  @override
  String get los_higherHelps => 'Pomaga višja točka ali višja antena.';

  @override
  String los_noContours(String length) {
    return 'Za $length te črte ni plastnic.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Za $length te črte ni plastnic ($regions).';
  }

  @override
  String get los_noContoursArea => 'Za del tega območja ni plastnic.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Za del tega območja ni plastnic ($regions).';
  }

  @override
  String get los_noHeightData => 'Za to območje še ni podatkov o višini.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Prenesi plastnice: $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Pred potovanjem tu prenesite plastnice (potreben je internet).';

  @override
  String get los_spotBelowLowest => 'Pod morsko gladino: višina neznana.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name je pod morsko gladino: višina neznana.';
  }

  @override
  String get los_youBelowLowest =>
      'Ste pod morsko gladino: višina neznana. Z vklopljenim GPS se uporabi višina radia.';

  @override
  String get los_noLinesNear => 'Blizu tega konca ni plastnic: višina neznana.';

  @override
  String get los_from => 'Od';

  @override
  String get los_to => 'Do';

  @override
  String get los_thisRadio => 'Ta radio';

  @override
  String get los_me => 'Jaz';

  @override
  String los_meAgo(String age) {
    return 'Jaz, $age';
  }

  @override
  String get los_meByHand => 'Jaz, položaj nastavljen ročno';

  @override
  String get los_meNotYetGps => 'Jaz, GPS položaja še ni posodobil';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antena';

  @override
  String get los_handHeld => 'Ročna';

  @override
  String get los_vehicle => 'Vozilo';

  @override
  String get los_raised => 'Dvignjena';

  @override
  String get los_raisedTitle => 'Dvignjena antena';

  @override
  String get los_raisedLabel => 'Višina nad tlemi';

  @override
  String get los_terrainOnly => 'Samo teren, iz vaših plastnic.';

  @override
  String los_credits(String credits) {
    return 'Višine: $credits';
  }

  @override
  String get los_aboutTitle => 'O neposredni vidljivosti';

  @override
  String get los_helpBody =>
      'Odgovor temelji samo na terenu, prebranem iz plastnic, ki ste jih prenesli. Ne ve ničesar o drevesih, stavbah, ljudeh, daljnovodih ali drugih antenah, vrh hriba pa je lahko do ene plastnice višji, kot je narisano.\n\n»Prosto« pomeni, da teren ne ovira. To ne zagotavlja, da sporočilo pride. »Na meji« pomeni, da se teren približa črti. »Zakrito« pomeni, da teren ovira: sporočilo lahko še vedno pride čez en nizek greben, a ne računajte na to.\n\nPreden se zanesete nanj, ga preizkusite na terenu s svojimi radijskimi postajami.';

  @override
  String los_reachShaded(String distance) {
    return 'Osenčeno: teren ne ovira zveze z ročnim radiem, do $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Dela terena ni mogoče izračunati (pod morsko gladino), zato ni osenčen.';

  @override
  String get los_reachTapHint =>
      'Tapnite zemljevid ali ime za neposredno vidljivost do tja.';

  @override
  String get los_positionGuessed => 'Predpostavljen položaj';

  @override
  String los_positionGuessedVia(String names) {
    return 'Predpostavljen položaj (prek $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Poglej dlje ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Nikogar s položajem znotraj $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Plastnice za neposredno vidljivost';

  @override
  String get contacts_deleteComesBack =>
      'Radio to vrsto stika shrani samodejno, zato se bo vrnil, ko ga bo naslednjič slišal.';

  @override
  String get tray_contact => 'Stik';

  @override
  String get shareContact_title => 'Deli stik';

  @override
  String get shareContact_myContact => 'Moj stik';

  @override
  String get regions_title => 'Regije';

  @override
  String get regions_settingsSubtitle =>
      'Sporočila kanala samo na enem območju';

  @override
  String get regions_intro =>
      'Regija drži sporočila kanala pri repetitorjih, ki pokrivajo eno območje. Repetitor, ki regije ne pozna, sporočila ne posreduje, zato uporabite imena, ki jih uporabljajo repetitorji na vašem območju.';

  @override
  String get regions_yourRegions => 'Vaše regije';

  @override
  String get regions_empty =>
      'Še ni regij. Dodajte ime, ki ga uporabljajo repetitorji na vašem območju.';

  @override
  String get regions_add => 'Dodaj regijo';

  @override
  String get regions_nameLabel => 'Ime regije';

  @override
  String get regions_nameHelp =>
      'Velike črke štejejo: SF in sf sta dve različni regiji.';

  @override
  String get regions_nameBadCharacter =>
      'Presledki, pike, vejice in večina ločil niso dovoljeni.';

  @override
  String get regions_nameTooLong => 'Predolgo: največ 30 bajtov.';

  @override
  String get regions_nameExists => 'Že na vašem seznamu.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Uporablja jo $count kanalov',
      few: 'Uporabljajo jo $count kanali',
      two: 'Uporabljata jo $count kanala',
      one: 'Uporablja jo 1 kanal',
      zero: 'Noben kanal je ne uporablja',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Izbrišem $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanalov uporablja to regijo. Ostali bodo brez regije.',
      few: '$count kanali uporabljajo to regijo. Ostali bodo brez regije.',
      two: '$count kanala uporabljata to regijo. Ostala bosta brez regije.',
      one: '1 kanal uporablja to regijo. Ostal bo brez regije.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Privzeta regija radia';

  @override
  String get regions_radioDefaultHelp =>
      'Shranjena v radiu. Uporabljajo jo kanali brez lastne regije, neposredna sporočila in oglasi, iz katere koli aplikacije.';

  @override
  String get regions_none => 'Brez';

  @override
  String get regions_radioNoAnswer =>
      'Radio spremembe ni sprejel. Poskusite znova.';

  @override
  String get regions_inQr => 'Regija v QR-kodah kanalov';

  @override
  String get regions_inQrSubtitle =>
      'Vklopljeno: QR-koda kanala nosi njegovo regijo, skenirana koda pa nastavi regijo, ki jo nosi.';

  @override
  String get regions_unsupported =>
      'Strojna programska oprema tega radia je prestara za regije.';

  @override
  String get channelRegion_title => 'Regija';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Brez (privzeto v radiu: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Povsod (brez regije)';

  @override
  String get channelRegion_help =>
      'Sporočila tega kanala gredo samo prek repetitorjev, ki poznajo njegovo regijo.';

  @override
  String get channelRegion_manage => 'Upravljaj regije';

  @override
  String channelRegion_qrLine(String name) {
    return 'Regija: $name';
  }

  @override
  String get repeaterRegions_subtitle => 'Katere regije ta repetitor posreduje';

  @override
  String get repeaterRegions_reading => 'Branje regij repetitorja…';

  @override
  String get repeaterRegions_tooOld =>
      'Strojna programska oprema tega repetitorja je prestara za upravljanje njegovih regij tukaj. Potrebuje 1.15 ali novejšo.';

  @override
  String get repeaterRegions_noAnswer =>
      'Repetitor ni odgovoril. Poskusite znova.';

  @override
  String get repeaterRegions_noRegion => 'Ponavljaj sporočila brez regije';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Večina pošilja brez regije. Izklopljen ta repetitor neha posredovati njihova sporočila.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Nehaj ponavljati sporočila brez regije?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Nikogar v bližini, ki ne uporablja regije, ta repetitor ne bo več ponavljal.';

  @override
  String get repeaterRegions_turnOff => 'Izklopi';

  @override
  String get repeaterRegions_own => 'Lastna regija repetitorja';

  @override
  String get repeaterRegions_ownHelp =>
      'Uporabljajo jo njegovi oglasi in tudi njegovi odgovori, ko ne ve, v kateri regiji je prišla zahteva.';

  @override
  String get repeaterRegions_onRepeater => 'Regije na tem repetitorju';

  @override
  String get repeaterRegions_empty =>
      'Še ni regij. Sporočilo z regijo se tu ponovi šele, ko je njegova regija dodana.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'Seznam repetitorja je dolg in njegov odgovor je bil odrezan, zato tu morda manjkajo regije.';

  @override
  String get repeaterRegions_repeated => 'Se ponavlja';

  @override
  String get repeaterRegions_notRepeated => 'Se ne ponavlja';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Odstranim $name z repetitorja?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Repetitor ima pod to regijo še druge regije. Najprej odstranite te.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Repetitor je odgovoril: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Iz vaših regij';

  @override
  String get repeaterRegions_alreadyThere => 'Že na tem repetitorju.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Vključi regijo $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Samo v bližini (brez repetitorjev)';

  @override
  String get channelRegion_nearby => 'Samo v bližini';

  @override
  String get channelRegion_nearbyHelp =>
      'Slišijo ga samo radii v dosegu. Pošlje se enkrat, brez ponovitev.';

  @override
  String get channelRegion_nearbyTrip =>
      'Poročil TRAX na tem kanalu drugi radii ne bodo posredovali.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regije: $names in sporočila brez regije';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regije: samo $names, ne sporočila brez regije';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Brez regij';

  @override
  String get nearbyRegions_nothing =>
      'Ne ponavlja ničesar: ne regij ne sporočil brez regije';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · pred $ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetitorjev v bližini',
      few: '$count repetitorji v bližini',
      two: '$count repetitorja v bližini',
      one: '1 repetitor v bližini',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Noben repetitor v bližini je ne nosi';

  @override
  String get regions_heardNearby => 'Slišano od repetitorjev v bližini';

  @override
  String regions_nearbySpelling(String name) {
    return 'Repetitorji v bližini jo pišejo $name';
  }

  @override
  String get regions_useSpelling => 'Uporabi';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Taka, ki je ne poznate (koda $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Poslano v $region · ni znaka, kdo ga je dobil. Repetitorji, ki ne poznajo $region, ga zavržejo.';
  }

  @override
  String get myLocation_title => 'Moja lokacija';

  @override
  String get myLocation_onlyYou => 'Samo vi';

  @override
  String get myLocation_people => 'Osebe, ki ste jih izbrali, lahko vprašajo';

  @override
  String get myLocation_everyone =>
      'Vsak, shranjen v vašem radiu, lahko vpraša';

  @override
  String get myLocation_adverts => 'V vaših oglasih';

  @override
  String get myLocation_gpsNoFix => 'GPS vklopljen, še brez položaja';

  @override
  String get myLocation_radioGps => 'GPS radia';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Položaj izpred $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Še brez položaja.';

  @override
  String get myLocation_offSaves => 'Izklopljen varčuje z baterijo.';

  @override
  String myLocation_lastFix(String time) {
    return 'Zadnji položaj: $time.';
  }

  @override
  String get myLocation_inAdverts => 'V mojih oglasih';

  @override
  String get myLocation_advertsHint => 'Vsakdo, ki sliši vaš radio';

  @override
  String get myLocation_advertsInfo =>
      'Vaši oglasi prenašajo vašo lokacijo vsakomur, ki jih sliši: položaj GPS ali, ko je GPS izklopljen, zadnji določeni položaj ali vpisano lokacijo. Oddajo se le, ko oglas pošljete vi ali TRAX.';

  @override
  String get myLocation_peopleWho => 'Osebe, ki lahko vprašajo';

  @override
  String get myLocation_nobody => 'Nihče';

  @override
  String myLocation_allSaved(int count) {
    return 'Vsi, shranjeni v vašem radiu ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Namesto tega izberi osebe';

  @override
  String get myLocation_batterySensors => 'Baterija in senzorji';

  @override
  String get myLocation_peopleHint =>
      'Vaš radio lahko vprašajo, kje je, in po njegovi bateriji.';

  @override
  String get myLocation_addSomeone => 'Dodaj nekoga';

  @override
  String myLocation_search(int count) {
    return 'Iskanje med stiki ($count)';
  }

  @override
  String get myLocation_recent => 'Nedavna sporočila';

  @override
  String get myLocation_canAsk => 'Lahko vpraša';

  @override
  String get myLocation_gpsFix => 'Položaj GPS';

  @override
  String get myLocation_fix3d => 'Položaj 3D';

  @override
  String get myLocation_fix2d => 'Položaj 2D';

  @override
  String get myLocation_fixNow => 'Določen';

  @override
  String get myLocation_noFixNow => 'Brez položaja';

  @override
  String get myLocation_satellitesLabel => 'Uporabljeni sateliti';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satelitov',
      few: '$count sateliti',
      two: '$count satelita',
      one: '$count satelit',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Iskanje položaja';

  @override
  String myLocation_searching(String time) {
    return 'Išče že $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Interval GPS';

  @override
  String myLocation_every(String time) {
    return 'Vsakih $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Naslednji položaj';

  @override
  String myLocation_nextFix(String time) {
    return 'Naslednji položaj čez $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Stikalo GPS';

  @override
  String get myLocation_switchedOff => 'Izklopljen na radiu';

  @override
  String get myLocation_locateNow => 'Določi zdaj';

  @override
  String get myLocation_locateFailed => 'GPS se ni zbudil';

  @override
  String get iconHelp_title => 'Kaj pomenijo ikone';

  @override
  String get iconHelp_tap => 'Tapnite ikono v vrstici, da jo odprete.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Baterija radia';

  @override
  String get iconHelp_batteryText => 'Tapnite za napetost.';

  @override
  String get iconHelp_signal => 'Signal';

  @override
  String get iconHelp_signalText =>
      'Kako dobro vaš radio sliši najboljšega ponovitelja v vaši bližini. Tapnite za seznam.';

  @override
  String get iconHelp_repeaters => 'Slišani ponovitelji';

  @override
  String get iconHelp_repeatersText =>
      'Koliko · koda najboljšega · pred koliko časa';

  @override
  String get iconHelp_traxOff => 'Način TRAX izklopljen';

  @override
  String get iconHelp_traxOn => 'Način TRAX vklopljen';

  @override
  String get iconHelp_traxOnText => 'Vaš radio je na frekvenci skupine.';

  @override
  String get iconHelp_who => 'Moja lokacija: kdo jo vidi';

  @override
  String get iconHelp_people => 'Osebe, ki ste jih izbrali';

  @override
  String get iconHelp_peopleText => 'Vaš radio lahko vprašajo, kje je.';

  @override
  String get iconHelp_advertsText => 'Vsakdo, ki sliši vaš radio.';

  @override
  String get iconHelp_gps => 'Moja lokacija: GPS radia';

  @override
  String get iconHelp_filled => 'Zapolnjena: GPS vklopljen';

  @override
  String get iconHelp_outline => 'Obris: GPS izklopljen';

  @override
  String get iconHelp_dashed => 'Črtkana: še brez položaja GPS';

  @override
  String get iconHelp_red => 'Rdeča: brez položaja, a jo nekdo lahko vidi';

  @override
  String get traxGuide_title => 'Kako deluje TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX deli, kje je kdo, samo prek vaših radiev: brez mobilnega signala, brez ponoviteljev. Recimo, da ste na čelu, prijatelji so za vami, jutri pa se pridružijo še drugi.';

  @override
  String get traxGuide_beforeTitle => 'Pred odhodom';

  @override
  String get traxGuide_before =>
      'Ustvarite zasebni kanal za izlet. Vsak se mu pridruži, doda druge med stike in vanj enkrat nekaj objavi.';

  @override
  String get traxGuide_trailheadTitle => 'Na izhodišču';

  @override
  String get traxGuide_trailhead =>
      'Ko ima radio položaj GPS, tapnite odtis čevlja in »Preklopi na TRAX«. Vaš radio preide na frekvenco skupine, drugi pa dobijo vprašanje »Preklopite tudi vi?«.';

  @override
  String get traxGuide_trailTitle => 'Na poti';

  @override
  String get traxGuide_trail =>
      'Vsak telefon vsako minuto ali dve pošlje lokacijo svojega radia v kanal izleta, občasno pa tudi svojo sled. Gumb s tremi osebami na zemljevidu pokaže vse: kako daleč, v kateri smeri, kdaj so bili slišani.';

  @override
  String get traxGuide_behindTitle => 'Prijatelji za vami';

  @override
  String get traxGuide_behind =>
      'Vsak radio posreduje sporočila drugih, zato njihova prek vas pridejo do čela. Na zemljevidu vas vidijo kot vašo ikono; dotik pokaže vašo sled, ki ji lahko sledijo.';

  @override
  String get traxGuide_quietTitle => 'Je kdo tiho?';

  @override
  String get traxGuide_quiet =>
      'Na kartici te osebe piše, kdaj je bila nazadnje slišana. Vprašajte njen radio: odgovori sam, tudi z izklopljenim telefonom.';

  @override
  String get traxGuide_joinTitle => 'Pridružitev naslednji dan';

  @override
  String get traxGuide_join =>
      'Dodajte kanal izleta. V nastavitvah TRAX ga izberite skupaj s koncem izleta in »Velik doseg«, če ga skupina uporablja. Nato preklopite. Sledi vseh iz zadnjih 2 dni prihajajo postopoma.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'V klepetu izleta tapnite + in nato SOS. Skupina dobiva vašo lokacijo vsaki 2 minuti, dokler ne prekličete.';

  @override
  String get traxGuide_endTitle => 'Ko se izlet konča';

  @override
  String get traxGuide_end =>
      'MeshTrax vas prosi, da TRAX zapustite. Dokler tega ne storite, vas običajno omrežje mesh ne sliši.';

  @override
  String get traxGuide_iconsTitle => 'Ikone';

  @override
  String get traxGuide_member => 'Član z izbrano ikono';

  @override
  String get traxGuide_memberText => 'Svojo izberete v nastavitvah TRAX.';

  @override
  String get traxGuide_old => 'Siva: položaj GPS je morda star';

  @override
  String get traxGuide_you => 'Vi';

  @override
  String get traxGuide_yourTrack => 'Vaša sled';

  @override
  String get traxGuide_theirTrack => 'Sled člana, ko je njegova kartica odprta';

  @override
  String get traxGuide_tripChannel => 'Kanal izleta';

  @override
  String get traxGuide_tripChannelText =>
      'Prvi v Klepetih, ko je TRAX vklopljen.';

  @override
  String get traxGuide_dontShowAgain => 'Ne prikaži več';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Uvozi';

  @override
  String get trex_importing => 'Uvažanje…';

  @override
  String get trex_empty => 'Še ni nobenega TREX';

  @override
  String get trex_emptyHint =>
      'Uvozite datoteke GPX ali njihov zip, da jih vidite na zemljevidu in jim sledite.';

  @override
  String get trex_search => 'Išči TREX';

  @override
  String get trex_sort => 'Razvrsti';

  @override
  String get trex_sortNearMe => 'Najbližje';

  @override
  String get trex_sortName => 'Ime';

  @override
  String get trex_sortNewest => 'Najnovejše';

  @override
  String get trex_sortLength => 'Dolžina';

  @override
  String trex_importAdded(int count) {
    return 'Uvoženi TREX: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Že v TREX: $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obnovljenih $count fotografij',
      few: 'Obnovljene $count fotografije',
      two: 'Obnovljeni $count fotografiji',
      one: 'Obnovljena $count fotografija',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotografij ni bilo mogoče prebrati',
      few: '$count fotografij ni bilo mogoče prebrati',
      two: '$count fotografij ni bilo mogoče prebrati',
      one: '$count fotografije ni bilo mogoče prebrati',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datotek brez črte',
      few: '$count datoteke brez črte',
      two: '$count datoteki brez črte',
      one: '$count datoteka brez črte',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count datotek ni bilo mogoče prebrati',
      few: '$count datotek ni bilo mogoče prebrati',
      two: '$count datotek ni bilo mogoče prebrati',
      one: '$count datoteke ni bilo mogoče prebrati',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Ni ničesar za uvoz';

  @override
  String trex_away(String distance) {
    return '$distance stran';
  }

  @override
  String trex_climbFact(String height) {
    return 'vzpon $height';
  }

  @override
  String get trex_descent => 'Spust';

  @override
  String trex_atLeast(String value) {
    return 'vsaj $value';
  }

  @override
  String get trex_noContours =>
      'Ni višin: za to območje ni prenesenih plastnic.';

  @override
  String get trex_downloadContours => 'Prenesi plastnice';

  @override
  String get trex_workingOutHeights => 'Izračunavanje višin…';

  @override
  String get trex_caveat =>
      'MeshTrax ne ve za zapore, odnesene ceste ali kateri kolovozi zahtevajo 4x4.';

  @override
  String get trex_waypoints => 'Točke poti';

  @override
  String trex_offLine(String distance) {
    return '$distance stran od TREX';
  }

  @override
  String get trex_follow => 'Sledi';

  @override
  String get trex_stopFollowing => 'Ustavi sledenje';

  @override
  String get trex_exportGpx => 'Izvozi GPX';

  @override
  String get trex_showOnMap => 'Pokaži na zemljevidu';

  @override
  String get trex_rename => 'Preimenuj';

  @override
  String get trex_colour => 'Barva';

  @override
  String get trex_select => 'Izberi';

  @override
  String trex_selected(int count) {
    return 'Izbrano: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Želite izbrisati $count TREX?',
      one: 'Želite izbrisati $count TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Tega ni mogoče razveljaviti.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Izbrisanih bo tudi $count fotografij. Tega ni mogoče razveljaviti.',
      few:
          'Izbrisane bodo tudi $count fotografije. Tega ni mogoče razveljaviti.',
      two:
          'Izbrisani bosta tudi $count fotografiji. Tega ni mogoče razveljaviti.',
      one: 'Izbrisana bo tudi $count fotografija. Tega ni mogoče razveljaviti.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Ni izvoženo';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Sledi od konca';

  @override
  String get trex_turnAround => 'Obrni smer';

  @override
  String get trex_waitingForPosition =>
      'Čakanje na položaj iz GPS vašega radia. Potrebuje prost pogled na nebo.';

  @override
  String get trex_offWarning => 'Opozori ob odmiku od TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Ton, vibriranje in obvestilo, ko ste 30 s več kot $distance stran od njega';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Spet na poti: $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Za $distance tega TREX ni prenesenega zemljevida';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Za $distance tega TREX ni plastnic';
  }

  @override
  String get trex_download => 'Prenesi';

  @override
  String get trex_saveMyTrack => 'Shrani mojo sled kot TREX';

  @override
  String get trex_saveTrackTitle => 'Želite shraniti svojo sled kot TREX?';

  @override
  String get trex_saveTrackText =>
      'Črta za vami, da ji znova sledite ali jo delite. Prekinitve v njej ostanejo vrzeli.';

  @override
  String get trex_sinceTrax => 'Od vklopa načina TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Zadnjih $hours ur',
      few: 'Zadnje $hours ure',
      two: 'Zadnji $hours uri',
      one: 'Zadnja $hours ura',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Vse, zadnjih $hours ur';
  }

  @override
  String get trex_noTrackYet => 'Še ni sledi za shranjevanje';

  @override
  String trex_trackName(String when) {
    return 'Sled $when';
  }

  @override
  String get trex_alreadyKept => 'Že v TREX';

  @override
  String trex_savedAs(String name) {
    return 'Shranjeno kot $name';
  }

  @override
  String get trex_open => 'Odpri';

  @override
  String get trex_fromTrax => 'Iz vaše sledi TRAX';

  @override
  String get trex_edit => 'Uredi';

  @override
  String get trex_editTitle => 'Uredi TREX';

  @override
  String get trex_undo => 'Razveljavi';

  @override
  String get trex_redo => 'Uveljavi znova';

  @override
  String get trex_editHint =>
      'Tapnite točko, da jo spremenite, tapnite črto, da dodate novo, ali pridržite, da dodate točko poti.';

  @override
  String get trex_pointHint => 'Tapnite zemljevid, da premaknete to točko.';

  @override
  String get trex_startHere => 'Začetek tukaj';

  @override
  String get trex_endHere => 'Konec tukaj';

  @override
  String get trex_splitHere => 'Razdeli tukaj';

  @override
  String get trex_deletePoint => 'Izbriši točko';

  @override
  String get trex_keepTwoPoints => 'Črta potrebuje dve točki';

  @override
  String trex_splitTitle(String name) {
    return 'Želite razdeliti $name tukaj?';
  }

  @override
  String get trex_splitText =>
      'Del za to točko postane samostojen TREX. Vaše dosedanje spremembe se ob tem shranijo in jih potem ni mogoče razveljaviti.';

  @override
  String get trex_split => 'Razdeli';

  @override
  String trex_splitPartName(String name) {
    return '$name, del 2';
  }

  @override
  String get trex_splitDone => 'Razdeljeno na dva dela';

  @override
  String get trex_join => 'Pripni drug TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Želite pripeti $name na konec?';
  }

  @override
  String get trex_joinStraight => 'Z ravnim odsekom vmes';

  @override
  String get trex_joinGap => 'Z vrzeljo vmes';

  @override
  String get trex_joinButton => 'Pripni';

  @override
  String get trex_waypoint => 'Točka poti';

  @override
  String get trex_waypointName => 'Ime';

  @override
  String get trex_waypointNote => 'Opomba';

  @override
  String get trex_change => 'Spremeni';

  @override
  String get trex_move => 'Premakni';

  @override
  String get trex_waypointMoveHint =>
      'Tapnite zemljevid, kamor naj gre točka poti.';

  @override
  String get trex_leaveTitle => 'Želite zapustiti brez shranjevanja?';

  @override
  String trex_leaveText(String name) {
    return 'Spremembe v $name bodo izgubljene.';
  }

  @override
  String get trex_keepEditing => 'Nadaljuj z urejanjem';

  @override
  String get trex_leave => 'Zapusti';

  @override
  String get trex_new => 'Nov TREX';

  @override
  String get trex_newTitle => 'Nov TREX';

  @override
  String get trex_newName => 'Nov TREX';

  @override
  String get trex_nameTitle => 'Poimenujte ta TREX';

  @override
  String get trex_noRouteHere => 'Tu ni poti: raven odsek';

  @override
  String get trex_findingWay => 'Iskanje poti…';

  @override
  String get trex_buildFirstHint => 'Tapnite zemljevid, kjer se začne.';

  @override
  String get trex_buildNextHint => 'Tapnite zemljevid za naslednjo točko.';

  @override
  String get trex_noRoutingData =>
      'Podatki za načrtovanje poti niso preneseni, zato so odseki ravni.';

  @override
  String trex_offPaths(String distance) {
    return '$distance zunaj poti';
  }

  @override
  String get trex_straight => 'Naravnost';

  @override
  String get trex_backToStart => 'Nazaj na začetek';

  @override
  String get trex_returnSameWay => 'Vrnitev po isti poti';

  @override
  String get trex_saveFailed =>
      'TREX-a ni bilo mogoče shraniti. Poskusite znova.';

  @override
  String trex_redoLastAs(String type) {
    return 'Zadnji odsek znova: $type';
  }

  @override
  String get trex_leaveNewText => 'Ta novi TREX bo izgubljen.';

  @override
  String get trex_saveRoute => 'Shrani kot TREX';

  @override
  String trex_routeName(String destination) {
    return 'Cilj: $destination';
  }

  @override
  String get trex_buildModeHint => 'Z gumbi spodaj izberete, kako pride tja.';

  @override
  String get trex_share => 'Deli';

  @override
  String get trex_shareOn => 'Deli v kanalu';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Želite deliti $name v $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paketov',
      few: '$packets paketi',
      two: '$packets paketa',
      one: '$packets paket',
    );
    return '$_temp0, približno kot fotografija. Vsak v kanalu, ki ima MeshTrax, ga lahko shrani. Njegove opombe in fotografije ostanejo v tem telefonu.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel je hashtag kanal: kdor pozna njegovo ime, lahko prebere to pot z začetkom, ciljem in točkami poti. Prikazuje jo samo MeshTrax, zato je večina ljudi tam ne bo videla, a vsak ponovitelj jo v celoti pošlje znova.';
  }

  @override
  String get trex_noChannel =>
      'TREX se pošiljajo v zasebnih in hashtag kanalih. Za deljenje dodajte tak kanal.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Za zadnjih $count točk poti ni prostora, zato ne bodo poslane.',
      few: 'Za zadnje $count točke poti ni prostora, zato ne bodo poslane.',
      two: 'Za zadnji $count točki poti ni prostora, zato ne bosta poslani.',
      one: 'Za zadnjo $count točko poti ni prostora, zato ne bo poslana.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Za deljenje povežite radio';

  @override
  String get trex_radioTooOld =>
      'Vdelana programska oprema tega radia je prestara za deljenje TREX. Potrebna je različica 1.15 ali novejša.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Paket $packet od $packets';
  }

  @override
  String get trex_notSent => 'Ni poslano';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count točk poti',
      few: '$count točke poti',
      two: '$count točki poti',
      one: '$count točka poti',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Od $name';
  }

  @override
  String get trex_saved => 'Shranjeno';

  @override
  String get trex_cantRead => 'Tega TREX ni mogoče prebrati';

  @override
  String get trex_waitTitle => 'Počakajte z deljenjem';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Počakajte $minutes minut',
      few: 'Počakajte $minutes minute',
      two: 'Počakajte $minutes minuti',
      one: 'Počakajte $minutes minuto',
    );
    return '$_temp0: na frekvencah MeshCore si fotografije in TREX, poslani prek ponoviteljev, delijo eter.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX od $name: $have od $count';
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
  String get trex_withYou => 'Z vami na TREX';

  @override
  String get trex_gpsOff => 'GPS vašega radia je izklopljen, zato napredka ni';

  @override
  String get trex_notConnectedFollow => 'Za sledenje povežite radio';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radio ni povezan · zadnji položaj: $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Zadnji položaj: $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Še $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance za vami';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$name čez $distance';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Smer: $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Stran od TREX: $distance od $name. Smer: $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Sledenje ustavljeno: $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Sledite v obratni smeri: $name';
  }

  @override
  String trex_followingName(String name) {
    return 'Sledite: $name';
  }

  @override
  String get trex_whatIs => 'TRAX so sledi za vami. TREX so poti pred vami.';

  @override
  String get trexGuide_title => 'Kako deluje TREX';

  @override
  String get trexGuide_lead =>
      'TRAX so sledi, ki jih ljudje puščajo za sabo. TREX so poti, ki jim sledijo: črta na zemljevidu, njene točke poti in višine.';

  @override
  String get trexGuide_getTitle => 'Kako ga dobiti';

  @override
  String get trexGuide_get =>
      'Uvozite datoteke GPX ali njihov zip, shranite svojo sled TRAX, ga sestavite točko za točko z »Nov TREX« ali shranite TREX, ki ga je prijatelj delil v klepetu.';

  @override
  String get trexGuide_followTitle => 'Sledenje';

  @override
  String get trexGuide_follow =>
      'Tapnite TREX, nato »Sledi«. Vrstica nad zemljevidom pokaže, koliko je še ostalo, in naslednjo točko poti. »Sledi od konca« vas vodi v obratni smeri.';

  @override
  String get trexGuide_offTitle => 'Stran od TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Ko ste 30 s več kot $distance stran od njega, vas telefon opozori in pove, v kateri smeri je. Ravna se po GPS vašega radia: pri izklopljenem GPS ali starem položaju vrstica to pove in ne opozarja.';
  }

  @override
  String get trexGuide_straightTitle => 'Črtkani odseki';

  @override
  String get trexGuide_straight =>
      'Črtkani odsek poteka naravnost, zunaj poti: čez suho strugo, sipine ali odprt teren. Nič ne pove, da je tam mogoče priti skozi.';

  @override
  String get trexGuide_heightsTitle => 'Višine';

  @override
  String get trexGuide_shareOn =>
      '»Deli« pošlje TREX po radiu v zasebnem ali hashtag kanalu, v nekaj paketih, s hitrostjo fotografije. V hashtag kanalu lahko pot prebere vsak, ki pozna njegovo ime.';

  @override
  String get trexGuide_heights =>
      'Vzpon in višinski profil izhajata iz vaših prenesenih plastnic, ne iz datoteke, zato je vsak TREX izmerjen enako.';

  @override
  String get trexGuide_shareTitle => 'Deljenje';

  @override
  String get trexGuide_photosTitle => 'Fotografije';

  @override
  String get trexGuide_photos =>
      'Fotografije dodate TREX na njegovi kartici, postavljene tja, kjer so bile posnete. Fotografija, posneta v MeshTrax, se shrani tudi med fotografije v telefonu. Ne gredo v varnostne kopije: izvoz GPX s fotografijami jih ohrani skupaj s TREX.';

  @override
  String get trex_sendAgain => 'Pošlji znova';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX od $name ni prispel v celoti ($have od $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Deli TREX';

  @override
  String get trex_openTrex => 'Odpri TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$name: $distance po poti';
  }

  @override
  String get trex_selectAll => 'Izberi vse';

  @override
  String trex_importCouldntRead(String names) {
    return 'Ni bilo mogoče prebrati: $names';
  }

  @override
  String get trex_symbolPlace => 'Kraj';

  @override
  String get trex_symbolFlag => 'Zastava';

  @override
  String get trex_symbolCamp => 'Tabor';

  @override
  String get trex_symbolWater => 'Voda';

  @override
  String get trex_symbolLodge => 'Koča ali dom';

  @override
  String get trex_symbolMine => 'Rudnik';

  @override
  String get trex_symbolInfo => 'Informacije';

  @override
  String get trex_colourPurple => 'Vijolična';

  @override
  String get trex_colourPink => 'Rožnata';

  @override
  String get trex_colourTeal => 'Modrozelena';

  @override
  String get trex_colourBrown => 'Rjava';

  @override
  String get trex_colourOlive => 'Olivna';

  @override
  String get trex_colourIndigo => 'Indigo';

  @override
  String get trex_photos => 'Fotografije';

  @override
  String get trex_addPhoto => 'Dodaj fotografijo';

  @override
  String get trex_photoUntitled => 'Fotografija';

  @override
  String get trex_openPhoto => 'Odpri fotografijo';

  @override
  String get trex_takePhoto => 'Posnemi fotografijo';

  @override
  String get trex_fromPhotos => 'Iz vaših fotografij';

  @override
  String get trex_placePhotoTitle => 'Kje je bila posneta?';

  @override
  String get trex_placeTaken => 'Iz podatkov fotografije';

  @override
  String get trex_placeHere => 'Kjer sem';

  @override
  String get trex_placeOnMap => 'Izberi na zemljevidu';

  @override
  String trex_alongTrex(String distance) {
    return '$distance po TREX';
  }

  @override
  String get trex_photoCaption => 'Opis';

  @override
  String get trex_add => 'Dodaj';

  @override
  String get trex_next => 'Naprej';

  @override
  String get trex_photoBackupHint =>
      'Fotografije ne gredo v varnostne kopije: ohrani jih izvoz GPX s fotografijami.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Dodano $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance po poti';
  }

  @override
  String get trex_photoAdded => 'Fotografija dodana';

  @override
  String get trex_photoAddedSaved =>
      'Fotografija dodana in shranjena tudi med fotografije v telefonu';

  @override
  String get trex_photoNotKept => 'Fotografije ni bilo mogoče shraniti';

  @override
  String get trex_photoMissing => 'Fotografije ni v tem telefonu';

  @override
  String get trex_photoMissingHint =>
      'Fotografije ne gredo v varnostne kopije. Ohrani jih izvoz GPX s fotografijami.';

  @override
  String get trex_photoBringBack =>
      'Za obnovitev uvozite zip iz izvoza GPX s fotografijami.';

  @override
  String get trex_coverSet => 'Uporabi kot naslovno';

  @override
  String get trex_coverIs => 'Naslovna fotografija';

  @override
  String get trex_movePhoto => 'Premakni';

  @override
  String get trex_deletePhotoTitle => 'Želite izbrisati to fotografijo?';

  @override
  String get trex_deletePhotoBody =>
      'Odstranjena bo s TREX in iz tega telefona.';

  @override
  String get trex_placePickHint =>
      'Tapnite zemljevid, kjer je bila fotografija posneta.';

  @override
  String get trex_placeHereButton => 'Postavi sem';

  @override
  String get trex_exportGpxOnly => 'Samo GPX';

  @override
  String get trex_exportWithPhotos => 'GPX s fotografijami';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$name: $distance po poti · dodano $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Preverjaj pri opazovalcih v regiji $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Vpraša opazovalce, ali je bilo vsako pošiljanje tukaj slišano';

  @override
  String get channelRegion_observersOff =>
      'Brez preverjanja pri opazovalcih in brez dodatnega pošiljanja, ko ga je slišal le en repetitor';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Noben opazovalec tu ni slišal zadnjih $count pošiljanj. Naslednji poskus: $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Sličice YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Prikaže sliko za povezave do YouTuba v klepetih, preneseno z YouTuba';

  @override
  String get appSettings_autoPlayGifs => 'Samodejno predvajaj GIF-e';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Izklopljeno: GIF prikazuje prvo sliko, dokler ga ne tapnete';

  @override
  String get alert_warning => 'Vremensko opozorilo';

  @override
  String get alert_watch => 'Predhodno vremensko opozorilo';

  @override
  String get alert_advisory => 'Vremensko obvestilo';

  @override
  String get alert_statement => 'Vremensko sporočilo';

  @override
  String get alert_general => 'Opozorilo';

  @override
  String alert_updated(String time) {
    return 'Posodobljeno $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Preklicano $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Preklic od $name, nepreverjen';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Posodobitev od $name, nepreverjena';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Od $source · posredovano';
  }

  @override
  String get alert_relayed => 'Posredovano opozorilo';

  @override
  String get weather_report => 'Vreme';

  @override
  String weather_forecast(String period) {
    return 'Napoved · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'jasno',
      'sunny': 'sončno',
      'fair': 'pretežno jasno',
      'partly': 'delno oblačno',
      'cloudy': 'oblačno',
      'overcast': 'povsem oblačno',
      'fog': 'megla',
      'frz_fog': 'zmrzujoča megla',
      'mist': 'meglica',
      'haze': 'suha motnost',
      'smoke': 'dim',
      'dust': 'prah',
      'sand': 'pesek',
      'ash': 'pepel',
      'drizzle': 'rosenje',
      'rain': 'dež',
      'showers': 'plohe',
      'tstorm': 'nevihta',
      'snow': 'sneženje',
      'blsnow': 'snežni metež',
      'sleet': 'dež s snegom',
      'frz_rain': 'zmrzujoč dež',
      'hail': 'toča',
      'wind': 'veter',
      'funnel': 'lijakast oblak',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky šibke intenzitete';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky močne intenzitete';
  }

  @override
  String get weather_skyLabel => 'Nebo';

  @override
  String get weather_temperature => 'Temperatura';

  @override
  String weather_feelsLike(String value) {
    return 'Občuti se kot $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Rosišče $value';
  }

  @override
  String weather_high(String value) {
    return 'Najvišja $value';
  }

  @override
  String weather_low(String value) {
    return 'Najnižja $value';
  }

  @override
  String weather_sea(String value) {
    return 'Morje $value';
  }

  @override
  String get weather_humidity => 'Vlažnost';

  @override
  String get weather_wind => 'Veter';

  @override
  String weather_gusts(String speed) {
    return 'sunki $speed';
  }

  @override
  String get weather_pressure => 'Tlak';

  @override
  String get weather_visibility => 'Vidnost';

  @override
  String get weather_cloud => 'Oblačnost';

  @override
  String get weather_rain => 'Dež';

  @override
  String get weather_snow => 'Sneg';

  @override
  String get weather_rainChance => 'Verjetnost dežja ali snega';

  @override
  String get weather_uv => 'UV indeks';

  @override
  String get weather_airQuality => 'Kakovost zraka';

  @override
  String get weather_lightning => 'Najbližja strela v zadnjih 15 minutah';

  @override
  String get weather_waves => 'Valovi';

  @override
  String get weather_tide => 'Plimovanje';

  @override
  String get weather_river => 'Vodostaj reke / poplavni vodostaj';

  @override
  String get weather_space => 'Vesoljsko vreme';

  @override
  String get weather_sun => 'Sončni vzhod in zahod';

  @override
  String get weather_station => 'Postaja';

  @override
  String get weather_alertInForce => 'Veljavno opozorilo';

  @override
  String get tray_voice => 'Glasovno sporočilo';

  @override
  String get voice_settingsTitle => 'Glasovna sporočila';

  @override
  String voice_enableHint(String size) {
    return 'Snemajte, pošiljajte in predvajajte glasovna sporočila prek radia. Potreben je glasovni model ($size) v tem telefonu.';
  }

  @override
  String get voice_modelTitle => 'Glasovni model';

  @override
  String voice_modelNeeded(String size) {
    return 'Potreben za snemanje in predvajanje glasovnih sporočil: $size';
  }

  @override
  String get voice_downloadModel => 'Prenesi glasovni model';

  @override
  String get voice_deleteModel => 'Izbriši glasovni model';

  @override
  String get voice_deleteModelTitle => 'Želite izbrisati glasovni model?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Glasovnih sporočil ne bo mogoče snemati ali predvajati, dokler ga znova ne prenesete ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Glasovni model ($index od $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licenca glasovnega modela ($index od $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licence';
  }

  @override
  String get voice_licencesTitle => 'Licence glasovnega modela';

  @override
  String get voice_licencesIntro =>
      'Glasovna sporočila so kodirana z Mimi organizacije Kyutai (CC BY 4.0), šum v ozadju pa iz njih odstrani RNNoise organizacije Xiph (BSD-3-Clause). To so obvestila in licence, ki jih spremljajo.';

  @override
  String get voice_licencesMissing =>
      'Besedila licenc se prenesejo skupaj z glasovnim modelom.';

  @override
  String get voice_noiseFilter => 'Filter šuma';

  @override
  String get voice_noiseFilterHint =>
      'Pred pošiljanjem sporočila odstrani šum v ozadju';

  @override
  String get voice_quality => 'Kakovost zvoka';

  @override
  String get voice_qualityLow => 'Nizka';

  @override
  String get voice_qualityMedium => 'Srednja';

  @override
  String get voice_qualityHigh => 'Visoka';

  @override
  String get voice_qualityDrops =>
      'Daljše sporočilo preide na nižjo kakovost, da se prilega';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Približno $seconds s govora v vsakem paketu';
  }

  @override
  String get voice_title => 'Glasovno sporočilo';

  @override
  String get voice_cantRead => 'Tega glasovnega sporočila ni mogoče prebrati';

  @override
  String get voice_newer =>
      'To glasovno sporočilo zahteva novejšo različico MeshTrax';

  @override
  String get voice_playOnPhone => 'Predvajajte ga v telefonu';

  @override
  String get voice_getVoice => 'Vklopi glasovna sporočila';

  @override
  String voice_getVoiceHint(String size) {
    return 'Za predvajanje potrebuje ta telefon glasovni model: $size.';
  }

  @override
  String get voice_offHint =>
      'Glasovna sporočila so v tem telefonu izklopljena.';

  @override
  String get voice_getVoiceTitle => 'Želite vklopiti glasovna sporočila?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax prenese glasovni model, $size, da lahko snema in predvaja glasovna sporočila. Pustite MeshTrax odprt, dokler se prenos ne konča; viden je tudi v Nastavitvah aplikacije, v razdelku Komuniciranje, Glasovna sporočila.';
  }

  @override
  String get voice_play => 'Predvajaj';

  @override
  String get voice_stop => 'Ustavi';

  @override
  String get voice_preparing => 'Pripravljanje…';

  @override
  String voice_partial(int have, int count) {
    return '$have od $count paketov';
  }

  @override
  String get voice_noMemory =>
      'Ni dovolj prostega pomnilnika. Zaprite druge aplikacije in poskusite znova.';

  @override
  String get voice_playFailed => 'Ni ga bilo mogoče predvajati';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Glasovno sporočilo od $name: $have od $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Glasovno sporočilo od $name ni prispelo v celoti ($have od $count)';
  }

  @override
  String get voice_playWhatCame => 'Predvajaj, kar je prispelo';

  @override
  String get voice_notConnected =>
      'Za pošiljanje glasovnega sporočila povežite radio';

  @override
  String get voice_radioTooOld =>
      'Vdelana programska oprema tega radia je prestara za pošiljanje glasovnih sporočil. Potrebna je različica 1.15 ali novejša.';

  @override
  String get voice_waitTitle => 'Počakajte s pošiljanjem';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Počakajte $minutes minut',
      few: 'Počakajte $minutes minute',
      two: 'Počakajte $minutes minuti',
      one: 'Počakajte $minutes minuto',
    );
    return '$_temp0: na frekvencah MeshCore si fotografije, TREX in glasovna sporočila, poslani prek ponoviteljev, delijo eter.';
  }

  @override
  String get voice_starting => 'Pripravljanje…';

  @override
  String get voice_recording => 'Snemanje';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · še približno $left';
  }

  @override
  String get voice_recordHint =>
      'Premori se skrajšajo. Ko je sporočilo polno, se snemanje samo ustavi.';

  @override
  String get voice_finishing => 'Zaključevanje…';

  @override
  String get voice_full => 'Sporočilo je polno';

  @override
  String voice_droppedTo(String quality) {
    return '$quality kakovost, da se prilega';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paketih',
      few: '$packets paketih',
      two: '$packets paketih',
      one: '$packets paketu',
    );
    return '$length v $_temp0 + popravni paket';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Nato fotografije, TREX in glasovna sporočila, poslani prek ponoviteljev, čakajo $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return 'Kanal $channel je odprt: kdor se mu pridruži, lahko to sliši.';
  }

  @override
  String get voice_send => 'Pošlji';

  @override
  String get voice_listen => 'Poslušaj';

  @override
  String get voice_again => 'Posnemi znova';

  @override
  String get voice_nothingHeard => 'Govor ni bil zaznan';

  @override
  String get voice_noMicrophone =>
      'MeshTrax ne sme uporabljati mikrofona. Dovolite to v nastavitvah telefona.';

  @override
  String get voice_failed => 'Snemanje se je ustavilo';

  @override
  String get repair_settingsTitle => 'Pomoč drugim pri prejemu preostanka';

  @override
  String get repair_settingsHint =>
      'Ko nekomu manjka del fotografije, glasovnega sporočila ali TREX, ki ste ga prejeli, mu ga lahko pošlje vaš telefon. Prvi pošlje telefon, ki je tej osebi najbližje.';

  @override
  String get repair_offerTitle =>
      'Želite pomagati drugim pri prejemu preostanka?';

  @override
  String repair_offerBody(String channel) {
    return 'Fotografije, glasovna sporočila in TREX potujejo prek omrežja v majhnih kosih. Včasih se kos izgubi in kdor ga pogreša, tapne Zahtevaj preostanek.\n\nNekdo v $channel je pravkar prosil zanj in vaš telefon ima kose, ki mu manjkajo.\n\nVklopite to in vaš telefon mu bo lahko poslal te kose. Prvi pošlje telefon, ki je tej osebi najbližje, zato običajno pošlje le eden.\n\nTo občasno porabi malo oddajnega časa vašega radia. To lahko kadar koli spremenite v Nastavitvah.';
  }

  @override
  String get repair_notNow => 'Ne zdaj';

  @override
  String get repair_turnOn => 'Vklopi';

  @override
  String keyClash_strip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stikov na radiu ima enak začetek ključa',
      few: '$count stiki na radiu imajo enak začetek ključa',
      two: '$count stika na radiu imata enak začetek ključa',
      one: '$count stik na radiu ima enak začetek ključa',
    );
    return '$_temp0';
  }

  @override
  String get keyClash_title => 'Konflikt ključev na radiu';

  @override
  String get keyClash_risk =>
      'Standardna zasebna sporočila lahko gredo napačnemu stiku ali se prikažejo v napačnem klepetu';

  @override
  String keyClash_messaged(String when) {
    return 'Nazadnje ste pisali: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Nikoli niste pisali';

  @override
  String get keyClash_removeOthers => 'Odstrani ostale z radia';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Odstranim $names z radia? Izbrisani bodo tudi vaši klepeti z njimi.';
  }

  @override
  String keyClash_with(String names) {
    return 'Konflikt ključa: $names';
  }

  @override
  String get gif_cantLoad =>
      'GIF-a ni mogoče naložiti\nTapnite za ponovni poskus';

  @override
  String get gif_tapToLoad => 'Tapnite za nalaganje GIF-a';

  @override
  String get contacts_clockCorrected =>
      'Ura pošiljatelja ni pravilna — prikazan je čas prejema';

  @override
  String get appSettings_privacy => 'Zasebnost';

  @override
  String get appSettings_termsOfUse => 'Pogoji uporabe';

  @override
  String get appSettings_noBlocked =>
      'Ni blokiranih uporabnikov. Pridržite sporočilo, da pošiljatelja blokirate ali prijavite.';

  @override
  String get appSettings_blockedContact => 'Blokiran stik';

  @override
  String get appSettings_blockedChannelSender =>
      'Blokiran pošiljatelj v kanalu';

  @override
  String get appSettings_unblock => 'Odblokiraj';

  @override
  String get appSettings_connection => 'Povezava';

  @override
  String get appSettings_autoConnect => 'Samodejna povezava ob zagonu';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Ob odprtju aplikacije se samodejno poveže z zadnjo napravo Bluetooth. Za izbiro druge naprave prekinite povezavo v meniju.';

  @override
  String get appSettings_autoFavorite =>
      'Samodejno dodaj med priljubljene ob klepetu';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Ob začetku klepeta stik samodejno označi kot priljubljen. Radio lahko prepiše stik, ki ni priljubljen, zato priporočamo, da to ostane vklopljeno.';

  @override
  String get appSettings_autoFavoriteOn => 'Samodejno priljubljeni vklopljeno';

  @override
  String get appSettings_autoFavoriteOff =>
      'Samodejno priljubljeni izklopljeno';

  @override
  String get appSettings_inlineGifs => 'GIF-i v klepetu';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Povezave Giphy v klepetu prikaže kot animirane GIF-e';

  @override
  String get appSettings_gifsAsLinks => 'Pošlji GIF-e kot povezave';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Namesto kode g: pošlje povezavo https do Giphyja. Kdor uporablja aplikacijo, ki kod g: ne zna prebrati, lahko tapne povezavo in si ogleda GIF.';

  @override
  String get signal_wait => 'Počakajte';

  @override
  String notification_reacted(String emoji) {
    return 'Odziv: $emoji';
  }

  @override
  String get notification_sentGif => 'Poslan GIF';

  @override
  String get notification_sentDrawing => 'Poslana risba';

  @override
  String get background_title => 'MeshTrax deluje';

  @override
  String get background_text => 'Ohranja povezavo z radiem';

  @override
  String get background_channelName => 'MeshTrax v ozadju';

  @override
  String get background_channelDescription =>
      'Ohranja delovanje MeshTraxa v ozadju.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Odstrani odkrite stike s te naprave.';

  @override
  String get discoveredContacts_includeRepeaters => 'Vključi repetitorje';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Starejši od $days dni',
      few: 'Starejši od $days dni',
      two: 'Starejši od $days dni',
      one: 'Starejši od $days dneva',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Odkriti stiki, starejši od $days dni, so izbrisani.',
      few: 'Odkriti stiki, starejši od $days dni, so izbrisani.',
      two: 'Odkriti stiki, starejši od $days dni, so izbrisani.',
      one: 'Odkriti stiki, starejši od $days dneva, so izbrisani.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Vsi odkriti stiki';

  @override
  String get discoveredContacts_deletedAll => 'Vsi odkriti stiki so izbrisani.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: 'Ni uspelo $failed od $total: $first',
      few: 'Niso uspeli $failed od $total: $first',
      two: 'Nista uspela $failed od $total: $first',
      one: 'Ni uspel $failed od $total: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Ponovni poskus ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'prek $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Neznan [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'npr. ab12';

  @override
  String get common_unknown => 'Neznano';

  @override
  String get backup_abortedNotConnected =>
      'Varnostno kopiranje prekinjeno: radio ni povezan';

  @override
  String backup_abortedTimeout(String step) {
    return 'Varnostno kopiranje prekinjeno: $step se ni pravočasno končala';
  }

  @override
  String get backup_stepChannelSync => 'sinhronizacija kanalov';

  @override
  String get backup_stepContactSync => 'sinhronizacija stikov';

  @override
  String get backup_stepFullContactSync => 'popolna sinhronizacija stikov';

  @override
  String get restore_identityNotAccepted =>
      'Ključ identitete radia ni bil sprejet';

  @override
  String restore_notAccepted(String what) {
    return 'Ni bilo sprejeto: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'Ukaz »$command« ni bil sprejet';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Na ukaz »$command« ni bilo odgovora';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Kanal »$name« ni bil sprejet';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Mesto kanala $slot ni bilo sprejeto';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Mesto kanala $slot ni bilo izpraznjeno';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Stik »$name« ni bil sprejet';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Radio ni pravočasno potrdil obnovljene identitete';

  @override
  String get restore_contactsStillSyncing =>
      'Seznam stikov se je še sinhroniziral, ko se je obnovitev končala';

  @override
  String channelHealth_noName(int slot) {
    return 'Mesto $slot ima ključ, nima pa imena.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Podvojen kanal: mesta $slots imajo isti ključ ($name). Izbrišite odvečno mesto.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Kanali $names imajo isto zgoščeno vrednost v etru — dostava še deluje, vendar je dekodiranje počasnejše, prisluškovalcem pa je promet videti enak.';
  }

  @override
  String get restore_whyNotInBackup => 'ni v varnostni kopiji';

  @override
  String get restore_whyUnsupported =>
      'vdelana programska oprema tega radia tega ne podpira';

  @override
  String get restore_whyOnOffOnly =>
      'ta radio ga lahko le vklopi ali izklopi, varnostna kopija pa dovoljuje nekatere vrste, drugih pa ne';

  @override
  String get restore_whyNoWifi => 'ta radio nima WiFi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Ponavljanje odjemalca je bilo izklopljeno: na shranjeni frekvenci ponavljanje ni dovoljeno';

  @override
  String get restore_wifiPasswordNote =>
      'Geslo WiFi (varnostne kopije ga nikoli ne hranijo: vnesite ga v nastavitvah WiFi in nato znova zaženite radio)';

  @override
  String get restore_labelRadioSettings => 'Nastavitve radia';

  @override
  String get restore_labelTxPower => 'Moč oddajanja';

  @override
  String get restore_labelPathHashSize => 'Velikost zgoščene vrednosti poti';

  @override
  String get restore_labelTelemetryAdvert => 'Nastavitve telemetrije in objav';

  @override
  String get restore_labelAutoAddSettings =>
      'Nastavitve samodejnega dodajanja stikov';

  @override
  String get restore_labelFloodScope => 'Privzeta regija poplavnih paketov';

  @override
  String get restore_labelTuning => 'Nastavitve uglaševanja';

  @override
  String restore_labelSetting(String key) {
    return 'Nastavitev $key';
  }

  @override
  String get restore_labelClientRepeat => 'Ponavljanje odjemalca';

  @override
  String get restore_labelTelemetrySharing => 'Deljenje telemetrije';

  @override
  String get restore_labelAutoAdd => 'Samodejno dodajanje stikov';

  @override
  String get restore_labelAutoAddHops =>
      'Omejitev skokov za samodejno dodajanje';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Nastavitve radia $names';
  }

  @override
  String get restore_labelCliSettings => 'Nastavitve ukazne vrstice';

  @override
  String get restore_labelWifi => 'WiFi';

  @override
  String get backup_notSavedTelemetry => 'deljenje telemetrije';

  @override
  String get backup_notSavedAdvertLocation => 'lokacija v objavah';

  @override
  String get backup_notSavedMultiAcks => 'večkratne potrditve';

  @override
  String get backup_notSavedAutoAdd => 'samodejno dodajanje stikov';

  @override
  String get backup_notSavedAutoAddHops =>
      'omejitev skokov za samodejno dodajanje';

  @override
  String get backup_notSavedClientRepeat => 'ponavljanje odjemalca';

  @override
  String get backup_notSavedPathHash => 'velikost zgoščene vrednosti poti';

  @override
  String get backup_notSavedFloodScope => 'privzeta regija poplavnih paketov';

  @override
  String get backup_notSavedTuning => 'uglaševanje';

  @override
  String get backup_notSavedCli => 'nastavitve ukazne vrstice';

  @override
  String get settings_infoFirmwareVersion =>
      'Različica vdelane programske opreme';

  @override
  String get settings_infoProtocolVersion => 'Različica protokola';

  @override
  String get settings_infoTransportType => 'Vrsta povezave';

  @override
  String get settings_infoCurrentTxPower => 'Trenutna moč oddajanja';

  @override
  String get settings_infoMaxTxPower => 'Največja moč oddajanja';

  @override
  String get settings_infoFrequency => 'Frekvenca';

  @override
  String get settings_infoSpreadingFactor => 'Faktor razširjanja (SF)';

  @override
  String get settings_infoCodingRate => 'Hitrost kodiranja (CR)';

  @override
  String get settings_pathHashSize => 'Velikost zgoščene vrednosti poti';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Nastavite velikost zgoščene vrednosti poti (1–2 bajta)';

  @override
  String get settings_forgetRoutes => 'Pozabi vse poti';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Vsako pot se nauči znova s trenutno velikostjo zgoščene vrednosti poti. Naslednje sporočilo vsakemu stiku gre enkrat s poplavljanjem.';

  @override
  String get settings_purgeContacts => 'Počisti stike';

  @override
  String get settings_purgeContactsSubtitle =>
      'Odstrani stike, ki niso priljubljeni, iz naprave';

  @override
  String get settings_backUp => 'Varnostno kopiraj ta radio';

  @override
  String get settings_backUpSubtitle =>
      'Shrani identiteto, nastavitve, kanale in stike radia ter nastavitve aplikacije v datoteko';

  @override
  String get settings_restore => 'Obnovi ta radio';

  @override
  String get settings_restoreSubtitle =>
      'Nastavi radio iz datoteke varnostne kopije';

  @override
  String get settings_noLearnedRoutes => 'Radio nima naučenih poti.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'Radio hrani $routes naučenih poti',
      few: 'Radio hrani $routes naučene poti',
      two: 'Radio hrani $routes naučeni poti',
      one: 'Radio hrani $routes naučeno pot',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bajti',
      few: '$bytes bajti',
      two: '$bytes bajtoma',
      one: '$bytes bajtom',
    );
    return '$_temp0, vsako z velikostjo zgoščene vrednosti, s katero se jo je naučil. Če jih pozabite, gre naslednje sporočilo vsakemu stiku enkrat s poplavljanjem in se pot nauči znova z $_temp1.';
  }

  @override
  String get settings_forget => 'Pozabi';

  @override
  String get settings_forgettingRoutes => 'Pozabljanje poti…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pozabljenih $count poti.',
      few: 'Pozabljene $count poti.',
      two: 'Pozabljeni $count poti.',
      one: 'Pozabljena $count pot.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Izberite število bajtov na skok. Večja zgoščena vrednost zmanjša trke, a tudi največje število skokov (1 bajt ≈ 64 skokov, 2 bajta ≈ 32 skokov).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bajtov',
      few: '$count bajti',
      two: '$count bajta',
      one: '$count bajt',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Velikost zgoščene vrednosti poti je posodobljena.';

  @override
  String get settings_purgeContactsConfirm =>
      'S tem boste odstranili stike iz pomnilnika naprave. Brez varnostne kopije tega ni mogoče razveljaviti.';

  @override
  String get settings_purgeIncludeFavorites => 'Vključi priljubljene';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Če je označeno, bodo odstranjeni tudi stiki z zvezdico.';

  @override
  String get settings_purge => 'Počisti';

  @override
  String get settings_backUpConfirmTitle =>
      'Želite varnostno kopirati ta radio?';

  @override
  String get settings_backUpConfirm =>
      'Varnostna kopija shrani identiteto, ime, nastavitve radia, kanale in stike radia ter nastavitve te aplikacije.\n\nDatoteka vsebuje zasebni ključ radia, ključe kanalov in shranjena gesla repetitorjev. Kdor ima datoteko, lahko bere vaša sporočila in pošilja kot ta radio, zato jo hranite na varnem mestu.\n\nShranijo se le nastavitve, ki jih sporoča vdelana programska oprema radia. Nastavitve, ki obstajajo samo na zaslonu radia (na primer brenčalo), niso vključene.';

  @override
  String get settings_backUpAction => 'Varnostno kopiraj';

  @override
  String get settings_backupReadingSettings => 'Branje nastavitev radia...';

  @override
  String get settings_backingUp => 'Varnostno kopiranje';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Branje stika $done od $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Varnostno kopiranje ni uspelo: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Varnostna kopija shranjena v: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'neznana različica';

  @override
  String get settings_backupSavedNoKey =>
      'Varnostna kopija shranjena brez ključa identitete';

  @override
  String get settings_backupSaved => 'Varnostna kopija shranjena';

  @override
  String get settings_backupNoKeyExplained =>
      'Vdelana programska oprema tega radia ne dovoli izvoza ključa identitete. Obnovitev te varnostne kopije bo radio nastavila z novo identiteto, vaši stiki pa ga bodo morali najprej slišati, preden mu bodo lahko pisali.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Vdelana programska oprema tega radia ($firmware) teh nastavitev ne sporoča, zato niso bile shranjene: $settings. Obnovitev te varnostne kopije jih pusti takšne, kot so na radiu.';
  }

  @override
  String get settings_backupParseFailed =>
      'Podatkov varnostne kopije ni bilo mogoče prebrati. Preverite, ali je to veljavna datoteka varnostne kopije MeshTrax.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obnavljanje $count stikov...',
      few: 'Obnavljanje $count stikov...',
      two: 'Obnavljanje $count stikov...',
      one: 'Obnavljanje $count stika...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Stiki so bili uspešno obnovljeni.';

  @override
  String get settings_restoreConfirmTitle => 'Želite obnoviti ta radio?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts stiki',
      few: '$contacts stiki',
      two: '$contacts stikoma',
      one: '$contacts stikom',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanali',
      few: '$channels kanali',
      two: '$channels kanaloma',
      one: '$channels kanalom',
    );
    return 'Varnostna kopija »$name« z $_temp0 in $_temp1.';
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
      other: '$contacts stiki',
      few: '$contacts stiki',
      two: '$contacts stikoma',
      one: '$contacts stikom',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanali',
      few: '$channels kanali',
      two: '$channels kanaloma',
      one: '$channels kanalom',
    );
    return 'Varnostna kopija »$name«, ustvarjena $made, z $_temp0 in $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'To zamenja vse na povezanem radiu — identiteto, ime, nastavitve radia, kanale in stike. Tega ni mogoče razveljaviti.';

  @override
  String get settings_restoreReplacesOrApp =>
      'To zamenja vse na povezanem radiu — identiteto, ime, nastavitve radia, kanale in stike. Nastavitve te aplikacije lahko tudi prepišete s tistimi iz varnostne kopije. Tega ni mogoče razveljaviti.';

  @override
  String get settings_restoreNoIdentity =>
      'Ta varnostna kopija nima ključa identitete, zato radio ohrani trenutno identiteto.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Varnostna kopija je z radia z novejšo programsko opremo ($backup) od tega ($radio). Nastavitve, ki jih ta radio nima, ostanejo nespremenjene.';
  }

  @override
  String get settings_restoreRadioOnly => 'Samo radio';

  @override
  String get settings_restoreRadioAndApp => 'Radio + nastavitve aplikacije';

  @override
  String get settings_restoreAction => 'Obnovi';

  @override
  String get settings_restoreStarting => 'Začenjanje...';

  @override
  String get settings_restoring => 'Obnavljanje';

  @override
  String get settings_restoreStepIdentity => 'Obnavljanje identitete...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Zapisovanje nastavitev ($done od $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Zapisovanje kanalov ($done od $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Odstranjevanje stikov, ki jih ni v varnostni kopiji ($done od $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Zapisovanje stikov ($done od $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Ponovno branje radia...';

  @override
  String settings_restoreFailed(String error) {
    return 'Obnovitev ni uspela: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts stikov',
      few: '$contacts stiki',
      two: '$contacts stika',
      one: '$contacts stik',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanalov',
      few: '$channels kanali',
      two: '$channels kanala',
      one: '$channels kanal',
    );
    return 'Obnovljeno: $_temp0 in $_temp1.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'Radio zdaj uporablja identiteto iz varnostne kopije. Če je izvirni radio še nastavljen, imejte vklopljenega le enega.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Vdelana programska oprema tega radia ne dovoli uvoza ključa identitete, zato ohrani svojo identiteto.';

  @override
  String get settings_restoreIdentityMissing =>
      'Varnostna kopija nima ključa identitete, zato radio ohrani svojo identiteto.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Z radia je bilo odstranjenih $count stikov, ki jih ni bilo v varnostni kopiji.',
      few:
          'Z radia so bili odstranjeni $count stiki, ki jih ni bilo v varnostni kopiji.',
      two:
          'Z radia sta bila odstranjena $count stika, ki ju ni bilo v varnostni kopiji.',
      one:
          'Z radia je bil odstranjen $count stik, ki ga ni bilo v varnostni kopiji.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanalov ni šlo na ta radio in so bili izpuščeni.',
      few: '$count kanali niso šli na ta radio in so bili izpuščeni.',
      two: '$count kanala nista šla na ta radio in sta bila izpuščena.',
      one: '$count kanal ni šel na ta radio in je bil izpuščen.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Težave:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Ostalo nespremenjeno:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Znova zaženite aplikacijo, da začnejo veljati vse obnovljene nastavitve.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Obnovitev se je končala s težavami';

  @override
  String get settings_restoreComplete => 'Obnovitev je končana';

  @override
  String get settings_restoreRestartRadio => 'Znova zaženi radio';

  @override
  String get settings_restoreDone => 'Končano';

  @override
  String get nearby_listening => 'Poslušanje...';

  @override
  String get nearby_repeater => 'Repetitor';

  @override
  String get nearby_up => '↑ Gor';

  @override
  String get nearby_down => '↓ Dol';

  @override
  String get nearby_waiting => 'Čakanje na odgovore...';

  @override
  String get nearby_noneHeard => 'Noben repetitor še ni bil slišan.';

  @override
  String get nearby_asking => 'Spraševanje repetitorjev, ki vas slišijo...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Doslej je odgovorilo $count repetitorjev...',
      few: 'Doslej so odgovorili $count repetitorji...',
      two: 'Doslej sta odgovorila $count repetitorja...',
      one: 'Doslej je odgovoril $count repetitor...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Tapnite Discover, da vprašate, kateri repetitorji vas trenutno slišijo.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Noben repetitor ni odgovoril (pred $ago). Repetitorji odgovorijo največ 4-krat na 2 minuti, zato poskusite znova čez kratek čas.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odgovorilo je $count repetitorjev (pred $ago)',
      few: 'Odgovorili so $count repetitorji (pred $ago)',
      two: 'Odgovorila sta $count repetitorja (pred $ago)',
      one: 'Odgovoril je $count repetitor (pred $ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'odgovoril pred $ago';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'slišan pred $ago';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count si deli $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'najbližji $distance';
  }

  @override
  String get nearby_noPosition => 'brez položaja';

  @override
  String get nearby_notInContacts => 'Ni med stiki';

  @override
  String nearby_ambiguous(int count) {
    return 'To kodo si deli $count stikov — ni mogoče ugotoviti, kateri';
  }

  @override
  String get nearby_codeOnly =>
      'Znana je samo njegova koda — za prijavo uporabite Discover';

  @override
  String contacts_autoAdded(String name) {
    return '$name je bil samodejno dodan med stike.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '$name ni bilo mogoče shraniti med stike.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Kamera ni podprta.\nUporabite gumb za galerijo.';

  @override
  String get qr_cameraPermissionDenied =>
      'Dovoljenje za kamero je zavrnjeno.\nOmogočite dostop do kamere v nastavitvah.';

  @override
  String get qr_cameraUnsupportedDevice => 'Kamera na tej napravi ni podprta.';

  @override
  String qr_cameraFailed(String details) {
    return 'Kamere ni bilo mogoče zagnati.\n$details';
  }

  @override
  String get map_failedToLoad => 'Zemljevida ni bilo mogoče naložiti.';

  @override
  String get offlineMaps_startFailed => 'Prenosa ni bilo mogoče začeti';

  @override
  String get offlineMaps_restartFailed => 'Prenosa ni bilo mogoče nadaljevati';

  @override
  String get offlineMaps_installFailed => 'Zemljevida ni bilo mogoče namestiti';

  @override
  String get offlineMaps_copyDriveRemoved => 'Pogon je bil odstranjen';

  @override
  String get terms_title => 'Smernice skupnosti';

  @override
  String get terms_body =>
      'MeshTrax vam omogoča izmenjavo sporočil prek decentraliziranega omrežja LoRa mesh. Z nadaljevanjem se strinjate z našimi Pogoji uporabe:\n\n• Brez spornih, žaljivih, nadlegovalnih ali nezakonitih vsebin.\n• Za take vsebine in vedenje velja ničelna toleranca.\n• Iz vsakega sporočila lahko prijavite vsebino in blokirate uporabnika.\n\nVsebina potuje neposredno med napravami; razvijalec je ne gosti in ne nadzoruje, vendar ukrepa ob prijavah. Celotne pogoje najdete v Nastavitve → Zasebnost.';

  @override
  String get terms_decline => 'Zavrni';

  @override
  String get terms_agree => 'Strinjam se';

  @override
  String get report_noEmailApp =>
      'Ni aplikacije za e-pošto, s katero bi poslali prijavo.';

  @override
  String get offlineMaps_fileMissing => 'Prenesena datoteka manjka';

  @override
  String get offlineMaps_checkFailed => 'Datoteka ni prestala preverjanja';

  @override
  String get offlineMaps_notOnDrive => 'Datoteke ni na pogonu';

  @override
  String get offlineMaps_copyFailed => 'Kopiranje s pogona ni uspelo';

  @override
  String get offlineMaps_couldNotCheck =>
      'Prenesene datoteke ni bilo mogoče preveriti';

  @override
  String get offlineMaps_noConnection => 'Ni povezave s strežnikom';

  @override
  String get offlineMaps_storageOrNetworkError => 'Napaka shrambe ali omrežja';

  @override
  String get offlineMaps_badAddress => 'Neveljaven naslov za prenos';

  @override
  String get offlineMaps_resumeFailed =>
      'Prenosa ni bilo mogoče nadaljevati tam, kjer se je ustavil';

  @override
  String get offlineMaps_unknownError => 'Neznana napaka';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Prenesene datoteke ni bilo mogoče namestiti';

  @override
  String get healthRule_radioNameTitle => 'Radio ima še vedno privzeto ime';

  @override
  String get healthRule_radioNameWhy =>
      'Vaš radio še vedno uporablja privzeto ime, niz črk in številk, zato nihče ne ve, kdo ste.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Radio ne uporablja regionalne prednastavitve';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Nastavitve radia se ne ujemajo z nobeno regionalno prednastavitvijo v aplikaciji. Če vaše lokalno omrežje uporablja prednastavitev, ga morda ne slišite ali vas ono ne sliši.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Radio je še vedno na tovarniški frekvenci';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Zunaj EU, Združenega kraljestva in Švice izberite prednastavitev svoje regije, da boste slišali lokalno omrežje in bo ono slišalo vas. Če se to že ujema z vašim lokalnim omrežjem, tapnite »Ne prikaži več«.';

  @override
  String get healthRule_radioPositionTitle => 'Radio nima položaja';

  @override
  String get healthRule_radioGpsTitle => 'GPS je izklopljen';

  @override
  String get healthRule_radioGpsFix => 'Vklopi GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Samodejno dodajanje uporabnikov je izklopljeno';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Ljudje, ki jih slišite, se ne shranijo v radio, ta pa lahko bere neposredna sporočila samo od shranjenih stikov. Nekdo nov vas ne more doseči, dokler ga ne dodate.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Vklopi samodejno dodajanje uporabnikov.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Samodejno dodajanje ponoviteljev je vklopljeno';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Vsak ponovitelj, ki ga slišite, zasede mesto na omejenem seznamu stikov radia, zato ostane manj prostora za ljudi. Aplikacija tiste, ki jih sliši, vseeno navede, zato lahko enega dodate, ko ga potrebujete.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Izklopi samodejno dodajanje ponoviteljev.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Samodejno dodajanje strežnikov sob je vklopljeno';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Vsak strežnik sobe, ki ga slišite, zasede mesto na omejenem seznamu stikov radia, zato ostane manj prostora za ljudi. Aplikacija tiste, ki jih sliši, vseeno navede, zato lahko dodate tiste, ki jih uporabljate.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Izklopi samodejno dodajanje strežnikov sob.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Samodejno dodajanje senzorjev je vklopljeno';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Vsak senzor, ki ga slišite, zasede mesto na omejenem seznamu stikov radia, zato ostane manj prostora za ljudi. Aplikacija tiste, ki jih sliši, vseeno navede, zato lahko dodate tiste, ki jih uporabljate.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Izklopi samodejno dodajanje senzorjev.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Prepisovanje najstarejšega stika je izklopljeno';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Ko je seznam stikov poln, se novi stiki ne shranijo. Ta nastavitev naredi prostor tako, da zamenja najstarejši stik, ki ni priljubljen. Zamenjani stik izgine iz vaših klepetov, ko so njegova sporočila prebrana, sporočila pa ostanejo. Odgovor ga spet doda.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Vklopi prepisovanje najstarejšega stika.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Ta radio ponavlja promet drugih';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Ponavljanje odjemalca je vklopljeno. Radio, povezan s telefonom, ki ponavlja, dodaja šum v omrežje in hitreje prazni baterijo.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Radio uporablja 1-bajtne kode ponoviteljev';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder se ne more učiti iz 1-bajtnih kod, ker si preveč ponoviteljev deli isto, zato ne bo deloval pravilno. Preklopite na 2-bajtne kode. Ponovitelji z vdelano programsko opremo, starejšo od 1.14, jih ne posredujejo.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Preklopi ta radio na 2-bajtne kode ponoviteljev.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Vdelana programska oprema radia je starejša od $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Novejša vdelana programska oprema odpravlja napake in dodaja funkcije, ki jih ta aplikacija zna uporabiti. Za posodobitev potrebujete računalnik s Chrome ali Edge.';

  @override
  String get healthRule_firmwareFlasher =>
      'Odpri orodje za nalaganje vdelane programske opreme';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Ta radio ne more posredovati, zato način TRAX ne bo deloval';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Način TRAX potrebuje, da radio posreduje za skupino, za to pa je potrebna vdelana programska oprema 1.13 ali novejša. Na terenu ni interneta za posodobitev, zato jo posodobite pred izletom.';

  @override
  String get healthRule_radioClockTitle => 'Ura radia je močno napačna';

  @override
  String get healthRule_radioClockWhy =>
      'Radio na svoje objave in na čas, ko je zadnjič slišal posamezni stik, zapiše svoj čas. Ko je ura močno napačna, lahko drugi radii za vas prikazujejo napačen čas in morda prezrejo vaše objave.';

  @override
  String get healthRule_radioClockFix => 'Nastavi uro radia po tej napravi.';

  @override
  String get healthRule_radioClockAhead =>
      'Ura radia prehiteva to napravo. Vdelana programska oprema ure ne prestavi nazaj, zato aplikacija tega ne more popraviti.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Tabela stikov je skoraj polna';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Ko je seznam stikov radia poln, ne more dodati nikogar novega, razen če prepiše najstarejši stik, ki ni priljubljen.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'Pomnilnik radia je skoraj poln';

  @override
  String get healthRule_radioStorageFullWhy =>
      'Radio hrani stike in nastavitve v majhnem pomnilniku flash. Ko se napolni, shranjevanje morda ne uspe.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'Baterija radia je skoraj prazna';

  @override
  String get healthRule_radioChannelsTitle =>
      'Mesta kanalov potrebujejo pozornost';

  @override
  String get healthRule_radioChannelsWhy =>
      'Dve mesti si delita ključ, mesto s ključem nima imena ali pa sta dva kanala v etru videti enako. Podrobnosti so spodaj.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Videti je, da ta radio uporablja druga aplikacija';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Sporočila in nastavitve se lahko pomešajo. Zaprite drugo aplikacijo. To opozorilo ostane, dokler se znova ne povežete.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Bližnji ponovitelji ponavljajo samo sporočila z regijo';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Ponovitelji, ki so nedavno odgovorili na vaš Discover, ne posredujejo sporočil brez regije, kot je Public. Kanale postavite v regijo, ki jo prenašajo: Nastavitve → Regije jih navedejo.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'Regija kanala se v bližini ne prenaša';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Noben ponovitelj, ki je nedavno odgovoril na vaš Discover, ne prenaša teh regij, zato sporočila teh kanalov ne pridejo dlje od radiev v dosegu.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Prenosi so dovoljeni prek mobilnih podatkov';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Prenašaj samo prek Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Tema zemljevida';

  @override
  String get healthRule_appMapThemeFix => 'Uporabi svetlo temo zemljevida.';

  @override
  String get healthRule_appNotificationsOffTitle => 'Obvestila so izklopljena';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'O novih sporočilih ne boste izvedeli, če aplikacija ni odprta.';

  @override
  String get healthRule_appNotificationsOffFix => 'Vklopi obvestila.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Ta naprava blokira obvestila';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Obvestila so v MeshTrax vklopljena, vendar ta naprava ne dovoli vseh, zato se nekatera ali vsa ne bodo prikazala.';

  @override
  String get healthRule_appSosDndTitle =>
      'Opozorila SOS ne pridejo skozi način Ne moti';

  @override
  String get healthRule_appSosDndWhy =>
      'Če nekdo iz vaše skupine ponoči pošlje SOS, ko je ta telefon v načinu Ne moti, ga telefon utiša ali sploh ne prikaže, zato vas ne bo zbudil. Dovolite opozorilom SOS, da preglasijo način Ne moti.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Glasnost alarma je izklopljena ali nizka';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Opozorilo SOS zazvoni z glasnostjo alarma tega telefona, tisto, ki jo uporablja budilka, ne z glasnostjo zvonjenja ali predstavnosti. Če je izklopljena ali nizka, vas SOS ponoči morda ne bo zbudil.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Obvestila o neposrednih sporočilih so izklopljena';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Ne boste vedeli, da vam je kdo poslal neposredno sporočilo, če aplikacija ni odprta.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Vklopi obvestila o neposrednih sporočilih.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Obvestila o sporočilih v kanalih so izklopljena';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'O novih sporočilih v svojih kanalih ne boste izvedeli, če aplikacija ni odprta. Če je kanal preveč živahen, raje utišajte ta kanal.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Vklopi obvestila o sporočilih v kanalih.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Obvestila o omembah so izklopljena';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Ne boste vedeli, ko vas kdo omeni ali vam odgovori. Ko so vklopljena, izveste za to celo v kanalih, ki ste jih utišali.';

  @override
  String get healthRule_appNotifyMentionFix => 'Vklopi obvestila o omembah.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Obvestila o objavah so vklopljena';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Obvestilo dobite vsakič, ko se sliši nov radio ali ponovitelj, kar se v živahnem omrežju hitro nabere.';

  @override
  String get healthRule_appNotifyAdvertFix => 'Izklopi obvestila o objavah.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Kanal Public vam pošilja obvestila';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'V Public lahko piše vsak v omrežju, zato vas lahko pogosto obvešča. Utišajte ga in pustite obvestila o omembah vklopljena: še vedno boste vedeli, ko kdo govori z vami ali o vas.';

  @override
  String get healthRule_appNotifyPublicChannelFix => 'Utišaj kanal Public.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Sledenje sporočilom je izklopljeno';

  @override
  String get healthRule_appMessageTracingFix => 'Vklopi sledenje sporočilom.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Neposredna sporočila dobijo premalo poskusov';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Z manj kot 4 poskusi dobi neposredno sporočilo en poskus po poti, preden ga aplikacija poplavno pošlje po vsem omrežju. S 4 ali 5 lahko najprej dobi drugi poskus po poti, če ima aplikacija kakšno za poskusiti, zato več sporočil pride brez poplave. Če je nima, gre dodatni poskus poplavno.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Nastavi poskuse za neposredna sporočila na 4.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Ponovitve sporočil v kanalih';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Nastavi ponovitve sporočil v kanalih na 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Neslišanim sporočilom v kanalih dajte več poskusov';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Ko vaš radio ne sliši nobenega ponovitelja, da bi posredoval sporočilo v kanalu, ga MeshTrax pošlje znova največ enkrat. Z vklopljenim »Preverjaj pošiljanje pri opazovalcih« najprej vpraša strežnik opazovalcev in nikoli znova ne pošlje sporočila, ki ga je opazovalec slišal, zato gredo dodatni poskusi samo sporočilom, ki res niso odšla. »Popravi« nastavi ponovitve v kanalih na 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Nastavi ponovitve sporočil v kanalih na 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Novi klepeti niso označeni kot priljubljeni';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Ko je seznam stikov poln, lahko radio prepiše stik, ki ni priljubljen. Če ljudi označite kot priljubljene, ko z njimi začnete klepet, ostanejo na radiu.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Samodejno označi nove klepete kot priljubljene.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Klepeti se odprejo pri najnovejšem sporočilu';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Klepet z neprebranimi sporočili se odpre pri najnovejšem, zato lahko prejšnja zgrešite. Skok na najstarejše neprebrano vas postavi na prvo, ki ga še niste prebrali.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Vklopi skok na najstarejše neprebrano sporočilo.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Vsi pošiljatelji v kanalu imajo isto barvo imena';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Če ima vsak pošiljatelj svojo barvo, v živahnem kanalu laže vidite, kdo je kaj rekel.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Vklopi barvna imena pošiljateljev.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'Oblikovanje besedila je izklopljeno';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Sporočila prikazujejo surove znake, na primer **krepko**, namesto oblikovanja, ki ga predstavljajo.';

  @override
  String get healthRule_appTextFormattingFix => 'Vklopi oblikovanje besedila.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Samodejna povezava z zadnjim radiem je izklopljena';

  @override
  String get healthRule_appAutoConnectFix =>
      'Vklopi samodejno povezavo z zadnjim radiem.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Stiki se ob vsaki povezavi prenesejo v celoti';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Ob vsaki povezavi aplikacija prenese ves vaš seznam stikov, kar lahko pri nekaj sto stikih traja 25 sekund. Postopna sinhronizacija vpraša samo po spremembah, zato je ponovna povezava veliko hitrejša.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Vklopi postopno sinhronizacijo stikov.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder je izklopljen';

  @override
  String get healthRule_appPathfinderWhy =>
      'Vaš radio si zapomni eno pot do vsakega stika in poplavi vse omrežje, ko ta pot odpove. Pathfinder se uči poti iz vsega, kar radio sliši, najprej poskusi najboljše in poplavi samo v skrajnem primeru. Preden začne pomagati, potrebuje nekaj ur poslušanja, in dokler se poti ne nauči, gredo sporočila temu stiku poplavno.';

  @override
  String get healthRule_appPathfinderFix => 'Vklopi Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'Dnevnik za odpravljanje napak aplikacije je vklopljen';

  @override
  String get healthRule_appDebugLogWhy =>
      'Dnevnik za odpravljanje napak hrani do 20.000 vrstic, v pomnilniku in v datoteki. Izklopite ga, razen če iščete vzrok težave.';

  @override
  String get healthRule_appDebugLogFix =>
      'Izklopi dnevnik za odpravljanje napak.';

  @override
  String get healthRule_appBatterySleepTitle => 'Telefon lahko MeshTrax uspava';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Ta telefon lahko ustavi aplikacije v ozadju, da prihrani baterijo, s tem pa prekine povezavo z radiem. Pri izklopljenem zaslonu sporočila morda ne prihajajo več.';
}
