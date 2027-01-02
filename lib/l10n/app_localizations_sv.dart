// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Swedish (`sv`).
class AppLocalizationsSv extends AppLocalizations {
  AppLocalizationsSv([String locale = 'sv']) : super(locale);

  @override
  String get tray_photo => 'Foto';

  @override
  String get photo_settingsTitle => 'Foton';

  @override
  String photo_enableHint(String size) {
    return 'Skicka och se foton via radion. Kräver fotomodellen på $size på den här telefonen.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Foto till $channel';
  }

  @override
  String get photo_squareIntro =>
      'Välj ett foto och välj sedan kvadraten som ska skickas.';

  @override
  String get photo_takePhoto => 'Ta ett foto';

  @override
  String get photo_choosePhoto => 'Välj ett foto';

  @override
  String get photo_chooseAnother => 'Välj ett annat foto';

  @override
  String get photo_cropHint =>
      'Flytta och zooma tills det viktiga fyller kvadraten.';

  @override
  String get photo_preview => 'Förhandsgranska';

  @override
  String get photo_changeCrop => 'Ändra beskärning';

  @override
  String get photo_checkingAndCoding => 'Kontrollerar och kodar fotot…';

  @override
  String get photo_modelMissing =>
      'Fotomodellen finns inte på den här enheten. Slå på Foton i Appinställningar, Meddelanden, för att ladda ner den.';

  @override
  String get photo_previewNoMemory =>
      'Inte tillräckligt med minne här för att visa vad de kommer att se. Du kan ändå skicka det.';

  @override
  String get photo_rebuildingPreview =>
      'Återskapar det de kommer att se… cirka 20 sekunder';

  @override
  String photo_prepareFailed(String error) {
    return 'Kunde inte förbereda fotot: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Det här fotot kan inte skickas: säkerhetskontrollen flaggade det.';

  @override
  String get photo_tagTitle => 'Etikett (valfri)';

  @override
  String get photo_blurFaces => 'Sudda ut ansikten';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ansikten suddade',
      one: '1 ansikte suddat',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ansikten täckta med grått: även suddat klarade fotot inte säkerhetskontrollen',
      one: '1 ansikte täckt med grått: även suddat klarade fotot inte säkerhetskontrollen',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Bifoga plats';

  @override
  String get photo_noPosition => 'Din radio har ingen plats';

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
    return '$position, på ungefär $distance när';
  }

  @override
  String get photo_zeroHop => 'Nollhopp';

  @override
  String get photo_subjectOnly => 'Bara motivet';

  @override
  String get photo_autoCrop => 'Beskär automatiskt';

  @override
  String get photo_tapWhatMatters =>
      'Tryck på det som är viktigt. Tryck på fler saker för att lägga till dem.';

  @override
  String get photo_outlining => 'Tar fram konturen…';

  @override
  String get photo_clearTaps => 'Rensa';

  @override
  String get photo_nothingThere =>
      'Ingen kontur hittades där. Tryck mitt på föremålet.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Kanalen är inställd på ”Bara i närheten”';

