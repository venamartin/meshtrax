// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get tray_photo => 'Foto';

  @override
  String get photo_settingsTitle => 'Foto\'s';

  @override
  String photo_enableHint(String size) {
    return 'Foto\'s via de radio versturen en bekijken. Hiervoor is het beeldmodel van $size op deze telefoon nodig.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Foto naar $channel';
  }

  @override
  String get photo_squareIntro =>
      'Kies een foto en daarna het vierkant dat je wilt versturen.';

  @override
  String get photo_takePhoto => 'Foto maken';

  @override
  String get photo_choosePhoto => 'Foto kiezen';

  @override
  String get photo_chooseAnother => 'Andere foto kiezen';

  @override
  String get photo_cropHint =>
      'Schuif en zoom tot het belangrijkste het vierkant vult.';

  @override
  String get photo_preview => 'Voorbeeld';

  @override
  String get photo_changeCrop => 'Uitsnede wijzigen';

  @override
  String get photo_checkingAndCoding => 'Foto controleren en coderen…';

  @override
  String get photo_modelMissing =>
      'Het beeldmodel staat niet op dit apparaat. Zet Foto\'s aan bij App Instellingen, Berichten, om het te downloaden.';

  @override
  String get photo_previewNoMemory =>
      'Hier is niet genoeg geheugen om te tonen wat de anderen zien. Je kunt hem toch versturen.';

  @override
  String get photo_rebuildingPreview =>
      'Reconstrueren wat de anderen zien… ongeveer 20 seconden';

  @override
  String photo_prepareFailed(String error) {
    return 'Kon de foto niet voorbereiden: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Deze foto kan niet worden verstuurd: de veiligheidscontrole heeft hem gemarkeerd.';

  @override
  String get photo_tagTitle => 'Label (optioneel)';

  @override
  String get photo_blurFaces => 'Gezichten vervagen';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gezichten vervaagd',
      one: '1 gezicht vervaagd',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count gezichten grijs afgedekt: ook vervaagd kwam de foto niet door de veiligheidscontrole',
      one: '1 gezicht grijs afgedekt: ook vervaagd kwam de foto niet door de veiligheidscontrole',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Locatie meesturen';

  @override
  String get photo_noPosition => 'Je radio heeft geen locatie';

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
    return '$position, tot op ongeveer $distance';
  }

  @override
  String get photo_zeroHop => 'Zero hop';

  @override
  String get photo_subjectOnly => 'Alleen het onderwerp';

  @override
  String get photo_autoCrop => 'Automatisch bijsnijden';

  @override
  String get photo_tapWhatMatters =>
      'Tik op wat belangrijk is. Tik op meer dingen om ze toe te voegen.';

  @override
  String get photo_outlining => 'Omlijnen…';

  @override
  String get photo_clearTaps => 'Wissen';

  @override
  String get photo_nothingThere =>
      'Daar valt niets te omlijnen. Tik op het midden ervan.';

  @override
  String get photo_zeroHopNearbyOnly => 'Dit kanaal staat op ‘Alleen dichtbij’';

  @override
  String get photo_repairPacket => 'Herstelpakket';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pakketten',
      one: '1 pakket',
    );
    return '$_temp0 · versturen duurt ongeveer $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Op MeshCore-frequenties verstuurt een radio elke $gap minuten één foto via repeaters. Over $minutes min kun je er weer een via repeaters versturen, of nu meteen een zero hop.';
  }

  @override
  String get photo_send => 'Versturen';

  @override
  String get photo_sending => 'Versturen…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Pakket $sent van $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Pakket $sent van $total (herstel)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Pakket $sent van $total opnieuw';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Pakket $sent van $total: navraag bij waarnemers';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Pakket $sent van $total: wacht op een repeater die deze radio hoort';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Volgende foto via repeaters over $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Op MeshCore-frequenties delen foto\'s de ether met iedereen: na een foto van $packets pakketten via repeaters wacht de volgende $gap minuten. Een foto met zero hop bereikt alleen de radio\'s bij je in de buurt en kan meteen weg.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Foto\'s via repeaters wachten na je vorige';

  @override
  String photo_getPhotosHint(String size) {
    return 'Om hem te zien heeft deze telefoon het beeldmodel nodig: $size.';
  }

  @override
  String get photo_photosOffHint => 'Foto\'s staan uit op deze telefoon.';

  @override
  String get photo_getPhotos => 'Foto\'s aanzetten';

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
  String get photo_getPhotosTitle => 'Foto\'s aanzetten?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax downloadt het beeldmodel, $size, zodat het de foto\'s kan tonen die je ontvangt. Houd MeshTrax open tot het klaar is; de download staat ook bij App Instellingen, Berichten, Foto\'s.';
  }

  @override
  String get photo_getPhotosWifi => 'De download wacht op wifi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got van $total pakketten';
  }

  @override
  String photo_receivingLost(int lost) {
    return '$lost verloren';
  }

  @override
  String get photo_askForRest => 'Rest opvragen';

  @override
  String photo_askIn(String time) {
    return 'Opvragen over $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Om $count pakketten gevraagd',
      one: 'Om 1 pakket gevraagd',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Opvragen…';

  @override
  String get photo_othersAsked => 'Iemand vroeg het al; wachten';

  @override
  String get photo_askFailed => 'Kon de rest niet opvragen';

  @override
  String get photo_waitingToSend => 'Wacht op verzenden';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Verstuurd · repeaters gaven $heard van de $total pakketten door';
  }

  @override
  String get photo_stopSending => 'Versturen stoppen';

  @override
  String get photo_sendStopped => 'Gestopt';

  @override
  String photo_notSent(String error) {
    return 'Niet verstuurd: $error';
  }

  @override
  String get photo_errorNotConnected => 'niet verbonden met een radio';

  @override
  String get photo_errorNoAnswer => 'de radio gaf geen antwoord';

  @override
  String get photo_errorUnheard => 'geen repeater hoorde deze radio';

  @override
  String photo_errorRefused(int code) {
    return 'de radio weigerde een pakket (fout $code)';
  }

  @override
  String get photo_confirmTitle => 'Foto versturen';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Foto\'s in $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'De meeste mensen hier zien hem niet: alleen MeshTrax toont foto\'s.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Deze foto kost $airtime zendtijd, evenveel als $messages tekstberichten.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Elke repeater die hem doorgeeft, verstuurt hem helemaal opnieuw, op een frequentie die iedereen om je heen deelt.';

  @override
  String get photo_openChannelBetter =>
      'Beter: zero hop als de mensen dichtbij zijn, of een privékanaal met de mensen die foto\'s willen. Snijd krap bij: een eenvoudiger beeld is minder pakketten.';

  @override
  String get photo_dontShowAgain => 'Niet meer tonen';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets pakketten, $airtime zendtijd: evenveel als $messages tekstberichten.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Iedereen in $channel die MeshTrax gebruikt, kan hem zien. Andere apps tonen geen foto\'s.';
  }

  @override
  String get photo_confirmFlood =>
      'Elke repeater die hem hoort, verstuurt hem opnieuw.';

  @override
  String get photo_confirmZeroHop =>
      'Zero hop: alleen radio\'s binnen direct bereik ontvangen hem.';

  @override
  String get photo_label => 'Door AI gereconstrueerd';

  @override
  String get photo_tapToView => 'Tik om te bekijken';

  @override
  String get photo_enhance => '4× vergroten';

  @override
  String get photo_enhancing => 'Vergroten…';

  @override
  String get photo_save => 'Opslaan';

  @override
  String get photo_saved => 'Opgeslagen in je foto\'s';

  @override
  String get photo_saveFailed => 'Kon de foto niet opslaan.';

  @override
  String get photo_details => 'Over deze foto';

  @override
  String photo_caption(int bytes) {
    return 'Gereconstrueerd door een AI-model uit $bytes bytes. Fijne details worden gegenereerd, niet verstuurd: borden en tekst komen niet door. Geen vastlegging van wat er was.';
  }

  @override
  String get photo_enlargedNote =>
      '4× vergroot op deze telefoon: fijne details kunnen verzonnen zijn.';

  @override
  String get photo_enlargeNoMemory =>
      'Niet genoeg vrij geheugen om hem nu te vergroten. Sluit andere apps en probeer het dan opnieuw.';

  @override
  String get photo_enlargeFlagged =>
      'De vergrote afbeelding kwam niet door de veiligheidscontrole en wordt daarom niet getoond.';

  @override
  String get photo_enlargeFailed => 'Kon de foto niet vergroten.';

  @override
  String get photo_enlargeAutomatically => 'Foto\'s automatisch vergroten';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Uit: tik op een foto op volledig scherm om hem 4× te vergroten. Aan: hij wordt vergroot zodra hij opengaat.';

  @override
  String get photo_liftWaits => 'Noodgeval: geen wachttijd tussen foto\'s';

  @override
  String get photo_liftWaitsHint =>
      'Een uur lang gaan je foto\'s via repeaters zonder de wachttijd na je vorige. Daarna geldt de wachttijd weer.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Aan: nog $minutes min, daarna geldt de wachttijd weer';
  }

  @override
  String get photo_liftWaitsTitle => 'Wachttijd voor foto\'s opheffen?';

  @override
  String get photo_liftWaitsBody =>
      'Op MeshCore-frequenties delen foto\'s de ether met iedereen, en door de wachttijd ertussen blijft er ruimte voor berichten. Hef hem alleen op in een noodgeval: het komende uur gaan je foto\'s dan zonder wachten via repeaters. Daarna geldt de wachttijd weer.';

  @override
  String get photo_liftWaitsOn => 'Aanzetten';

  @override
  String get photo_rebuilding => 'Reconstrueren… ongeveer 20 s';

  @override
  String get photo_hiddenFlagged =>
      'Afbeelding verborgen: gemarkeerd als ongepast';

  @override
  String get photo_hiddenReported => 'Foto verborgen: je hebt hem gemeld';

  @override
  String get photo_noMemory =>
      'Er is nu niet genoeg geheugen om deze foto te reconstrueren. Sluit andere apps of start MeshTrax opnieuw, en probeer het dan nog eens.';

  @override
  String get photo_rebuildFailed =>
      'Deze foto kon niet worden gereconstrueerd.';

  @override
  String get photo_report => 'Melden';

  @override
  String photo_block(String name) {
    return '$name blokkeren';
  }

  @override
  String photo_blockedSender(String name) {
    return '$name geblokkeerd';
  }

  @override
  String get photo_reportTitle => 'Deze foto melden';

  @override
  String get photo_reportBody =>
      'De foto wordt op deze telefoon meteen en voorgoed verborgen, en de app stuurt een melding naar de ontwikkelaar van MeshTrax, nu of zodra er internet is. Verder wordt er niets van je telefoon verstuurd.';

  @override
  String get photo_reportInclude => 'Foto meesturen';

  @override
  String get photo_reportIncludeHint =>
      'De code ervan, een paar honderd bytes, waaruit hij te reconstrueren is. Niet de afbeelding zelf.';

  @override
  String get photo_reportReason => 'Wat is er mis? (optioneel)';

  @override
  String get photo_reportedSent =>
      'Foto verborgen en de melding is verstuurd. Bedankt.';

  @override
  String get photo_reportedQueued =>
      'Foto verborgen. De melding wordt verstuurd zodra er internet is.';

  @override
  String photo_reportPending(String name) {
    return 'Fotomelding: $name';
  }

  @override
  String get photo_reportPendingHint => 'Wacht op internet om te versturen';

  @override
  String get photo_reportStillWaiting =>
      'Nog steeds geen internet. De melding wordt later verstuurd.';

  @override
  String get photo_autoRebuild => 'Ontvangen foto\'s automatisch reconstrueren';

  @override
  String get photo_autoRebuildHint =>
      'Uit: tik op een foto om hem te reconstrueren. Aan: elke foto wordt gereconstrueerd zodra hij binnenkomt, zolang MeshTrax open is en de telefoon genoeg geheugen heeft.';

  @override
  String get photo_modelTitle => 'Beeldmodel';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done van $total';
  }

  @override
  String get photo_modelChecking => 'Download controleren…';

  @override
  String get photo_modelRetrying => 'Opnieuw proberen…';

  @override
  String get photo_modelPaused => 'Gepauzeerd';

  @override
  String get photo_modelWaitingWifi => 'Wachten: downloads wachten op wifi';

  @override
  String get photo_modelWaiting => 'Wachten…';

  @override
  String photo_modelInstalled(String size) {
    return 'Op dit apparaat ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Download mislukt: $error';
  }

  @override
  String get photo_modelNoReason => 'geen reden opgegeven';

  @override
  String photo_modelNeeded(String size) {
    return 'Nodig om foto\'s te versturen en te reconstrueren: $size';
  }

  @override
  String get photo_keepOpen =>
      'Houd MeshTrax open tot de download klaar is. De voortgang staat ook bij Offline kaarten.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licenties';
  }

  @override
  String get photo_cancelDownload => 'Download annuleren';

  @override
  String get photo_downloadModel => 'Beeldmodel downloaden';

  @override
  String get photo_tryAgain => 'Opnieuw proberen';

  @override
  String get photo_deleteModel => 'Beeldmodel verwijderen';

  @override
  String get photo_downloadLicences => 'Licentieteksten downloaden';

  @override
  String get photo_deleteModelTitle => 'Beeldmodel verwijderen?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Foto\'s kunnen pas weer worden verstuurd of gereconstrueerd als het opnieuw is gedownload ($size).';
  }

  @override
  String get photo_keep => 'Behouden';

  @override
  String photo_downloadName(int index, int count) {
    return 'Beeldmodel ($index van $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licentie van het beeldmodel ($index van $count)';
  }

  @override
  String get photo_licencesTitle => 'Licenties van het beeldmodel';

  @override
  String get photo_licencesIntro =>
      'Het model dat foto\'s reconstrueert, is gebouwd op SD-Turbo van Stability AI, met de beeldcodec AEIC en de decoder van AdcSR; de veiligheidscontrole gebruikt een beeldclassificator gebouwd op SwiftFormer. Dit zijn de kennisgeving en de licenties die erbij horen.';

  @override
  String get photo_licencesMissing =>
      'De licentieteksten worden met het beeldmodel gedownload.';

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
    return '📷 Foto $id onvolledig: $got van $total pakketten';
  }

  @override
  String get photo_incompleteTitle => 'Foto onvolledig';

  @override
  String photo_unreadable(String id) {
    return '📷 Foto $id onleesbaar';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Foto $id vereist een nieuwere MeshTrax';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Node $id';
  }

  @override
  String get photo_chatPhoto => '📷 Foto';

  @override
  String get photo_cameraDenied =>
      'MeshTrax kan de camera niet gebruiken. Je kunt dit toestaan in de instellingen van de telefoon.';

  @override
  String photo_pickFailed(String error) {
    return 'Geen foto: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Chats';

  @override
  String get chats_title => 'Chats';

  @override
  String get newChat_title => 'Contact kiezen';

  @override
  String newChat_contactCount(int count) {
    return '$count contacten';
  }

  @override
  String get newChat_myContacts => 'Mijn contacten';

  @override
  String get newChat_discovered => 'Ontdekt';

  @override
  String get repeaters_title => 'Repeaters beheren';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaters',
      one: '1 repeater',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaters',
      one: '1 repeater',
    );
    return '$shown van $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Repeaters verwijderen';

  @override
  String get repeaters_olderThan => 'Ouder dan';

  @override
  String get repeaters_anyAge => 'Ongeacht leeftijd';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours u ($days dagen)';
  }

  @override
  String get repeaters_favoritesKept => 'Favorieten blijven bewaard.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaters verwijderd',
      one: '1 repeater verwijderd',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Contacten';

  @override
  String get nav_channels => 'Kanalen';

  @override
  String get nav_map => 'Kaart';

  @override
  String get common_cancel => 'Annuleren';

  @override
  String get common_syncing_device_info => 'Apparaatinfo lezen...';

  @override
  String get common_syncing_contacts => 'Contacten lezen...';

  @override
  String get common_syncing_channels => 'Kanalen lezen...';

  @override
  String get common_syncing_messages => 'Berichten lezen...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'EXPERIMENTEEL';

  @override
  String get common_connect => 'Verbinden';

  @override
  String get common_unknownDevice => 'Onbekend apparaat';

  @override
  String get common_save => 'Opslaan';

  @override
  String get common_delete => 'Verwijderen';

  @override
  String get common_deleteAll => 'Alles verwijderen';

  @override
  String get common_close => 'Sluiten';

  @override
  String get common_edit => 'Bewerken';

  @override
  String get common_add => 'Toevoegen';

  @override
  String get common_settings => 'Instellingen';

  @override
  String get common_disconnect => 'Verbinding verbreken';

  @override
  String get common_connected => 'Verbonden';

  @override
  String get common_disconnected => 'Verbinding verbroken';

  @override
  String get common_connectionLost =>
      'Verbinding verbroken. Opnieuw verbinden...';

  @override
  String get common_reconnecting => 'Opnieuw verbinden...';

  @override
  String get common_create => 'Maak';

  @override
  String get common_continue => 'Doorgaan';

  @override
  String get common_share => 'Delen';

  @override
  String get common_copy => 'Kopiëren';

  @override
  String get common_retry => 'Nogmaals proberen';

  @override
  String get common_hide => 'Verbergen';

  @override
  String get common_remove => 'Verwijderen';

  @override
  String get common_enable => 'Activeren';

  @override
  String get common_disable => 'Uitschakelen';

  @override
  String get common_reboot => 'Herstarten';

  @override
  String get common_loading => 'Laden...';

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
  String get tcpScreenTitle => 'Verbind via TCP';

  @override
  String get tcpHostLabel => 'IP-adres';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Poort';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Voer het eindpunt in en verbind';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Verbinding maken met $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Een IP-adres is vereist.';

  @override
  String get tcpErrorPortInvalid =>
      'De poortwaarde moet tussen 1 en 65535 liggen.';

  @override
  String get tcpErrorUnsupported =>
      'TCP-transport wordt niet ondersteund op deze platform.';

  @override
  String get tcpErrorTimedOut => 'De TCP-verbinding is verlopen.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Verbinding met TCP mislukt: $error';
  }

  @override
  String get usbScreenTitle => 'Verbind via USB';

  @override
  String get usbScreenSubtitle =>
      'Selecteer een gedetecteerd seriële apparaat en verbind deze direct met uw MeshCore-node.';

  @override
  String get usbScreenStatus => 'Selecteer een USB-apparaat';

  @override
  String get usbScreenNote =>
      'USB-serieel is actief op ondersteunde Android-apparaten en desktop-platforms.';

  @override
  String get usbScreenEmptyState =>
      'Geen USB-apparaten gevonden. Sluit er een aan en herlaad.';

  @override
  String get usbErrorPermissionDenied => 'Toegang via USB is geweigerd.';

  @override
  String get usbErrorDeviceMissing =>
      'Het geselecteerde USB-apparaat is niet meer beschikbaar.';

  @override
  String get usbErrorInvalidPort => 'Selecteer een geldig USB-apparaat.';

  @override
  String get usbErrorBusy =>
      'Een andere verzoek om een USB-verbinding is al in behandeling.';

  @override
  String get usbErrorNotConnected => 'Er is geen USB-apparaat aangesloten.';

  @override
  String get usbErrorOpenFailed =>
      'Kon het geselecteerde USB-apparaat niet openen.';

  @override
  String get usbErrorConnectFailed =>
      'Kon niet verbinding maken met het geselecteerde USB-apparaat.';

  @override
  String get usbErrorUnsupported =>
      'USB-serieel is niet ondersteund op deze platform.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Deze build mist zijn USB-seriële bibliotheek, dus USB-apparaten kunnen niet worden geopend. Installeer MeshTrax opnieuw of meld deze build als defect.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Deze browser ondersteunt Web Serial niet. Gebruik Chrome of Edge via HTTPS (of localhost).';

  @override
  String get usbErrorAlreadyActive => 'Een USB-verbinding is al actief.';

  @override
  String get usbErrorNoDeviceSelected => 'Geen USB-apparaat is geselecteerd.';

  @override
  String get usbErrorPortClosed => 'De USB-verbinding is niet actief.';

  @override
  String get usbErrorConnectTimedOut =>
      'Verbinding is verbroken. Zorg ervoor dat het apparaat de juiste USB-firmware heeft.';

  @override
  String get usbFallbackDeviceName => 'Serieel USB-apparaat';

  @override
  String get usbStatus_notConnected => 'Selecteer een USB-apparaat';

  @override
  String get usbStatus_connecting => 'Verbinding maken met USB-apparaat...';

  @override
  String get usbStatus_searching => 'Zoeken naar USB-apparaten...';

  @override
  String usbConnectionFailed(String error) {
    return 'Fout bij de USB-verbinding: $error';
  }

  @override
  String get scanner_scanning => 'Scannen naar apparaten...';

  @override
  String get scanner_connecting => 'Verbinden...';

  @override
  String get scanner_disconnecting => 'Verbinding verbreken...';

  @override
  String get scanner_notConnected => 'Niet verbonden';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Verbonden met $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Alle Bluetooth-apparaten tonen';

  @override
  String get scanner_showMeshCoreOnly => 'Alleen MeshCore-radio\'s tonen';

  @override
  String get scanner_radioNotResponding =>
      'De radio reageert niet. Mogelijk moet hij gekoppeld worden: open de Bluetooth-instellingen, voeg de radio toe, voer de PIN in en probeer het opnieuw.';

  @override
  String get scanner_pairingFailed =>
      'Bluetooth-koppeling is geannuleerd of mislukt. Zorg dat niets anders (zoals je telefoon) met de radio verbonden is, probeer het dan opnieuw en voer de PIN in.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Verbinding mislukt: $error';
  }

  @override
  String get scanner_stop => 'Stoppen';

  @override
  String get scanner_scan => 'Scan';

  @override
  String get scanner_scanFromImage => 'Scannen uit afbeelding';

  @override
  String get scanner_noQrFoundInImage =>
      'Geen geldige QR-code gevonden in afbeelding';

  @override
  String get scanner_bluetoothOff => 'Bluetooth is uitgeschakeld';

  @override
  String get scanner_bluetoothOffMessage =>
      'Zorg ervoor dat Bluetooth is ingeschakeld om naar apparaten te zoeken.';

  @override
  String get scanner_chromeRequired => 'Chrome-browser vereist';

  @override
  String get scanner_chromeRequiredMessage =>
      'Deze webapplicatie vereist Google Chrome of een op Chromium gebaseerde browser voor Bluetooth-ondersteuning.';

  @override
  String get scanner_enableBluetooth => 'Activeer Bluetooth';

  @override
  String get device_quickSwitch => 'Snelle overschakeling';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Statuscontrole';

  @override
  String get healthCheck_subtitle =>
      'Controleer de instellingen van de app en de radio';

  @override
  String get healthCheck_running => 'Instellingen controleren…';

  @override
  String get healthCheck_waitingForSync =>
      'De radio is nog aan het synchroniseren. De controle begint zodra dat klaar is.';

  @override
  String get healthCheck_noRadio =>
      'Er is geen radio verbonden, dus de radio-instellingen zijn niet gecontroleerd.';

  @override
  String get healthCheck_partial =>
      'Sommige radio-instellingen konden niet worden gelezen, dus deze resultaten zijn mogelijk niet actueel. Controleer het zo opnieuw.';

  @override
  String get healthCheck_allClear => 'Alles ziet er goed uit.';

  @override
  String get healthCheck_problems => 'Problemen';

  @override
  String get healthCheck_suggestions => 'Suggesties';

  @override
  String get healthCheck_tips => 'Tips';

  @override
  String healthCheck_passed(int count) {
    return 'Geslaagde controles: $count';
  }

  @override
  String get healthCheck_runAgain => 'Opnieuw controleren';

  @override
  String get healthCheck_fix => 'Oplossen';

  @override
  String get healthCheck_fixFailed =>
      'De wijziging is niet doorgevoerd. Controleer de verbinding met de radio en probeer het opnieuw.';

  @override
  String get healthCheck_openFailed =>
      'Die instellingenpagina kon niet worden geopend. Wijzig het in de instellingen van je apparaat.';

  @override
  String get healthCheck_hide => 'Niet meer tonen';

  @override
  String healthCheck_showHidden(int count) {
    return 'Verborgen bevindingen tonen: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Alles oplossen ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Deze wijzigingen doorvoeren?';

  @override
  String get healthCheck_promptTitle => 'Statuscontrole uitvoeren?';

  @override
  String get healthCheck_promptBody =>
      'Bekijk wat beter kan in de instellingen van de app en de radio, ook om minder meldingen te krijgen.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Bekijk wat beter kan in de instellingen van de app en de radio.';

  @override
  String get healthCheck_promptRun => 'Controle starten';

  @override
  String get healthCheck_promptLater => 'Niet nu';

  @override
  String get settings_title => 'Instellingen';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'TRAX-modus staat aan';

  @override
  String get trax_isOff => 'TRAX-modus staat uit';

  @override
  String get trax_intro =>
      'Zet je radio op de frequentie van de groep. Het gewone mesh hoort je niet tot je TRAX verlaat.';

  @override
  String get trax_now => 'Nu';

  @override
  String get trax_inTrax => 'In TRAX-modus';

  @override
  String get trax_repeatOn => 'Off-Grid Herhalen aan';

  @override
  String get trax_savedNote => '‘TRAX verlaten’ zet je instellingen terug.';

  @override
  String trax_until(String time) {
    return 'Tot $time';
  }

  @override
  String get trax_noEnd =>
      'Stel het einde van de tocht in bij TRAX-instellingen.';

  @override
  String get trax_tellsNot => 'Laat het de groep niet weten.';

  @override
  String get trax_noChannel =>
      'Kies een tochtkanaal bij TRAX-instellingen, of zet ‘De groep laten weten’ uit.';

  @override
  String get trax_trailhead =>
      'Wissel bij het startpunt, zodra de radio een GPS-positie heeft.';

  @override
  String get trax_settings => 'TRAX-instellingen';

  @override
  String get trax_switch => 'Naar TRAX wisselen';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gehoord op TRAX ($count): $names',
      zero: 'Nog niemand gehoord op TRAX',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Opnieuw controleren';

  @override
  String get trax_noSaved =>
      'Geen bewaarde instellingen op deze telefoon: ‘TRAX verlaten’ vraagt naar welke voorinstelling.';

  @override
  String get trax_leave => 'TRAX verlaten';

  @override
  String get trax_unsupported =>
      'De firmware van deze radio kan niet voor anderen doorgeven. Werk hem bij om de TRAX-modus te gebruiken.';

  @override
  String get trax_stepTelling => 'De groep laten weten…';

  @override
  String get trax_stepSwitching => 'Wisselen…';

  @override
  String get trax_stepChecking => 'Groepscheck versturen…';

  @override
  String get trax_stepLeaving => 'Verlaten…';

  @override
  String get trax_errorBusy => 'De radio is nog bezig. Probeer het zo opnieuw.';

  @override
  String get trax_errorRefused =>
      'De radio nam de instellingen niet over. Er is niets veranderd.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Deze radio kan niet doorgeven op $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'TRAX-bericht niet bevestigd. Laat het de groep op een andere manier weten.';

  @override
  String get trax_preset => 'Voorinstelling';

  @override
  String get trax_presetMesh => 'Die van het mesh';

  @override
  String get trax_presetLongRange => 'Groot bereik';

  @override
  String get trax_presetLongRangeHint =>
      'Reikt iets verder; berichten duren ~3× zo lang.';

  @override
  String get trax_tripChannel => 'Tochtkanaal';

  @override
  String get trax_tripChannelHint => 'Alleen privékanalen';

  @override
  String get trax_none => 'Geen';

  @override
  String get trax_tripEnds => 'Einde van de tocht';

  @override
  String get trax_notSet => 'Niet ingesteld';

  @override
  String get trax_tellGroup => 'De groep laten weten';

  @override
  String get trax_tellGroupHint =>
      'Plaatst een bericht in het tochtkanaal; anderen volgen met één tik.';

  @override
  String get trax_keepTrack => 'Mijn spoor bewaren';

  @override
  String get trax_keepTrackHint =>
      'Hoe ver je lijn teruggaat, voor jou en de tocht. Oudere delen worden op elke telefoon verwijderd.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours uur';
  }

  @override
  String get trax_keepTrackWeek => '1 week';

  @override
  String get trax_icon => 'Je pictogram';

  @override
  String get trax_iconHint => 'Zo zien de tochtleden je op de kaart.';

  @override
  String get trax_iconHike => 'Wandelen';

  @override
  String get trax_iconVehicle => 'Voertuig';

  @override
  String get trax_iconBoat => 'Boot';

  @override
  String get trax_iconMotorcycle => 'Motorfiets';

  @override
  String get trax_iconBicycle => 'Fiets';

  @override
  String get trax_iconAircraft => 'Vliegtuig';

  @override
  String get trax_iconCamp => 'Kamp';

  @override
  String trax_followBody(String name, String time) {
    return '$name is tot $time naar TRAX-modus gewisseld. Ook wisselen?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Zet je radio op $settings. Het gewone mesh hoort je niet tot je TRAX verlaat.';
  }

  @override
  String get trax_switchToo => 'Ook wisselen';

  @override
  String get trax_notNow => 'Niet nu';

  @override
  String trax_leaveBody(String name) {
    return '$name verlaat de TRAX-modus. Ook verlaten?';
  }

  @override
  String get trax_leaveToo => 'Ook verlaten';

  @override
  String get trax_stillOn => 'Nog in TRAX-modus. Verlaten?';

  @override
  String get trax_pickPreset => 'Terug naar welke voorinstelling?';

  @override
  String get trax_pickPresetHint =>
      'Deze telefoon heeft geen bewaarde instellingen voor deze radio: een andere telefoon heeft hem omgezet.';

  @override
  String trax_cardOn(String name) {
    return '$name is naar TRAX-modus gewisseld';
  }

  @override
  String trax_cardOff(String name) {
    return '$name verlaat de TRAX-modus';
  }

  @override
  String get trax_cardYouOn => 'Je bent naar TRAX-modus gewisseld';

  @override
  String get trax_cardYouOff => 'Je hebt de TRAX-modus verlaten';

  @override
  String get trax_youreOn => 'Je zit op TRAX';

  @override
  String get trax_ended => 'Afgelopen';

  @override
  String get trax_notificationText =>
      'Het gewone mesh hoort je niet. Open MeshTrax om de modus te verlaten.';

  @override
  String get trax_endedTitle => 'Je tocht is afgelopen';

  @override
  String get trax_endedText =>
      'Nog in TRAX-modus: het gewone mesh hoort je niet.';

  @override
  String get trip_members => 'Tochtleden';

  @override
  String get trip_pickChannel =>
      'Kies een tochtkanaal: wie daar iets plaatst, is lid.';

  @override
  String get trip_noPosts =>
      'Nog niemand heeft iets op het tochtkanaal geplaatst.';

  @override
  String get trip_notContact => 'Geen contact op deze radio';

  @override
  String get trip_canAsk => 'Kan je radio vragen';

  @override
  String get trip_addMember => 'Lid toevoegen';

  @override
  String get trip_askMyRadio => 'Leden mogen mijn radio vragen';

  @override
  String get trip_askMyRadioHint =>
      'Waar hij is, en zijn batterij. Zet gps aan. Stopt als je TRAX na de tocht verlaat.';

  @override
  String trip_shareOff(String setting) {
    return '$setting staat uit: leden kunnen niet vragen.';
  }

  @override
  String get trip_advertsHint =>
      'In TRAX-modus. Iedereen binnen bereik kan hem lezen.';

  @override
  String get trip_sosTitle => 'Een SOS laten klinken ondanks Niet storen?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on van $total op TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: nog niet gehoord';
  }

  @override
  String trip_asking(String name) {
    return '$name: radio wordt gevraagd…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: geen antwoord';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Je locatie gaat elke $minutes min naar de tocht.';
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
      'De firmware van deze radio kan je locatie niet naar de tocht sturen. Werk hem bij.';

  @override
  String get trax_locationsNoChannel =>
      'Kies een tochtkanaal in de TRAX-instellingen om locaties te delen.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: nog geen locatie';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Werk MeshTrax bij om $name te zien';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Werk MeshTrax bij om iemand op deze tocht te zien';

  @override
  String get trax_mayBeOld => 'mogelijk oud';

  @override
  String get trax_askTrack => 'Spoor opvragen';

  @override
  String trax_trackAsked(String time) {
    return 'Spoor gevraagd om $time';
  }

  @override
  String get trax_group => 'TRAX-groep';

  @override
  String get trax_tripChannelLocation =>
      'In TRAX-modus gaat je locatie naar dit kanaal.';

  @override
  String get map_lastHeard => 'Laatst gehoord';

  @override
  String get map_fromYou => 'Vanaf jou';

  @override
  String get map_heading => 'Koers';

  @override
  String get map_speed => 'Snelheid';

  @override
  String get map_notMoving => 'Staat stil';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'sinds $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Staat $minutes min stil';
  }

  @override
  String get map_elevation => 'Hoogte';

  @override
  String get map_radioBattery => 'Batterij van de radio';

  @override
  String get settings_deviceInfo => 'Apparateninformatie';

  @override
  String get settings_appSettings => 'App Instellingen';

  @override
  String get settings_appSettingsSubtitle =>
      'Notificaties, berichten en kaartinstellingen';

  @override
  String get settings_nodeSettings => 'Node Instellingen';

  @override
  String get settings_nodeName => 'Nodenaam';

  @override
  String get settings_nodeNameNotSet => 'Niet ingesteld';

  @override
  String get settings_nodeNameHint => 'Voer nodenaam in';

  @override
  String get settings_nodeNameUpdated => 'Naam bijgewerkt';

  @override
  String get blePin_title => 'Bluetooth-PIN';

  @override
  String get blePin_default => 'Standaard van de radio';

  @override
  String get blePin_defaultSubtitle =>
      'Willekeurig op het scherm, of 123456 als hij er geen heeft';

  @override
  String get blePin_fixed => 'Vaste PIN';

  @override
  String get blePin_hint => '6 cijfers';

  @override
  String get blePin_noLeadingZero => 'Mag niet met 0 beginnen';

  @override
  String get blePin_rebootNote => 'De radio gebruikt deze na een herstart.';

  @override
  String get blePin_saved =>
      'PIN opgeslagen. De radio gebruikt deze na een herstart.';

  @override
  String get blePin_failed => 'Kon de PIN niet opslaan';

  @override
  String get bleName_title => 'Bluetooth-naam';

  @override
  String get bleName_label => 'Naam';

  @override
  String get bleName_help =>
      'De naam die deze radio toont als je hem via Bluetooth zoekt. Laat leeg voor de standaardnaam van de radio. De radio gebruikt deze na een herstart. Een radio met een zelfgekozen naam verschijnt bij het scannen alleen met de filterknop aan.';

  @override
  String get bleName_badChars => 'Een naam mag geen [ ] \\ : , ? of * bevatten';

  @override
  String get bleName_tooLong => 'Die naam is te lang';

  @override
  String get bleName_saved =>
      'Naam opgeslagen. De radio gebruikt deze na een herstart.';

  @override
  String get bleName_failed => 'De radio nam de naam niet over';

  @override
  String get buzzer_title => 'Zoemer';

  @override
  String get buzzer_subtitle =>
      'De radio piept bij een bericht zolang er geen app mee verbonden is';

  @override
  String get buzzer_failed => 'De radio heeft de zoemer niet aangepast';

  @override
  String get settings_radioSettings => 'Radio Instellingen';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frequentie, vermogen, spredfactor';

  @override
  String get settings_traxSettingsSubtitle =>
      'Off-grid voorinstelling, tochtkanaal, einde van de tocht';

  @override
  String get settings_radioSettingsUpdated => 'Radio instellingen bijgewerkt';

  @override
  String get settings_location => 'Locatie';

  @override
  String get settings_locationSubtitle => 'GPS coördinaten';

  @override
  String get settings_locationUpdated => 'Locatie bijgewerkt';

  @override
  String get settings_locationBothRequired =>
      'Voer zowel breedte- als lengtegraad in.';

  @override
  String get settings_locationInvalid =>
      'Ongeldige breedtegraad of lengtegraad.';

  @override
  String get settings_locationGPSEnable => 'GPS inschakelen';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Activeer automatisch locatieupdates via GPS.';

  @override
  String get settings_latitude => 'Breedtegraad';

  @override
  String get settings_longitude => 'Lengtegraad';

  @override
  String get settings_contactSettings => 'Contactinstellingen';

  @override
  String get settings_contactSettingsSubtitle =>
      'Instellingen voor het toevoegen van contacten';

  @override
  String get settings_privacyMode => 'Privacy Mode';

  @override
  String get settings_privacyModeSubtitle =>
      'Naam/locatie verbergen in advertenties';

  @override
  String get settings_privacyModeToggle =>
      'Schakel privacy modus in om je naam en locatie in advertenties te verbergen.';

  @override
  String get settings_privacyModeEnabled => 'Privacy modus is ingeschakeld';

  @override
  String get settings_privacyModeDisabled => 'Privacy modus is uitgeschakeld';

  @override
  String get settings_privacy => 'Privacyinstellingen';

  @override
  String get settings_privacySubtitle =>
      'Beheer welke informatie wordt gedeeld';

  @override
  String get settings_privacySettingsDescription =>
      'Kies welke informatie uw apparaat deelt met anderen';

  @override
  String get settings_denyAll => 'Weiger alles';

  @override
  String get settings_allowByContact => 'Toestaan op basis van contactvlaggen';

  @override
  String get settings_allowAll => 'Alles toestaan';

  @override
  String get settings_telemetryBaseMode => 'Telemetrie-basismodus';

  @override
  String get settings_telemetryLocationMode => 'Telemetrie-locatiemodus';

  @override
  String get settings_telemetryEnvironmentMode => 'Telemetrie-omgevingsmodus';

  @override
  String get settings_advertLocation => 'Advertentielocatie';

  @override
  String get settings_advertLocationSubtitle =>
      'Locatie opnemen in advertentie';

  @override
  String get settings_telemetryModeUpdated => 'Telemetrie-modus bijgewerkt';

  @override
  String get settings_actions => 'Acties';

  @override
  String get settings_sendAdvertisement => 'Verzend Advertentie';

  @override
  String get settings_sendAdvertisementSubtitle => 'Nu aanwezigheid uitzenden';

  @override
  String get settings_advertisementSent => 'Advertentie verzonden';

  @override
  String get settings_syncTime => 'Tijd Synchroniseren';

  @override
  String get settings_syncTimeSubtitle =>
      'Stel de apparaatklok in op de tijd van de telefoon.';

  @override
  String get settings_timeSynchronized => 'Tijdsynchronisatie';

  @override
  String get settings_refreshContacts => 'Contacten vernieuwen';

  @override
  String get settings_refreshContactsSubtitle =>
      'Contactlijst opnieuw laden van het apparaat';

  @override
  String get settings_rebootDevice => 'Apparaat opnieuw opstarten';

  @override
  String get settings_rebootDeviceSubtitle => 'Herstart het MeshCore-apparaat';

  @override
  String get settings_rebootDeviceConfirm =>
      'Ben je er zeker van dat je het apparaat opnieuw wilt opstarten? Je wordt losgekoppeld.';

  @override
  String get settings_debug => 'Debug';

  @override
  String get settings_bleDebugLog => 'BLE Debug Log';

  @override
  String get settings_bleDebugLogSubtitle =>
      'BLE commando\'s, antwoorden en ruwe data';

  @override
  String get settings_appDebugLog => 'App Debug Log';

  @override
  String get settings_appDebugLogSubtitle => 'Toepassingsdebugberichten';

  @override
  String get settings_exportDatabase => 'Berichtendatabase exporteren';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Een kopie van alle chats en contacten, voor foutopsporing. Houd deze privé.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Database opgeslagen in: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Exporteren mislukt: $error';
  }

  @override
  String get settings_about => 'Over';

  @override
  String get remoteBench_pill => 'Testbank op afstand';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'MeshTrax Source Project 2024';

  @override
  String get settings_aboutDescription =>
      'Een open-source Flutter client voor MeshCore LoRa mesh netwerkapparaten.';

  @override
  String get settings_reportBug => 'Bug melden';

  @override
  String get settings_reportBugSubtitle => 'Opent een bugmelding op GitHub';

  @override
  String get settings_infoName => 'Naam';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Batterij';

  @override
  String get settings_infoPublicKey => 'Openbare Sleutel';

  @override
  String get settings_infoContactsCount => 'Aantal Contacten';

  @override
  String get settings_infoChannelCount => 'Aantal Kanalen';

  @override
  String get settings_presets => 'Presets';

  @override
  String get settings_presetSaveAs => 'Opslaan als preset';

  @override
  String get settings_presetName => 'Naam';

  @override
  String get settings_presetNameTaken => 'Er is al een preset met die naam';

  @override
  String get settings_presetDelete => 'Preset verwijderen';

  @override
  String get settings_frequency => 'Frequentie (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2500,0';

  @override
  String get settings_frequencyInvalid => 'Ongeldige frequentie (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Bandbreedte';

  @override
  String get settings_spreadingFactor => 'Spreadsnelheid';

  @override
  String get settings_codingRate => 'Codeertarief';

  @override
  String get settings_txPower => 'TX-Vermogen (dBm)';

  @override
  String get settings_txPowerInvalid => 'Ongeldige TX-vermogen';

  @override
  String get settings_clientRepeat => 'Off-Grid Herhalen';

  @override
  String get settings_clientRepeatSubtitle =>
      'Laat dit apparaat de berichten van andere apparaten doorsturen.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Om een signaal buiten het netwerk te versturen, zijn frequenties van 433, 869 of 918 MHz vereist.';

  @override
  String settings_error(String message) {
    return 'Fout: $message';
  }

  @override
  String get appSettings_title => 'App Instellingen';

  @override
  String get appSettings_appearance => 'Uiterlijk';

  @override
  String get appSettings_theme => 'Thema';

  @override
  String get appSettings_themeSystem => 'Standaardinstelling';

  @override
  String get appSettings_themeLight => 'Licht';

  @override
  String get appSettings_themeDark => 'Donker';

  @override
  String get appSettings_language => 'Taal';

  @override
  String get appSettings_languageSystem => 'Standaardinstelling';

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
  String get appSettings_languageRu => 'Russisch';

  @override
  String get appSettings_languageUk => 'Oekraïens';

  @override
  String get appSettings_enableMessageTracing => 'Berichttracking inschakelen';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Gedetailleerde routerings- en timing-metadata voor berichten weergeven';

  @override
  String get appSettings_senderNameColors => 'Kleurrijke afzendernamen';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Geef elke afzender in een kanaal een eigen naamkleur. Uit gebruikt de themakleur voor iedereen.';

  @override
  String get appSettings_mutedCount => 'Aantal ongelezen bij gedempte chats';

  @override
  String get colorName_red => 'Rood';

  @override
  String get colorName_grey => 'Grijs';

  @override
  String get colorName_blue => 'Blauw';

  @override
  String get colorName_teal => 'Blauwgroen';

  @override
  String get colorName_green => 'Groen';

  @override
  String get colorName_amber => 'Amber';

  @override
  String get colorName_orange => 'Oranje';

  @override
  String get colorName_pink => 'Roze';

  @override
  String get colorName_purple => 'Paars';

  @override
  String get colorName_indigo => 'Indigo';

  @override
  String get colorName_brown => 'Bruin';

  @override
  String get appSettings_showTextFormatting => 'Tekstopmaak tonen';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown in berichten: **vet**, *cursief*, ||spoilers||, koppen, lijsten en links. Andere MeshCore-apps tonen de ruwe tekens.';

  @override
  String get appSettings_notifications => 'Notificaties';

  @override
  String get appSettings_enableNotifications => 'Notificaties inschakelen';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Ontvang meldingen voor berichten en advertenties';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Toestemming tot notificaties geweigerd';

  @override
  String get appSettings_notificationsEnabled =>
      'Notificaties zijn ingeschakeld';

  @override
  String get appSettings_notificationsDisabled =>
      'Notificaties zijn uitgeschakeld';

  @override
  String get appSettings_messageNotifications => 'Berichtnotificaties';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Toon notificatie bij het ontvangen van nieuwe berichten';

  @override
  String get appSettings_channelMessageNotifications =>
      'Kanaal Bericht Meldingen';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Toon notificatie bij het ontvangen van kanaalberichten';

  @override
  String get appSettings_advertisementNotifications => 'Advertentie-meldingen';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Toon notificatie wanneer nieuwe nodes worden ontdekt';

  @override
  String get appSettings_messaging => 'Berichten';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Max. pogingen directe berichten';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Verzendpogingen voordat een direct bericht of een bericht in een ruimte als mislukt wordt gemarkeerd. Bekende routes krijgen de eerste pogingen; de rest gaat als flood.';

  @override
  String get appSettings_messageWaitLimit => 'Wachten op een repeater';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Hoe lang een direct bericht wacht op een repeater die je radio hoort, voordat het mislukt.';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count min';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count u';
  }

  @override
  String get appSettings_maxChannelMessageRetries =>
      'Max. herhaalpogingen kanaalberichten';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Zo vaak wordt het opnieuw geprobeerd tot er minstens één herhaling gehoord wordt';

  @override
  String get appSettings_heardCheck =>
      'Verzendingen controleren bij waarnemers';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Vraag een waarnemersserver of een kanaalbericht is gehoord voordat het opnieuw wordt verzonden';

  @override
  String get appSettings_heardServer => 'Waarnemersserver';

  @override
  String get appSettings_heardServerNotSet => 'Niet ingesteld';

  @override
  String get appSettings_heardServerAbout =>
      'Waarnemers zijn radio\'s die aan een server melden wat ze horen. MeshTrax stuurt die server een vingerafdruk van elk kanaalbericht dat je verstuurt, nooit de tekst. De server ziet je internetadres en wanneer je verstuurde.';

  @override
  String get appSettings_heardServerOther => 'Ander adres';

  @override
  String get appSettings_heardServerAddress => 'Serveradres';

  @override
  String get appSettings_heardServerChecking => 'Server controleren…';

  @override
  String get appSettings_heardServerNoAnswer => 'Geen antwoord van dit adres';

  @override
  String get appSettings_heardServerSaveAnyway => 'Toch opslaan';

  @override
  String get appSettings_heardServerAnswered => 'De server antwoordde';

  @override
  String get appSettings_heardServerMovedTitle => 'Waarnemersserver gewijzigd';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'De waarnemersserver van Noord-Californië is verhuisd naar $server. MeshTrax controleert je verzendingen nu daar. Verder verandert er niets.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gehoord door $count waarnemers',
      one: 'Gehoord door 1 waarnemer',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'direct';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'via $count repeaters',
      one: 'via 1 repeater',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Batterij';

  @override
  String get appSettings_batteryChemistry => 'Batterijchemie';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Instellen per apparaat ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Verbind met een apparaat om te selecteren';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6-3,65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_mapDisplay => 'Kaartweergave';

  @override
  String get appSettings_showRepeaters => 'Toon Repeaters';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Toon repeaternodes op de kaart';

  @override
  String get appSettings_showChatNodes => 'Chat Nodes tonen';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Chatnodes weergeven op de kaart';

  @override
  String get appSettings_showOtherNodes => 'Toon Andere Nodes';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Toon andere nodetypes op de kaart';

  @override
  String get appSettings_timeFilter => 'Filter op tijd';

  @override
  String get appSettings_timeFilterShowAll => 'Alle nodes tonen';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Toon nodes van de laatste $hours uur';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filter tijd op kaart';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Toon nodes ontdekt binnen:';

  @override
  String get appSettings_allTime => 'Altijd';

  @override
  String get appSettings_lastHour => 'Afgelopen uur';

  @override
  String get appSettings_last6Hours => 'Afgelopen 6 uur';

  @override
  String get appSettings_last24Hours => 'Afgelopen 24 uur';

  @override
  String get appSettings_lastWeek => 'Afgelopen week';

  @override
  String get appSettings_unitsTitle => 'Eenheden';

  @override
  String get appSettings_unitsMetric => 'Metrisch (m / km)';

  @override
  String get appSettings_unitsImperial => 'Imperiaal (ft / mi)';

  @override
  String get appSettings_debugCard => 'Debug';

  @override
  String get appSettings_appDebugLogging => 'App Debuggen Loggen';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Log app debugberichten voor probleemoplossing';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'App debug logging is ingeschakeld';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'App debug logging is uitgeschakeld';

  @override
  String get appSettings_incrementalContactSync =>
      'Incrementele contactsynchronisatie';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Vraag bij opnieuw verbinden de radio alleen om contacten die sinds de vorige keer zijn gewijzigd';

  @override
  String get contacts_title => 'Contacten';

  @override
  String get contacts_noContacts => 'Nog geen contacten.';

  @override
  String get contacts_shareMyQrCode => 'Mijn QR-code delen';

  @override
  String get contacts_shareQrCodeDesc =>
      'Laat anderen scannen om je als contact toe te voegen';

  @override
  String get contacts_contactsWillAppear =>
      'Contacten verschijnen wanneer apparaten zich aanbieden.';

  @override
  String get contacts_unread => 'Ongelezen';

  @override
  String get contacts_searchContactsNoNumber => 'Zoek contacten...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Zoek contacten...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Zoek $number$str favorieten...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Zoek $number$str gebruikers...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Zoek $number$str Repeaters...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Zoek $number$str Room servers...';
  }

  @override
  String get contacts_noUnreadContacts => 'Geen ongelezen contacten';

  @override
  String get contacts_noContactsFound => 'Geen contacten of groepen gevonden.';

  @override
  String get contacts_deleteContact => 'Verwijder Contact';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Weet je zeker dat je $contactName wilt verwijderen?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Contact $contactName verwijderd.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Verwijderen van $contactName mislukt.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Geen contacten die aan het filter voldoen.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Verwijder $contactName uit de contacten?';
  }

  @override
  String get contacts_manageRepeater => 'Beheer Repeater';

  @override
  String get contacts_manageRoom => 'Beheer Ruimte Server';

  @override
  String get contacts_roomLogin => 'Ruimte Inloggen';

  @override
  String get contacts_openChat => 'Open Chat';

  @override
  String get contacts_editGroup => 'Groep bewerken';

  @override
  String get contacts_deleteGroup => 'Groep verwijderen';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Verwijder $groupName?';
  }

  @override
  String get contacts_newGroup => 'Nieuwe Groep';

  @override
  String get contacts_groupName => 'Groepnaam';

  @override
  String get contacts_groupNameRequired => 'De groepnaam is verplicht.';

  @override
  String get contacts_groupNameReserved => 'Deze groepsnaam is gereserveerd';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'De groep \"$name\" bestaat al.';
  }

  @override
  String get contacts_filterContacts => 'Filters contacten...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Geen contacten matchen met uw filter';

  @override
  String get contacts_noMembers => 'Geen leden';

  @override
  String get contacts_lastSeenNow => 'Laatste keer gezien nu';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Laatst gezien $minutes minuten geleden';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Laast gezien 1 uur geleden';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Laast gezien $hours uur geleden';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Laatste bekeken 1 dag geleden';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Laast gezien $days dagen geleden';
  }

  @override
  String get contact_info => 'Contactinformatie';

  @override
  String get contact_settings => 'Contactinstellingen';

  @override
  String get contact_telemetry => 'Telemetrie';

  @override
  String radioAsk_title(String name) {
    return 'Radio van $name vragen';
  }

  @override
  String get radioAsk_menuSubtitle => 'Werkt ook als hun telefoon uit staat';

  @override
  String get radioAsk_waiting => 'Wacht op een andere vraag';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Vragen… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Opnieuw controleren… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Controleert opnieuw om $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Radio van $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Geen gps-positie';

  @override
  String get radioAsk_noFix => 'Misschien oud: geen gps-fix';

  @override
  String get radioAsk_unchanged => 'Misschien oud: geen verandering in 1 min';

  @override
  String get radioAsk_notChecked => 'Tweede vraag mislukt';

  @override
  String get radioAsk_noAnswer => 'Geen antwoord';

  @override
  String get radioAsk_showOnMap => 'Op de kaart tonen';

  @override
  String get radioAsk_askAgain => 'Opnieuw vragen';

  @override
  String get radioAsk_trackAsked =>
      'Ook hun telefoon is om hun spoor gevraagd; dat verschijnt op de kaart.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Radio van $name · $time';
  }

  @override
  String get contact_nickname => 'Bijnaam';

  @override
  String get contact_fullName => 'Volledige naam';

  @override
  String get contact_note => 'Notitie';

  @override
  String get contact_nameAndNoteHint =>
      'Blijft op dit apparaat en in back-ups van de radio. Wordt nooit verzonden.';

  @override
  String get contact_lastSeen => 'Laatst gezien';

  @override
  String get contact_clearChat => 'Chat leegmaken';

  @override
  String get contact_teleBase => 'Telemetrie_basis';

  @override
  String get contact_teleBaseSubtitle =>
      'Sta delen van batterij niveau en basis telemetrie toe';

  @override
  String get contact_teleLoc => 'Telemetrielocatie';

  @override
  String get contact_teleLocSubtitle => 'Locatiegegevens delen toestaan';

  @override
  String get contact_teleEnv => 'Telemetrieomgeving';

  @override
  String get contact_teleEnvSubtitle => 'Delen van omgevingsensordata toestaan';

  @override
  String get contacts_publicKey => 'Openbare sleutel';

  @override
  String get channels_title => 'Kanaal';

  @override
  String get channels_noChannelsConfigured => 'Geen kanalen geconfigureerd';

  @override
  String get channels_addPublicChannel => 'Maak Open Kanaal';

  @override
  String get channels_searchChannels => 'Zoek kanalen...';

  @override
  String get channels_noChannelsFound => 'Geen kanalen gevonden';

  @override
  String channels_channelIndex(int index) {
    return 'Kanaal $index';
  }

  @override
  String get channels_hashtagChannel => 'Hashtag kanaal';

  @override
  String get channels_public => 'Openbaar';

  @override
  String get channels_private => 'Privé';

  @override
  String get channels_publicChannel => 'Open kanaal';

  @override
  String get channels_privateChannel => 'Private kanaal';

  @override
  String get channels_editChannel => 'Kanaal bewerken';

  @override
  String get channels_shareChannel => 'Kanaal delen';

  @override
  String get channels_shareChannelInstructions =>
      'Scan de QR-code om het kanaal toe te voegen.';

  @override
  String get channels_secretKey => 'Geheime sleutel';

  @override
  String get channels_meshcoreUri => 'MeshCore-URI';

  @override
  String get channels_shareChannelWarning =>
      'Let op: iedereen die deze QR-code scant, krijgt toegang tot dit kanaal.';

  @override
  String get channels_muteChannel => 'Kanaal dempen';

  @override
  String get channels_unmuteChannel => 'Kanaal dempen opheffen';

  @override
  String get channels_deleteChannel => 'Kanaal verwijderen';

  @override
  String channels_deleteChannelConfirm(String name) {
    return '\"$name\" en alle berichten verwijderen? Dit kan niet worden teruggedraaid.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Kan kanaal $name niet verwijderen';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Kanaal \"$name\" verwijderd';
  }

  @override
  String get channels_addChannel => 'Kanaal toevoegen';

  @override
  String get channels_channelIndexLabel => 'Kanaalindex';

  @override
  String get channels_channelName => 'Kanaalnaam';

  @override
  String get channels_usePublicChannel => 'Gebruik Open Kanaal';

  @override
  String get channels_standardPublicPsk => 'Standaard open PSK';

  @override
  String get channels_generateRandomPsk => 'Willekeurige PSK genereren';

  @override
  String get channels_addChannelConfirmation =>
      'Wil je het volgende kanaal toevoegen?';

  @override
  String get channels_noAvailableChannelSlots => 'Geen vrije kanaalplaatsen.';

  @override
  String get appSettings_mentionNotifications => 'Meldingen bij vermelding';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Als iemand je vermeldt of op je reageert — ook in gedempte kanalen';

  @override
  String notification_mentionIn(String channelName) {
    return 'Vermelding in $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Kanaal \"$name\" toegevoegd';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Bewerk Kanaal $index';
  }

  @override
  String get channels_smazCompression => 'SMAZ compressie';

  @override
  String channels_channelUpdated(String name) {
    return 'Kanaal \"$name\" is bijgewerkt';
  }

  @override
  String get channels_sortBy => 'Sorteren door';

  @override
  String get channels_sortManual => 'Handmatig';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Recent berichten';

  @override
  String get channels_sortUnread => 'Ongelezen';

  @override
  String get channels_createPrivateChannel => 'PrivéKanaal Aanmaken';

  @override
  String get channels_createPrivateChannelDesc =>
      'Beveiligd met een geheime sleutel.';

  @override
  String get channels_joinPublicChannel => 'Publiek Kanaal Toetreden';

  @override
  String get channels_joinPublicChannelDesc =>
      'Iedereen kan toetreden tot dit kanaal.';

  @override
  String get channels_scanQrCode => 'Scan een QR-code';

  @override
  String get channels_scanQrCodeComingSoon => 'Komt later';

  @override
  String get channels_keepCapitals => 'Hoofdletters behouden';

  @override
  String get chat_noMessages => 'Nog geen berichten.';

  @override
  String get chat_sendMessage => 'Verzend bericht';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Verstuur een bericht naar $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Een bericht sturen om te beginnen';

  @override
  String get chat_originalMessageNotFound => 'Originele bericht niet gevonden';

  @override
  String chat_replyingTo(String name) {
    return 'Reageren op $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Reageer op $name';
  }

  @override
  String get chat_location => 'Locatie';

  @override
  String get common_copiedToClipboard => 'Gekopieerd naar klembord';

  @override
  String get common_copyToClipboard => 'Kopiëren naar klembord';

  @override
  String get chat_typeMessage => 'Type een bericht...';

  @override
  String get chat_searchMessages => 'Berichten zoeken';

  @override
  String get chat_searchNoMatches => 'Geen resultaten';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Bericht is te lang (max $maxBytes bytes).';
  }

  @override
  String get chat_messageCopied => 'Bericht gekopieerd';

  @override
  String get chat_copyPath => 'Pad kopiëren';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hops',
      one: '1 hop',
    );
    return '$sender → mij, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pad gekopieerd ($count hops)',
      one: 'Pad gekopieerd (1 hop)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Tekst selecteren';

  @override
  String get chat_messageDeleted => 'Bericht verwijderd';

  @override
  String get chat_sendGif => 'GIF verzenden';

  @override
  String get chat_reply => 'Reageren';

  @override
  String get chat_newMessages => 'NIEUWE BERICHTEN';

  @override
  String get chat_addReaction => 'Reactie toevoegen';

  @override
  String get chat_mention => 'Vermelden';

  @override
  String get dmChannel_menuLabel => 'Direct bericht';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'DM sturen naar $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Controleer de sleutel en wanneer het contact het laatst gezien is — namen zijn niet uniek.';

  @override
  String get dmChannel_warningTitle => 'Is dit echt de juiste persoon?';

  @override
  String get dmChannel_warningBody =>
      'Namen in kanalen kiest iedereen zelf en iedereen kan ze nabootsen. Controleer bij gevoelige zaken eerst op een andere manier de openbare sleutel van dit contact.';

  @override
  String get dmChannel_dontShowAgain => 'Niet meer tonen';

  @override
  String get batterySleep_title => 'MeshTrax actief houden';

  @override
  String get batterySleep_bodySamsung =>
      'Samsung-telefoons zetten apps in slaapstand om batterij te sparen, waardoor je radio wordt losgekoppeld. Open Instellingen → Apps → MeshTrax → Batterij en kies Onbeperkt. Controleer ook Batterij → Limieten voor achtergrondgebruik en zorg dat MeshTrax niet bij Apps in slaapstand of Apps in diepe slaapstand staat.';

  @override
  String get batterySleep_bodyGeneric =>
      'Je telefoon kan MeshTrax op de achtergrond stoppen om batterij te sparen, waardoor je radio wordt losgekoppeld. Open de batterij-instellingen en zet MeshTrax op Onbeperkt (of Geen beperkingen). Op sommige telefoons moet je ook Autostart voor MeshTrax aanzetten.';

  @override
  String get batterySleep_openSettings => 'Instellingen openen';

  @override
  String get batterySleep_notNow => 'Niet nu';

  @override
  String get batterySleep_settingsTile =>
      'MeshTrax op de achtergrond actief houden';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Voorkom dat de batterijbesparing van de telefoon MeshTrax in slaapstand zet';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Nog geen DM mogelijk naar $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Je hebt hun sleutel nog niet, en zij hebben de jouwe nodig om te antwoorden — sleutels gaan alleen mee in advertenties. “Mijn advertentie sturen” zendt de jouwe direct vanaf hier uit. “Vragen in kanaal” zet een verzoek in het berichtvak dat je zelf verstuurt.';

  @override
  String get dmChannel_askInChannel => 'Vragen in kanaal';

  @override
  String get dmChannel_sendMyAdvert => 'Mijn advertentie sturen';

  @override
  String get dmChannel_askText =>
      'stuur alsjeblieft een advertentie zodat ik je een DM kan sturen';

  @override
  String get dmChannel_watching =>
      'Wachten op hun advertentie — je krijgt hier een vraag zodra die binnenkomt.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name is nu bereikbaar';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Zoomniveau';

  @override
  String get common_reset => 'Herstellen';

  @override
  String get chat_reactionsTitle => 'Reacties';

  @override
  String get chat_reactionUnknownSender => 'Onbekend';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender reageerde op een bericht dat niet in deze chat staat';
  }

  @override
  String get chat_me => 'Mijn';

  @override
  String get emojiCategorySmileys => 'Emoji\'s';

  @override
  String get emojiCategoryGestures => 'Bewegingen';

  @override
  String get emojiCategoryHearts => 'Hartens';

  @override
  String get emojiCategoryObjects => 'Objecten';

  @override
  String get gifPicker_title => 'Kies een GIF';

  @override
  String get gifPicker_searchHint => 'Zoek GIFs...';

  @override
  String get gifPicker_poweredBy => 'Aangedreven door GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Geen GIFs gevonden';

  @override
  String get gifPicker_failedLoad => 'GIF\'s konden niet worden geladen';

  @override
  String get gifPicker_failedSearch => 'Zoeken mislukt';

  @override
  String get gifPicker_noInternet => 'Geen internetverbinding';

  @override
  String get debugLog_appTitle => 'App Debug Log';

  @override
  String get debugLog_bleTitle => 'BLE Debug Log';

  @override
  String get debugLog_copyLog => 'Kopieer log';

  @override
  String get debugLog_saveLog => 'Log opslaan als bestand';

  @override
  String get debugLog_saved => 'Log opgeslagen';

  @override
  String get debugLog_saveCancelled => 'Opslaan geannuleerd';

  @override
  String get debugLog_filterAll => 'Alles';

  @override
  String get debugLog_filterWarnings => 'Waarschuwingen';

  @override
  String get debugLog_filterErrors => 'Fouten';

  @override
  String get debugLog_clearLog => 'Log wissen';

  @override
  String get debugLog_copied => 'Debuglog gekopieerd';

  @override
  String get debugLog_bleCopied => 'BLE log gekopieerd';

  @override
  String get debugLog_noEntries => 'Nog geen debug logs beschikbaar.';

  @override
  String get debugLog_enableInSettings =>
      'Schakel app debug logging in de instellingen';

  @override
  String get debugLog_frames => 'Ramen';

  @override
  String get debugLog_rawLogRx => 'Raw Log-RX';

  @override
  String get debugLog_noBleActivity => 'Geen BLE-activiteit nog.';

  @override
  String debugFrame_length(int count) {
    return 'Frame Lengte: $count bytes';
  }

  @override
  String debugFrame_command(String value) {
    return 'Boodschap: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Bericht Frame:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Bestemming PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Tijdstempel: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Vlaggen: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Tekstdocumenttype: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI-commando';

  @override
  String get debugFrame_textTypePlain => 'Eenvoudig';

  @override
  String debugFrame_text(String text) {
    return '- Tekst: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex Dump:';

  @override
  String get chat_hopSingular => 'Hop';

  @override
  String get chat_hopPlural => 'hoppen';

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
  String get chat_setCustomPath => 'Stel aangepaste pad in';

  @override
  String get chat_fullPath => 'Volledige Pad';

  @override
  String get chat_pathDetailsNotAvailable =>
      'De paddetails zijn nog niet beschikbaar. Probeer een bericht te sturen om te vernieuwen.';

  @override
  String get chat_type => 'Typen';

  @override
  String get chat_path => 'Pad';

  @override
  String get chat_publicKey => 'Openbare Sleutel';

  @override
  String get chat_compressOutgoingMessages =>
      'Verzenden van uitgaande berichten comprimeren';

  @override
  String get chat_floodForced => 'Flood (afgedwongen)';

  @override
  String get chat_directForced => 'Direct (afgedwongen)';

  @override
  String chat_hopsForced(int count) {
    return '$count hops (afgedwongen)';
  }

  @override
  String get chat_floodAuto => 'Flood (auto)';

  @override
  String get chat_direct => 'Direct';

  @override
  String get chat_poiShared => 'Gedeelde POI';

  @override
  String chat_unread(int count) {
    return 'Nieuw: $count';
  }

  @override
  String get chat_openLink => 'Link openen?';

  @override
  String get chat_openLinkConfirmation =>
      'Wilt u deze link in uw browser openen?';

  @override
  String get chat_open => 'Openen';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Kan link niet openen: $url';
  }

  @override
  String get chat_invalidLink => 'Ongeldig linkformaat';

  @override
  String get map_noNodesWithLocation => 'Geen nodes met locatiegegevens';

  @override
  String get map_nodesNeedGps => 'Alleen nodes die GPS delen staan op de kaart';

  @override
  String map_nodesCount(int count) {
    return 'Nodes: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Spelden: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Repeater';

  @override
  String get map_room => 'Ruimte';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Verzenden als bericht (DM)';

  @override
  String get map_pinPrivate => 'Beveiligd (Privé)';

  @override
  String get map_pinPublic => 'Openbaar spikken';

  @override
  String get map_lastSeen => 'Laaste keer gezien';

  @override
  String get map_disconnectConfirm =>
      'Ben je er zeker van dat je verbinding met dit apparaat wilt verbreken?';

  @override
  String get map_from => 'Van';

  @override
  String get map_source => 'Bron';

  @override
  String get map_flags => 'Vlaggen';

  @override
  String get map_shareMarkerHere => 'Deel marker hier';

  @override
  String get map_lastKnown => 'Laatst bekend';

  @override
  String map_lastKnownAt(String time) {
    return 'Laatst bekend · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Vanaf je laatst bekende positie, mogelijk verouderd';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Vanaf je laatst bekende positie ($time), mogelijk verouderd';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Vanaf waar je om $time was';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Begint $distance van je startpunt, buiten elk gekaart pad';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax weet niets van afsluitingen, weggespoelde wegen of welke wegen 4x4 nodig hebben. Controleer de actuele toestand voor je vertrekt.';

  @override
  String route_dataDate(String date) {
    return 'Kaartgegevens van $date';
  }

  @override
  String get gps_lastKnown => 'Je laatst bekende positie, mogelijk verouderd';

  @override
  String gps_lastKnownAt(String time) {
    return 'Je laatst bekende positie ($time), mogelijk verouderd';
  }

  @override
  String get map_setAsMyLocation => 'Stel dit in als mijn locatie';

  @override
  String get map_pinLabel => 'Label vastzetten';

  @override
  String get map_label => 'Label';

  @override
  String get map_pointOfInterest => 'Interessepunt';

  @override
  String get map_sendToContact => 'Verzenden naar contact';

  @override
  String get map_sendToChannel => 'Verzenden naar kanaal';

  @override
  String get map_noChannelsAvailable => 'Geen kanalen beschikbaar';

  @override
  String get map_publicLocationShare => 'Openbare locatie delen';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Locatie delen in $channelLabel? Het is openbaar: iedereen kan het zien.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Verbind met een apparaat om markers te delen';

  @override
  String get map_filterNodes => 'Filter Nodes';

  @override
  String get map_chatNodes => 'Chatnodes';

  @override
  String get map_repeaters => 'Repeaters';

  @override
  String get map_otherNodes => 'Andere Nodes';

  @override
  String get map_showOverlaps => 'Herhalingssleutel overlapt';

  @override
  String get map_keyPrefix => 'Prefix sleutel';

  @override
  String get map_filterByKeyPrefix => 'Filteren op sleutelvoorgemeld';

  @override
  String get map_publicKeyPrefix => 'Openbare sleutelvoorgemeld';

  @override
  String get map_showDiscoveryContacts => 'Ontdek contacten weergeven';

  @override
  String get map_guessedLocation => 'Geroerde locatie';

  @override
  String get map_whichOne => 'Welke?';

  @override
  String get map_lastSeenTime => 'Laatste Bekeken Tijd';

  @override
  String get map_timeFilterPins =>
      'Spelden ouder dan ‘Laatste Bekeken Tijd’ verbergen';

  @override
  String get map_sharedPin => 'Gedeelde pin';

  @override
  String get map_joinRoom => 'Kamer Toetreden';

  @override
  String get map_manageRepeater => 'Beheer Repeater';

  @override
  String get map_tapToAdd =>
      'Tik op knooppunten om ze toe te voegen aan het pad';

  @override
  String get map_runTrace => 'Padeshulp traceren';

  @override
  String get map_runTraceWithReturnPath => 'Terugkeren op hetzelfde pad.';

  @override
  String get map_removeLast => 'Verwijder Laatste';

  @override
  String get map_pathTraceCancelled => 'Pad traceren geannuleerd';

  @override
  String get time_justNow => 'Net nu';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minuten geleden';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours uur geleden';
  }

  @override
  String time_daysAgo(int days) {
    return '$days dagen geleden';
  }

  @override
  String get time_hour => 'uur';

  @override
  String get time_hours => 'uren';

  @override
  String get time_day => 'dag';

  @override
  String get time_days => 'dagen';

  @override
  String get time_week => 'week';

  @override
  String get time_weeks => 'weken';

  @override
  String get time_month => 'maand';

  @override
  String get time_months => 'maanden';

  @override
  String get time_minutes => 'minuten';

  @override
  String get time_allTime => 'Alle tijd';

  @override
  String get dialog_disconnect => 'Verbinden verbreken';

  @override
  String get dialog_disconnectConfirm =>
      'Ben je er zeker van dat je verbinding met dit apparaat wilt verbreken?';

  @override
  String get login_repeaterLogin => 'Inloggen Repeater';

  @override
  String get login_roomLogin => 'Ruimte Inloggen';

  @override
  String get login_password => 'Wachtwoord';

  @override
  String get login_enterPassword => 'Wachtwoord invoeren';

  @override
  String get login_savePassword => 'Wachtwoord opslaan';

  @override
  String get login_autoLogin => 'Automatisch inloggen';

  @override
  String get login_autoLoggingIn => 'Inloggen met het opgeslagen wachtwoord…';

  @override
  String get login_cancelAutoLogin => 'Automatisch inloggen annuleren';

  @override
  String get login_savePasswordSubtitle =>
      'Het wachtwoord wordt veilig op dit apparaat opgeslagen.';

  @override
  String get login_repeaterDescription =>
      'Voer het wachtwoord van de repeater in om instellingen en status te openen.';

  @override
  String get login_roomDescription =>
      'Voer het wachtwoord van de kamer in om toegang te krijgen tot instellingen en status.';

  @override
  String get login_login => 'Inloggen';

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
    return 'Poging $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Inloggen… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Ingelogd';

  @override
  String get repeater_noAnswer => 'Geen antwoord';

  @override
  String login_failed(String error) {
    return 'Inloggen mislukt: $error';
  }

  @override
  String get login_failedMessage =>
      'Inloggen mislukt. Het wachtwoord is onjuist of de repeater is niet bereikbaar.';

  @override
  String get common_reload => 'Opnieuw laden';

  @override
  String get common_clear => 'Schoonmaken';

  @override
  String get path_hexPrefixInstructions =>
      'Voer 2-letter hex-voorgiffen voor elke hop in, gescheiden door komma\'s.';

  @override
  String get path_hexPrefixExample =>
      'Voorbeeld: A1,F2,3C (elke node gebruikt het eerste byte van zijn openbare sleutel)';

  @override
  String get path_helperMaxHops =>
      'Maximaal 64 sprongen. Elke prefix is 2 hexadecimale tekens (1 byte)';

  @override
  String get repeater_management => 'Beheer Repeaters';

  @override
  String get room_management => 'Beheer Server Kamer';

  @override
  String get repeater_guest => 'Informatie over herhalingsapparatuur';

  @override
  String get repeater_readOnly => 'Repeaterinformatie, alleen-lezen';

  @override
  String get room_guest => 'Informatie over de server';

  @override
  String get repeater_managementTools => 'Beheerfuncties';

  @override
  String get repeater_guestTools => 'Gastenfuncties';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Status, statistieken en buren bekijken';

  @override
  String get repeater_telemetry => 'Telemetry';

  @override
  String get repeater_telemetrySubtitle =>
      'Bekijk telemetrie van sensoren en systeemgegevens';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Verzend commando\'s naar de repeater';

  @override
  String get repeater_neighbors => 'Buren';

  @override
  String get repeater_neighborsSubtitle => 'Bekijk nul-hopsburen.';

  @override
  String get repeater_settings => 'Instellingen';

  @override
  String get repeater_settingsSubtitle => 'Configureer repeaterparameters';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Na het inloggen, klok synchroniseren';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatisch een \"klok synchroniseren\" bericht versturen na een succesvolle inlog.';

  @override
  String get repeater_statusTitle => 'Status repeater';

  @override
  String get repeater_refresh => 'Vernieuwen';

  @override
  String get repeater_statusRequestTimeout => 'Statusverzoek is uitgevallen.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Fout bij het laden van de status: $error';
  }

  @override
  String get repeater_systemInformation => 'Systeeminformatie';

  @override
  String get repeater_battery => 'Batterij';

  @override
  String get repeater_clockAtLogin => 'Tijd (bij aanmelden)';

  @override
  String get repeater_uptime => 'Beschikbaarheid';

  @override
  String get repeater_queueLength => 'Wachttijd';

  @override
  String get repeater_debugFlags => 'Debugvlaggen';

  @override
  String get repeater_radioStatistics => 'Radiostatistieken';

  @override
  String get repeater_lastRssi => 'Laatste RSSI';

  @override
  String get repeater_lastSnr => 'Laatste SNR';

  @override
  String get repeater_noiseFloor => 'Ruisvloer';

  @override
  String get repeater_txAirtime => 'TX-zendtijd';

  @override
  String get repeater_rxAirtime => 'RX-zendtijd';

  @override
  String get repeater_packetStatistics => 'Pakketstatistieken';

  @override
  String get repeater_sent => 'Verzonden';

  @override
  String get repeater_received => 'Ontvangen';

  @override
  String get repeater_duplicates => 'Duplicaat';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days dagen $hours uur $minutes minuten $seconds seconden';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Totaal: $total, Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Totaal: $total, Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Flood: $flood, Direct: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Totaal: $total';
  }

  @override
  String get repeater_settingsTitle => 'Repeaterinstellingen';

  @override
  String get repeater_basicSettings => 'Basisinstellingen';

  @override
  String get repeater_repeaterName => 'Repeaternaam';

  @override
  String get repeater_repeaterNameHelper => 'Weergavenaam voor deze repeater';

  @override
  String get repeater_ownerInfo => 'Eigenaarsgegevens';

  @override
  String get repeater_ownerInfoHelper =>
      'Wie hem beheert en hoe je die bereikt';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Vereist firmware 1.12 of nieuwer';

  @override
  String get repeater_adminPassword => 'Admin wachtwoord';

  @override
  String get repeater_adminPasswordHelper => 'Wachtwoord administratortoegang';

  @override
  String get repeater_guestPassword => 'Gast wachtwoord';

  @override
  String get repeater_guestPasswordHelper => 'Wachtwoord gasttoegen';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Leden loggen in en posten met dit wachtwoord';

  @override
  String get repeater_radioSettings => 'Radio Instellingen';

  @override
  String get repeater_frequencyMhz => 'Frequentie (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Bandbreedte';

  @override
  String get repeater_spreadingFactor => 'Spreidingsfactor';

  @override
  String get repeater_codingRate => 'Codeertarief';

  @override
  String get repeater_locationSettings => 'Locatie-instellingen';

  @override
  String get repeater_latitude => 'Breedtegraad';

  @override
  String get repeater_latitudeHelper => 'Graadseconden (bijv. 37.7749)';

  @override
  String get repeater_longitude => 'Lengtegraad';

  @override
  String get repeater_longitudeHelper => 'Graadseconden (bijv. -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Kenmerken';

  @override
  String get repeater_packetForwarding => 'Pakketdoorvoering';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Repeater instellen om pakketten door te sturen';

  @override
  String get repeater_guestAccess => 'Toegang voor Gasten';

  @override
  String get repeater_guestAccessSubtitle =>
      'Toegestane leesbeheer toegang voor gasten.';

  @override
  String get repeater_privacyMode => 'Privacymodus';

  @override
  String get repeater_privacyModeSubtitle =>
      'Naam/locatie verbergen in advertenties';

  @override
  String get repeater_advertisementSettings => 'Advertentie-instellingen';

  @override
  String get repeater_localAdvertInterval => 'Lokale Advertentie Interval';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minuten';
  }

  @override
  String get repeater_floodAdvertInterval => 'Flood Advertentie Interval';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours uur';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Versleutelde Advertentie Interval';

  @override
  String get repeater_dangerZone => 'Gevaarzone';

  @override
  String get repeater_rebootRepeater => 'Herstart Repeater';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Herstart het Repeaterapparaat';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Ben je er zeker van dat je deze repeater opnieuw wilt opstarten?';

  @override
  String get repeater_radioChangeTitle => 'Radio-instellingen wijzigen?';

  @override
  String get repeater_radioChangeBody =>
      'Ze gaan in als de repeater herstart. Daarna bereikt deze radio hem alleen met dezelfde instellingen.';

  @override
  String get repeater_regenerateIdentityKey =>
      'Identiteit sleutel opnieuw genereren';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Nieuwe publieke/private sleutelpaar genereren';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Dit genereert een nieuwe identiteit voor de repeater. Doorgaan?';

  @override
  String get repeater_eraseFileSystem => 'Verwijder Besturingssysteem';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formateer het bestandsysteem van de repeater';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'WAARSCHUWING: Dit zal alle gegevens op de repeater wissen. Dit kan niet worden teruggedraaid!';

  @override
  String get repeater_eraseSerialOnly =>
      'Verwijderen is alleen beschikbaar via de seriële console.';

  @override
  String repeater_commandSent(String command) {
    return 'Commando verzonden: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Fout bij het verzenden van de opdracht: $error';
  }

  @override
  String get repeater_confirm => 'Bevestigen';

  @override
  String get repeater_settingsSaved => 'Instellingen succesvol opgeslagen';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Fout bij het opslaan van de instellingen: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Basisinstellingen vernieuwen';

  @override
  String get repeater_refreshRadioSettings =>
      'Radiozender Instellingen Verversen';

  @override
  String get repeater_refreshTxPower => 'Nieuw laden TX-vermogen';

  @override
  String get repeater_refreshLocationSettings =>
      'Instellingen Locatie Vernieuwen';

  @override
  String get repeater_refreshPacketForwarding =>
      'Vernieuwen Pakket Doorversturing';

  @override
  String get repeater_refreshGuestAccess => 'Toegang Gast Vernieuwen';

  @override
  String get repeater_refreshPrivacyMode => 'Privacymode vernieuwen';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Instellingen Advertentie Bijwerken';

  @override
  String repeater_refreshed(String label) {
    return '$label is vernieuwd';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Fout bij het vernieuwen van $label';
  }

  @override
  String get repeater_cliTitle => 'Repeater CLI';

  @override
  String get repeater_debugNextCommand => 'Debug Volgende Commando';

  @override
  String get repeater_commandHelp => 'Help';

  @override
  String get repeater_clearHistory => 'Geschiedenis Verwijderen';

  @override
  String get repeater_noCommandsSent => 'Nog geen commando\'s verzonden.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Typ een opdracht hieronder of gebruik snelle commando\'s';

  @override
  String get repeater_enterCommandHint => 'Voer bevel in...';

  @override
  String get repeater_previousCommand => 'Vorige opdracht';

  @override
  String get repeater_nextCommand => 'Volgende opdracht';

  @override
  String get repeater_enterCommandFirst => 'Voer eerst een commando in';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI Commando Frame';

  @override
  String repeater_cliCommandError(String error) {
    return 'Fout: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Naam opvragen';

  @override
  String get repeater_cliQuickGetRadio => 'Radio-instellingen opvragen';

  @override
  String get repeater_cliQuickGetTx => 'TX opvragen';

  @override
  String get repeater_cliQuickNeighbors => 'Buren opvragen';

  @override
  String get repeater_cliQuickVersion => 'Versie opvragen';

  @override
  String get repeater_cliQuickAdvertise => 'Advertenties opvragen';

  @override
  String get repeater_cliQuickClock => 'Tijd opvragen';

  @override
  String get repeater_cliQuickClockSync => 'Kloksynchronisatie';

  @override
  String get repeater_cliQuickDiscovery => 'Ontdek Buren';

  @override
  String get repeater_cliQuickRepeatOn => 'Herhalen aan';

  @override
  String get repeater_cliQuickRepeatOff => 'Herhalen uit';

  @override
  String get repeater_cliHelpAdvert => 'Advertentie uitzenden';

  @override
  String get repeater_cliHelpReboot =>
      'Herstart het apparaat. (let op, je krijgt mogelijk een \'Timeout\', wat normaal is)';

  @override
  String get repeater_cliHelpClock =>
      'Toont de huidige tijd per apparaat\'s klok.';

  @override
  String get repeater_cliHelpPassword =>
      'Stelt een nieuw beheerderswachtwoord in voor het apparaat.';

  @override
  String get repeater_cliHelpVersion =>
      'Toont de apparaatversie en firmware-bouwdatum.';

  @override
  String get repeater_cliHelpClearStats =>
      'Reset verschillende statistiek-tellers naar nul.';

  @override
  String get repeater_cliHelpSetAf => 'Stelt de luchtvaartfactor in.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Activeert of deactiveert de repeater rol van deze node.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Kamervisie) Als \'aan\', dan wordt inloggen met een blanco wachtwoord toegestaan, maar kan niet naar de kamervisie Posten. (alleen lezen mogelijk).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Stelt het maximale aantal hops van een inkomend floodpakket in (indien >= max, wordt het pakket niet doorgestuurd)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Stelt de Interferentiewaarde (in dB) in. Standaardwaarde is 14. Stel in op 0 om het detecteren van kanaalinterferentie uit te schakelen.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Stelt het interval in om de Auto Gain Controller te resetten. Stel in op 0 om dit uit te schakelen.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Activeert of deactiveert de functie \'duplicate ACKs\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Stelt het timerinterval in minuten in om een lokale (zero-hop) advertentiepakket te versturen. Stel in op 0 om uit te schakelen.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Stelt het timerinterval in uren in om een floodadvertentiepakket te versturen. Stel in op 0 om dit uit te schakelen.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Stelt/past de gastenwacht aan of wijzigt deze. (voor herstelcontacten kunnen gastelogins de \"Get Stats\" verzoek verzenden)';

  @override
  String get repeater_cliHelpSetName => 'Stelt de advertentietitel in.';

  @override
  String get repeater_cliHelpSetLat =>
      'Stelt de breedtegraad van de advertentiekaart in. (graadrijssysteem)';

  @override
  String get repeater_cliHelpSetLon =>
      'Stelt de lengtegraad van de advertentiekaart in. (graadrijtjes)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Stelt volledig nieuwe radio parameters in en slaat deze op in de instellingen. Vereist een \"reboot\" commando om toe te passen.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Sets (experimenteel) basis (moet > 1 zijn voor effect) om een lichte vertraging toe te passen op ontvangen pakketten, gebaseerd op signaalsterkte/score. Stel op 0 om uit te schakelen.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Stelt een factor in werking die wordt vermenigvuldigd met de tijd op lucht voor een flood-mode pakket en met een willekeurig slot systeem, om de verzending ervan te vertragen (om de kans op botsingen te verminderen).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Vergelijkbaar met txdelay, maar voor het toepassen van een willekeurige vertraging bij het doorsturen van pakketten in directe modus.';

  @override
  String get repeater_cliHelpSetBridgeEnabled =>
      'Poort inschakelen/uitschakelen.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Verzend vertraging instellen voor pakketten.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Kies of de brug ontvangen pakketten of verzonden pakketten opnieuw moet versturen.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Stel de seriële link baudrate in voor rs232 bruggen.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Stel bridge-geheim in voor espnow bridges.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Stelt een aangepaste factor in om de gerapporteerde batterijspanning aan te passen (alleen ondersteund op selecte borden).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Stelt tijdelijke radio parameters in voor het opgegeven aantal minuten, en keert daarna terug naar de originele radio parameters. (wordt niet opgeslagen in de voorkeuren).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Wijzigt de ACL. Verwijder de overeenkomstige entry (door pubkey prefix) als \"permissions\" 0 is. Voeg een nieuwe entry toe als pubkey-hex volledig is en niet momenteel in de ACL staat. Update de entry door matching pubkey prefix. Toestemming bits variëren per firmware rol, maar de onderste 2 bits zijn: 0 (Gast), 1 (Alleen lezen), 2 (Lezen/schrijven), 3 (Admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Ontvang brugtype: geen, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Start pakketlogging naar het bestandssysteem.';

  @override
  String get repeater_cliHelpLogStop =>
      'Stoppen met het loggen van pakketten naar het bestandssysteem.';

  @override
  String get repeater_cliHelpLogErase =>
      'Verwijdert de pakketlogs uit het bestandssysteem.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Toont een lijst met andere repeater nodes die via nul-hop advertenties zijn gehoord. Elke regel is id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Verwijdert de eerste overeenkomende vermelding (via pubkey prefix (hex)) uit de lijst van buren.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'LET OP: dit is een speciale multi-command aanroep. Elke volgende opdracht is een regiortaak (uitgelijnd met spaties om de ouderhiërarchie aan te duiden, met minimaal één spatie). Beëindigd door een lege regel/opdracht te sturen.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Zoekt naar regio met gegeven naam voorvoegsel (of \"\" voor de globale scope). Antwoordt met \"-> regio-naam (ouder-naam) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Voegt of wijzigt een regio-definitie met de gegeven naam.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Verwijdert een regio-definitie met de gegeven naam. (moet exact overeenkomen en geen kindregio\'s hebben)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Stelt de \'F\'lood-toestemming in voor de opgegeven regio. (\'\' voor de globale/oude scope)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Verwijdert de \'F\'lood-toestemming voor de gegeven regio. (LET OP: op dit moment niet aanbevolen om dit op de globale/oude scope te gebruiken!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Antwoorden met de huidige \'thuis\'-regio. (Op dit moment nergens toegepast, gereserveerd voor toekomstig gebruik)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Stelt de \'thuis\'-regio in.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Bewaar de lijst/kaart van de regio\'s naar de opslag.';

  @override
  String get repeater_cliHelpGps =>
      'Geeft de status van de GPS. Wanneer de GPS uit staat, antwoordt het alleen met \"uit\", als het aan staat, antwoordt het met \"aan\", status, fix, sat count.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Schakel de GPS-standby aan/uit.';

  @override
  String get repeater_cliHelpGpsSync => 'Synchroniseer node met GPS-klok.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Stel de positie van de node vast als GPS-coördinaten en sla de voorkeuren op.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Geeft de locatie advertentieconfiguratie van de node:\n- none: locatie niet in advertenties opnemen\n- share: gps locatie delen (van SensorManager)\n- prefs: locatie adverteren die in de voorkeuren is opgeslagen';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Stelt advertentie locatie configuratie in.';

  @override
  String get repeater_cliHelpIntro =>
      'Tik op een commando om het in het invoerveld te zetten en vervang dan de delen tussen accolades. Tik op een get-knop om die instelling te lezen. Dit zijn de commando\'s van firmware 1.18; oudere firmware heeft ze misschien niet allemaal.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Voeding';

  @override
  String get repeater_cliSectionRegions => 'Regio\'s';

  @override
  String get repeater_cliSectionSensors => 'Sensoren';

  @override
  String get repeater_cliSectionRoom => 'Roomserver';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Verstuurt een advertentie die alleen radio\'s binnen direct bereik horen. Repeaters geven hem niet door.';

  @override
  String get repeater_cliHelpClockSync =>
      'Zet de klok van het apparaat op de tijd van je telefoon. De klok kan alleen vooruit.';

  @override
  String get repeater_cliHelpTime =>
      'Zet de klok op een Unix-tijd in seconden. De klok kan alleen vooruit.';

  @override
  String get repeater_cliHelpBoard =>
      'Toont de fabrikant en het model van het board.';

  @override
  String get repeater_cliHelpGetRole =>
      'Toont de rol van de firmware, zoals repeater of roomserver.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Toont de openbare sleutel van het apparaat.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Zet de klok terug naar mei 2024 en herstart. Gebruik dit als de klok voorloopt en voer daarna clock sync uit.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Zet het apparaat uit tot de knop wordt ingedrukt of de stroom eraf en er weer op gaat. shutdown doet hetzelfde.';

  @override
  String get repeater_cliHelpStartOta =>
      'Start een draadloze firmware-update, op boards die dat ondersteunen. Het antwoord vertelt hoe je verbinding maakt.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Plaatst een bericht in de ruimte vanaf de roomserver zelf.';

  @override
  String get repeater_cliHelpGetFreq => 'Toont de radiofrequentie in MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Stelt het LoRa-zendvermogen in dBm in. Het werkt meteen.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Stelt in welk deel van de tijd de radio mag zenden, in procenten. Het is de zendtijdfactor in andere eenheden.';

  @override
  String get repeater_cliHelpSetCad =>
      'Zet kanaalactiviteitsdetectie aan of uit: de radio luistert naar andere LoRa-signalen voordat hij zendt.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Zet extra ontvangstversterking aan of uit, op radio\'s die dat hebben.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Alleen LR2021-radio\'s: luistert ook naar maximaal drie extra spreidingsfactoren.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Stelt de eigenaarsgegevens in die het apparaat op verzoek samen met zijn naam en versie geeft. Gebruik | voor een nieuwe regel.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Zoals flood.max, maar voor floodpakketten die zonder regio worden verstuurd.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Zoals flood.max, maar voor advertenties. De standaard is 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Stelt in hoe streng de repeater floodpakketten weggooit die in een lus rondgaan. De standaard is minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Stelt in hoeveel bytes elke hop aan het pad van een pakket toevoegt: 0 voor 1 byte, 1 voor 2 bytes, 2 voor 3 bytes.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Vervangt de identiteit van het apparaat door deze privésleutel. Herstart om toe te passen. De oude identiteit gaat verloren, tenzij je de sleutel ervan hebt bewaard.';

  @override
  String get repeater_cliHelpPower =>
      'Toont de batterijspanning, en of USB, zonne-energie of een andere externe voeding is aangesloten.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Toont of energiebesparing aan staat.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Zet energiebesparing aan of uit. nRF52-boards besparen meteen, ESP32-boards na 2 minuten.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Toont of het board energiebeheer heeft.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Toont of het apparaat op externe voeding of op zijn batterij werkt.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Toont waarom het apparaat het laatst is opgestart en waarom het het laatst is uitgeschakeld.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Toont de batterijspanning toen het apparaat het laatst opstartte.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Toont de bootloaderversie, op nRF52-boards.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Vraagt repeaters in de buurt te antwoorden, om de burenlijst te vullen.';

  @override
  String get repeater_cliHelpRegions =>
      'Toont de regio\'s en welke flood toestaan (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Voegt regio\'s toe in één commando: elke naam komt onder de vorige. Schrijf name|parent om de volgende naam in plaats daarvan onder die bovenliggende regio te zetten.';

  @override
  String get repeater_cliHelpRegionList =>
      'Toont de regio\'s die flood toestaan (allowed) of niet (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Toont de standaardregio: die waarin de eigen floodpakketten van dit apparaat worden verstuurd.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Stelt de standaardregio in, of <null> voor geen. Een nieuwe naam wordt als regio toegevoegd. Meteen opgeslagen.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Toont GPS-details om problemen op te sporen.';

  @override
  String get repeater_cliHelpSensorList =>
      'Toont de sensorinstellingen van het board. Voeg een getal toe om verderop in de lijst te beginnen.';

  @override
  String get repeater_cliHelpSensorGet => 'Toont één sensorinstelling.';

  @override
  String get repeater_cliHelpSensorSet => 'Wijzigt één sensorinstelling.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Stelt het wifi-kanaal in voor ESP-NOW-bruggen.';

  @override
  String get repeater_commandsListTitle => 'Commandenlijst';

  @override
  String get repeater_commandsListNote =>
      'LET OP: voor de verschillende \"set ...\" commando\'s is er ook een \"get ...\" commando.';

  @override
  String get repeater_general => 'Algemeen';

  @override
  String get repeater_settingsCategory => 'Instellingen';

  @override
  String get repeater_bridge => 'Bruggen';

  @override
  String get repeater_logging => 'Logging';

  @override
  String get repeater_neighborsRepeaterOnly => 'Buren (Alleen repeaters)';

  @override
  String get repeater_regionNote =>
      'Regio-commando\'s zijn geïntroduceerd om regio-definities en permissies te beheren.';

  @override
  String get repeater_gpsManagement => 'Beheer GPS';

  @override
  String get repeater_gpsNote =>
      'De GPS-commando is geïntroduceerd om locatiegerelateerde onderwerpen te beheren.';

  @override
  String get telemetry_requestTimeout => 'Telemetryverzoek is uitgevallen.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Fout bij het laden van de telemetrie: $error';
  }

  @override
  String get telemetry_noData => 'Geen telemetriedata beschikbaar.';

  @override
  String telemetry_updated(String time) {
    return 'Bijgewerkt $time';
  }

  @override
  String get telemetry_thisRepeater => 'Deze repeater';

  @override
  String telemetry_sensor(int channel) {
    return 'Sensor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Luchtvochtigheid';

  @override
  String get telemetry_pressureLabel => 'Luchtdruk';

  @override
  String get telemetry_lightLabel => 'Licht';

  @override
  String get telemetry_batteryLabel => 'Batterij';

  @override
  String get telemetry_voltageLabel => 'Spanning';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU-temperatuur';

  @override
  String get telemetry_temperatureLabel => 'Temperatuur';

  @override
  String get telemetry_currentLabel => 'Huidig';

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
  String get neighbors_receivedData => 'Ontvangen Buurdata';

  @override
  String get neighbors_requestTimedOut =>
      'Buren vragen om tijdelijk uitgeschakeld.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Fout bij het laden van buren: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Repeatbburen';

  @override
  String get neighbors_noData => 'Geen gegevens van buren beschikbaar.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Onbekende $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Horen: $time geleden';
  }

  @override
  String get channelPath_title => 'Pakketpad';

  @override
  String get channelPath_viewMap => 'Kaart bekijken';

  @override
  String get channelPath_otherObservedPaths => 'Overige Waargenomen Paden';

  @override
  String get channelPath_repeaterHops => 'Repeater Hops';

  @override
  String get channelPath_noHopDetails =>
      'De details van de pakket zijn niet verstrekt.';

  @override
  String get channelPath_messageDetails => 'Details Bericht';

  @override
  String get channelPath_senderLabel => 'Afzender';

  @override
  String get channelPath_timeLabel => 'Tijd';

  @override
  String get channelPath_repeatsLabel => 'Repeats';

  @override
  String channelPath_pathLabel(int index) {
    return 'Pad $index';
  }

  @override
  String get channelPath_observedLabel => 'Waargenomen';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Waargenomen pad $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Geen locatiegegevens';

  @override
  String get channelPath_unknownPath => 'Onbekend';

  @override
  String get channelPath_floodPath => 'Flood';

  @override
  String get channelPath_directPath => 'Direct';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '$count over';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Te lang voor MeshTrax: gaat als standaardbericht';

  @override
  String get chat_standardMode => 'Standaard';

  @override
  String get chat_switchToStandard =>
      'Standaardberichten naar dit contact sturen';

  @override
  String get chat_switchToMeshTrax =>
      'MeshTrax-berichten naar dit contact sturen';

  @override
  String get chat_sentStandard => 'Standaardbericht';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Onderweg opgevangen, nog te gaan: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 van $total sprongen';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed van $total sprongen';
  }

  @override
  String get channelPath_mapTitle => 'Padkaart';

  @override
  String get channelPath_noRepeaterLocations =>
      'Geen repeaters beschikbaar voor deze route.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Pad $index (Hoofdtype)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Pad';

  @override
  String get channelPath_observedPathHeader => 'Waargenomen Pad';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Geen details beschikbaar voor dit pakket.';

  @override
  String get channelPath_unknownRepeater => 'Onbekend Repeater';

  @override
  String get community_title => 'Gemeenschap';

  @override
  String get community_create => 'Maak Gemeenschap';

  @override
  String get community_createDesc =>
      'Maak een nieuwe community en deel deze via QR-code.';

  @override
  String get community_join => 'Sluit aan';

  @override
  String get community_joinTitle => 'Worden lid van de community';

  @override
  String community_joinConfirmation(String name) {
    return 'Wil je je aansluiten bij de community \"$name\"?';
  }

  @override
  String get community_scanQr => 'Scan Gemeenschap QR';

  @override
  String get community_scanInstructions =>
      'Richt de camera op een gemeenschappelijke QR-code';

  @override
  String get community_showQr => 'Toon QR-code';

  @override
  String get community_publicChannel => 'Gemeenschap Openbaar';

  @override
  String get community_hashtagChannel => 'Gemeenschappelijk Hashtag';

  @override
  String get community_name => 'Gemeenschapnaam';

  @override
  String get community_enterName => 'Voer de gemeenschapsnaam in';

  @override
  String community_created(String name) {
    return 'Gemeenschap \"$name\" is aangemaakt';
  }

  @override
  String community_joined(String name) {
    return 'Gevonden in de community \"$name\"';
  }

  @override
  String get community_qrTitle => 'Deel Gemeenschap';

  @override
  String community_qrInstructions(String name) {
    return 'Scan deze QR-code om je aan te sluiten bij $name';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Community hashtag-kanalen zijn alleen toegankelijk voor leden van de community';

  @override
  String get community_invalidQrCode => 'Ongeldige community QR-code';

  @override
  String get community_alreadyMember => 'Alleen al lid';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'U bent al lid van \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Voeg een Openbaar Gemeenschapskanaal toe';

  @override
  String get community_addPublicChannelHint =>
      'Automatisch de publieke kanaal toevoegen voor deze community';

  @override
  String get community_noCommunities =>
      'Nog geen gemeenschappen zijn bijgesloten.';

  @override
  String get community_scanOrCreate =>
      'Scan een QR-code of een community aanmaken om te beginnen';

  @override
  String get community_manageCommunities => 'Beheer Gemeenschappen';

  @override
  String get community_delete => 'Laat Gemeenschap';

  @override
  String community_deleteConfirm(String name) {
    return '\"$name\" verlaten?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Dit verwijdert ook $count kanaal/kanalen en hun berichten.';
  }

  @override
  String community_deleted(String name) {
    return 'Community \"$name\" verlaten';
  }

  @override
  String get community_regenerateSecret => 'Regeneer Geheimwoord';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regeneere de geheime sleutel voor \"$name\"? Alle leden moeten de nieuwe QR-code scannen om verder te communiceren.';
  }

  @override
  String get community_regenerate => 'Regeneer';

  @override
  String community_secretRegenerated(String name) {
    return 'Geheim hersteld voor \"$name\"';
  }

  @override
  String get community_updateSecret => 'Bijwerken Geheime';

  @override
  String community_secretUpdated(String name) {
    return 'Geheim gewijzigd voor \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scan de nieuwe QR-code om het geheim voor \"$name\" bij te werken';
  }

  @override
  String get community_addHashtagChannel => 'Voeg Community Hashtag toe';

  @override
  String get community_addHashtagChannelDesc =>
      'Voeg een hashtag-kanaal toe aan deze community';

  @override
  String get community_selectCommunity => 'Selecteer Gemeenschap';

  @override
  String get community_regularHashtag => 'Gewone Hashtag';

  @override
  String get community_regularHashtagDesc =>
      'Open hashtag (iedereen kan deelnemen)';

  @override
  String get community_communityHashtag => 'Gemeenschappelijk Hashtag';

  @override
  String get community_communityHashtagDesc =>
      'Alleen zichtbaar voor leden van de community';

  @override
  String community_forCommunity(String name) {
    return 'Voor $name';
  }

  @override
  String get listFilter_tooltip => 'Filteren en sorteren';

  @override
  String get listFilter_sortBy => 'Sorteren door';

  @override
  String get listFilter_latestMessages => 'Recente berichten';

  @override
  String get listFilter_heardRecently => 'Recent gezien';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filters';

  @override
  String get listFilter_source => 'Bron';

  @override
  String get listFilter_saved => 'Opgeslagen';

  @override
  String get listFilter_discovered => 'Ontdekt';

  @override
  String get listFilter_all => 'Alles';

  @override
  String get listFilter_favorites => 'Favorieten';

  @override
  String get listFilter_addToFavorites => 'Toevoegen aan favorieten';

  @override
  String get listFilter_removeFromFavorites => 'Verwijderen uit favorieten';

  @override
  String get listFilter_users => 'Gebruikers';

  @override
  String get listFilter_repeaters => 'Repeaters';

  @override
  String get listFilter_roomServers => 'Roomservers';

  @override
  String get listFilter_unreadOnly => 'Alleen ongelezen';

  @override
  String get listFilter_newGroup => 'Nieuwe groep';

  @override
  String get pathTrace_you => 'Jij';

  @override
  String get pathTrace_failed => 'Padtrace mislukt.';

  @override
  String get pathTrace_notAvailable => 'Padtrace niet beschikbaar.';

  @override
  String get pathTrace_refreshTooltip => 'Path Trace vernieuwen.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Een of meer van de hops ontbreken een locatie!';

  @override
  String get pathTrace_clearTooltip => 'Weg wissen';

  @override
  String get pathTrace_tapDestination =>
      'Tik op de repeater die je wilt bereiken.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder heeft de route gekozen. Tik op Traceren om hem te testen.';

  @override
  String get pathTrace_pickWay => 'Tik of typ de repeaters op volgorde.';

  @override
  String get pathTrace_pickNext =>
      'Tik of typ de volgende repeater, of tik op Traceren.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder kent nog geen route naar $name. Tik of typ de repeaters op volgorde.';
  }

  @override
  String get pathTrace_to => 'Naar';

  @override
  String get pathTrace_out => 'Heen';

  @override
  String get pathTrace_back => 'Terug';

  @override
  String get pathTrace_backIsGuess =>
      'Dezelfde route terug: er is nog geen terugroute bekend.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Pathfinder-route $n';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% kans';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Heen via route $n van $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Terug via route $n van $count';
  }

  @override
  String get pathTrace_otherWays => 'Andere routes';

  @override
  String get pathTrace_trace => 'Traceren';

  @override
  String get pathTrace_chooseMyself => 'Zelf de route kiezen';

  @override
  String get pathTrace_letPathfinder => 'Laat Pathfinder kiezen';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder kent nog geen route naar $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Naar $name';
  }

  @override
  String customPath_full(int n) {
    return 'Een pad bevat hooguit $n repeaters.';
  }

  @override
  String get repeaterBox_label => 'Toevoegen via code of naam';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Elke code is $chars tekens.';
  }

  @override
  String get repeaterBox_noSuchName => 'Geen repeater heeft die naam.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Geen contact heeft $code. + voegt hem toch toe.';
  }

  @override
  String get pathTrace_backSameWay => 'Via dezelfde route terug';

  @override
  String get pathTrace_levelStrong => 'Sterk';

  @override
  String get pathTrace_levelGood => 'Goed';

  @override
  String get pathTrace_levelFair => 'Redelijk';

  @override
  String get pathTrace_levelWeak => 'Zwak';

  @override
  String get pathTrace_levelVeryWeak => 'Slecht';

  @override
  String get pathTrace_waiting => 'Verstuurd. Wachten tot hij terugkomt.';

  @override
  String get pathTrace_notSent => 'Niet verstuurd';

  @override
  String get pathTrace_showOnMap => 'Op de kaart tonen';

  @override
  String get repeaterPing_pinging => 'Pingen…';

  @override
  String get repeaterPing_again => 'Opnieuw pingen';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Een trace heeft repeatercodes van 1 of 2 bytes nodig. Deze route is geschreven in codes van $width bytes.';
  }

  @override
  String get pathTrace_notSentRefused => 'De radio nam de trace niet aan.';

  @override
  String get pathTrace_notSentOffline => 'Niet verbonden met de radio.';

  @override
  String get pathTrace_tracing => 'Traceren…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Poging $n van $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Opnieuw proberen';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Nog geen antwoord. Een trace wordt bij elke repeater maar één keer verstuurd, dus één druk moment en hij is weg.';

  @override
  String get pathTrace_reached => 'Bereikt';

  @override
  String get pathTrace_noAnswer => 'Geen antwoord';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · eerste poging';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · poging $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Hij kwam terug nadat de pogingen waren opgegeven.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pogingen',
      one: '1 poging',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Heen en terug.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'De zwakste verbinding: $from – $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'De trace kwam niet terug.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'De trace kwam niet terug, ook niet via de op één na beste route van Pathfinder.';

  @override
  String get pathTrace_again => 'Opnieuw traceren';

  @override
  String get pathTrace_changeWay => 'Route wijzigen';

  @override
  String get contacts_pathTrace => 'Pad Traceren';

  @override
  String get contacts_ping => 'Pingen';

  @override
  String get contacts_showOnMap => 'Op de kaart tonen';

  @override
  String get contacts_repeaterPathTrace => 'Pad traceren naar repeater';

  @override
  String get contacts_repeaterPing => 'Ping repeater';

  @override
  String get contacts_roomPathTrace => 'Padtrace naar room server';

  @override
  String get contacts_roomPing => 'Ping kamer server';

  @override
  String get contacts_chatTraceRoute => 'Route traceren';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Trace route to $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Knipbord is leeg.';

  @override
  String get contacts_invalidAdvertFormat => 'Ongeldige contactgegevens';

  @override
  String get contacts_contactImported => 'Contact is geïmporteerd.';

  @override
  String get contacts_contactImportFailed =>
      'Contact kon niet geïmporteerd worden.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name staat al in je contacten.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Zero Hop Reclame';

  @override
  String get contacts_floodAdvert => 'Overstromingsadvertentie';

  @override
  String get contacts_copyAdvertToClipboard => 'Advert naar klembord kopiëren';

  @override
  String get contacts_addContactFromClipboard =>
      'Contact uit klembord toevoegen';

  @override
  String get contacts_ShareContactZeroHop => 'Contact delen via advertentie';

  @override
  String get contacts_shareByAdvertFailed =>
      'De radio kon dit contact niet delen. Hij moet eerst de advertentie ervan horen.';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Contact verzonden via advertentie';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Mislukt om contact te verzenden';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Kopiëren van advertentie naar Clipboard is mislukt.';

  @override
  String get contacts_addContact => 'Contact toevoegen';

  @override
  String get notification_activityTitle => 'MeshCore Activiteit';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'berichten',
      one: 'bericht',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kanaalberichten',
      one: 'kanaalbericht',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nieuwe knooppunten',
      one: 'nieuw knooppunt',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Nieuw $contactType ontdekt';
  }

  @override
  String get notification_receivedNewMessage => 'Nieuw bericht ontvangen';

  @override
  String get settings_gpxExportRepeaters =>
      'Exporteer repeaters / roomserver naar GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exporteert repeaters / roomserver met een locatie naar GPX-bestand.';

  @override
  String get settings_gpxExportContacts => 'Companions exporteren naar GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exporteert metgezellen met een locatie naar een GPX-bestand.';

  @override
  String get settings_gpxExportAll => 'Alle contacten exporteren naar GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exporteert alle contacten met een locatie naar een GPX-bestand.';

  @override
  String get settings_gpxExportSuccess => 'Succesvol GPX-bestand geëxporteerd.';

  @override
  String get settings_gpxExportNoContacts => 'Geen contacten om te exporteren.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Niet ondersteund op uw apparaat/besturingssysteem';

  @override
  String get settings_gpxExportError => 'Er was een fout bij het exporteren.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Repeater- en kamer servers locaties';

  @override
  String get settings_gpxExportChat => 'Locaties van metgezellen';

  @override
  String get settings_gpxExportAllContacts => 'Alle contactlocaties';

  @override
  String get settings_gpxExportShareText =>
      'Kaartgegevens geëxporteerd uit MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax GPX kaartgegevens exporteren';

  @override
  String get snrIndicator_nearByRepeaters => 'Nabije herhalingseenheden';

  @override
  String get channelLoad_title => 'Kanaalbelasting bij deze radio';

  @override
  String get channelLoad_measuring => 'Meten, ongeveer 2 minuten...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% bezet · $errors% fouten';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'Over deze lijst';

  @override
  String get nearbyHelp_intro =>
      'De repeaters die je radio direct hoort, en welke daarvan jou kunnen horen. Je berichten komen via een van deze het mesh in.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Vraagt elke repeater binnen bereik om te antwoorden. De repeaters die antwoorden, kunnen je nu horen. Een repeater antwoordt hooguit 4 keer per 2 minuten.';

  @override
  String get nearbyHelp_listHead => 'De lijst';

  @override
  String get nearbyHelp_answered =>
      'Antwoordde op de laatste Discover: hij hoort je.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Antwoordde op een eerdere Discover, niet op de laatste.';

  @override
  String get nearbyHelp_heardOnly =>
      'Alleen gehoord: je radio hoort hem, maar hij heeft niet geantwoord.';

  @override
  String get nearbyHelp_shared =>
      'Gehoord via een korte code die meerdere contacten delen. De cursieve naam is die van de dichtstbijzijnde. Tik op de rij om ze allemaal te zien.';

  @override
  String get nearbyHelp_location => 'De locatie is bekend.';

  @override
  String get nearbyHelp_regions =>
      'De regio\'s die hij doorgeeft, opgevraagd na een Discover die je zelf start.';

  @override
  String get nearbyHelp_up =>
      'Omhoog: hoe goed hij jou hoorde. SNR in dB, hoger is beter.';

  @override
  String get nearbyHelp_down =>
      'Omlaag: hoe goed jij hem hoort. SNR in dB, hoger is beter.';

  @override
  String get nearbyHelp_tap => 'Tik op een repeater om erop in te loggen.';

  @override
  String get channelLoad_helpTitle => 'Kanaalbelasting';

  @override
  String get channelLoad_helpBusy =>
      'Bezet is hoeveel van de tijd deze radio het kanaal in gebruik hoort.';

  @override
  String get channelLoad_helpTick =>
      'De balk toont de laatste 5 minuten. Het streepje erdoorheen toont het laatste uur.';

  @override
  String get channelLoad_helpLimit =>
      'Radio\'s in een mesh wachten niet op hun beurt, dus pakketten botsen al lang voordat het kanaal vol is. Boven 25% wordt het mesh trager. Boven 40% gaan veel berichten verloren.';

  @override
  String get channelLoad_helpErrors =>
      'Fouten zijn pakketten die deze radio hoorde maar niet kon lezen, meestal door botsingen of zwakke signalen.';

  @override
  String get channelLoad_helpHere =>
      'Dit alles is het beeld vanaf je eigen radio, op de plek waar hij nu is. De plek doet ertoe: verplaats hem en de lijst en de belasting veranderen. Een repeater op een heuvel hoort meer van het mesh en kan veel drukker zijn.';

  @override
  String get snrIndicator_lastSeen => 'Laatst gezien';

  @override
  String get contactsSettings_title => 'Instellingen voor contacten';

  @override
  String get contactsSettings_autoAddTitle => 'Automatische detectie';

  @override
  String get contactsSettings_otherTitle =>
      'Andere instellingen voor contactgerelateerde zaken';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Gebruikers automatisch toevoegen';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Sta toe dat de companion automatisch ontdekte gebruikers toevoegt';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Automatisch herhalingstoestellen toevoegen';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Sta toe dat de companion automatisch ontdekte repeaters toevoegt';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Automatisch kamerservers toevoegen';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Sta toe dat de companion automatisch ontdekte kamer servers toevoegt.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Automatisch sensoren toevoegen';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Sta toe dat de companion automatisch ontdekte sensoren toevoegt';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Overschrijf Oudste';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Wanneer de contactenlijst vol is, wordt de oudste niet-favoriete contactpersoon vervangen.';

  @override
  String get discoveredContacts_Title => 'Ontdekte contacten';

  @override
  String get discoveredContacts_noMatching => 'Geen overeenkomende contacten';

  @override
  String get listFilter_searchHint => 'Zoeken...';

  @override
  String get discoveredContacts_searchHint => 'Ontdekte contacten zoeken';

  @override
  String get discoveredContacts_contactAdded => 'Contact toegevoegd';

  @override
  String get discoveredContacts_addContact => 'Contact toevoegen';

  @override
  String get discoveredContacts_deleteContact => 'Contact verwijderen';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Ontdekte contacten verwijderen';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Weet u zeker dat u alle ontdekte contacten wilt verwijderen?';

  @override
  String get chat_sendCooldown =>
      'Gelieve even te wachten voordat u opnieuw verzendt.';

  @override
  String get chat_notConnected =>
      'Niet verbonden met een radio. Bericht niet verzonden.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Ga naar het oudste ongelezen bericht';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Bij het openen van een chat met ongelezen berichten, scroll dan naar het eerste ongelezen bericht, in plaats van naar het meest recente.';

  @override
  String get appSettings_languageHu => 'Hongaars';

  @override
  String get appSettings_languageJa => 'Japanisch';

  @override
  String get appSettings_languageKo => 'Koreaans';

  @override
  String get radioStats_screenTitle => 'Statistieken over radio';

  @override
  String get radioStats_notConnected =>
      'Verbind met een apparaat om radio-statistieken te bekijken.';

  @override
  String get radioStats_firmwareTooOld =>
      'Om de statistieken via radio te kunnen gebruiken, is firmware versie 8 of een nieuwere vereist.';

  @override
  String get radioStats_waiting => 'Wacht op gegevens…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Ruisfrequentie: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Laatste RSSI-waarde: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Laatste SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'TX-tijd (totaal): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Tijd besteed met RX (totaal): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Ruisfrequentie (dBm) over recente metingen.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Ruisfrequentie: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Radio-statistieken ophalen…';

  @override
  String get radioStats_settingsTile => 'Statistieken over radio';

  @override
  String get radioStats_settingsSubtitle =>
      'Ruimtelijke ruis, RSSI, SNR en beschikbare tijd';

  @override
  String get translation_title => 'Vertaling';

  @override
  String get translation_enableTitle => 'Activeer vertaling';

  @override
  String get translation_enableSubtitle =>
      'Vertaal inkomende berichten en maak het mogelijk om berichten vooraf te vertalen.';

  @override
  String get translation_composerTitle => 'Vertaal voor verzending';

  @override
  String get translation_composerSubtitle =>
      'Stelt de standaardstatus van het pictogram voor de vertaling van de componist in.';

  @override
  String get translation_targetLanguage => 'Doeltaal';

  @override
  String get translation_useAppLanguage => 'Gebruik de taal van de app';

  @override
  String get translation_downloadedModelLabel => 'Gedownloade model';

  @override
  String get translation_presetModelLabel =>
      'Voorgeprogrammeerd Hugging Face-model';

  @override
  String get translation_manualUrlLabel => 'URL van de handleiding';

  @override
  String get translation_downloadModel => 'Download het model';

  @override
  String get translation_downloading => 'Downloaden...';

  @override
  String get translation_working => 'Werken...';

  @override
  String get translation_stop => 'Stoppen';

  @override
  String get translation_mergingChunks =>
      'Het samenvoegen van de gedownloade stukken tot één eindbestand...';

  @override
  String get translation_downloadedModels => 'Gedownloade modellen';

  @override
  String get translation_deleteModel => 'Model verwijderen';

  @override
  String get translation_modelDownloaded => 'Vertalingmodel gedownload.';

  @override
  String get translation_downloadStopped => 'Download is afgebroken.';

  @override
  String translation_downloadFailed(String error) {
    return 'Download mislukt: $error';
  }

  @override
  String get translation_enterUrlFirst =>
      'Voer eerst een URL van een model in.';

  @override
  String get scanner_linuxPairingShowPin => 'Toon PIN';

  @override
  String get scanner_linuxPairingHidePin => 'PIN verbergen';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth‑koppelings‑PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Voer PIN in voor $deviceName (laat leeg als er geen is).';
  }

  @override
  String get translation_messageTranslation => 'Berichtvertaling';

  @override
  String get translation_translateBeforeSending => 'Vertaal voor verzending';

  @override
  String get translation_composerEnabledHint =>
      'De berichten worden vertaald voordat ze verzonden worden.';

  @override
  String get translation_composerDisabledHint =>
      'Stuur berichten in de oorspronkelijke, getypte taal.';

  @override
  String translation_translateTo(String language) {
    return 'Vertalen naar $language';
  }

  @override
  String get translation_translationOptions => 'Opties voor vertaling';

  @override
  String get translation_systemLanguage => 'Taal van het systeem';

  @override
  String get routing_title => 'Routering';

  @override
  String routing_route(String route) {
    return 'Opgeslagen pad: $route';
  }

  @override
  String get routing_noRoute =>
      'nog geen — het volgende bericht gaat als flood en leert er een';

  @override
  String get routing_noRoutePathfinder => 'nog geen';

  @override
  String get routing_auto => 'Automatisch';

  @override
  String get routing_autoSubtitle =>
      'Gebruik het opgeslagen pad van de radio. Aanbevolen.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder aan: probeert eerst geleerde routes';

  @override
  String get routing_flood => 'Altijd flood';

  @override
  String get routing_floodSubtitle => 'Elk bericht gaat naar de hele mesh';

  @override
  String get routing_custom => 'Eigen pad';

  @override
  String get routing_customSubtitle => 'Kies zelf de repeaters';

  @override
  String get routing_forget => 'Pad resetten';

  @override
  String get routing_forgetDone =>
      'Pad gereset. Het volgende bericht gaat als flood en leert een nieuw pad.';

  @override
  String get routing_forgetDonePathfinder => 'Pad gereset.';

  @override
  String get routing_pathfinder => 'Wat Pathfinder weet';

  @override
  String get routing_pathfinderSubtitle =>
      'Repeaters die jou en hen horen, en geleerde routes heen en terug';

  @override
  String get path_direct => 'Direct — geen repeaters';

  @override
  String get path_directSubtitle =>
      'Alleen als het contact deze radio zelf kan horen';

  @override
  String get chat_kindFlood => 'flood';

  @override
  String get chat_kindDirect => 'direct';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hops',
      one: 'hop',
    );
    return 'route ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'In wachtrij';

  @override
  String get chat_channelNoSign => 'Verzonden · geen teken wie het kreeg';

  @override
  String chat_sentByItsClock(String time) {
    return 'verzonden $time volgens de klok van de afzender';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'De radio van $name stuurt korte repeatercodes (1 byte). Pathfinder kan geen routes naar hen leren tot hun radio 2-byte-codes gebruikt.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Verzenden · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Opnieuw proberen · $kind · poging $attempt van $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Ontvangen · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Ontvangen bij poging $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Laat ontvangen · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Ontvangen · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'pogingen',
      one: 'poging',
    );
    return 'Mislukt na $attempts $_temp0 · tik om opnieuw te sturen';
  }

  @override
  String get chat_statusFailedShort => 'Mislukt · tik om opnieuw te sturen';

  @override
  String get chat_resending => 'Opnieuw verzenden';

  @override
  String get pathfinderHelp_title => 'Wat Pathfinder doet';

  @override
  String get pathfinderHelp_what =>
      'Je radio onthoudt één route naar elk contact. Komt een bericht via die route niet aan, dan stuurt MeshTrax het in plaats daarvan als flood naar de hele mesh. Pathfinder luistert naar alles wat de radio hoort: aankondigingen van repeaters, gesprekken in kanalen, berichten van anderen. Daarmee bouwt Pathfinder een kaart: welke repeaters elkaar horen, welke jou horen en welke elk van je contacten horen.';

  @override
  String get pathfinderHelp_how =>
      'Als je een bericht stuurt, probeert Pathfinder eerst de beste route, daarna de op één na beste, en valt pas als laatste redmiddel terug op flood. Een amberkleurig padpictogram markeert een bericht dat via een Pathfinder-route is verzonden.';

  @override
  String get pathfinderHelp_learning =>
      'Het kost tijd. Een nieuwe kaart is nog leeg, dus in het begin gaan je berichten via flood, totdat Pathfinder een route heeft geleerd. Na een paar uur luisteren op één plek begint Pathfinder routes aan te bieden, en elk bericht dat aankomt of mislukt, maakt de kaart beter. Verwacht er de eerste dag weinig van, en telkens als je op een nieuwe plek bent, eerst weer minder.';

  @override
  String get pathfinderHelp_discover =>
      'Is het niet duidelijk welke repeaters je hier kunnen horen, dan stuurt Pathfinder één kort Discover-verzoek (hooguit eens per 10 minuten, en alleen nadat een bericht is mislukt). Heeft je radio GPS, dan onthoudt Pathfinder op deze telefoon per gebied van ongeveer 500 m welke repeaters je daar hebben gehoord, maar nooit je precieze locatie.';

  @override
  String get pathfinderHelp_off =>
      'Zet je Pathfinder uit, dan routeert de radio weer precies zoals voorheen.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Niet meer tonen';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Leert routes uit alles wat de radio hoort en probeert de beste eerst als je een DM stuurt. Een amberkleurig padpictogram markeert een bericht dat via een Pathfinder-route is verzonden.';

  @override
  String get map_routeAndTrace => 'Route & traceren';

  @override
  String get map_pathfinderTrace => 'Heen en terug traceren';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Heen via de beste route van Pathfinder, terug via de beste terugroute';

  @override
  String get map_routeBackMirrored =>
      'Nog geen terugroute bekend — terug via dezelfde weg';

  @override
  String get map_traceHelpTitle => 'Knoppen voor padtrace';

  @override
  String get map_traceHelpCustom => 'Typ of kies zelf de repeaters.';

  @override
  String get map_traceHelpRun =>
      'Stuurt een trace langs de repeaters die je hebt aangetikt, in één richting.';

  @override
  String get map_traceHelpThereAndBack => 'Heen en terug';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Stuurt de trace heen en daarna in omgekeerde volgorde terug over dezelfde repeaters.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder kiest de beste route via de laatste twee repeaters die je hebt aangetikt, en de beste route terug naar jou. Het resultaat leert Pathfinder welke verbindingen echt werken. Er moeten twee repeaters aangetikt zijn.';

  @override
  String get map_traceHelpRemoveLast =>
      'Haalt de laatste repeater van het pad.';

  @override
  String get map_traceHelpCancel =>
      'Stopt met het opbouwen van de trace. Zichtbaar voordat er een repeater is aangetikt.';

  @override
  String get chat_resendingByRoute =>
      'Opnieuw verzenden via de ingestelde route';

  @override
  String get room_mute => 'Ruimte dempen';

  @override
  String get room_unmute => 'Dempen van ruimte opheffen';

  @override
  String get room_roleAdmin => 'beheerder';

  @override
  String get room_roleMember => 'lid';

  @override
  String get room_roleReadOnly => 'alleen-lezen';

  @override
  String room_clockOff(int minutes) {
    return 'De klok van de ruimte wijkt ongeveer $minutes min af — berichttijden kunnen fout zijn';
  }

  @override
  String get room_fixClock => 'Klok corrigeren';

  @override
  String get room_clockSyncSent => 'Kloksynchronisatie naar de ruimte gestuurd';

  @override
  String get room_readOnlyNotice =>
      'Alleen-lezen: de ruimte heeft je wachtwoord niet geaccepteerd, je berichten bereiken andere leden niet.';

  @override
  String get room_postAnnouncement => 'Aankondiging plaatsen';

  @override
  String get room_postAnnouncementSubtitle =>
      'Stuur een bericht namens de ruimte zelf naar alle leden';

  @override
  String get room_announcementSent => 'Aankondiging geplaatst';

  @override
  String get room_announcementFailed => 'Plaatsen van aankondiging mislukt';

  @override
  String get room_users => 'Gebruikers van de ruimte';

  @override
  String get room_usersSubtitle => 'Bekijk beheerders en stel rollen in';

  @override
  String get room_usersAdminsNote =>
      'De ruimte toont alleen beheerders. Leden met het ruimtewachtwoord staan er niet bij.';

  @override
  String get room_usersLoadFailed => 'Beheerderslijst kon niet worden geladen';

  @override
  String get room_setUserRole => 'Rol instellen';

  @override
  String get room_removeAccess => 'Toegang verwijderen';

  @override
  String get room_removeOnlyUnknown =>
      'Deze gebruiker staat niet in je contacten en kan alleen worden verwijderd, niet gewijzigd.';

  @override
  String get room_roleUpdated => 'Rol bijgewerkt';

  @override
  String get room_roleUpdateFailed => 'Rol wijzigen mislukt';

  @override
  String get room_postsStored => 'Opgeslagen berichten';

  @override
  String get room_postsDelivered => 'Bezorgde berichten';

  @override
  String get room_reloadPosts => 'Recente berichten opnieuw laden';

  @override
  String get room_reloadPostsExplain =>
      'Vraagt de ruimte om recente berichten opnieuw te sturen (maximaal 32). Je wordt om het ruimtewachtwoord gevraagd. Bestaande berichten blijven bewaard.';

  @override
  String get room_reloadFailed => 'Kon de ruimte niet resetten op de radio';

  @override
  String get companionCli_title => 'Opdrachtregel';

  @override
  String get companionCli_settingsSubtitle =>
      'Typ tekstopdrachten voor deze radio';

  @override
  String get companionCli_rebooting => 'Radio wordt herstart…';

  @override
  String get companionCli_cancelled => 'Geannuleerd';

  @override
  String get companionCli_poweringOff => 'Radio wordt uitgeschakeld…';

  @override
  String get companionCli_noReply =>
      'Geen antwoord van de radio. Probeer het opnieuw.';

  @override
  String get companionCli_powerOffTitle => 'Radio uitschakelen?';

  @override
  String get companionCli_powerOffBody =>
      'Hij blijft uit tot je op de knop drukt of hem aansluit.';

  @override
  String get companionCli_powerOff => 'Uitschakelen';

  @override
  String get companionCli_quickBoard => 'Bord';

  @override
  String get companionCli_quickWifiStatus => 'Wifistatus';

  @override
  String get companionCli_quickWifiAddress => 'Wifiadres';

  @override
  String get companionCli_helpBoard => 'Toont fabrikant en model van het bord.';

  @override
  String get companionCli_helpReboot => 'Herstart de radio.';

  @override
  String get companionCli_helpPowerOff => 'Schakelt de radio uit.';

  @override
  String get companionCli_helpSetPin =>
      'Stelt de Bluetooth-koppelings-PIN in. Werkt na een herstart.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Stelt in hoeveel uur bij UTC wordt opgeteld voor de klok op het eigen scherm van de radio (-12 tot +14).';

  @override
  String get companionCli_helpSetTx =>
      'Stelt het zendvermogen in dBm in. Werkt meteen.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Stelt de storingsdrempel in dB in. 0 schakelt storingsdetectie uit.';

  @override
  String get companionCli_helpSetCad =>
      'Luistert naar andere radio\'s voordat hij zendt (kanaalactiviteitsdetectie).';

  @override
  String get companionCli_helpSetRxGain =>
      'Verhoogde ontvangstversterking, op SX126x-radio\'s.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bytes per repeater in een route: 0 = 1 byte, 1 = 2 bytes, 2 = 3 bytes.';

  @override
  String get companionCli_helpWifiStatus =>
      'Toont of de radio op het wifinetwerk zit.';

  @override
  String get companionCli_helpWifiIp =>
      'Toont het adres van de radio op het wifinetwerk.';

  @override
  String get companionCli_helpWifiSsid =>
      'Stelt de naam van het wifinetwerk in. Werkt na een herstart.';

  @override
  String get companionCli_helpWifiPwd =>
      'Stelt het wifiwachtwoord in. Werkt na een herstart.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Zet wifi aan (1) of uit (0). Werkt na een herstart.';

  @override
  String get companionCli_helpWifiClear =>
      'Vergeet het wifinetwerk. Werkt na een herstart.';

  @override
  String get companionCli_remoteNoReply =>
      'Geen antwoord. De andere radio heeft firmware 1.18 of nieuwer nodig en moet je toestaan zijn opdrachtregel te gebruiken.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Verzonden. Een radio antwoordt niet op herstarten of uitschakelen.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name probeerde de opdrachtregel van je radio te gebruiken: “$command”. Dat werd niet toegestaan.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Probeerde de opdrachtregel van je radio te gebruiken: “$command”. Dat werd niet toegestaan.';
  }

  @override
  String get contact_remoteCli => 'Opdrachtregel op afstand toestaan';

  @override
  String get contact_remoteCliSubtitle =>
      'Laat dit contact opdrachten uitvoeren op je radio';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return '$name je radio laten bedienen?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name kan dan de instellingen van je radio wijzigen, je wifiwachtwoord lezen, je radio hernoemen en hem herstarten of uitschakelen. Sta dit alleen toe voor iemand die je volledig vertrouwt.';
  }

  @override
  String get contact_remoteCliAllow => 'Toestaan';

  @override
  String get connection_secondApp =>
      'Een andere app is met deze radio verbonden. Berichten en instellingen kunnen door elkaar raken. Sluit de andere app.';

  @override
  String get wifi_title => 'Wifi';

  @override
  String get wifi_settingsSubtitle => 'Netwerk, wachtwoord en verbinding';

  @override
  String get wifi_use => 'Wifi gebruiken';

  @override
  String get wifi_networkName => 'Netwerknaam';

  @override
  String get wifi_password => 'Wachtwoord';

  @override
  String get wifi_passwordUnchanged => 'Ongewijzigd';

  @override
  String get wifi_showPassword => 'Wachtwoord tonen';

  @override
  String get wifi_nameMissing => 'Voer de netwerknaam in';

  @override
  String get wifi_nameTooLong =>
      'De netwerknaam is te lang (maximaal 32 bytes)';

  @override
  String get wifi_passwordTooLong =>
      'Het wachtwoord is te lang (maximaal 63 bytes)';

  @override
  String get wifi_savedRestart =>
      'Opgeslagen. Wifi-wijzigingen werken na een herstart van de radio.';

  @override
  String get wifi_forget => 'Netwerk vergeten';

  @override
  String get wifi_forgetConfirm =>
      'Dit wifinetwerk vergeten? Na de herstart gebruikt de radio geen wifi meer.';

  @override
  String wifi_notAccepted(String reply) {
    return 'De radio accepteerde dat niet: $reply';
  }

  @override
  String get wifi_noReply => 'Geen antwoord van de radio. Probeer het opnieuw.';

  @override
  String get wifi_restartTitle => 'Radio herstarten?';

  @override
  String get wifi_later => 'Later';

  @override
  String get wifi_loadFailed =>
      'Kon de wifi-instellingen niet van de radio lezen.';

  @override
  String wifi_connectedTo(String address) {
    return 'Verbonden · $address';
  }

  @override
  String get wifi_notConnected => 'Niet verbonden met wifi';

  @override
  String wifi_portNote(int port) {
    return 'Apps op hetzelfde netwerk kunnen verbinden via poort $port';
  }

  @override
  String get wifi_connectOverWifi => 'Verbinden via wifi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax verbreekt de verbinding met deze radio en opent het TCP-scherm met $address, poort $port al ingevuld. Tik daar op Verbinden.';
  }

  @override
  String get wifi_noteRestart =>
      'Wijzigingen werken na een herstart van de radio.';

  @override
  String get wifi_noteSecurity =>
      'Iedereen op je wifinetwerk kan via poort 5000 met de radio verbinden. Daar is geen wachtwoord voor.';

  @override
  String get wifi_noteBattery =>
      'Wifi houdt de radio wakker, dus de batterij raakt sneller leeg.';

  @override
  String get wifi_noteWrongPassword =>
      'Als het wachtwoord fout is, blijft de radio het om de paar seconden proberen. Bluetooth blijft werken.';

  @override
  String get room_selfDemoteWarning =>
      'Je wijzigt je eigen toegang. Als je je beheerdersrol opgeeft, kan alleen de console van de ruimte die teruggeven.';

  @override
  String get scanner_offlineMaps => 'Offline kaarten';

  @override
  String get appSettings_offlineMaps => 'Offline kaarten';

  @override
  String get appSettings_offlineMapsNone => 'Niets gedownload';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regio\'s',
      one: '1 regio',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zeekaartgebieden',
      one: '1 zeekaartgebied',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updates beschikbaar',
      one: '1 update beschikbaar',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Alleen via wifi downloaden';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Downloads wachten op wifi';

  @override
  String get offlineMaps_title => 'Offline kaarten';

  @override
  String get offlineMaps_tabMaps => 'Kaarten';

  @override
  String get offlineMaps_tabCharts => 'Zeekaarten';

  @override
  String get offlineMaps_chartsNotice => 'Niet voor navigatie · Waarom?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Voorgesteld · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Zeekaartgebieden per kust';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gebieden',
      one: '1 gebied',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '$count gedownload';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '$count geselecteerd';
  }

  @override
  String get offlineMaps_selectAll => 'Alles selecteren';

  @override
  String get offlineMaps_clearSelection => 'Wissen';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Ook in $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Nog niet beschikbaar';

  @override
  String get offlineMaps_chartsHint =>
      'NOAA-zeekaarten kies je per kust, op het tabblad Zeekaarten.';

  @override
  String offlineMaps_chartsName(String area) {
    return 'NOAA-zeekaarten $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gebieden',
      one: '1 gebied',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Gedownload';

  @override
  String get offlineMaps_refresh => 'Zoeken naar nieuwe kaarten';

  @override
  String get offlineMaps_loading => 'Beschikbare kaarten laden…';

  @override
  String get offlineMaps_serverError => 'Kaartserver niet bereikbaar';

  @override
  String get offlineMaps_unavailable => 'Nog geen kaarten beschikbaar';

  @override
  String get offlineMaps_unavailableHint => 'Kijk later nog eens.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Nog geen NOAA-zeekaarten beschikbaar';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Lijst van $date wordt getoond';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Werk MeshTrax bij om de nieuwste kaarten te krijgen.';

  @override
  String get offlineMaps_world => 'Wereld';

  @override
  String get offlineMaps_suggested => 'Voorgesteld';

  @override
  String get offlineMaps_regions => 'Regio\'s';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regio\'s in $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count binnenin';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size aan offline kaarten op dit apparaat';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size aan offline kaarten op de SD-kaart';
  }

  @override
  String get offlineMaps_storeOn => 'Kaarten opslaan op';

  @override
  String get offlineMaps_storeOnCard => 'SD-kaart';

  @override
  String get offlineMaps_storeOnPhone => 'Deze telefoon';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size vrij';
  }

  @override
  String get offlineMaps_cardNotIn => 'Niet in de telefoon';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Kaarten naar de SD-kaart verplaatsen: $done van $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Kaarten naar deze telefoon verplaatsen: $done van $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'De kaarten zijn gekopieerd. Sluit MeshTrax en open het opnieuw om het verplaatsen af te ronden.';

  @override
  String get offlineMaps_moveWaiting =>
      'De kaarten zijn gekopieerd. Om het verplaatsen af te ronden: laat de kaartdownloads klaar worden of annuleer ze, sluit dan MeshTrax en open het opnieuw.';

  @override
  String get offlineMaps_moveReopen =>
      'Sluit MeshTrax en open het opnieuw om kaarten op deze telefoon op te slaan.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Niet genoeg ruimte om de kaarten te verplaatsen: $needed nodig, $free vrij.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Niet genoeg ruimte om te downloaden: $needed nodig, $free vrij.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Verplaatsen van de kaarten gestopt: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'De SD-kaart met je kaarten zit niet in de telefoon. Plaats hem terug en open MeshTrax opnieuw, of sla kaarten op deze telefoon op.';

  @override
  String get offlineMaps_cardTakenOut =>
      'De SD-kaart met je kaarten is eruit gehaald. Plaats hem terug, sluit dan MeshTrax en open het opnieuw.';

  @override
  String get offlineMaps_cardBack =>
      'De SD-kaart is terug. Sluit MeshTrax en open het opnieuw om de kaarten erop te gebruiken.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Downloads wachten: de SD-kaart met je kaarten is eruit.';

  @override
  String offlineMaps_updates(int count) {
    return 'Updates ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Alles bijwerken $size';
  }

  @override
  String get offlineMaps_downloading => 'Downloaden';

  @override
  String get offlineMaps_update => 'Bijwerken';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Gedownload op $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Update beschikbaar';

  @override
  String get offlineMaps_otherFiles => 'Andere kaartbestanden';

  @override
  String get offlineMaps_emptyTitle => 'Nog geen offline kaarten';

  @override
  String get offlineMaps_emptyBody =>
      'Download een regio om de kaart zonder verbinding te gebruiken.';

  @override
  String get offlineMaps_findMaps => 'Kaarten zoeken';

  @override
  String offlineMaps_deleteTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Dit maakt $size vrij. Je kunt het later opnieuw downloaden.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Dit maakt $size vrij. Het staat niet in de kaartcatalogus, dus je kunt het niet opnieuw downloaden.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name verwijderd';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done van $total';
  }

  @override
  String get offlineMaps_kindMap => 'Kaart';

  @override
  String get offlineMaps_kindMapDetail =>
      'OpenStreetMap: straten, paden, plaatsen';

  @override
  String get offlineMaps_kindContours => 'Hoogtelijnen';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Lijnen van gelijke hoogte, ook gebruikt voor zichtlijn';

  @override
  String get offlineMaps_kindUsgs => 'USGS-topokaart';

  @override
  String get offlineMaps_kindUsgsDetail => 'Paden, beken, reservaten';

  @override
  String get offlineMaps_kindTerrain => 'Reliëfschaduw';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Heuvels en bergen, met schaduw onder de kaart';

  @override
  String get offlineMaps_kindCharts => 'NOAA-zeekaarten';

  @override
  String get offlineMaps_usOnly => 'Alleen Verenigde Staten';

  @override
  String offlineMaps_download(String size) {
    return '$size downloaden';
  }

  @override
  String get offlineMaps_downloadTotal => 'Downloaden';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Grote download ($size). Gebruik wifi en laat je apparaat opladen.';
  }

  @override
  String get offlineMaps_waiting => 'Wachten…';

  @override
  String get offlineMaps_checking => 'Download controleren…';

  @override
  String get offlineMaps_retrying => 'Opnieuw proberen…';

  @override
  String offlineMaps_failed(String error) {
    return 'Download mislukt: $error';
  }

  @override
  String get offlineMaps_pause => 'Pauzeren';

  @override
  String get offlineMaps_resume => 'Hervatten';

  @override
  String get offlineMaps_deleteRegion => 'Regio verwijderen';

  @override
  String get offlineMaps_notInCatalogue => 'Niet beschikbaar voor deze regio';

  @override
  String get offlineMaps_notificationRunning => 'Downloaden';

  @override
  String get offlineMaps_notificationPaused => 'Download gepauzeerd';

  @override
  String get offlineMaps_notificationFailed => 'Download mislukt';

  @override
  String get map_notForNavigation => 'Niet voor navigatie';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax tekent deze kaarten uit de zeekaartgegevens van NOAA, zodat je het water rond je radio\'s kunt zien en plannen. Het zijn geen officiële zeekaarten. Navigeer er niet op.';

  @override
  String get map_chartsNoticeWhy => 'Waarom:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Ze raken verouderd. NOAA corrigeert zijn zeekaarten voortdurend; een gedownloade kaart blijft zoals hij is tot je hem bijwerkt in Offline kaarten.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Ze laten dingen weg. Veel kaartsymbolen, lichtsectoren en aantekeningen worden niet getekend, en sommige labels verschijnen pas als je inzoomt.';

  @override
  String get map_chartsNoticePositions =>
      'Posities kunnen fout of oud zijn. GPS kan 10 m (30 ft) of meer afwijken, en een node is alleen waar hij zich het laatst meldde.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax is geen gecertificeerde kaartplotter.';

  @override
  String get map_chartsNoticeUse =>
      'Gebruik voor navigatie officiële, actuele NOAA-zeekaarten (op papier, of NOAA-ENC\'s in een gecertificeerde kaartplotter) met de nieuwste Berichten aan Zeevarenden.';

  @override
  String get map_downloadForDetail => 'Download een regio voor meer detail';

  @override
  String get map_noCharts => 'Hier geen zeekaarten';

  @override
  String get map_myLocation => 'Mijn locatie';

  @override
  String get map_zoomIn => 'Inzoomen';

  @override
  String get map_zoomOut => 'Uitzoomen';

  @override
  String get gps_on => 'GPS aan';

  @override
  String get gps_off => 'GPS uit';

  @override
  String get gps_noPosition =>
      'Nog geen positie. Buiten kan de eerste een paar minuten duren.';

  @override
  String get gps_position => 'Positie';

  @override
  String get gps_altitude => 'Hoogte';

  @override
  String get gps_turnOnTitle => 'GPS aanzetten?';

  @override
  String get gps_turnOnBody =>
      'De GPS van de radio staat uit. Een positie vinden kan een paar minuten duren.';

  @override
  String get gps_turnOn => 'Aanzetten';

  @override
  String get gps_notNow => 'Niet nu';

  @override
  String get map_zoomInForCharts => 'Zoom in om je zeekaarten te zien';

  @override
  String map_downloadRegion(String region, String size) {
    return '$region downloaden · $size';
  }

  @override
  String get mapLayers_title => 'Kaartlagen';

  @override
  String get mapLayers_mapType => 'Kaarttype';

  @override
  String get mapLayers_standard => 'Standaard';

  @override
  String get mapLayers_usgs => 'USGS-topo';

  @override
  String get mapLayers_charts => 'Zeekaarten';

  @override
  String get mapLayers_notDownloaded => 'Niet gedownload';

  @override
  String get mapLayers_details => 'Kaartdetails';

  @override
  String get mapLayers_contours => 'Hoogtelijnen';

  @override
  String get mapLayers_hillShading => 'Reliëfschaduw';

  @override
  String get mapLayers_places => 'Plaatsen';

  @override
  String get mapLayers_parks => 'Parken';

  @override
  String get mapLayers_dark => 'Donkere kaart';

  @override
  String get mapLayers_downloadedAreas => 'Gedownloade gebieden';

  @override
  String get mapLayers_nodes => 'Nodes';

  @override
  String get mapLayers_pins => 'Spelden';

  @override
  String get mapLayers_guessed => 'Geschat';

  @override
  String get mapLayers_moreFilters => 'Meer filters';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Laatst gezien, sleutelprefix, overlappingen';

  @override
  String get map_legend => 'Legenda';

  @override
  String get scanner_map => 'Kaart';

  @override
  String get structured_openMap => 'Kaart openen';

  @override
  String get structured_addToCalendar => 'Aan agenda toevoegen';

  @override
  String get structured_details => 'Details';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Evenement';

  @override
  String get structured_notice => 'Mededeling';

  @override
  String get structured_repeaterStatus => 'Repeaterstatus';

  @override
  String get repeaterStatus_stateCritical => 'kritiek';

  @override
  String get repeaterStatus_stateVeryLow => 'zeer laag';

  @override
  String get repeaterStatus_stateLow => 'laag';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'wacht op zijn advertentie';

  @override
  String get repeaterStatus_unreachable => 'onbereikbaar';

  @override
  String get repeaterStatus_noReading => 'geen meting';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'herhalen aan';

  @override
  String get repeaterStatus_repeatOff => 'herhalen uit';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count min';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count u';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count d';
  }

  @override
  String repeaterStatus_ago(String time) {
    return '$time geleden';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'volgende peiling over $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gemiste peilingen',
      one: '$count gemiste peiling',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'was $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'laatste stap $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'voor $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'meting $value genegeerd';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Pagina $page van $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Alleen simulatie';

  @override
  String get structured_allDay => 'Hele dag';

  @override
  String get structured_calendarFailed => 'Kon de agenda niet openen';

  @override
  String get structured_today => 'Vandaag';

  @override
  String get structured_tomorrow => 'Morgen';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Over $count dagen',
      one: 'Over 1 dag',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Voorbij';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Dag $day van $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen',
      one: '1 dag',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Einddatum';

  @override
  String get dialog_eventSameDay => 'Zelfde dag';

  @override
  String get structured_map => 'Kaart';

  @override
  String get structured_navigate => 'Navigeren';

  @override
  String get route_otherApp => 'Openen in andere app';

  @override
  String get navigate_otherApp => 'Andere app';

  @override
  String get navigate_showDownload => 'Download tonen';

  @override
  String get navigate_pickStart => 'Start kiezen';

  @override
  String navigate_routingMissing(String region) {
    return 'Offline routes voor $region staan niet op deze telefoon.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'De download is $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Voor dit gebied zijn nog geen offline routes.';

  @override
  String get navigate_noPosition =>
      'Geen GPS-positie. Kies een start op de kaart of gebruik een andere app.';

  @override
  String get structured_channel => 'Kanaal';

  @override
  String get structured_contact => 'Contact';

  @override
  String get structured_room => 'Ruimte';

  @override
  String get structured_repeater => 'Repeater';

  @override
  String get structured_sensor => 'Sensor';

  @override
  String get structured_joinChannel => 'Toetreden tot kanaal';

  @override
  String get structured_addContact => 'Contact toevoegen';

  @override
  String get structured_addRoom => 'Ruimte toevoegen';

  @override
  String get structured_addRepeater => 'Repeater toevoegen';

  @override
  String get structured_addSensor => 'Sensor toevoegen';

  @override
  String get structured_open => 'Chat openen';

  @override
  String get structured_added => 'Toegevoegd';

  @override
  String get tray_add => 'Toevoegen';

  @override
  String get tray_myLocation => 'Mijn locatie';

  @override
  String get tray_pointOnMap => 'Punt op kaart';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Evenement';

  @override
  String get tray_notice => 'Mededeling';

  @override
  String get tray_noRadioPosition =>
      'Je radio heeft nog geen positie. Kies er een op de kaart.';

  @override
  String get location_sendPositionOnly => 'Alleen de positie';

  @override
  String get location_sendWithMotion => 'Positie, koers, snelheid en hoogte';

  @override
  String get location_time => 'Tijdstip';

  @override
  String get location_timeNow => 'Nu';

  @override
  String get location_motionNotKnown =>
      'Koers en snelheid zijn nog niet bekend';

  @override
  String get add_title => 'Nieuw kanaal of contact';

  @override
  String get add_or => 'Of';

  @override
  String get add_hashtagRow => 'Toetreden tot een hashtag-kanaal';

  @override
  String get add_hashtagRowHelp => 'Typ de naam na het #';

  @override
  String get add_keyRow => 'Een naam en een sleutel invoeren';

  @override
  String get add_keyRowHelp =>
      'De geheime sleutel van een kanaal, of de openbare sleutel van een contact';

  @override
  String get add_name => 'Naam';

  @override
  String get add_key => 'Sleutel';

  @override
  String get add_keyInvalid =>
      'De sleutel van een kanaal is 32 tekens, die van een contact 64.';

  @override
  String get add_typePerson => 'Persoon';

  @override
  String get add_box => 'Plakken of typen';

  @override
  String get add_boxHint =>
      'Een meshcore://-link, <key:type:name>, #hashtag of een sleutel';

  @override
  String get add_paste => 'Plakken';

  @override
  String get add_clipboardEmpty => 'Er is niets om te plakken.';

  @override
  String get add_unreadableTitle => 'Nog niets om toe te voegen';

  @override
  String get add_unreadable =>
      'Voor een contact: een meshcore://-link, <key:type:name>, een contactkaart of een sleutel van 64 tekens. Voor een kanaal: een meshcore://-link, een #hashtag, of een geheime sleutel van 32 tekens met de naam.';

  @override
  String get add_contactName => 'Naam (optioneel)';

  @override
  String get add_scanInstructions =>
      'Scan de QR-code van een contact of kanaal';

  @override
  String get add_scanUnreadable => 'Die QR-code is geen contact of kanaal.';

  @override
  String get copy_link => 'Link kopiëren';

  @override
  String get copy_asText => 'Kopiëren als tekst';

  @override
  String get share_asText => 'Als tekst';

  @override
  String get dialog_insert => 'Invoegen';

  @override
  String get dialog_eventTitle => 'Titel';

  @override
  String get dialog_eventDate => 'Datum';

  @override
  String get dialog_eventStart => 'Begin';

  @override
  String get dialog_eventEnd => 'Einde';

  @override
  String get dialog_eventNoEnd => 'Geen eindtijd';

  @override
  String get dialog_eventPlace => 'Plaats (optioneel)';

  @override
  String get dialog_pickOnMap => 'Kies op kaart';

  @override
  String get dialog_sosTitle => 'SOS sturen';

  @override
  String get dialog_sosText => 'Wat is er gebeurd?';

  @override
  String get sos_alsoPublic => 'Ook naar Public sturen';

  @override
  String get sos_alsoPublicHint =>
      'Iedereen binnen bereik kan het lezen, ook je positie. Eén keer verstuurd.';

  @override
  String get sos_askingRadio => 'De radio wordt om zijn positie gevraagd…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Positie van de radio van $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Geen nieuwe positie. Laatst bekend $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Laatst bekende positie, tijdstip onbekend.';

  @override
  String get sos_positionTyped =>
      'Je eigen positie: elke herhaling stuurt die.';

  @override
  String get sos_repeats =>
      'Herhaalt elke 2 min met je positie tot je annuleert; elke 5 min na een ‘Begrepen’.';

  @override
  String get sos_publicOnce => 'In Public gaat het één keer weg.';

  @override
  String get sos_traxOnly => 'TRAX-modus: alleen TRAX-radio\'s horen het.';

  @override
  String sos_replacesOther(String chat) {
    return 'Dit annuleert je SOS in $chat.';
  }

  @override
  String get sos_active => 'Je SOS is actief';

  @override
  String sos_lastSent(String time) {
    return 'Laatst verstuurd $time';
  }

  @override
  String get sos_waitingForRadio => 'Wacht op de radio om het te versturen';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Begrepen ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Nog geen ‘Begrepen’';

  @override
  String get sos_cancel => 'SOS annuleren';

  @override
  String sos_cancelBody(String chat) {
    return 'Iedereen in $chat krijgt ‘SOS cancelled’.';
  }

  @override
  String get sos_keep => 'SOS houden';

  @override
  String get sos_cancelPending =>
      'SOS geannuleerd. Gaat weg zodra de radio verbonden is.';

  @override
  String sos_stopped(String time) {
    return 'SOS gestopt toen MeshTrax sloot. Laatst verstuurd $time.';
  }

  @override
  String get sos_sendAgain => 'Opnieuw sturen';

  @override
  String get sos_gotIt => 'Begrepen';

  @override
  String sos_updated(String time) {
    return 'Bijgewerkt $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Geannuleerd $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Verstuurd $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Je SOS is actief · laatst verstuurd $time';
  }

  @override
  String get sos_activeWaiting => 'Je SOS is actief · wacht op de radio';

  @override
  String get sos_stoppedSendAgain => 'Je SOS is gestopt · Opnieuw sturen';

  @override
  String get sos_cancelledWaiting => 'SOS geannuleerd · wacht op de radio';

  @override
  String get sos_dndStepsSamsung =>
      'Instellingen gaat open bij Niet storen. Tik op App-meldingen, dan op Apps toevoegen, kies MeshTrax en zet alleen SOS-meldingen aan.';

  @override
  String get sos_dndStepsOther =>
      'Instellingen gaat open bij SOS-meldingen: zet Niet storen negeren aan. Heeft je telefoon daar zo\'n schakelaar niet, open dan Niet storen, zoek de apps die mogen onderbreken, voeg MeshTrax toe en zet SOS-meldingen aan.';

  @override
  String get notification_sosChannel => 'SOS-meldingen';

  @override
  String get notification_sosChannelDescription =>
      'Een SOS aan jou of in een chat waar je in zit';

  @override
  String notification_sosFrom(String name) {
    return 'SOS van $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS geannuleerd door $name';
  }

  @override
  String get notification_mySosChannel => 'Je SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Je eigen SOS, zolang die actief is';

  @override
  String get appSettings_sosAlerts => 'SOS-meldingen';

  @override
  String get appSettings_sosAlways =>
      'Een SOS meldt zich altijd, ook in een gedempte chat of met berichtmeldingen uit.';

  @override
  String get appSettings_sosThroughDnd => 'Hij klinkt ook bij Niet storen.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Niet storen dempt hem. Tik om hem door te laten.';

  @override
  String get appSettings_sosBlocked =>
      'De telefoon heeft SOS-meldingen uitgezet. Tik om ze aan te zetten.';

  @override
  String get appSettings_sosApple =>
      'Focus en de stille modus kunnen hem op dit apparaat nog steeds stil maken.';

  @override
  String get appSettings_sosOff =>
      'Meldingen staan uit, dus SOS-meldingen ook.';

  @override
  String get dialog_noticeTitle => 'Mededeling';

  @override
  String get dialog_noticeText => 'Wat moet iedereen weten?';

  @override
  String get dialog_labelTitle => 'Punt op kaart';

  @override
  String get dialog_note => 'Notitie (optioneel)';

  @override
  String get paste_convertLocation =>
      'Lijkt op een kaartlink. Omzetten naar een locatie?';

  @override
  String get paste_convertEvent =>
      'Lijkt op een gedeelde agenda-afspraak. Omzetten naar een evenement?';

  @override
  String get paste_convert => 'Omzetten';

  @override
  String get paste_resolveFailed => 'Kon de link niet opzoeken';

  @override
  String get paste_shortLinkNoPosition =>
      'Deze korte link bevat geen positie. Open hem in je kaarten-app en kopieer de coördinaten.';

  @override
  String get pinned_dismiss => 'Sluiten';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Toetreden tot kanaal $name?';
  }

  @override
  String link_addContactBody(String name) {
    return '$name toevoegen aan je contacten?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Je zit al in $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Toegetreden tot $name';
  }

  @override
  String get map_pickPositionHint => 'Tik op de kaart om een positie te kiezen';

  @override
  String get map_legendMesh => 'Mesh';

  @override
  String get chartLegend_title => 'Kaartsymbolen';

  @override
  String get chartLegend_sectionBuoys => 'Boeien en bakens';

  @override
  String get chartLegend_sectionLights => 'Lichten';

  @override
  String get chartLegend_sectionHazards => 'Gevaren';

  @override
  String get chartLegend_sectionTides => 'Getijden en stromingen';

  @override
  String get chartLegend_sectionDepths => 'Diepten en zeebodem';

  @override
  String get chartLegend_sectionAreas => 'Gebieden, vaarbanen en lijnen';

  @override
  String get chartLegend_sectionLandmarks => 'Herkenningspunten';

  @override
  String get chartLegend_sectionAbbreviations => 'Afkortingen';

  @override
  String get chartLegend_chartNo1 => 'Alle kaartsymbolen: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Groene stompe ton';

  @override
  String get chartLegend_portBuoyHint =>
      'Houd hem links als je van zee binnenvaart';

  @override
  String get chartLegend_starboardBuoy => 'Rode spitse ton';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Houd hem rechts bij het binnenvaren: op de terugweg hoort rood rechts';

  @override
  String get chartLegend_junctionBuoy => 'Ton met banden';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Een splitsing van vaargeulen: behandel hem als de kleur van de bovenste band';

  @override
  String get chartLegend_safeWaterBuoy => 'Rood-witte strepen';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Rondom veilig water, vaak bij de ingang van een vaargeul';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Zwart-rode banden';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Een klein gevaar met veilig water eromheen: afstand houden';

  @override
  String get chartLegend_specialBuoy => 'Gele ton';

  @override
  String get chartLegend_specialBuoyHint =>
      'Bijzondere markering, niet om op te sturen: ankerplaats, kabel, onderzoek';

  @override
  String get chartLegend_cardinalBuoy => 'Zwart en geel';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Kardinale markering: passeer aan de kant waarnaar hij genoemd is (zeldzaam in de VS)';

  @override
  String get chartLegend_mooringBuoy => 'Meerboei';

  @override
  String get chartLegend_portBeacon => 'Groen vierkant baken';

  @override
  String get chartLegend_portBeaconHint =>
      'Zoals een groene ton: links houden bij het binnenvaren';

  @override
  String get chartLegend_starboardBeacon => 'Rood driehoekig baken';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Zoals een rode ton: rechts houden bij het binnenvaren';

  @override
  String get chartLegend_otherBeacon => 'Ruitvormig baken';

  @override
  String get chartLegend_otherBeaconHint =>
      'Informatie of een waarschuwing, geen kant van de vaargeul';

  @override
  String get chartLegend_beaconTower => 'Lichttoren of bakenconstructie';

  @override
  String get chartLegend_topmark => 'Topteken';

  @override
  String get chartLegend_topmarkHint =>
      'De vorm boven op een markering vult de betekenis aan';

  @override
  String get chartLegend_light => 'Licht';

  @override
  String get chartLegend_lightHint =>
      'De magenta lichtvlek markeert een licht; het label vertelt hoe het knippert';

  @override
  String get chartLegend_lightExample => 'Groen schitterlicht, elke 4 seconden';

  @override
  String get chartLegend_lightExampleHint =>
      'Label van een licht: karakter, kleur, dan periode';

  @override
  String get chartLegend_lightFixed => 'Vast licht';

  @override
  String get chartLegend_lightFixedHint => 'Een continu brandend licht';

  @override
  String get chartLegend_lightFlashing => 'Schitterlicht';

  @override
  String get chartLegend_lightFlashingHint =>
      'Korte schitteringen, met langere duisternis ertussen';

  @override
  String get chartLegend_lightGroup => 'Groepschitterlicht';

  @override
  String get chartLegend_lightGroupHint =>
      'Schitteringen in groepen, hier 2, dan donker';

  @override
  String get chartLegend_lightComposite => 'Samengestelde groep';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 schitteringen, dan 1: markeert een splitsing van vaargeulen';

  @override
  String get chartLegend_lightQuick => 'Flikkerlicht';

  @override
  String get chartLegend_lightQuickHint => 'Ongeveer één flits per seconde';

  @override
  String get chartLegend_lightIsophase => 'Isofase';

  @override
  String get chartLegend_lightIsophaseHint => 'Even lang licht als donker';

  @override
  String get chartLegend_lightOcculting => 'Onderbroken licht';

  @override
  String get chartLegend_lightOccultingHint => 'Langer aan dan uit';

  @override
  String get chartLegend_lightMorse => 'Morsecode A';

  @override
  String get chartLegend_lightMorseHint => 'Kort, lang: veilig water';

  @override
  String get chartLegend_lightAlternating => 'Alternerend licht';

  @override
  String get chartLegend_lightAlternatingHint => 'Wisselt van kleur';

  @override
  String get chartLegend_lightColours => 'Wit, rood, groen, geel';

  @override
  String get chartLegend_lightPeriod => 'Periode';

  @override
  String get chartLegend_lightPeriodHint =>
      'Seconden voor één volledige cyclus';

  @override
  String get chartLegend_rock => 'Rots onder water';

  @override
  String get chartLegend_rockHint => 'Altijd bedekt, maar kan ondiep liggen';

  @override
  String get chartLegend_rockAwash => 'Rots op waterhoogte';

  @override
  String get chartLegend_rockAwashHint =>
      'Bij laagwater vlak bij het oppervlak';

  @override
  String get chartLegend_rockCovers => 'Droogvallende rots';

  @override
  String get chartLegend_rockCoversHint =>
      'Zichtbaar bij laagwater, bedekt bij hoogwater';

  @override
  String get chartLegend_wreckDangerous => 'Gevaarlijk wrak';

  @override
  String get chartLegend_wreckDangerousHint => 'Ondiep genoeg om te raken';

  @override
  String get chartLegend_wreck => 'Wrak';

  @override
  String get chartLegend_wreckHint =>
      'Diep genoeg voor boten aan het oppervlak; niet ankeren';

  @override
  String get chartLegend_wreckShowing => 'Zichtbaar wrak';

  @override
  String get chartLegend_wreckShowingHint => 'Een deel steekt boven water uit';

  @override
  String get chartLegend_obstruction => 'Obstakel';

  @override
  String get chartLegend_obstructionHint =>
      'Iets op de bodem; met diepte als die bekend is';

  @override
  String get chartLegend_foulGround => 'Onreine grond';

  @override
  String get chartLegend_foulGroundHint =>
      'Veilig om over te varen, maar niet ankeren of met een sleepnet vissen';

  @override
  String get chartLegend_hazardArea => 'Rand van een gevarengebied';

  @override
  String get chartLegend_hazardAreaHint =>
      'Rotsen, wrakken of obstakels binnenin';

  @override
  String get chartLegend_pile => 'Paal of staak';

  @override
  String get chartLegend_floodStream => 'Vloedstroom';

  @override
  String get chartLegend_floodStreamHint =>
      'Getijstroom terwijl het water stijgt';

  @override
  String get chartLegend_ebbStream => 'Ebstroom';

  @override
  String get chartLegend_ebbStreamHint => 'Getijstroom terwijl het water zakt';

  @override
  String get chartLegend_current => 'Stroming';

  @override
  String get chartLegend_currentHint =>
      'Stroomt dezelfde kant op, ongeacht het getij';

  @override
  String get chartLegend_rips => 'Stroomrafelingen of draaikolken';

  @override
  String get chartLegend_ripsHint => 'Woelig, kolkend water';

  @override
  String get chartLegend_breakers => 'Brekers';

  @override
  String get chartLegend_breakersHint => 'Golven die breken boven ondiepten';

  @override
  String get chartLegend_sounding => 'Dieptecijfer';

  @override
  String get chartLegend_soundingHint => 'Diepte bij gemiddeld laagwater';

  @override
  String get chartLegend_depthContour => 'Dieptelijn';

  @override
  String get chartLegend_depthContourHint => 'Het label geeft de diepte';

  @override
  String get chartLegend_drying => 'Valt droog bij laagwater';

  @override
  String get chartLegend_dredged => 'Gebaggerde vaargeul';

  @override
  String get chartLegend_dredgedHint => 'Op de aangegeven diepte gehouden';

  @override
  String get chartLegend_swept => 'Geveegd gebied';

  @override
  String get chartLegend_sweptHint => 'Vrij bevonden tot de aangegeven diepte';

  @override
  String get chartLegend_unsurveyed => 'Niet opgemeten';

  @override
  String get chartLegend_unsurveyedHint => 'Geen diepten gemeten';

  @override
  String get chartLegend_weed => 'Kelp of zeewier';

  @override
  String get chartLegend_restricted => 'Beperkt gebied';

  @override
  String get chartLegend_restrictedHint =>
      'Toegang beperkt; de streepjes wijzen naar binnen';

  @override
  String get chartLegend_regulatedLimit => 'Grens van een gereguleerd gebied';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Ankergebied, kabelgebied, schietgebied en meer: zie het label';

  @override
  String get chartLegend_greyLimit => 'Stortgebied, visgebied of kwekerij';

  @override
  String get chartLegend_anchorage => 'Ankerplaats';

  @override
  String get chartLegend_anchorBerth => 'Ankerligplaats';

  @override
  String get chartLegend_noAnchoring => 'Ankeren verboden';

  @override
  String get chartLegend_caution => 'Waarschuwingsgebied';

  @override
  String get chartLegend_cautionHint => 'Wees hier extra voorzichtig';

  @override
  String get chartLegend_trafficLane => 'Verkeersbaan';

  @override
  String get chartLegend_trafficLaneHint =>
      'Grote schepen, één richting: haaks oversteken';

  @override
  String get chartLegend_separationZone => 'Scheidingszone';

  @override
  String get chartLegend_separationZoneHint =>
      'Tussen verkeersbanen: niet binnenvaren';

  @override
  String get chartLegend_precautionary => 'Voorzorgsgebied';

  @override
  String get chartLegend_precautionaryHint => 'Schepen komen samen: let op';

  @override
  String get chartLegend_fairway => 'Vaargeul';

  @override
  String get chartLegend_fairwayHint => 'Een hoofdvaargeul';

  @override
  String get chartLegend_track => 'Aanbevolen koerslijn';

  @override
  String get chartLegend_ferry => 'Veerroute';

  @override
  String get chartLegend_leadingLine => 'Geleidelijn';

  @override
  String get chartLegend_leadingLineHint =>
      'Breng de twee merktekens in lijn om in de vaargeul te blijven';

  @override
  String get chartLegend_cable => 'Onderzeese kabel';

  @override
  String get chartLegend_cableHint => 'Niet ankeren';

  @override
  String get chartLegend_pipeline => 'Onderzeese pijpleiding';

  @override
  String get chartLegend_pipelineHint => 'Niet ankeren';

  @override
  String get chartLegend_overhead => 'Bovengrondse kabel';

  @override
  String get chartLegend_overheadHint =>
      'De doorvaarthoogte staat erbij als VC';

  @override
  String get chartLegend_tower => 'Toren';

  @override
  String get chartLegend_windTurbine => 'Windturbine';

  @override
  String get chartLegend_chimney => 'Schoorsteen';

  @override
  String get chartLegend_mast => 'Mast of antenne';

  @override
  String get chartLegend_church => 'Kerk of torenspits';

  @override
  String get chartLegend_flagstaff => 'Vlaggenmast';

  @override
  String get chartLegend_dome => 'Koepel';

  @override
  String get chartLegend_landmark => 'Ander herkenningspunt';

  @override
  String get chartLegend_abbrAnch => 'Ankerplaats';

  @override
  String get chartLegend_abbrWk => 'Wrak';

  @override
  String get chartLegend_abbrBr => 'Brekers';

  @override
  String get chartLegend_abbrWd => 'Zeewier';

  @override
  String get chartLegend_abbrVar => 'Magnetische variatie';

  @override
  String get chartLegend_abbrVc => 'Doorvaarthoogte onder een brug of kabel';

  @override
  String get chartLegend_abbrTr => 'Toren';

  @override
  String get chartLegend_abbrCh => 'Kerk';

  @override
  String get chartLegend_abbrChy => 'Schoorsteen';

  @override
  String get chartLegend_abbrFs => 'Vlaggenmast';

  @override
  String get chartLegend_abbrTk => 'Tank';

  @override
  String get chartLegend_abbrRBn => 'Radiobaken';

  @override
  String get chartLegend_abbrCg => 'Kustwachtpost';

  @override
  String get chartLegend_abbrRacon => 'Radarbaken: zichtbaar op de radar';

  @override
  String get chartLegend_abbrFog =>
      'Mistsein: hoorn, bel, gong, fluit of sirene';

  @override
  String get chartLegend_abbrVAis =>
      'Virtuele markering: alleen zichtbaar via AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from tot $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Dieper dan $depth';
  }

  @override
  String get parkLegend_title => 'Park- en wandelsymbolen';

  @override
  String get parkLegend_campsite => 'Camping';

  @override
  String get parkLegend_picnicSite => 'Picknickplaats';

  @override
  String get parkLegend_shelter => 'Schuilhut';

  @override
  String get parkLegend_toilets => 'Toiletten';

  @override
  String get parkLegend_drinkingWater => 'Drinkwater';

  @override
  String get parkLegend_parking => 'Parkeerplaats';

  @override
  String get parkLegend_viewpoint => 'Uitzichtpunt';

  @override
  String get parkLegend_attraction => 'Bezienswaardigheid';

  @override
  String get parkLegend_gate => 'Hek';

  @override
  String get parkLegend_telephone => 'Telefoon';

  @override
  String get parkLegend_information => 'Informatiebord';

  @override
  String get parkLegend_guidepost => 'Wegwijzer';

  @override
  String get roadLegend_title => 'Wegen, paden en lijnen';

  @override
  String get roadLegend_freeway => 'Snelweg';

  @override
  String get roadLegend_majorRoad => 'Hoofdweg';

  @override
  String get roadLegend_road => 'Weg';

  @override
  String get roadLegend_track => 'Onverharde weg of veldweg';

  @override
  String get roadLegend_trail => 'Wandelpad';

  @override
  String get roadLegend_walkway => 'Voetpad of fietspad';

  @override
  String get roadLegend_interstate => 'Interstate-snelweg';

  @override
  String get roadLegend_usRoute => 'US-highway';

  @override
  String get roadLegend_stateRoute => 'Staatsweg';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Spoorlijn';

  @override
  String get roadLegend_stream => 'Rivier of beek';

  @override
  String get roadLegend_contour => 'Hoogtelijn';

  @override
  String get roadLegend_park => 'Parkgrens';

  @override
  String get roadLegend_wilderness => 'Wildernisgebied of nationaal bos';

  @override
  String get roadLegend_boundary => 'Staats- of countygrens';

  @override
  String get dialog_noticeExpires => 'Verloopt';

  @override
  String get dialog_noticeNoExpiry => 'Nooit';

  @override
  String get dialog_noticeExpiryRequired =>
      'Kies een datum (verplicht in een ruimte)';

  @override
  String get dialog_noticeExpiryTime => 'Tijd';

  @override
  String get dialog_noticeEndOfDay => 'Einde van de dag';

  @override
  String structured_until(String when) {
    return 'Tot $when';
  }

  @override
  String get structured_expired => 'Verlopen';

  @override
  String get structured_announcement => 'Aankondiging';

  @override
  String structured_locationOf(String name) {
    return 'Locatie van $name';
  }

  @override
  String get reaction_searchHint => 'Emoji zoeken';

  @override
  String get reaction_noResults => 'Geen emoji\'s gevonden';

  @override
  String get share_qrAndLink => 'QR-code en link delen';

  @override
  String get share_roomTitle => 'Ruimte delen';

  @override
  String get share_contactTitle => 'Contact delen';

  @override
  String get share_roomInstructions =>
      'Scan om deze ruimte toe te voegen. Om in te loggen heb je het ruimtewachtwoord nodig.';

  @override
  String get share_contactInstructions => 'Scan om dit contact toe te voegen.';

  @override
  String get clearChat_body =>
      'Verwijder berichten uit deze chat op dit apparaat. Nieuwe berichten blijven hier gewoon binnenkomen.';

  @override
  String get clearChat_olderThanDay => 'Ouder dan 1 dag';

  @override
  String get clearChat_olderThanWeek => 'Ouder dan 1 week';

  @override
  String get clearChat_olderThanMonth => 'Ouder dan 1 maand';

  @override
  String get clearChat_everything => 'Alle berichten';

  @override
  String get chats_markAllRead => 'Alles als gelezen markeren';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chats als gelezen markeren?',
      one: '1 chat als gelezen markeren?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Markeren';

  @override
  String get chats_nothingUnread => 'Geen ongelezen berichten';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De $count getoonde chats als gelezen markeren?',
      one: 'De 1 getoonde chat als gelezen markeren?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Alles';

  @override
  String get chats_filterUnread => 'Ongelezen';

  @override
  String get chats_filterChannels => 'Kanalen';

  @override
  String get chats_filterPeople => 'Mensen';

  @override
  String get chats_filterRooms => 'Ruimtes';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Geen kanalen',
      'people': 'Geen chats met mensen',
      'rooms': 'Geen ruimtes',
      'other': 'Geen chats',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Geen ongelezen kanalen',
      'people': 'Geen ongelezen chats met mensen',
      'rooms': 'Geen ongelezen ruimtes',
      'other': 'Geen ongelezen chats',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Alles tonen';

  @override
  String get chats_draft => 'Concept';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Gedempt';

  @override
  String get chats_pin => 'Vastzetten';

  @override
  String get chats_unpin => 'Losmaken';

  @override
  String get chats_pinned => 'Vastgezet';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Je kunt maximaal $count chats vastzetten',
      one: 'Je kunt 1 chat vastzetten',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Pictogram wijzigen';

  @override
  String get chatIcon_onlyHere => 'Alleen op deze telefoon';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Pictogrammen';

  @override
  String get chatIcon_photo => 'Foto';

  @override
  String get chatIcon_moreEmoji => 'Meer emoji\'s';

  @override
  String get chatIcon_pickEmoji => 'Emoji kiezen';

  @override
  String get chatIcon_choosePhoto => 'Foto kiezen';

  @override
  String get chatIcon_takePhoto => 'Foto maken';

  @override
  String get chatIcon_remove => 'Pictogram verwijderen';

  @override
  String get chatIcon_cropTitle => 'Verschuiven en schalen';

  @override
  String get chatIcon_usePhoto => 'Foto gebruiken';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Zendmast';

  @override
  String get chatIconName_radio => 'Radio';

  @override
  String get chatIconName_test => 'Test';

  @override
  String get chatIconName_signal => 'Signaal';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Waarschuwing';

  @override
  String get chatIconName_medical => 'Medische hulp';

  @override
  String get chatIconName_fire => 'Brand';

  @override
  String get chatIconName_quake => 'Aardbeving';

  @override
  String get chatIconName_power => 'Stroom';

  @override
  String get chatIconName_weather => 'Weer';

  @override
  String get chatIconName_sun => 'Zon';

  @override
  String get chatIconName_snow => 'Sneeuw';

  @override
  String get chatIconName_mountain => 'Berg';

  @override
  String get chatIconName_forest => 'Bos';

  @override
  String get chatIconName_water => 'Water';

  @override
  String get chatIconName_map => 'Kaart';

  @override
  String get chatIconName_flag => 'Vlag';

  @override
  String get chatIconName_camp => 'Kamp';

  @override
  String get chatIconName_waves => 'Golven';

  @override
  String get chatIconName_sailing => 'Zeilen';

  @override
  String get chatIconName_anchor => 'Anker';

  @override
  String get chatIconName_hike => 'Wandelen';

  @override
  String get chatIconName_vehicle => 'Voertuig';

  @override
  String get chatIconName_motorcycle => 'Motorfiets';

  @override
  String get chatIconName_bicycle => 'Fiets';

  @override
  String get chatIconName_boat => 'Boot';

  @override
  String get chatIconName_aircraft => 'Vliegtuig';

  @override
  String get chatIconName_city => 'Stad';

  @override
  String get chatIconName_home => 'Thuis';

  @override
  String get chatIconName_group => 'Groep';

  @override
  String get chatIconName_family => 'Familie';

  @override
  String get chatIconName_heart => 'Hart';

  @override
  String get chatIconName_star => 'Ster';

  @override
  String get chatIconName_chat => 'Chat';

  @override
  String get chatIconName_news => 'Nieuws';

  @override
  String get chatIconName_event => 'Evenement';

  @override
  String get chatIconName_fun => 'Plezier';

  @override
  String get chatIconName_book => 'Boek';

  @override
  String get chatIconName_code => 'Code';

  @override
  String get contact_teleBlockedTitle => 'Geblokkeerd door je radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'De privacy-instellingen van je radio delen dit met niemand, dus $name krijgt het niet. Wijzigen zodat de contacten die je toestaat het krijgen?';
  }

  @override
  String get contact_teleNotNow => 'Niet nu';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Je radio deelt dit met niemand ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Je radio deelt dit met iedereen ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Kan je locatie opvragen';

  @override
  String get pathfinder_meshTitle => 'Een andere mesh?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'De meeste repeaters die sinds het verbinden gehoord zijn, staan in de Pathfinder-kaart ‘$other’, niet in ‘$graph’. Daarnaar overschakelen?';
  }

  @override
  String get pathfinder_meshSwitch => 'Overschakelen';

  @override
  String get pathfinder_meshKeep => 'Deze houden';

  @override
  String get pathfinder_graphNameTitle => 'Naam van de nieuwe kaart';

  @override
  String get pathfinder_graphNameHint => 'Bijvoorbeeld Washington';

  @override
  String get pathfinder_graphCreate => 'Aanmaken';

  @override
  String get route_pathPaved => 'Verhard';

  @override
  String get route_pathDirt => 'Grind';

  @override
  String get route_pathHiking => 'Te voet';

  @override
  String route_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours u $minutes min';
  }

  @override
  String route_to(String destination) {
    return 'Naar $destination';
  }

  @override
  String get route_clear => 'Route wissen';

  @override
  String get route_finding => 'Route zoeken…';

  @override
  String get route_none => 'Geen route gevonden';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'De route eindigt $distance voor $destination, waar de verharde weg ophoudt.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'De route eindigt $distance voor $destination, waar de weg ophoudt.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'De route eindigt $distance voor $destination, waar de paden ophouden.';
  }

  @override
  String get route_directions => 'Routebeschrijving';

  @override
  String get route_here => 'Route hierheen';

  @override
  String route_destinationNow(String destination) {
    return 'Huidige bestemming: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Huidig startpunt: $start';
  }

  @override
  String get route_startNowYou => 'Huidig startpunt: jouw positie';

  @override
  String route_from(String start) {
    return 'Vanaf $start';
  }

  @override
  String get route_fromYou => 'Vanaf jouw positie';

  @override
  String get route_useMyPosition => 'Gebruik mijn positie';

  @override
  String get route_noHeights => 'Geen hoogtegegevens voor dit gebied.';

  @override
  String get route_noHeightsHiking =>
      'Geen hoogtegegevens voor dit gebied, dus de tijd telt geen hoogtemeters mee.';

  @override
  String get route_options => 'Routeopties';

  @override
  String get route_optionsReset => 'Herstellen';

  @override
  String get route_prefer => 'Voorkeur';

  @override
  String get route_dirtFastest => 'Snelste';

  @override
  String get route_dirtBalanced => 'Evenwichtig';

  @override
  String get route_dirtDirect => 'Kortste';

  @override
  String get route_dirtFastestHelp =>
      'Onverharde wegen alleen waar die sneller zijn.';

  @override
  String get route_dirtBalancedHelp =>
      'Een onverharde weg als die echt afstand scheelt.';

  @override
  String get route_dirtDirectHelp =>
      'De kortste weg, hoe traag de onverharde stukken ook zijn.';

  @override
  String get route_avoid => 'Vermijden';

  @override
  String get route_avoidHighways => 'Snelwegen';

  @override
  String get route_avoidTolls => 'Tolwegen';

  @override
  String get route_avoidFerries => 'Veerboten';

  @override
  String get route_hardestTrail => 'Moeilijkste pad';

  @override
  String get route_trailT1 => 'T1 Wandelen';

  @override
  String get route_trailT2 => 'T2 Bergwandelen';

  @override
  String get route_trailT3 => 'T3 Veeleisend bergwandelen';

  @override
  String get route_trailT4 => 'T4 Alpien wandelen';

  @override
  String get route_trailT5 => 'T5 Veeleisend alpien wandelen';

  @override
  String get route_trailT6 => 'T6 Moeilijk alpien wandelen';

  @override
  String get route_climbs => 'Hoogtemeters';

  @override
  String get route_climbsAvoid => 'Vermijden';

  @override
  String get route_climbsSome => 'Beperkt';

  @override
  String get route_climbsAny => 'Onbeperkt';

  @override
  String get route_pace => 'Tempo';

  @override
  String get route_paceSlow => 'Langzaam';

  @override
  String get route_paceNormal => 'Normaal';

  @override
  String get route_paceFast => 'Snel';

  @override
  String get place_nrhp => 'National Register of Historic Places';

  @override
  String get place_textCredit => 'Tekst: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Verder lezen op Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Zoek plaatsen, adressen of coördinaten';

  @override
  String get search_noPlaces =>
      'Download Interessante plaatsen om plaatsen te zoeken. Coördinaten werken ook zonder.';

  @override
  String get search_noResults => 'Geen resultaten';

  @override
  String search_near(String name) {
    return 'bij $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Decimale graden';

  @override
  String get coordFormat_degreesMinutes => 'Graden en minuten';

  @override
  String get coordFormat_dms => 'Graden, minuten, seconden';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Maidenhead-locator';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Bergtop';

  @override
  String get poiKind_volcano => 'Vulkaan';

  @override
  String get poiKind_saddle => 'Bergzadel';

  @override
  String get poiKind_pass => 'Bergpas';

  @override
  String get poiKind_spring => 'Bron';

  @override
  String get poiKind_hotSpring => 'Warmwaterbron';

  @override
  String get poiKind_waterfall => 'Waterval';

  @override
  String get poiKind_cave => 'Grot';

  @override
  String get poiKind_arch => 'Rotsboog';

  @override
  String get poiKind_glacier => 'Gletsjer';

  @override
  String get poiKind_rock => 'Rots';

  @override
  String get poiKind_cliff => 'Klif';

  @override
  String get poiKind_beach => 'Strand';

  @override
  String get poiKind_trailhead => 'Startpunt wandelpad';

  @override
  String get poiKind_campground => 'Camping';

  @override
  String get poiKind_picnicSite => 'Picknickplaats';

  @override
  String get poiKind_hut => 'Berghut';

  @override
  String get poiKind_shelter => 'Schuilhut';

  @override
  String get poiKind_drinkingWater => 'Drinkwater';

  @override
  String get poiCaveat_spring => 'Kan droog of onveilig zijn';

  @override
  String get poiCaveat_drinkingWater => 'Kan afgesloten zijn';

  @override
  String get poiKind_toilets => 'Toiletten';

  @override
  String get poiKind_viewpoint => 'Uitzichtpunt';

  @override
  String get poiKind_attraction => 'Bezienswaardigheid';

  @override
  String get poiKind_observatory => 'Observatorium';

  @override
  String get poiKind_zoo => 'Dierentuin';

  @override
  String get poiKind_themePark => 'Pretpark';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Mijn';

  @override
  String get poiKind_mineShaft => 'Mijnschacht';

  @override
  String get poiKind_adit => 'Mijningang';

  @override
  String get poiKind_ghostTown => 'Spookstad';

  @override
  String get poiKind_ruins => 'Ruïne';

  @override
  String get poiKind_monument => 'Monument';

  @override
  String get poiKind_memorial => 'Gedenkteken';

  @override
  String get poiKind_fort => 'Fort';

  @override
  String get poiKind_historic => 'Historische plaats';

  @override
  String get poiKind_rangerStation => 'Rangerpost';

  @override
  String get poiKind_visitorCenter => 'Bezoekerscentrum';

  @override
  String get poiKind_hospital => 'Ziekenhuis';

  @override
  String get poiKind_police => 'Politie';

  @override
  String get poiKind_fireStation => 'Brandweerkazerne';

  @override
  String get poiKind_emergencyPhone => 'Noodtelefoon';

  @override
  String get poiKind_fuel => 'Tankstation';

  @override
  String get poiKind_restArea => 'Rustplaats';

  @override
  String get poiKind_travelCenter => 'Verzorgingsplaats';

  @override
  String get poiKind_museum => 'Museum';

  @override
  String get poiKind_city => 'Stad';

  @override
  String get poiKind_town => 'Plaats';

  @override
  String get poiKind_locality => 'Gebied';

  @override
  String get poiKind_lake => 'Meer';

  @override
  String get poiKind_river => 'Rivier';

  @override
  String get poiKind_valley => 'Dal';

  @override
  String get poiKind_range => 'Bergketen';

  @override
  String get poiKind_trail => 'Wandelpad';

  @override
  String get poiKind_dirtRoad => 'Onverharde weg';

  @override
  String get poiKind_road => 'Weg';

  @override
  String get poiKind_address => 'Adres';

  @override
  String get poiKind_place => 'Plek';

  @override
  String get offlineMaps_kindRouting => 'Routeplanner';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Routes over paden, onverharde en verharde wegen';

  @override
  String get offlineMaps_kindPoi => 'Interessante plaatsen';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Plaatsen om op te zoeken, met Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Adressen';

  @override
  String get offlineMaps_kindAddressesDetail => 'Huisadressen om op te zoeken';

  @override
  String get offlineMaps_useDrive => 'Schijf gebruiken';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Kaarten van schijf $name, van $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Terug naar internet';

  @override
  String get offlineMaps_keepOpen =>
      'Installeren vanaf de schijf. Houd MeshTrax open.';

  @override
  String get offlineMaps_driveRemoved =>
      'De schijf is verwijderd. Je ziet weer de kaarten van internet.';

  @override
  String get offlineMaps_readingDrive => 'Schijf lezen…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Daar staan geen MeshTrax-kaarten. Kies de map MeshTrax-maps op de schijf.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Schijf niet leesbaar: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      'Installeren vanaf de schijf stoppen?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Wat al geïnstalleerd is, blijft op dit apparaat.';

  @override
  String get offlineMaps_stopDrive => 'Stoppen';

  @override
  String get offlineMaps_keepInstalling => 'Doorgaan';

  @override
  String offlineMaps_install(String size) {
    return '$size installeren';
  }

  @override
  String get offlineMaps_installTotal => 'Installeren';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Dit apparaat heeft nieuwere routegegevens dan de schijf.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'De routegegevens op de schijf dekken niet alle regio\'s op dit apparaat.';

  @override
  String get offlineMaps_kindWaterRouting => 'Vaarrouteplanner';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Routes over het water';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Routes over het water. De bijbehorende zeekaart komt mee.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Routes over het water. De bijbehorende zeekaart wordt ook bijgewerkt.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Wordt opnieuw opgebouwd voor nieuwe zeekaarten';

  @override
  String get map_search => 'Zoeken';

  @override
  String get map_fullScreen => 'Volledig scherm';

  @override
  String get map_leaveFullScreen => 'Volledig scherm verlaten';

  @override
  String get map_fullScreenHintBack =>
      'Druk op Terug of tik op dezelfde knop om volledig scherm te verlaten.';

  @override
  String get map_fullScreenHintTap =>
      'Tik op dezelfde knop om volledig scherm te verlaten.';

  @override
  String get map_fullScreenHintKey =>
      'Druk op Esc of klik op dezelfde knop om volledig scherm te verlaten.';

  @override
  String get route_fromHere => 'Route vanaf hier';

  @override
  String get route_startSet =>
      'Startpunt ingesteld. Kies nu waar je heen wilt.';

  @override
  String get route_noStart =>
      'Geen startpunt. Druk lang op de kaart en kies Route vanaf hier.';

  @override
  String get route_noData =>
      'Download Routeplanner voor deze regio via Offline kaarten.';

  @override
  String get route_pin => 'Geplaatste speld';

  @override
  String get water_yourBoat => 'Je boot';

  @override
  String get water_yourBoatIntro =>
      'Elke vaartocht houdt zich hieraan. Wijzig ze later bij Routeopties.';

  @override
  String water_boatDraft(String draft, String keel) {
    return '$draft diepgang + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance van land';
  }

  @override
  String water_boatMast(String height) {
    return '$height mast';
  }

  @override
  String get water_classRestricted => 'Beperkt gebied';

  @override
  String get water_classCaution => 'Waarschuwingsgebied';

  @override
  String get water_classMilitary => 'Militair gebied';

  @override
  String get water_classAnchorage => 'Ankerplaats';

  @override
  String get water_classDumping => 'Stortgebied';

  @override
  String get water_classTrafficLane => 'Verkeersbaan';

  @override
  String get water_classSeparation => 'Scheidingszone';

  @override
  String get water_classPrecautionary => 'Voorzorgsgebied';

  @override
  String get water_classInshoreTraffic => 'Kustverkeerszone';

  @override
  String get water_classMarineFarm => 'Aquacultuur';

  @override
  String get water_classBridge => 'Brug';

  @override
  String get water_classCable => 'Bovengrondse kabel';

  @override
  String get water_classPipe => 'Bovengrondse pijpleiding';

  @override
  String get water_classConveyor => 'Transportband';

  @override
  String get water_classGate => 'Poort';

  @override
  String get water_movedLand => 'dat punt ligt op land of buiten de zeekaarten';

  @override
  String get water_movedShallow => 'het is daar te ondiep';

  @override
  String get water_movedHazard =>
      'het ligt bij een gevaar dat te ondiep ligt voor de boot';

  @override
  String get water_movedNoEntry => 'daar is invaren verboden';

  @override
  String get water_movedMast => 'daar is iets lager dan de mast';

  @override
  String water_startMoved(String distance, String why) {
    return 'Begint $distance van het gekozen punt: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Eindigt $distance van het gekozen punt: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'De route eindigt $distance voor $destination: volgens de kaart $band diep. Boten met tot $draft diepgang komen erdoor.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'De route eindigt $distance voor $destination: volgens de kaart $band diep, te ondiep om erdoor te komen.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'De route eindigt $distance voor $destination: $objects te laag voor de mast.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'De route eindigt $distance voor $destination: geen gekaart water verbindt ze.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'De route eindigt $distance voor $destination: te lang voor één route. Plan hem in delen.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Kleinste diepte: volgens de kaart $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Laagste doorvaarthoogte $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Laagste doorvaarthoogte $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Ondieper dan $depth';
  }

  @override
  String get water_poorSurvey => 'Slecht opgemeten';

  @override
  String get water_needsOpening => 'moet open';

  @override
  String get water_magneticModelOld =>
      'Peilingen uit een magnetisch model dat tot 2030 geldig is';

  @override
  String water_couldntKeep(String distance) {
    return 'Dichter dan $distance bij land';
  }

  @override
  String get water_onTheWay => 'Onderweg';

  @override
  String water_stretch(String length, String from) {
    return '$length, vanaf $from op de route';
  }

  @override
  String get water_speed => 'Snelheid';

  @override
  String get water_draft => 'Diepgang';

  @override
  String get water_underKeel => 'Water onder de kiel';

  @override
  String get water_preferDepth => 'Voorkeursdiepte';

  @override
  String get water_none => 'Geen';

  @override
  String get water_mastHeight => 'Masthoogte';

  @override
  String get water_offLand => 'Afstand tot land';

  @override
  String get water_avoidLanes => 'Verkeersbanen';

  @override
  String get water_avoidSecurity => 'Veiligheidszones';

  @override
  String get water_avoidOpening => 'Beweegbare bruggen';

  @override
  String get water_notForNavigation => 'Niet voor navigatie';

  @override
  String get water_noData =>
      'Download Vaarrouteplanner voor dit zeekaartgebied via Offline kaarten.';

  @override
  String water_routingMissing(String area) {
    return 'Vaarrouteplanner voor $area staat niet op deze telefoon.';
  }

  @override
  String get route_onLand => 'Route over land';

  @override
  String get route_onWater => 'Route over water';

  @override
  String get water_noTiles => 'Geen vaarrouteplanner hier';

  @override
  String get water_mixedBuilds =>
      'Werk de vaarrouteplanner bij via Offline kaarten: de gebieden komen uit verschillende versies.';

  @override
  String get water_noWater => 'Hier is geen water dat de boot kan bevaren';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Onder $count overspanningen zonder doorvaarthoogte op de kaart',
      one: 'Onder 1 overspanning zonder doorvaarthoogte op de kaart',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Coördinatenformaat';

  @override
  String get map_copyPosition => 'Positie kopiëren';

  @override
  String get sheet_copyKey => 'Sleutel kopiëren';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Beschermd gebied';

  @override
  String get common_more => 'Meer';

  @override
  String get common_less => 'Minder';

  @override
  String get locationSharing_noPosition =>
      'Je radio heeft nog geen locatie, dus niemand kan die zien';

  @override
  String get locationSharing_adverts => 'Locatie in aankondigingen';

  @override
  String get dialog_positionHint => 'Plak coördinaten of een kaartlink';

  @override
  String get dialog_positionUnreadable => 'Hier is geen positie te lezen';

  @override
  String get locationSharing_share => 'Mijn locatie delen';

  @override
  String get chats_advertise => 'Aankondigen';

  @override
  String get tray_drawing => 'Tekening';

  @override
  String get drawing_tabDraw => 'Tekenen';

  @override
  String get drawing_tabPaste => 'Plakken';

  @override
  String get drawing_toolPen => 'Pen';

  @override
  String get drawing_toolLine => 'Lijn';

  @override
  String get drawing_toolRect => 'Rechthoek';

  @override
  String get drawing_toolCircle => 'Cirkel';

  @override
  String get drawing_toolEllipse => 'Ellips';

  @override
  String get drawing_toolArrow => 'Pijl';

  @override
  String get drawing_undo => 'Ongedaan maken';

  @override
  String get drawing_caption => 'Bijschrift';

  @override
  String get drawing_captionHint => 'Optioneel, verschijnt onder de tekening';

  @override
  String drawing_bytes(int used, int max) {
    return '$used van $max bytes';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punten',
      one: '1 punt',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll =>
      'Elk punt dat je hebt getekend, blijft behouden.';

  @override
  String drawing_simplified(String percent) {
    return 'Vereenvoudigd: lijnen wijken hooguit $percent% van de grootte van de tekening af.';
  }

  @override
  String get drawing_tooDetailed =>
      'Te gedetailleerd voor één bericht, zelfs na vereenvoudiging. Maak een pennenstreek ongedaan of gebruik vormen, die veel minder bytes kosten.';

  @override
  String get drawing_empty => 'Teken met je vinger, of kies een vorm.';

  @override
  String get drawing_pasteHint =>
      'Plak een SVG-bestand, of padgegevens zoals M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Deze SVG gebruiken';

  @override
  String get drawing_pasteNote =>
      'Kleuren en vullingen gaan niet mee: alles komt aan als lijnen in de penkleur van de ontvanger.';

  @override
  String get drawing_pasteEmpty => 'Plak eerst SVG-code of padgegevens.';

  @override
  String get drawing_pasteTooBig =>
      'Dat is te groot of te gedetailleerd om te lezen. Plak een kleinere SVG.';

  @override
  String get drawing_pasteUnreadable => 'Dat is geen SVG die de app kan lezen.';

  @override
  String get drawing_pasteNothing =>
      'Die SVG bevat niets zichtbaars om te tekenen.';

  @override
  String get drawing_copySvg => 'SVG kopiëren';

  @override
  String get appSettings_drawings => 'Tekeningen';

  @override
  String get appSettings_drawingsSubtitle =>
      'Als SVG verstuurde afbeeldingen, en hoe ze er hier uitzien';

  @override
  String get drawingSettings_show => 'Tekeningen tonen';

  @override
  String get drawingSettings_showSubtitle =>
      'Uit toont in plaats daarvan de SVG-code';

  @override
  String get drawingSettings_penColor => 'Penkleur';

  @override
  String get drawingSettings_colorCode => 'Kleurcode';

  @override
  String get drawingSettings_lineWidth => 'Lijndikte';

  @override
  String get drawingSettings_glow => 'Gloed';

  @override
  String get drawingSettings_scanlines => 'Scanlijnen';

  @override
  String get drawing_toolRoute => 'Route';

  @override
  String get drawing_toolX => 'Kruisje';

  @override
  String get drawing_routeHint =>
      'Tik om punten toe te voegen. Tik nogmaals op het laatste punt om af te ronden.';

  @override
  String get drawing_mapNone => 'Geen kaart';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Hier tekenen';

  @override
  String get drawing_moveMap => 'Kaart verplaatsen';

  @override
  String get drawing_mapHint =>
      'Schuif en zoom naar de plek en tik dan op Hier tekenen.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance breed';
  }

  @override
  String get drawing_mapNotDownloaded => 'Dit gebied is niet gedownload';

  @override
  String get listFilter_hopsAway => 'Hops verwijderd';

  @override
  String get listFilter_lastHeard => 'Laatst gehoord';

  @override
  String get listFilter_heardAnyTime => 'Altijd';

  @override
  String get listFilter_heardHour => 'Afgelopen uur';

  @override
  String get listFilter_heardTwoDays => 'Laatste 48 uur';

  @override
  String get listFilter_heardWeek => 'Laatste 7 dagen';

  @override
  String settings_radioFirmware(String version) {
    return 'Radiofirmware $version';
  }

  @override
  String get settings_locationTapMap =>
      'Tik op de kaart om de positie te kiezen, of typ de getallen.';

  @override
  String get settings_locationGpsNote =>
      'Met gps aan vervangt de radio deze positie zodra de gps een fix heeft.';

  @override
  String get settings_gpsSleep => 'GPS-slaap';

  @override
  String get settings_gpsSleepAlwaysOn => 'Altijd aan';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wordt elke $count minuten wakker',
      one: 'Wordt elke minuut wakker',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wordt elke $count uur wakker',
      one: 'Wordt elk uur wakker',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Bespaart stroom. De positie kan zo oud zijn.';

  @override
  String get settings_gpsSleepFailed =>
      'De radio heeft de GPS-slaap niet aangepast';

  @override
  String get settings_gpsSleepTrax => 'TRAX houdt het aan tot je TRAX verlaat';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hops',
      one: '1 hop',
      zero: 'Direct',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Zichtlijn';

  @override
  String get los_reachFromMe => 'Radiobereik vanaf mijn positie';

  @override
  String get los_lineFromMe => 'Zichtlijn vanaf mijn positie';

  @override
  String get los_reachFromHere => 'Radiobereik vanaf hier';

  @override
  String los_reachFrom(String name) {
    return 'Radiobereik vanaf $name';
  }

  @override
  String get los_reach => 'Radiobereik';

  @override
  String get los_clear => 'Vrij';

  @override
  String get los_marginal => 'Krap';

  @override
  String get los_blocked => 'Geblokkeerd';

  @override
  String get los_cantTell => 'Onbekend';

  @override
  String get los_checking => 'Controleren…';

  @override
  String get los_failed => 'De zichtlijn kon hier niet worden berekend.';

  @override
  String get los_pickTarget => 'Tik op een persoon of een plek op de kaart.';

  @override
  String get los_noPosition =>
      'Je positie is nog niet bekend. Tik op de kaart om daar te beginnen.';

  @override
  String get los_nothingInWay => 'Niets in de weg.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Het terrein op $distance van je ligt $height boven de lijn.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Het terrein op $distance van het begin ligt $height boven de lijn.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Het terrein op $distance van je komt tot $height van de lijn.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Het terrein op $distance van het begin komt tot $height van de lijn.';
  }

  @override
  String get los_higherHelps => 'Een hogere plek of een hogere antenne helpt.';

  @override
  String los_noContours(String length) {
    return 'Geen hoogtelijnen voor $length van deze lijn.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Geen hoogtelijnen voor $length van deze lijn ($regions).';
  }

  @override
  String get los_noContoursArea =>
      'Geen hoogtelijnen voor een deel van dit gebied.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Geen hoogtelijnen voor een deel van dit gebied ($regions).';
  }

  @override
  String get los_noHeightData => 'Nog geen hoogtegegevens voor dit gebied.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Hoogtelijnen voor $regions downloaden ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Download hier de hoogtelijnen vóór je reis (internet nodig).';

  @override
  String get los_spotBelowLowest => 'Onder zeeniveau: hoogte onbekend.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name is onder zeeniveau: hoogte onbekend.';
  }

  @override
  String get los_youBelowLowest =>
      'Je bent onder zeeniveau: hoogte onbekend. Met GPS aan wordt de hoogte van de radio gebruikt.';

  @override
  String get los_noLinesNear =>
      'Geen hoogtelijnen bij dit uiteinde: hoogte onbekend.';

  @override
  String get los_from => 'Van';

  @override
  String get los_to => 'Naar';

  @override
  String get los_thisRadio => 'Deze radio';

  @override
  String get los_me => 'Ik';

  @override
  String los_meAgo(String age) {
    return 'Ik, $age';
  }

  @override
  String get los_meByHand => 'Ik, positie met de hand ingesteld';

  @override
  String get los_meNotYetGps => 'Ik, positie nog niet bijgewerkt door GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antenne';

  @override
  String get los_handHeld => 'Portofoon';

  @override
  String get los_vehicle => 'Voertuig';

  @override
  String get los_raised => 'Verhoogd';

  @override
  String get los_raisedTitle => 'Verhoogde antenne';

  @override
  String get los_raisedLabel => 'Hoogte boven de grond';

  @override
  String get los_terrainOnly => 'Alleen terrein, uit je hoogtelijnen.';

  @override
  String los_credits(String credits) {
    return 'Hoogtes: $credits';
  }

  @override
  String get los_aboutTitle => 'Over zichtlijn';

  @override
  String get los_helpBody =>
      'Het antwoord komt alleen van het terrein, gelezen uit de hoogtelijnen die je hebt gedownload. Het weet niets van bomen, gebouwen, mensen, hoogspanningslijnen of andere antennes, en een heuveltop kan tot één hoogtelijn hoger zijn dan getekend.\n\n“Vrij” betekent dat het terrein niet in de weg zit. Dat belooft niet dat een bericht aankomt. “Krap” betekent dat het terrein dicht bij de lijn komt. “Geblokkeerd” betekent dat het terrein in de weg zit: een bericht kan nog over één lage rug komen, maar reken er niet op.\n\nTest het in het veld met je eigen radio\'s voordat je erop vertrouwt.';

  @override
  String los_reachShaded(String distance) {
    return 'Ingekleurd: vrij terrein naar een portofoon, tot $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Sommig terrein is niet te berekenen (onder zeeniveau) en dus niet ingekleurd.';

  @override
  String get los_reachTapHint =>
      'Tik op de kaart of een naam voor de zichtlijn daarheen.';

  @override
  String get los_positionGuessed => 'Positie geschat';

  @override
  String los_positionGuessedVia(String names) {
    return 'Positie geschat, gehoord via $names';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Verder kijken ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Niemand met een positie binnen $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Hoogtelijnen voor zichtlijn';

  @override
  String get contacts_deleteComesBack =>
      'Je radio slaat dit soort contact zelf op, dus het komt terug zodra het weer wordt gehoord.';

  @override
  String get tray_contact => 'Contact';

  @override
  String get shareContact_title => 'Contact delen';

  @override
  String get shareContact_myContact => 'Mijn contact';

  @override
  String get regions_title => 'Regio\'s';

  @override
  String get regions_settingsSubtitle =>
      'Berichten van een kanaal binnen één gebied houden';

  @override
  String get regions_intro =>
      'Een regio houdt de berichten van een kanaal bij de repeaters die één gebied bedienen. Een repeater die de regio niet kent, geeft het bericht niet door, dus gebruik de namen die de repeaters in je gebied gebruiken.';

  @override
  String get regions_yourRegions => 'Je regio\'s';

  @override
  String get regions_empty =>
      'Nog geen regio\'s. Voeg de naam toe die de repeaters in je gebied gebruiken.';

  @override
  String get regions_add => 'Regio toevoegen';

  @override
  String get regions_nameLabel => 'Naam van de regio';

  @override
  String get regions_nameHelp =>
      'Hoofdletters tellen: SF en sf zijn twee verschillende regio\'s.';

  @override
  String get regions_nameBadCharacter =>
      'Spaties, punten, komma\'s en de meeste leestekens zijn niet toegestaan.';

  @override
  String get regions_nameTooLong => 'Te lang: hooguit 30 bytes.';

  @override
  String get regions_nameExists => 'Staat al in je lijst.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gebruikt door $count kanalen',
      one: 'Gebruikt door 1 kanaal',
      zero: 'Geen kanaal gebruikt hem',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count kanalen gebruiken deze regio. Ze hebben daarna geen regio meer.',
      one: '1 kanaal gebruikt deze regio. Het heeft daarna geen regio meer.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Standaardregio van de radio';

  @override
  String get regions_radioDefaultHelp =>
      'Opgeslagen op de radio. Kanalen zonder eigen regio, directe berichten en adverts gebruiken hem, vanuit elke app.';

  @override
  String get regions_none => 'Geen';

  @override
  String get regions_radioNoAnswer =>
      'De radio heeft de wijziging niet overgenomen. Probeer het opnieuw.';

  @override
  String get regions_inQr => 'Regio in kanaal-QR-codes';

  @override
  String get regions_inQrSubtitle =>
      'Aan: de QR-code van een kanaal bevat zijn regio, en een gescande code stelt de regio in die hij bevat.';

  @override
  String get regions_unsupported =>
      'De firmware van deze radio is te oud voor regio\'s.';

  @override
  String get channelRegion_title => 'Regio';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Geen (standaard van de radio: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Overal (geen regio)';

  @override
  String get channelRegion_help =>
      'Berichten in dit kanaal gaan alleen via repeaters die zijn regio kennen.';

  @override
  String get channelRegion_manage => 'Regio\'s beheren';

  @override
  String channelRegion_qrLine(String name) {
    return 'Regio: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Welke regio\'s deze repeater doorgeeft';

  @override
  String get repeaterRegions_reading => 'Regio\'s van de repeater lezen…';

  @override
  String get repeaterRegions_tooOld =>
      'De firmware van deze repeater is te oud om zijn regio\'s hier te beheren. Hij heeft 1.15 of nieuwer nodig.';

  @override
  String get repeaterRegions_noAnswer =>
      'De repeater gaf geen antwoord. Probeer het opnieuw.';

  @override
  String get repeaterRegions_noRegion => 'Berichten zonder regio herhalen';

  @override
  String get repeaterRegions_noRegionHelp =>
      'De meeste mensen versturen zonder regio. Uitgeschakeld geeft deze repeater hun berichten niet meer door.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Berichten zonder regio niet meer herhalen?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Iedereen in de buurt die geen regio gebruikt, wordt niet meer door deze repeater herhaald.';

  @override
  String get repeaterRegions_turnOff => 'Uitschakelen';

  @override
  String get repeaterRegions_own => 'Eigen regio van de repeater';

  @override
  String get repeaterRegions_ownHelp =>
      'Zijn adverts gebruiken hem, en ook zijn antwoorden als hij niet weet in welke regio een verzoek binnenkwam.';

  @override
  String get repeaterRegions_onRepeater => 'Regio\'s op deze repeater';

  @override
  String get repeaterRegions_empty =>
      'Nog geen regio\'s. Een bericht met een regio wordt hier pas herhaald als zijn regio is toegevoegd.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'De lijst van de repeater is lang en zijn antwoord werd afgekapt, dus hier kunnen regio\'s ontbreken.';

  @override
  String get repeaterRegions_repeated => 'Wordt herhaald';

  @override
  String get repeaterRegions_notRepeated => 'Wordt niet herhaald';

  @override
  String repeaterRegions_removeTitle(String name) {
    return '$name van de repeater verwijderen?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'De repeater heeft nog regio\'s onder deze. Verwijder die eerst.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'De repeater zei: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Uit je regio\'s';

  @override
  String get repeaterRegions_alreadyThere => 'Staat al op deze repeater.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Regio $name meenemen';
  }

  @override
  String get channelRegion_nearbyOption => 'Alleen dichtbij (geen repeaters)';

  @override
  String get channelRegion_nearby => 'Alleen dichtbij';

  @override
  String get channelRegion_nearbyHelp =>
      'Alleen radio\'s binnen bereik horen het. Eén keer verzonden, zonder herhaalpogingen.';

  @override
  String get channelRegion_nearbyTrip =>
      'TRAX-berichten in dit kanaal worden niet doorgegeven door andere radio\'s.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regio\'s: $names, en berichten zonder regio';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regio\'s: alleen $names, geen berichten zonder regio';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Geen regio\'s';

  @override
  String get nearbyRegions_nothing =>
      'Herhaalt niets: geen regio\'s en geen berichten zonder regio';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago geleden';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaters in de buurt',
      one: '1 repeater in de buurt',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Geen repeater in de buurt draagt hem';

  @override
  String get regions_heardNearby => 'Gehoord van repeaters in de buurt';

  @override
  String regions_nearbySpelling(String name) {
    return 'Repeaters in de buurt schrijven het als $name';
  }

  @override
  String get regions_useSpelling => 'Gebruiken';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Een die je niet kent (code $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Verzonden in $region · geen teken van wie het kreeg. Repeaters die $region niet kennen, laten het vallen.';
  }

  @override
  String get myLocation_title => 'Mijn locatie';

  @override
  String get myLocation_onlyYou => 'Alleen jij';

  @override
  String get myLocation_people => 'Mensen die je koos, kunnen vragen';

  @override
  String get myLocation_everyone =>
      'Iedereen die op je radio is opgeslagen, kan vragen';

  @override
  String get myLocation_adverts => 'In je advertenties';

  @override
  String get myLocation_gpsNoFix => 'GPS aan, nog geen fix';

  @override
  String get myLocation_radioGps => 'GPS van de radio';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Fix $ago geleden · $position';
  }

  @override
  String get myLocation_noFix => 'Nog geen fix.';

  @override
  String get myLocation_offSaves => 'Uit spaart batterij.';

  @override
  String myLocation_lastFix(String time) {
    return 'Laatste fix om $time.';
  }

  @override
  String get myLocation_inAdverts => 'In mijn advertenties';

  @override
  String get myLocation_advertsHint => 'Iedereen die je radio hoort';

  @override
  String get myLocation_advertsInfo =>
      'Je advertenties brengen je locatie naar iedereen die ze hoort: de GPS-fix, of met de GPS uit de laatste fix of een ingetypte locatie. Ze gaan alleen de lucht in als jij er een verstuurt, of TRAX dat doet.';

  @override
  String get myLocation_peopleWho => 'Wie kan vragen';

  @override
  String get myLocation_nobody => 'Niemand';

  @override
  String myLocation_allSaved(int count) {
    return 'Iedereen die op je radio is opgeslagen ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Kies in plaats daarvan mensen';

  @override
  String get myLocation_batterySensors => 'Batterij en sensoren';

  @override
  String get myLocation_peopleHint =>
      'Zij kunnen je radio vragen waar hij is, en naar zijn batterij.';

  @override
  String get myLocation_addSomeone => 'Iemand toevoegen';

  @override
  String myLocation_search(int count) {
    return 'Zoek in $count contacten';
  }

  @override
  String get myLocation_recent => 'Recente berichten';

  @override
  String get myLocation_canAsk => 'Kan vragen';

  @override
  String get myLocation_gpsFix => 'GPS-fix';

  @override
  String get myLocation_fix3d => '3D-fix';

  @override
  String get myLocation_fix2d => '2D-fix';

  @override
  String get myLocation_fixNow => 'Fix';

  @override
  String get myLocation_noFixNow => 'Geen fix';

  @override
  String get myLocation_satellitesLabel => 'Satellieten in gebruik';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satellieten',
      one: '1 satelliet',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Zoekt naar een fix';

  @override
  String myLocation_searching(String time) {
    return 'Zoekt al $time';
  }

  @override
  String get myLocation_gpsPeriod => 'GPS-interval';

  @override
  String myLocation_every(String time) {
    return 'Elke $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Volgende fix';

  @override
  String myLocation_nextFix(String time) {
    return 'Volgende fix over $time';
  }

  @override
  String get myLocation_gpsSwitch => 'GPS-schakelaar';

  @override
  String get myLocation_switchedOff => 'Uit op de radio';

  @override
  String get myLocation_locateNow => 'Nu lokaliseren';

  @override
  String get myLocation_locateFailed => 'De GPS werd niet wakker';

  @override
  String get iconHelp_title => 'Wat de pictogrammen betekenen';

  @override
  String get iconHelp_tap =>
      'Tik op een pictogram in de balk om het te openen.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Batterij van de radio';

  @override
  String get iconHelp_batteryText => 'Tik voor het voltage.';

  @override
  String get iconHelp_signal => 'Signaal';

  @override
  String get iconHelp_signalText =>
      'Hoe goed je radio de beste repeater bij je in de buurt hoort. Tik voor de lijst.';

  @override
  String get iconHelp_repeaters => 'Gehoorde repeaters';

  @override
  String get iconHelp_repeatersText =>
      'Hoeveel · code van de beste · hoe lang geleden';

  @override
  String get iconHelp_traxOff => 'TRAX-modus uit';

  @override
  String get iconHelp_traxOn => 'TRAX-modus aan';

  @override
  String get iconHelp_traxOnText =>
      'Je radio staat op de frequentie van de groep.';

  @override
  String get iconHelp_who => 'Mijn locatie: wie die kan zien';

  @override
  String get iconHelp_people => 'Mensen die je koos';

  @override
  String get iconHelp_peopleText => 'Zij kunnen je radio vragen waar hij is.';

  @override
  String get iconHelp_advertsText => 'Iedereen die je radio hoort.';

  @override
  String get iconHelp_gps => 'Mijn locatie: GPS van de radio';

  @override
  String get iconHelp_filled => 'Gevuld: GPS aan';

  @override
  String get iconHelp_outline => 'Omtrek: GPS uit';

  @override
  String get iconHelp_dashed => 'Gestippeld: nog geen GPS-fix';

  @override
  String get iconHelp_red => 'Rood: geen fix, en iemand kan die zien';

  @override
  String get traxGuide_title => 'Zo werkt TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX deelt waar iedereen is, alleen via jullie radio\'s: geen mobiel netwerk, geen repeaters. Stel, jij loopt voorop, vrienden lopen achter je, en morgen komen er meer bij.';

  @override
  String get traxGuide_beforeTitle => 'Voor vertrek';

  @override
  String get traxGuide_before =>
      'Maak een privékanaal voor de tocht. Iedereen treedt toe, voegt elkaar toe als contact en plaatst er één keer iets in.';

  @override
  String get traxGuide_trailheadTitle => 'Bij het startpunt';

  @override
  String get traxGuide_trailhead =>
      'Zodra je radio een GPS-fix heeft, tik je op de schoenafdruk en op Naar TRAX wisselen. Je radio gaat naar de frequentie van de groep, en de anderen krijgen ‘Ook wisselen?’.';

  @override
  String get traxGuide_trailTitle => 'Op het pad';

  @override
  String get traxGuide_trail =>
      'Elke telefoon stuurt om de minuut of twee de locatie van zijn radio naar het tochtkanaal, en af en toe zijn spoor. De knop met drie mensen op de kaart toont iedereen: hoe ver, welke kant op, wanneer gehoord.';

  @override
  String get traxGuide_behindTitle => 'Vrienden achter je';

  @override
  String get traxGuide_behind =>
      'Elke radio geeft de berichten van de anderen door, dus die van hen bereiken via jou de kop. Zij zien jou als je pictogram op de kaart; een tik toont je spoor om te volgen.';

  @override
  String get traxGuide_quietTitle => 'Iemand stil?';

  @override
  String get traxGuide_quiet =>
      'Op hun infokaart staat wanneer ze voor het laatst gehoord zijn. Vraag hun radio: die antwoordt vanzelf, ook als hun telefoon uit staat.';

  @override
  String get traxGuide_joinTitle => 'De volgende dag aansluiten';

  @override
  String get traxGuide_join =>
      'Voeg het tochtkanaal toe. Kies het bij TRAX-instellingen, samen met het einde van de tocht, en Groot bereik als de groep dat gebruikt. Wissel daarna. Ieders spoor van de afgelopen 2 dagen komt beetje bij beetje binnen.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'Tik in de tochtchat op + en dan op SOS. De groep krijgt elke 2 minuten je locatie tot je annuleert.';

  @override
  String get traxGuide_endTitle => 'Als de tocht eindigt';

  @override
  String get traxGuide_end =>
      'MeshTrax vraagt je om TRAX te verlaten. Tot je dat doet, hoort het gewone mesh je niet.';

  @override
  String get traxGuide_iconsTitle => 'De pictogrammen';

  @override
  String get traxGuide_member => 'Een lid, met het gekozen pictogram';

  @override
  String get traxGuide_memberText => 'Het jouwe staat bij TRAX-instellingen.';

  @override
  String get traxGuide_old => 'Grijs: hun GPS-positie kan oud zijn';

  @override
  String get traxGuide_you => 'Jij';

  @override
  String get traxGuide_yourTrack => 'Je spoor';

  @override
  String get traxGuide_theirTrack => 'Hun spoor, zolang hun infokaart open is';

  @override
  String get traxGuide_tripChannel => 'Het tochtkanaal';

  @override
  String get traxGuide_tripChannelText =>
      'Bovenaan in Chats zolang TRAX aan staat.';

  @override
  String get traxGuide_dontShowAgain => 'Niet meer tonen';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importeren';

  @override
  String get trex_importing => 'Importeren…';

  @override
  String get trex_empty => 'Nog geen TREX';

  @override
  String get trex_emptyHint =>
      'Importeer GPX-bestanden, of een zip ervan, om ze op de kaart te zien en te volgen.';

  @override
  String get trex_search => 'TREX zoeken';

  @override
  String get trex_sort => 'Sorteren';

  @override
  String get trex_sortNearMe => 'Bij mij in de buurt';

  @override
  String get trex_sortName => 'Naam';

  @override
  String get trex_sortNewest => 'Nieuwste';

  @override
  String get trex_sortLength => 'Lengte';

  @override
  String trex_importAdded(int count) {
    return '$count TREX geïmporteerd';
  }

  @override
  String trex_importDuplicates(int count) {
    return '$count al in TREX';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s teruggezet',
      one: '1 foto teruggezet',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s konden niet worden gelezen',
      one: '1 foto kon niet worden gelezen',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bestanden hadden geen lijn',
      one: '1 bestand had geen lijn',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bestanden konden niet worden gelezen',
      one: '1 bestand kon niet worden gelezen',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Niets te importeren';

  @override
  String trex_away(String distance) {
    return 'op $distance afstand';
  }

  @override
  String trex_climbFact(String height) {
    return '$height klimmen';
  }

  @override
  String get trex_descent => 'Afdaling';

  @override
  String trex_atLeast(String value) {
    return 'minstens $value';
  }

  @override
  String get trex_noContours =>
      'Geen hoogtes: hier zijn geen hoogtelijnen gedownload.';

  @override
  String get trex_downloadContours => 'Hoogtelijnen downloaden';

  @override
  String get trex_workingOutHeights => 'Hoogtes berekenen…';

  @override
  String get trex_caveat =>
      'MeshTrax weet niets van afsluitingen, weggespoelde wegen of welke paden 4x4 nodig hebben.';

  @override
  String get trex_waypoints => 'Waypoints';

  @override
  String trex_offLine(String distance) {
    return '$distance naast de TREX';
  }

  @override
  String get trex_follow => 'Volgen';

  @override
  String get trex_stopFollowing => 'Stoppen met volgen';

  @override
  String get trex_exportGpx => 'GPX exporteren';

  @override
  String get trex_showOnMap => 'Op kaart tonen';

  @override
  String get trex_rename => 'Hernoemen';

  @override
  String get trex_colour => 'Kleur';

  @override
  String get trex_select => 'Selecteren';

  @override
  String trex_selected(int count) {
    return '$count geselecteerd';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count TREX verwijderen?',
      one: 'Deze TREX verwijderen?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Dit kan niet ongedaan worden gemaakt.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count foto\'s worden ook verwijderd. Dit kan niet ongedaan worden gemaakt.',
      one:
          'De foto wordt ook verwijderd. Dit kan niet ongedaan worden gemaakt.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Niet geëxporteerd';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Vanaf het einde volgen';

  @override
  String get trex_turnAround => 'Omkeren';

  @override
  String get trex_waitingForPosition =>
      'Wachten op een positie van de GPS van je radio. Die heeft vrij zicht op de lucht nodig.';

  @override
  String get trex_offWarning => 'Waarschuwen bij afwijken van de TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Een toon, trilling en melding als je 30 s lang meer dan $distance afwijkt';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Weer op $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Geen kaart gedownload voor $distance van deze TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Geen hoogtelijnen voor $distance van deze TREX';
  }

  @override
  String get trex_download => 'Downloaden';

  @override
  String get trex_saveMyTrack => 'Mijn spoor als TREX opslaan';

  @override
  String get trex_saveTrackTitle => 'Je spoor als TREX opslaan?';

  @override
  String get trex_saveTrackText =>
      'De lijn achter je, om opnieuw te volgen of te delen. Onderbrekingen erin blijven gaten.';

  @override
  String get trex_sinceTrax => 'Sinds de TRAX-modus begon';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'De laatste $hours uur',
      one: 'Het laatste uur',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Alles, de laatste $hours uur';
  }

  @override
  String get trex_noTrackYet => 'Nog geen spoor om op te slaan';

  @override
  String trex_trackName(String when) {
    return 'Spoor $when';
  }

  @override
  String get trex_alreadyKept => 'Al in TREX';

  @override
  String trex_savedAs(String name) {
    return 'Opgeslagen als $name';
  }

  @override
  String get trex_open => 'Openen';

  @override
  String get trex_fromTrax => 'Uit je TRAX-spoor';

  @override
  String get trex_edit => 'Bewerken';

  @override
  String get trex_editTitle => 'TREX bewerken';

  @override
  String get trex_undo => 'Ongedaan maken';

  @override
  String get trex_redo => 'Opnieuw';

  @override
  String get trex_editHint =>
      'Tik op een punt om het te wijzigen, tik op de lijn om er een toe te voegen, of druk lang voor een waypoint.';

  @override
  String get trex_pointHint => 'Tik op de kaart om dit punt te verplaatsen.';

  @override
  String get trex_startHere => 'Hier beginnen';

  @override
  String get trex_endHere => 'Hier eindigen';

  @override
  String get trex_splitHere => 'Hier splitsen';

  @override
  String get trex_deletePoint => 'Punt verwijderen';

  @override
  String get trex_keepTwoPoints => 'Een lijn heeft twee punten nodig';

  @override
  String trex_splitTitle(String name) {
    return '$name hier splitsen?';
  }

  @override
  String get trex_splitText =>
      'Het deel na dit punt wordt een eigen TREX. Je wijzigingen tot nu toe worden daarbij opgeslagen en kunnen daarna niet meer ongedaan worden gemaakt.';

  @override
  String get trex_split => 'Splitsen';

  @override
  String trex_splitPartName(String name) {
    return '$name, deel 2';
  }

  @override
  String get trex_splitDone => 'In tweeën gesplitst';

  @override
  String get trex_join => 'Andere TREX aankoppelen';

  @override
  String trex_joinTitle(String name) {
    return '$name aan het einde koppelen?';
  }

  @override
  String get trex_joinStraight => 'Met een recht stuk ertussen';

  @override
  String get trex_joinGap => 'Met een gat ertussen';

  @override
  String get trex_joinButton => 'Koppelen';

  @override
  String get trex_waypoint => 'Waypoint';

  @override
  String get trex_waypointName => 'Naam';

  @override
  String get trex_waypointNote => 'Notitie';

  @override
  String get trex_change => 'Wijzigen';

  @override
  String get trex_move => 'Verplaatsen';

  @override
  String get trex_waypointMoveHint =>
      'Tik op de kaart waar het waypoint moet komen.';

  @override
  String get trex_leaveTitle => 'Verlaten zonder opslaan?';

  @override
  String trex_leaveText(String name) {
    return 'Je wijzigingen aan $name gaan verloren.';
  }

  @override
  String get trex_keepEditing => 'Verder bewerken';

  @override
  String get trex_leave => 'Verlaten';

  @override
  String get trex_new => 'Nieuwe TREX';

  @override
  String get trex_newTitle => 'Nieuwe TREX';

  @override
  String get trex_newName => 'Nieuwe TREX';

  @override
  String get trex_nameTitle => 'Geef deze TREX een naam';

  @override
  String get trex_noRouteHere => 'Hier geen weg over paden: een recht stuk';

  @override
  String get trex_findingWay => 'Weg zoeken…';

  @override
  String get trex_buildFirstHint => 'Tik op de kaart waar hij begint.';

  @override
  String get trex_buildNextHint => 'Tik op de kaart voor de volgende stop.';

  @override
  String get trex_noRoutingData =>
      'Er zijn geen routegegevens gedownload, dus stukken zijn recht.';

  @override
  String trex_offPaths(String distance) {
    return '$distance buiten paden';
  }

  @override
  String get trex_straight => 'Recht';

  @override
  String get trex_backToStart => 'Terug naar start';

  @override
  String get trex_returnSameWay => 'Zelfde weg terug';

  @override
  String get trex_saveFailed =>
      'Kon de TREX niet opslaan. Probeer het opnieuw.';

  @override
  String trex_redoLastAs(String type) {
    return 'Laatste stuk opnieuw: $type';
  }

  @override
  String get trex_leaveNewText => 'Deze nieuwe TREX gaat verloren.';

  @override
  String get trex_saveRoute => 'Opslaan als TREX';

  @override
  String trex_routeName(String destination) {
    return 'Naar $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Met de knoppen hieronder kies je hoe hij daar komt.';

  @override
  String get trex_share => 'Delen';

  @override
  String get trex_shareOn => 'Delen in';

  @override
  String trex_shareTitle(String name, String channel) {
    return '$name delen in $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pakketten',
      one: '1 pakket',
    );
    return '$_temp0, ongeveer als een foto. Iedereen in het kanaal met MeshTrax kan de TREX opslaan. Notities en foto\'s blijven op deze telefoon.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel is een hashtag-kanaal: iedereen die de naam kent, kan deze route lezen, met begin, einde en waypoints. Alleen MeshTrax toont hem, dus de meeste mensen daar zien hem niet, maar elke repeater verstuurt hem helemaal opnieuw.';
  }

  @override
  String get trex_noChannel =>
      'TREX gaan via privé- en hashtag-kanalen. Voeg er een toe om te delen.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'De laatste $count waypoints passen niet en worden niet verstuurd.',
      one: 'Het laatste waypoint past niet en wordt niet verstuurd.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Verbind een radio om te delen';

  @override
  String get trex_radioTooOld =>
      'De firmware van deze radio is te oud om een TREX te delen. Er is 1.15 of nieuwer nodig.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Pakket $packet van $packets';
  }

  @override
  String get trex_notSent => 'Niet verstuurd';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waypoints',
      one: '1 waypoint',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Van $name';
  }

  @override
  String get trex_saved => 'Opgeslagen';

  @override
  String get trex_cantRead => 'Deze TREX kan niet worden gelezen';

  @override
  String get trex_waitTitle => 'Wacht met delen';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Wacht $minutes minuten',
      one: 'Wacht een minuut',
    );
    return '$_temp0: op MeshCore-frequenties delen foto\'s en TREX via repeaters de ether.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX van $name: $have van $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance voor je op de TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance achter je op de TREX';
  }

  @override
  String get trex_withYou => 'Bij je op de TREX';

  @override
  String get trex_gpsOff =>
      'De GPS van je radio staat uit, dus er is geen voortgang';

  @override
  String get trex_notConnectedFollow => 'Verbind je radio om te volgen';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radio niet verbonden · laatst bekend $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Laatst bekend $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Nog $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance afgelegd';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance tot $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Hij ligt richting $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Naast de TREX: $distance van $name. Hij ligt richting $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Je volgt $name niet meer';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Je volgt $name de andere kant op';
  }

  @override
  String trex_followingName(String name) {
    return 'Je volgt $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX zijn de sporen achter je. TREX zijn de routes voor je.';

  @override
  String get trexGuide_title => 'Zo werkt TREX';

  @override
  String get trexGuide_lead =>
      'TRAX zijn de sporen achter mensen. TREX zijn de routes die ze volgen: een lijn op de kaart, de waypoints en de hoogtes.';

  @override
  String get trexGuide_getTitle => 'Een TREX krijgen';

  @override
  String get trexGuide_get =>
      'Importeer GPX-bestanden of een zip ervan, sla je TRAX-spoor op, bouw er een stop voor stop met Nieuwe TREX, of sla er een op die een vriend in een chat deelde.';

  @override
  String get trexGuide_followTitle => 'Volgen';

  @override
  String get trexGuide_follow =>
      'Tik op een TREX en dan op Volgen. De balk boven de kaart toont hoe ver het nog is en het volgende waypoint. Met Vanaf het einde volgen ga je de andere kant op.';

  @override
  String get trexGuide_offTitle => 'Naast de TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Ben je er 30 s lang meer dan $distance vandaan, dan waarschuwt je telefoon en zegt welke kant hij op ligt. Dit gaat op de GPS van je radio: staat GPS uit of is de positie oud, dan meldt de balk dat en waarschuwt niet.';
  }

  @override
  String get trexGuide_straightTitle => 'Gestippelde stukken';

  @override
  String get trexGuide_straight =>
      'Een gestippeld stuk loopt recht, buiten paden: door een droge rivierbedding, duinen of open terrein. Niets zegt dat je daar door kunt.';

  @override
  String get trexGuide_heightsTitle => 'Hoogtes';

  @override
  String get trexGuide_shareOn =>
      'Delen verstuurt een TREX via de radio in een privé- of hashtag-kanaal, in een paar pakketten, in het tempo van een foto. In een hashtag-kanaal kan iedereen die de naam kent de route lezen.';

  @override
  String get trexGuide_heights =>
      'De klim en het hoogteprofiel komen uit je gedownloade hoogtelijnen, niet uit het bestand, zodat elke TREX op dezelfde manier wordt gemeten.';

  @override
  String get trexGuide_shareTitle => 'Delen';

  @override
  String get trexGuide_photosTitle => 'Foto\'s';

  @override
  String get trexGuide_photos =>
      'Tik op een TREX om foto\'s toe te voegen, geplaatst waar ze genomen zijn. Een foto die je in MeshTrax maakt, komt ook in de foto\'s van je telefoon. Foto\'s blijven buiten back-ups: exporteer als GPX met foto\'s om ze bij de TREX te bewaren.';

  @override
  String get trex_sendAgain => 'Opnieuw sturen';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX van $name kwam niet helemaal aan ($have van $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Een TREX delen';

  @override
  String get trex_openTrex => 'TREX openen';

  @override
  String trex_waypointAlong(String distance, String name) {
    return 'Na $distance op $name';
  }

  @override
  String get trex_selectAll => 'Alles selecteren';

  @override
  String trex_importCouldntRead(String names) {
    return 'Kon $names niet lezen';
  }

  @override
  String get trex_symbolPlace => 'Plaats';

  @override
  String get trex_symbolFlag => 'Vlag';

  @override
  String get trex_symbolCamp => 'Kamp';

  @override
  String get trex_symbolWater => 'Water';

  @override
  String get trex_symbolLodge => 'Lodge of hut';

  @override
  String get trex_symbolMine => 'Mijn';

  @override
  String get trex_symbolInfo => 'Informatie';

  @override
  String get trex_colourPurple => 'Paars';

  @override
  String get trex_colourPink => 'Roze';

  @override
  String get trex_colourTeal => 'Blauwgroen';

  @override
  String get trex_colourBrown => 'Bruin';

  @override
  String get trex_colourOlive => 'Olijf';

  @override
  String get trex_colourIndigo => 'Indigo';

  @override
  String get trex_photos => 'Foto\'s';

  @override
  String get trex_addPhoto => 'Foto toevoegen';

  @override
  String get trex_photoUntitled => 'Foto';

  @override
  String get trex_openPhoto => 'Foto openen';

  @override
  String get trex_takePhoto => 'Foto maken';

  @override
  String get trex_fromPhotos => 'Uit je foto\'s';

  @override
  String get trex_placePhotoTitle => 'Waar is hij genomen?';

  @override
  String get trex_placeTaken => 'Uit de foto';

  @override
  String get trex_placeHere => 'Waar ik ben';

  @override
  String get trex_placeOnMap => 'Kies op de kaart';

  @override
  String trex_alongTrex(String distance) {
    return 'Na $distance op de TREX';
  }

  @override
  String get trex_photoCaption => 'Bijschrift';

  @override
  String get trex_add => 'Toevoegen';

  @override
  String get trex_next => 'Volgende';

  @override
  String get trex_photoBackupHint =>
      'Foto\'s blijven buiten back-ups: exporteren als GPX met foto\'s bewaart ze.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Toegevoegd op $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, na $distance';
  }

  @override
  String get trex_photoAdded => 'Foto toegevoegd';

  @override
  String get trex_photoAddedSaved =>
      'Foto toegevoegd en bewaard in de foto\'s van je telefoon';

  @override
  String get trex_photoNotKept => 'De foto kon niet worden bewaard';

  @override
  String get trex_photoMissing => 'Foto niet op deze telefoon';

  @override
  String get trex_photoMissingHint =>
      'Foto\'s blijven buiten back-ups. Exporteren als GPX met foto\'s bewaart ze.';

  @override
  String get trex_photoBringBack =>
      'Importeer de zip van Exporteren als GPX met foto\'s om hem terug te halen.';

  @override
  String get trex_coverSet => 'Als omslag gebruiken';

  @override
  String get trex_coverIs => 'Omslagfoto';

  @override
  String get trex_movePhoto => 'Verplaatsen';

  @override
  String get trex_deletePhotoTitle => 'Deze foto verwijderen?';

  @override
  String get trex_deletePhotoBody =>
      'Hij verdwijnt van de TREX en van deze telefoon.';

  @override
  String get trex_placePickHint => 'Tik op de kaart waar de foto is genomen.';

  @override
  String get trex_placeHereButton => 'Hier plaatsen';

  @override
  String get trex_exportGpxOnly => 'Alleen GPX';

  @override
  String get trex_exportWithPhotos => 'GPX met foto\'s';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return 'Na $distance op $name · toegevoegd op $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Controleren bij waarnemers in $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Vraagt waarnemers of elke verzending hier is gehoord';

  @override
  String get channelRegion_observersOff =>
      'Hier geen controle bij waarnemers, en geen extra verzending na maar één repeater';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Geen waarnemer hoorde de laatste $count verzendingen hier. Opnieuw proberen op $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'YouTube-miniaturen';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Toont een afbeelding bij YouTube-links in chats, opgehaald van YouTube';

  @override
  String get appSettings_autoPlayGifs => 'GIFs automatisch afspelen';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Uit: een GIF toont zijn eerste beeld tot je erop tikt';

  @override
  String get alert_warning => 'Weerwaarschuwing';

  @override
  String get alert_watch => 'Voorwaarschuwing weer';

  @override
  String get alert_advisory => 'Weeradvies';

  @override
  String get alert_statement => 'Weermededeling';

  @override
  String get alert_general => 'Waarschuwing';

  @override
  String alert_updated(String time) {
    return 'Bijgewerkt $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Geannuleerd $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Annulering van $name, niet geverifieerd';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Update van $name, niet geverifieerd';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Van $source · doorgegeven';
  }

  @override
  String get alert_relayed => 'Doorgegeven waarschuwing';

  @override
  String get weather_report => 'Weer';

  @override
  String weather_forecast(String period) {
    return 'Verwachting · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'helder',
      'sunny': 'zonnig',
      'fair': 'licht bewolkt',
      'partly': 'half bewolkt',
      'cloudy': 'bewolkt',
      'overcast': 'geheel bewolkt',
      'fog': 'mist',
      'frz_fog': 'aanvriezende mist',
      'mist': 'nevel',
      'haze': 'heiig',
      'smoke': 'rook',
      'dust': 'stof',
      'sand': 'zand',
      'ash': 'as',
      'drizzle': 'motregen',
      'rain': 'regen',
      'showers': 'buien',
      'tstorm': 'onweersbuien',
      'snow': 'sneeuw',
      'blsnow': 'stuifsneeuw',
      'sleet': 'natte sneeuw',
      'frz_rain': 'ijzel',
      'hail': 'hagel',
      'wind': 'wind',
      'funnel': 'trechterwolk',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return 'lichte $sky';
  }

  @override
  String weather_heavy(String sky) {
    return 'zware $sky';
  }

  @override
  String get weather_skyLabel => 'Lucht';

  @override
  String get weather_temperature => 'Temperatuur';

  @override
  String weather_feelsLike(String value) {
    return 'Voelt als $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Dauwpunt $value';
  }

  @override
  String weather_high(String value) {
    return 'Max. $value';
  }

  @override
  String weather_low(String value) {
    return 'Min. $value';
  }

  @override
  String weather_sea(String value) {
    return 'Zeewater $value';
  }

  @override
  String get weather_humidity => 'Luchtvochtigheid';

  @override
  String get weather_wind => 'Wind';

  @override
  String weather_gusts(String speed) {
    return 'windstoten $speed';
  }

  @override
  String get weather_pressure => 'Luchtdruk';

  @override
  String get weather_visibility => 'Zicht';

  @override
  String get weather_cloud => 'Bewolking';

  @override
  String get weather_rain => 'Regen';

  @override
  String get weather_snow => 'Sneeuw';

  @override
  String get weather_rainChance => 'Kans op regen of sneeuw';

  @override
  String get weather_uv => 'UV-index';

  @override
  String get weather_airQuality => 'Luchtkwaliteit';

  @override
  String get weather_lightning =>
      'Dichtstbijzijnde bliksem in de laatste 15 minuten';

  @override
  String get weather_waves => 'Golven';

  @override
  String get weather_tide => 'Getij';

  @override
  String get weather_river => 'Rivierstand / overstromingspeil';

  @override
  String get weather_space => 'Ruimteweer';

  @override
  String get weather_sun => 'Zonsopkomst en zonsondergang';

  @override
  String get weather_station => 'Station';

  @override
  String get weather_alertInForce => 'Waarschuwing van kracht';

  @override
  String get tray_voice => 'Spraakbericht';

  @override
  String get voice_settingsTitle => 'Spraakberichten';

  @override
  String voice_enableHint(String size) {
    return 'Spraakberichten via de radio opnemen, versturen en afspelen. Hiervoor is het spraakmodel van $size op deze telefoon nodig.';
  }

  @override
  String get voice_modelTitle => 'Spraakmodel';

  @override
  String voice_modelNeeded(String size) {
    return 'Nodig om spraakberichten op te nemen en af te spelen: $size';
  }

  @override
  String get voice_downloadModel => 'Spraakmodel downloaden';

  @override
  String get voice_deleteModel => 'Spraakmodel verwijderen';

  @override
  String get voice_deleteModelTitle => 'Spraakmodel verwijderen?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Spraakberichten kunnen pas weer worden opgenomen of afgespeeld als het opnieuw is gedownload ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Spraakmodel ($index van $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licentie van het spraakmodel ($index van $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licenties';
  }

  @override
  String get voice_licencesTitle => 'Licenties van het spraakmodel';

  @override
  String get voice_licencesIntro =>
      'Spraakberichten worden gecodeerd met Mimi van Kyutai (CC BY 4.0) en ontdaan van achtergrondgeluid met RNNoise van Xiph (BSD-3-Clause). Dit zijn de kennisgevingen en licenties die erbij horen.';

  @override
  String get voice_licencesMissing =>
      'De licentieteksten worden met het spraakmodel gedownload.';

  @override
  String get voice_noiseFilter => 'Ruisfilter';

  @override
  String get voice_noiseFilterHint =>
      'Haalt achtergrondgeluid weg voordat een bericht wordt verstuurd';

  @override
  String get voice_quality => 'Geluidskwaliteit';

  @override
  String get voice_qualityLow => 'Laag';

  @override
  String get voice_qualityMedium => 'Gemiddeld';

  @override
  String get voice_qualityHigh => 'Hoog';

  @override
  String get voice_qualityDrops =>
      'Een langer bericht gaat omlaag in kwaliteit om te passen';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Ongeveer $seconds s spraak per pakket';
  }

  @override
  String get voice_title => 'Spraakbericht';

  @override
  String get voice_cantRead => 'Dit spraakbericht kan niet worden gelezen';

  @override
  String get voice_newer => 'Dit spraakbericht vereist een nieuwere MeshTrax';

  @override
  String get voice_playOnPhone => 'Speel het af op je telefoon';

  @override
  String get voice_getVoice => 'Spraakberichten aanzetten';

  @override
  String voice_getVoiceHint(String size) {
    return 'Om het af te spelen heeft deze telefoon het spraakmodel nodig: $size.';
  }

  @override
  String get voice_offHint => 'Spraakberichten staan uit op deze telefoon.';

  @override
  String get voice_getVoiceTitle => 'Spraakberichten aanzetten?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax downloadt het spraakmodel, $size, zodat het spraakberichten kan opnemen en afspelen. Houd MeshTrax open tot het klaar is; de download staat ook bij App Instellingen, Berichten, Spraakberichten.';
  }

  @override
  String get voice_play => 'Afspelen';

  @override
  String get voice_stop => 'Stoppen';

  @override
  String get voice_preparing => 'Wordt klaargemaakt…';

  @override
  String voice_partial(int have, int count) {
    return '$have van $count pakketten';
  }

  @override
  String get voice_noMemory =>
      'Niet genoeg vrij geheugen. Sluit andere apps en probeer het opnieuw.';

  @override
  String get voice_playFailed => 'Het kon niet worden afgespeeld';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Spraakbericht van $name: $have van $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Spraakbericht van $name kwam niet helemaal aan ($have van $count)';
  }

  @override
  String get voice_playWhatCame => 'Afspelen wat binnenkwam';

  @override
  String get voice_notConnected =>
      'Verbind een radio om een spraakbericht te versturen';

  @override
  String get voice_radioTooOld =>
      'De firmware van deze radio is te oud om spraakberichten te versturen. Er is 1.15 of nieuwer nodig.';

  @override
  String get voice_waitTitle => 'Wacht met versturen';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Wacht $minutes minuten',
      one: 'Wacht een minuut',
    );
    return '$_temp0: op MeshCore-frequenties delen foto\'s, TREX en spraakberichten via repeaters de ether.';
  }

  @override
  String get voice_starting => 'Klaarmaken…';

  @override
  String get voice_recording => 'Neemt op';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · nog ongeveer $left';
  }

  @override
  String get voice_recordHint =>
      'Pauzes worden ingekort. Het stopt vanzelf als het bericht vol is.';

  @override
  String get voice_finishing => 'Afronden…';

  @override
  String get voice_full => 'Het bericht is vol';

  @override
  String voice_droppedTo(String quality) {
    return 'Kwaliteit: $quality, zodat het past';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pakketten',
      one: '1 pakket',
    );
    return '$length in $_temp0 + herstelpakket';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Daarna wachten foto\'s, TREX en spraakberichten via repeaters $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel is open: iedereen die lid wordt, kan dit horen.';
  }

  @override
  String get voice_send => 'Versturen';

  @override
  String get voice_listen => 'Beluisteren';

  @override
  String get voice_again => 'Opnieuw opnemen';

  @override
  String get voice_nothingHeard => 'Er was geen spraak te horen';

  @override
  String get voice_noMicrophone =>
      'MeshTrax mag de microfoon niet gebruiken. Sta het toe in de instellingen van de telefoon.';

  @override
  String get voice_failed => 'De opname is gestopt';

  @override
  String get repair_settingsTitle => 'Anderen helpen de rest te krijgen';

  @override
  String get repair_settingsHint =>
      'Mist iemand een deel van een foto, spraakbericht of TREX die je hebt ontvangen, dan kan je telefoon het sturen. De telefoon die het dichtst bij die persoon is, stuurt eerst.';

  @override
  String get repair_offerTitle => 'Anderen helpen de rest te krijgen?';

  @override
  String repair_offerBody(String channel) {
    return 'Foto\'s, spraakberichten en TREX gaan in kleine stukjes over de mesh. Soms raakt een stukje kwijt, en wie het mist tikt op Rest opvragen.\n\nIemand in $channel vroeg er net om, en je telefoon heeft de stukjes die ontbreken.\n\nZet dit aan en je telefoon kan die stukjes voor diegene sturen. De telefoon die het dichtst bij die persoon is, stuurt eerst, dus meestal stuurt er maar één.\n\nHet kost af en toe een beetje zendtijd van je radio. Je kunt dit altijd wijzigen in Instellingen.';
  }

  @override
  String get repair_notNow => 'Niet nu';

  @override
  String get repair_turnOn => 'Aanzetten';

  @override
  String keyClash_strip(int count) {
    return '$count contacten op de radio hebben hetzelfde sleutelbegin';
  }

  @override
  String get keyClash_title => 'Sleutelconflict op de radio';

  @override
  String get keyClash_risk =>
      'Standaard-DM\'s kunnen bij het verkeerde contact aankomen of in de verkeerde chat verschijnen';

  @override
  String keyClash_messaged(String when) {
    return 'Laatste bericht gestuurd: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Nooit een bericht gestuurd';

  @override
  String get keyClash_removeOthers => 'De rest van de radio verwijderen';

  @override
  String keyClash_removeConfirm(String names) {
    return '$names van de radio verwijderen? Je chats met hen worden ook verwijderd.';
  }

  @override
  String keyClash_with(String names) {
    return 'Sleutelconflict met $names';
  }

  @override
  String get gif_cantLoad =>
      'GIF kan niet worden geladen\nTik om opnieuw te proberen';

  @override
  String get gif_tapToLoad => 'Tik om de GIF te laden';

  @override
  String get contacts_clockCorrected =>
      'De klok van de afzender klopt niet — de ontvangsttijd wordt getoond';

  @override
  String get appSettings_privacy => 'Privacy';

  @override
  String get appSettings_termsOfUse => 'Gebruiksvoorwaarden';

  @override
  String get appSettings_noBlocked =>
      'Geen geblokkeerde gebruikers. Houd een bericht ingedrukt om de afzender te blokkeren of te melden.';

  @override
  String get appSettings_blockedContact => 'Geblokkeerd contact';

  @override
  String get appSettings_blockedChannelSender => 'Geblokkeerde kanaalafzender';

  @override
  String get appSettings_unblock => 'Deblokkeren';

  @override
  String get appSettings_connection => 'Verbinding';

  @override
  String get appSettings_autoConnect => 'Automatisch verbinden bij opstarten';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Maakt bij het openen van de app automatisch verbinding met het laatste Bluetooth-apparaat. Verbreek de verbinding via het menu om een ander apparaat te kiezen.';

  @override
  String get appSettings_autoFavorite =>
      'Automatisch favoriet maken bij chatten';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Markeert een contact automatisch als favoriet wanneer je een chat begint. De radio kan een contact dat geen favoriet is overschrijven, dus het is aan te raden dit aan te laten.';

  @override
  String get appSettings_autoFavoriteOn => 'Automatisch favoriet aan';

  @override
  String get appSettings_autoFavoriteOff => 'Automatisch favoriet uit';

  @override
  String get appSettings_inlineGifs => 'GIF\'s in chats';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Toont Giphy-links als geanimeerde GIF\'s in chats';

  @override
  String get appSettings_gifsAsLinks => 'GIF\'s als links versturen';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Verstuurt een https-link van Giphy in plaats van een g:-code. Wie een app gebruikt die g:-codes niet kan lezen, kan op de link tikken om de GIF te zien.';

  @override
  String get signal_wait => 'Wacht';

  @override
  String notification_reacted(String emoji) {
    return 'Reageerde met $emoji';
  }

  @override
  String get notification_sentGif => 'Stuurde een GIF';

  @override
  String get notification_sentDrawing => 'Stuurde een tekening';

  @override
  String get background_title => 'MeshTrax actief';

  @override
  String get background_text => 'Houdt de radio verbonden';

  @override
  String get background_channelName => 'MeshTrax op de achtergrond';

  @override
  String get background_channelDescription =>
      'Houdt MeshTrax actief op de achtergrond.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Verwijdert ontdekte contacten van dit apparaat.';

  @override
  String get discoveredContacts_includeRepeaters => 'Repeaters meenemen';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ouder dan $days dagen',
      one: 'Ouder dan 1 dag',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Ontdekte contacten ouder dan $days dagen verwijderd.',
      one: 'Ontdekte contacten ouder dan 1 dag verwijderd.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Alle ontdekte contacten';

  @override
  String get discoveredContacts_deletedAll =>
      'Alle ontdekte contacten verwijderd.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed van $total mislukt: $first',
      one: '1 van $total mislukt: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Opnieuw proberen ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'via $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Onbekend [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'bijv. ab12';

  @override
  String get common_unknown => 'Onbekend';

  @override
  String get backup_abortedNotConnected =>
      'Back-up afgebroken: de radio is niet verbonden';

  @override
  String backup_abortedTimeout(String step) {
    return 'Back-up afgebroken: $step was niet op tijd klaar';
  }

  @override
  String get backup_stepChannelSync => 'de kanaalsynchronisatie';

  @override
  String get backup_stepContactSync => 'de contactsynchronisatie';

  @override
  String get backup_stepFullContactSync => 'de volledige contactsynchronisatie';

  @override
  String get restore_identityNotAccepted =>
      'De identiteitssleutel van de radio is niet geaccepteerd';

  @override
  String restore_notAccepted(String what) {
    return '$what is niet geaccepteerd';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return '\"$command\" is niet geaccepteerd';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Geen antwoord op \"$command\"';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Kanaal \"$name\" is niet geaccepteerd';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Kanaalplaats $slot is niet geaccepteerd';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Kanaalplaats $slot is niet leeggemaakt';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Contact \"$name\" is niet geaccepteerd';
  }

  @override
  String get restore_identityNotConfirmed =>
      'De radio heeft de herstelde identiteit niet op tijd bevestigd';

  @override
  String get restore_contactsStillSyncing =>
      'De contactenlijst werd nog gesynchroniseerd toen het herstel klaar was';

  @override
  String channelHealth_noName(int slot) {
    return 'Plaats $slot heeft een sleutel maar geen naam.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Dubbel kanaal: plaatsen $slots hebben dezelfde sleutel ($name). Verwijder de extra plaats.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'De kanalen $names delen een hash in de lucht — bezorging werkt nog, maar decoderen gaat trager en voor meeluisteraars ziet het verkeer er hetzelfde uit.';
  }

  @override
  String get restore_whyNotInBackup => 'niet in de back-up';

  @override
  String get restore_whyUnsupported =>
      'niet ondersteund door de firmware van deze radio';

  @override
  String get restore_whyOnOffOnly =>
      'deze radio kan het alleen aan- of uitzetten, en de back-up staat sommige typen toe maar andere niet';

  @override
  String get restore_whyNoWifi => 'deze radio heeft geen wifi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Client-repeat is uitgezet: op de opgeslagen frequentie mag niet worden herhaald';

  @override
  String get restore_wifiPasswordNote =>
      'Wifi-wachtwoord (back-ups bewaren het nooit: vul het in bij de wifi-instellingen en herstart dan de radio)';

  @override
  String get restore_labelRadioSettings => 'Radio-instellingen';

  @override
  String get restore_labelTxPower => 'Zendvermogen';

  @override
  String get restore_labelPathHashSize => 'Grootte van de padhash';

  @override
  String get restore_labelTelemetryAdvert =>
      'Instellingen voor telemetrie en aankondigingen';

  @override
  String get restore_labelAutoAddSettings =>
      'Instellingen voor automatisch contacten toevoegen';

  @override
  String get restore_labelFloodScope => 'Standaard floodregio';

  @override
  String get restore_labelTuning => 'Afstelinstellingen';

  @override
  String restore_labelSetting(String key) {
    return 'Instelling $key';
  }

  @override
  String get restore_labelClientRepeat => 'Client-repeat';

  @override
  String get restore_labelTelemetrySharing => 'Telemetrie delen';

  @override
  String get restore_labelAutoAdd => 'Contacten automatisch toevoegen';

  @override
  String get restore_labelAutoAddHops => 'Hoplimiet voor automatisch toevoegen';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Radio-instellingen $names';
  }

  @override
  String get restore_labelCliSettings => 'Opdrachtregelinstellingen';

  @override
  String get restore_labelWifi => 'Wifi';

  @override
  String get backup_notSavedTelemetry => 'telemetrie delen';

  @override
  String get backup_notSavedAdvertLocation => 'locatie in aankondigingen';

  @override
  String get backup_notSavedMultiAcks => 'meervoudige bevestigingen';

  @override
  String get backup_notSavedAutoAdd => 'automatisch contacten toevoegen';

  @override
  String get backup_notSavedAutoAddHops =>
      'hoplimiet voor automatisch toevoegen';

  @override
  String get backup_notSavedClientRepeat => 'client-repeat';

  @override
  String get backup_notSavedPathHash => 'grootte van de padhash';

  @override
  String get backup_notSavedFloodScope => 'standaard floodregio';

  @override
  String get backup_notSavedTuning => 'afstelling';

  @override
  String get backup_notSavedCli => 'opdrachtregelinstellingen';

  @override
  String get settings_infoFirmwareVersion => 'Firmwareversie';

  @override
  String get settings_infoProtocolVersion => 'Protocolversie';

  @override
  String get settings_infoTransportType => 'Verbindingstype';

  @override
  String get settings_infoCurrentTxPower => 'Huidig zendvermogen';

  @override
  String get settings_infoMaxTxPower => 'Maximaal zendvermogen';

  @override
  String get settings_infoFrequency => 'Frequentie';

  @override
  String get settings_infoSpreadingFactor => 'Spreidingsfactor (SF)';

  @override
  String get settings_infoCodingRate => 'Coderingsratio (CR)';

  @override
  String get settings_pathHashSize => 'Grootte van de padhash';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Stel de grootte van de padhash in (1-2 bytes)';

  @override
  String get settings_forgetRoutes => 'Alle routes vergeten';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Leert elke route opnieuw met de huidige padhashgrootte. Het volgende bericht aan elk contact wordt één keer geflood.';

  @override
  String get settings_purgeContacts => 'Contacten opschonen';

  @override
  String get settings_purgeContactsSubtitle =>
      'Niet-favoriete contacten van het apparaat verwijderen';

  @override
  String get settings_backUp => 'Back-up van deze radio maken';

  @override
  String get settings_backUpSubtitle =>
      'Sla de identiteit, instellingen, kanalen en contacten van de radio en de app-instellingen op in een bestand';

  @override
  String get settings_restore => 'Deze radio herstellen';

  @override
  String get settings_restoreSubtitle =>
      'Stel de radio in vanuit een back-upbestand';

  @override
  String get settings_noLearnedRoutes => 'De radio heeft geen geleerde routes.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'De radio bewaart $routes geleerde routes',
      one: 'De radio bewaart 1 geleerde route',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bytes',
      one: '1 byte',
    );
    return '$_temp0, elk met de hashgrootte waarmee ze is geleerd. Als je ze vergeet, wordt het volgende bericht aan elk contact één keer geflood en wordt de route opnieuw geleerd met $_temp1.';
  }

  @override
  String get settings_forget => 'Vergeten';

  @override
  String get settings_forgettingRoutes => 'Routes vergeten…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count routes vergeten.',
      one: '1 route vergeten.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Kies het aantal bytes per hop. Grotere hashes geven minder botsingen, maar verlagen het maximale aantal hops (1 byte ≈ 64 hops, 2 bytes ≈ 32 hops).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bytes',
      one: '1 byte',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated =>
      'Grootte van de padhash bijgewerkt.';

  @override
  String get settings_purgeContactsConfirm =>
      'Hiermee worden contacten uit het geheugen van het apparaat verwijderd. Zonder back-up kun je dit niet ongedaan maken.';

  @override
  String get settings_purgeIncludeFavorites => 'Favorieten meenemen';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Als dit is aangevinkt, worden ook contacten met een ster verwijderd.';

  @override
  String get settings_purge => 'Opschonen';

  @override
  String get settings_backUpConfirmTitle => 'Back-up van deze radio maken?';

  @override
  String get settings_backUpConfirm =>
      'De back-up bewaart de identiteit, naam, radio-instellingen, kanalen en contacten van de radio, en de instellingen van deze app.\n\nHet bestand bevat de privésleutel van de radio, de kanaalsleutels en opgeslagen repeaterwachtwoorden. Wie het bestand heeft, kan je berichten lezen en verzenden als deze radio, dus bewaar het op een veilige plek.\n\nAlleen instellingen die de firmware van deze radio doorgeeft, worden opgeslagen. Instellingen die alleen op het eigen scherm van de radio bestaan (zoals de zoemer), horen er niet bij.';

  @override
  String get settings_backUpAction => 'Back-up maken';

  @override
  String get settings_backupReadingSettings => 'Radio-instellingen lezen...';

  @override
  String get settings_backingUp => 'Back-up maken';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Contact $done van $total lezen...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Back-up mislukt: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Back-up opgeslagen in: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'onbekende versie';

  @override
  String get settings_backupSavedNoKey =>
      'Back-up opgeslagen zonder identiteitssleutel';

  @override
  String get settings_backupSaved => 'Back-up opgeslagen';

  @override
  String get settings_backupNoKeyExplained =>
      'De firmware van deze radio staat het exporteren van de identiteitssleutel niet toe. Als je deze back-up herstelt, krijgt de radio een nieuwe identiteit en moeten je contacten eerst iets van de radio ontvangen voordat ze hem berichten kunnen sturen.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'De firmware van deze radio ($firmware) geeft deze instellingen niet door, dus ze zijn niet opgeslagen: $settings. Als je deze back-up herstelt, blijven ze zoals ze op de radio staan.';
  }

  @override
  String get settings_backupParseFailed =>
      'De back-upgegevens konden niet worden gelezen. Controleer of het een geldig MeshTrax-back-upbestand is.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacten herstellen...',
      one: '1 contact herstellen...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Contacten hersteld.';

  @override
  String get settings_restoreConfirmTitle => 'Deze radio herstellen?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contacten',
      one: '1 contact',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanalen',
      one: '1 kanaal',
    );
    return 'Back-up van \"$name\", met $_temp0 en $_temp1.';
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
      other: '$contacts contacten',
      one: '1 contact',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanalen',
      one: '1 kanaal',
    );
    return 'Back-up van \"$name\", gemaakt op $made, met $_temp0 en $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Dit vervangt alles op de verbonden radio: de identiteit, naam, radio-instellingen, kanalen en contacten. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Dit vervangt alles op de verbonden radio: de identiteit, naam, radio-instellingen, kanalen en contacten. Je kunt ook de instellingen van deze app overschrijven met die uit de back-up. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get settings_restoreNoIdentity =>
      'Deze back-up heeft geen identiteitssleutel, dus de radio houdt zijn huidige identiteit.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'De back-up komt van een radio met nieuwere firmware ($backup) dan deze ($radio). Instellingen die deze radio niet heeft, blijven zoals ze zijn.';
  }

  @override
  String get settings_restoreRadioOnly => 'Alleen radio';

  @override
  String get settings_restoreRadioAndApp => 'Radio + app-instellingen';

  @override
  String get settings_restoreAction => 'Herstellen';

  @override
  String get settings_restoreStarting => 'Starten...';

  @override
  String get settings_restoring => 'Herstellen';

  @override
  String get settings_restoreStepIdentity => 'Identiteit herstellen...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Instellingen schrijven ($done van $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Kanalen schrijven ($done van $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Contacten die niet in de back-up staan verwijderen ($done van $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Contacten schrijven ($done van $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Radio opnieuw lezen...';

  @override
  String settings_restoreFailed(String error) {
    return 'Herstellen mislukt: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contacten',
      one: '1 contact',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels kanalen',
      one: '1 kanaal',
    );
    return '$_temp0 en $_temp1 hersteld.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'De radio gebruikt nu de identiteit uit de back-up. Is de oorspronkelijke radio nog ingesteld, laat er dan maar één aanstaan.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'De firmware van deze radio staat het importeren van een identiteitssleutel niet toe, dus hij houdt zijn eigen identiteit.';

  @override
  String get settings_restoreIdentityMissing =>
      'De back-up heeft geen identiteitssleutel, dus de radio houdt zijn eigen identiteit.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count contacten die niet in de back-up stonden, zijn van de radio verwijderd.',
      one:
          '1 contact dat niet in de back-up stond, is van de radio verwijderd.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kanalen pasten niet op deze radio en zijn overgeslagen.',
      one: '1 kanaal paste niet op deze radio en is overgeslagen.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problemen:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Ongewijzigd gelaten:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Start de app opnieuw om alle herstelde app-instellingen toe te passen.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Herstel voltooid met problemen';

  @override
  String get settings_restoreComplete => 'Herstel voltooid';

  @override
  String get settings_restoreRestartRadio => 'Radio herstarten';

  @override
  String get settings_restoreDone => 'Klaar';

  @override
  String get nearby_listening => 'Luisteren...';

  @override
  String get nearby_repeater => 'Repeater';

  @override
  String get nearby_up => '↑ Op';

  @override
  String get nearby_down => '↓ Neer';

  @override
  String get nearby_waiting => 'Wachten op antwoorden...';

  @override
  String get nearby_noneHeard => 'Nog geen repeaters gehoord.';

  @override
  String get nearby_asking =>
      'De repeaters die je kunnen horen worden gevraagd...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tot nu toe hebben $count repeaters geantwoord...',
      one: 'Tot nu toe heeft 1 repeater geantwoord...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Tik op Discover om te vragen welke repeaters je nu kunnen horen.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Geen repeater heeft geantwoord ($ago geleden). Repeaters antwoorden hooguit 4 keer per 2 minuten, dus probeer het zo opnieuw.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeaters hebben geantwoord ($ago geleden)',
      one: '1 repeater heeft geantwoord ($ago geleden)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'antwoordde $ago geleden';
  }

  @override
  String nearby_rowHeard(String ago) {
    return '$ago geleden gehoord';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count delen $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'dichtstbijzijnde $distance';
  }

  @override
  String get nearby_noPosition => 'geen positie';

  @override
  String get nearby_notInContacts => 'Niet in contacten';

  @override
  String nearby_ambiguous(int count) {
    return '$count contacten delen deze code — niet te zeggen welke';
  }

  @override
  String get nearby_codeOnly =>
      'Alleen de code is bekend — Discover om in te loggen';

  @override
  String contacts_autoAdded(String name) {
    return '$name is automatisch aan de contacten toegevoegd.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '$name kon niet in de contacten worden opgeslagen.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Camera niet ondersteund.\nGebruik de galerijknop.';

  @override
  String get qr_cameraPermissionDenied =>
      'Cameratoestemming geweigerd.\nSta cameratoegang toe in de instellingen.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Camera niet ondersteund op dit apparaat.';

  @override
  String qr_cameraFailed(String details) {
    return 'Camera starten mislukt.\n$details';
  }

  @override
  String get map_failedToLoad => 'De kaart kon niet worden geladen.';

  @override
  String get offlineMaps_startFailed => 'De download kon niet worden gestart';

  @override
  String get offlineMaps_restartFailed => 'De download kon niet worden hervat';

  @override
  String get offlineMaps_installFailed =>
      'De kaart kon niet worden geïnstalleerd';

  @override
  String get offlineMaps_copyDriveRemoved => 'De schijf is verwijderd';

  @override
  String get terms_title => 'Communityrichtlijnen';

  @override
  String get terms_body =>
      'Met MeshTrax wissel je berichten uit via een gedecentraliseerd LoRa-mesh. Door verder te gaan ga je akkoord met onze Gebruiksvoorwaarden:\n\n• Geen aanstootgevende, beledigende, intimiderende of illegale inhoud.\n• Voor zulke inhoud en zulk gedrag geldt nultolerantie.\n• Je kunt vanuit elk bericht inhoud melden en gebruikers blokkeren.\n\nInhoud gaat rechtstreeks van apparaat naar apparaat; de ontwikkelaar host of beheert die niet, maar handelt meldingen af. De volledige voorwaarden staan bij Instellingen → Privacy.';

  @override
  String get terms_decline => 'Weigeren';

  @override
  String get terms_agree => 'Akkoord';

  @override
  String get report_noEmailApp =>
      'Geen e-mailapp beschikbaar om de melding te versturen.';

  @override
  String get offlineMaps_fileMissing => 'Het gedownloade bestand ontbreekt';

  @override
  String get offlineMaps_checkFailed =>
      'Het bestand is niet door de controle gekomen';

  @override
  String get offlineMaps_notOnDrive => 'Het bestand staat niet op de schijf';

  @override
  String get offlineMaps_copyFailed => 'Kopiëren van de schijf is mislukt';

  @override
  String get offlineMaps_couldNotCheck =>
      'Het gedownloade bestand kon niet worden gecontroleerd';

  @override
  String get offlineMaps_noConnection => 'Geen verbinding met de server';

  @override
  String get offlineMaps_storageOrNetworkError => 'Opslag- of netwerkfout';

  @override
  String get offlineMaps_badAddress => 'Ongeldig downloadadres';

  @override
  String get offlineMaps_resumeFailed =>
      'De download kon niet verdergaan waar hij was gestopt';

  @override
  String get offlineMaps_unknownError => 'Onbekende fout';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Het gedownloade bestand kon niet worden geïnstalleerd';

  @override
  String get healthRule_radioNameTitle =>
      'De radio heeft nog zijn standaardnaam';

  @override
  String get healthRule_radioNameWhy =>
      'Je radio gebruikt nog zijn standaardnaam, een reeks letters en cijfers, dus niemand weet wie je bent.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'De radio staat niet op een regionale voorinstelling';

  @override
  String get healthRule_radioFrequencyWhy =>
      'De instellingen van de radio komen niet overeen met een regionale voorinstelling in de app. Als je lokale mesh een voorinstelling gebruikt, hoor je die misschien niet of hoort die jou niet.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'De radio staat nog op zijn fabrieksfrequentie';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Buiten de EU, het VK en Zwitserland kies je de voorinstelling van je regio, zodat je je lokale mesh hoort en erdoor gehoord wordt. Past dit al bij je lokale mesh, tik dan op ‘Niet meer tonen’.';

  @override
  String get healthRule_radioPositionTitle => 'De radio heeft geen positie';

  @override
  String get healthRule_radioGpsTitle => 'GPS staat uit';

  @override
  String get healthRule_radioGpsFix => 'GPS aanzetten.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Gebruikers automatisch toevoegen staat uit';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Mensen die je hoort worden niet op je radio opgeslagen, en die kan alleen directe berichten van opgeslagen contacten lezen. Iemand nieuw kan je pas bereiken als je diegene toevoegt.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Gebruikers automatisch toevoegen aanzetten.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Repeaters automatisch toevoegen staat aan';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Elke repeater die je hoort neemt een plek in de beperkte contactenlijst van de radio in, waardoor er minder ruimte voor mensen overblijft. De app toont de repeaters die hij hoort toch, dus je kunt er een toevoegen wanneer je die nodig hebt.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Repeaters automatisch toevoegen uitzetten.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Roomservers automatisch toevoegen staat aan';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Elke roomserver die je hoort neemt een plek in de beperkte contactenlijst van de radio in, waardoor er minder ruimte voor mensen overblijft. De app toont de roomservers die hij hoort toch, dus je kunt de servers toevoegen die je gebruikt.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Roomservers automatisch toevoegen uitzetten.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Sensoren automatisch toevoegen staat aan';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Elke sensor die je hoort neemt een plek in de beperkte contactenlijst van de radio in, waardoor er minder ruimte voor mensen overblijft. De app toont de sensoren die hij hoort toch, dus je kunt de sensoren toevoegen die je gebruikt.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Sensoren automatisch toevoegen uitzetten.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Oudste contact overschrijven staat uit';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Als de contactenlijst vol is, worden nieuwe contacten niet opgeslagen. Deze instelling maakt ruimte door het oudste contact te vervangen dat geen favoriet is. Een vervangen contact verdwijnt uit je chats zodra de berichten ervan gelezen zijn, en die blijven bewaard. Een antwoord voegt het weer toe.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Oudste contact overschrijven aanzetten.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Deze radio herhaalt het verkeer van anderen';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Clientherhaling staat aan. Een radio die aan een telefoon hangt en herhaalt, voegt ruis toe aan de mesh en trekt zijn batterij sneller leeg.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'De radio gebruikt repeatercodes van 1 byte';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder kan niet leren van codes van 1 byte, omdat te veel repeaters dezelfde delen, dus werkt het niet goed. Schakel over naar codes van 2 bytes. Repeaters met firmware ouder dan 1.14 sturen die niet door.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Deze radio overschakelen naar repeatercodes van 2 bytes.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'De firmware van de radio is ouder dan $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Nieuwere firmware lost fouten op en voegt functies toe die deze app kan gebruiken. Voor het bijwerken heb je een computer met Chrome of Edge nodig.';

  @override
  String get healthRule_firmwareFlasher => 'De firmwareflasher openen';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Deze radio kan niet doorgeven, dus de TRAX-modus werkt niet';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Voor de TRAX-modus moet de radio voor de groep doorgeven, en daarvoor is firmware 1.13 of nieuwer nodig. In het veld is er geen internet om bij te werken, dus werk hem bij vóór de tocht.';

  @override
  String get healthRule_radioClockTitle =>
      'De klok van de radio loopt flink verkeerd';

  @override
  String get healthRule_radioClockWhy =>
      'De radio zet zijn eigen tijd op zijn aankondigingen en op wanneer hij elk contact het laatst hoorde. Als de klok flink verkeerd loopt, tonen andere radio\'s misschien de verkeerde tijd voor jou en negeren ze mogelijk je aankondigingen.';

  @override
  String get healthRule_radioClockFix =>
      'De klok van de radio gelijkzetten met dit apparaat.';

  @override
  String get healthRule_radioClockAhead =>
      'De klok van de radio loopt voor op dit apparaat. De firmware zet een klok niet terug, dus de app kan dit niet oplossen.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'De contacttabel is bijna vol';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Als de contactenlijst van de radio vol is, kan hij niemand nieuw toevoegen, tenzij hij het oudste contact overschrijft dat geen favoriet is.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'De opslag van de radio is bijna vol';

  @override
  String get healthRule_radioStorageFullWhy =>
      'De radio bewaart contacten en instellingen in een klein flashgeheugen. Als dat vol raakt, kan opslaan mislukken.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'De batterij van de radio is bijna leeg';

  @override
  String get healthRule_radioChannelsTitle => 'Kanaalplaatsen vragen aandacht';

  @override
  String get healthRule_radioChannelsWhy =>
      'Twee plaatsen delen een sleutel, een plaats met een sleutel heeft geen naam, of twee kanalen lijken in de ether op elkaar. De details staan hieronder.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Een andere app lijkt deze radio te gebruiken';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Berichten en instellingen kunnen door elkaar raken. Sluit de andere app. Deze waarschuwing blijft staan tot je opnieuw verbindt.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Repeaters in de buurt herhalen alleen berichten met een regio';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'De repeaters die onlangs op je Discover antwoordden, geven berichten zonder regio, zoals Public, niet door. Zet je kanalen in een regio die ze doorgeven: Instellingen → Regio\'s toont ze.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'De regio van een kanaal wordt in de buurt niet doorgegeven';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Geen enkele repeater die onlangs op je Discover antwoordde, geeft deze regio\'s door, dus de berichten van deze kanalen komen niet verder dan radio\'s binnen bereik.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Downloads toegestaan via mobiele data';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Alleen via wifi downloaden.';

  @override
  String get healthRule_appMapThemeTitle => 'Kaartthema';

  @override
  String get healthRule_appMapThemeFix => 'Het lichte kaartthema gebruiken.';

  @override
  String get healthRule_appNotificationsOffTitle => 'Meldingen staan uit';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Je hoort niets over nieuwe berichten, tenzij de app open is.';

  @override
  String get healthRule_appNotificationsOffFix => 'Meldingen aanzetten.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Dit apparaat blokkeert meldingen';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Meldingen staan aan in MeshTrax, maar dit apparaat staat ze niet allemaal toe, dus sommige of alle verschijnen niet.';

  @override
  String get healthRule_appSosDndTitle =>
      'SOS-meldingen komen niet door Niet storen heen';

  @override
  String get healthRule_appSosDndWhy =>
      'Als iemand uit je groep \'s nachts een SOS stuurt terwijl deze telefoon op Niet storen staat, houdt de telefoon het stil of toont hij het helemaal niet, dus word je er niet wakker van. Laat SOS-meldingen Niet storen negeren.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Het alarmvolume staat uit of laag';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Een SOS-melding klinkt op het alarmvolume van deze telefoon, dat van zijn wekker, niet op het belvolume of mediavolume. Staat het uit of laag, dan maakt een SOS je \'s nachts misschien niet wakker.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Meldingen voor directe berichten staan uit';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Je weet niet dat iemand je een direct bericht stuurde, tenzij de app open is.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Meldingen voor directe berichten aanzetten.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Meldingen voor kanaalberichten staan uit';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Je weet niets van nieuwe berichten in je kanalen, tenzij de app open is. Is een kanaal te druk, demp dan dat kanaal.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Meldingen voor kanaalberichten aanzetten.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Meldingen voor vermeldingen staan uit';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Je weet niet wanneer iemand je vermeldt of je antwoordt. Staan ze aan, dan hoor je het zelfs in kanalen die je hebt gedempt.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Meldingen voor vermeldingen aanzetten.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Meldingen voor aankondigingen staan aan';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Je krijgt een melding telkens als er een nieuwe radio of repeater wordt gehoord, en dat loopt in een drukke mesh snel op.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Meldingen voor aankondigingen uitzetten.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Het Public-kanaal stuurt je meldingen';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Iedereen in de mesh kan in Public posten, dus het kan je vaak melden. Demp het en laat meldingen voor vermeldingen aan: je weet dan nog steeds wanneer iemand met of over je praat.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Het Public-kanaal dempen.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Berichten traceren staat uit';

  @override
  String get healthRule_appMessageTracingFix => 'Berichten traceren aanzetten.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Directe berichten krijgen te weinig pogingen';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Met minder dan 4 pogingen krijgt een direct bericht één poging via een route voordat de app de hele mesh floodt. Met 4 of 5 kan het eerst een tweede poging via een route krijgen, als de app er een heeft om te proberen, dus komen meer berichten aan zonder flood. Zo niet, dan gaat de extra poging als flood.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Pogingen voor directe berichten op 4 zetten.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Herhalingen van kanaalberichten';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Herhalingen van kanaalberichten op 1 zetten.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Geef ongehoorde kanaalberichten meer pogingen';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Als je radio geen repeater een kanaalbericht hoort doorgeven, verstuurt MeshTrax het hoogstens één keer opnieuw. Met ‘Verzendingen controleren bij waarnemers’ aan vraagt de app eerst de waarnemersserver en verstuurt hij nooit een bericht opnieuw dat een waarnemer hoorde, dus extra pogingen gaan alleen naar berichten die echt niet weg zijn gekomen. ‘Oplossen’ zet de kanaalherhalingen op 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Herhalingen van kanaalberichten op 2 zetten.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Nieuwe chats worden niet als favoriet gemarkeerd';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Als de contactenlijst vol is, kan de radio een contact overschrijven dat geen favoriet is. Mensen als favoriet markeren als je een chat begint, houdt ze op de radio.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Nieuwe chats automatisch als favoriet markeren.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Chats openen bij het nieuwste bericht';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Een chat met ongelezen berichten opent bij het nieuwste, dus je kunt de eerdere missen. Met naar het oudste ongelezen bericht gaan begin je bij het eerste dat je nog niet hebt gelezen.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Naar het oudste ongelezen bericht gaan aanzetten.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Alle afzenders in kanalen hebben dezelfde naamkleur';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Als elke afzender een eigen kleur krijgt, zie je in een druk kanaal makkelijker wie wat zei.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Kleurrijke afzendernamen aanzetten.';

  @override
  String get healthRule_appTextFormattingTitle => 'Tekstopmaak staat uit';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Berichten tonen de ruwe tekens, zoals **vet**, in plaats van de opmaak waar ze voor staan.';

  @override
  String get healthRule_appTextFormattingFix => 'Tekstopmaak aanzetten.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Automatisch verbinden met de laatste radio staat uit';

  @override
  String get healthRule_appAutoConnectFix =>
      'Automatisch verbinden met de laatste radio aanzetten.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Contacten worden bij elke verbinding volledig gedownload';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Elke keer dat de app verbindt, downloadt hij je hele contactenlijst, wat met een paar honderd contacten 25 seconden kan duren. Incrementele synchronisatie vraagt alleen wat er veranderd is, dus opnieuw verbinden gaat veel sneller.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Incrementele contactsynchronisatie aanzetten.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder staat uit';

  @override
  String get healthRule_appPathfinderWhy =>
      'Je radio onthoudt één route naar elk contact en floodt de hele mesh als die route faalt. Pathfinder leert routes van alles wat de radio hoort, probeert eerst de beste en floodt alleen als laatste redmiddel. Het heeft een paar uur luisteren nodig voordat het helpt, en tot het een route heeft geleerd, gaan berichten naar dat contact als flood.';

  @override
  String get healthRule_appPathfinderFix => 'Pathfinder aanzetten.';

  @override
  String get healthRule_appDebugLogTitle => 'Het debuglog van de app staat aan';

  @override
  String get healthRule_appDebugLogWhy =>
      'Het debuglog houdt tot 20.000 regels bij, in het geheugen en in een bestand. Zet het uit, tenzij je een probleem aan het uitzoeken bent.';

  @override
  String get healthRule_appDebugLogFix => 'Het debuglog uitzetten.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Je telefoon kan MeshTrax in slaap brengen';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Deze telefoon kan apps op de achtergrond stoppen om batterij te sparen, waardoor je radio wordt losgekoppeld. Berichten kunnen dan niet meer aankomen als het scherm uit is.';
}