  @override
  String get photo_repairPacket => 'Reparationspaket';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paket',
      one: '1 paket',
    );
    return '$_temp0 · tar cirka $sendTime att skicka';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'På MeshCore-frekvenser skickar en radio ett foto via repeatrar per $gap minuter. Du kan skicka ett till via repeatrar om $minutes min, eller ett med nollhopp nu.';
  }

  @override
  String get photo_send => 'Skicka';

  @override
  String get photo_sending => 'Skickar…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Paket $sent av $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Paket $sent av $total (reparation)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Paket $sent av $total igen';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Paket $sent av $total: frågar observatörer';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Paket $sent av $total: väntar på en repeater som hör den här radion';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Nästa foto via repeatrar om $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'På MeshCore-frekvenser delar foton etern med alla: efter ett foto på $packets paket via repeatrar väntar nästa $gap minuter. Ett foto med nollhopp når bara radioapparaterna nära dig och kan skickas nu.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Foton via repeatrar väntar efter ditt senaste';

  @override
  String photo_getPhotosHint(String size) {
    return 'För att se det behöver den här telefonen fotomodellen: $size.';
  }

  @override
  String get photo_photosOffHint => 'Foton är avstängda på den här telefonen.';

  @override
  String get photo_getPhotos => 'Slå på foton';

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
  String get photo_getPhotosTitle => 'Slå på foton?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax laddar ner fotomodellen, $size, så att den kan visa fotona du tar emot. Håll MeshTrax öppet tills det är klart; nedladdningen visas också i Appinställningar, Meddelanden, Foton.';
  }

  @override
  String get photo_getPhotosWifi => 'Nedladdningen väntar på wifi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got av $total paket';
  }

  @override
  String photo_receivingLost(int lost) {
    return '$lost saknas';
  }

  @override
  String get photo_askForRest => 'Be om resten';

  @override
  String photo_askIn(String time) {
    return 'Be om resten om $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bad om $count paket',
      one: 'Bad om 1 paket',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Frågar…';

  @override
  String get photo_othersAsked => 'Någon har frågat; väntar';

  @override
  String get photo_askFailed => 'Kunde inte be om resten';

  @override
  String get photo_waitingToSend => 'Väntar på att skickas';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Skickat · repeatrar skickade vidare $heard av dess $total paket';
  }

  @override
  String get photo_stopSending => 'Sluta skicka';

  @override
  String get photo_sendStopped => 'Stoppat';

  @override
  String photo_notSent(String error) {
    return 'Inte skickat: $error';
  }

  @override
  String get photo_errorNotConnected => 'inte ansluten till en radio';

  @override
  String get photo_errorNoAnswer => 'radion svarade inte';

  @override
  String get photo_errorUnheard => 'ingen repeater hörde den här radion';

  @override
  String photo_errorRefused(int code) {
    return 'radion avvisade ett paket (fel $code)';
  }

  @override
  String get photo_confirmTitle => 'Skicka foto';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Foton i $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'De flesta här kommer inte att se det: bara MeshTrax visar foton.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Det här fotot tar $airtime sändningstid, lika mycket som $messages textmeddelanden.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Varje repeater som skickar det vidare sänder hela fotot igen, på en frekvens som alla omkring dig delar.';

  @override
  String get photo_openChannelBetter =>
      'Bättre: nollhopp när folk är nära, eller en privat kanal med dem som vill ha foton. Beskär tätt: en enklare bild blir färre paket.';

  @override
  String get photo_dontShowAgain => 'Visa inte igen';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets paket, $airtime sändningstid: lika mycket som $messages textmeddelanden.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Alla i $channel som använder MeshTrax kan se det. Andra appar visar inte foton.';
  }

  @override
  String get photo_confirmFlood =>
      'Varje repeater som hör det skickar det igen.';

  @override
  String get photo_confirmZeroHop =>
      'Nollhopp: bara radioapparater inom direkt räckvidd tar emot det.';

  @override
  String get photo_label => 'AI-återskapad';

  @override
  String get photo_tapToView => 'Tryck för att visa';

  @override
  String get photo_enhance => 'Förstora 4×';

  @override
  String get photo_enhancing => 'Förstorar…';

  @override
  String get photo_save => 'Spara';

  @override
  String get photo_saved => 'Sparat i dina foton';

  @override
  String get photo_saveFailed => 'Kunde inte spara fotot.';

  @override
  String get photo_details => 'Om det här fotot';

  @override
  String photo_caption(int bytes) {
    return 'Återskapat av en AI-modell från $bytes byte. Fina detaljer är genererade, inte skickade: skyltar och text kommer inte fram. Ingen dokumentation av vad som fanns där.';
  }

  @override
  String get photo_enlargedNote =>
      'Förstorad 4× på den här telefonen: fina detaljer kan vara påhittade.';

  @override
  String get photo_enlargeNoMemory =>
      'Inte tillräckligt med ledigt minne för att förstora det nu. Stäng andra appar och försök sedan igen.';

  @override
  String get photo_enlargeFlagged =>
      'Den förstorade bilden klarade inte säkerhetskontrollen och visas därför inte.';

  @override
  String get photo_enlargeFailed => 'Kunde inte förstora fotot.';

  @override
  String get photo_enlargeAutomatically => 'Förstora foton automatiskt';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Av: tryck på ett foto i helskärm för att förstora det 4×. På: det förstoras när det öppnas.';

  @override
  String get photo_liftWaits => 'Nödläge: ingen väntan mellan foton';

  @override
  String get photo_liftWaitsHint =>
      'I en timme går dina foton via repeatrar utan väntetiden efter ditt senaste. Sedan gäller väntetiden igen.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'På: $minutes min till, sedan gäller väntetiden igen';
  }

  @override
  String get photo_liftWaitsTitle => 'Häva väntetiden för foton?';

  @override
  String get photo_liftWaitsBody =>
      'På MeshCore-frekvenser delar foton etern med alla, och väntetiden mellan dem håller etern fri för meddelanden. Häv den bara i ett nödläge: under den närmaste timmen går dina foton via repeatrar utan att vänta. Sedan gäller väntetiden igen.';

  @override
  String get photo_liftWaitsOn => 'Slå på';

  @override
  String get photo_rebuilding => 'Återskapar… cirka 20 s';

  @override
  String get photo_hiddenFlagged => 'Bild dold: flaggad som olämplig';

  @override
  String get photo_hiddenReported => 'Foto dolt: du rapporterade det';

  @override
  String get photo_noMemory =>
      'Inte tillräckligt med minne för att återskapa det här fotot just nu. Stäng andra appar eller starta om MeshTrax och försök sedan igen.';

  @override
  String get photo_rebuildFailed => 'Det här fotot kunde inte återskapas.';

  @override
  String get photo_report => 'Rapportera';

  @override
  String photo_block(String name) {
    return 'Blockera $name';
  }

  @override
  String photo_blockedSender(String name) {
    return '$name har blockerats';
  }

  @override
  String get photo_reportTitle => 'Rapportera det här fotot';

  @override
  String get photo_reportBody =>
      'Fotot döljs direkt och för gott på den här telefonen, och appen skickar en rapport till MeshTrax-utvecklaren, nu eller när det finns internet. Inget annat från din telefon skickas.';

  @override
  String get photo_reportInclude => 'Bifoga fotot';

  @override
  String get photo_reportIncludeHint =>
      'Dess kod, några hundra byte, som fotot kan återskapas från. Inte själva bilden.';

  @override
  String get photo_reportReason => 'Vad är fel? (valfritt)';

  @override
  String get photo_reportedSent =>
      'Fotot är dolt och rapporten är skickad. Tack.';

  @override
  String get photo_reportedQueued =>
      'Fotot är dolt. Rapporten skickas när det finns internet.';

  @override
  String photo_reportPending(String name) {
    return 'Fotorapport: $name';
  }

  @override
  String get photo_reportPendingHint => 'Väntar på internet för att skicka';

  @override
  String get photo_reportStillWaiting =>
      'Fortfarande inget internet. Rapporten skickas senare.';

  @override
  String get photo_autoRebuild => 'Återskapa mottagna foton automatiskt';

  @override
  String get photo_autoRebuildHint =>
      'Av: tryck på ett foto för att återskapa det. På: varje foto återskapas när det kommer fram, medan MeshTrax är öppet och telefonen har tillräckligt med minne.';

  @override
  String get photo_modelTitle => 'Fotomodell';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done av $total';
  }

  @override
  String get photo_modelChecking => 'Kontrollerar nedladdningen…';

  @override
  String get photo_modelRetrying => 'Försöker igen…';

  @override
  String get photo_modelPaused => 'Pausad';

  @override
  String get photo_modelWaitingWifi => 'Väntar: nedladdningar väntar på wifi';

  @override
  String get photo_modelWaiting => 'Väntar…';

  @override
  String photo_modelInstalled(String size) {
    return 'På den här enheten ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Nedladdningen misslyckades: $error';
  }

  @override
  String get photo_modelNoReason => 'ingen orsak angiven';

  @override
  String photo_modelNeeded(String size) {
    return 'Behövs för att skicka och återskapa foton: $size';
  }

  @override
  String get photo_keepOpen =>
      'Håll MeshTrax öppet tills nedladdningen är klar. Förloppet visas också i Offlinekartor.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licenser';
  }

  @override
  String get photo_cancelDownload => 'Avbryt nedladdningen';

  @override
  String get photo_downloadModel => 'Ladda ner fotomodellen';

  @override
  String get photo_tryAgain => 'Försök igen';

  @override
  String get photo_deleteModel => 'Ta bort fotomodellen';

  @override
  String get photo_downloadLicences => 'Ladda ner licenstexterna';

  @override
  String get photo_deleteModelTitle => 'Ta bort fotomodellen?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Foton kan inte skickas eller återskapas förrän den laddas ner igen ($size).';
  }

  @override
  String get photo_keep => 'Behåll';

  @override
  String photo_downloadName(int index, int count) {
    return 'Fotomodell ($index av $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Fotomodellens licens ($index av $count)';
  }

  @override
  String get photo_licencesTitle => 'Fotomodellens licenser';

  @override
  String get photo_licencesIntro =>
      'Modellen som återskapar foton bygger på SD-Turbo från Stability AI, med bildkodeken AEIC och avkodaren från AdcSR; säkerhetskontrollen använder en bildklassificerare som bygger på SwiftFormer. Här är upphovsrättsmeddelandet och licenserna som följer med dem.';

  @override
  String get photo_licencesMissing =>
      'Licenstexterna laddas ner med fotomodellen.';

  @override
  String photo_message(String id) {
    return '📷 Foto $id';
  }

  @override
  String photo_messageWithTag(String id, String tag) {
    return '📷 Foto $id · $tag';
  }

  @override
  String photo_incomplete(String id, int got, int total) {
    return '📷 Foto $id ofullständigt: $got av $total paket';
  }

  @override
  String get photo_incompleteTitle => 'Ofullständigt foto';

  @override
  String photo_unreadable(String id) {
    return '📷 Foto $id kunde inte läsas';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Foto $id kräver en nyare MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Nod $id';
  }

  @override
  String get photo_chatPhoto => '📷 Foto';

  @override
  String get photo_cameraDenied =>
      'MeshTrax kan inte använda kameran. Du kan tillåta det i telefonens inställningar.';

  @override
  String photo_pickFailed(String error) {
    return 'Inget foto: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Chattar';

  @override
  String get chats_title => 'Chattar';

  @override
  String get newChat_title => 'Välj kontakt';

  @override
  String newChat_contactCount(int count) {
    return '$count kontakter';
  }

  @override
  String get newChat_myContacts => 'Mina kontakter';

  @override
  String get newChat_discovered => 'Upptäckta';

  @override
  String get repeaters_title => 'Hantera repeatrar';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeatrar',
      one: '1 repeater',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeatrar',
      one: '1 repeater',
    );
    return '$shown av $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Radera repeatrar';

  @override
  String get repeaters_olderThan => 'Äldre än';

  @override
  String get repeaters_anyAge => 'Alla åldrar';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours tim ($days dagar)';
  }

  @override
  String get repeaters_favoritesKept => 'Favoriter behålls.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeatrar raderade',
      one: '1 repeater raderad',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Kontakter';

  @override
  String get nav_channels => 'Kanaler';

  @override
  String get nav_map => 'Karta';

  @override
  String get common_cancel => 'Avbryt';

  @override
  String get common_syncing_device_info => 'Läser enhetsinfo...';

  @override
  String get common_syncing_contacts => 'Läser kontakter...';

  @override
  String get common_syncing_channels => 'Läser kanaler...';

  @override
  String get common_syncing_messages => 'Läser meddelanden...';

  @override
  String get common_ok => 'Okej';

  @override
  String get common_experimental => 'EXPERIMENTELL';

  @override
  String get common_connect => 'Anslut';

  @override
  String get common_unknownDevice => 'Okänd enhet';

  @override
  String get common_save => 'Spara';

  @override
  String get common_delete => 'Radera';

  @override
  String get common_deleteAll => 'Ta bort alla';

  @override
  String get common_close => 'Stänga';

  @override
  String get common_edit => 'Redigera';

  @override
  String get common_add => 'Lägg till';

  @override
  String get common_settings => 'Inställningar';

  @override
  String get common_disconnect => 'Koppla från';

  @override
  String get common_connected => 'Ansluten';

  @override
  String get common_disconnected => 'Ansluten';

  @override
  String get common_connectionLost => 'Anslutningen bröts. Ansluter igen...';

  @override
  String get common_reconnecting => 'Ansluter igen...';

  @override
  String get common_create => 'Skapa';

  @override
  String get common_continue => 'Fortsätt';

  @override
  String get common_share => 'Dela';

  @override
  String get common_copy => 'Kopiera';

  @override
  String get common_retry => 'Försök igen';

  @override
  String get common_hide => 'Dölj';

  @override
  String get common_remove => 'Ta bort';

  @override
  String get common_enable => 'Aktivera';

  @override
  String get common_disable => 'Inaktivera';

  @override
  String get common_reboot => 'Start om';

  @override
  String get common_loading => 'Laddar...';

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
  String get tcpScreenTitle => 'Anslut via TCP';

  @override
  String get tcpHostLabel => 'IP-adress';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Ange slutpunkt och anslut';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Anslutning till $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'IP-adress krävs.';

  @override
  String get tcpErrorPortInvalid => 'Porten måste vara mellan 1 och 65535.';

  @override
  String get tcpErrorUnsupported =>
      'TCP-transport fungerar inte på denna plattform.';

  @override
  String get tcpErrorTimedOut => 'TCP-anslutningen har tidsut gått.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Fel vid TCP-anslutning: $error';
  }

  @override
  String get usbScreenTitle => 'Anslut via USB';

  @override
  String get usbScreenSubtitle =>
      'Välj en detekterad seriell enhet och anslut direkt till din MeshCore-nod.';

  @override
  String get usbScreenStatus => 'Välj en USB-enhet';

  @override
  String get usbScreenNote =>
      'USB-seriell kommunikation är aktiv på stödda Android-enheter och på skrivbordsplattformar.';

  @override
  String get usbScreenEmptyState =>
      'Inga USB-enheter hittades. Anslut en och uppdatera.';

  @override
  String get usbErrorPermissionDenied => 'Tillgången via USB nekas.';

  @override
  String get usbErrorDeviceMissing =>
      'Den valda USB-enheten är inte längre tillgänglig.';

  @override
  String get usbErrorInvalidPort => 'Välj en giltig USB-enhet.';

  @override
  String get usbErrorBusy =>
      'En annan förfrågan om USB-anslutning är redan pågående.';

  @override
  String get usbErrorNotConnected => 'Ingen USB-enhet är ansluten.';

  @override
  String get usbErrorOpenFailed =>
      'Misslyckades med att öppna det valda USB-enheten.';

  @override
  String get usbErrorConnectFailed =>
      'Kunde inte ansluta till det valda USB-enheten.';

  @override
  String get usbErrorUnsupported =>
      'USB-seriell kommunikation stöds inte på denna plattform.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Den här versionen saknar sitt USB-seriebibliotek, så USB-enheter kan inte öppnas. Installera om MeshTrax eller rapportera den här versionen som trasig.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Den här webbläsaren stöder inte Web Serial. Använd Chrome eller Edge via HTTPS (eller localhost).';

  @override
  String get usbErrorAlreadyActive => 'En USB-anslutning är redan aktiv.';

  @override
  String get usbErrorNoDeviceSelected => 'Ingen USB-enhet valdes.';

  @override
  String get usbErrorPortClosed => 'USB-anslutningen är inte aktiv.';

  @override
  String get usbErrorConnectTimedOut =>
      'Anslutningen har tidsutgått. Se till att enheten har rätt USB-firmware.';

  @override
  String get usbFallbackDeviceName => 'Seriell USB-enhet';

  @override
  String get usbStatus_notConnected => 'Välj en USB-enhet';

  @override
  String get usbStatus_connecting => 'Anslutning till USB-enhet...';

  @override
  String get usbStatus_searching => 'Söker efter USB-enheter...';

  @override
  String usbConnectionFailed(String error) {
    return 'Fel vid USB-anslutning: $error';
  }

  @override
  String get scanner_scanning => 'Söker efter enheter...';

  @override
  String get scanner_connecting => 'Anslutning...';

  @override
  String get scanner_disconnecting => 'Anslutning bryts...';

  @override
  String get scanner_notConnected => 'Inte ansluten';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Ansluten till $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Visa alla Bluetooth-enheter';

  @override
  String get scanner_showMeshCoreOnly => 'Visa bara MeshCore-radioapparater';

  @override
  String get scanner_radioNotResponding =>
      'Radion svarar inte. Den kan behöva parkopplas: öppna Bluetooth-inställningarna, lägg till radion och ange dess PIN, och försök sedan igen.';

  @override
  String get scanner_pairingFailed =>
      'Bluetooth-parkopplingen avbröts eller misslyckades. Se till att inget annat (som din telefon) är anslutet till radion, försök sedan igen och ange dess PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Anslutning misslyckades: $error';
  }

  @override
  String get scanner_stop => 'Stoppa';

  @override
  String get scanner_scan => 'Skanna';

  @override
  String get scanner_scanFromImage => 'Skanna från bild';

  @override
  String get scanner_noQrFoundInImage =>
      'Ingen giltig QR-kod hittades i bilden';

  @override
  String get scanner_bluetoothOff => 'Bluetooth är avstängt';

  @override
  String get scanner_bluetoothOffMessage =>
      'Vänligen aktivera Bluetooth för att söka efter enheter.';

  @override
  String get scanner_chromeRequired => 'Chrome-webbläsare krävs';

  @override
  String get scanner_chromeRequiredMessage =>
      'Denna webbapplikation kräver Google Chrome oder en Chromium-baserader webbläsare för Bluetooth-stöd.';

  @override
  String get scanner_enableBluetooth => 'Aktivera Bluetooth';

  @override
  String get device_quickSwitch => 'Snabb växling';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Hälsokontroll';

  @override
  String get healthCheck_subtitle =>
      'Kontrollera inställningarna för appen och radion';

  @override
  String get healthCheck_running => 'Kontrollerar inställningarna…';

  @override
  String get healthCheck_waitingForSync =>
      'Radion synkroniserar fortfarande. Kontrollen startar när den är klar.';

  @override
  String get healthCheck_noRadio =>
      'Ingen radio är ansluten, så radions inställningar kontrollerades inte.';

  @override
  String get healthCheck_partial =>
      'Vissa av radions inställningar kunde inte läsas, så resultaten kanske inte är aktuella. Kontrollera igen om en stund.';

  @override
  String get healthCheck_allClear => 'Allt ser bra ut.';

  @override
  String get healthCheck_problems => 'Problem';

  @override
  String get healthCheck_suggestions => 'Förslag';

  @override
  String get healthCheck_tips => 'Tips';

  @override
  String healthCheck_passed(int count) {
    return 'Godkända kontroller: $count';
  }

  @override
  String get healthCheck_runAgain => 'Kontrollera igen';

  @override
  String get healthCheck_fix => 'Åtgärda';

  @override
  String get healthCheck_fixFailed =>
      'Ändringen gick inte igenom. Kontrollera anslutningen till radion och försök igen.';

  @override
  String get healthCheck_openFailed =>
      'Det gick inte att öppna den inställningssidan. Ändra det i enhetens inställningar.';

  @override
  String get healthCheck_hide => 'Visa inte igen';

  @override
  String healthCheck_showHidden(int count) {
    return 'Visa dolda resultat: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Åtgärda alla ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Göra dessa ändringar?';

  @override
  String get healthCheck_promptTitle => 'Köra en hälsokontroll?';

  @override
  String get healthCheck_promptBody =>
      'Se vad som kan fungera bättre i appens och radions inställningar, bland annat för att få färre notiser.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Se vad som kan fungera bättre i appens och radions inställningar.';

  @override
  String get healthCheck_promptRun => 'Kör kontroll';

  @override
  String get healthCheck_promptLater => 'Inte nu';

  @override
  String get settings_title => 'Inställningar';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'TRAX-läget är på';

  @override
  String get trax_isOff => 'TRAX-läget är av';

  @override
  String get trax_intro =>
      'Flyttar din radio till gruppens frekvens. Det vanliga meshet hör dig inte förrän du lämnar TRAX.';

  @override
  String get trax_now => 'Nu';

  @override
  String get trax_inTrax => 'I TRAX-läge';

  @override
  String get trax_repeatOn => '”Upprepa utan elnät” på';

  @override
  String get trax_savedNote => '”Lämna TRAX” återställer inställningarna.';

  @override
  String trax_until(String time) {
    return 'Till $time';
  }

  @override
  String get trax_noEnd => 'Ange när turen slutar i TRAX-inställningar.';

  @override
  String get trax_tellsNot => 'Säger inte till gruppen.';

  @override
  String get trax_noChannel =>
      'Välj en turkanal i TRAX-inställningar, eller stäng av ”Säg till gruppen”.';

  @override
  String get trax_trailhead =>
      'Byt vid startpunkten, när radion har GPS-position.';

  @override
  String get trax_settings => 'TRAX-inställningar';

  @override
  String get trax_switch => 'Byt till TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hörda på TRAX ($count): $names',
      zero: 'Ingen hörd på TRAX än',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Kontrollera igen';

  @override
  String get trax_noSaved =>
      'Inga sparade inställningar på den här telefonen: ”Lämna TRAX” frågar vilken förinställning den ska gå tillbaka till.';

  @override
  String get trax_leave => 'Lämna TRAX';

  @override
  String get trax_unsupported =>
      'Radions firmware kan inte vidarebefordra åt andra. Uppdatera den för att använda TRAX-läget.';

  @override
  String get trax_stepTelling => 'Säger till gruppen…';

  @override
  String get trax_stepSwitching => 'Byter…';

  @override
  String get trax_stepChecking => 'Skickar gruppkontrollen…';

  @override
  String get trax_stepLeaving => 'Lämnar…';

  @override
  String get trax_errorBusy =>
      'Radion är fortfarande upptagen. Försök igen om en stund.';

  @override
  String get trax_errorRefused =>
      'Radion tog inte emot inställningarna. Inget har ändrats.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Den här radion kan inte vidarebefordra på $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'TRAX-meddelandet bekräftades inte. Säg till gruppen på annat sätt.';

  @override
  String get trax_preset => 'Förinställning';

  @override
  String get trax_presetMesh => 'Meshets egen';

  @override
  String get trax_presetLongRange => 'Lång räckvidd';

  @override
  String get trax_presetLongRangeHint =>
      'Når lite längre; meddelanden tar ~3× så lång tid.';

  @override
  String get trax_tripChannel => 'Turkanal';

  @override
  String get trax_tripChannelHint => 'Endast privata kanaler';

  @override
  String get trax_none => 'Ingen';

  @override
  String get trax_tripEnds => 'Turen slutar';

  @override
  String get trax_notSet => 'Inte angivet';

  @override
  String get trax_tellGroup => 'Säg till gruppen';

  @override
  String get trax_tellGroupHint =>
      'Postar i turkanalen; de andra följer med ett tryck.';

  @override
  String get trax_keepTrack => 'Behåll mitt spår';

  @override
  String get trax_keepTrackHint =>
      'Hur långt bakåt din linje går, för dig och turen. Äldre delar raderas på alla telefoner.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours timmar';
  }

  @override
  String get trax_keepTrackWeek => '1 vecka';

  @override
  String get trax_icon => 'Din ikon';

  @override
  String get trax_iconHint => 'Så ser turens medlemmar dig på kartan.';

  @override
  String get trax_iconHike => 'Vandring';

  @override
  String get trax_iconVehicle => 'Fordon';

  @override
  String get trax_iconBoat => 'Båt';

  @override
  String get trax_iconMotorcycle => 'Motorcykel';

  @override
  String get trax_iconBicycle => 'Cykel';

  @override
  String get trax_iconAircraft => 'Flygplan';

  @override
  String get trax_iconCamp => 'Läger';

  @override
  String trax_followBody(String name, String time) {
    return '$name har bytt till TRAX-läge till $time. Byta du också?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Flyttar din radio till $settings. Det vanliga meshet hör dig inte förrän du lämnar TRAX.';
  }

  @override
  String get trax_switchToo => 'Byt också';

  @override
  String get trax_notNow => 'Inte nu';

  @override
  String trax_leaveBody(String name) {
    return '$name lämnar TRAX-läget. Lämna du också?';
  }

  @override
  String get trax_leaveToo => 'Lämna också';

  @override
  String get trax_stillOn => 'Fortfarande i TRAX-läge. Lämna?';

  @override
  String get trax_pickPreset => 'Tillbaka till vilken förinställning?';

  @override
  String get trax_pickPresetHint =>
      'Den här telefonen har inga sparade inställningar för radion: en annan telefon bytte den.';

  @override
  String trax_cardOn(String name) {
    return '$name har bytt till TRAX-läge';
  }

  @override
  String trax_cardOff(String name) {
    return '$name lämnar TRAX-läget';
  }

  @override
  String get trax_cardYouOn => 'Du bytte till TRAX-läge';

  @override
  String get trax_cardYouOff => 'Du lämnade TRAX-läget';

  @override
  String get trax_youreOn => 'Du är på TRAX';

  @override
  String get trax_ended => 'Avslutad';

  @override
  String get trax_notificationText =>
      'Det vanliga meshet hör dig inte. Öppna MeshTrax för att lämna.';

  @override
  String get trax_endedTitle => 'Turen har slutat';

  @override
  String get trax_endedText =>
      'Fortfarande i TRAX-läge: det vanliga meshet hör dig inte.';

  @override
  String get trip_members => 'Turens medlemmar';

  @override
  String get trip_pickChannel =>
      'Välj en turkanal: alla som skriver där är medlemmar.';

  @override
  String get trip_noPosts => 'Ingen har skrivit på turkanalen än.';

  @override
  String get trip_notContact => 'Inte en kontakt på den här radion';

  @override
  String get trip_canAsk => 'Kan fråga din radio';

  @override
  String get trip_addMember => 'Lägg till en medlem';

  @override
  String get trip_askMyRadio => 'Medlemmar får fråga min radio';

  @override
  String get trip_askMyRadioHint =>
      'Var den är, och dess batteri. Slår på GPS. Slutar när du lämnar TRAX efter turen.';

  @override
  String trip_shareOff(String setting) {
    return '$setting är av: medlemmar kan inte fråga.';
  }

  @override
  String get trip_advertsHint =>
      'I TRAX-läge. Alla inom räckhåll kan läsa den.';

  @override
  String get trip_sosTitle => 'Ska ett SOS höras även i Stör ej?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on av $total på TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: inte hörd än';
  }

  @override
  String trip_asking(String name) {
    return '$name: frågar radion…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: inget svar';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Din plats skickas till turen var $minutes min.';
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
      'Den här radions firmware kan inte skicka din plats till turen. Uppdatera den.';

  @override
  String get trax_locationsNoChannel =>
      'Välj en turkanal i TRAX-inställningarna för att dela platser.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: ingen plats än';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Uppdatera MeshTrax för att se $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Uppdatera MeshTrax för att se någon på den här turen';

  @override
  String get trax_mayBeOld => 'kan vara gammal';

  @override
  String get trax_askTrack => 'Be om spår';

  @override
  String trax_trackAsked(String time) {
    return 'Spår begärt kl. $time';
  }

  @override
  String get trax_group => 'TRAX-grupp';

  @override
  String get trax_tripChannelLocation =>
      'I TRAX-läge skickas din plats till den här kanalen.';

  @override
  String get map_lastHeard => 'Senast hörd';

  @override
  String get map_fromYou => 'Från dig';

  @override
  String get map_heading => 'Kurs';

  @override
  String get map_speed => 'Fart';

  @override
  String get map_notMoving => 'Står still';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'sedan $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Står still i $minutes min';
  }

  @override
  String get map_elevation => 'Höjd';

  @override
  String get map_radioBattery => 'Radions batteri';

  @override
  String get settings_deviceInfo => 'Enhetens information';

  @override
  String get settings_appSettings => 'Appinställningar';

  @override
  String get settings_appSettingsSubtitle =>
      'Meddelanden, notiser och kartinställningar';

  @override
  String get settings_nodeSettings => 'Nodinställningar';

  @override
  String get settings_nodeName => 'Nodnamn';

  @override
  String get settings_nodeNameNotSet => 'Inte angivet';

  @override
  String get settings_nodeNameHint => 'Ange nodnamn';

  @override
  String get settings_nodeNameUpdated => 'Namn uppdaterat';

  @override
  String get blePin_title => 'Bluetooth-PIN';

  @override
  String get blePin_default => 'Radions standard';

  @override
  String get blePin_defaultSubtitle =>
      'Slumpmässig på dess skärm, eller 123456 om den saknar skärm';

  @override
  String get blePin_fixed => 'Fast PIN';

  @override
  String get blePin_hint => '6 siffror';

  @override
  String get blePin_noLeadingZero => 'Får inte börja med 0';

  @override
  String get blePin_rebootNote => 'Radion använder den efter en omstart.';

  @override
  String get blePin_saved =>
      'PIN sparad. Radion använder den efter en omstart.';

  @override
  String get blePin_failed => 'Kunde inte spara PIN';

  @override
  String get bleName_title => 'Bluetooth-namn';

  @override
  String get bleName_label => 'Namn';

  @override
  String get bleName_help =>
      'Namnet som radion visar när du söker efter den via Bluetooth. Lämna tomt för radions standardnamn. Radion använder det efter en omstart. En radio med ett eget namn visas i sökningen bara med filterknappen på.';

  @override
  String get bleName_badChars =>
      'Ett namn får inte innehålla [ ] \\ : , ? eller *';

  @override
  String get bleName_tooLong => 'Namnet är för långt';

  @override
  String get bleName_saved =>
      'Namn sparat. Radion använder det efter en omstart.';

  @override
  String get bleName_failed => 'Radion tog inte emot namnet';

  @override
  String get buzzer_title => 'Summer';

  @override
  String get buzzer_subtitle =>
      'Radion piper vid ett meddelande när ingen app är ansluten till den';

  @override
  String get buzzer_failed => 'Radion ändrade inte summern';

  @override
  String get settings_radioSettings => 'Radioinställningar';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frekvens, effekt, spridningsfaktor';

  @override
  String get settings_traxSettingsSubtitle =>
      'Förinställning utanför nätet, turkanal, turens slut';

  @override
  String get settings_radioSettingsUpdated =>
      'Radioinställningarna har uppdaterats';

  @override
  String get settings_location => 'Plats';

  @override
  String get settings_locationSubtitle => 'GPS koordinater';

  @override
  String get settings_locationUpdated => 'Plats uppdaterad';

  @override
  String get settings_locationBothRequired => 'Ange både latitud och longitud.';

  @override
  String get settings_locationInvalid => 'Ogiltig latitud eller longitud.';

  @override
  String get settings_locationGPSEnable => 'Aktivera GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Aktivera automatiska uppdateringar av platsen med hjälp av GPS.';

  @override
  String get settings_latitude => 'Latitud';

  @override
  String get settings_longitude => 'Längdgrad';

  @override
  String get settings_contactSettings => 'Kontaktinställningar';

  @override
  String get settings_contactSettingsSubtitle =>
      'Inställningar för hur kontakter läggs till.';

  @override
  String get settings_privacyMode => 'Privatläge';

  @override
  String get settings_privacyModeSubtitle => 'Dölj namn/plats i annonser';

  @override
  String get settings_privacyModeToggle =>
      'Aktivera privatläge för att dölja ditt namn och din plats i annonser.';

  @override
  String get settings_privacyModeEnabled => 'Privatläget är aktiverat';

  @override
  String get settings_privacyModeDisabled => 'Privatläge är avstängt';

  @override
  String get settings_privacy => 'Inställningar för sekretess';

  @override
  String get settings_privacySubtitle =>
      'Kontrollera vilken information som delas.';

  @override
  String get settings_privacySettingsDescription =>
      'Välj vilken information din enhet delar med andra.';

  @override
  String get settings_denyAll => 'Neka alla';

  @override
  String get settings_allowByContact => 'Tillåt via kontaktflaggor';

  @override
  String get settings_allowAll => 'Tillåt alla';

  @override
  String get settings_telemetryBaseMode => 'Telemetribasläge';

  @override
  String get settings_telemetryLocationMode => 'Telemetritillstånd för plats';

  @override
  String get settings_telemetryEnvironmentMode => 'Telemetri miljöläge';

  @override
  String get settings_advertLocation => 'Annonsplacering';

  @override
  String get settings_advertLocationSubtitle => 'Inkludera plats i annonsen';

  @override
  String get settings_telemetryModeUpdated => 'Telemetri-läge uppdaterat';

  @override
  String get settings_actions => 'Åtgärder';

  @override
  String get settings_sendAdvertisement => 'Skicka Annons';

  @override
  String get settings_sendAdvertisementSubtitle => 'Sändning finns nu';

  @override
  String get settings_advertisementSent => 'Annons skickad';

  @override
  String get settings_syncTime => 'Synkroniseringstid';

  @override
  String get settings_syncTimeSubtitle => 'Ställ enheten till telefonens tid';

  @override
  String get settings_timeSynchronized => 'Tidssynkroniserat';

  @override
  String get settings_refreshContacts => 'Uppdatera Kontakter';

  @override
  String get settings_refreshContactsSubtitle =>
      'Ladda om kontaktlistan från enheten';

  @override
  String get settings_rebootDevice => 'Starta om enheten';

  @override
  String get settings_rebootDeviceSubtitle => 'Starta MeshCore-enheten';

  @override
  String get settings_rebootDeviceConfirm =>
      'Är du säker på att du vill starta om enheten? Du kommer att bli avkopplad.';

  @override
  String get settings_debug => 'Felsök';

  @override
  String get settings_bleDebugLog => 'BLE-felsökning';

  @override
  String get settings_bleDebugLogSubtitle => 'BLE-kommandon, svar och rådata';

  @override
  String get settings_appDebugLog => 'Appfelsökning';

  @override
  String get settings_appDebugLogSubtitle =>
      'Applikations felsökningsmeddelanden';

  @override
  String get settings_exportDatabase => 'Exportera meddelandedatabas';

  @override
  String get settings_exportDatabaseSubtitle =>
      'En kopia av alla chattar och kontakter, för felsökning. Håll den privat.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Databasen sparad i: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Exporten misslyckades: $error';
  }

  @override
  String get settings_about => 'Om';

  @override
  String get remoteBench_pill => 'Fjärrtestbänk';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => '2024 MeshCore Öppen Källkodsprojekt';

  @override
  String get settings_aboutDescription =>
      'En öppen källkods Flutter-klient för MeshCore LoRa meshnätverksenheter.';

  @override
  String get settings_reportBug => 'Rapportera ett fel';

  @override
  String get settings_reportBugSubtitle => 'Öppnar en felrapport på GitHub';

  @override
  String get settings_infoName => 'Namn';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Batteri';

  @override
  String get settings_infoPublicKey => 'Allmänt nyckel';

  @override
  String get settings_infoContactsCount => 'Kontakterantal';

  @override
  String get settings_infoChannelCount => 'Kanalantal';

  @override
  String get settings_presets => 'Fördefinierade inställningar';

  @override
  String get settings_presetSaveAs => 'Spara som förinställning';

  @override
  String get settings_presetName => 'Namn';

  @override
  String get settings_presetNameTaken =>
      'Det finns redan en förinställning med det namnet';

  @override
  String get settings_presetDelete => 'Radera förinställning';

  @override
  String get settings_frequency => 'Frekvens (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2500,0';

  @override
  String get settings_frequencyInvalid => 'Ogiltig frekvens (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Bandbredd';

  @override
  String get settings_spreadingFactor => 'Spreadingfaktor';

  @override
  String get settings_codingRate => 'Kodningsgrad';

  @override
  String get settings_txPower => 'TX-effekt (dBm)';

  @override
  String get settings_txPowerInvalid => 'Ogiltig TX-effekt';

  @override
  String get settings_clientRepeat => 'Upprepa utan elnät';

  @override
  String get settings_clientRepeatSubtitle =>
      'Låt enheten repetera nätpaket för andra användare.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'För att kunna kommunicera utanför elnätet krävs frekvenserna 433, 869 eller 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Fel: $message';
  }

  @override
  String get appSettings_title => 'Appinställningar';

  @override
  String get appSettings_appearance => 'Utseende';

  @override
  String get appSettings_theme => 'Tema';

  @override
  String get appSettings_themeSystem => 'Systemstandard';

  @override
  String get appSettings_themeLight => 'Ljus';

  @override
  String get appSettings_themeDark => 'Mörk';

  @override
  String get appSettings_language => 'Språk';

  @override
  String get appSettings_languageSystem => 'Systemstandard';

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
  String get appSettings_languageRu => 'Ryska';

  @override
  String get appSettings_languageUk => 'Ukrainska';

  @override
  String get appSettings_enableMessageTracing => 'Aktivera meddelandespårning';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Visa detaljerade metadata om dirigering och tidsinställningar för meddelanden';

  @override
  String get appSettings_senderNameColors => 'Färgglada avsändarnamn';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Ge varje avsändare i kanaler en egen namnfärg. Av använder temafärgen för alla.';

  @override
  String get appSettings_mutedCount => 'Antal olästa för tystade chattar';

  @override
  String get colorName_red => 'Röd';

  @override
  String get colorName_grey => 'Grå';

  @override
  String get colorName_blue => 'Blå';

  @override
  String get colorName_teal => 'Blågrön';

  @override
  String get colorName_green => 'Grön';

  @override
  String get colorName_amber => 'Bärnsten';

  @override
  String get colorName_orange => 'Orange';

  @override
  String get colorName_pink => 'Rosa';

  @override
  String get colorName_purple => 'Lila';

  @override
  String get colorName_indigo => 'Indigo';

  @override
  String get colorName_brown => 'Brun';

  @override
  String get appSettings_showTextFormatting => 'Visa textformatering';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown i meddelanden: **fet**, *kursiv*, ||spoilers||, rubriker, listor och länkar. Andra MeshCore-appar visar råtecknen.';

  @override
  String get appSettings_notifications => 'Meddelanden';

  @override
  String get appSettings_enableNotifications => 'Aktivera Notifikationer';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Ta emot notiser för meddelanden och reklam';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Tillåtelse för notifikationer nekad';

  @override
  String get appSettings_notificationsEnabled => 'Notifikationer aktiverade';

  @override
  String get appSettings_notificationsDisabled => 'Meddelanden är avstängda';

  @override
  String get appSettings_messageNotifications => 'Meddelandekrav';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Visa notis när nya meddelanden tas emot';

  @override
  String get appSettings_channelMessageNotifications => 'Kanalmeddelandena';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Visa notis när meddelanden i kanal mottas';

  @override
  String get appSettings_advertisementNotifications => 'Annonsmeddelanden';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Visa notis när nya noder upptäcks';

  @override
  String get appSettings_messaging => 'Meddelanden';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Max antal försök för direktmeddelanden';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Sändförsök innan ett direktmeddelande eller ett inlägg i ett rum markeras som misslyckat. Kända rutter får de första försöken; resten skickas som översvämning.';

  @override
  String get appSettings_messageWaitLimit => 'Vänta på en repeater';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Hur länge ett direktmeddelande väntar på en repeater som hör din radio innan det misslyckas.';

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
      'Max antal nya försök för kanalmeddelanden';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Försöker igen så här många gånger tills minst en upprepning hörs';

  @override
  String get appSettings_heardCheck =>
      'Kontrollera sändningar med observatörer';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Fråga en observatörsserver om ett kanalmeddelande hördes innan det skickas igen';

  @override
  String get appSettings_heardServer => 'Observatörsserver';

  @override
  String get appSettings_heardServerNotSet => 'Inte angiven';

  @override
  String get appSettings_heardServerAbout =>
      'Observatörer är radioapparater som rapporterar vad de hör till en server. MeshTrax skickar ett fingeravtryck av varje kanalmeddelande du skickar till den servern, aldrig texten. Servern ser din internetadress och när du skickade.';

  @override
  String get appSettings_heardServerOther => 'Annan adress';

  @override
  String get appSettings_heardServerAddress => 'Serveradress';

  @override
  String get appSettings_heardServerChecking => 'Kontrollerar servern…';

  @override
  String get appSettings_heardServerNoAnswer =>
      'Inget svar från den här adressen';

  @override
  String get appSettings_heardServerSaveAnyway => 'Spara ändå';

  @override
  String get appSettings_heardServerAnswered => 'Servern svarade';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Observatörsservern har bytts';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Observatörsservern för norra Kalifornien har flyttat till $server. MeshTrax kontrollerar nu dina sändningar där. Inget annat ändras.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hört av $count observatörer',
      one: 'Hört av 1 observatör',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'direkt';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'via $count repeatrar',
      one: 'via 1 repeater',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Batteri';

  @override
  String get appSettings_batteryChemistry => 'Batterikemi';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Ställ in per enhet ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Anslut till en enhet för att välja';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6–3,65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3.0-4.2V)';

  @override
  String get appSettings_mapDisplay => 'Kartvisning';

  @override
  String get appSettings_showRepeaters => 'Visa återuppslag';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Visa återspelsnoder på kartan';

  @override
  String get appSettings_showChatNodes => 'Visa Chattnoder';

  @override
  String get appSettings_showChatNodesSubtitle => 'Visa chattnoder på kartan';

  @override
  String get appSettings_showOtherNodes => 'Visa andra noder';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Visa andra nodtyper på kartan';

  @override
  String get appSettings_timeFilter => 'Tidsfilter';

  @override
  String get appSettings_timeFilterShowAll => 'Visa alla noder';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Visa noder från de senaste $hours timmarna';
  }

  @override
  String get appSettings_mapTimeFilter => 'Karttid Filter';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Visa noder som upptäckts inom:';

  @override
  String get appSettings_allTime => 'Totalen';

  @override
  String get appSettings_lastHour => 'Sista timmen';

  @override
  String get appSettings_last6Hours => 'De senaste 6 timmarna';

  @override
  String get appSettings_last24Hours => 'De senaste 24 timmarna';

  @override
  String get appSettings_lastWeek => 'Förra veckan';

  @override
  String get appSettings_unitsTitle => 'Enheter';

  @override
  String get appSettings_unitsMetric => 'Metriskt (m/km)';

  @override
  String get appSettings_unitsImperial => 'Imperialt (ft / mi)';

  @override
  String get appSettings_debugCard => 'Felsök';

  @override
  String get appSettings_appDebugLogging => 'App-felsökning och loggning';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Logga appens felsökningsmeddelanden för felsökning';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'App felsökning loggning aktiverad';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'App felsökning är avstängd';

  @override
  String get appSettings_incrementalContactSync => 'Inkrementell kontaktsynk';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Vid återanslutning, be radion bara om kontakter som ändrats sedan senast';

  @override
  String get contacts_title => 'Kontakter';

  @override
  String get contacts_noContacts => 'Inga kontakter ännu';

  @override
  String get contacts_shareMyQrCode => 'Dela min QR-kod';

  @override
  String get contacts_shareQrCodeDesc =>
      'Låt andra skanna för att lägga till dig som kontakt';

  @override
  String get contacts_contactsWillAppear =>
      'Kontakter kommer att visas när enheter annonserar.';

  @override
  String get contacts_unread => 'Oläst';

  @override
  String get contacts_searchContactsNoNumber => 'Sök kontakter...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Sök kontakter...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Sök $number$str Favoriter...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Sök $number$str användare...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Sök $number$str upprepningsenheter...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Sök $number$str Room-servrar...';
  }

  @override
  String get contacts_noUnreadContacts => 'Inga oinlästa kontakter';

  @override
  String get contacts_noContactsFound =>
      'Inga kontakter eller grupper hittades.';

  @override
  String get contacts_deleteContact => 'Ta bort Kontakt';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Vill du verkligen ta bort $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Kontakten $contactName togs bort.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Det gick inte att ta bort $contactName.';
  }

  @override
  String get contacts_noMatchingContacts => 'Inga kontakter matchar filtret.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Ta bort $contactName från kontakter?';
  }

  @override
  String get contacts_manageRepeater => 'Hantera Upprepare';

  @override
  String get contacts_manageRoom => 'Hantera Rumserver';

  @override
  String get contacts_roomLogin => 'Rum Inloggning';

  @override
  String get contacts_openChat => 'Öppna Chatt';

  @override
  String get contacts_editGroup => 'Redigera Grupp';

  @override
  String get contacts_deleteGroup => 'Ta bort Grupp';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Ta bort $groupName?';
  }

  @override
  String get contacts_newGroup => 'Ny grupp';

  @override
  String get contacts_groupName => 'Gruppnamn';

  @override
  String get contacts_groupNameRequired => 'Gruppnamnet är obligatoriskt';

  @override
  String get contacts_groupNameReserved => 'Detta gruppnamn är reserverat';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Gruppen \"$name\" finns redan.';
  }

  @override
  String get contacts_filterContacts => 'Filtrera kontakter...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Inga kontakter matchar ditt filter';

  @override
  String get contacts_noMembers => 'Inga medlemmar';

  @override
  String get contacts_lastSeenNow => 'Senast synlig nu';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Senast sedd $minutes min sedan';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Senast sedd för 1 timme sedan';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Senast sedd $hours timmar sedan';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Senast sedd för 1 dag sedan';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Senast synlig $days dagar sedan';
  }

  @override
  String get contact_info => 'Kontaktinformation';

  @override
  String get contact_settings => 'Kontaktinställningar';

  @override
  String get contact_telemetry => 'Telemetri';

  @override
  String radioAsk_title(String name) {
    return 'Fråga radion hos $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Fungerar med telefonen avstängd';

  @override
  String get radioAsk_waiting => 'Väntar på en annan fråga';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Frågar… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Kontrollerar igen… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Kontrollerar igen kl. $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Radion hos $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Ingen GPS-position';

  @override
  String get radioAsk_noFix => 'Kan vara gammal: ingen GPS-fix';

  @override
  String get radioAsk_unchanged => 'Kan vara gammal: ingen ändring på 1 min';

  @override
  String get radioAsk_notChecked => 'Andra frågan misslyckades';

  @override
  String get radioAsk_noAnswer => 'Inget svar';

  @override
  String get radioAsk_showOnMap => 'Visa på kartan';

  @override
  String get radioAsk_askAgain => 'Fråga igen';

  @override
  String get radioAsk_trackAsked =>
      'Bad också deras telefon om deras spår; det visas på kartan.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Radion hos $name · $time';
  }

  @override
  String get contact_nickname => 'Smeknamn';

  @override
  String get contact_fullName => 'Fullständigt namn';

  @override
  String get contact_note => 'Anteckning';

  @override
  String get contact_nameAndNoteHint =>
      'Sparas på den här enheten och i radions säkerhetskopior. Skickas aldrig.';

  @override
  String get contact_lastSeen => 'Senast sedd';

  @override
  String get contact_clearChat => 'Rensa Chatt';

  @override
  String get contact_teleBase => 'Telemetribas';

  @override
  String get contact_teleBaseSubtitle =>
      'Tillåt delning av batterinivå och grundläggande telemetri';

  @override
  String get contact_teleLoc => 'Telemetridata plats';

  @override
  String get contact_teleLocSubtitle => 'Tillåt delning av platsdata';

  @override
  String get contact_teleEnv => 'Telemetri Miljö';

  @override
  String get contact_teleEnvSubtitle => 'Tillåt delning av miljösensordata';

  @override
  String get contacts_publicKey => 'Publik nyckel';

  @override
  String get channels_title => 'Kanaler';

  @override
  String get channels_noChannelsConfigured => 'Inga kanaler konfigurerade';

  @override
  String get channels_addPublicChannel => 'Lägg till publik kanal';

  @override
  String get channels_searchChannels => 'Sök kanaler...';

  @override
  String get channels_noChannelsFound => 'Inga kanaler hittades';

  @override
  String channels_channelIndex(int index) {
    return 'Kanal $index';
  }

  @override
  String get channels_hashtagChannel => 'Hashtagkanal';

  @override
  String get channels_public => 'Offentligt';

  @override
  String get channels_private => 'Privat';

  @override
  String get channels_publicChannel => 'Allmänt kanal';

  @override
  String get channels_privateChannel => 'Privat kanal';

  @override
  String get channels_editChannel => 'Redigera kanal';

  @override
  String get channels_shareChannel => 'Dela kanal';

  @override
  String get channels_shareChannelInstructions =>
      'Skanna QR-koden för att lägga till kanalen.';

  @override
  String get channels_secretKey => 'Hemlig nyckel';

  @override
  String get channels_meshcoreUri => 'MeshCore-URI';

  @override
  String get channels_shareChannelWarning =>
      'Varning: Alla som skannar den här QR-koden får tillgång till kanalen.';

  @override
  String get channels_muteChannel => 'Tysta kanal';

  @override
  String get channels_unmuteChannel => 'Slå på ljud för kanal';

  @override
  String get channels_deleteChannel => 'Ta bort kanal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Radera \"$name\" och alla dess meddelanden? Detta kan inte ångras.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Det gick inte att ta bort kanalen \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Kanalen \"$name\" raderad';
  }

  @override
  String get channels_addChannel => 'Lägg till kanal';

  @override
  String get channels_channelIndexLabel => 'Kanalindex';

  @override
  String get channels_channelName => 'Kanalnamn';

  @override
  String get channels_usePublicChannel => 'Använd Publikkanal';

  @override
  String get channels_standardPublicPsk => 'Standard allmän PSK';

  @override
  String get channels_generateRandomPsk => 'Generera slumpmässig PSK';

  @override
  String get channels_addChannelConfirmation =>
      'Vill du lägga till följande kanal?';

  @override
  String get channels_noAvailableChannelSlots => 'Inga lediga kanalplatser.';

  @override
  String get appSettings_mentionNotifications => 'Aviseringar vid omnämnanden';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'När någon nämner eller svarar dig — även i tystade kanaler';

  @override
  String notification_mentionIn(String channelName) {
    return 'Omnämnd i $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Kanalen \"$name\" har lagts till';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Redigera Kanal $index';
  }

  @override
  String get channels_smazCompression => 'SMAZ-komprimering';

  @override
  String channels_channelUpdated(String name) {
    return 'Kanalen \"$name\" har uppdaterats';
  }

  @override
  String get channels_sortBy => 'Sortera efter';

  @override
  String get channels_sortManual => 'Manuell';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Senaste meddelanden';

  @override
  String get channels_sortUnread => 'Oläst';

  @override
  String get channels_createPrivateChannel => 'Skapa en privat kanal';

  @override
  String get channels_createPrivateChannelDesc =>
      'Skyddat med en hemlig nyckel.';

  @override
  String get channels_joinPublicChannel => 'Gå med i den Offentliga Kanalen';

  @override
  String get channels_joinPublicChannelDesc =>
      'Vem som helst kan gå med i denna kanal.';

  @override
  String get channels_scanQrCode => 'Skanna en QR-kod';

  @override
  String get channels_scanQrCodeComingSoon => 'Kommer snart';

  @override
  String get channels_keepCapitals => 'Behåll versaler';

  @override
  String get chat_noMessages => 'Inga meddelanden ännu';

  @override
  String get chat_sendMessage => 'Skicka meddelande';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Skicka ett meddelande till $contactName';
  }

  @override
  String get chat_sendMessageToStart =>
      'Skicka ett meddelande för att komma igång';

  @override
  String get chat_originalMessageNotFound =>
      'Originalt meddelande hittades inte';

  @override
  String chat_replyingTo(String name) {
    return 'Svara till $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Svara till $name';
  }

  @override
  String get chat_location => 'Plats';

  @override
  String get common_copiedToClipboard => 'Kopierat till urklipp';

  @override
  String get common_copyToClipboard => 'Kopiera till urklipp';

  @override
  String get chat_typeMessage => 'Skriv ett meddelande...';

  @override
  String get chat_searchMessages => 'Sök meddelanden';

  @override
  String get chat_searchNoMatches => 'Inga träffar';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Meddelandet är för långt (max $maxBytes byte).';
  }

  @override
  String get chat_messageCopied => 'Meddelandet kopierades';

  @override
  String get chat_copyPath => 'Kopiera rutt';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hopp',
      one: '1 hopp',
    );
    return '$sender → mig, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rutt kopierad ($count hopp)',
      one: 'Rutt kopierad (1 hopp)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Markera text';

  @override
  String get chat_messageDeleted => 'Meddelandet raderat';

  @override
  String get chat_sendGif => 'Skicka GIF';

  @override
  String get chat_reply => 'Svara';

  @override
  String get chat_newMessages => 'NYA MEDDELANDEN';

  @override
  String get chat_addReaction => 'Lägg till reaktion';

  @override
  String get chat_mention => 'Nämn';

  @override
  String get dmChannel_menuLabel => 'Direktmeddelande';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Skicka DM till $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Kontrollera nyckeln och när kontakten senast sågs — namn är inte unika.';

  @override
  String get dmChannel_warningTitle => 'Är det verkligen rätt person?';

  @override
  String get dmChannel_warningBody =>
      'Namn i kanaler väljer man själv och vem som helst kan efterlikna dem. För något känsligt, kontrollera först kontaktens publika nyckel på annat sätt.';

  @override
  String get dmChannel_dontShowAgain => 'Visa inte igen';

  @override
  String get batterySleep_title => 'Håll MeshTrax igång';

  @override
  String get batterySleep_bodySamsung =>
      'Samsung-telefoner försätter appar i viloläge för att spara batteri, vilket kopplar bort din radio. Öppna Inställningar → Appar → MeshTrax → Batteri och välj Obegränsad. Kontrollera även Batteri → Gränser för bakgrundsanvändning och se till att MeshTrax inte finns under Appar i viloläge eller Appar i djupt viloläge.';

  @override
  String get batterySleep_bodyGeneric =>
      'Din telefon kan stoppa MeshTrax i bakgrunden för att spara batteri, vilket kopplar bort din radio. Öppna batteriinställningarna och ställ in MeshTrax på Obegränsad (eller Inga begränsningar). På vissa telefoner behöver du också slå på Autostart för MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Öppna inställningar';

  @override
  String get batterySleep_notNow => 'Inte nu';

  @override
  String get batterySleep_settingsTile => 'Håll MeshTrax igång i bakgrunden';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Hindra telefonens batterisparläge från att söva MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Kan inte skicka DM till $name än';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Du har inte deras nyckel än, och de behöver din för att svara — nycklar skickas bara i annonser. ”Skicka min annons” sänder ut din direkt härifrån. ”Fråga i kanalen” skriver en förfrågan i meddelandefältet som du sedan skickar.';

  @override
  String get dmChannel_askInChannel => 'Fråga i kanalen';

  @override
  String get dmChannel_sendMyAdvert => 'Skicka min annons';

  @override
  String get dmChannel_askText =>
      'skicka gärna en annons så att jag kan skicka DM till dig';

  @override
  String get dmChannel_watching =>
      'Väntar på deras annons — du får en fråga här när den kommer.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name går nu att nå';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Zoomnivå';

  @override
  String get common_reset => 'Återställ';

  @override
  String get chat_reactionsTitle => 'Reaktioner';

  @override
  String get chat_reactionUnknownSender => 'Okänd';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender reagerade på ett meddelande som inte finns i den här chatten';
  }

  @override
  String get chat_me => 'Mig';

  @override
  String get emojiCategorySmileys => 'Emojis';

  @override
  String get emojiCategoryGestures => 'Gestikuleringar';

  @override
  String get emojiCategoryHearts => 'Hjärtan';

  @override
  String get emojiCategoryObjects => 'Objekt';

  @override
  String get gifPicker_title => 'Välj en GIF';

  @override
  String get gifPicker_searchHint => 'Sök GIF:ar...';

  @override
  String get gifPicker_poweredBy => 'Drivet av GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Inga GIF-filer hittades';

  @override
  String get gifPicker_failedLoad => 'Kunde inte ladda GIF-filer';

  @override
  String get gifPicker_failedSearch => 'Sökningen misslyckades.';

  @override
  String get gifPicker_noInternet => 'Ingen internetanslutning';

  @override
  String get debugLog_appTitle => 'Appfelsökning';

  @override
  String get debugLog_bleTitle => 'BLE-felsökning';

  @override
  String get debugLog_copyLog => 'Kopiera logg';

  @override
  String get debugLog_saveLog => 'Spara logg till fil';

  @override
  String get debugLog_saved => 'Loggen sparad';

  @override
  String get debugLog_saveCancelled => 'Sparandet avbröts';

  @override
  String get debugLog_filterAll => 'Alla';

  @override
  String get debugLog_filterWarnings => 'Varningar';

  @override
  String get debugLog_filterErrors => 'Fel';

  @override
  String get debugLog_clearLog => 'Rensa logg';

  @override
  String get debugLog_copied => 'Felsökningslogg kopierad';

  @override
  String get debugLog_bleCopied => 'BLE-logg kopierad';

  @override
  String get debugLog_noEntries => 'Inga felsökningsloggar ännu';

  @override
  String get debugLog_enableInSettings =>
      'Aktivera appens felsökningsloggning i inställningarna';

  @override
  String get debugLog_frames => 'Rammar';

  @override
  String get debugLog_rawLogRx => 'Rå Log-RX';

  @override
  String get debugLog_noBleActivity => 'Ingen BLE-aktivitet ännu';

  @override
  String debugFrame_length(int count) {
    return 'Ramstorlek: $count byte';
  }

  @override
  String debugFrame_command(String value) {
    return 'Kommando: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Textmeddelandefält:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '– Destination PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Tidsstämpel: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Flaggor: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Texttyp: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI-kommando';

  @override
  String get debugFrame_textTypePlain => 'Enkel';

  @override
  String debugFrame_text(String text) {
    return '- Text: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hexdump:';

  @override
  String get chat_hopSingular => 'hoppa';

  @override
  String get chat_hopPlural => 'hoppar';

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
  String get chat_setCustomPath => 'Ange anpassad sökväg';

  @override
  String get chat_fullPath => 'Fullständig sökväg';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Stigaruppgifterna är ännu inte tillgängliga. Försök att skicka ett meddelande för att uppdatera.';

  @override
  String get chat_type => 'Skriv';

  @override
  String get chat_path => 'Sökväg';

  @override
  String get chat_publicKey => 'Allmänt nyckel';

  @override
  String get chat_compressOutgoingMessages => 'Kryptera utgående meddelanden';

  @override
  String get chat_floodForced => 'Översvämning (tvingad)';

  @override
  String get chat_directForced => 'Direkt (tvingad)';

  @override
  String chat_hopsForced(int count) {
    return '$count hopp (tvingat)';
  }

  @override
  String get chat_floodAuto => 'Översvämning (auto)';

  @override
  String get chat_direct => 'Direkt';

  @override
  String get chat_poiShared => 'Delad POI';

  @override
  String chat_unread(int count) {
    return 'Olästa: $count';
  }

  @override
  String get chat_openLink => 'Öppna länk?';

  @override
  String get chat_openLinkConfirmation =>
      'Vill du öppna den här länken i din webbläsare?';

  @override
  String get chat_open => 'Öppna';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Kunde inte öppna länken: $url';
  }

  @override
  String get chat_invalidLink => 'Ogiltigt länkformat';

  @override
  String get map_noNodesWithLocation => 'Inga noder med platsinformation';

  @override
  String get map_nodesNeedGps => 'Bara noder som delar GPS visas på kartan';

  @override
  String map_nodesCount(int count) {
    return 'Noder: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Pinnar: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Återuppspelare';

  @override
  String get map_room => 'Rum';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Lås (DM)';

  @override
  String get map_pinPrivate => 'Lås (Privat)';

  @override
  String get map_pinPublic => 'Anslå (Offentligt)';

  @override
  String get map_lastSeen => 'Senast sedd';

  @override
  String get map_disconnectConfirm =>
      'Är du säker på att du vill koppla från enheten?';

  @override
  String get map_from => 'Från';

  @override
  String get map_source => 'Källa';

  @override
  String get map_flags => 'Flaggor';

  @override
  String get map_shareMarkerHere => 'Dela markeringen här';

  @override
  String get map_lastKnown => 'Senast känd';

  @override
  String map_lastKnownAt(String time) {
    return 'Senast känd · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Från din senast kända position, kan vara gammal';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Från din senast kända position ($time), kan vara gammal';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Från där du var kl. $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Börjar $distance från din startpunkt, utanför alla kartlagda vägar';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax känner inte till avstängningar, bortspolade vägar eller vilka vägar som kräver fyrhjulsdrift. Kolla aktuella förhållanden innan du åker.';

  @override
  String route_dataDate(String date) {
    return 'Kartdata från $date';
  }

  @override
  String get gps_lastKnown => 'Din senast kända position, kan vara gammal';

  @override
  String gps_lastKnownAt(String time) {
    return 'Din senast kända position ($time), kan vara gammal';
  }

  @override
  String get map_setAsMyLocation => 'Ange som min plats';

  @override
  String get map_pinLabel => 'Fästetikett';

  @override
  String get map_label => 'Etikett';

  @override
  String get map_pointOfInterest => 'Plats av intresse';

  @override
  String get map_sendToContact => 'Skicka till kontakt';

  @override
  String get map_sendToChannel => 'Skicka till kanal';

  @override
  String get map_noChannelsAvailable => 'Inga kanaler tillgängliga';

  @override
  String get map_publicLocationShare => 'Dela offentlig plats';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Dela en plats i $channelLabel? Kanalen är offentlig: alla kan se den.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Anslut till en enhet för att dela markörer';

  @override
  String get map_filterNodes => 'Filtrera noder';

  @override
  String get map_chatNodes => 'Chatnoder';

  @override
  String get map_repeaters => 'Upprepare';

  @override
  String get map_otherNodes => 'Andra noder';

  @override
  String get map_showOverlaps => 'Repeater-nyckelöverlappningar';

  @override
  String get map_keyPrefix => 'Nyckelprefix';

  @override
  String get map_filterByKeyPrefix => 'Filtrera efter nyckelprefix';

  @override
  String get map_publicKeyPrefix => 'Allmänt nyckelprästegenskap';

  @override
  String get map_showDiscoveryContacts => 'Visa Discovery-kontakter';

  @override
  String get map_guessedLocation => 'Gissad plats';

  @override
  String get map_whichOne => 'Vilken?';

  @override
  String get map_lastSeenTime => 'Senaste Visats Tid';

  @override
  String get map_timeFilterPins => 'Dölj nålar äldre än ”Senaste Visats Tid”';

  @override
  String get map_sharedPin => 'Delad PIN';

  @override
  String get map_joinRoom => 'Gå med i rum';

  @override
  String get map_manageRepeater => 'Hantera Upprepare';

  @override
  String get map_tapToAdd => 'Tryck på noder för att lägga till dem i banan.';

  @override
  String get map_runTrace => 'Kör spårsökning';

  @override
  String get map_runTraceWithReturnPath => 'Gå tillbaka på samma väg';

  @override
  String get map_removeLast => 'Ta bort sista';

  @override
  String get map_pathTraceCancelled => 'Sökvägsspårning avbruten.';

  @override
  String get time_justNow => 'Precis nu';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes min sedan';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours timmar sedan';
  }

  @override
  String time_daysAgo(int days) {
    return '$days dagar sedan';
  }

  @override
  String get time_hour => 'timme';

  @override
  String get time_hours => 'timmar';

  @override
  String get time_day => 'dag';

  @override
  String get time_days => 'dagar';

  @override
  String get time_week => 'vecka';

  @override
  String get time_weeks => 'veckor';

  @override
  String get time_month => 'månad';

  @override
  String get time_months => 'månader';

  @override
  String get time_minutes => 'minuter';

  @override
  String get time_allTime => 'Alla tider';

  @override
  String get dialog_disconnect => 'Koppla från';

  @override
  String get dialog_disconnectConfirm =>
      'Är du säker på att du vill koppla från enheten?';

  @override
  String get login_repeaterLogin => 'Återuppta Inloggning';

  @override
  String get login_roomLogin => 'Rum Inloggning';

  @override
  String get login_password => 'Lösenord';

  @override
  String get login_enterPassword => 'Ange lösenord';

  @override
  String get login_savePassword => 'Spara lösenord';

  @override
  String get login_autoLogin => 'Logga in automatiskt';

  @override
  String get login_autoLoggingIn => 'Loggar in med det sparade lösenordet…';

  @override
  String get login_cancelAutoLogin => 'Avbryt automatisk inloggning';

  @override
  String get login_savePasswordSubtitle =>
      'Lösenord kommer att lagras säkert på enheten.';

  @override
  String get login_repeaterDescription =>
      'Ange återuppspelarens lösenord för att komma åt inställningar och status.';

  @override
  String get login_roomDescription =>
      'Ange rummets lösenord för att komma åt inställningar och status.';

  @override
  String get login_login => 'Logga in';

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
    return 'Försök $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Loggar in… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Inloggad';

  @override
  String get repeater_noAnswer => 'Inget svar';

  @override
  String login_failed(String error) {
    return 'Inloggning misslyckades: $error';
  }

  @override
  String get login_failedMessage =>
      'Inloggning misslyckades. Antingen är lösenordet fel eller så går det inte att nå repeatern.';

  @override
  String get common_reload => 'Ladda om';

  @override
  String get common_clear => 'Rensa';

  @override
  String get path_hexPrefixInstructions =>
      'Ange 2-tecknets hex-prefett för varje hopp, åtskilda med komma.';

  @override
  String get path_hexPrefixExample =>
      'Exempel: A1,F2,3C (varje nod använder det första bytet av sitt publika nyckel)';

  @override
  String get path_helperMaxHops =>
      'Max 64 hopp. Varje prefix är 2 hex-tecken (1 byte)';

  @override
  String get repeater_management => 'Återuppspelarens Hantering';

  @override
  String get room_management => 'Rumserverhantering';

  @override
  String get repeater_guest => 'Information om repetorer';

  @override
  String get repeater_readOnly => 'Repeaterinformation, skrivskyddad';

  @override
  String get room_guest => 'Information om servern';

  @override
  String get repeater_managementTools => 'Administrationsverktyg';

  @override
  String get repeater_guestTools => 'Gästverktyg';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Visa återspolningsstatus, statistik och grannar';

  @override
  String get repeater_telemetry => 'Telemetry';

  @override
  String get repeater_telemetrySubtitle =>
      'Visa telemetri för sensorer och systemstatistik';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Skicka kommandon till repetitorn';

  @override
  String get repeater_neighbors => 'Grannar';

  @override
  String get repeater_neighborsSubtitle => 'Visa noll hoppgrannar.';

  @override
  String get repeater_settings => 'Inställningar';

  @override
  String get repeater_settingsSubtitle => 'Konfigurera återspolarparametrar';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Synkronisera klockan efter inloggning';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatiskt skicka \"klocksynkronisering\" efter en lyckad inloggning.';

  @override
  String get repeater_statusTitle => 'Återspelsstatus';

  @override
  String get repeater_refresh => 'Uppdatera';

  @override
  String get repeater_statusRequestTimeout =>
      'Statusförfrågan gick inte att hämta.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Fel vid inläsning av status: $error';
  }

  @override
  String get repeater_systemInformation => 'Systeminformation';

  @override
  String get repeater_battery => 'Batteri';

  @override
  String get repeater_clockAtLogin => 'Klocka (vid inloggning)';

  @override
  String get repeater_uptime => 'Tillgänglighet';

  @override
  String get repeater_queueLength => 'Köans längd';

  @override
  String get repeater_debugFlags => 'Felsökningsflaggor';

  @override
  String get repeater_radioStatistics => 'Radiostatistik';

  @override
  String get repeater_lastRssi => 'Senaste RSSI';

  @override
  String get repeater_lastSnr => 'Sista SNR';

  @override
  String get repeater_noiseFloor => 'Ljudnivå';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Paketstatistik';

  @override
  String get repeater_sent => 'Skickat';

  @override
  String get repeater_received => 'Mottaget';

  @override
  String get repeater_duplicates => 'Dubbletter';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days dagar $hours timmar $minutes minuter $seconds sekunder';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Totalt: $total, Översvämning: $flood, Direkt: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Totalt: $total, Översvämning: $flood, Direkt: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Översvämning: $flood, Direkt: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Totalt: $total';
  }

  @override
  String get repeater_settingsTitle => 'Återuppspelarens Inställningar';

  @override
  String get repeater_basicSettings => 'Grundinställningar';

  @override
  String get repeater_repeaterName => 'Upprepare Namn';

  @override
  String get repeater_repeaterNameHelper => 'Visa namn för denna återupprepare';

  @override
  String get repeater_ownerInfo => 'Ägaruppgifter';

  @override
  String get repeater_ownerInfoHelper =>
      'Vem som driver den och hur man når dem';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Kräver firmware 1.12 eller senare';

  @override
  String get repeater_adminPassword => 'Adminlösenord';

  @override
  String get repeater_adminPasswordHelper => 'Fullständig åtkomstlösenord';

  @override
  String get repeater_guestPassword => 'Gästlösenhet';

  @override
  String get repeater_guestPasswordHelper => 'Läs-skyddspassord';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Medlemmar loggar in och skriver med det här lösenordet';

  @override
  String get repeater_radioSettings => 'Radioinställningar';

  @override
  String get repeater_frequencyMhz => 'Frekvens (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Effekt';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Bandbredd';

  @override
  String get repeater_spreadingFactor => 'Spreadingfaktor';

  @override
  String get repeater_codingRate => 'Kodningsgrad';

  @override
  String get repeater_locationSettings => 'Platsinställningar';

  @override
  String get repeater_latitude => 'Latitud';

  @override
  String get repeater_latitudeHelper => 'Decimalgrader (t.ex. 37.7749)';

  @override
  String get repeater_longitude => 'Längdgrad';

  @override
  String get repeater_longitudeHelper => 'Decimalgrader (t.ex. -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Funktioner';

  @override
  String get repeater_packetForwarding => 'Paketväxling';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Aktivera återuppspelaren för att vidarebefordra paket';

  @override
  String get repeater_guestAccess => 'Gäståtkomst';

  @override
  String get repeater_guestAccessSubtitle =>
      'Tillåt läsbehörigheter för gäster.';

  @override
  String get repeater_privacyMode => 'Privatläge';

  @override
  String get repeater_privacyModeSubtitle => 'Dölj namn/plats i annonser';

  @override
  String get repeater_advertisementSettings => 'Annonsinställningar';

  @override
  String get repeater_localAdvertInterval => 'Lokalt Annonsintervall';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minuter';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Översvämnadsannonsens tidsintervall';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours timmar';
  }

  @override
  String get repeater_encryptedAdvertInterval => 'Krypterad Annonsintervall';

  @override
  String get repeater_dangerZone => 'Faraområde';

  @override
  String get repeater_rebootRepeater => 'Starta Återuppspelaren';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Starta om repeternheten';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Är du säker på att du vill starta om denna repeater?';

  @override
  String get repeater_radioChangeTitle => 'Ändra radioinställningarna?';

  @override
  String get repeater_radioChangeBody =>
      'De gäller när repeatern startar om. Därefter når den här radion den bara med samma inställningar.';

  @override
  String get repeater_regenerateIdentityKey => 'Generera Identitetsknyckel';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Generera ny publik/privat nyckelpar';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Detta kommer att generera en ny identitet för återspelaren. Fortsätta?';

  @override
  String get repeater_eraseFileSystem => 'Radera Filsystem';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formatera återspelsfilsystemet';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'VARNING: Detta kommer att radera all data på repeatern. Detta kan inte ångras!';

  @override
  String get repeater_eraseSerialOnly =>
      'Rensa är endast tillgängligt via seriell konsol.';

  @override
  String repeater_commandSent(String command) {
    return 'Kommandot skickades: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Fel vid skickande av kommando: $error';
  }

  @override
  String get repeater_confirm => 'Bekräfta';

  @override
  String get repeater_settingsSaved =>
      'Inställningarna sparades framgångsrikt.';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Fel vid sparande av inställningar: $error';
  }

  @override
  String get repeater_refreshBasicSettings =>
      'Återställ Grundläggande Inställningar';

  @override
  String get repeater_refreshRadioSettings => 'Återställ Radiosinställningar';

  @override
  String get repeater_refreshTxPower => 'Återställ TX-effekt';

  @override
  String get repeater_refreshLocationSettings =>
      'Uppdatera Lokationsinställningar';

  @override
  String get repeater_refreshPacketForwarding => 'Återställ Paketväxling';

  @override
  String get repeater_refreshGuestAccess => 'Återställ Gäståtkomst';

  @override
  String get repeater_refreshPrivacyMode => 'Återställ Sekretessläge';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Återställ Annonsinställningar';

  @override
  String repeater_refreshed(String label) {
    return '$label har uppdaterats';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Fel vid uppdatering av $label';
  }

  @override
  String get repeater_cliTitle => 'Återuppspelaren CLI';

  @override
  String get repeater_debugNextCommand => 'Felsök Nästa Kommando';

  @override
  String get repeater_commandHelp => 'Hjälp';

  @override
  String get repeater_clearHistory => 'Rensa Historik';

  @override
  String get repeater_noCommandsSent => 'Inga kommandon skickats ännu';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Skriv en kommando nedan eller använd snabba kommandon';

  @override
  String get repeater_enterCommandHint => 'Ange kommando...';

  @override
  String get repeater_previousCommand => 'Tidigare kommando';

  @override
  String get repeater_nextCommand => 'Nästa kommando';

  @override
  String get repeater_enterCommandFirst => 'Ange en kommando först';

  @override
  String get repeater_cliCommandFrameTitle => 'Kommandofönster';

  @override
  String repeater_cliCommandError(String error) {
    return 'Fel: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Hämta namn';

  @override
  String get repeater_cliQuickGetRadio => 'Få Radio';

  @override
  String get repeater_cliQuickGetTx => 'Hämta TX';

  @override
  String get repeater_cliQuickNeighbors => 'Grannar';

  @override
  String get repeater_cliQuickVersion => 'Version';

  @override
  String get repeater_cliQuickAdvertise => 'Annonsera';

  @override
  String get repeater_cliQuickClock => 'Klocka';

  @override
  String get repeater_cliQuickClockSync => 'Synkronisera klocka';

  @override
  String get repeater_cliQuickDiscovery => 'Upptäck grannar';

  @override
  String get repeater_cliQuickRepeatOn => 'Repetering på';

  @override
  String get repeater_cliQuickRepeatOff => 'Repetering av';

  @override
  String get repeater_cliHelpAdvert => 'Skickar ett annonspaket';

  @override
  String get repeater_cliHelpReboot =>
      'Startar om enheten. (notera, du får kanske \'Timeout\' vilket är normalt)';

  @override
  String get repeater_cliHelpClock => 'Visar aktuell tid per enhetens klocka.';

  @override
  String get repeater_cliHelpPassword =>
      'Ställer in ett nytt administratörslösenord för enheten.';

  @override
  String get repeater_cliHelpVersion =>
      'Visar enhetsversion och firmwarebyggnadsdatum.';

  @override
  String get repeater_cliHelpClearStats =>
      'Återställer olika statistikräknare till noll.';

  @override
  String get repeater_cliHelpSetAf => 'Ställer in lufttidsfaktor.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Aktiverar eller inaktiverar återuppspelarens roll för denna nod.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Rumserver) Om \'på\', så tillåts login med tomt lösenord, men kan inte Posta till rummet. (bara läsa).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Ställer in det maximala antalet hopp för inkommande översvämning (om >= max, skickas inte paketet).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Ställer Interferensgränsen (i dB). Standardvärdet är 14. Ställ in den på 0 för att inaktivera detektion av kanalinterferens.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Ställer in intervallet för att återställa Auto Gain-kontrollen. Ställ in till 0 för att inaktivera.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Aktiverar eller inaktiverar funktionen \'dubbla ACKs\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Ställer in tidsintervallen i minuter för att skicka ett lokalt (utan-hopp) annonseringspaket. Ställs till 0 för att inaktivera.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Ställer in tidsintervallen i timmar för att skicka ett flödesannonspaket. Ställ in på 0 för att inaktivera.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Ställer in/uppdaterar gästlösenordet. (för återvändare kan gästloggar skicka \"Get Stats\"-förfrågan)';

  @override
  String get repeater_cliHelpSetName => 'Ställer in annonstexterna namn.';

  @override
  String get repeater_cliHelpSetLat =>
      'Ställer in annonskartans latitud. (decimalgrader)';

  @override
  String get repeater_cliHelpSetLon =>
      'Ställer in annonskartans longitud (decimalgrader).';

  @override
  String get repeater_cliHelpSetRadio =>
      'Ställer helt nya radioparametrar och sparar dem i inställningar. Kräver en \"omstart\" för att tillämpa.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Ställer (experimentell) basvärde (måste vara > 1 för effekt) för att applicera en liten fördröjning på mottagna paket, baserat på signalstyrka/poäng. Ställ in på 0 för att inaktivera.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Ställer in en faktor som multipliceras med tid på luft för en översvämningsläge-paket och med ett slumpmässigt slot-system för att fördröja dess vidarebefordran (för att minska risken för kollisioner).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Samma som txdelay, men för att applicera en slumpmässig fördröjning vid vidarebefordran av direktlägespaket.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Aktivera/Inaktivera brygga.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Ställ in fördröjning innan paket åter sänder.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Välj om bron ska återända mottagna paket eller sända paket.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Ställ baudgränsen för rs232-bryggarna.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Ställ bro-hemlighet för espnow-broar.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Ställer in anpassad faktor för att justera rapporterad batterispänning (endast stödd på utvalda kort).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Ställer temporära radioparametrar för det angivna antalet minuter, vilket återgår till de ursprungliga radioparametrarna efteråt. (sparar inte i inställningar).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifierar ACL. Tar bort matchande post (genom pubkey-prefiks) om \"permissions\" är noll. Lägger till ny post om pubkey-hex är full längd och inte redan finns i ACL. Uppdaterar posten genom matchande pubkey-prefiks. Tillståndsbiten varierar per firmware-roll, men de låga 2 bitarna är: 0 (Gäst), 1 (endast läsa), 2 (läs- och skrivskydd), 3 (administratör).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Får brotyperna ingen, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart => 'Starta paketloggning till filsystem.';

  @override
  String get repeater_cliHelpLogStop => 'Stoppar paketloggning till filsystem.';

  @override
  String get repeater_cliHelpLogErase =>
      'Raderar pakets loggar från filsystemet.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Visar en lista över andra repeaternoder som hörts via noll-hop-annonser. Varje rad är id-prefix-hex:tidsstämpel:snr-g撮-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Tar bort det första matchande inlägget (genom pubkey-prefiks (hex)) från grannlistan.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'MEDDELANDE: detta är ett specialkommando med flera kommandon. Varje efterföljande kommando är ett regionsnamn (indenterat med blanksteg för att indikera en hierarkisk relation, med minst ett blanksteg). Avslutas genom att skicka en tom rad/kommando.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Söker efter region med given namnprefiks (eller \"\" för det globala scopet). Svarar med \"-> regionnamn (föräldernamn) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Lägger till eller uppdaterar en regionsdefinition med det angivna namnet.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Tar bort en regionsdefinition med det angivna namnet. (måste matcha exakt och inte ha några barnregioner)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Ställer \'Flöde\'-behörighet för det angivna området. (\'\' för det globala/gamla scopet)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Tar bort \'F\'lood-behörigheten för det angivna området. (OBS: rekommenderas inte att använda detta i detta skede på den globala/gamla omfattningen!!).';

  @override
  String get repeater_cliHelpRegionHome =>
      'Svarar med den aktuella \'hem\'-regionen. (Notera att detta ännu inte har tillämpats, reserverat för framtida användning).';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Ställer in \'hemregionen\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Sparar regionlistan/kartan till lagring.';

  @override
  String get repeater_cliHelpGps =>
      'Visar GPS-status. Om GPS är avstängd svarar den endast med \"av\", annars svarar den med \"på\", status, fix, antal satelliter.';

  @override
  String get repeater_cliHelpGpsOnOff =>
      'Aktiverar/inaktiverar GPS-strömsättningen.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Synkroniserar nätverks tid med GPS-klockan.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Ställer nodens position till GPS-koordinater och sparar inställningar.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Ger platsannonskonfigurationen för noden:\n- ingen: inkludera inte plats i annonser\n- dela: dela gps-plats (från SensorManager)\n- inställningar: annonsera platsen som sparats i inställningar';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Ställer in annonsplatskonfiguration.';

  @override
  String get repeater_cliHelpIntro =>
      'Tryck på ett kommando för att lägga det i rutan och ersätt sedan delarna inom klammerparenteser. Tryck på en get-knapp för att läsa den inställningen. Det här är kommandona i firmware 1.18; äldre firmware kanske inte har alla.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Ström';

  @override
  String get repeater_cliSectionRegions => 'Regioner';

  @override
  String get repeater_cliSectionSensors => 'Sensorer';

  @override
  String get repeater_cliSectionRoom => 'Rumserver';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Skickar en annons som bara radioapparater inom direkt räckvidd hör. Repeatrar skickar inte vidare den.';

  @override
  String get repeater_cliHelpClockSync =>
      'Ställer enhetens klocka efter telefonens tid. Klockan kan bara gå framåt.';

  @override
  String get repeater_cliHelpTime =>
      'Ställer klockan till en Unix-tid i sekunder. Klockan kan bara gå framåt.';

  @override
  String get repeater_cliHelpBoard => 'Visar kortets tillverkare och modell.';

  @override
  String get repeater_cliHelpGetRole =>
      'Visar firmwarens roll, till exempel repeater eller rumserver.';

  @override
  String get repeater_cliHelpGetPublicKey => 'Visar enhetens publika nyckel.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Ställer tillbaka klockan till maj 2024 och startar om. Använd det när klockan går före och kör sedan clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Stänger av enheten tills dess knapp trycks in eller strömmen bryts och slås på igen. shutdown gör samma sak.';

  @override
  String get repeater_cliHelpStartOta =>
      'Startar en trådlös firmwareuppdatering, på kort som stöder det. Svaret berättar hur du ansluter.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Publicerar ett meddelande i rummet från själva rumservern.';

  @override
  String get repeater_cliHelpGetFreq => 'Visar radiofrekvensen i MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Ställer in LoRa-sändeffekten i dBm. Den gäller direkt.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Ställer in hur stor del av tiden radion får sända, i procent. Det är lufttidsfaktorn i andra enheter.';

  @override
  String get repeater_cliHelpSetCad =>
      'Slår på eller av kanalaktivitetsdetektering: radion lyssnar efter andra LoRa-signaler innan den sänder.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Slår på eller av förstärkt mottagning, på radioapparater som har det.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Endast LR2021-radioapparater: lyssnar även efter upp till tre spridningsfaktorer till.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Ställer in ägaruppgifterna som enheten ger tillsammans med namn och version när den tillfrågas. Använd | för en ny rad.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Som flood.max, men för översvämningspaket som skickas utan region.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Som flood.max, men för annonser. Standardvärdet är 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Ställer in hur strikt repeatern kastar översvämningspaket som går runt i en slinga. Standardvärdet är minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Ställer in hur många byte varje hopp lägger till i ett pakets sökväg: 0 för 1 byte, 1 för 2 byte, 2 för 3 byte.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Ersätter enhetens identitet med den här privata nyckeln. Starta om för att tillämpa. Den gamla identiteten går förlorad om du inte har sparat dess nyckel.';

  @override
  String get repeater_cliHelpPower =>
      'Visar batterispänningen och om USB, solcell eller annan extern ström är ansluten.';

  @override
  String get repeater_cliHelpPowerSaving => 'Visar om energisparläget är på.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Slår på eller av energisparläget. nRF52-kort börjar spara direkt, ESP32-kort efter 2 minuter.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Visar om kortet har energihantering.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Visar om enheten går på extern ström eller på sitt batteri.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Visar varför enheten senast startade och varför den senast stängdes av.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Visar batterispänningen när enheten senast startade.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Visar bootloaderversionen, på nRF52-kort.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Ber repeatrar i närheten att svara, för att fylla grannlistan.';

  @override
  String get repeater_cliHelpRegions =>
      'Listar regionerna och vilka som tillåter översvämning (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Lägger till regioner med ett kommando: varje namn hamnar under det föregående. Skriv name|parent för att i stället lägga nästa namn under den överordnade regionen.';

  @override
  String get repeater_cliHelpRegionList =>
      'Listar regionerna som tillåter översvämning (allowed) eller inte (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Visar standardregionen: den som enhetens egna översvämningspaket skickas i.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Ställer in standardregionen, eller <null> för ingen. Ett nytt namn läggs till som en region. Sparas direkt.';

  @override
  String get repeater_cliHelpGpsDiag => 'Visar GPS-detaljer för felsökning.';

  @override
  String get repeater_cliHelpSensorList =>
      'Listar kortets sensorinställningar. Lägg till ett nummer för att börja längre ner i listan.';

  @override
  String get repeater_cliHelpSensorGet => 'Visar en sensorinställning.';

  @override
  String get repeater_cliHelpSensorSet => 'Ändrar en sensorinställning.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Ställer in wifi-kanalen för ESP-NOW-bryggor.';

  @override
  String get repeater_commandsListTitle => 'Inställningslista';

  @override
  String get repeater_commandsListNote =>
      'OBS: för de olika \"set ...\" -kommandon finns det även ett \"get ...\" -kommando.';

  @override
  String get repeater_general => 'Allmänt';

  @override
  String get repeater_settingsCategory => 'Inställningar';

  @override
  String get repeater_bridge => 'Bro';

  @override
  String get repeater_logging => 'Logga';

  @override
  String get repeater_neighborsRepeaterOnly => 'Grannar (Endast återspelare)';

  @override
  String get repeater_regionNote =>
      'Regionkommandon har införts för att hantera regiondefinitioner och behörigheter.';

  @override
  String get repeater_gpsManagement => 'GPS Hantering';

  @override
  String get repeater_gpsNote =>
      'GPS-kommando har introducerats för att hantera platsrelaterade ämnen.';

  @override
  String get telemetry_requestTimeout => 'Telemetryförfrågan gick ut.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Fel vid laddning av telemetri: $error';
  }

  @override
  String get telemetry_noData => 'Inga telemetridata tillgängliga.';

  @override
  String telemetry_updated(String time) {
    return 'Uppdaterad $time';
  }

  @override
  String get telemetry_thisRepeater => 'Den här repeatern';

  @override
  String telemetry_sensor(int channel) {
    return 'Sensor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Luftfuktighet';

  @override
  String get telemetry_pressureLabel => 'Lufttryck';

  @override
  String get telemetry_lightLabel => 'Ljus';

  @override
  String get telemetry_batteryLabel => 'Batteri';

  @override
  String get telemetry_voltageLabel => 'Spänning';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU Temperatur';

  @override
  String get telemetry_temperatureLabel => 'Temperatur';

  @override
  String get telemetry_currentLabel => 'Aktuell';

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
  String get neighbors_receivedData => 'Mottagna grannars data';

  @override
  String get neighbors_requestTimedOut => 'Grannar begär tidsinställd utskick.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Fel vid inläsning av grannar: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Upprepar grannar';

  @override
  String get neighbors_noData => 'Inga grannuppgifter finns tillgängliga.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Okänd $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Hördes: $time sedan';
  }

  @override
  String get channelPath_title => 'Paketväg';

  @override
  String get channelPath_viewMap => 'Visa karta';

  @override
  String get channelPath_otherObservedPaths => 'Övriga observerade stigar';

  @override
  String get channelPath_repeaterHops => 'Återupptagningssteg';

  @override
  String get channelPath_noHopDetails =>
      'Detaljer för denna paket är inte angivna.';

  @override
  String get channelPath_messageDetails => 'Meddelandets detaljer';

  @override
  String get channelPath_senderLabel => 'Avsändare';

  @override
  String get channelPath_timeLabel => 'Tid';

  @override
  String get channelPath_repeatsLabel => 'Upprepa';

  @override
  String channelPath_pathLabel(int index) {
    return 'Sökväg $index';
  }

  @override
  String get channelPath_observedLabel => 'Observerat';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Observerad bana $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Ingen platsdata';

  @override
  String get channelPath_unknownPath => 'Okänt';

  @override
  String get channelPath_floodPath => 'Översvämning';

  @override
  String get channelPath_directPath => 'Direkt';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '$count kvar';
  }

  @override
  String get chat_meshTraxTooLong =>
      'För långt för MeshTrax: skickas som standardmeddelande';

  @override
  String get chat_standardMode => 'Standard';

  @override
  String get chat_switchToStandard =>
      'Skicka standardmeddelanden till den här kontakten';

  @override
  String get chat_switchToMeshTrax =>
      'Skicka MeshTrax-meddelanden till den här kontakten';

  @override
  String get chat_sentStandard => 'Standardmeddelande';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Uppfångat på vägen, kvar: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 av $total hopp';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed av $total hopp';
  }

  @override
  String get channelPath_mapTitle => 'Sökvägskarta';

  @override
  String get channelPath_noRepeaterLocations =>
      'Inga återupprepningsplatser finns tillgängliga för denna väg.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Sökväg $index (Primär)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Sökväg';

  @override
  String get channelPath_observedPathHeader => 'Observerad Sökväg';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Inga hoppdetaljer finns tillgängliga för detta paket.';

  @override
  String get channelPath_unknownRepeater => 'Okänt Upprepare';

  @override
  String get community_title => 'Gemenskap';

  @override
  String get community_create => 'Skapa Gemenskap';

  @override
  String get community_createDesc =>
      'Skapa en ny gemenskap och dela via QR-kod.';

  @override
  String get community_join => 'Gå med';

  @override
  String get community_joinTitle => 'Gå med i gemenskapen';

  @override
  String community_joinConfirmation(String name) {
    return 'Vill du gå med i communityn \"$name\"?';
  }

  @override
  String get community_scanQr => 'Skanna Gemenskapens QR';

  @override
  String get community_scanInstructions =>
      'Rikta kameran mot en QR-kod i communityn';

  @override
  String get community_showQr => 'Visa QR-kod';

  @override
  String get community_publicChannel => 'Föreningens Offentliga';

  @override
  String get community_hashtagChannel => 'Community Hashtag';

  @override
  String get community_name => 'Gemenskapens namn';

  @override
  String get community_enterName => 'Ange communities namn';

  @override
  String community_created(String name) {
    return 'Community \"$name\" har skapats';
  }

  @override
  String community_joined(String name) {
    return 'Medlem i communityn \"$name\"';
  }

  @override
  String get community_qrTitle => 'Dela Gemenskap';

  @override
  String community_qrInstructions(String name) {
    return 'Skanna denna QR-kod för att gå med i \"$name\"';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Community-hashtagkanaler kan endast nås av medlemmar i communityn';

  @override
  String get community_invalidQrCode => 'Ogiltig community QR-kod';

  @override
  String get community_alreadyMember => 'Är redan medlem';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Du är redan medlem av \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Lägg till Gemenskapskanal (Offentlig)';

  @override
  String get community_addPublicChannelHint =>
      'Lägg automatiskt till den offentliga kanalen för denna community';

  @override
  String get community_noCommunities => 'Inga gemenskaper har anslutats ännu';

  @override
  String get community_scanOrCreate =>
      'Skanna en QR-kod eller skapa en community för att komma igång';

  @override
  String get community_manageCommunities => 'Hantera Gemenskaper';

  @override
  String get community_delete => 'Lämna Gemenskap';

  @override
  String community_deleteConfirm(String name) {
    return 'Lämna \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Detta kommer också att radera $count kanal/kanaler och deras meddelanden.';
  }

  @override
  String community_deleted(String name) {
    return 'Lämnade community \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Regenerera hemlig kod';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regenerera den hemliga nyckeln för \"$name\"? Alla medlemmar måste scanna den nya QR-koden för att fortsätta kommunicera.';
  }

  @override
  String get community_regenerate => 'Regenerera';

  @override
  String community_secretRegenerated(String name) {
    return 'Lösenord återskapad för \"$name\"';
  }

  @override
  String get community_updateSecret => 'Uppdatera hemlighet';

  @override
  String community_secretUpdated(String name) {
    return 'Hemlighet uppdaterad för \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Skanna den nya QR-koden för att uppdatera hemligheten för \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Lägg till Gemenskapens Hashtag';

  @override
  String get community_addHashtagChannelDesc =>
      'Lägg till en hashtag-kanal för denna community';

  @override
  String get community_selectCommunity => 'Välj Gemenskap';

  @override
  String get community_regularHashtag => 'Vanlig Hash Tag';

  @override
  String get community_regularHashtagDesc =>
      'Offentlig hashtag (alla kan gå med)';

  @override
  String get community_communityHashtag => 'Community Hashtag';

  @override
  String get community_communityHashtagDesc => 'Endast för medlemmar';

  @override
  String community_forCommunity(String name) {
    return 'För $name';
  }

  @override
  String get listFilter_tooltip => 'Filtrera och sortera';

  @override
  String get listFilter_sortBy => 'Sortera efter';

  @override
  String get listFilter_latestMessages => 'Senaste meddelanden';

  @override
  String get listFilter_heardRecently => 'Hörts nyligen';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filteralternativ';

  @override
  String get listFilter_source => 'Källa';

  @override
  String get listFilter_saved => 'Sparade';

  @override
  String get listFilter_discovered => 'Upptäckta';

  @override
  String get listFilter_all => 'Alla';

  @override
  String get listFilter_favorites => 'Favoriter';

  @override
  String get listFilter_addToFavorites => 'Lägg till i favoriter';

  @override
  String get listFilter_removeFromFavorites => 'Ta bort från favoriter';

  @override
  String get listFilter_users => 'Användare';

  @override
  String get listFilter_repeaters => 'Upprepare';

  @override
  String get listFilter_roomServers => 'Rumservrar';

  @override
  String get listFilter_unreadOnly => 'Endast oinlästa';

  @override
  String get listFilter_newGroup => 'Ny grupp';

  @override
  String get pathTrace_you => 'Du';

  @override
  String get pathTrace_failed => 'Sökvägsföljning misslyckades.';

  @override
  String get pathTrace_notAvailable => 'Path trace ej tillgänglig.';

  @override
  String get pathTrace_refreshTooltip => 'Uppdatera Path Trace';

  @override
  String get pathTrace_someHopsNoLocation =>
      'En eller flera av humlen saknar en plats!';

  @override
  String get pathTrace_clearTooltip => 'Rensa väg';

  @override
  String get pathTrace_tapDestination => 'Tryck på repeatern du vill nå.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder har valt vägen. Tryck på Spåra för att testa den.';

  @override
  String get pathTrace_pickWay => 'Tryck på eller skriv repeatrarna i ordning.';

  @override
  String get pathTrace_pickNext =>
      'Tryck på eller skriv nästa repeater, eller tryck på Spåra.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder känner inte till någon väg till $name än. Tryck på eller skriv repeatrarna i ordning.';
  }

  @override
  String get pathTrace_to => 'Till';

  @override
  String get pathTrace_out => 'Dit';

  @override
  String get pathTrace_back => 'Tillbaka';

  @override
  String get pathTrace_backIsGuess =>
      'Samma väg tillbaka: ingen väg tillbaka är känd än.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Pathfinders väg $n';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% chans';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Dit via väg $n av $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Tillbaka via väg $n av $count';
  }

  @override
  String get pathTrace_otherWays => 'Andra vägar';

  @override
  String get pathTrace_trace => 'Spåra';

  @override
  String get pathTrace_chooseMyself => 'Välj vägen själv';

  @override
  String get pathTrace_letPathfinder => 'Låt Pathfinder välja';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder känner inte till någon väg till $name än.';
  }

  @override
  String customPath_to(String name) {
    return 'Till $name';
  }

  @override
  String customPath_full(int n) {
    return 'En sökväg rymmer högst $n repeatrar.';
  }

  @override
  String get repeaterBox_label => 'Lägg till med kod eller namn';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Varje kod är $chars tecken.';
  }

  @override
  String get repeaterBox_noSuchName => 'Ingen repeater har det namnet.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Ingen kontakt har $code. + lägger till den ändå.';
  }

  @override
  String get pathTrace_backSameWay => 'Tillbaka samma väg';

  @override
  String get pathTrace_levelStrong => 'Stark';

  @override
  String get pathTrace_levelGood => 'Bra';

  @override
  String get pathTrace_levelFair => 'Hyfsad';

  @override
  String get pathTrace_levelWeak => 'Svag';

  @override
  String get pathTrace_levelVeryWeak => 'Dålig';

  @override
  String get pathTrace_waiting => 'Skickad. Väntar på att den kommer tillbaka.';

  @override
  String get pathTrace_notSent => 'Inte skickad';

  @override
  String get pathTrace_showOnMap => 'Visa på kartan';

  @override
  String get repeaterPing_pinging => 'Pingar…';

  @override
  String get repeaterPing_again => 'Pinga igen';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'En spårning kräver repeaterkoder på 1 eller 2 byte. Den här vägen är skriven med koder på $width byte.';
  }

  @override
  String get pathTrace_notSentRefused => 'Radion tog inte emot spårningen.';

  @override
  String get pathTrace_notSentOffline => 'Inte ansluten till radion.';

  @override
  String get pathTrace_tracing => 'Spårar…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Försök $n av $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Försöker igen';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Inget svar än. Varje repeater skickar en spårning bara en gång, så ett enda upptaget ögonblick kan göra att den försvinner.';

  @override
  String get pathTrace_reached => 'Nådd';

  @override
  String get pathTrace_noAnswer => 'Inget svar';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · första försöket';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · försök $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Den kom tillbaka efter att försöken hade avbrutits.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n försök',
      one: '1 försök',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Dit och tillbaka.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Den svagaste länken: $from – $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Spårningen kom inte tillbaka.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Spårningen kom inte tillbaka, inte heller via Pathfinders näst bästa väg.';

  @override
  String get pathTrace_again => 'Spåra igen';

  @override
  String get pathTrace_changeWay => 'Ändra vägen';

  @override
  String get contacts_pathTrace => 'Path Trace';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_showOnMap => 'Visa på kartan';

  @override
  String get contacts_repeaterPathTrace => 'Vägspårning till repeater';

  @override
  String get contacts_repeaterPing => 'Ping-repeater';

  @override
  String get contacts_roomPathTrace => 'Vägspårning till rumserver';

  @override
  String get contacts_roomPing => 'Ping rumsserver';

  @override
  String get contacts_chatTraceRoute => 'Spåra rutt';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Spåra rutt till $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Urklipp är tomt.';

  @override
  String get contacts_invalidAdvertFormat => 'Ogiltiga kontaktuppgifter';

  @override
  String get contacts_contactImported => 'Kontakt har importerats.';

  @override
  String get contacts_contactImportFailed => 'Kontakt kunde inte importeras.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name finns redan bland dina kontakter.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Reklam med nollhopp';

  @override
  String get contacts_floodAdvert => 'Översvämningsannons';

  @override
  String get contacts_copyAdvertToClipboard => 'Kopiera annons till urklipp';

  @override
  String get contacts_addContactFromClipboard =>
      'Lägg till kontakt från urklipp';

  @override
  String get contacts_ShareContactZeroHop => 'Dela kontakt via annons';

  @override
  String get contacts_shareByAdvertFailed =>
      'Radion kunde inte dela den här kontakten. Den måste först höra dess annons.';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Skickat kontakt via annons.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Misslyckades med att skicka kontakt.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Kopiering av annons till Urklipp misslyckades.';

  @override
  String get contacts_addContact => 'Lägg till kontakt';

  @override
  String get notification_activityTitle => 'MeshCore Aktivitet';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'meddelanden',
      one: 'meddelande',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kanalmeddelanden',
      one: 'kanalmeddelande',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nya noder',
      one: 'ny nod',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Ny $contactType upptäckt';
  }

  @override
  String get notification_receivedNewMessage => 'Nytt meddelande mottaget';

  @override
  String get settings_gpxExportRepeaters =>
      'Exportera repeater / rumsservrar till GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exporterar repeater / roomserver med plats till GPX-fil.';

  @override
  String get settings_gpxExportContacts => 'Exportera följeslagare till GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exporterar följeslagare med en plats till GPX-fil.';

  @override
  String get settings_gpxExportAll => 'Exportera alla kontakter till GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exporterar alla kontakter med en plats till GPX-fil.';

  @override
  String get settings_gpxExportSuccess => 'Har exporterat GPX-fil med framgång';

  @override
  String get settings_gpxExportNoContacts => 'Inga kontakter att exportera.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Stöds inte på din enhet/operativsystem';

  @override
  String get settings_gpxExportError =>
      'Det uppstod ett fel när data exporterades.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Repeater- och rumsserverplatser';

  @override
  String get settings_gpxExportChat => 'Medhjälparplatser';

  @override
  String get settings_gpxExportAllContacts => 'Alla kontakters platser';

  @override
  String get settings_gpxExportShareText => 'Kartdata exporterad från MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax export av GPX-kartdata';

  @override
  String get snrIndicator_nearByRepeaters => 'Närliggande uppreparstationer';

  @override
  String get channelLoad_title => 'Kanalbelastning vid den här radion';

  @override
  String get channelLoad_measuring => 'Mäter, cirka 2 minuter...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% upptagen · $errors% fel';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'Om den här listan';

  @override
  String get nearbyHelp_intro =>
      'Repeatrarna som din radio hör direkt, och vilka av dem som kan höra dig. Dina meddelanden kommer in i nätet via någon av dessa.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Ber varje repeater inom räckvidd att svara. De som svarar kan höra dig just nu. En repeater svarar högst 4 gånger per 2 minuter.';

  @override
  String get nearbyHelp_listHead => 'Listan';

  @override
  String get nearbyHelp_answered =>
      'Svarade på den senaste Discover: den hör dig.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Svarade på en tidigare Discover, inte den senaste.';

  @override
  String get nearbyHelp_heardOnly =>
      'Bara hörd: din radio hör den, men den har inte svarat.';

  @override
  String get nearbyHelp_shared =>
      'Hörd via en kort kod som flera kontakter delar. Namnet i kursiv stil tillhör den närmaste. Tryck på raden för att se alla.';

  @override
  String get nearbyHelp_location => 'Dess plats är känd.';

  @override
  String get nearbyHelp_regions =>
      'Regionerna den skickar vidare, efterfrågade efter en Discover som du startar.';

  @override
  String get nearbyHelp_up =>
      'Upp: hur väl den hörde dig. SNR i dB, högre är bättre.';

  @override
  String get nearbyHelp_down =>
      'Ner: hur väl du hör den. SNR i dB, högre är bättre.';

  @override
  String get nearbyHelp_tap => 'Tryck på en repeater för att logga in på den.';

  @override
  String get channelLoad_helpTitle => 'Kanalbelastning';

  @override
  String get channelLoad_helpBusy =>
      'Upptagen är hur stor del av tiden den här radion hör att kanalen används.';

  @override
  String get channelLoad_helpTick =>
      'Stapeln visar de senaste 5 minuterna. Strecket tvärs över den visar den senaste timmen.';

  @override
  String get channelLoad_helpLimit =>
      'Radioapparater i ett mesh turas inte om, så paket börjar krocka långt innan kanalen är full. Över 25% blir nätet långsammare. Över 40% går många meddelanden förlorade.';

  @override
  String get channelLoad_helpErrors =>
      'Fel är paket som den här radion hörde men inte kunde läsa, oftast på grund av krockar eller svaga signaler.';

  @override
  String get channelLoad_helpHere =>
      'Allt detta är vad din egen radio ser, där den är nu. Platsen spelar roll: flytta den så ändras listan och belastningen. En repeater på en kulle hör mer av nätet och kan vara mycket mer belastad.';

  @override
  String get snrIndicator_lastSeen => 'Senast sedd';

  @override
  String get contactsSettings_title => 'Kontaktinställningar';

  @override
  String get contactsSettings_autoAddTitle => 'Automatisk upptäckt';

  @override
  String get contactsSettings_otherTitle =>
      'Andra inställningar relaterade till kontakt';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Lägg till användare automatiskt';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Tillåt kompanjonen att automatiskt lägga till upptäckta användare';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Lägg till upprepande enheter automatiskt';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Tillåt kompanjonen att automatiskt lägga till upptäckta repeater.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Lägg automatiskt till rumsservrar';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Tillåt kompanjonen att automatiskt lägga till upptäckta rumsservrar.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Lägg till sensorer automatiskt';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Tillåt kompanjonen att automatiskt lägga till upptäckta sensorer.';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Skriv över äldst';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'När kontaktlistan är full ersätts den äldsta icke-favoriterade kontakten.';

  @override
  String get discoveredContacts_Title => 'Upptäckta kontakter';

  @override
  String get discoveredContacts_noMatching => 'Inga matchande kontakter';

  @override
  String get listFilter_searchHint => 'Sök...';

  @override
  String get discoveredContacts_searchHint => 'Sök uppfunna kontakter';

  @override
  String get discoveredContacts_contactAdded => 'Kontakt tillagd';

  @override
  String get discoveredContacts_addContact => 'Lägg till kontakt';

  @override
  String get discoveredContacts_deleteContact => 'Ta bort kontakt';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Ta bort upptäckta kontakter';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Är du säker på att du vill ta bort alla upptäckta kontakter?';

  @override
  String get chat_sendCooldown =>
      'Vänligen vänta en stund innan du skickar igen.';

  @override
  String get chat_notConnected =>
      'Inte ansluten till en radio. Meddelandet skickades inte.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Gå direkt till det äldsta, obesvarade meddelandet';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'När du öppnar en chatt med oinlästa meddelanden, scrolla till det första oinlästa meddelandet istället för det senaste.';

  @override
  String get appSettings_languageHu => 'Ungerskt';

  @override
  String get appSettings_languageJa => 'Japanska';

  @override
  String get appSettings_languageKo => 'Koreanska';

  @override
  String get radioStats_screenTitle => 'Radiostation';

  @override
  String get radioStats_notConnected =>
      'Anslut till en enhet för att visa radiostatistik.';

  @override
  String get radioStats_firmwareTooOld =>
      'Radio statistik kräver kompatibel firmware version 8 eller senare.';

  @override
  String get radioStats_waiting => 'Väntar på data…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Bakgrundsnivå: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Senaste RSSI-värde: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Senaste SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX-tid (total): $seconds sekunder';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'RX-tid (total): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Ljudnivå (dBm) baserat på de senaste mätningarna.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Bakgrundsnivå: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Hämtar radiostatistik…';

  @override
  String get radioStats_settingsTile => 'Radiostation';

  @override
  String get radioStats_settingsSubtitle =>
      'Bakgrundsnivå, RSSI, SNR och tillgänglig tid';

  @override
  String get translation_title => 'Översättning';

  @override
  String get translation_enableTitle => 'Aktivera översättning';

  @override
  String get translation_enableSubtitle =>
      'Översätt inkommande meddelanden och möjliggör översättning före avsändning.';

  @override
  String get translation_composerTitle => 'Översätt innan du skickar';

  @override
  String get translation_composerSubtitle =>
      'Styr standardtillståndet för kompositorns översättningsikon.';

  @override
  String get translation_targetLanguage => 'Målmedvetet språk';

  @override
  String get translation_useAppLanguage => 'Använd appens språk';

  @override
  String get translation_downloadedModelLabel => 'Nedladdad modell';

  @override
  String get translation_presetModelLabel =>
      'Fördefinierat Hugging Face-modell';

  @override
  String get translation_manualUrlLabel => 'Manualens URL';

  @override
  String get translation_downloadModel => 'Ladda ner modellen';

  @override
  String get translation_downloading => 'Nedladdning...';

  @override
  String get translation_working => 'Arbeta...';

  @override
  String get translation_stop => 'Stopp';

  @override
  String get translation_mergingChunks =>
      'Slå samman de nedladdade delarna till en slutlig fil...';

  @override
  String get translation_downloadedModels => 'Nedladdade modeller';

  @override
  String get translation_deleteModel => 'Ta bort modell';

  @override
  String get translation_modelDownloaded =>
      'Översättningsmodellen har laddats ner.';

  @override
  String get translation_downloadStopped => 'Nedladdningen avbruten.';

  @override
  String translation_downloadFailed(String error) {
    return 'Nedladdning misslyckades: $error';
  }

  @override
  String get translation_enterUrlFirst =>
      'Ange först en URL för en specifik modell.';

  @override
  String get scanner_linuxPairingShowPin => 'Visa PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Dölj PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth‑parnings‑PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Ange PIN för $deviceName (lämna tomt om ingen).';
  }

  @override
  String get translation_messageTranslation => 'Meddelandets översättning';

  @override
  String get translation_translateBeforeSending => 'Översätt innan du skickar';

  @override
  String get translation_composerEnabledHint =>
      'Meddelandena kommer att översättas innan de skickas.';

  @override
  String get translation_composerDisabledHint =>
      'Skicka meddelanden på det ursprungliga, stavade språket.';

  @override
  String translation_translateTo(String language) {
    return 'Översätt till $language';
  }

  @override
  String get translation_translationOptions => 'Översättningsalternativ';

  @override
  String get translation_systemLanguage => 'Språk för systemet';

  @override
  String get routing_title => 'Routning';

  @override
  String routing_route(String route) {
    return 'Sparad sökväg: $route';
  }

  @override
  String get routing_noRoute =>
      'ingen än — nästa meddelande skickas som översvämning och lär sig en';

  @override
  String get routing_noRoutePathfinder => 'ingen än';

  @override
  String get routing_auto => 'Automatisk';

  @override
  String get routing_autoSubtitle =>
      'Använd radions sparade sökväg. Rekommenderas.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder på: provar inlärda rutter först';

  @override
  String get routing_flood => 'Alltid översvämning';

  @override
  String get routing_floodSubtitle => 'Varje meddelande går till hela nätet';

  @override
  String get routing_custom => 'Anpassad sökväg';

  @override
  String get routing_customSubtitle => 'Välj repeatrarna själv';

  @override
  String get routing_forget => 'Återställ sökväg';

  @override
  String get routing_forgetDone =>
      'Sökvägen återställd. Nästa meddelande skickas som översvämning och lär sig en ny.';

  @override
  String get routing_forgetDonePathfinder => 'Sökvägen återställd.';

  @override
  String get routing_pathfinder => 'Vad Pathfinder vet';

  @override
  String get routing_pathfinderSubtitle =>
      'Repeatrar som hör dig och dem, och inlärda rutter dit och tillbaka';

  @override
  String get path_direct => 'Direkt — inga repeatrar';

  @override
  String get path_directSubtitle =>
      'Bara när kontakten själv kan höra den här radion';

  @override
  String get chat_kindFlood => 'översvämning';

  @override
  String get chat_kindDirect => 'direkt';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hopp',
      one: 'hopp',
    );
    return 'rutt ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'I kö';

  @override
  String get chat_channelNoSign => 'Skickat · inget tecken på vem som fick det';

  @override
  String chat_sentByItsClock(String time) {
    return 'skickat $time enligt avsändarens klocka';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return '${name}s radio skickar korta repeaterkoder (1 byte). Pathfinder kan inte lära sig rutter till dem förrän deras radio använder 2-byte-koder.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Skickar · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Försöker igen · $kind · försök $attempt av $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Mottaget · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Mottaget vid försök $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Mottaget sent · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Mottaget · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'försök',
      one: 'försök',
    );
    return 'Misslyckades efter $attempts $_temp0 · tryck för att skicka igen';
  }

  @override
  String get chat_statusFailedShort =>
      'Misslyckades · tryck för att skicka igen';

  @override
  String get chat_resending => 'Skickar igen';

  @override
  String get pathfinderHelp_title => 'Vad Pathfinder gör';

  @override
  String get pathfinderHelp_what =>
      'Din radio kommer ihåg en rutt till varje kontakt. När ett meddelande på den rutten misslyckas skickar MeshTrax det i stället som översvämning till hela nätet. Pathfinder lyssnar på allt radion hör: annonser från repeatrar, prat i kanaler och andras meddelanden. Utifrån det bygger Pathfinder en karta över vilka repeatrar som hör varandra, vilka som hör dig och vilka som hör var och en av dina kontakter.';

  @override
  String get pathfinderHelp_how =>
      'När du skickar ett meddelande provar Pathfinder först sin bästa rutt, sedan den näst bästa, och tar bara till översvämning som en sista utväg. En bärnstensfärgad sökvägsikon markerar ett meddelande som skickats via en Pathfinder-rutt.';

  @override
  String get pathfinderHelp_learning =>
      'Det tar tid. En ny karta är tom, så i början skickas dina meddelanden med översvämning tills den har lärt sig en rutt. Efter några timmars lyssnande på samma plats börjar Pathfinder erbjuda rutter, och den lär sig mer av varje leverans och varje misslyckande. Räkna inte med mycket den första dagen, och inte heller varje gång du kommer till en ny plats.';

  @override
  String get pathfinderHelp_discover =>
      'När Pathfinder inte är säker på vilka repeatrar som kan höra dig här, skickar den en kort Discover-förfrågan (högst en gång per 10 minuter, och bara efter att ett meddelande inte har gått fram). Har din radio GPS, sparar Pathfinder på den här telefonen vilka repeatrar som hörde dig inom varje område på cirka 500 m, men aldrig din exakta plats.';

  @override
  String get pathfinderHelp_off =>
      'Stäng av Pathfinder, så fungerar radions routning precis som förut.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Visa inte igen';

  @override
  String get pathfinderHelp_ok => 'Okej';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Lär sig rutter från allt radion hör och provar de bästa först när du skickar ett DM. En bärnstensfärgad sökvägsikon markerar ett meddelande som skickats via en Pathfinder-rutt.';

  @override
  String get map_routeAndTrace => 'Rutt och spårning';

  @override
  String get map_pathfinderTrace => 'Spåra dit och tillbaka';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Dit via Pathfinders bästa rutt, tillbaka via dess bästa returrutt';

  @override
  String get map_routeBackMirrored =>
      'Ingen returrutt känd än — tillbaka samma väg';

  @override
  String get map_traceHelpTitle => 'Knappar för spårning';

  @override
  String get map_traceHelpCustom => 'Skriv eller välj repeatrarna själv.';

  @override
  String get map_traceHelpRun =>
      'Skickar en spårning längs repeatrarna du tryckt på, åt ett håll.';

  @override
  String get map_traceHelpThereAndBack => 'Dit och tillbaka';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Skickar spårningen dit och sedan tillbaka över samma repeatrar i omvänd ordning.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder väljer den bästa rutten genom de två senaste repeatrarna du tryckt på, och den bästa rutten tillbaka till dig. Resultatet lär Pathfinder vilka länkar som verkligen fungerar. Kräver att du tryckt på två repeatrar.';

  @override
  String get map_traceHelpRemoveLast =>
      'Tar bort den sista repeatern från sökvägen.';

  @override
  String get map_traceHelpCancel =>
      'Slutar bygga spårningen. Visas innan du tryckt på någon repeater.';

  @override
  String get chat_resendingByRoute => 'Skickar igen via din angivna rutt';

  @override
  String get room_mute => 'Tysta rummet';

  @override
  String get room_unmute => 'Slå på ljud för rummet';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'medlem';

  @override
  String get room_roleReadOnly => 'skrivskyddad';

  @override
  String room_clockOff(int minutes) {
    return 'Rummets klocka avviker cirka $minutes min — meddelandetider kan vara fel';
  }

  @override
  String get room_fixClock => 'Ställ klockan';

  @override
  String get room_clockSyncSent => 'Klocksynk skickad till rummet';

  @override
  String get room_readOnlyNotice =>
      'Skrivskyddat: rummet accepterade inte ditt lösenord, dina meddelanden når inte övriga medlemmar.';

  @override
  String get room_postAnnouncement => 'Publicera meddelande';

  @override
  String get room_postAnnouncementSubtitle =>
      'Skicka ett meddelande från själva rummet till alla medlemmar';

  @override
  String get room_announcementSent => 'Meddelandet publicerat';

  @override
  String get room_announcementFailed =>
      'Det gick inte att publicera meddelandet';

  @override
  String get room_users => 'Rummets användare';

  @override
  String get room_usersSubtitle => 'Se admins och ange roller';

  @override
  String get room_usersAdminsNote =>
      'Rummet listar bara sina admins. Medlemmar med rumslösenordet visas inte.';

  @override
  String get room_usersLoadFailed => 'Kunde inte läsa in adminlistan';

  @override
  String get room_setUserRole => 'Ange roll';

  @override
  String get room_removeAccess => 'Ta bort åtkomst';

  @override
  String get room_removeOnlyUnknown =>
      'Den här användaren finns inte bland dina kontakter — den kan bara tas bort, inte ändras.';

  @override
  String get room_roleUpdated => 'Roll uppdaterad';

  @override
  String get room_roleUpdateFailed => 'Det gick inte att ändra rollen';

  @override
  String get room_postsStored => 'Lagrade inlägg';

  @override
  String get room_postsDelivered => 'Levererade inlägg';

  @override
  String get room_reloadPosts => 'Läs in senaste inläggen igen';

  @override
  String get room_reloadPostsExplain =>
      'Ber rummet skicka sina senaste inlägg igen (det sparar upp till 32). Du ombeds ange rummets lösenord. Befintliga meddelanden behålls.';

  @override
  String get room_reloadFailed => 'Kunde inte återställa rummet på radion';

  @override
  String get companionCli_title => 'Kommandorad';

  @override
  String get companionCli_settingsSubtitle =>
      'Skriv textkommandon till den här radion';

  @override
  String get companionCli_rebooting => 'Startar om radion…';

  @override
  String get companionCli_cancelled => 'Avbrutet';

  @override
  String get companionCli_poweringOff => 'Stänger av radion…';

  @override
  String get companionCli_noReply => 'Inget svar från radion. Försök igen.';

  @override
  String get companionCli_powerOffTitle => 'Stänga av radion?';

  @override
  String get companionCli_powerOffBody =>
      'Den förblir avstängd tills du trycker på dess knapp eller ansluter den till ström.';

  @override
  String get companionCli_powerOff => 'Stäng av';

  @override
  String get companionCli_quickBoard => 'Kort';

  @override
  String get companionCli_quickWifiStatus => 'Wifi-status';

  @override
  String get companionCli_quickWifiAddress => 'Wifi-adress';

  @override
  String get companionCli_helpBoard => 'Visar kortets tillverkare och modell.';

  @override
  String get companionCli_helpReboot => 'Startar om radion.';

  @override
  String get companionCli_helpPowerOff => 'Stänger av radion.';

  @override
  String get companionCli_helpSetPin =>
      'Ställer in PIN för Bluetooth-parkoppling. Gäller efter en omstart.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Ställer in hur många timmar som läggs till UTC för klockan på radions egen skärm (-12 till +14).';

  @override
  String get companionCli_helpSetTx =>
      'Ställer in sändeffekten i dBm. Gäller direkt.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Ställer in störningströskeln i dB. 0 stänger av störningsdetektering.';

  @override
  String get companionCli_helpSetCad =>
      'Lyssnar efter andra radioapparater innan den sänder (kanalaktivitetsdetektering).';

  @override
  String get companionCli_helpSetRxGain =>
      'Högre mottagarförstärkning, på radioapparater med SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Byte per repeater i en rutt: 0 = 1 byte, 1 = 2 byte, 2 = 3 byte.';

  @override
  String get companionCli_helpWifiStatus =>
      'Visar om radion är ansluten till wifinätet.';

  @override
  String get companionCli_helpWifiIp => 'Visar radions adress på wifinätet.';

  @override
  String get companionCli_helpWifiSsid =>
      'Ställer in wifinätets namn. Gäller efter en omstart.';

  @override
  String get companionCli_helpWifiPwd =>
      'Ställer in wifilösenordet. Gäller efter en omstart.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Slår på wifi (1) eller av (0). Gäller efter en omstart.';

  @override
  String get companionCli_helpWifiClear =>
      'Glömmer wifinätet. Gäller efter en omstart.';

  @override
  String get companionCli_remoteNoReply =>
      'Inget svar. Den andra radion behöver firmware 1.18 eller nyare och måste tillåta dig att använda dess kommandorad.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Skickat. En radio svarar inte på omstart eller avstängning.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name försökte använda din radios kommandorad: ”$command”. Det tilläts inte.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Försökte använda din radios kommandorad: ”$command”. Det tilläts inte.';
  }

  @override
  String get contact_remoteCli => 'Tillåt fjärrkommandorad';

  @override
  String get contact_remoteCliSubtitle =>
      'Låter den här kontakten köra kommandon på din radio';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Låta $name styra din radio?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name kommer att kunna ändra din radios inställningar, läsa ditt wifilösenord, byta namn på din radio och starta om eller stänga av den. Tillåt bara någon du litar helt på.';
  }

  @override
  String get contact_remoteCliAllow => 'Tillåt';

  @override
  String get connection_secondApp =>
      'En annan app är ansluten till den här radion. Meddelanden och inställningar kan blandas ihop. Stäng den andra appen.';

  @override
  String get wifi_title => 'Wifi';

  @override
  String get wifi_settingsSubtitle => 'Nätverk, lösenord och anslutning';

  @override
  String get wifi_use => 'Använd wifi';

  @override
  String get wifi_networkName => 'Nätverksnamn';

  @override
  String get wifi_password => 'Lösenord';

  @override
  String get wifi_passwordUnchanged => 'Oförändrat';

  @override
  String get wifi_showPassword => 'Visa lösenord';

  @override
  String get wifi_nameMissing => 'Ange nätverksnamnet';

  @override
  String get wifi_nameTooLong => 'Nätverksnamnet är för långt (högst 32 byte)';

  @override
  String get wifi_passwordTooLong => 'Lösenordet är för långt (högst 63 byte)';

  @override
  String get wifi_savedRestart =>
      'Sparat. Wifi-ändringar gäller efter att radion startats om.';

  @override
  String get wifi_forget => 'Glöm nätverk';

  @override
  String get wifi_forgetConfirm =>
      'Glömma det här wifinätet? Radion slutar använda wifi efter omstarten.';

  @override
  String wifi_notAccepted(String reply) {
    return 'Radion godtog inte det: $reply';
  }

  @override
  String get wifi_noReply => 'Inget svar från radion. Försök igen.';

  @override
  String get wifi_restartTitle => 'Starta om radion?';

  @override
  String get wifi_later => 'Senare';

  @override
  String get wifi_loadFailed =>
      'Kunde inte läsa wifi-inställningarna från radion.';

  @override
  String wifi_connectedTo(String address) {
    return 'Ansluten · $address';
  }

  @override
  String get wifi_notConnected => 'Inte ansluten till wifi';

  @override
  String wifi_portNote(int port) {
    return 'Appar i samma nätverk kan ansluta på port $port';
  }

  @override
  String get wifi_connectOverWifi => 'Anslut via wifi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax kopplar från den här radion och öppnar TCP-skärmen med $address, port $port ifyllt. Tryck på Anslut där.';
  }

  @override
  String get wifi_noteRestart =>
      'Ändringar gäller efter att radion startats om.';

  @override
  String get wifi_noteSecurity =>
      'Alla i ditt wifinätverk kan ansluta till radion på port 5000. Det finns inget lösenord för det.';

  @override
  String get wifi_noteBattery =>
      'Wifi håller radion vaken, så batteriet tar slut fortare.';

  @override
  String get wifi_noteWrongPassword =>
      'Om lösenordet är fel fortsätter radion att försöka med några sekunders mellanrum. Bluetooth fungerar fortfarande.';

  @override
  String get room_selfDemoteWarning =>
      'Du ändrar din egen åtkomst. Om du släpper din adminroll kan bara rummets egen konsol ge tillbaka den.';

  @override
  String get scanner_offlineMaps => 'Offlinekartor';

  @override
  String get appSettings_offlineMaps => 'Offlinekartor';

  @override
  String get appSettings_offlineMapsNone => 'Inga nedladdade';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regioner',
      one: '1 region',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sjökortsområden',
      one: '1 sjökortsområde',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uppdateringar tillgängliga',
      one: '1 uppdatering tillgänglig',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Ladda bara ner via wifi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Nedladdningar väntar på wifi';

  @override
  String get offlineMaps_title => 'Offlinekartor';

  @override
  String get offlineMaps_tabMaps => 'Kartor';

  @override
  String get offlineMaps_tabCharts => 'Sjökort';

  @override
  String get offlineMaps_chartsNotice => 'Inte för navigering · Varför?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Förslag · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Sjökortsområden per kust';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count områden',
      one: '1 område',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '$count nedladdade';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '$count valda';
  }

  @override
  String get offlineMaps_selectAll => 'Välj alla';

  @override
  String get offlineMaps_clearSelection => 'Rensa';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Även i $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Inte tillgängligt än';

  @override
  String get offlineMaps_chartsHint =>
      'NOAA-sjökort väljs per kust, på fliken Sjökort.';

  @override
  String offlineMaps_chartsName(String area) {
    return 'NOAA-sjökort $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count områden',
      one: '1 område',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Nedladdade';

  @override
  String get offlineMaps_refresh => 'Sök efter nya kartor';

  @override
  String get offlineMaps_loading => 'Läser in tillgängliga kartor…';

  @override
  String get offlineMaps_serverError => 'Kan inte nå kartservern';

  @override
  String get offlineMaps_unavailable => 'Inga kartor tillgängliga än';

  @override
  String get offlineMaps_unavailableHint => 'Kolla igen senare.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Inga NOAA-sjökort tillgängliga än';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Visar listan från $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Uppdatera MeshTrax för att få de senaste kartorna.';

  @override
  String get offlineMaps_world => 'Världen';

  @override
  String get offlineMaps_suggested => 'Förslag';

  @override
  String get offlineMaps_regions => 'Regioner';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regioner i $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count inuti';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size offlinekartor på den här enheten';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size offlinekartor på SD-kortet';
  }

  @override
  String get offlineMaps_storeOn => 'Spara kartor på';

  @override
  String get offlineMaps_storeOnCard => 'SD-kort';

  @override
  String get offlineMaps_storeOnPhone => 'Den här telefonen';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size ledigt';
  }

  @override
  String get offlineMaps_cardNotIn => 'Inte i telefonen';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Flyttar kartor till SD-kortet: $done av $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Flyttar kartor till den här telefonen: $done av $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Kartorna är kopierade. Stäng MeshTrax och öppna det igen för att slutföra flytten.';

  @override
  String get offlineMaps_moveWaiting =>
      'Kartorna är kopierade. För att slutföra flytten: låt kartnedladdningarna bli klara eller avbryt dem, stäng sedan MeshTrax och öppna det igen.';

  @override
  String get offlineMaps_moveReopen =>
      'Stäng MeshTrax och öppna det igen för att spara kartor på den här telefonen.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Inte tillräckligt med utrymme för att flytta kartorna: $needed behövs, $free ledigt.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Inte tillräckligt med utrymme för att ladda ner: $needed behövs, $free ledigt.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Flytten av kartorna stoppades: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'SD-kortet med dina kartor sitter inte i telefonen. Sätt tillbaka det och öppna MeshTrax igen, eller spara kartor på den här telefonen.';

  @override
  String get offlineMaps_cardTakenOut =>
      'SD-kortet med dina kartor togs ut. Sätt tillbaka det, stäng sedan MeshTrax och öppna det igen.';

  @override
  String get offlineMaps_cardBack =>
      'SD-kortet är tillbaka. Stäng MeshTrax och öppna det igen för att använda kartorna på det.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Nedladdningar väntar: SD-kortet med dina kartor är uttaget.';

  @override
  String offlineMaps_updates(int count) {
    return 'Uppdateringar ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Uppdatera alla $size';
  }

  @override
  String get offlineMaps_downloading => 'Laddar ner';

  @override
  String get offlineMaps_update => 'Uppdatera';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Nedladdad $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Uppdatering tillgänglig';

  @override
  String get offlineMaps_otherFiles => 'Andra kartfiler';

  @override
  String get offlineMaps_emptyTitle => 'Inga offlinekartor än';

  @override
  String get offlineMaps_emptyBody =>
      'Ladda ner en region för att använda kartan utan anslutning.';

  @override
  String get offlineMaps_findMaps => 'Hitta kartor';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Det frigör $size. Du kan ladda ner den igen senare.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Det frigör $size. Den finns inte i kartkatalogen, så den kan inte laddas ned igen.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name borttagen';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done av $total';
  }

  @override
  String get offlineMaps_kindMap => 'Karta';

  @override
  String get offlineMaps_kindMapDetail =>
      'OpenStreetMap: gator, leder, platser';

  @override
  String get offlineMaps_kindContours => 'Höjdkurvor';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Linjer som visar höjd, används även för siktlinje';

  @override
  String get offlineMaps_kindUsgs => 'USGS-topokarta';

  @override
  String get offlineMaps_kindUsgsDetail => 'Leder, bäckar, reservat';

  @override
  String get offlineMaps_kindTerrain => 'Terrängskuggning';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Kullar och berg, skuggade under kartan';

  @override
  String get offlineMaps_kindCharts => 'NOAA-sjökort';

  @override
  String get offlineMaps_usOnly => 'Endast USA';

  @override
  String offlineMaps_download(String size) {
    return 'Ladda ner $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Ladda ner';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Stor nedladdning ($size). Använd wifi och låt enheten laddas under tiden.';
  }

  @override
  String get offlineMaps_waiting => 'Väntar…';

  @override
  String get offlineMaps_checking => 'Kontrollerar nedladdningen…';

  @override
  String get offlineMaps_retrying => 'Försöker igen…';

  @override
  String offlineMaps_failed(String error) {
    return 'Nedladdningen misslyckades: $error';
  }

  @override
  String get offlineMaps_pause => 'Pausa';

  @override
  String get offlineMaps_resume => 'Återuppta';

  @override
  String get offlineMaps_deleteRegion => 'Ta bort region';

  @override
  String get offlineMaps_notInCatalogue =>
      'Inte tillgängligt för den här regionen';

  @override
  String get offlineMaps_notificationRunning => 'Laddar ner';

  @override
  String get offlineMaps_notificationPaused => 'Nedladdning pausad';

  @override
  String get offlineMaps_notificationFailed => 'Nedladdning misslyckades';

  @override
  String get map_notForNavigation => 'Inte för navigering';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax ritar de här sjökorten från NOAA:s sjökortsdata för att hjälpa dig se vattnet runt dina radioapparater och planera. De är inte officiella sjökort. Navigera inte efter dem.';

  @override
  String get map_chartsNoticeWhy => 'Varför:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'De blir inaktuella. NOAA rättar sina sjökort hela tiden; ett nedladdat sjökort förblir som det är tills du uppdaterar det i Offlinekartor.';

  @override
  String get map_chartsNoticeLeftOut =>
      'De utelämnar saker. Många sjökortssymboler, fyrsektorer och anteckningar ritas inte, och vissa etiketter syns först när du zoomar in.';

  @override
  String get map_chartsNoticePositions =>
      'Positioner kan vara fel eller gamla. GPS kan visa fel med 10 m (30 ft) eller mer, och en nod finns bara där den senast rapporterade.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax är ingen certifierad sjökortsplotter.';

  @override
  String get map_chartsNoticeUse =>
      'Använd för navigering officiella, aktuella NOAA-sjökort (på papper, eller NOAA-ENC i en certifierad sjökortsplotter) med de senaste Underrättelserna för sjöfarande.';

  @override
  String get map_downloadForDetail => 'Ladda ner en region för fler detaljer';

  @override
  String get map_noCharts => 'Inga sjökort här';

  @override
  String get map_myLocation => 'Min plats';

  @override
  String get map_zoomIn => 'Zooma in';

  @override
  String get map_zoomOut => 'Zooma ut';

  @override
  String get gps_on => 'GPS på';

  @override
  String get gps_off => 'GPS av';

  @override
  String get gps_noPosition =>
      'Ingen position än. Utomhus kan den första ta några minuter.';

  @override
  String get gps_position => 'Position';

  @override
  String get gps_altitude => 'Höjd';

  @override
  String get gps_turnOnTitle => 'Slå på GPS?';

  @override
  String get gps_turnOnBody =>
      'Radions GPS är avstängd. Positionen kan dröja några minuter.';

  @override
  String get gps_turnOn => 'Slå på';

  @override
  String get gps_notNow => 'Inte nu';

  @override
  String get map_zoomInForCharts => 'Zooma in för att se dina sjökort';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Ladda ner $region · $size';
  }

  @override
  String get mapLayers_title => 'Kartlager';

  @override
  String get mapLayers_mapType => 'Karttyp';

  @override
  String get mapLayers_standard => 'Standard';

  @override
  String get mapLayers_usgs => 'USGS-topo';

  @override
  String get mapLayers_charts => 'Sjökort';

  @override
  String get mapLayers_notDownloaded => 'Inte nedladdad';

  @override
  String get mapLayers_details => 'Kartdetaljer';

  @override
  String get mapLayers_contours => 'Höjdkurvor';

  @override
  String get mapLayers_hillShading => 'Terrängskuggning';

  @override
  String get mapLayers_places => 'Platser';

  @override
  String get mapLayers_parks => 'Parker';

  @override
  String get mapLayers_dark => 'Mörk karta';

  @override
  String get mapLayers_downloadedAreas => 'Nedladdade områden';

  @override
  String get mapLayers_nodes => 'Noder';

  @override
  String get mapLayers_pins => 'Nålar';

  @override
  String get mapLayers_guessed => 'Gissade';

  @override
  String get mapLayers_moreFilters => 'Fler filter';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Senast sedd, nyckelprefix, överlapp';

  @override
  String get map_legend => 'Teckenförklaring';

  @override
  String get scanner_map => 'Karta';

  @override
  String get structured_openMap => 'Öppna karta';

  @override
  String get structured_addToCalendar => 'Lägg till i kalendern';

  @override
  String get structured_details => 'Detaljer';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Evenemang';

  @override
  String get structured_notice => 'Notis';

  @override
  String get structured_repeaterStatus => 'Repeaterstatus';

  @override
  String get repeaterStatus_stateCritical => 'kritisk';

  @override
  String get repeaterStatus_stateVeryLow => 'mycket låg';

  @override
  String get repeaterStatus_stateLow => 'låg';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'väntar på sin annons';

  @override
  String get repeaterStatus_unreachable => 'onåbar';

  @override
  String get repeaterStatus_noReading => 'inget mätvärde';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'repetering på';

  @override
  String get repeaterStatus_repeatOff => 'repetering av';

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
    return 'för $time sedan';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'nästa avläsning om $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missade avläsningar',
      one: '$count missad avläsning',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'var $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'senaste steg $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'för $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'mätvärde $value ignorerat';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Sida $page av $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Endast simulering';

  @override
  String get structured_allDay => 'Heldag';

  @override
  String get structured_calendarFailed => 'Kunde inte öppna kalendern';

  @override
  String get structured_today => 'I dag';

  @override
  String get structured_tomorrow => 'I morgon';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Om $count dagar',
      one: 'Om 1 dag',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Passerat';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Dag $day av $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagar',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Slutdatum';

  @override
  String get dialog_eventSameDay => 'Samma dag';

  @override
  String get structured_map => 'Karta';

  @override
  String get structured_navigate => 'Navigera';

  @override
  String get route_otherApp => 'Öppna i en annan app';

  @override
  String get navigate_otherApp => 'Annan app';

  @override
  String get navigate_showDownload => 'Visa nedladdning';

  @override
  String get navigate_pickStart => 'Välj start';

  @override
  String navigate_routingMissing(String region) {
    return 'Offlinerutter för $region finns inte på den här telefonen.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Nedladdningen är $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Det finns inga offlinerutter för det här området än.';

  @override
  String get navigate_noPosition =>
      'Ingen GPS-position. Välj en start på kartan eller använd en annan app.';

  @override
  String get structured_channel => 'Kanal';

  @override
  String get structured_contact => 'Kontakt';

  @override
  String get structured_room => 'Rum';

  @override
  String get structured_repeater => 'Repeater';

  @override
  String get structured_sensor => 'Sensor';

  @override
  String get structured_joinChannel => 'Gå med i kanalen';

  @override
  String get structured_addContact => 'Lägg till kontakt';

  @override
  String get structured_addRoom => 'Lägg till rum';

  @override
  String get structured_addRepeater => 'Lägg till repeater';

  @override
  String get structured_addSensor => 'Lägg till sensor';

  @override
  String get structured_open => 'Öppna chatt';

  @override
  String get structured_added => 'Tillagd';

  @override
  String get tray_add => 'Lägg till';

  @override
  String get tray_myLocation => 'Min plats';

  @override
  String get tray_pointOnMap => 'Punkt på kartan';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Evenemang';

  @override
  String get tray_notice => 'Notis';

  @override
  String get tray_noRadioPosition =>
      'Din radio har ingen position än. Välj en på kartan.';

  @override
  String get location_sendPositionOnly => 'Bara positionen';

  @override
  String get location_sendWithMotion => 'Position, kurs, fart och höjd';

  @override
  String get location_time => 'Tidpunkt';

  @override
  String get location_timeNow => 'Nu';

  @override
  String get location_motionNotKnown => 'Kurs och fart är inte kända än';

  @override
  String get add_title => 'Ny kanal eller kontakt';

  @override
  String get add_or => 'Eller';

  @override
  String get add_hashtagRow => 'Gå med i en hashtagkanal';

  @override
  String get add_hashtagRowHelp => 'Skriv namnet efter #';

  @override
  String get add_keyRow => 'Ange ett namn och en nyckel';

  @override
  String get add_keyRowHelp =>
      'En kanals hemliga nyckel eller en kontakts publika nyckel';

  @override
  String get add_name => 'Namn';

  @override
  String get add_key => 'Nyckel';

  @override
  String get add_keyInvalid => 'En kanals nyckel är 32 tecken, en kontakts 64.';

  @override
  String get add_typePerson => 'Person';

  @override
  String get add_box => 'Klistra in eller skriv';

  @override
  String get add_boxHint =>
      'En meshcore://-länk, <key:type:name>, #hashtag eller en nyckel';

  @override
  String get add_paste => 'Klistra in';

  @override
  String get add_clipboardEmpty => 'Det finns inget att klistra in.';

  @override
  String get add_unreadableTitle => 'Inget att lägga till än';

  @override
  String get add_unreadable =>
      'För en kontakt: en meshcore://-länk, <key:type:name>, ett kontaktkort eller en nyckel på 64 tecken. För en kanal: en meshcore://-länk, en #hashtag eller en hemlig nyckel på 32 tecken med dess namn.';

  @override
  String get add_contactName => 'Namn (valfritt)';

  @override
  String get add_scanInstructions => 'Skanna en kontakts eller kanals QR-kod';

  @override
  String get add_scanUnreadable =>
      'Den QR-koden är varken en kontakt eller en kanal.';

  @override
  String get copy_link => 'Kopiera länk';

  @override
  String get copy_asText => 'Kopiera som text';

  @override
  String get share_asText => 'Som text';

  @override
  String get dialog_insert => 'Infoga';

  @override
  String get dialog_eventTitle => 'Titel';

  @override
  String get dialog_eventDate => 'Datum';

  @override
  String get dialog_eventStart => 'Början';

  @override
  String get dialog_eventEnd => 'Slut';

  @override
  String get dialog_eventNoEnd => 'Ingen sluttid';

  @override
  String get dialog_eventPlace => 'Plats (valfritt)';

  @override
  String get dialog_pickOnMap => 'Välj på kartan';

  @override
  String get dialog_sosTitle => 'Skicka SOS';

  @override
  String get dialog_sosText => 'Vad har hänt?';

  @override
  String get sos_alsoPublic => 'Skicka även till Public';

  @override
  String get sos_alsoPublicHint =>
      'Alla inom räckvidd kan läsa det och din position. Skickas en gång.';

  @override
  String get sos_askingRadio => 'Frågar radion efter dess position…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Radions position från $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Ingen ny position. Senast känd $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown => 'Senast kända position, ålder okänd.';

  @override
  String get sos_positionTyped =>
      'Din egen position: varje upprepning skickar den.';

  @override
  String get sos_repeats =>
      'Upprepas varannan minut med din position tills du avbryter; var 5:e minut efter ett ”Uppfattat”.';

  @override
  String get sos_publicOnce => 'I Public skickas det en gång.';

  @override
  String get sos_traxOnly => 'TRAX-läge: bara TRAX-radioapparater hör det.';

  @override
  String sos_replacesOther(String chat) {
    return 'Detta avbryter ditt SOS i $chat.';
  }

  @override
  String get sos_active => 'Ditt SOS är aktivt';

  @override
  String sos_lastSent(String time) {
    return 'Senast skickat $time';
  }

  @override
  String get sos_waitingForRadio => 'Väntar på radion för att skicka';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Uppfattat ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Inget ”Uppfattat” än';

  @override
  String get sos_cancel => 'Avbryt SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Alla i $chat får ”SOS cancelled”.';
  }

  @override
  String get sos_keep => 'Behåll SOS';

  @override
  String get sos_cancelPending => 'SOS avbrutet. Skickas när radion ansluter.';

  @override
  String sos_stopped(String time) {
    return 'SOS stoppades när MeshTrax stängdes. Senast skickat $time.';
  }

  @override
  String get sos_sendAgain => 'Skicka igen';

  @override
  String get sos_gotIt => 'Uppfattat';

  @override
  String sos_updated(String time) {
    return 'Uppdaterad $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Avbruten $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Skickad $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Ditt SOS är aktivt · senast skickat $time';
  }

  @override
  String get sos_activeWaiting => 'Ditt SOS är aktivt · väntar på radion';

  @override
  String get sos_stoppedSendAgain => 'Ditt SOS stoppades · Skicka igen';

  @override
  String get sos_cancelledWaiting => 'SOS avbrutet · väntar på radion';

  @override
  String get sos_dndStepsSamsung =>
      'Inställningar öppnas på Stör ej. Tryck på Appaviseringar, sedan Lägg till appar, välj MeshTrax och slå bara på SOS-larm.';

  @override
  String get sos_dndStepsOther =>
      'Inställningar öppnas på SOS-larm: slå på Åsidosätt Stör ej. Om telefonen inte har något sådant reglage där, öppna Stör ej, leta upp apparna som får avbryta, lägg till MeshTrax och slå på SOS-larm.';

  @override
  String get notification_sosChannel => 'SOS-larm';

  @override
  String get notification_sosChannelDescription =>
      'Ett SOS till dig eller till en chatt du är med i';

  @override
  String notification_sosFrom(String name) {
    return 'SOS från $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS avbrutet av $name';
  }

  @override
  String get notification_mySosChannel => 'Ditt SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Ditt eget SOS, medan det är aktivt';

  @override
  String get appSettings_sosAlerts => 'SOS-larm';

  @override
  String get appSettings_sosAlways =>
      'Ett SOS larmar alltid, även i en tystad chatt eller med meddelandeaviseringar avstängda.';

  @override
  String get appSettings_sosThroughDnd => 'Det hörs även i Stör ej.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Stör ej tystar det. Tryck för att släppa igenom det.';

  @override
  String get appSettings_sosBlocked =>
      'Telefonen har stängt av SOS-larm. Tryck för att slå på dem.';

  @override
  String get appSettings_sosApple =>
      'Fokus och ljudlöst läge kan fortfarande tysta det på den här enheten.';

  @override
  String get appSettings_sosOff =>
      'Aviseringar är avstängda, så SOS-larm är det också.';

  @override
  String get dialog_noticeTitle => 'Notis';

  @override
  String get dialog_noticeText => 'Vad ska alla veta?';

  @override
  String get dialog_labelTitle => 'Punkt på kartan';

  @override
  String get dialog_note => 'Anteckning (valfritt)';

  @override
  String get paste_convertLocation =>
      'Ser ut som en kartlänk. Konvertera till en plats?';

  @override
  String get paste_convertEvent =>
      'Ser ut som en delad kalenderhändelse. Konvertera till ett evenemang?';

  @override
  String get paste_convert => 'Konvertera';

  @override
  String get paste_resolveFailed => 'Kunde inte slå upp länken';

  @override
  String get paste_shortLinkNoPosition =>
      'Den här korta länken innehåller ingen position. Öppna den i din kartapp och kopiera koordinaterna.';

  @override
  String get pinned_dismiss => 'Stäng';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Gå med i kanalen $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Lägg till $name bland dina kontakter?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Du är redan med i $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Gick med i $name';
  }

  @override
  String get map_pickPositionHint =>
      'Tryck på kartan för att välja en position';

  @override
  String get map_legendMesh => 'Mesh';

  @override
  String get chartLegend_title => 'Sjökortssymboler';

  @override
  String get chartLegend_sectionBuoys => 'Bojar och båkar';

  @override
  String get chartLegend_sectionLights => 'Fyrar';

  @override
  String get chartLegend_sectionHazards => 'Faror';

  @override
  String get chartLegend_sectionTides => 'Tidvatten och strömmar';

  @override
  String get chartLegend_sectionDepths => 'Djup och botten';

  @override
  String get chartLegend_sectionAreas => 'Områden, leder och linjer';

  @override
  String get chartLegend_sectionLandmarks => 'Landmärken';

  @override
  String get chartLegend_sectionAbbreviations => 'Förkortningar';

  @override
  String get chartLegend_chartNo1 => 'Alla sjökortssymboler: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Grön cylindrisk boj';

  @override
  String get chartLegend_portBuoyHint =>
      'Håll den till vänster när du kommer in från havet';

  @override
  String get chartLegend_starboardBuoy => 'Röd konisk boj';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Håll den till höger på väg in: rött ska vara till höger när du återvänder';

  @override
  String get chartLegend_junctionBuoy => 'Boj med band';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Där farleden delar sig: behandla den som färgen på det översta bandet';

  @override
  String get chartLegend_safeWaterBuoy => 'Rödvita ränder';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Säkert vatten runt om, ofta vid en farledsinfart';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Svarta och röda band';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'En liten fara med säkert vatten runt om: håll avstånd';

  @override
  String get chartLegend_specialBuoy => 'Gul boj';

  @override
  String get chartLegend_specialBuoyHint =>
      'Specialmärke, inte för navigering: ankarplats, kabel, forskning';

  @override
  String get chartLegend_cardinalBuoy => 'Svart och gul';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Kardinalmärke: passera på den sida det är uppkallat efter (ovanligt i USA)';

  @override
  String get chartLegend_mooringBuoy => 'Förtöjningsboj';

  @override
  String get chartLegend_portBeacon => 'Grön fyrkantig båk';

  @override
  String get chartLegend_portBeaconHint =>
      'Som en grön boj: håll den till vänster på väg in';

  @override
  String get chartLegend_starboardBeacon => 'Röd trekantig båk';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Som en röd boj: håll den till höger på väg in';

  @override
  String get chartLegend_otherBeacon => 'Rombformad båk';

  @override
  String get chartLegend_otherBeaconHint =>
      'Information eller varning, inte en sida av farleden';

  @override
  String get chartLegend_beaconTower => 'Fyrtorn eller båkkonstruktion';

  @override
  String get chartLegend_topmark => 'Toppmärke';

  @override
  String get chartLegend_topmarkHint =>
      'Formen överst på ett märke kompletterar dess betydelse';

  @override
  String get chartLegend_light => 'Fyr';

  @override
  String get chartLegend_lightHint =>
      'Den magentafärgade flamman markerar en fyr; etiketten visar hur den blinkar';

  @override
  String get chartLegend_lightExample => 'Grönt blixtljus, var 4:e sekund';

  @override
  String get chartLegend_lightExampleHint =>
      'En fyrs etikett: karaktär, färg, sedan period';

  @override
  String get chartLegend_lightFixed => 'Fast fyr';

  @override
  String get chartLegend_lightFixedHint => 'Ett stadigt ljus';

  @override
  String get chartLegend_lightFlashing => 'Blixt';

  @override
  String get chartLegend_lightFlashingHint =>
      'Korta blixtar, längre mörker emellan';

  @override
  String get chartLegend_lightGroup => 'Gruppblixt';

  @override
  String get chartLegend_lightGroupHint =>
      'Blixtar i grupper, här 2, sedan mörkt';

  @override
  String get chartLegend_lightComposite => 'Sammansatt grupp';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 blixtar, sedan 1: markerar att farleden delar sig';

  @override
  String get chartLegend_lightQuick => 'Snabblixt';

  @override
  String get chartLegend_lightQuickHint => 'Ungefär en blixt per sekund';

  @override
  String get chartLegend_lightIsophase => 'Isofas';

  @override
  String get chartLegend_lightIsophaseHint => 'Lika långt ljus som mörker';

  @override
  String get chartLegend_lightOcculting => 'Intermittent';

  @override
  String get chartLegend_lightOccultingHint => 'Tänd längre än släckt';

  @override
  String get chartLegend_lightMorse => 'Morsekod A';

  @override
  String get chartLegend_lightMorseHint => 'Kort, lång: säkert vatten';

  @override
  String get chartLegend_lightAlternating => 'Alternerande';

  @override
  String get chartLegend_lightAlternatingHint => 'Byter färg';

  @override
  String get chartLegend_lightColours => 'Vit, röd, grön, gul';

  @override
  String get chartLegend_lightPeriod => 'Period';

  @override
  String get chartLegend_lightPeriodHint => 'Sekunder för en hel cykel';

  @override
  String get chartLegend_rock => 'Sten under vatten';

  @override
  String get chartLegend_rockHint => 'Alltid täckt, men kan ligga grunt';

  @override
  String get chartLegend_rockAwash => 'Sten i vattenytan';

  @override
  String get chartLegend_rockAwashHint => 'Nära ytan vid lågvatten';

  @override
  String get chartLegend_rockCovers => 'Torrfallande sten';

  @override
  String get chartLegend_rockCoversHint =>
      'Syns vid lågvatten, täckt vid högvatten';

  @override
  String get chartLegend_wreckDangerous => 'Farligt vrak';

  @override
  String get chartLegend_wreckDangerousHint => 'Så grunt att man kan gå på det';

  @override
  String get chartLegend_wreck => 'Vrak';

  @override
  String get chartLegend_wreckHint =>
      'Tillräckligt djupt för båtar på ytan; ankra inte';

  @override
  String get chartLegend_wreckShowing => 'Synligt vrak';

  @override
  String get chartLegend_wreckShowingHint => 'En del syns ovanför vattnet';

  @override
  String get chartLegend_obstruction => 'Hinder';

  @override
  String get chartLegend_obstructionHint =>
      'Något på botten; djupet anges när det är känt';

  @override
  String get chartLegend_foulGround => 'Oren botten';

  @override
  String get chartLegend_foulGroundHint =>
      'Säkert att passera över, men ankra eller tråla inte';

  @override
  String get chartLegend_hazardArea => 'Gräns för ett farligt område';

  @override
  String get chartLegend_hazardAreaHint => 'Stenar, vrak eller hinder innanför';

  @override
  String get chartLegend_pile => 'Påle eller stolpe';

  @override
  String get chartLegend_floodStream => 'Flodström';

  @override
  String get chartLegend_floodStreamHint => 'Tidvattenström när vattnet stiger';

  @override
  String get chartLegend_ebbStream => 'Ebbström';

  @override
  String get chartLegend_ebbStreamHint => 'Tidvattenström när vattnet sjunker';

  @override
  String get chartLegend_current => 'Ström';

  @override
  String get chartLegend_currentHint =>
      'Flyter åt samma håll oavsett tidvatten';

  @override
  String get chartLegend_rips => 'Strömbrytningar eller virvlar';

  @override
  String get chartLegend_ripsHint => 'Oroligt, virvlande vatten';

  @override
  String get chartLegend_breakers => 'Bränningar';

  @override
  String get chartLegend_breakersHint => 'Vågor som bryts över grund';

  @override
  String get chartLegend_sounding => 'Djupsiffra';

  @override
  String get chartLegend_soundingHint =>
      'Djup vid ett genomsnittligt lågvatten';

  @override
  String get chartLegend_depthContour => 'Djupkurva';

  @override
  String get chartLegend_depthContourHint => 'Etiketten anger djupet';

  @override
  String get chartLegend_drying => 'Torrfaller vid lågvatten';

  @override
  String get chartLegend_dredged => 'Muddrad ränna';

  @override
  String get chartLegend_dredgedHint => 'Hålls på angivet djup';

  @override
  String get chartLegend_swept => 'Ramat område';

  @override
  String get chartLegend_sweptHint =>
      'Kontrollerat fritt ned till angivet djup';

  @override
  String get chartLegend_unsurveyed => 'Ej sjömätt';

  @override
  String get chartLegend_unsurveyedHint => 'Inga djup uppmätta';

  @override
  String get chartLegend_weed => 'Kelp eller tång';

  @override
  String get chartLegend_restricted => 'Begränsat område';

  @override
  String get chartLegend_restrictedHint =>
      'Begränsat tillträde; strecken pekar inåt';

  @override
  String get chartLegend_regulatedLimit => 'Gräns för reglerat område';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Ankarplats, kabelområde, skjutområde med mera: se etiketten';

  @override
  String get chartLegend_greyLimit =>
      'Dumpningsområde, fiskeområde eller odling';

  @override
  String get chartLegend_anchorage => 'Ankarplats';

  @override
  String get chartLegend_anchorBerth => 'Enskild ankarplats';

  @override
  String get chartLegend_noAnchoring => 'Ankringsförbud';

  @override
  String get chartLegend_caution => 'Varningsområde';

  @override
  String get chartLegend_cautionHint => 'Var extra försiktig här';

  @override
  String get chartLegend_trafficLane => 'Trafikfil';

  @override
  String get chartLegend_trafficLaneHint =>
      'Stora fartyg, en riktning: korsa i rät vinkel';

  @override
  String get chartLegend_separationZone => 'Separationszon';

  @override
  String get chartLegend_separationZoneHint =>
      'Mellan trafikfiler: håll dig utanför';

  @override
  String get chartLegend_precautionary => 'Försiktighetsområde';

  @override
  String get chartLegend_precautionaryHint => 'Fartyg möts: var försiktig';

  @override
  String get chartLegend_fairway => 'Farled';

  @override
  String get chartLegend_fairwayHint => 'En huvudfarled';

  @override
  String get chartLegend_track => 'Rekommenderad kurslinje';

  @override
  String get chartLegend_ferry => 'Färjeled';

  @override
  String get chartLegend_leadingLine => 'Enslinje';

  @override
  String get chartLegend_leadingLineHint =>
      'Håll de två märkena i linje för att stanna i farleden';

  @override
  String get chartLegend_cable => 'Sjökabel';

  @override
  String get chartLegend_cableHint => 'Ankra inte';

  @override
  String get chartLegend_pipeline => 'Undervattensledning';

  @override
  String get chartLegend_pipelineHint => 'Ankra inte';

  @override
  String get chartLegend_overhead => 'Luftledning';

  @override
  String get chartLegend_overheadHint => 'Den fria höjden anges som VC';

  @override
  String get chartLegend_tower => 'Torn';

  @override
  String get chartLegend_windTurbine => 'Vindkraftverk';

  @override
  String get chartLegend_chimney => 'Skorsten';

  @override
  String get chartLegend_mast => 'Mast eller antenn';

  @override
  String get chartLegend_church => 'Kyrka eller tornspira';

  @override
  String get chartLegend_flagstaff => 'Flaggstång';

  @override
  String get chartLegend_dome => 'Kupol';

  @override
  String get chartLegend_landmark => 'Annat landmärke';

  @override
  String get chartLegend_abbrAnch => 'Ankarplats';

  @override
  String get chartLegend_abbrWk => 'Vrak';

  @override
  String get chartLegend_abbrBr => 'Bränningar';

  @override
  String get chartLegend_abbrWd => 'Tång';

  @override
  String get chartLegend_abbrVar => 'Missvisning';

  @override
  String get chartLegend_abbrVc => 'Fri höjd under en bro eller ledning';

  @override
  String get chartLegend_abbrTr => 'Torn';

  @override
  String get chartLegend_abbrCh => 'Kyrka';

  @override
  String get chartLegend_abbrChy => 'Skorsten';

  @override
  String get chartLegend_abbrFs => 'Flaggstång';

  @override
  String get chartLegend_abbrTk => 'Tank';

  @override
  String get chartLegend_abbrRBn => 'Radiofyr';

  @override
  String get chartLegend_abbrCg => 'Kustbevakningsstation';

  @override
  String get chartLegend_abbrRacon => 'Radarfyr: syns på radarn';

  @override
  String get chartLegend_abbrFog =>
      'Mistsignal: mistlur, klocka, gong, vissla eller siren';

  @override
  String get chartLegend_abbrVAis => 'Virtuellt märke: visas bara via AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from till $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Djupare än $depth';
  }

  @override
  String get parkLegend_title => 'Park- och ledsymboler';

  @override
  String get parkLegend_campsite => 'Campingplats';

  @override
  String get parkLegend_picnicSite => 'Picknickplats';

  @override
  String get parkLegend_shelter => 'Vindskydd';

  @override
  String get parkLegend_toilets => 'Toaletter';

  @override
  String get parkLegend_drinkingWater => 'Dricksvatten';

  @override
  String get parkLegend_parking => 'Parkering';

  @override
  String get parkLegend_viewpoint => 'Utsiktsplats';

  @override
  String get parkLegend_attraction => 'Sevärdhet';

  @override
  String get parkLegend_gate => 'Grind';

  @override
  String get parkLegend_telephone => 'Telefon';

  @override
  String get parkLegend_information => 'Informationstavla';

  @override
  String get parkLegend_guidepost => 'Vägvisare';

  @override
  String get roadLegend_title => 'Vägar, leder och linjer';

  @override
  String get roadLegend_freeway => 'Motorväg';

  @override
  String get roadLegend_majorRoad => 'Huvudväg';

  @override
  String get roadLegend_road => 'Väg';

  @override
  String get roadLegend_track => 'Grusväg eller traktorväg';

  @override
  String get roadLegend_trail => 'Led';

  @override
  String get roadLegend_walkway => 'Gångväg eller cykelväg';

  @override
  String get roadLegend_interstate => 'Interstate';

  @override
  String get roadLegend_usRoute => 'US Highway';

  @override
  String get roadLegend_stateRoute => 'Delstatsväg';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Järnväg';

  @override
  String get roadLegend_stream => 'Flod eller bäck';

  @override
  String get roadLegend_contour => 'Höjdkurva';

  @override
  String get roadLegend_park => 'Parkgräns';

  @override
  String get roadLegend_wilderness => 'Vildmarksområde eller nationalskog';

  @override
  String get roadLegend_boundary => 'Delstats- eller länsgräns';

  @override
  String get dialog_noticeExpires => 'Gäller till';

  @override
  String get dialog_noticeNoExpiry => 'Tills vidare';

  @override
  String get dialog_noticeExpiryRequired => 'Välj ett datum (krävs i ett rum)';

  @override
  String get dialog_noticeExpiryTime => 'Tid';

  @override
  String get dialog_noticeEndOfDay => 'Dagens slut';

  @override
  String structured_until(String when) {
    return 'Gäller till $when';
  }

  @override
  String get structured_expired => 'Har gått ut';

  @override
  String get structured_announcement => 'Meddelande';

  @override
  String structured_locationOf(String name) {
    return 'Plats från $name';
  }

  @override
  String get reaction_searchHint => 'Sök emoji';

  @override
  String get reaction_noResults => 'Ingen emoji hittades';

  @override
  String get share_qrAndLink => 'Dela QR-kod och länk';

  @override
  String get share_roomTitle => 'Dela rum';

  @override
  String get share_contactTitle => 'Dela kontakt';

  @override
  String get share_roomInstructions =>
      'Skanna för att lägga till det här rummet. Du behöver rumslösenordet för att logga in.';

  @override
  String get share_contactInstructions =>
      'Skanna för att lägga till den här kontakten.';

  @override
  String get clearChat_body =>
      'Radera meddelanden i chatten från den här enheten. Nya meddelanden fortsätter att komma hit.';

  @override
  String get clearChat_olderThanDay => 'Äldre än 1 dag';

  @override
  String get clearChat_olderThanWeek => 'Äldre än 1 vecka';

  @override
  String get clearChat_olderThanMonth => 'Äldre än 1 månad';

  @override
  String get clearChat_everything => 'Alla meddelanden';

  @override
  String get chats_markAllRead => 'Markera alla som lästa';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Markera $count chattar som lästa?',
      one: 'Markera 1 chatt som läst?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Markera';

  @override
  String get chats_nothingUnread => 'Inga olästa meddelanden';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Markera de $count visade chattarna som lästa?',
      one: 'Markera den 1 visade chatten som läst?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Alla';

  @override
  String get chats_filterUnread => 'Olästa';

  @override
  String get chats_filterChannels => 'Kanaler';

  @override
  String get chats_filterPeople => 'Personer';

  @override
  String get chats_filterRooms => 'Rum';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Inga kanaler',
      'people': 'Inga chattar med personer',
      'rooms': 'Inga rum',
      'other': 'Inga chattar',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Inga olästa kanaler',
      'people': 'Inga olästa chattar med personer',
      'rooms': 'Inga olästa rum',
      'other': 'Inga olästa chattar',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Visa alla';

  @override
  String get chats_draft => 'Utkast';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Tystad';

  @override
  String get chats_pin => 'Fäst';

  @override
  String get chats_unpin => 'Lossa';

  @override
  String get chats_pinned => 'Fäst';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Du kan fästa upp till $count chattar',
      one: 'Du kan fästa 1 chatt',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Ändra ikon';

  @override
  String get chatIcon_onlyHere => 'Bara på den här telefonen';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Ikoner';

  @override
  String get chatIcon_photo => 'Foto';

  @override
  String get chatIcon_moreEmoji => 'Fler emoji';

  @override
  String get chatIcon_pickEmoji => 'Välj en emoji';

  @override
  String get chatIcon_choosePhoto => 'Välj foto';

  @override
  String get chatIcon_takePhoto => 'Ta foto';

  @override
  String get chatIcon_remove => 'Ta bort ikon';

  @override
  String get chatIcon_cropTitle => 'Flytta och skala';

  @override
  String get chatIcon_usePhoto => 'Använd foto';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Radiomast';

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
  String get chatIconName_alert => 'Varning';

  @override
  String get chatIconName_medical => 'Sjukvård';

  @override
  String get chatIconName_fire => 'Brand';

  @override
  String get chatIconName_quake => 'Jordbävning';

  @override
  String get chatIconName_power => 'Ström';

  @override
  String get chatIconName_weather => 'Väder';

  @override
  String get chatIconName_sun => 'Sol';

  @override
  String get chatIconName_snow => 'Snö';

  @override
  String get chatIconName_mountain => 'Berg';

  @override
  String get chatIconName_forest => 'Skog';

  @override
  String get chatIconName_water => 'Vatten';

  @override
  String get chatIconName_map => 'Karta';

  @override
  String get chatIconName_flag => 'Flagga';

  @override
  String get chatIconName_camp => 'Läger';

  @override
  String get chatIconName_waves => 'Vågor';

  @override
  String get chatIconName_sailing => 'Segling';

  @override
  String get chatIconName_anchor => 'Ankare';

  @override
  String get chatIconName_hike => 'Vandring';

  @override
  String get chatIconName_vehicle => 'Fordon';

  @override
  String get chatIconName_motorcycle => 'Motorcykel';

  @override
  String get chatIconName_bicycle => 'Cykel';

  @override
  String get chatIconName_boat => 'Båt';

  @override
  String get chatIconName_aircraft => 'Flygplan';

  @override
  String get chatIconName_city => 'Stad';

  @override
  String get chatIconName_home => 'Hem';

  @override
  String get chatIconName_group => 'Grupp';

  @override
  String get chatIconName_family => 'Familj';

  @override
  String get chatIconName_heart => 'Hjärta';

  @override
  String get chatIconName_star => 'Stjärna';

  @override
  String get chatIconName_chat => 'Chatt';

  @override
  String get chatIconName_news => 'Nyheter';

  @override
  String get chatIconName_event => 'Evenemang';

  @override
  String get chatIconName_fun => 'Skoj';

  @override
  String get chatIconName_book => 'Bok';

  @override
  String get chatIconName_code => 'Kod';

  @override
  String get contact_teleBlockedTitle => 'Blockerat av din radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Din radios integritetsinställningar delar detta med ingen, så $name får det inte. Ändra dem så att kontakterna du tillåter får det?';
  }

  @override
  String get contact_teleNotNow => 'Inte nu';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Din radio delar detta med ingen ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Din radio delar detta med alla ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Kan hämta din plats';

  @override
  String get pathfinder_meshTitle => 'Ett annat nät?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'De flesta repeatrar som hörts sedan anslutningen finns på Pathfinder-kartan ”$other”, inte ”$graph”. Byta till den?';
  }

  @override
  String get pathfinder_meshSwitch => 'Byt';

  @override
  String get pathfinder_meshKeep => 'Behåll den här';

  @override
  String get pathfinder_graphNameTitle => 'Namn på den nya kartan';

  @override
  String get pathfinder_graphNameHint => 'Till exempel Washington';

  @override
  String get pathfinder_graphCreate => 'Skapa';

  @override
  String get route_pathPaved => 'Asfalt';

  @override
  String get route_pathDirt => 'Grus';

  @override
  String get route_pathHiking => 'Till fots';

  @override
  String route_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours tim $minutes min';
  }

  @override
  String route_to(String destination) {
    return 'Till $destination';
  }

  @override
  String get route_clear => 'Rensa färdväg';

  @override
  String get route_finding => 'Söker färdväg…';

  @override
  String get route_none => 'Ingen färdväg hittades';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Färdvägen slutar $distance före $destination, där asfalten tar slut.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Färdvägen slutar $distance före $destination, där vägen tar slut.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Färdvägen slutar $distance före $destination, där lederna tar slut.';
  }

  @override
  String get route_directions => 'Vägbeskrivning';

  @override
  String get route_here => 'Färdväg hit';

  @override
  String route_destinationNow(String destination) {
    return 'Nuvarande mål: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Nuvarande startpunkt: $start';
  }

  @override
  String get route_startNowYou => 'Nuvarande startpunkt: din position';

  @override
  String route_from(String start) {
    return 'Från $start';
  }

  @override
  String get route_fromYou => 'Från din position';

  @override
  String get route_useMyPosition => 'Använd min position';

  @override
  String get route_noHeights => 'Inga höjddata för det här området.';

  @override
  String get route_noHeightsHiking =>
      'Inga höjddata för det här området, så tiden tar inte hänsyn till stigningar.';

  @override
  String get route_options => 'Färdvägsalternativ';

  @override
  String get route_optionsReset => 'Återställ';

  @override
  String get route_prefer => 'Prioritera';

  @override
  String get route_dirtFastest => 'Snabbast';

  @override
  String get route_dirtBalanced => 'Balanserat';

  @override
  String get route_dirtDirect => 'Mest direkt';

  @override
  String get route_dirtFastestHelp => 'Grusvägar bara där de är snabbare.';

  @override
  String get route_dirtBalancedHelp =>
      'En grusväg när den kortar sträckan rejält.';

  @override
  String get route_dirtDirectHelp =>
      'Den kortaste vägen, hur långsamma grusvägarna än är.';

  @override
  String get route_avoid => 'Undvik';

  @override
  String get route_avoidHighways => 'Motorvägar';

  @override
  String get route_avoidTolls => 'Vägtullar';

  @override
  String get route_avoidFerries => 'Färjor';

  @override
  String get route_hardestTrail => 'Svåraste led';

  @override
  String get route_trailT1 => 'T1 Vandring';

  @override
  String get route_trailT2 => 'T2 Bergsvandring';

  @override
  String get route_trailT3 => 'T3 Krävande bergsvandring';

  @override
  String get route_trailT4 => 'T4 Alpin vandring';

  @override
  String get route_trailT5 => 'T5 Krävande alpin vandring';

  @override
  String get route_trailT6 => 'T6 Svår alpin vandring';

  @override
  String get route_climbs => 'Stigningar';

  @override
  String get route_climbsAvoid => 'Undvik';

  @override
  String get route_climbsSome => 'Måttligt';

  @override
  String get route_climbsAny => 'Obegränsat';

  @override
  String get route_pace => 'Tempo';

  @override
  String get route_paceSlow => 'Långsamt';

  @override
  String get route_paceNormal => 'Normalt';

  @override
  String get route_paceFast => 'Snabbt';

  @override
  String get place_nrhp => 'National Register of Historic Places';

  @override
  String get place_textCredit => 'Text från Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Läs på Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Sök platser, adresser eller koordinater';

  @override
  String get search_noPlaces =>
      'Ladda ner Intressanta platser för att söka platser. Koordinater fungerar ändå.';

  @override
  String get search_noResults => 'Inga träffar';

  @override
  String search_near(String name) {
    return 'nära $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Decimalgrader';

  @override
  String get coordFormat_degreesMinutes => 'Grader och minuter';

  @override
  String get coordFormat_dms => 'Grader, minuter, sekunder';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Maidenhead-lokator';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Topp';

  @override
  String get poiKind_volcano => 'Vulkan';

  @override
  String get poiKind_saddle => 'Bergsadel';

  @override
  String get poiKind_pass => 'Bergspass';

  @override
  String get poiKind_spring => 'Källa';

  @override
  String get poiKind_hotSpring => 'Varm källa';

  @override
  String get poiKind_waterfall => 'Vattenfall';

  @override
  String get poiKind_cave => 'Grotta';

  @override
  String get poiKind_arch => 'Klippbåge';

  @override
  String get poiKind_glacier => 'Glaciär';

  @override
  String get poiKind_rock => 'Klippa';

  @override
  String get poiKind_cliff => 'Stup';

  @override
  String get poiKind_beach => 'Strand';

  @override
  String get poiKind_trailhead => 'Ledstart';

  @override
  String get poiKind_campground => 'Campingplats';

  @override
  String get poiKind_picnicSite => 'Picknickplats';

  @override
  String get poiKind_hut => 'Stuga';

  @override
  String get poiKind_shelter => 'Vindskydd';

  @override
  String get poiKind_drinkingWater => 'Dricksvatten';

  @override
  String get poiCaveat_spring => 'Kan vara torr eller osäker';

  @override
  String get poiCaveat_drinkingWater => 'Kan vara avstängd';

  @override
  String get poiKind_toilets => 'Toaletter';

  @override
  String get poiKind_viewpoint => 'Utsiktsplats';

  @override
  String get poiKind_attraction => 'Sevärdhet';

  @override
  String get poiKind_observatory => 'Observatorium';

  @override
  String get poiKind_zoo => 'Djurpark';

  @override
  String get poiKind_themePark => 'Nöjespark';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Gruva';

  @override
  String get poiKind_mineShaft => 'Gruvschakt';

  @override
  String get poiKind_adit => 'Gruvgång';

  @override
  String get poiKind_ghostTown => 'Spökstad';

  @override
  String get poiKind_ruins => 'Ruin';

  @override
  String get poiKind_monument => 'Monument';

  @override
  String get poiKind_memorial => 'Minnesmärke';

  @override
  String get poiKind_fort => 'Fästning';

  @override
  String get poiKind_historic => 'Historisk plats';

  @override
  String get poiKind_rangerStation => 'Rangerstation';

  @override
  String get poiKind_visitorCenter => 'Besökscenter';

  @override
  String get poiKind_hospital => 'Sjukhus';

  @override
  String get poiKind_police => 'Polis';

  @override
  String get poiKind_fireStation => 'Brandstation';

  @override
  String get poiKind_emergencyPhone => 'Nödtelefon';

  @override
  String get poiKind_fuel => 'Bensinstation';

  @override
  String get poiKind_restArea => 'Rastplats';

  @override
  String get poiKind_travelCenter => 'Serviceområde';

  @override
  String get poiKind_museum => 'Museum';

  @override
  String get poiKind_city => 'Stad';

  @override
  String get poiKind_town => 'Ort';

  @override
  String get poiKind_locality => 'Område';

  @override
  String get poiKind_lake => 'Sjö';

  @override
  String get poiKind_river => 'Vattendrag';

  @override
  String get poiKind_valley => 'Dal';

  @override
  String get poiKind_range => 'Bergskedja';

  @override
  String get poiKind_trail => 'Led';

  @override
  String get poiKind_dirtRoad => 'Grusväg';

  @override
  String get poiKind_road => 'Väg';

  @override
  String get poiKind_address => 'Adress';

  @override
  String get poiKind_place => 'Plats';

  @override
  String get offlineMaps_kindRouting => 'Färdvägsplanering';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Färdvägar på leder, grusvägar och asfalterade vägar';

  @override
  String get offlineMaps_kindPoi => 'Intressanta platser';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Sökbara platser, med text från Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Adresser';

  @override
  String get offlineMaps_kindAddressesDetail => 'Sökbara gatuadresser';

  @override
  String get offlineMaps_useDrive => 'Använd en lagringsenhet';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Kartor från lagringsenheten $name, från $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Tillbaka till internet';

  @override
  String get offlineMaps_keepOpen =>
      'Installerar från lagringsenheten. Håll MeshTrax öppet.';

  @override
  String get offlineMaps_driveRemoved =>
      'Lagringsenheten togs bort. Kartor från internet visas igen.';

  @override
  String get offlineMaps_readingDrive => 'Läser lagringsenheten…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Där finns inga MeshTrax-kartor. Välj mappen MeshTrax-maps på lagringsenheten.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Det gick inte att läsa lagringsenheten: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      'Sluta installera från lagringsenheten?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Det som redan är installerat stannar på den här enheten.';

  @override
  String get offlineMaps_stopDrive => 'Stoppa';

  @override
  String get offlineMaps_keepInstalling => 'Fortsätt installera';

  @override
  String offlineMaps_install(String size) {
    return 'Installera $size';
  }

  @override
  String get offlineMaps_installTotal => 'Installera';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Den här enheten har nyare färdvägsdata än lagringsenheten.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Färdvägsdata på lagringsenheten täcker inte alla regioner på den här enheten.';

  @override
  String get offlineMaps_kindWaterRouting => 'Färdvägsplanering på vattnet';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Färdvägar på vattnet';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Färdvägar på vattnet. Sjökortet följer med.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Färdvägar på vattnet. Sjökortet uppdateras också.';

  @override
  String get offlineMaps_waterRoutingRebuilding => 'Byggs om för nya sjökort';

  @override
  String get map_search => 'Sök';

  @override
  String get map_fullScreen => 'Helskärm';

  @override
  String get map_leaveFullScreen => 'Lämna helskärm';

  @override
  String get map_fullScreenHintBack =>
      'Tryck på Tillbaka eller samma knapp för att lämna helskärm.';

  @override
  String get map_fullScreenHintTap =>
      'Tryck på samma knapp för att lämna helskärm.';

  @override
  String get map_fullScreenHintKey =>
      'Tryck på Esc eller klicka på samma knapp för att lämna helskärm.';

  @override
  String get route_fromHere => 'Färdväg härifrån';

  @override
  String get route_startSet => 'Startpunkten är vald. Välj nu vart du ska.';

  @override
  String get route_noStart =>
      'Ingen startpunkt. Tryck länge på kartan och välj Färdväg härifrån.';

  @override
  String get route_noData =>
      'Ladda ner Färdvägsplanering för den här regionen i Offlinekartor.';

  @override
  String get route_pin => 'Utplacerad nål';

  @override
  String get water_yourBoat => 'Din båt';

  @override
  String get water_yourBoatIntro =>
      'Varje färd på vattnet följer dessa. Ändra dem senare i Färdvägsalternativ.';

  @override
  String water_boatDraft(String draft, String keel) {
    return '$draft djupgående + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance från land';
  }

  @override
  String water_boatMast(String height) {
    return '$height mast';
  }

  @override
  String get water_classRestricted => 'Begränsat område';

  @override
  String get water_classCaution => 'Varningsområde';

  @override
  String get water_classMilitary => 'Militärt område';

  @override
  String get water_classAnchorage => 'Ankarplats';

  @override
  String get water_classDumping => 'Dumpningsområde';

  @override
  String get water_classTrafficLane => 'Trafikfil';

  @override
  String get water_classSeparation => 'Separationszon';

  @override
  String get water_classPrecautionary => 'Försiktighetsområde';

  @override
  String get water_classInshoreTraffic => 'Kusttrafikzon';

  @override
  String get water_classMarineFarm => 'Vattenbruk';

  @override
  String get water_classBridge => 'Bro';

  @override
  String get water_classCable => 'Luftledning';

  @override
  String get water_classPipe => 'Rörbro';

  @override
  String get water_classConveyor => 'Transportband';

  @override
  String get water_classGate => 'Port';

  @override
  String get water_movedLand =>
      'punkten ligger på land eller utanför sjökorten';

  @override
  String get water_movedShallow => 'det är för grunt där';

  @override
  String get water_movedHazard =>
      'den ligger nära en fara som ligger för grunt för båten';

  @override
  String get water_movedNoEntry => 'där är tillträde förbjudet';

  @override
  String get water_movedMast => 'något där är lägre än masten';

  @override
  String water_startMoved(String distance, String why) {
    return 'Börjar $distance från den valda punkten: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Slutar $distance från den valda punkten: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Färdvägen slutar $distance före $destination: enligt sjökortet $band djupt. Båtar med upp till $draft djupgående kommer igenom.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Färdvägen slutar $distance före $destination: enligt sjökortet $band djupt, för grunt för att komma igenom.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Färdvägen slutar $distance före $destination: masten kommer inte under $objects.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Färdvägen slutar $distance före $destination: inget kartlagt vatten förbinder dem.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Färdvägen slutar $distance före $destination: för lång för en färdväg. Planera den i etapper.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Minsta djup: enligt sjökortet $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Lägsta fria höjd $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Lägsta fria höjd $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Grundare än $depth';
  }

  @override
  String get water_poorSurvey => 'Dåligt sjömätt';

  @override
  String get water_needsOpening => 'måste öppnas';

  @override
  String get water_magneticModelOld =>
      'Bäringar från en magnetisk modell som gäller till 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'Närmare land än $distance';
  }

  @override
  String get water_onTheWay => 'På vägen';

  @override
  String water_stretch(String length, String from) {
    return '$length, från $from på färdvägen';
  }

  @override
  String get water_speed => 'Fart';

  @override
  String get water_draft => 'Djupgående';

  @override
  String get water_underKeel => 'Vatten under kölen';

  @override
  String get water_preferDepth => 'Önskat djup';

  @override
  String get water_none => 'Ingen';

  @override
  String get water_mastHeight => 'Masthöjd';

  @override
  String get water_offLand => 'Avstånd från land';

  @override
  String get water_avoidLanes => 'Trafikfiler';

  @override
  String get water_avoidSecurity => 'Säkerhetszoner';

  @override
  String get water_avoidOpening => 'Öppningsbara broar';

  @override
  String get water_notForNavigation => 'Inte för navigering';

  @override
  String get water_noData =>
      'Ladda ner Färdvägsplanering på vattnet för det här sjökortsområdet i Offlinekartor.';

  @override
  String water_routingMissing(String area) {
    return 'Färdvägsplanering på vattnet för $area finns inte på den här telefonen.';
  }

  @override
  String get route_onLand => 'Färdväg på land';

  @override
  String get route_onWater => 'Färdväg på vattnet';

  @override
  String get water_noTiles => 'Ingen färdvägsplanering på vattnet här';

  @override
  String get water_mixedBuilds =>
      'Uppdatera Färdvägsplanering på vattnet i Offlinekartor: områdena kommer från olika versioner.';

  @override
  String get water_noWater => 'Inget vatten här som båten kan använda';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Under $count spann utan fri höjd i sjökortet',
      one: 'Under 1 spann utan fri höjd i sjökortet',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Koordinatformat';

  @override
  String get map_copyPosition => 'Kopiera position';

  @override
  String get sheet_copyKey => 'Kopiera nyckel';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Skyddat område';

  @override
  String get common_more => 'Visa mer';

  @override
  String get common_less => 'Visa mindre';

  @override
  String get locationSharing_noPosition =>
      'Din radio har ingen plats än, så ingen kan se den';

  @override
  String get locationSharing_adverts => 'Plats i annonseringar';

  @override
  String get dialog_positionHint => 'Klistra in koordinater eller en kartlänk';

  @override
  String get dialog_positionUnreadable => 'Kan inte läsa en position här';

  @override
  String get locationSharing_share => 'Dela min plats';

  @override
  String get chats_advertise => 'Annonsera';

  @override
  String get tray_drawing => 'Teckning';

  @override
  String get drawing_tabDraw => 'Rita';

  @override
  String get drawing_tabPaste => 'Klistra in';

  @override
  String get drawing_toolPen => 'Penna';

  @override
  String get drawing_toolLine => 'Linje';

  @override
  String get drawing_toolRect => 'Rektangel';

  @override
  String get drawing_toolCircle => 'Cirkel';

  @override
  String get drawing_toolEllipse => 'Ellips';

  @override
  String get drawing_toolArrow => 'Pil';

  @override
  String get drawing_undo => 'Ångra';

  @override
  String get drawing_caption => 'Bildtext';

  @override
  String get drawing_captionHint => 'Valfritt, visas under bilden';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max byte';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punkter',
      one: '1 punkt',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Alla punkter du ritat behålls.';

  @override
  String drawing_simplified(String percent) {
    return 'Förenklad: linjerna avviker högst $percent% av teckningens storlek.';
  }

  @override
  String get drawing_tooDetailed =>
      'För detaljerad för ett meddelande, även efter förenkling. Ångra ett streck eller använd former, som tar mycket mindre plats.';

  @override
  String get drawing_empty => 'Rita med fingret eller välj en form.';

  @override
  String get drawing_pasteHint =>
      'Klistra in en SVG-fil eller path-data, t.ex. M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Använd SVG:n';

  @override
  String get drawing_pasteNote =>
      'Färger och fyllningar följer inte med: bilden skickas som linjer i mottagarens pennfärg.';

  @override
  String get drawing_pasteEmpty => 'Klistra in SVG eller path-data först.';

  @override
  String get drawing_pasteTooBig =>
      'Det är för stort eller för detaljerat för att läsas in. Klistra in en mindre SVG.';

  @override
  String get drawing_pasteUnreadable => 'Det är ingen SVG som appen kan läsa.';

  @override
  String get drawing_pasteNothing => 'SVG:n innehåller inget synligt att rita.';

  @override
  String get drawing_copySvg => 'Kopiera SVG';

  @override
  String get appSettings_drawings => 'Teckningar';

  @override
  String get appSettings_drawingsSubtitle =>
      'Bilder skickade som SVG och hur de ser ut här';

  @override
  String get drawingSettings_show => 'Visa teckningar';

  @override
  String get drawingSettings_showSubtitle => 'Av visar SVG-koden i stället';

  @override
  String get drawingSettings_penColor => 'Pennfärg';

  @override
  String get drawingSettings_colorCode => 'Färgkod';

  @override
  String get drawingSettings_lineWidth => 'Linjebredd';

  @override
  String get drawingSettings_glow => 'Glöd';

  @override
  String get drawingSettings_scanlines => 'Avsökningslinjer';

  @override
  String get drawing_toolRoute => 'Färdväg';

  @override
  String get drawing_toolX => 'Kryss';

  @override
  String get drawing_routeHint =>
      'Tryck för att lägga till punkter. Tryck på den sista igen för att avsluta.';

  @override
  String get drawing_mapNone => 'Ingen';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Rita här';

  @override
  String get drawing_moveMap => 'Flytta kartan';

  @override
  String get drawing_mapHint =>
      'Panorera och zooma till platsen och tryck sedan på Rita här.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance i bredd';
  }

  @override
  String get drawing_mapNotDownloaded => 'Det här området är inte nedladdat';

  @override
  String get listFilter_hopsAway => 'Antal hopp';

  @override
  String get listFilter_lastHeard => 'Senast hörd';

  @override
  String get listFilter_heardAnyTime => 'När som helst';

  @override
  String get listFilter_heardHour => 'Sista timmen';

  @override
  String get listFilter_heardTwoDays => 'Senaste 48 timmarna';

  @override
  String get listFilter_heardWeek => 'Senaste 7 dagarna';

  @override
  String settings_radioFirmware(String version) {
    return 'Radions firmware $version';
  }

  @override
  String get settings_locationTapMap =>
      'Tryck på kartan för att ange positionen, eller skriv in siffrorna.';

  @override
  String get settings_locationGpsNote =>
      'Med GPS på ersätter radion den här positionen så snart dess GPS har en fix.';

  @override
  String get settings_gpsSleep => 'GPS-viloläge';

  @override
  String get settings_gpsSleepAlwaysOn => 'Alltid på';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vaknar var $count:e minut',
      one: 'Vaknar varje minut',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vaknar var $count:e timme',
      one: 'Vaknar varje timme',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Sparar ström. Positionen kan vara så gammal.';

  @override
  String get settings_gpsSleepFailed => 'Radion ändrade inte GPS-viloläget';

  @override
  String get settings_gpsSleepTrax => 'TRAX håller den på tills du lämnar';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hopp',
      one: '1 hopp',
      zero: 'Direkt',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Siktlinje';

  @override
  String get los_reachFromMe => 'Radioräckvidd från mig';

  @override
  String get los_lineFromMe => 'Siktlinje från mig';

  @override
  String get los_reachFromHere => 'Radioräckvidd härifrån';

  @override
  String los_reachFrom(String name) {
    return 'Radioräckvidd från $name';
  }

  @override
  String get los_reach => 'Radioräckvidd';

  @override
  String get los_clear => 'Fritt';

  @override
  String get los_marginal => 'Knappt';

  @override
  String get los_blocked => 'Blockerat';

  @override
  String get los_cantTell => 'Oklart';

  @override
  String get los_checking => 'Kontrollerar…';

  @override
  String get los_failed => 'Siktlinjen kunde inte beräknas här.';

  @override
  String get los_pickTarget => 'Tryck på en person eller en plats på kartan.';

  @override
  String get los_noPosition =>
      'Din position är inte känd än. Tryck på kartan för att börja där.';

  @override
  String get los_nothingInWay => 'Inget i vägen.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Marken $distance från dig ligger $height över linjen.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Marken $distance från starten ligger $height över linjen.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Marken $distance från dig kommer inom $height från linjen.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Marken $distance från starten kommer inom $height från linjen.';
  }

  @override
  String get los_higherHelps => 'Högre mark eller en högre antenn hjälper.';

  @override
  String los_noContours(String length) {
    return 'Inga höjdkurvor för $length av den här linjen.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Inga höjdkurvor för $length av den här linjen ($regions).';
  }

  @override
  String get los_noContoursArea =>
      'Inga höjdkurvor för en del av det här området.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Inga höjdkurvor för en del av det här området ($regions).';
  }

  @override
  String get los_noHeightData => 'Inga höjddata för det här området än.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Ladda ner höjdkurvor för $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Ladda ner höjdkurvor här före resan (kräver internet).';

  @override
  String get los_spotBelowLowest => 'Under havsnivån: höjd okänd.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name är under havsnivån: höjd okänd.';
  }

  @override
  String get los_youBelowLowest =>
      'Du är under havsnivån: höjd okänd. Med GPS på används radions höjd.';

  @override
  String get los_noLinesNear =>
      'Inga höjdkurvor nära den här änden: höjd okänd.';

  @override
  String get los_from => 'Från';

  @override
  String get los_to => 'Till';

  @override
  String get los_thisRadio => 'Den här radion';

  @override
  String get los_me => 'Jag';

  @override
  String los_meAgo(String age) {
    return 'Jag, $age';
  }

  @override
  String get los_meByHand => 'Jag, position angiven för hand';

  @override
  String get los_meNotYetGps => 'Jag, positionen inte uppdaterad av GPS än';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antenn';

  @override
  String get los_handHeld => 'Handburen';

  @override
  String get los_vehicle => 'Fordon';

  @override
  String get los_raised => 'Upphöjd';

  @override
  String get los_raisedTitle => 'Upphöjd antenn';

  @override
  String get los_raisedLabel => 'Höjd över marken';

  @override
  String get los_terrainOnly => 'Bara terrängen, från dina höjdkurvor.';

  @override
  String los_credits(String credits) {
    return 'Höjder: $credits';
  }

  @override
  String get los_aboutTitle => 'Om siktlinje';

  @override
  String get los_helpBody =>
      'Svaret bygger bara på marken, avläst från höjdkurvorna du har laddat ner. Det vet inget om träd, byggnader, människor, kraftledningar eller andra antenner, och en kulle kan vara upp till en höjdkurva högre än det som ritats.\n\n”Fritt” betyder att marken inte är i vägen. Det lovar inte att ett meddelande kommer fram. ”Knappt” betyder att marken kommer nära linjen. ”Blockerat” betyder att marken är i vägen: ett meddelande kan ändå ta sig över en låg ås, men räkna inte med det.\n\nTesta i fält med dina egna radioapparater innan du litar på det.';

  @override
  String los_reachShaded(String distance) {
    return 'Skuggat: marken skymmer inte en handburen radio, upp till $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'En del mark går inte att räkna ut (under havsnivån), så den är inte skuggad.';

  @override
  String get los_reachTapHint =>
      'Tryck på kartan eller ett namn för siktlinjen dit.';

  @override
  String get los_positionGuessed => 'Gissad position';

  @override
  String los_positionGuessedVia(String names) {
    return 'Gissad position, hörd via $names';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Titta längre ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Ingen med position inom $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Höjdkurvor för siktlinje';

  @override
  String get contacts_deleteComesBack =>
      'Din radio sparar den här typen av kontakt själv, så den kommer tillbaka nästa gång den hörs.';

  @override
  String get tray_contact => 'Kontakt';

  @override
  String get shareContact_title => 'Dela en kontakt';

  @override
  String get shareContact_myContact => 'Min kontakt';

  @override
  String get regions_title => 'Regioner';

  @override
  String get regions_settingsSubtitle =>
      'Håll en kanals meddelanden inom ett område';

  @override
  String get regions_intro =>
      'En region håller en kanals meddelanden hos de repeatrar som täcker ett område. En repeater som inte känner regionen skickar inte meddelandet vidare, så använd de namn som repeatrarna i ditt område använder.';

  @override
  String get regions_yourRegions => 'Dina regioner';

  @override
  String get regions_empty =>
      'Inga regioner än. Lägg till namnet som repeatrarna i ditt område använder.';

  @override
  String get regions_add => 'Lägg till region';

  @override
  String get regions_nameLabel => 'Regionens namn';

  @override
  String get regions_nameHelp =>
      'Versaler räknas: SF och sf är två olika regioner.';

  @override
  String get regions_nameBadCharacter =>
      'Mellanslag, punkter, kommatecken och de flesta skiljetecken är inte tillåtna.';

  @override
  String get regions_nameTooLong => 'För långt: högst 30 byte.';

  @override
  String get regions_nameExists => 'Finns redan i din lista.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Används av $count kanaler',
      one: 'Används av 1 kanal',
      zero: 'Ingen kanal använder den',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Ta bort $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanaler använder den här regionen. De får ingen region.',
      one: '1 kanal använder den här regionen. Den får ingen region.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Radions standardregion';

  @override
  String get regions_radioDefaultHelp =>
      'Sparad på radion. Kanaler utan egen region, direktmeddelanden och adverts använder den, oavsett app.';

  @override
  String get regions_none => 'Ingen';

  @override
  String get regions_radioNoAnswer =>
      'Radion tog inte emot ändringen. Försök igen.';

  @override
  String get regions_inQr => 'Region i kanalens QR-koder';

  @override
  String get regions_inQrSubtitle =>
      'På: en kanals QR-kod bär dess region, och en skannad kod sätter regionen den bär.';

  @override
  String get regions_unsupported =>
      'Radions firmware är för gammal för regioner.';

  @override
  String get channelRegion_title => 'Region';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Ingen (radions standard: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Överallt (ingen region)';

  @override
  String get channelRegion_help =>
      'Meddelanden i den här kanalen går bara via repeatrar som känner dess region.';

  @override
  String get channelRegion_manage => 'Hantera regioner';

  @override
  String channelRegion_qrLine(String name) {
    return 'Region: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Vilka regioner den här repeatern skickar vidare';

  @override
  String get repeaterRegions_reading => 'Läser repeaterns regioner…';

  @override
  String get repeaterRegions_tooOld =>
      'Repeaterns firmware är för gammal för att hantera dess regioner här. Den behöver 1.15 eller nyare.';

  @override
  String get repeaterRegions_noAnswer => 'Repeatern svarade inte. Försök igen.';

  @override
  String get repeaterRegions_noRegion => 'Upprepa meddelanden utan region';

  @override
  String get repeaterRegions_noRegionHelp =>
      'De flesta skickar utan region. Avstängt slutar den här repeatern skicka vidare deras meddelanden.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Sluta upprepa meddelanden utan region?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Alla i närheten som inte använder en region upprepas inte längre av den här repeatern.';

  @override
  String get repeaterRegions_turnOff => 'Stäng av';

  @override
  String get repeaterRegions_own => 'Repeaterns egen region';

  @override
  String get repeaterRegions_ownHelp =>
      'Dess adverts använder den, och även dess svar när den inte vet i vilken region en förfrågan kom.';

  @override
  String get repeaterRegions_onRepeater => 'Regioner på den här repeatern';

  @override
  String get repeaterRegions_empty =>
      'Inga regioner än. Ett meddelande med en region upprepas här först när dess region har lagts till.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'Repeaterns lista är lång och svaret klipptes, så regioner kan saknas här.';

  @override
  String get repeaterRegions_repeated => 'Upprepas';

  @override
  String get repeaterRegions_notRepeated => 'Upprepas inte';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Ta bort $name från repeatern?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Repeatern har fortfarande regioner under den här. Ta bort dem först.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Repeatern svarade: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Från dina regioner';

  @override
  String get repeaterRegions_alreadyThere =>
      'Finns redan på den här repeatern.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Ta med regionen $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Bara i närheten (inga repeatrar)';

  @override
  String get channelRegion_nearby => 'Bara i närheten';

  @override
  String get channelRegion_nearbyHelp =>
      'Bara radioapparater inom räckvidd hör det. Skickas en gång, utan nya försök.';

  @override
  String get channelRegion_nearbyTrip =>
      'TRAX-rapporter i den här kanalen skickas inte vidare av andra radioapparater.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regioner: $names och meddelanden utan region';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regioner: bara $names, inte meddelanden utan region';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Inga regioner';

  @override
  String get nearbyRegions_nothing =>
      'Upprepar ingenting: inga regioner och inga meddelanden utan region';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · för $ago sedan';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeatrar i närheten',
      one: '1 repeater i närheten',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Ingen repeater i närheten bär den';

  @override
  String get regions_heardNearby => 'Hörda från repeatrar i närheten';

  @override
  String regions_nearbySpelling(String name) {
    return 'Repeatrar i närheten stavar den $name';
  }

  @override
  String get regions_useSpelling => 'Använd den';

  @override
  String channelPath_regionUnknown(String code) {
    return 'En du inte känner (kod $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Skickat i $region · inget tecken på vem som fick det. Repeatrar som inte känner $region släpper det.';
  }

  @override
  String get myLocation_title => 'Min plats';

  @override
  String get myLocation_onlyYou => 'Bara du';

  @override
  String get myLocation_people => 'Personer du har valt kan fråga';

  @override
  String get myLocation_everyone =>
      'Alla som är sparade på din radio kan fråga';

  @override
  String get myLocation_adverts => 'I dina annonser';

  @override
  String get myLocation_gpsNoFix => 'GPS på, ingen fix än';

  @override
  String get myLocation_radioGps => 'Radions GPS';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Fix för $ago sedan · $position';
  }

  @override
  String get myLocation_noFix => 'Ingen fix än.';

  @override
  String get myLocation_offSaves => 'Av sparar batteri.';

  @override
  String myLocation_lastFix(String time) {
    return 'Senaste fix kl. $time.';
  }

  @override
  String get myLocation_inAdverts => 'I mina annonser';

  @override
  String get myLocation_advertsHint => 'Alla som hör din radio';

  @override
  String get myLocation_advertsInfo =>
      'Dina annonser för med sig din plats till alla som hör dem: GPS-fixen, eller med GPS:en avstängd den senaste fixen eller en inskriven plats. De skickas bara när du skickar en, eller när TRAX gör det.';

  @override
  String get myLocation_peopleWho => 'Vilka som kan fråga';

  @override
  String get myLocation_nobody => 'Ingen';

  @override
  String myLocation_allSaved(int count) {
    return 'Alla som är sparade på din radio ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Välj personer i stället';

  @override
  String get myLocation_batterySensors => 'Batteri och sensorer';

  @override
  String get myLocation_peopleHint =>
      'De kan fråga din radio var den är, och om dess batteri.';

  @override
  String get myLocation_addSomeone => 'Lägg till någon';

  @override
  String myLocation_search(int count) {
    return 'Sök bland $count kontakter';
  }

  @override
  String get myLocation_recent => 'Senaste meddelanden';

  @override
  String get myLocation_canAsk => 'Kan fråga';

  @override
  String get myLocation_gpsFix => 'GPS-fix';

  @override
  String get myLocation_fix3d => '3D-fix';

  @override
  String get myLocation_fix2d => '2D-fix';

  @override
  String get myLocation_fixNow => 'Fix';

  @override
  String get myLocation_noFixNow => 'Ingen fix';

  @override
  String get myLocation_satellitesLabel => 'Satelliter som används';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satelliter',
      one: '1 satellit',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Söker efter fix';

  @override
  String myLocation_searching(String time) {
    return 'Har sökt i $time';
  }

  @override
  String get myLocation_gpsPeriod => 'GPS-intervall';

  @override
  String myLocation_every(String time) {
    return 'Var $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Nästa fix';

  @override
  String myLocation_nextFix(String time) {
    return 'Nästa fix om $time';
  }

  @override
  String get myLocation_gpsSwitch => 'GPS-brytare';

  @override
  String get myLocation_switchedOff => 'Av på radion';

  @override
  String get myLocation_locateNow => 'Hitta position nu';

  @override
  String get myLocation_locateFailed => 'GPS:en vaknade inte';

  @override
  String get iconHelp_title => 'Vad ikonerna betyder';

  @override
  String get iconHelp_tap => 'Tryck på en ikon i listen för att öppna den.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Radions batteri';

  @override
  String get iconHelp_batteryText => 'Tryck för volt.';

  @override
  String get iconHelp_signal => 'Signal';

  @override
  String get iconHelp_signalText =>
      'Hur bra din radio hör den bästa repeatern nära dig. Tryck för listan.';

  @override
  String get iconHelp_repeaters => 'Hörda repeatrar';

  @override
  String get iconHelp_repeatersText =>
      'Hur många · den bästas kod · hur länge sedan';

  @override
  String get iconHelp_traxOff => 'TRAX-läge av';

  @override
  String get iconHelp_traxOn => 'TRAX-läge på';

  @override
  String get iconHelp_traxOnText => 'Din radio är på gruppens frekvens.';

  @override
  String get iconHelp_who => 'Min plats: vem som kan se den';

  @override
  String get iconHelp_people => 'Personer du har valt';

  @override
  String get iconHelp_peopleText => 'De kan fråga din radio var den är.';

  @override
  String get iconHelp_advertsText => 'Alla som hör din radio.';

  @override
  String get iconHelp_gps => 'Min plats: radions GPS';

  @override
  String get iconHelp_filled => 'Ifylld: GPS på';

  @override
  String get iconHelp_outline => 'Kontur: GPS av';

  @override
  String get iconHelp_dashed => 'Streckad: ingen GPS-fix än';

  @override
  String get iconHelp_red => 'Röd: ingen fix, och någon kan se den';

  @override
  String get traxGuide_title => 'Så fungerar TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX delar var alla är enbart via era radioapparater: ingen mobiltäckning, inga repeatrar. Säg att du går först, vänner är bakom dig och fler ansluter i morgon.';

  @override
  String get traxGuide_beforeTitle => 'Innan du ger dig av';

  @override
  String get traxGuide_before =>
      'Skapa en privat kanal för turen. Alla går med i den, lägger till varandra som kontakter och skriver i den en gång.';

  @override
  String get traxGuide_trailheadTitle => 'Vid startpunkten';

  @override
  String get traxGuide_trailhead =>
      'När din radio har en GPS-fix trycker du på kängavtrycket och Byt till TRAX. Din radio flyttar till gruppens frekvens, och de andra får ”Byta du också?”.';

  @override
  String get traxGuide_trailTitle => 'På leden';

  @override
  String get traxGuide_trail =>
      'Varje telefon skickar sin radios plats till turkanalen med en eller två minuters mellanrum, och sitt spår då och då. Knappen med tre personer på kartan listar alla: hur långt bort, åt vilket håll, när de hördes.';

  @override
  String get traxGuide_behindTitle => 'Vänner bakom dig';

  @override
  String get traxGuide_behind =>
      'Varje radio skickar vidare de andras meddelanden, så deras når fram till täten via dig. De ser dig som din ikon på kartan; ett tryck visar ditt spår att följa.';

  @override
  String get traxGuide_quietTitle => 'Någon tyst?';

  @override
  String get traxGuide_quiet =>
      'Deras kort visar när de senast hördes. Fråga deras radio: den svarar av sig själv, även med telefonen avstängd.';

  @override
  String get traxGuide_joinTitle => 'Ansluta nästa dag';

  @override
  String get traxGuide_join =>
      'Lägg till turkanalen. I TRAX-inställningar väljer du den och när turen slutar, och Lång räckvidd om gruppen använder det. Byt sedan. Allas spår från de senaste 2 dagarna kommer in bit för bit.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'Tryck på + och sedan SOS i turens chatt. Gruppen får din plats varannan minut tills du avbryter.';

  @override
  String get traxGuide_endTitle => 'När turen slutar';

  @override
  String get traxGuide_end =>
      'MeshTrax ber dig lämna TRAX. Tills du gör det hör det vanliga meshet dig inte.';

  @override
  String get traxGuide_iconsTitle => 'Ikonerna';

  @override
  String get traxGuide_member => 'En medlem, med ikonen den har valt';

  @override
  String get traxGuide_memberText => 'Din finns i TRAX-inställningar.';

  @override
  String get traxGuide_old => 'Grå: deras GPS-position kan vara gammal';

  @override
  String get traxGuide_you => 'Du';

  @override
  String get traxGuide_yourTrack => 'Ditt spår';

  @override
  String get traxGuide_theirTrack => 'Deras spår, medan deras kort är öppet';

  @override
  String get traxGuide_tripChannel => 'Turkanalen';

  @override
  String get traxGuide_tripChannelText => 'Först i Chattar medan TRAX är på.';

  @override
  String get traxGuide_dontShowAgain => 'Visa inte igen';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importera';

  @override
  String get trex_importing => 'Importerar…';

  @override
  String get trex_empty => 'Inga TREX än';

  @override
  String get trex_emptyHint =>
      'Importera GPX-filer, eller en zip med dem, för att se dem på kartan och följa dem.';

  @override
  String get trex_search => 'Sök TREX';

  @override
  String get trex_sort => 'Sortera';

  @override
  String get trex_sortNearMe => 'Nära mig';

  @override
  String get trex_sortName => 'Namn';

  @override
  String get trex_sortNewest => 'Nyaste';

  @override
  String get trex_sortLength => 'Längd';

  @override
  String trex_importAdded(int count) {
    return '$count TREX har importerats';
  }

  @override
  String trex_importDuplicates(int count) {
    return '$count finns redan i TREX';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton återställda',
      one: '1 foto återställt',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton kunde inte läsas',
      one: '1 foto kunde inte läsas',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer saknade linje',
      one: '1 fil saknade linje',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count filer kunde inte läsas',
      one: '1 fil kunde inte läsas',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Inget att importera';

  @override
  String trex_away(String distance) {
    return '$distance bort';
  }

  @override
  String trex_climbFact(String height) {
    return '$height stigning';
  }

  @override
  String get trex_descent => 'Nedstigning';

  @override
  String trex_atLeast(String value) {
    return 'minst $value';
  }

  @override
  String get trex_noContours =>
      'Inga höjder: inga höjdkurvor är nedladdade här.';

  @override
  String get trex_downloadContours => 'Ladda ner höjdkurvor';

  @override
  String get trex_workingOutHeights => 'Räknar ut höjder…';

  @override
  String get trex_caveat =>
      'MeshTrax känner inte till avstängningar, bortspolade vägar eller vilka vägar som kräver fyrhjulsdrift.';

  @override
  String get trex_waypoints => 'Vägpunkter';

  @override
  String trex_offLine(String distance) {
    return '$distance från TREX:en';
  }

  @override
  String get trex_follow => 'Följ';

  @override
  String get trex_stopFollowing => 'Sluta följa';

  @override
  String get trex_exportGpx => 'Exportera GPX';

  @override
  String get trex_showOnMap => 'Visa på kartan';

  @override
  String get trex_rename => 'Byt namn';

  @override
  String get trex_colour => 'Färg';

  @override
  String get trex_select => 'Välj';

  @override
  String trex_selected(int count) {
    return 'Valda: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Radera $count TREX?',
      one: 'Radera den här TREX:en?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Det går inte att ångra.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foton raderas också. Det går inte att ångra.',
      one: 'Fotot raderas också. Det går inte att ångra.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Inte exporterad';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Följ från slutet';

  @override
  String get trex_turnAround => 'Vänd';

  @override
  String get trex_waitingForPosition =>
      'Väntar på en position från radions GPS. Den behöver fri sikt mot himlen.';

  @override
  String get trex_offWarning => 'Varna vid avvikelse från TREX:en';

  @override
  String trex_offWarningHint(String distance) {
    return 'En ton, vibration och avisering när du varit mer än $distance från den i 30 s';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Tillbaka på $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Ingen karta nedladdad för $distance av den här TREX:en';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Inga höjdkurvor för $distance av den här TREX:en';
  }

  @override
  String get trex_download => 'Ladda ner';

  @override
  String get trex_saveMyTrack => 'Spara mitt spår som TREX';

  @override
  String get trex_saveTrackTitle => 'Spara ditt spår som TREX?';

  @override
  String get trex_saveTrackText =>
      'Linjen bakom dig, att följa igen eller dela. Avbrott i den förblir luckor.';

  @override
  String get trex_sinceTrax => 'Sedan TRAX-läget startade';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'De senaste $hours timmarna',
      one: 'Den senaste timmen',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Allt, de senaste $hours timmarna';
  }

  @override
  String get trex_noTrackYet => 'Inget spår att spara än';

  @override
  String trex_trackName(String when) {
    return 'Spår $when';
  }

  @override
  String get trex_alreadyKept => 'Redan i TREX';

  @override
  String trex_savedAs(String name) {
    return 'Sparad som $name';
  }

  @override
  String get trex_open => 'Öppna';

  @override
  String get trex_fromTrax => 'Från ditt TRAX-spår';

  @override
  String get trex_edit => 'Redigera';

  @override
  String get trex_editTitle => 'Redigera TREX';

  @override
  String get trex_undo => 'Ångra';

  @override
  String get trex_redo => 'Gör om';

  @override
  String get trex_editHint =>
      'Tryck på en punkt för att ändra den, tryck på linjen för att lägga till en, eller tryck länge för att lägga till en vägpunkt.';

  @override
  String get trex_pointHint => 'Tryck på kartan för att flytta punkten.';

  @override
  String get trex_startHere => 'Börja här';

  @override
  String get trex_endHere => 'Sluta här';

  @override
  String get trex_splitHere => 'Dela upp här';

  @override
  String get trex_deletePoint => 'Radera punkt';

  @override
  String get trex_keepTwoPoints => 'En linje behöver två punkter';

  @override
  String trex_splitTitle(String name) {
    return 'Dela upp $name här?';
  }

  @override
  String get trex_splitText =>
      'Delen efter den här punkten blir en egen TREX. Dina ändringar hittills sparas samtidigt och kan inte ångras efteråt.';

  @override
  String get trex_split => 'Dela upp';

  @override
  String trex_splitPartName(String name) {
    return '$name, del 2';
  }

  @override
  String get trex_splitDone => 'Uppdelad i två';

  @override
  String get trex_join => 'Slå ihop med annan TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Lägga till $name i slutet?';
  }

  @override
  String get trex_joinStraight => 'Med en rak sträcka emellan';

  @override
  String get trex_joinGap => 'Med en lucka emellan';

  @override
  String get trex_joinButton => 'Slå ihop';

  @override
  String get trex_waypoint => 'Vägpunkt';

  @override
  String get trex_waypointName => 'Namn';

  @override
  String get trex_waypointNote => 'Anteckning';

  @override
  String get trex_change => 'Ändra';

  @override
  String get trex_move => 'Flytta';

  @override
  String get trex_waypointMoveHint =>
      'Tryck på kartan där vägpunkten ska ligga.';

  @override
  String get trex_leaveTitle => 'Lämna utan att spara?';

  @override
  String trex_leaveText(String name) {
    return 'Dina ändringar i $name går förlorade.';
  }

  @override
  String get trex_keepEditing => 'Fortsätt redigera';

  @override
  String get trex_leave => 'Lämna';

  @override
  String get trex_new => 'Ny TREX';

  @override
  String get trex_newTitle => 'Ny TREX';

  @override
  String get trex_newName => 'Ny TREX';

  @override
  String get trex_nameTitle => 'Namnge TREX:en';

  @override
  String get trex_noRouteHere => 'Ingen väg längs stigar här: en rak sträcka';

  @override
  String get trex_findingWay => 'Söker vägen…';

  @override
  String get trex_buildFirstHint => 'Tryck på kartan där den börjar.';

  @override
  String get trex_buildNextHint => 'Tryck på kartan för nästa stopp.';

  @override
  String get trex_noRoutingData =>
      'Inga färdvägsdata är nedladdade, så sträckorna blir raka.';

  @override
  String trex_offPaths(String distance) {
    return '$distance utanför stigar';
  }

  @override
  String get trex_straight => 'Rak';

  @override
  String get trex_backToStart => 'Tillbaka till start';

  @override
  String get trex_returnSameWay => 'Samma väg tillbaka';

  @override
  String get trex_saveFailed => 'Kunde inte spara TREX. Försök igen.';

  @override
  String trex_redoLastAs(String type) {
    return 'Gör om sista sträckan: $type';
  }

  @override
  String get trex_leaveNewText => 'Den här nya TREX:en går förlorad.';

  @override
  String get trex_saveRoute => 'Spara som TREX';

  @override
  String trex_routeName(String destination) {
    return 'Till $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Med knapparna nedan väljer du hur den tar sig dit.';

  @override
  String get trex_share => 'Dela';

  @override
  String get trex_shareOn => 'Dela i';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Dela $name i $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paket',
      one: '1 paket',
    );
    return '$_temp0, ungefär som ett foto. Alla i kanalen med MeshTrax kan spara TREX:en. Anteckningar och foton stannar på den här telefonen.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel är en hashtagkanal: alla som känner till dess namn kan läsa den här rutten, med start, mål och vägpunkter. Bara MeshTrax visar den, så de flesta där ser den inte, men varje repeater sänder hela rutten igen.';
  }

  @override
  String get trex_noChannel =>
      'TREX skickas i privata kanaler och hashtagkanaler. Lägg till en för att dela.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De sista $count vägpunkterna får inte plats och skickas inte.',
      one: 'Den sista vägpunkten får inte plats och skickas inte.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Anslut en radio för att dela';

  @override
  String get trex_radioTooOld =>
      'Radions firmware är för gammal för att dela en TREX. Den behöver 1.15 eller nyare.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Paket $packet av $packets';
  }

  @override
  String get trex_notSent => 'Inte skickad';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count vägpunkter',
      one: '1 vägpunkt',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Från $name';
  }

  @override
  String get trex_saved => 'Sparad';

  @override
  String get trex_cantRead => 'Den här TREX:en kan inte läsas';

  @override
  String get trex_waitTitle => 'Vänta med att dela';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Vänta $minutes minuter',
      one: 'Vänta en minut',
    );
    return '$_temp0: på MeshCore-frekvenser delar foton och TREX via repeatrar etern.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX från $name: $have av $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance före dig på TREX:en';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance bakom dig på TREX:en';
  }

  @override
  String get trex_withYou => 'Med dig på TREX:en';

  @override
  String get trex_gpsOff => 'Radions GPS är avstängd, så inget förlopp visas';

  @override
  String get trex_notConnectedFollow => 'Anslut din radio för att följa';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radion inte ansluten · senast känd $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Senast känd $time';
  }

  @override
  String trex_toGo(String distance) {
    return '$distance kvar';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance avklarat';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance till $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Den ligger åt $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Utanför TREX:en: $distance från $name. Den ligger åt $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Slutade följa $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Följer $name åt andra hållet';
  }

  @override
  String trex_followingName(String name) {
    return 'Följer $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX är spåren bakom dig. TREX är rutterna framför dig.';

  @override
  String get trexGuide_title => 'Så fungerar TREX';

  @override
  String get trexGuide_lead =>
      'TRAX är spåren bakom folk. TREX är rutterna de följer: en linje på kartan, dess vägpunkter och dess höjder.';

  @override
  String get trexGuide_getTitle => 'Skaffa en TREX';

  @override
  String get trexGuide_get =>
      'Importera GPX-filer eller en zip med dem, spara ditt TRAX-spår, bygg en stopp för stopp med Ny TREX, eller spara en som en vän delat i en chatt.';

  @override
  String get trexGuide_followTitle => 'Följ den';

  @override
  String get trexGuide_follow =>
      'Tryck på en TREX och sedan Följ. Listen över kartan visar hur långt det är kvar och nästa vägpunkt. Följ från slutet för att gå åt andra hållet.';

  @override
  String get trexGuide_offTitle => 'Utanför TREX:en';

  @override
  String trexGuide_off(String distance) {
    return 'Är du mer än $distance från den i 30 s varnar telefonen och säger åt vilket håll den ligger. Det bygger på radions GPS: med GPS av eller en gammal position visar listen det och varnar inte.';
  }

  @override
  String get trexGuide_straightTitle => 'Streckade sträckor';

  @override
  String get trexGuide_straight =>
      'En streckad sträcka går rakt, utanför stigar: över en torr flodfåra, dyner eller öppen mark. Inget säger att du kan ta dig fram där.';

  @override
  String get trexGuide_heightsTitle => 'Höjder';

  @override
  String get trexGuide_shareOn =>
      'Dela skickar en TREX via radion i en privat kanal eller en hashtagkanal, i några få paket, i samma takt som ett foto. I en hashtagkanal kan alla som känner till dess namn läsa rutten.';

  @override
  String get trexGuide_heights =>
      'Stigningen och höjdprofilen kommer från dina nedladdade höjdkurvor, inte från filen, så varje TREX mäts på samma sätt.';

  @override
  String get trexGuide_shareTitle => 'Dela den';

  @override
  String get trexGuide_photosTitle => 'Foton';

  @override
  String get trexGuide_photos =>
      'Tryck på en TREX för att lägga till foton, placerade där de togs. Ett foto du tar i MeshTrax sparas också i telefonens foton. Foton ingår inte i säkerhetskopior: exportera som GPX med foton för att behålla dem med TREX:en.';

  @override
  String get trex_sendAgain => 'Skicka igen';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX från $name kom inte fram helt ($have av $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Dela en TREX';

  @override
  String get trex_openTrex => 'Öppna TREX:en';

  @override
  String trex_waypointAlong(String distance, String name) {
    return 'Efter $distance på $name';
  }

  @override
  String get trex_selectAll => 'Välj alla';

  @override
  String trex_importCouldntRead(String names) {
    return 'Kunde inte läsa $names';
  }

  @override
  String get trex_symbolPlace => 'Plats';

  @override
  String get trex_symbolFlag => 'Flagga';

  @override
  String get trex_symbolCamp => 'Läger';

  @override
  String get trex_symbolWater => 'Vatten';

  @override
  String get trex_symbolLodge => 'Stuga eller hydda';

  @override
  String get trex_symbolMine => 'Gruva';

  @override
  String get trex_symbolInfo => 'Information';

  @override
  String get trex_colourPurple => 'Lila';

  @override
  String get trex_colourPink => 'Rosa';

  @override
  String get trex_colourTeal => 'Blågrön';

  @override
  String get trex_colourBrown => 'Brun';

  @override
  String get trex_colourOlive => 'Oliv';

  @override
  String get trex_colourIndigo => 'Indigo';

  @override
  String get trex_photos => 'Foton';

  @override
  String get trex_addPhoto => 'Lägg till foto';

  @override
  String get trex_photoUntitled => 'Foto';

  @override
  String get trex_openPhoto => 'Öppna foto';

  @override
  String get trex_takePhoto => 'Ta ett foto';

  @override
  String get trex_fromPhotos => 'Från dina foton';

  @override
  String get trex_placePhotoTitle => 'Var togs det?';

  @override
  String get trex_placeTaken => 'Från fotot';

  @override
  String get trex_placeHere => 'Där jag är';

  @override
  String get trex_placeOnMap => 'Välj på kartan';

  @override
  String trex_alongTrex(String distance) {
    return 'Efter $distance på TREX:en';
  }

  @override
  String get trex_photoCaption => 'Bildtext';

  @override
  String get trex_add => 'Lägg till';

  @override
  String get trex_next => 'Nästa';

  @override
  String get trex_photoBackupHint =>
      'Foton ingår inte i säkerhetskopior: export som GPX med foton behåller dem.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Tillagt $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, efter $distance';
  }

  @override
  String get trex_photoAdded => 'Foto tillagt';

  @override
  String get trex_photoAddedSaved =>
      'Foto tillagt och sparat i telefonens foton';

  @override
  String get trex_photoNotKept => 'Fotot kunde inte sparas';

  @override
  String get trex_photoMissing => 'Fotot finns inte på den här telefonen';

  @override
  String get trex_photoMissingHint =>
      'Foton ingår inte i säkerhetskopior. Export som GPX med foton behåller dem.';

  @override
  String get trex_photoBringBack =>
      'Importera zip-filen från export som GPX med foton för att få tillbaka det.';

  @override
  String get trex_coverSet => 'Använd som omslag';

  @override
  String get trex_coverIs => 'Omslagsfoto';

  @override
  String get trex_movePhoto => 'Flytta';

  @override
  String get trex_deletePhotoTitle => 'Radera det här fotot?';

  @override
  String get trex_deletePhotoBody =>
      'Det tas bort från TREX:en och från den här telefonen.';

  @override
  String get trex_placePickHint => 'Tryck på kartan där fotot togs.';

  @override
  String get trex_placeHereButton => 'Placera här';

  @override
  String get trex_exportGpxOnly => 'Bara GPX';

  @override
  String get trex_exportWithPhotos => 'GPX med foton';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return 'Efter $distance på $name · tillagt $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Kontrollera med observatörer i $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Frågar observatörer om varje sändning här hördes';

  @override
  String get channelRegion_observersOff =>
      'Inga kontroller med observatörer här, och ingen extra sändning efter bara en repeater';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Ingen observatör hörde de senaste $count sändningarna här. Försöker igen på $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'YouTube-miniatyrer';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Visar en bild för YouTube-länkar i chattar, hämtad från YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Spela upp GIF:ar automatiskt';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Av: en GIF visar sin första bild tills du trycker på den';

  @override
  String get alert_warning => 'Vädervarning';

  @override
  String get alert_watch => 'Väderförvarning';

  @override
  String get alert_advisory => 'Vädermeddelande';

  @override
  String get alert_statement => 'Väderinformation';

  @override
  String get alert_general => 'Varning';

  @override
  String alert_updated(String time) {
    return 'Uppdaterad $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Återkallad $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Återkallad av $name, inte verifierat';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Uppdatering från $name, inte verifierad';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Från $source · vidarebefordrat';
  }

  @override
  String get alert_relayed => 'Vidarebefordrad varning';

  @override
  String get weather_report => 'Väder';

  @override
  String weather_forecast(String period) {
    return 'Prognos · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'klart',
      'sunny': 'soligt',
      'fair': 'mest klart',
      'partly': 'halvklart',
      'cloudy': 'molnigt',
      'overcast': 'mulet',
      'fog': 'dimma',
      'frz_fog': 'underkyld dimma',
      'mist': 'dis',
      'haze': 'torrdis',
      'smoke': 'rök',
      'dust': 'damm',
      'sand': 'sand',
      'ash': 'aska',
      'drizzle': 'duggregn',
      'rain': 'regn',
      'showers': 'skurar',
      'tstorm': 'åska',
      'snow': 'snöfall',
      'blsnow': 'snödrev',
      'sleet': 'snöblandat regn',
      'frz_rain': 'underkylt regn',
      'hail': 'hagel',
      'wind': 'vind',
      'funnel': 'trattmoln',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return 'lite $sky';
  }

  @override
  String weather_heavy(String sky) {
    return 'mycket $sky';
  }

  @override
  String get weather_skyLabel => 'Himmel';

  @override
  String get weather_temperature => 'Temperatur';

  @override
  String weather_feelsLike(String value) {
    return 'Känns som $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Daggpunkt $value';
  }

  @override
  String weather_high(String value) {
    return 'Högst $value';
  }

  @override
  String weather_low(String value) {
    return 'Lägst $value';
  }

  @override
  String weather_sea(String value) {
    return 'Havet $value';
  }

  @override
  String get weather_humidity => 'Luftfuktighet';

  @override
  String get weather_wind => 'Vind';

  @override
  String weather_gusts(String speed) {
    return 'byar $speed';
  }

  @override
  String get weather_pressure => 'Lufttryck';

  @override
  String get weather_visibility => 'Sikt';

  @override
  String get weather_cloud => 'Molnighet';

  @override
  String get weather_rain => 'Regn';

  @override
  String get weather_snow => 'Snö';

  @override
  String get weather_rainChance => 'Sannolikhet för regn eller snö';

  @override
  String get weather_uv => 'UV-index';

  @override
  String get weather_airQuality => 'Luftkvalitet';

  @override
  String get weather_lightning => 'Närmaste blixt de senaste 15 minuterna';

  @override
  String get weather_waves => 'Vågor';

  @override
  String get weather_tide => 'Tidvatten';

  @override
  String get weather_river => 'Flodens vattenstånd / översvämningsnivå';

  @override
  String get weather_space => 'Rymdväder';

  @override
  String get weather_sun => 'Soluppgång och solnedgång';

  @override
  String get weather_station => 'Station';

  @override
  String get weather_alertInForce => 'Gällande varning';

  @override
  String get tray_voice => 'Röstmeddelande';

  @override
  String get voice_settingsTitle => 'Röstmeddelanden';

  @override
  String voice_enableHint(String size) {
    return 'Spela in, skicka och spela upp röstmeddelanden via radion. Kräver röstmodellen på $size på den här telefonen.';
  }

  @override
  String get voice_modelTitle => 'Röstmodell';

  @override
  String voice_modelNeeded(String size) {
    return 'Behövs för att spela in och spela upp röstmeddelanden: $size';
  }

  @override
  String get voice_downloadModel => 'Ladda ner röstmodellen';

  @override
  String get voice_deleteModel => 'Ta bort röstmodellen';

  @override
  String get voice_deleteModelTitle => 'Ta bort röstmodellen?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Röstmeddelanden kan inte spelas in eller spelas upp förrän den laddas ner igen ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Röstmodell ($index av $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Röstmodellens licens ($index av $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licenser';
  }

  @override
  String get voice_licencesTitle => 'Röstmodellens licenser';

  @override
  String get voice_licencesIntro =>
      'Röstmeddelanden kodas med Mimi från Kyutai (CC BY 4.0) och rensas från bakgrundsljud med RNNoise från Xiph (BSD-3-Clause). Här är upphovsrättsmeddelandena och licenserna som följer med dem.';

  @override
  String get voice_licencesMissing =>
      'Licenstexterna laddas ner med röstmodellen.';

  @override
  String get voice_noiseFilter => 'Brusfilter';

  @override
  String get voice_noiseFilterHint =>
      'Tar bort bakgrundsljud innan ett meddelande skickas';

  @override
  String get voice_quality => 'Ljudkvalitet';

  @override
  String get voice_qualityLow => 'Låg';

  @override
  String get voice_qualityMedium => 'Medel';

  @override
  String get voice_qualityHigh => 'Hög';

  @override
  String get voice_qualityDrops =>
      'Ett längre meddelande sänks i kvalitet för att få plats';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Cirka $seconds s tal i varje paket';
  }

  @override
  String get voice_title => 'Röstmeddelande';

  @override
  String get voice_cantRead => 'Det här röstmeddelandet kan inte läsas';

  @override
  String get voice_newer => 'Det här röstmeddelandet kräver en nyare MeshTrax';

  @override
  String get voice_playOnPhone => 'Spela upp det på din telefon';

  @override
  String get voice_getVoice => 'Slå på röstmeddelanden';

  @override
  String voice_getVoiceHint(String size) {
    return 'För att spela upp det behöver den här telefonen röstmodellen: $size.';
  }

  @override
  String get voice_offHint =>
      'Röstmeddelanden är avstängda på den här telefonen.';

  @override
  String get voice_getVoiceTitle => 'Slå på röstmeddelanden?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax laddar ner röstmodellen, $size, så att den kan spela in och spela upp röstmeddelanden. Håll MeshTrax öppet tills det är klart; nedladdningen visas också i Appinställningar, Meddelanden, Röstmeddelanden.';
  }

  @override
  String get voice_play => 'Spela upp';

  @override
  String get voice_stop => 'Stoppa';

  @override
  String get voice_preparing => 'Förbereder…';

  @override
  String voice_partial(int have, int count) {
    return '$have av $count paket';
  }

  @override
  String get voice_noMemory =>
      'Inte tillräckligt med ledigt minne. Stäng andra appar och försök igen.';

  @override
  String get voice_playFailed => 'Det gick inte att spela upp';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Röstmeddelande från $name: $have av $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Röstmeddelande från $name kom inte fram helt ($have av $count)';
  }

  @override
  String get voice_playWhatCame => 'Spela upp det som kom fram';

  @override
  String get voice_notConnected =>
      'Anslut en radio för att skicka ett röstmeddelande';

  @override
  String get voice_radioTooOld =>
      'Radions firmware är för gammal för att skicka röstmeddelanden. Den behöver 1.15 eller nyare.';

  @override
  String get voice_waitTitle => 'Vänta med att skicka';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Vänta $minutes minuter',
      one: 'Vänta en minut',
    );
    return '$_temp0: på MeshCore-frekvenser delar foton, TREX och röstmeddelanden via repeatrar etern.';
  }

  @override
  String get voice_starting => 'Förbereder…';

  @override
  String get voice_recording => 'Spelar in';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · cirka $left kvar';
  }

  @override
  String get voice_recordHint =>
      'Pauser kortas. Inspelningen stoppar av sig själv när meddelandet är fullt.';

  @override
  String get voice_finishing => 'Avslutar…';

  @override
  String get voice_full => 'Meddelandet är fullt';

  @override
  String voice_droppedTo(String quality) {
    return 'Kvalitet: $quality, så att det får plats';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paket',
      one: '1 paket',
    );
    return '$length i $_temp0 + reparationspaket';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Sedan väntar foton, TREX och röstmeddelanden via repeatrar $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel är öppen: alla som går med i den kan höra det här.';
  }

  @override
  String get voice_send => 'Skicka';

  @override
  String get voice_listen => 'Lyssna';

  @override
  String get voice_again => 'Spela in igen';

  @override
  String get voice_nothingHeard => 'Inget tal hördes';

  @override
  String get voice_noMicrophone =>
      'MeshTrax får inte använda mikrofonen. Tillåt det i telefonens inställningar.';

  @override
  String get voice_failed => 'Inspelningen stoppades';

  @override
  String get repair_settingsTitle => 'Hjälp andra att få resten';

  @override
  String get repair_settingsHint =>
      'När någon saknar en del av ett foto, röstmeddelande eller TREX som du har fått kan din telefon skicka den till dem. Telefonen närmast dem skickar först.';

  @override
  String get repair_offerTitle => 'Hjälpa andra att få resten?';

  @override
  String repair_offerBody(String channel) {
    return 'Foton, röstmeddelanden och TREX färdas över nätet i små bitar. Ibland försvinner en bit, och den som saknar den trycker på Be om resten.\n\nNågon i $channel bad nyss om det, och din telefon har bitarna de saknar.\n\nSlå på det här så kan din telefon skicka de bitarna åt dem. Telefonen närmast dem skickar först, så oftast skickar bara en.\n\nDet tar lite av radions sändningstid då och då. Du kan ändra det när som helst i Inställningar.';
  }

  @override
  String get repair_notNow => 'Inte nu';

  @override
  String get repair_turnOn => 'Slå på';

  @override
  String keyClash_strip(int count) {
    return '$count kontakter på radion har samma nyckelbörjan';
  }

  @override
  String get keyClash_title => 'Nyckelkonflikt på radion';

  @override
  String get keyClash_risk =>
      'Standard-DM kan hamna hos fel kontakt eller visas i fel chatt';

  @override
  String keyClash_messaged(String when) {
    return 'Senast skickat: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Inga meddelanden skickade';

  @override
  String get keyClash_removeOthers => 'Ta bort de andra från radion';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Ta bort $names från radion? Dina chattar med dem raderas också.';
  }

  @override
  String keyClash_with(String names) {
    return 'Nyckelkonflikt med $names';
  }

  @override
  String get gif_cantLoad =>
      'GIF:en kan inte laddas\nTryck för att försöka igen';

  @override
  String get gif_tapToLoad => 'Tryck för att ladda GIF:en';

  @override
  String get contacts_clockCorrected =>
      'Avsändarens klocka går fel — visar tiden då det togs emot';

  @override
  String get appSettings_privacy => 'Integritet';

  @override
  String get appSettings_termsOfUse => 'Användarvillkor';

  @override
  String get appSettings_noBlocked =>
      'Inga blockerade användare. Tryck länge på ett meddelande för att blockera eller rapportera avsändaren.';

  @override
  String get appSettings_blockedContact => 'Blockerad kontakt';

  @override
  String get appSettings_blockedChannelSender => 'Blockerad kanalavsändare';

  @override
  String get appSettings_unblock => 'Avblockera';

  @override
  String get appSettings_connection => 'Anslutning';

  @override
  String get appSettings_autoConnect => 'Anslut automatiskt vid start';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Ansluter automatiskt till den senaste Bluetooth-enheten när appen öppnas. Koppla från i menyn för att välja en annan enhet.';

  @override
  String get appSettings_autoFavorite =>
      'Gör automatiskt till favorit vid chatt';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Markerar automatiskt en kontakt som favorit när du startar en chatt. Radion kan skriva över en kontakt som inte är favorit, så det rekommenderas att låta detta vara på.';

  @override
  String get appSettings_autoFavoriteOn => 'Automatisk favorit på';

  @override
  String get appSettings_autoFavoriteOff => 'Automatisk favorit av';

  @override
  String get appSettings_inlineGifs => 'GIF:ar i chatten';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Visar Giphy-länkar som animerade GIF:ar i chatten';

  @override
  String get appSettings_gifsAsLinks => 'Skicka GIF:ar som länkar';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Skickar en https-länk till Giphy i stället för en g:-kod. Den som har en app som inte kan läsa g:-koder kan trycka på länken för att se GIF:en.';

  @override
  String get signal_wait => 'Vänta';

  @override
  String notification_reacted(String emoji) {
    return 'Reagerade med $emoji';
  }

  @override
  String get notification_sentGif => 'Skickade en GIF';

  @override
  String get notification_sentDrawing => 'Skickade en teckning';

  @override
  String get background_title => 'MeshTrax körs';

  @override
  String get background_text => 'Håller radion ansluten';

  @override
  String get background_channelName => 'MeshTrax i bakgrunden';

  @override
  String get background_channelDescription =>
      'Håller MeshTrax igång i bakgrunden.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Tar bort upptäckta kontakter från den här enheten.';

  @override
  String get discoveredContacts_includeRepeaters => 'Ta med repeatrar';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Äldre än $days dagar',
      one: 'Äldre än 1 dag',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Upptäckta kontakter äldre än $days dagar har tagits bort.',
      one: 'Upptäckta kontakter äldre än 1 dag har tagits bort.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Alla upptäckta kontakter';

  @override
  String get discoveredContacts_deletedAll =>
      'Alla upptäckta kontakter har tagits bort.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed av $total misslyckades: $first',
      one: '1 av $total misslyckades: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Försöker igen ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'via $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Okänd [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 't.ex. ab12';

  @override
  String get common_unknown => 'Okänd';

  @override
  String get backup_abortedNotConnected =>
      'Säkerhetskopieringen avbröts: radion är inte ansluten';

  @override
  String backup_abortedTimeout(String step) {
    return 'Säkerhetskopieringen avbröts: $step blev inte klar i tid';
  }

  @override
  String get backup_stepChannelSync => 'kanalsynkroniseringen';

  @override
  String get backup_stepContactSync => 'kontaktsynkroniseringen';

  @override
  String get backup_stepFullContactSync =>
      'den fullständiga kontaktsynkroniseringen';

  @override
  String get restore_identityNotAccepted =>
      'Radions identitetsnyckel godtogs inte';

  @override
  String restore_notAccepted(String what) {
    return '$what godtogs inte';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return '”$command” godtogs inte';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Inget svar på ”$command”';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Kanalen ”$name” godtogs inte';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Kanalplats $slot godtogs inte';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Kanalplats $slot tömdes inte';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Kontakten ”$name” godtogs inte';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Radion bekräftade inte den återställda identiteten i tid';

  @override
  String get restore_contactsStillSyncing =>
      'Kontaktlistan synkroniserades fortfarande när återställningen var klar';

  @override
  String channelHealth_noName(int slot) {
    return 'Plats $slot har en nyckel men inget namn.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Dubblerad kanal: platserna $slots har samma nyckel ($name). Ta bort den extra platsen.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Kanalerna $names har samma hash i etern — leveransen fungerar fortfarande, men avkodningen blir långsammare och för den som lyssnar ser trafiken likadan ut.';
  }

  @override
  String get restore_whyNotInBackup => 'finns inte i säkerhetskopian';

  @override
  String get restore_whyUnsupported => 'stöds inte av den här radions firmware';

  @override
  String get restore_whyOnOffOnly =>
      'den här radion kan bara slå på eller av det, och säkerhetskopian tillåter vissa typer men inte andra';

  @override
  String get restore_whyNoWifi => 'den här radion har inget wifi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Klientrepetering stängdes av: den säkerhetskopierade frekvensen tillåter inte repetering';

  @override
  String get restore_wifiPasswordNote =>
      'Wifi-lösenord (säkerhetskopior sparar det aldrig: ange det i wifi-inställningarna och starta sedan om radion)';

  @override
  String get restore_labelRadioSettings => 'Radioinställningar';

  @override
  String get restore_labelTxPower => 'Sändeffekt';

  @override
  String get restore_labelPathHashSize => 'Storlek på sökvägshash';

  @override
  String get restore_labelTelemetryAdvert =>
      'Inställningar för telemetri och annonsering';

  @override
  String get restore_labelAutoAddSettings =>
      'Inställningar för att lägga till kontakter automatiskt';

  @override
  String get restore_labelFloodScope => 'Standardregion för översvämningspaket';

  @override
  String get restore_labelTuning => 'Finjusteringsinställningar';

  @override
  String restore_labelSetting(String key) {
    return 'Inställning $key';
  }

  @override
  String get restore_labelClientRepeat => 'Klientrepetering';

  @override
  String get restore_labelTelemetrySharing => 'Telemetridelning';

  @override
  String get restore_labelAutoAdd => 'Lägg till kontakter automatiskt';

  @override
  String get restore_labelAutoAddHops => 'Hoppgräns för automatiskt tillägg';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Radioinställningar $names';
  }

  @override
  String get restore_labelCliSettings => 'Kommandoradsinställningar';

  @override
  String get restore_labelWifi => 'Wifi';

  @override
  String get backup_notSavedTelemetry => 'telemetridelning';

  @override
  String get backup_notSavedAdvertLocation => 'plats i annonseringar';

  @override
  String get backup_notSavedMultiAcks => 'flera kvittenser';

  @override
  String get backup_notSavedAutoAdd => 'automatiskt tillägg av kontakter';

  @override
  String get backup_notSavedAutoAddHops => 'hoppgräns för automatiskt tillägg';

  @override
  String get backup_notSavedClientRepeat => 'klientrepetering';

  @override
  String get backup_notSavedPathHash => 'storlek på sökvägshash';

  @override
  String get backup_notSavedFloodScope =>
      'standardregion för översvämningspaket';

  @override
  String get backup_notSavedTuning => 'finjustering';

  @override
  String get backup_notSavedCli => 'kommandoradsinställningar';

  @override
  String get settings_infoFirmwareVersion => 'Firmwareversion';

  @override
  String get settings_infoProtocolVersion => 'Protokollversion';

  @override
  String get settings_infoTransportType => 'Anslutningstyp';

  @override
  String get settings_infoCurrentTxPower => 'Aktuell sändeffekt';

  @override
  String get settings_infoMaxTxPower => 'Högsta sändeffekt';

  @override
  String get settings_infoFrequency => 'Frekvens';

  @override
  String get settings_infoSpreadingFactor => 'Spridningsfaktor (SF)';

  @override
  String get settings_infoCodingRate => 'Kodningshastighet (CR)';

  @override
  String get settings_pathHashSize => 'Storlek på sökvägshash';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Ställ in storleken på sökvägshashen (1–2 byte)';

  @override
  String get settings_forgetRoutes => 'Glöm alla rutter';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Lär om varje rutt med nuvarande hashstorlek. Nästa meddelande till varje kontakt översvämmas en gång.';

  @override
  String get settings_purgeContacts => 'Rensa kontakter';

  @override
  String get settings_purgeContactsSubtitle =>
      'Ta bort kontakter som inte är favoriter från enheten';

  @override
  String get settings_backUp => 'Säkerhetskopiera den här radion';

  @override
  String get settings_backUpSubtitle =>
      'Spara radions identitet, inställningar, kanaler och kontakter samt appens inställningar i en fil';

  @override
  String get settings_restore => 'Återställ den här radion';

  @override
  String get settings_restoreSubtitle =>
      'Konfigurera radion från en säkerhetskopia';

  @override
  String get settings_noLearnedRoutes => 'Radion har inga inlärda rutter.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'Radion har $routes inlärda rutter',
      one: 'Radion har 1 inlärd rutt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes byte',
      one: '1 byte',
    );
    return '$_temp0, var och en med den hashstorlek den lärdes in med. Om du glömmer dem översvämmas nästa meddelande till varje kontakt en gång och rutten lärs in igen med $_temp1.';
  }

  @override
  String get settings_forget => 'Glöm';

  @override
  String get settings_forgettingRoutes => 'Glömmer rutter…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Glömde $count rutter.',
      one: 'Glömde 1 rutt.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Välj antal byte per hopp. Större hashar minskar kollisionerna men sänker det högsta antalet hopp (1 byte ≈ 64 hopp, 2 byte ≈ 32 hopp).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count byte',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Storleken på sökvägshashen har uppdaterats.';

  @override
  String get settings_purgeContactsConfirm =>
      'Det här tar bort kontakter från enhetens minne. Det går inte att ångra om du inte har en säkerhetskopia.';

  @override
  String get settings_purgeIncludeFavorites => 'Inkludera favoriter';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Om markerat tas även stjärnmärkta kontakter bort.';

  @override
  String get settings_purge => 'Rensa';

  @override
  String get settings_backUpConfirmTitle => 'Säkerhetskopiera den här radion?';

  @override
  String get settings_backUpConfirm =>
      'Säkerhetskopian sparar radions identitet, namn, radioinställningar, kanaler och kontakter samt den här appens inställningar.\n\nFilen innehåller radions privata nyckel, kanalnycklar och sparade repeaterlösenord. Den som har filen kan läsa dina meddelanden och skicka som den här radion, så förvara den på ett säkert ställe.\n\nBara inställningar som den här radions firmware rapporterar sparas. Inställningar som bara finns på radions egen skärm (till exempel summern) ingår inte.';

  @override
  String get settings_backUpAction => 'Säkerhetskopiera';

  @override
  String get settings_backupReadingSettings => 'Läser radioinställningar...';

  @override
  String get settings_backingUp => 'Säkerhetskopierar';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Läser kontakt $done av $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Säkerhetskopieringen misslyckades: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Säkerhetskopian sparades i: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'okänd version';

  @override
  String get settings_backupSavedNoKey =>
      'Säkerhetskopian sparades utan identitetsnyckel';

  @override
  String get settings_backupSaved => 'Säkerhetskopian sparades';

  @override
  String get settings_backupNoKeyExplained =>
      'Den här radions firmware tillåter inte export av identitetsnyckeln. Om du återställer den här säkerhetskopian får radion en ny identitet, och dina kontakter måste höra den innan de kan skicka meddelanden till den.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Den här radions firmware ($firmware) rapporterar inte de här inställningarna, så de sparades inte: $settings. Om du återställer säkerhetskopian lämnas de som de är på radion.';
  }

  @override
  String get settings_backupParseFailed =>
      'Det gick inte att läsa säkerhetskopians data. Kontrollera att det är en giltig MeshTrax-säkerhetskopia.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Återställer $count kontakter...',
      one: 'Återställer 1 kontakt...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Kontakterna har återställts.';

  @override
  String get settings_restoreConfirmTitle => 'Återställ den här radion?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontakter',
      one: '1 kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanaler',
      one: '1 kanal',
    );
    return 'Säkerhetskopia av ”$name”, med $_temp0 och $_temp1.';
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
      other: '$contacts kontakter',
      one: '1 kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanaler',
      one: '1 kanal',
    );
    return 'Säkerhetskopia av ”$name”, gjord $made, med $_temp0 och $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Det här ersätter allt på den anslutna radion — identitet, namn, radioinställningar, kanaler och kontakter. Det går inte att ångra.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Det här ersätter allt på den anslutna radion — identitet, namn, radioinställningar, kanaler och kontakter. Du kan också skriva över appens inställningar med dem i säkerhetskopian. Det går inte att ångra.';

  @override
  String get settings_restoreNoIdentity =>
      'Den här säkerhetskopian saknar identitetsnyckel, så radion behåller sin nuvarande identitet.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Säkerhetskopian kommer från en radio med nyare firmware ($backup) än den här ($radio). Inställningar som den här radion saknar lämnas som de är.';
  }

  @override
  String get settings_restoreRadioOnly => 'Bara radion';

  @override
  String get settings_restoreRadioAndApp => 'Radio + appinställningar';

  @override
  String get settings_restoreAction => 'Återställ';

  @override
  String get settings_restoreStarting => 'Startar...';

  @override
  String get settings_restoring => 'Återställer';

  @override
  String get settings_restoreStepIdentity => 'Återställer identiteten...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Skriver inställningar ($done av $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Skriver kanaler ($done av $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Tar bort kontakter som inte finns i säkerhetskopian ($done av $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Skriver kontakter ($done av $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Läser radion igen...';

  @override
  String settings_restoreFailed(String error) {
    return 'Återställningen misslyckades: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts kontakter',
      one: '1 kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanaler',
      one: '1 kanal',
    );
    return '$_temp0 och $_temp1 återställdes.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'Radion använder nu den säkerhetskopierade identiteten. Om den ursprungliga radion fortfarande är konfigurerad ska bara en av dem vara påslagen.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Den här radions firmware tillåter inte import av en identitetsnyckel, så den behåller sin egen identitet.';

  @override
  String get settings_restoreIdentityMissing =>
      'Säkerhetskopian saknar identitetsnyckel, så radion behåller sin egen identitet.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kontakter som inte fanns i säkerhetskopian togs bort från radion.',
      one: '1 kontakt som inte fanns i säkerhetskopian togs bort från radion.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kanaler fick inte plats på den här radion och hoppades över.',
      one: '1 kanal fick inte plats på den här radion och hoppades över.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problem:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Lämnades oförändrat:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Starta om appen för att tillämpa alla återställda appinställningar.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Återställningen slutfördes med problem';

  @override
  String get settings_restoreComplete => 'Återställningen är klar';

  @override
  String get settings_restoreRestartRadio => 'Starta om radion';

  @override
  String get settings_restoreDone => 'Klar';

  @override
  String get nearby_listening => 'Lyssnar...';

  @override
  String get nearby_repeater => 'Repeater';

  @override
  String get nearby_up => '↑ Upp';

  @override
  String get nearby_down => '↓ Ned';

  @override
  String get nearby_waiting => 'Väntar på svar...';

  @override
  String get nearby_noneHeard => 'Inga repeatrar hörda än.';

  @override
  String get nearby_asking => 'Frågar repeatrarna som hör dig...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeatrar har svarat hittills...',
      one: '1 repeater har svarat hittills...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Tryck på Discover för att fråga vilka repeatrar som hör dig just nu.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Ingen repeater svarade (för $ago sedan). Repeatrar svarar högst 4 gånger varannan minut, så försök igen om en stund.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeatrar svarade (för $ago sedan)',
      one: '1 repeater svarade (för $ago sedan)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'svarade för $ago sedan';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'hörd för $ago sedan';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count delar $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'närmaste $distance';
  }

  @override
  String get nearby_noPosition => 'ingen position';

  @override
  String get nearby_notInContacts => 'Inte bland kontakterna';

  @override
  String nearby_ambiguous(int count) {
    return '$count kontakter delar den här koden — går inte att säga vilken';
  }

  @override
  String get nearby_codeOnly =>
      'Bara koden är känd — Discover för att logga in';

  @override
  String contacts_autoAdded(String name) {
    return '$name lades automatiskt till bland kontakterna.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'Det gick inte att spara $name bland kontakterna.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Kameran stöds inte.\nAnvänd galleriknappen.';

  @override
  String get qr_cameraPermissionDenied =>
      'Kamerabehörighet nekad.\nTillåt kameraåtkomst i inställningarna.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Kameran stöds inte på den här enheten.';

  @override
  String qr_cameraFailed(String details) {
    return 'Det gick inte att starta kameran.\n$details';
  }

  @override
  String get map_failedToLoad => 'Kartan kunde inte läsas in.';

  @override
  String get offlineMaps_startFailed =>
      'Det gick inte att starta nedladdningen';

  @override
  String get offlineMaps_restartFailed =>
      'Det gick inte att återuppta nedladdningen';

  @override
  String get offlineMaps_installFailed => 'Det gick inte att installera kartan';

  @override
  String get offlineMaps_copyDriveRemoved => 'Enheten togs bort';

  @override
  String get terms_title => 'Gemenskapsriktlinjer';

  @override
  String get terms_body =>
      'Med MeshTrax skickar du meddelanden över ett decentraliserat LoRa-mesh. Genom att fortsätta godkänner du våra användarvillkor:\n\n• Inget stötande, kränkande, trakasserande eller olagligt innehåll.\n• Nolltolerans mot sådant innehåll och beteende.\n• Du kan anmäla innehåll och blockera användare från vilket meddelande som helst.\n\nInnehållet går direkt mellan enheterna; utvecklaren varken lagrar eller styr det, men agerar på anmälningar. De fullständiga villkoren finns under Inställningar → Integritet.';

  @override
  String get terms_decline => 'Avböj';

  @override
  String get terms_agree => 'Godkänn';

  @override
  String get report_noEmailApp =>
      'Det finns ingen e-postapp för att skicka anmälan.';

  @override
  String get offlineMaps_fileMissing => 'Den nedladdade filen saknas';

  @override
  String get offlineMaps_checkFailed => 'Filen klarade inte kontrollen';

  @override
  String get offlineMaps_notOnDrive => 'Filen finns inte på enheten';

  @override
  String get offlineMaps_copyFailed => 'Det gick inte att kopiera från enheten';

  @override
  String get offlineMaps_couldNotCheck =>
      'Det gick inte att kontrollera den nedladdade filen';

  @override
  String get offlineMaps_noConnection => 'Ingen anslutning till servern';

  @override
  String get offlineMaps_storageOrNetworkError => 'Lagrings- eller nätverksfel';

  @override
  String get offlineMaps_badAddress => 'Ogiltig nedladdningsadress';

  @override
  String get offlineMaps_resumeFailed =>
      'Det gick inte att fortsätta nedladdningen där den avbröts';

  @override
  String get offlineMaps_unknownError => 'Okänt fel';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Det gick inte att installera den nedladdade filen';

  @override
  String get healthRule_radioNameTitle =>
      'Radion har fortfarande sitt standardnamn';

  @override
  String get healthRule_radioNameWhy =>
      'Din radio använder fortfarande sitt standardnamn, en rad bokstäver och siffror, så ingen kan se vem du är.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Radion använder ingen regional förinställning';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Radions inställningar matchar ingen regional förinställning i appen. Om ditt lokala mesh använder en förinställning kanske du inte hör det eller blir hörd av det.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Radion är fortfarande på sin fabriksfrekvens';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Utanför EU, Storbritannien och Schweiz väljer du din regions förinställning så att du hör ditt lokala mesh och blir hörd av det. Om detta redan matchar ditt lokala mesh trycker du på ”Visa inte igen”.';

  @override
  String get healthRule_radioPositionTitle => 'Radion har ingen position';

  @override
  String get healthRule_radioGpsTitle => 'GPS är av';

  @override
  String get healthRule_radioGpsFix => 'Slå på GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Lägg till användare automatiskt är av';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Personer du hör sparas inte i din radio, och den kan bara läsa direktmeddelanden från sparade kontakter. Någon ny kan inte nå dig förrän du lägger till personen.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Slå på automatiskt tillägg av användare.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Lägg till repeatrar automatiskt är på';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Varje repeater du hör tar en plats i radions begränsade kontaktlista, så det blir mindre plats för personer. Appen listar ändå de den hör, så du kan lägga till en när du behöver den.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Slå av automatiskt tillägg av repeatrar.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Lägg till rumsservrar automatiskt är på';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Varje rumsserver du hör tar en plats i radions begränsade kontaktlista, så det blir mindre plats för personer. Appen listar ändå de den hör, så du kan lägga till dem du använder.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Slå av automatiskt tillägg av rumsservrar.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Lägg till sensorer automatiskt är på';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Varje sensor du hör tar en plats i radions begränsade kontaktlista, så det blir mindre plats för personer. Appen listar ändå de den hör, så du kan lägga till dem du använder.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Slå av automatiskt tillägg av sensorer.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Skriv över äldsta kontakt är av';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'När kontaktlistan är full sparas inte nya kontakter. Den här inställningen gör plats genom att ersätta den äldsta kontakten som inte är en favorit. En ersatt kontakt försvinner från dina chattar när dess meddelanden är lästa, och meddelandena sparas. Ett svar lägger till den igen.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Slå på Skriv över äldsta kontakt.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Den här radion repeterar andras trafik';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Klientrepetering är på. En telefonansluten radio som repeterar lägger till brus i meshen och tömmer sitt batteri snabbare.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Radion använder repeaterkoder på 1 byte';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder kan inte lära sig av koder på 1 byte eftersom för många repeatrar delar samma, så det fungerar inte ordentligt. Byt till koder på 2 byte. Repeatrar med firmware äldre än 1.14 vidarebefordrar dem inte.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Byt den här radion till repeaterkoder på 2 byte.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Radions firmware är äldre än $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Nyare firmware rättar fel och lägger till funktioner som den här appen kan använda. För att uppdatera behövs en dator med Chrome eller Edge.';

  @override
  String get healthRule_firmwareFlasher => 'Öppna firmware-flashern';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Den här radion kan inte vidarebefordra, så TRAX-läget fungerar inte';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'TRAX-läget kräver att radion vidarebefordrar för gruppen, och det kräver firmware 1.13 eller nyare. Ute i fält finns inget internet att uppdatera med, så uppdatera före turen.';

  @override
  String get healthRule_radioClockTitle => 'Radions klocka går mycket fel';

  @override
  String get healthRule_radioClockWhy =>
      'Radion sätter sin egen tid på sina annonseringar och på när den senast hörde varje kontakt. När klockan går mycket fel kan andra radioapparater visa fel tid för dig och kanske ignorera dina annonseringar.';

  @override
  String get healthRule_radioClockFix =>
      'Ställ radions klocka efter den här enheten.';

  @override
  String get healthRule_radioClockAhead =>
      'Radions klocka går före den här enheten. Firmwaren ställer inte tillbaka en klocka, så appen kan inte åtgärda det.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Kontakttabellen är nästan full';

  @override
  String get healthRule_radioContactsFullWhy =>
      'När radions kontaktlista är full kan den inte lägga till någon ny, om den inte skriver över den äldsta kontakten som inte är en favorit.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'Radions lagring är nästan full';

  @override
  String get healthRule_radioStorageFullWhy =>
      'Radion sparar kontakter och inställningar i ett litet flashminne. När det blir fullt kan sparningar misslyckas.';

  @override
  String get healthRule_radioBatteryLowTitle => 'Radions batteri är svagt';

  @override
  String get healthRule_radioChannelsTitle => 'Kanalplatser behöver ses över';

  @override
  String get healthRule_radioChannelsWhy =>
      'Två platser delar en nyckel, en plats med nyckel saknar namn, eller två kanaler ser likadana ut i etern. Detaljerna står nedan.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'En annan app verkar använda den här radion';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Meddelanden och inställningar kan blandas ihop. Stäng den andra appen. Varningen finns kvar tills du ansluter igen.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Repeatrar i närheten repeterar bara meddelanden med en region';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Repeatrarna som nyligen svarade på din Discover skickar inte vidare meddelanden utan region, som Public. Lägg dina kanaler i en region som de bär: Inställningar → Regioner listar dem.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'En kanals region bärs inte i närheten';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Ingen repeater som nyligen svarade på din Discover bär de här regionerna, så de här kanalernas meddelanden når inte längre än till radioapparater inom räckhåll.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Nedladdningar tillåts via mobildata';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Ladda bara ned via wifi.';

  @override
  String get healthRule_appMapThemeTitle => 'Karttema';

  @override
  String get healthRule_appMapThemeFix => 'Använd det ljusa karttemat.';

  @override
  String get healthRule_appNotificationsOffTitle => 'Aviseringar är av';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Du får inte veta om nya meddelanden om inte appen är öppen.';

  @override
  String get healthRule_appNotificationsOffFix => 'Slå på aviseringar.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Den här enheten blockerar aviseringar';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Aviseringar är på i MeshTrax, men den här enheten tillåter inte alla, så några eller alla visas inte.';

  @override
  String get healthRule_appSosDndTitle =>
      'SOS-larm tar sig inte igenom Stör ej';

  @override
  String get healthRule_appSosDndWhy =>
      'Om någon i din grupp skickar ett SOS på natten medan telefonen står på Stör ej, håller telefonen det tyst eller visar det inte alls, så det väcker dig inte. Låt SOS-larm åsidosätta Stör ej.';

  @override
  String get healthRule_appSosAlarmVolumeTitle => 'Larmvolymen är av eller låg';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Ett SOS-larm ljuder med telefonens larmvolym, den som väckarklockan använder, inte med ringsignalens eller mediernas volym. Är den av eller låg kanske ett SOS på natten inte väcker dig.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Aviseringar för direktmeddelanden är av';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Du får inte veta att någon skickat ett direktmeddelande till dig om inte appen är öppen.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Slå på aviseringar för direktmeddelanden.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Aviseringar för kanalmeddelanden är av';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Du får inte veta om nya meddelanden i dina kanaler om inte appen är öppen. Om en kanal är för livlig kan du tysta just den kanalen i stället.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Slå på aviseringar för kanalmeddelanden.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Aviseringar för omnämnanden är av';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Du får inte veta när någon nämner dig eller svarar dig. Med dem på får du veta det även i kanaler du har tystat.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Slå på aviseringar för omnämnanden.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Aviseringar för annonseringar är på';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Du får en avisering varje gång en ny radio eller repeater hörs, och det blir snabbt många i ett livligt mesh.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Slå av aviseringar för annonseringar.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Kanalen Public skickar aviseringar till dig';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Alla i meshen kan skriva i Public, så den kan avisera dig ofta. Tysta den och låt aviseringar för omnämnanden vara på: du får ändå veta när någon pratar med dig eller om dig.';

  @override
  String get healthRule_appNotifyPublicChannelFix => 'Tysta kanalen Public.';

  @override
  String get healthRule_appMessageTracingTitle => 'Meddelandespårning är av';

  @override
  String get healthRule_appMessageTracingFix => 'Slå på meddelandespårning.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Direktmeddelanden får för få försök';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Med färre än 4 försök får ett direktmeddelande ett försök på en rutt innan appen skickar det till hela meshen. Med 4 eller 5 kan det först få ett andra försök på en rutt, om appen har en att pröva, så fler meddelanden kommer fram utan att skickas till alla. Om inte, skickas det extra försöket till hela meshen.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Sätt försök för direktmeddelanden till 4.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Nya försök för kanalmeddelanden';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Sätt nya försök för kanalmeddelanden till 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Ge ohörda kanalmeddelanden fler försök';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'När din radio inte hör någon repeater skicka vidare ett kanalmeddelande skickar MeshTrax det igen högst en gång. Med ”Kontrollera sändningar med observatörer” på frågar appen först observatörsservern och skickar aldrig om ett meddelande som en observatör har hört, så extra försök går bara till meddelanden som verkligen inte kom ut. ”Åtgärda” sätter nya försök för kanaler till 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Sätt nya försök för kanalmeddelanden till 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Nya chattar markeras inte som favoriter';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'När kontaktlistan är full kan radion skriva över en kontakt som inte är en favorit. Om du markerar personer som favoriter när du startar en chatt stannar de kvar på radion.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Markera nya chattar som favoriter automatiskt.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Chattar öppnas vid det senaste meddelandet';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'En chatt med olästa meddelanden öppnas vid det nyaste, så du kan missa de tidigare. Med Gå till äldsta olästa börjar du vid det första du inte har läst.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Slå på Gå till äldsta olästa.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Alla avsändare i kanaler har samma namnfärg';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Om varje avsändare får en egen färg blir det lättare att se vem som sa vad i en livlig kanal.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Slå på färgglada avsändarnamn.';

  @override
  String get healthRule_appTextFormattingTitle => 'Textformatering är av';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Meddelanden visar de råa tecknen, som **fet**, i stället för formateringen de står för.';

  @override
  String get healthRule_appTextFormattingFix => 'Slå på textformatering.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Automatisk anslutning till den senaste radion är av';

  @override
  String get healthRule_appAutoConnectFix =>
      'Slå på automatisk anslutning till den senaste radion.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Kontakter laddas ned helt vid varje anslutning';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Varje gång appen ansluter laddar den ned hela din kontaktlista, vilket kan ta 25 sekunder med några hundra kontakter. Inkrementell synk frågar bara efter det som ändrats, så återanslutningen går mycket snabbare.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Slå på inkrementell kontaktsynk.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder är av';

  @override
  String get healthRule_appPathfinderWhy =>
      'Din radio minns en rutt till varje kontakt och skickar till hela meshen när den rutten misslyckas. Pathfinder lär sig rutter från allt radion hör, provar sina bästa först och skickar till hela meshen bara som en sista utväg. Det behöver några timmars lyssnande innan det hjälper, och tills det har lärt sig en rutt skickas meddelanden till den kontakten till hela meshen.';

  @override
  String get healthRule_appPathfinderFix => 'Slå på Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle => 'Appens felsökningslogg är på';

  @override
  String get healthRule_appDebugLogWhy =>
      'Felsökningsloggen sparar upp till 20 000 rader, i minnet och i en fil. Slå av den om du inte håller på att felsöka ett problem.';

  @override
  String get healthRule_appDebugLogFix => 'Slå av felsökningsloggen.';

  @override
  String get healthRule_appBatterySleepTitle => 'Din telefon kan söva MeshTrax';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Den här telefonen kan stoppa appar i bakgrunden för att spara batteri, vilket kopplar bort din radio. Meddelanden kan sluta komma fram när skärmen är avstängd.';
}
