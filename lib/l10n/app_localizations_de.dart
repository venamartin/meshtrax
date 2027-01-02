// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get tray_photo => 'Foto';

  @override
  String get photo_settingsTitle => 'Fotos';

  @override
  String photo_enableHint(String size) {
    return 'Fotos über das Funkgerät senden und ansehen. Benötigt das $size große Bildmodell auf diesem Handy.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Foto an $channel';
  }

  @override
  String get photo_squareIntro =>
      'Wählen Sie ein Foto und dann das Quadrat, das gesendet werden soll.';

  @override
  String get photo_takePhoto => 'Foto aufnehmen';

  @override
  String get photo_choosePhoto => 'Foto auswählen';

  @override
  String get photo_chooseAnother => 'Anderes Foto auswählen';

  @override
  String get photo_cropHint =>
      'Verschieben und zoomen Sie, bis das Wichtige das Quadrat ausfüllt.';

  @override
  String get photo_preview => 'Vorschau';

  @override
  String get photo_changeCrop => 'Zuschnitt ändern';

  @override
  String get photo_checkingAndCoding => 'Foto wird geprüft und codiert…';

  @override
  String get photo_modelMissing =>
      'Das Bildmodell ist nicht auf diesem Gerät. Schalten Sie „Fotos“ in den App-Einstellungen unter „Nachrichten“ ein, um es herunterzuladen.';

  @override
  String get photo_previewNoMemory =>
      'Nicht genug Arbeitsspeicher, um hier zu zeigen, was die anderen sehen werden. Sie können es trotzdem senden.';

  @override
  String get photo_rebuildingPreview =>
      'Das Bild, das die anderen sehen, wird rekonstruiert… etwa 20 Sekunden';

  @override
  String photo_prepareFailed(String error) {
    return 'Das Foto konnte nicht vorbereitet werden: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Dieses Foto kann nicht gesendet werden: Die Sicherheitsprüfung hat es beanstandet.';

  @override
  String get photo_tagTitle => 'Stichwort (optional)';

  @override
  String get photo_blurFaces => 'Gesichter unscharf machen';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gesichter unscharf gemacht',
      one: '1 Gesicht unscharf gemacht',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Gesichter grau abgedeckt: Auch unscharf hat das Foto die Sicherheitsprüfung nicht bestanden',
      one: '1 Gesicht grau abgedeckt: Auch unscharf hat das Foto die Sicherheitsprüfung nicht bestanden',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Standort mitsenden';

  @override
  String get photo_noPosition => 'Ihr Funkgerät hat keinen Standort';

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
    return '$position, auf etwa $distance genau';
  }

  @override
  String get photo_zeroHop => 'Zero-Hop';

  @override
  String get photo_subjectOnly => 'Nur das Motiv';

  @override
  String get photo_autoCrop => 'Automatisch zuschneiden';

  @override
  String get photo_tapWhatMatters =>
      'Tippen Sie auf das Wichtige. Tippen Sie auf weitere Dinge, um sie hinzuzufügen.';

  @override
  String get photo_outlining => 'Umriss wird erkannt…';

  @override
  String get photo_clearTaps => 'Zurücksetzen';

  @override
  String get photo_nothingThere =>
      'Dort ist kein Umriss zu finden. Tippen Sie auf die Mitte des Objekts.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Dieser Kanal steht auf „Nur in der Nähe“';

  @override
  String get photo_repairPacket => 'Reparaturpaket';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets Pakete',
      one: '1 Paket',
    );
    return '$_temp0 · Senden dauert etwa $sendTime';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Auf MeshCore-Frequenzen sendet ein Funkgerät alle $gap Minuten ein Foto über Repeater. Ein weiteres über Repeater können Sie in $minutes Min. senden, oder jetzt eines per Zero-Hop.';
  }

  @override
  String get photo_send => 'Senden';

  @override
  String get photo_sending => 'Wird gesendet…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Paket $sent von $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Paket $sent von $total (Reparatur)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Paket $sent von $total erneut';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Paket $sent von $total: Beobachter werden gefragt';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Paket $sent von $total: wartet auf einen Repeater, der dieses Funkgerät hört';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Nächstes Foto über Repeater in $minutes Min.';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Auf MeshCore-Frequenzen teilen sich Fotos den Funkkanal mit allen: Nach einem Foto mit $packets Paketen über Repeater wartet das nächste $gap Minuten. Ein Foto per Zero-Hop erreicht nur die Funkgeräte in Ihrer Nähe und kann sofort gesendet werden.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Fotos über Repeater warten nach Ihrem letzten Foto';

  @override
  String photo_getPhotosHint(String size) {
    return 'Um es zu sehen, braucht dieses Handy das Bildmodell: $size.';
  }

  @override
  String get photo_photosOffHint =>
      'Fotos sind auf diesem Handy ausgeschaltet.';

  @override
  String get photo_getPhotos => 'Fotos einschalten';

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
  String get photo_getPhotosTitle => 'Fotos einschalten?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax lädt das Bildmodell ($size) herunter, damit es empfangene Fotos anzeigen kann. Lassen Sie MeshTrax geöffnet, bis der Download fertig ist; der Fortschritt erscheint auch in den App-Einstellungen unter „Nachrichten“, „Fotos“.';
  }

  @override
  String get photo_getPhotosWifi => 'Der Download wartet auf WLAN.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got von $total Paketen';
  }

  @override
  String photo_receivingLost(int lost) {
    return '$lost verloren';
  }

  @override
  String get photo_askForRest => 'Rest anfordern';

  @override
  String photo_askIn(String time) {
    return 'Anfordern in $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pakete angefordert',
      one: '1 Paket angefordert',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Wird angefordert…';

  @override
  String get photo_othersAsked => 'Jemand hat angefordert; wartet';

  @override
  String get photo_askFailed => 'Rest konnte nicht angefordert werden';

  @override
  String get photo_waitingToSend => 'Wartet auf Versand';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Gesendet · Repeater haben $heard von $total Paketen weitergeleitet';
  }

  @override
  String get photo_stopSending => 'Senden stoppen';

  @override
  String get photo_sendStopped => 'Gestoppt';

  @override
  String photo_notSent(String error) {
    return 'Nicht gesendet: $error';
  }

  @override
  String get photo_errorNotConnected => 'nicht mit einem Funkgerät verbunden';

  @override
  String get photo_errorNoAnswer => 'das Funkgerät hat nicht geantwortet';

  @override
  String get photo_errorUnheard => 'kein Repeater hat dieses Funkgerät gehört';

  @override
  String photo_errorRefused(int code) {
    return 'das Funkgerät hat ein Paket abgelehnt (Fehler $code)';
  }

  @override
  String get photo_confirmTitle => 'Foto senden';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Fotos in $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Die meisten hier werden es nicht sehen: Nur MeshTrax zeigt Fotos an.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Dieses Foto belegt $airtime Sendezeit, so viel wie $messages Textnachrichten.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Jeder Repeater, der es weiterleitet, sendet es komplett noch einmal – auf einer Frequenz, die sich alle um Sie herum teilen.';

  @override
  String get photo_openChannelBetter =>
      'Besser: Zero-Hop, wenn die Leute in der Nähe sind, oder ein privater Kanal mit denen, die Fotos möchten. Eng zuschneiden: Ein einfacheres Bild braucht weniger Pakete.';

  @override
  String get photo_dontShowAgain => 'Nicht mehr anzeigen';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets Pakete, $airtime Sendezeit: so viel wie $messages Textnachrichten.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Jeder in $channel, der MeshTrax nutzt, kann es sehen. Andere Apps zeigen keine Fotos an.';
  }

  @override
  String get photo_confirmFlood =>
      'Jeder Repeater, der es hört, sendet es erneut.';

  @override
  String get photo_confirmZeroHop =>
      'Zero-Hop: Nur Funkgeräte in direkter Reichweite empfangen es.';

  @override
  String get photo_label => 'KI-rekonstruiert';

  @override
  String get photo_tapToView => 'Zum Ansehen tippen';

  @override
  String get photo_enhance => '4× vergrößern';

  @override
  String get photo_enhancing => 'Wird vergrößert…';

  @override
  String get photo_save => 'Speichern';

  @override
  String get photo_saved => 'In Ihren Fotos gespeichert';

  @override
  String get photo_saveFailed => 'Das Foto konnte nicht gespeichert werden.';

  @override
  String get photo_details => 'Über dieses Foto';

  @override
  String photo_caption(int bytes) {
    return 'Von einem KI-Modell aus $bytes Bytes rekonstruiert. Feine Details werden erzeugt, nicht gesendet: Schilder und Schrift kommen nicht durch. Keine Aufzeichnung dessen, was dort war.';
  }

  @override
  String get photo_enlargedNote =>
      'Auf diesem Handy 4× vergrößert: Feine Details können erfunden sein.';

  @override
  String get photo_enlargeNoMemory =>
      'Nicht genug freier Arbeitsspeicher, um es jetzt zu vergrößern. Schließen Sie andere Apps und versuchen Sie es dann erneut.';

  @override
  String get photo_enlargeFlagged =>
      'Das vergrößerte Bild hat die Sicherheitsprüfung nicht bestanden und wird daher nicht angezeigt.';

  @override
  String get photo_enlargeFailed => 'Das Foto konnte nicht vergrößert werden.';

  @override
  String get photo_enlargeAutomatically => 'Fotos automatisch vergrößern';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Aus: Tippen Sie im Vollbild auf ein Foto, um es 4× zu vergrößern. Ein: Es wird beim Öffnen vergrößert.';

  @override
  String get photo_liftWaits => 'Notfall: keine Wartezeit zwischen Fotos';

  @override
  String get photo_liftWaitsHint =>
      'Eine Stunde lang gehen Ihre Fotos ohne die Wartezeit nach Ihrem letzten Foto über Repeater. Danach gilt die Wartezeit wieder.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Ein: noch $minutes Min., dann gilt die Wartezeit wieder';
  }

  @override
  String get photo_liftWaitsTitle => 'Wartezeit für Fotos aufheben?';

  @override
  String get photo_liftWaitsBody =>
      'Auf MeshCore-Frequenzen teilen sich Fotos den Funkkanal mit allen, und die Wartezeit zwischen ihnen hält ihn für Nachrichten frei. Heben Sie sie nur im Notfall auf: In der nächsten Stunde gehen Ihre Fotos ohne Wartezeit über Repeater. Danach gilt die Wartezeit wieder.';

  @override
  String get photo_liftWaitsOn => 'Einschalten';

  @override
  String get photo_rebuilding => 'Wird rekonstruiert… etwa 20 s';

  @override
  String get photo_hiddenFlagged =>
      'Bild ausgeblendet: als unangemessen eingestuft';

  @override
  String get photo_hiddenReported => 'Foto ausgeblendet: Sie haben es gemeldet';

  @override
  String get photo_noMemory =>
      'Im Moment ist nicht genug Arbeitsspeicher frei, um dieses Foto zu rekonstruieren. Schließen Sie andere Apps oder starten Sie MeshTrax neu und versuchen Sie es dann erneut.';

  @override
  String get photo_rebuildFailed =>
      'Dieses Foto konnte nicht rekonstruiert werden.';

  @override
  String get photo_report => 'Melden';

  @override
  String photo_block(String name) {
    return '$name blockieren';
  }

  @override
  String photo_blockedSender(String name) {
    return '$name blockiert';
  }

  @override
  String get photo_reportTitle => 'Dieses Foto melden';

  @override
  String get photo_reportBody =>
      'Das Foto wird auf diesem Handy sofort und dauerhaft ausgeblendet, und die App sendet eine Meldung an den Entwickler von MeshTrax, jetzt oder sobald Internet verfügbar ist. Sonst wird nichts von Ihrem Handy gesendet.';

  @override
  String get photo_reportInclude => 'Foto beifügen';

  @override
  String get photo_reportIncludeHint =>
      'Sein Code, ein paar hundert Bytes, aus dem es sich rekonstruieren lässt. Nicht das Bild selbst.';

  @override
  String get photo_reportReason => 'Was ist das Problem? (optional)';

  @override
  String get photo_reportedSent =>
      'Foto ausgeblendet und Meldung gesendet. Vielen Dank.';

  @override
  String get photo_reportedQueued =>
      'Foto ausgeblendet. Die Meldung wird gesendet, sobald Internet verfügbar ist.';

  @override
  String photo_reportPending(String name) {
    return 'Fotomeldung: $name';
  }

  @override
  String get photo_reportPendingHint => 'Wartet auf Internet zum Senden';

  @override
  String get photo_reportStillWaiting =>
      'Noch kein Internet. Die Meldung wird später gesendet.';

  @override
  String get photo_autoRebuild => 'Empfangene Fotos automatisch rekonstruieren';

  @override
  String get photo_autoRebuildHint =>
      'Aus: Tippen Sie auf ein Foto, um es zu rekonstruieren. Ein: Jedes Foto wird beim Eintreffen rekonstruiert, solange MeshTrax geöffnet ist und das Handy genug Arbeitsspeicher hat.';

  @override
  String get photo_modelTitle => 'Bildmodell';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done von $total';
  }

  @override
  String get photo_modelChecking => 'Download wird geprüft…';

  @override
  String get photo_modelRetrying => 'Neuer Versuch…';

  @override
  String get photo_modelPaused => 'Pausiert';

  @override
  String get photo_modelWaitingWifi => 'Warten: Downloads warten auf WLAN';

  @override
  String get photo_modelWaiting => 'Warten…';

  @override
  String photo_modelInstalled(String size) {
    return 'Auf diesem Gerät ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get photo_modelNoReason => 'kein Grund angegeben';

  @override
  String photo_modelNeeded(String size) {
    return 'Zum Senden und Rekonstruieren von Fotos nötig: $size';
  }

  @override
  String get photo_keepOpen =>
      'Lassen Sie MeshTrax geöffnet, bis der Download fertig ist. Der Fortschritt erscheint auch unter „Offline-Karten“.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Lizenzen';
  }

  @override
  String get photo_cancelDownload => 'Download abbrechen';

  @override
  String get photo_downloadModel => 'Bildmodell herunterladen';

  @override
  String get photo_tryAgain => 'Erneut versuchen';

  @override
  String get photo_deleteModel => 'Bildmodell löschen';

  @override
  String get photo_downloadLicences => 'Lizenztexte herunterladen';

  @override
  String get photo_deleteModelTitle => 'Bildmodell löschen?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Fotos können erst wieder gesendet oder rekonstruiert werden, wenn es erneut heruntergeladen ist ($size).';
  }

  @override
  String get photo_keep => 'Behalten';

  @override
  String photo_downloadName(int index, int count) {
    return 'Bildmodell ($index von $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Lizenz des Bildmodells ($index von $count)';
  }

  @override
  String get photo_licencesTitle => 'Lizenzen des Bildmodells';

  @override
  String get photo_licencesIntro =>
      'Das Modell, das Fotos rekonstruiert, basiert auf SD-Turbo von Stability AI, mit dem Bildcodec AEIC und dem Decoder von AdcSR; die Sicherheitsprüfung nutzt einen Bildklassifikator auf Basis von SwiftFormer. Dies sind der Hinweis und die Lizenzen, die dazugehören.';

  @override
  String get photo_licencesMissing =>
      'Die Lizenztexte werden mit dem Bildmodell heruntergeladen.';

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
    return '📷 Foto $id unvollständig: $got von $total Paketen';
  }

  @override
  String get photo_incompleteTitle => 'Foto unvollständig';

  @override
  String photo_unreadable(String id) {
    return '📷 Foto $id konnte nicht gelesen werden';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Foto $id braucht eine neuere MeshTrax-Version';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Knoten $id';
  }

  @override
  String get photo_chatPhoto => '📷 Foto';

  @override
  String get photo_cameraDenied =>
      'MeshTrax kann die Kamera nicht verwenden. Sie können das in den Einstellungen des Handys erlauben.';

  @override
  String photo_pickFailed(String error) {
    return 'Kein Foto: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Chats';

  @override
  String get chats_title => 'Chats';

  @override
  String get newChat_title => 'Kontakt auswählen';

  @override
  String newChat_contactCount(int count) {
    return '$count Kontakte';
  }

  @override
  String get newChat_myContacts => 'Meine Kontakte';

  @override
  String get newChat_discovered => 'Entdeckt';

  @override
  String get repeaters_title => 'Repeater verwalten';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Repeater',
      one: '1 Repeater',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Repeatern',
      one: '1 Repeater',
    );
    return '$shown von $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Repeater löschen';

  @override
  String get repeaters_olderThan => 'Älter als';

  @override
  String get repeaters_anyAge => 'Beliebiges Alter';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours Std. ($days Tage)';
  }

  @override
  String get repeaters_favoritesKept => 'Favoriten bleiben erhalten.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Repeater gelöscht',
      one: '1 Repeater gelöscht',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Kontakte';

  @override
  String get nav_channels => 'Kanäle';

  @override
  String get nav_map => 'Karte';

  @override
  String get common_cancel => 'Abbrechen';

  @override
  String get common_syncing_device_info => 'Geräteinfos werden gelesen...';

  @override
  String get common_syncing_contacts => 'Kontakte werden gelesen...';

  @override
  String get common_syncing_channels => 'Kanäle werden gelesen...';

  @override
  String get common_syncing_messages => 'Nachrichten werden gelesen...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'EXPERIMENTELL';

  @override
  String get common_connect => 'Verbinden';

  @override
  String get common_unknownDevice => 'Unbekanntes Gerät';

  @override
  String get common_save => 'Speichern';

  @override
  String get common_delete => 'Löschen';

  @override
  String get common_deleteAll => 'Alles löschen';

  @override
  String get common_close => 'Schließen';

  @override
  String get common_edit => 'Bearbeiten';

  @override
  String get common_add => 'Hinzufügen';

  @override
  String get common_settings => 'Einstellungen';

  @override
  String get common_disconnect => 'Trennen';

  @override
  String get common_connected => 'Verbunden';

  @override
  String get common_disconnected => 'Getrennt';

  @override
  String get common_connectionLost =>
      'Verbindung verloren. Wird neu verbunden...';

  @override
  String get common_reconnecting => 'Wird neu verbunden...';

  @override
  String get common_create => 'Erstellen';

  @override
  String get common_continue => 'Fortfahren';

  @override
  String get common_share => 'Teilen';

  @override
  String get common_copy => 'Kopieren';

  @override
  String get common_retry => 'Versuchen';

  @override
  String get common_hide => 'Ausblenden';

  @override
  String get common_remove => 'Löschen';

  @override
  String get common_enable => 'Aktivieren';

  @override
  String get common_disable => 'Deaktivieren';

  @override
  String get common_reboot => 'Neustart';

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
  String get tcpScreenTitle => 'Verbinden über TCP';

  @override
  String get tcpHostLabel => 'IP-Adresse';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected =>
      'Geben Sie den Endpunkt ein und verbinden Sie sich.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Verbindung zu $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Eine IP-Adresse ist erforderlich.';

  @override
  String get tcpErrorPortInvalid =>
      'Die Portnummer muss zwischen 1 und 65535 liegen.';

  @override
  String get tcpErrorUnsupported =>
      'Die TCP-Übertragung wird auf dieser Plattform nicht unterstützt.';

  @override
  String get tcpErrorTimedOut => 'Die TCP-Verbindung ist abgelaufen.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Fehler beim TCP-Verbindungsaufbau: $error';
  }

  @override
  String get usbScreenTitle => 'Verbinden über USB';

  @override
  String get usbScreenSubtitle =>
      'Wählen Sie ein erkannten serielles Gerät aus und verbinden Sie es direkt mit Ihrem MeshCore-Knoten.';

  @override
  String get usbScreenStatus => 'Wählen Sie ein USB-Gerät aus';

  @override
  String get usbScreenNote =>
      'Die USB-Serielle Schnittstelle ist auf unterstützten Android-Geräten und Desktop-Plattformen aktiv.';

  @override
  String get usbScreenEmptyState =>
      'Keine USB-Geräte gefunden. Schließen Sie eines an und aktualisieren Sie.';

  @override
  String get usbErrorPermissionDenied =>
      'Die USB-Berechtigung wurde abgelehnt.';

  @override
  String get usbErrorDeviceMissing =>
      'Das ausgewählte USB-Gerät ist nicht mehr verfügbar.';

  @override
  String get usbErrorInvalidPort => 'Wählen Sie ein gültiges USB-Gerät aus.';

  @override
  String get usbErrorBusy =>
      'Eine weitere Anfrage für eine USB-Verbindung ist bereits in Bearbeitung.';

  @override
  String get usbErrorNotConnected => 'Es ist kein USB-Gerät angeschlossen.';

  @override
  String get usbErrorOpenFailed =>
      'Fehlgeschlagen beim Öffnen des ausgewählten USB-Geräts.';

  @override
  String get usbErrorConnectFailed =>
      'Keine Verbindung zum ausgewählten USB-Gerät hergestellt.';

  @override
  String get usbErrorUnsupported =>
      'Die USB-Serielle Schnittstelle wird auf dieser Plattform nicht unterstützt.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Diesem Build fehlt seine USB-Seriell-Bibliothek, daher können USB-Geräte nicht geöffnet werden. Bitte installieren Sie MeshTrax neu oder melden Sie diesen Build als defekt.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Dieser Browser unterstützt Web Serial nicht. Verwenden Sie Chrome oder Edge über HTTPS (oder localhost).';

  @override
  String get usbErrorAlreadyActive =>
      'Eine USB-Verbindung ist bereits hergestellt.';

  @override
  String get usbErrorNoDeviceSelected => 'Kein USB-Gerät wurde ausgewählt.';

  @override
  String get usbErrorPortClosed => 'Die USB-Verbindung ist nicht aktiv.';

  @override
  String get usbErrorConnectTimedOut =>
      'Verbindung konnte nicht hergestellt werden. Stellen Sie sicher, dass das Gerät die entsprechende USB-Firmware enthält.';

  @override
  String get usbFallbackDeviceName => 'Serielles USB-Gerät';

  @override
  String get usbStatus_notConnected => 'Wählen Sie ein USB-Gerät aus';

  @override
  String get usbStatus_connecting => 'Verbindung zum USB-Gerät...';

  @override
  String get usbStatus_searching => 'Suche nach USB-Geräten...';

  @override
  String usbConnectionFailed(String error) {
    return 'Fehler beim USB-Verbindungsaufbau: $error';
  }

  @override
  String get scanner_scanning => 'Scannen nach Geräten...';

  @override
  String get scanner_connecting => 'Verbunden...';

  @override
  String get scanner_disconnecting => 'Trenne...';

  @override
  String get scanner_notConnected => 'Nicht verbunden';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Verbunden mit $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Alle Bluetooth-Geräte anzeigen';

  @override
  String get scanner_showMeshCoreOnly => 'Nur MeshCore-Funkgeräte anzeigen';

  @override
  String get scanner_radioNotResponding =>
      'Das Funkgerät antwortet nicht. Eventuell muss es gekoppelt werden: Öffnen Sie die Bluetooth-Einstellungen, fügen Sie das Funkgerät hinzu, geben Sie seine PIN ein und versuchen Sie es dann erneut.';

  @override
  String get scanner_pairingFailed =>
      'Die Bluetooth-Kopplung wurde abgebrochen oder ist fehlgeschlagen. Stellen Sie sicher, dass nichts anderes (z. B. Ihr Handy) mit dem Funkgerät verbunden ist, versuchen Sie es dann erneut und geben Sie seine PIN ein.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Verbindungsfehler: $error';
  }

  @override
  String get scanner_stop => 'Stopp';

  @override
  String get scanner_scan => 'Scannen';

  @override
  String get scanner_scanFromImage => 'Aus Bild scannen';

  @override
  String get scanner_noQrFoundInImage =>
      'Kein gültiger QR-Code im Bild gefunden';

  @override
  String get scanner_bluetoothOff => 'Bluetooth ist deaktiviert.';

  @override
  String get scanner_bluetoothOffMessage =>
      'Bitte aktivieren Sie Bluetooth, um nach Geräten zu suchen.';

  @override
  String get scanner_chromeRequired => 'Chrome Browser erforderlich';

  @override
  String get scanner_chromeRequiredMessage =>
      'Diese Webanwendung erfordert Google Chrome oder einen Chromium-basierten Browser für die Bluetooth-Unterstützung.';

  @override
  String get scanner_enableBluetooth => 'Bluetooth aktivieren';

  @override
  String get device_quickSwitch => 'Schnelles Umschalten';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Gesundheitscheck';

  @override
  String get healthCheck_subtitle => 'App- und Funkgeräte-Einstellungen prüfen';

  @override
  String get healthCheck_running => 'Einstellungen werden geprüft…';

  @override
  String get healthCheck_waitingForSync =>
      'Das Funkgerät synchronisiert noch. Die Prüfung beginnt, sobald es fertig ist.';

  @override
  String get healthCheck_noRadio =>
      'Kein Funkgerät verbunden, daher wurden seine Einstellungen nicht geprüft.';

  @override
  String get healthCheck_partial =>
      'Einige Funkgeräte-Einstellungen konnten nicht gelesen werden, daher sind diese Ergebnisse möglicherweise nicht aktuell. Prüfen Sie es gleich noch einmal.';

  @override
  String get healthCheck_allClear => 'Alles sieht gut aus.';

  @override
  String get healthCheck_problems => 'Probleme';

  @override
  String get healthCheck_suggestions => 'Vorschläge';

  @override
  String get healthCheck_tips => 'Tipps';

  @override
  String healthCheck_passed(int count) {
    return 'Bestandene Prüfungen: $count';
  }

  @override
  String get healthCheck_runAgain => 'Erneut prüfen';

  @override
  String get healthCheck_fix => 'Beheben';

  @override
  String get healthCheck_fixFailed =>
      'Die Änderung wurde nicht übernommen. Prüfen Sie die Verbindung zum Funkgerät und versuchen Sie es erneut.';

  @override
  String get healthCheck_openFailed =>
      'Diese Einstellungsseite konnte nicht geöffnet werden. Ändern Sie es in den Einstellungen Ihres Geräts.';

  @override
  String get healthCheck_hide => 'Nicht mehr anzeigen';

  @override
  String healthCheck_showHidden(int count) {
    return 'Ausgeblendete Hinweise anzeigen: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Alle beheben ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Diese Änderungen vornehmen?';

  @override
  String get healthCheck_promptTitle => 'Gesundheitscheck starten?';

  @override
  String get healthCheck_promptBody =>
      'Sehen Sie nach, was in den App- und Funkgeräte-Einstellungen besser laufen könnte, auch für weniger Benachrichtigungen.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Sehen Sie nach, was in den App- und Funkgeräte-Einstellungen besser laufen könnte.';

  @override
  String get healthCheck_promptRun => 'Prüfung starten';

  @override
  String get healthCheck_promptLater => 'Nicht jetzt';

  @override
  String get settings_title => 'Einstellungen';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'TRAX-Modus ist an';

  @override
  String get trax_isOff => 'TRAX-Modus ist aus';

  @override
  String get trax_intro =>
      'Stellt Ihr Funkgerät auf die Frequenz der Gruppe. Das normale Mesh hört Sie nicht, bis Sie TRAX verlassen.';

  @override
  String get trax_now => 'Jetzt';

  @override
  String get trax_inTrax => 'Im TRAX-Modus';

  @override
  String get trax_repeatOn => '„Wiederholung, ohne Stromanschluss“ an';

  @override
  String get trax_savedNote =>
      '„TRAX verlassen“ stellt Ihre Einstellungen wieder her.';

  @override
  String trax_until(String time) {
    return 'Bis $time';
  }

  @override
  String get trax_noEnd =>
      'Legen Sie das Ende der Tour in den TRAX-Einstellungen fest.';

  @override
  String get trax_tellsNot => 'Sagt der Gruppe nicht Bescheid.';

  @override
  String get trax_noChannel =>
      'Wählen Sie in den TRAX-Einstellungen einen Tour-Kanal, oder schalten Sie „Der Gruppe Bescheid sagen“ aus.';

  @override
  String get trax_trailhead =>
      'Wechseln Sie am Ausgangspunkt, sobald das Funkgerät einen GPS-Fix hat.';

  @override
  String get trax_settings => 'TRAX-Einstellungen';

  @override
  String get trax_switch => 'Zu TRAX wechseln';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Auf TRAX gehört ($count): $names',
      zero: 'Noch niemand auf TRAX gehört',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Erneut prüfen';

  @override
  String get trax_noSaved =>
      'Keine gespeicherten Einstellungen auf diesem Telefon: „TRAX verlassen“ fragt nach der Voreinstellung.';

  @override
  String get trax_leave => 'TRAX verlassen';

  @override
  String get trax_unsupported =>
      'Die Firmware dieses Funkgeräts kann nicht für andere weiterleiten. Aktualisieren Sie sie, um den TRAX-Modus zu nutzen.';

  @override
  String get trax_stepTelling => 'Gruppe wird informiert…';

  @override
  String get trax_stepSwitching => 'Wechsel läuft…';

  @override
  String get trax_stepChecking => 'Gruppencheck wird gesendet…';

  @override
  String get trax_stepLeaving => 'TRAX wird verlassen…';

  @override
  String get trax_errorBusy =>
      'Das Funkgerät ist noch beschäftigt. Versuchen Sie es gleich noch einmal.';

  @override
  String get trax_errorRefused =>
      'Das Funkgerät hat die Einstellungen nicht übernommen. Nichts wurde geändert.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Dieses Funkgerät kann auf $mhz MHz nicht weiterleiten.';
  }

  @override
  String get trax_unconfirmed =>
      'TRAX-Nachricht nicht bestätigt. Sagen Sie der Gruppe auf anderem Weg Bescheid.';

  @override
  String get trax_preset => 'Voreinstellung';

  @override
  String get trax_presetMesh => 'Die des Mesh';

  @override
  String get trax_presetLongRange => 'Große Reichweite';

  @override
  String get trax_presetLongRangeHint =>
      'Reicht etwas weiter; Nachrichten brauchen ~3× so lange.';

  @override
  String get trax_tripChannel => 'Tour-Kanal';

  @override
  String get trax_tripChannelHint => 'Nur private Kanäle';

  @override
  String get trax_none => 'Keiner';

  @override
  String get trax_tripEnds => 'Ende der Tour';

  @override
  String get trax_notSet => 'Nicht festgelegt';

  @override
  String get trax_tellGroup => 'Der Gruppe Bescheid sagen';

  @override
  String get trax_tellGroupHint =>
      'Postet im Tour-Kanal; die anderen folgen mit einem Tippen.';

  @override
  String get trax_keepTrack => 'Meine Spur behalten';

  @override
  String get trax_keepTrackHint =>
      'Wie weit Ihre Linie zurückreicht, für Sie und die Tour. Ältere Teile werden auf allen Handys gelöscht.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours Stunden';
  }

  @override
  String get trax_keepTrackWeek => '1 Woche';

  @override
  String get trax_icon => 'Ihr Symbol';

  @override
  String get trax_iconHint => 'So sehen die Tour-Mitglieder Sie auf der Karte.';

  @override
  String get trax_iconHike => 'Wandern';

  @override
  String get trax_iconVehicle => 'Fahrzeug';

  @override
  String get trax_iconBoat => 'Boot';

  @override
  String get trax_iconMotorcycle => 'Motorrad';

  @override
  String get trax_iconBicycle => 'Fahrrad';

  @override
  String get trax_iconAircraft => 'Flugzeug';

  @override
  String get trax_iconCamp => 'Lager';

  @override
  String trax_followBody(String name, String time) {
    return '$name ist bis $time in den TRAX-Modus gewechselt. Auch wechseln?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Stellt Ihr Funkgerät auf $settings. Das normale Mesh hört Sie nicht, bis Sie TRAX verlassen.';
  }

  @override
  String get trax_switchToo => 'Auch wechseln';

  @override
  String get trax_notNow => 'Nicht jetzt';

  @override
  String trax_leaveBody(String name) {
    return '$name verlässt den TRAX-Modus. Auch verlassen?';
  }

  @override
  String get trax_leaveToo => 'Auch verlassen';

  @override
  String get trax_stillOn => 'Noch im TRAX-Modus. Verlassen?';

  @override
  String get trax_pickPreset => 'Zu welcher Voreinstellung zurück?';

  @override
  String get trax_pickPresetHint =>
      'Dieses Telefon hat keine gespeicherten Einstellungen für dieses Funkgerät: Ein anderes Telefon hat es umgestellt.';

  @override
  String trax_cardOn(String name) {
    return '$name ist in den TRAX-Modus gewechselt';
  }

  @override
  String trax_cardOff(String name) {
    return '$name verlässt den TRAX-Modus';
  }

  @override
  String get trax_cardYouOn => 'Sie sind in den TRAX-Modus gewechselt';

  @override
  String get trax_cardYouOff => 'Sie haben den TRAX-Modus verlassen';

  @override
  String get trax_youreOn => 'Sie sind auf TRAX';

  @override
  String get trax_ended => 'Beendet';

  @override
  String get trax_notificationText =>
      'Das normale Mesh kann Sie nicht hören. Öffnen Sie MeshTrax, um den Modus zu verlassen.';

  @override
  String get trax_endedTitle => 'Ihre Tour ist zu Ende';

  @override
  String get trax_endedText =>
      'Noch im TRAX-Modus: Das normale Mesh hört Sie nicht.';

  @override
  String get trip_members => 'Tour-Mitglieder';

  @override
  String get trip_pickChannel =>
      'Wählen Sie einen Tour-Kanal: Wer dort schreibt, ist Mitglied.';

  @override
  String get trip_noPosts => 'Im Tour-Kanal hat noch niemand geschrieben.';

  @override
  String get trip_notContact => 'Kein Kontakt auf diesem Funkgerät';

  @override
  String get trip_canAsk => 'Kann Ihr Funkgerät fragen';

  @override
  String get trip_addMember => 'Mitglied hinzufügen';

  @override
  String get trip_askMyRadio => 'Mitglieder dürfen mein Funkgerät fragen';

  @override
  String get trip_askMyRadioHint =>
      'Wo es ist, und sein Akku. Schaltet GPS ein. Endet, wenn Sie TRAX nach der Tour verlassen.';

  @override
  String trip_shareOff(String setting) {
    return '„$setting“ ist aus: Mitglieder können nicht fragen.';
  }

  @override
  String get trip_advertsHint =>
      'Im TRAX-Modus. Jeder in Reichweite kann ihn lesen.';

  @override
  String get trip_sosTitle =>
      'Soll ein SOS trotz „Bitte nicht stören“ klingeln?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on von $total auf TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: noch nicht gehört';
  }

  @override
  String trip_asking(String name) {
    return '$name: Funkgerät wird gefragt…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: keine Antwort';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Ihr Standort geht alle $minutes Min. an die Tour.';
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
      'Die Firmware dieses Funkgeräts kann Ihren Standort nicht an die Tour senden. Aktualisieren Sie sie.';

  @override
  String get trax_locationsNoChannel =>
      'Wählen Sie in den TRAX-Einstellungen einen Tour-Kanal, um Standorte zu teilen.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: noch kein Standort';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Aktualisieren Sie MeshTrax, um $name zu sehen';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Aktualisieren Sie MeshTrax, um jemanden auf dieser Tour zu sehen';

  @override
  String get trax_mayBeOld => 'evtl. veraltet';

  @override
  String get trax_askTrack => 'Spur anfordern';

  @override
  String trax_trackAsked(String time) {
    return 'Spur um $time angefordert';
  }

  @override
  String get trax_group => 'TRAX-Gruppe';

  @override
  String get trax_tripChannelLocation =>
      'Im TRAX-Modus geht Ihr Standort an diesen Kanal.';

  @override
  String get map_lastHeard => 'Zuletzt gehört';

  @override
  String get map_fromYou => 'Von Ihnen';

  @override
  String get map_heading => 'Richtung';

  @override
  String get map_speed => 'Geschwindigkeit';

  @override
  String get map_notMoving => 'Keine Bewegung';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'seit $time ($minutes Min.)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Steht seit $minutes Min.';
  }

  @override
  String get map_elevation => 'Höhe';

  @override
  String get map_radioBattery => 'Akku des Funkgeräts';

  @override
  String get settings_deviceInfo => 'Geräteinformationen';

  @override
  String get settings_appSettings => 'App-Einstellungen';

  @override
  String get settings_appSettingsSubtitle =>
      'Benachrichtigungen, Messaging und Kartenwahrnehmung';

  @override
  String get settings_nodeSettings => 'Knoten-Einstellungen';

  @override
  String get settings_nodeName => 'Knotenname';

  @override
  String get settings_nodeNameNotSet => 'Nicht festgelegt';

  @override
  String get settings_nodeNameHint => 'Gebe den Knotenamen ein';

  @override
  String get settings_nodeNameUpdated => 'Name aktualisiert';

  @override
  String get blePin_title => 'Bluetooth-PIN';

  @override
  String get blePin_default => 'Standard des Funkgeräts';

  @override
  String get blePin_defaultSubtitle =>
      'Zufällig auf seinem Display, oder 123456, wenn es keins hat';

  @override
  String get blePin_fixed => 'Feste PIN';

  @override
  String get blePin_hint => '6 Ziffern';

  @override
  String get blePin_noLeadingZero => 'Darf nicht mit 0 beginnen';

  @override
  String get blePin_rebootNote =>
      'Das Funkgerät verwendet sie nach einem Neustart.';

  @override
  String get blePin_saved =>
      'PIN gespeichert. Das Funkgerät verwendet sie nach einem Neustart.';

  @override
  String get blePin_failed => 'Die PIN konnte nicht gespeichert werden';

  @override
  String get bleName_title => 'Bluetooth-Name';

  @override
  String get bleName_label => 'Name';

  @override
  String get bleName_help =>
      'Der Name, unter dem dieses Funkgerät erscheint, wenn Sie per Bluetooth danach suchen. Leer lassen für den Standardnamen des Funkgeräts. Das Funkgerät verwendet ihn nach einem Neustart. Ein Funkgerät mit selbst gewähltem Namen erscheint in der Suche nur bei eingeschalteter Filter-Schaltfläche.';

  @override
  String get bleName_badChars =>
      'Ein Name darf kein [ ] \\ : , ? oder * enthalten';

  @override
  String get bleName_tooLong => 'Der Name ist zu lang';

  @override
  String get bleName_saved =>
      'Name gespeichert. Das Funkgerät verwendet ihn nach einem Neustart.';

  @override
  String get bleName_failed => 'Das Funkgerät hat den Namen nicht übernommen';

  @override
  String get buzzer_title => 'Summer';

  @override
  String get buzzer_subtitle =>
      'Das Funkgerät piept bei einer Nachricht, solange keine App mit ihm verbunden ist';

  @override
  String get buzzer_failed => 'Das Funkgerät hat den Summer nicht umgestellt';

  @override
  String get settings_radioSettings => 'Funk Einstellungen';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frequenz, Leistung, Verbreitungsfaktor';

  @override
  String get settings_traxSettingsSubtitle =>
      'Netzunabhängige Voreinstellung, Tour-Kanal, Ende der Tour';

  @override
  String get settings_radioSettingsUpdated => 'Funkparameter aktualisiert';

  @override
  String get settings_location => 'Ort';

  @override
  String get settings_locationSubtitle => 'GPS-Koordinaten';

  @override
  String get settings_locationUpdated => 'Ort aktualisiert';

  @override
  String get settings_locationBothRequired =>
      'Bitte geben Sie sowohl Breite als auch Längengrad ein.';

  @override
  String get settings_locationInvalid => 'Ungültige Breiten- oder Längengrade.';

  @override
  String get settings_locationGPSEnable => 'GPS aktivieren';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Aktiviert GPS zur automatischen Aktualisierung des Standorts.';

  @override
  String get settings_latitude => 'Breitengrad';

  @override
  String get settings_longitude => 'Längengrad';

  @override
  String get settings_contactSettings => 'Kontakteinstellungen';

  @override
  String get settings_contactSettingsSubtitle =>
      'Einstellungen für das Hinzufügen von Kontakten';

  @override
  String get settings_privacyMode => 'Privatsphäreeinstellung';

  @override
  String get settings_privacyModeSubtitle =>
      'Verstecken Sie Name/Ort in Ankündigungen';

  @override
  String get settings_privacyModeToggle =>
      'Aktivieren Sie die Privatsphäreeinstellung, um Ihren Namen und Ihre Standortdaten in Ankündigungen zu verbergen.';

  @override
  String get settings_privacyModeEnabled => 'Datenschutzmodus aktiviert';

  @override
  String get settings_privacyModeDisabled => 'Datenschutzmodus deaktiviert';

  @override
  String get settings_privacy => 'Datenschutzeinstellungen';

  @override
  String get settings_privacySubtitle =>
      'Steuern Sie die Informationen, die freigegeben werden.';

  @override
  String get settings_privacySettingsDescription =>
      'Wählen Sie die Informationen, die Ihr Gerät mit anderen teilt.';

  @override
  String get settings_denyAll => 'Alle ablehnen';

  @override
  String get settings_allowByContact => 'Zulassen durch Kontaktflaggen';

  @override
  String get settings_allowAll => 'Alles zulassen';

  @override
  String get settings_telemetryBaseMode => 'Telemetrie-Basismodus';

  @override
  String get settings_telemetryLocationMode => 'Telemetrie-Ortsmodus';

  @override
  String get settings_telemetryEnvironmentMode => 'Telemetrie-Umgebungsmodus';

  @override
  String get settings_advertLocation => 'Anzeigenort';

  @override
  String get settings_advertLocationSubtitle =>
      'Ort in der Anzeige einbeziehen';

  @override
  String get settings_telemetryModeUpdated => 'Telemetriemodus aktualisiert';

  @override
  String get settings_actions => 'Aktionen';

  @override
  String get settings_sendAdvertisement => 'Sende Ankündigung';

  @override
  String get settings_sendAdvertisementSubtitle => 'Sende eine Ankündigung';

  @override
  String get settings_advertisementSent => 'Ankündigung gesendet';

  @override
  String get settings_syncTime => 'Zeitsynchronisierung';

  @override
  String get settings_syncTimeSubtitle =>
      'Stelle die Gerätezeit auf die Uhrzeit des Telefons ein';

  @override
  String get settings_timeSynchronized => 'Zeit synchronisiert';

  @override
  String get settings_refreshContacts => 'Kontakte aktualisieren';

  @override
  String get settings_refreshContactsSubtitle =>
      'Kontakt-Liste vom Gerät neu laden';

  @override
  String get settings_rebootDevice => 'Gerät neu starten';

  @override
  String get settings_rebootDeviceSubtitle => 'MeshCore-Gerät neu starten';

  @override
  String get settings_rebootDeviceConfirm =>
      'Sind Sie sicher, dass Sie das Gerät neu starten möchten? Sie werden getrennt.';

  @override
  String get settings_debug => 'Fehlerbehebung';

  @override
  String get settings_bleDebugLog => 'BLE-Debug-Protokoll';

  @override
  String get settings_bleDebugLogSubtitle =>
      'BLE-Befehle, Antworten und Rohdaten';

  @override
  String get settings_appDebugLog => 'App-Debug-Protokoll';

  @override
  String get settings_appDebugLogSubtitle => 'Anwendung Debug-Nachrichten';

  @override
  String get settings_exportDatabase => 'Nachrichtendatenbank exportieren';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Eine Kopie aller Chats und Kontakte zur Fehlersuche. Privat aufbewahren.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Datenbank gespeichert unter: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Export fehlgeschlagen: $error';
  }

  @override
  String get settings_about => 'Über';

  @override
  String get remoteBench_pill => 'Remote bench';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'MeshTrax Source Projekt 2026';

  @override
  String get settings_aboutDescription =>
      'Ein Open-Source-Flutter-Client für MeshCore LoRa-Meshnetzwerkgeräte.';

  @override
  String get settings_reportBug => 'Fehler melden';

  @override
  String get settings_reportBugSubtitle =>
      'Öffnet einen Fehlerbericht auf GitHub';

  @override
  String get settings_infoName => 'Name';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Akku';

  @override
  String get settings_infoPublicKey => 'Öffentlicher Schlüssel';

  @override
  String get settings_infoContactsCount => 'Anzahl Kontakte';

  @override
  String get settings_infoChannelCount => 'Anzahl Kanäle';

  @override
  String get settings_presets => 'Voreinstellungen';

  @override
  String get settings_presetSaveAs => 'Als Voreinstellung speichern';

  @override
  String get settings_presetName => 'Name';

  @override
  String get settings_presetNameTaken => 'Eine Voreinstellung heißt schon so';

  @override
  String get settings_presetDelete => 'Voreinstellung löschen';

  @override
  String get settings_frequency => 'Frequenz (MHz)';

  @override
  String get settings_frequencyHelper => '300,00 - 2.500,00';

  @override
  String get settings_frequencyInvalid => 'Ungültige Frequenz (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Bandbreite';

  @override
  String get settings_spreadingFactor => 'Verteilungsfaktor';

  @override
  String get settings_codingRate => 'Kodierungsrate';

  @override
  String get settings_txPower => 'TX-Leistung (dBm)';

  @override
  String get settings_txPowerInvalid => 'Ungültige TX-Leistung';

  @override
  String get settings_clientRepeat => 'Wiederholung, ohne Stromanschluss';

  @override
  String get settings_clientRepeatSubtitle =>
      'Ermöglichen Sie diesem Gerät, Mesh-Pakete für andere zu wiederholen.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Die Kommunikation ohne Stromversorgung erfordert Frequenzen von 433, 869 oder 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Fehler: $message';
  }

  @override
  String get appSettings_title => 'App-Einstellungen';

  @override
  String get appSettings_appearance => 'Aussehen';

  @override
  String get appSettings_theme => 'Theme';

  @override
  String get appSettings_themeSystem => 'Systemstandard';

  @override
  String get appSettings_themeLight => 'Hell';

  @override
  String get appSettings_themeDark => 'Dunkel';

  @override
  String get appSettings_language => 'Sprache';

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
  String get appSettings_languageRu => 'Russisch';

  @override
  String get appSettings_languageUk => 'Ukrainisch';

  @override
  String get appSettings_enableMessageTracing =>
      'Nachrichtenverfolgung aktivieren';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Detaillierte Routing- und Timing-Metadaten für Nachrichten anzeigen';

  @override
  String get appSettings_senderNameColors => 'Farbige Absendernamen';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Gibt jedem Absender in Kanälen eine eigene Namensfarbe. Aus verwendet für alle die Designfarbe.';

  @override
  String get appSettings_mutedCount =>
      'Ungelesen-Zähler bei stummgeschalteten Chats';

  @override
  String get colorName_red => 'Rot';

  @override
  String get colorName_grey => 'Grau';

  @override
  String get colorName_blue => 'Blau';

  @override
  String get colorName_teal => 'Blaugrün';

  @override
  String get colorName_green => 'Grün';

  @override
  String get colorName_amber => 'Bernstein';

  @override
  String get colorName_orange => 'Orange';

  @override
  String get colorName_pink => 'Rosa';

  @override
  String get colorName_purple => 'Lila';

  @override
  String get colorName_indigo => 'Indigo';

  @override
  String get colorName_brown => 'Braun';

  @override
  String get appSettings_showTextFormatting => 'Textformatierung anzeigen';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown in Nachrichten: **fett**, *kursiv*, ||Spoiler||, Überschriften, Listen und Links. Andere MeshCore-Apps zeigen die Rohzeichen.';

  @override
  String get appSettings_notifications => 'Benachrichtigungen';

  @override
  String get appSettings_enableNotifications => 'Benachrichtigungen aktivieren';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Erhalte Benachrichtigungen für Nachrichten und Ankündigungen';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Erlaubnis zur Benachrichtigung verweigert';

  @override
  String get appSettings_notificationsEnabled => 'Benachrichtigungen aktiviert';

  @override
  String get appSettings_notificationsDisabled =>
      'Benachrichtigungen deaktiviert';

  @override
  String get appSettings_messageNotifications =>
      'Direktnachrichten Benachrichtigungen';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Zeige Benachrichtigung beim Empfang neuer Direktnachrichten';

  @override
  String get appSettings_channelMessageNotifications =>
      'Kanalnachrichten Benachrichtigungen';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Zeige Benachrichtigung beim Empfangen von Kanalnachrichten';

  @override
  String get appSettings_advertisementNotifications =>
      'Ankündigungsbenachrichtigungen';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Zeige Benachrichtigung, wenn neue Knoten entdeckt werden.';

  @override
  String get appSettings_messaging => 'Nachrichten';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Max. Versuche für Direktnachrichten';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Sendeversuche, bevor eine Direktnachricht oder ein Raumbeitrag als fehlgeschlagen gilt. Bekannte Routen bekommen die ersten Versuche; der Rest wird geflutet.';

  @override
  String get appSettings_messageWaitLimit => 'Auf einen Repeater warten';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Wie lange eine Direktnachricht auf einen Repeater wartet, der Ihr Funkgerät hört, bevor sie fehlschlägt.';

  @override
  String appSettings_waitMinutes(int count) {
    return '$count Min.';
  }

  @override
  String appSettings_waitHours(int count) {
    return '$count Std.';
  }

  @override
  String get appSettings_maxChannelMessageRetries =>
      'Max. Wiederholungen für Kanalnachrichten';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Sendet so oft erneut, bis mindestens eine Wiederholung zu hören ist';

  @override
  String get appSettings_heardCheck => 'Sendungen bei Beobachtern prüfen';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Vor dem erneuten Senden einer Kanalnachricht einen Beobachter-Server fragen, ob sie gehört wurde';

  @override
  String get appSettings_heardServer => 'Beobachter-Server';

  @override
  String get appSettings_heardServerNotSet => 'Nicht festgelegt';

  @override
  String get appSettings_heardServerAbout =>
      'Beobachter sind Funkgeräte, die einem Server melden, was sie hören. MeshTrax schickt diesem Server einen Fingerabdruck jeder Kanalnachricht, die Sie senden, nie ihren Text. Der Server sieht Ihre Internetadresse und wann Sie gesendet haben.';

  @override
  String get appSettings_heardServerOther => 'Andere Adresse';

  @override
  String get appSettings_heardServerAddress => 'Serveradresse';

  @override
  String get appSettings_heardServerChecking => 'Server wird geprüft…';

  @override
  String get appSettings_heardServerNoAnswer =>
      'Keine Antwort von dieser Adresse';

  @override
  String get appSettings_heardServerSaveAnyway => 'Trotzdem speichern';

  @override
  String get appSettings_heardServerAnswered => 'Der Server hat geantwortet';

  @override
  String get appSettings_heardServerMovedTitle => 'Beobachter-Server geändert';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Der Beobachter-Server für Nordkalifornien ist nach $server umgezogen. MeshTrax prüft Ihre Sendungen jetzt dort. Sonst ändert sich nichts.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Von $count Beobachtern gehört',
      one: 'Von 1 Beobachter gehört',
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
      other: 'über $count Repeater',
      one: 'über 1 Repeater',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Akku';

  @override
  String get appSettings_batteryChemistry => 'Batteriechemie';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Konfiguriert pro Gerät ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Verbinde ein Gerät, um zu wählen';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0–4,2 V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6–3,65 V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0–4,2V)';

  @override
  String get appSettings_mapDisplay => 'Kartendarstellung';

  @override
  String get appSettings_showRepeaters => 'Zeige Repeater';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Zeige Repeater-Knoten auf der Karte an';

  @override
  String get appSettings_showChatNodes => 'Zeige Chat-Knoten';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Chat-Knoten auf der Karte anzeigen';

  @override
  String get appSettings_showOtherNodes => 'Zeige andere Knoten';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Andere Knotentypen auf der Karte anzeigen';

  @override
  String get appSettings_timeFilter => 'Zeitfilter';

  @override
  String get appSettings_timeFilterShowAll => 'Alle Knoten anzeigen';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Zeige Knoten der letzten $hours Stunden an';
  }

  @override
  String get appSettings_mapTimeFilter => 'Karten Zeitfilter';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Zeige Knoten, die innerhalb von:';

  @override
  String get appSettings_allTime => 'Ganzer Zeitverlauf';

  @override
  String get appSettings_lastHour => 'Letzte Stunde';

  @override
  String get appSettings_last6Hours => 'Letzte 6 Stunden';

  @override
  String get appSettings_last24Hours => 'Letzte 24 Stunden';

  @override
  String get appSettings_lastWeek => 'Letzte Woche';

  @override
  String get appSettings_unitsTitle => 'Einheiten';

  @override
  String get appSettings_unitsMetric => 'Metrisch (m/km)';

  @override
  String get appSettings_unitsImperial => 'Imperial (ft/mi)';

  @override
  String get appSettings_debugCard => 'Fehlerbehebung';

  @override
  String get appSettings_appDebugLogging => 'App-Debug-Protokollierung';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Protokolliere App-Debug-Nachrichten zur Fehlerbehebung';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'App-Debug-Protokollierung aktiviert';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'App-Debug-Protokollierung deaktiviert';

  @override
  String get appSettings_incrementalContactSync =>
      'Inkrementeller Kontaktabgleich';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Beim Neuverbinden nur die seit dem letzten Mal geänderten Kontakte vom Funkgerät abfragen';

  @override
  String get contacts_title => 'Kontakte';

  @override
  String get contacts_noContacts => 'Noch keine Kontakte vorhanden.';

  @override
  String get contacts_shareMyQrCode => 'Meinen QR-Code teilen';

  @override
  String get contacts_shareQrCodeDesc =>
      'Andere scannen lassen, um Sie als Kontakt hinzuzufügen';

  @override
  String get contacts_contactsWillAppear =>
      'Kontakte werden angezeigt, wenn Geräte eine Ankündigung machen.';

  @override
  String get contacts_unread => 'Ungelesen';

  @override
  String get contacts_searchContactsNoNumber => 'Kontakte suchen...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Suche Kontakte...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Suche $number$str Favoriten...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Suche $number$str Benutzer...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Suche $number$str Repeater...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Suche $number$str Raumserver...';
  }

  @override
  String get contacts_noUnreadContacts => 'Keine ungesehene Kontakte';

  @override
  String get contacts_noContactsFound =>
      'Keine Kontakte oder Gruppen gefunden.';

  @override
  String get contacts_deleteContact => 'Lösche den Kontakt';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Möchten Sie $contactName wirklich löschen?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Kontakt $contactName gelöscht.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return '$contactName konnte nicht gelöscht werden.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Keine Kontakte entsprechen dem Filter.';

  @override
  String contacts_removeConfirm(String contactName) {
    return '$contactName aus den Kontakten entfernen?';
  }

  @override
  String get contacts_manageRepeater => 'Repeater verwalten';

  @override
  String get contacts_manageRoom => 'Raum-Server verwalten';

  @override
  String get contacts_roomLogin => 'Raum-Login';

  @override
  String get contacts_openChat => 'Öffne Chat';

  @override
  String get contacts_editGroup => 'Gruppe bearbeiten';

  @override
  String get contacts_deleteGroup => 'Löschen Gruppe';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Löschen von \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'Neue Gruppe';

  @override
  String get contacts_groupName => 'Gruppenname';

  @override
  String get contacts_groupNameRequired => 'Der Gruppennamen ist erforderlich.';

  @override
  String get contacts_groupNameReserved => 'Dieser Gruppenname ist reserviert';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Die Gruppe \"$name\" existiert bereits.';
  }

  @override
  String get contacts_filterContacts => 'Filtert Kontakte...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Keine Kontakte passen zu Ihrem Filter';

  @override
  String get contacts_noMembers => 'Keine Mitglieder';

  @override
  String get contacts_lastSeenNow => 'kürzlich';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes Min.';
  }

  @override
  String get contacts_lastSeenHourAgo => '~ 1 Std.';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours Std.';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1 Tag';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days Tage';
  }

  @override
  String get contact_info => 'Kontaktinformationen';

  @override
  String get contact_settings => 'Kontakteinstellungen';

  @override
  String get contact_telemetry => 'Telemetrie';

  @override
  String radioAsk_title(String name) {
    return 'Funkgerät von $name fragen';
  }

  @override
  String get radioAsk_menuSubtitle => 'Geht auch bei ausgeschaltetem Handy';

  @override
  String get radioAsk_waiting => 'Wartet auf eine andere Anfrage';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Fragt… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Prüft erneut… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Prüft erneut um $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Funkgerät von $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Keine GPS-Position';

  @override
  String get radioAsk_noFix => 'Vielleicht veraltet: kein GPS-Fix';

  @override
  String get radioAsk_unchanged =>
      'Vielleicht veraltet: keine Änderung in 1 Min.';

  @override
  String get radioAsk_notChecked => 'Zweite Anfrage fehlgeschlagen';

  @override
  String get radioAsk_noAnswer => 'Keine Antwort';

  @override
  String get radioAsk_showOnMap => 'Auf der Karte zeigen';

  @override
  String get radioAsk_askAgain => 'Erneut fragen';

  @override
  String get radioAsk_trackAsked =>
      'Außerdem wurde ihr Handy nach ihrer Spur gefragt; sie erscheint auf der Karte.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Funkgerät von $name · $time';
  }

  @override
  String get contact_nickname => 'Spitzname';

  @override
  String get contact_fullName => 'Vollständiger Name';

  @override
  String get contact_note => 'Notiz';

  @override
  String get contact_nameAndNoteHint =>
      'Bleibt auf diesem Gerät und in Funkgerät-Sicherungen. Wird nie gesendet.';

  @override
  String get contact_lastSeen => 'Zuletzt gesehen';

  @override
  String get contact_clearChat => 'Chat löschen';

  @override
  String get contact_teleBase => 'Telemetriebasis';

  @override
  String get contact_teleBaseSubtitle =>
      'Erlauben des Freigebens des Batteriestands und der grundlegenden Telemetrie';

  @override
  String get contact_teleLoc => 'Telemetrieort';

  @override
  String get contact_teleLocSubtitle => 'Teilen von Standortdaten zulassen';

  @override
  String get contact_teleEnv => 'Telemetrieumgebung';

  @override
  String get contact_teleEnvSubtitle =>
      'Teilen von Umgebungsensordaten zulassen';

  @override
  String get contacts_publicKey => 'Öffentlicher Schlüssel';

  @override
  String get channels_title => 'Kanäle';

  @override
  String get channels_noChannelsConfigured => 'Keine Kanäle konfiguriert';

  @override
  String get channels_addPublicChannel => 'Öffentlichen Kanal hinzufügen';

  @override
  String get channels_searchChannels => 'Suche Kanäle...';

  @override
  String get channels_noChannelsFound => 'Keine Kanäle gefunden';

  @override
  String channels_channelIndex(int index) {
    return 'Kanal $index';
  }

  @override
  String get channels_hashtagChannel => 'Hashtag-Kanal';

  @override
  String get channels_public => 'Öffentlich';

  @override
  String get channels_private => 'Privat';

  @override
  String get channels_publicChannel => 'Öffentlicher Kanal';

  @override
  String get channels_privateChannel => 'Privater Kanal';

  @override
  String get channels_editChannel => 'Kanal bearbeiten';

  @override
  String get channels_shareChannel => 'Kanal teilen';

  @override
  String get channels_shareChannelInstructions =>
      'QR-Code scannen, um den Kanal hinzuzufügen.';

  @override
  String get channels_secretKey => 'Geheimer Schlüssel';

  @override
  String get channels_meshcoreUri => 'MeshCore-URI';

  @override
  String get channels_shareChannelWarning =>
      'Achtung: Jeder, der diesen QR-Code scannt, erhält Zugriff auf diesen Kanal.';

  @override
  String get channels_muteChannel => 'Kanal stummschalten';

  @override
  String get channels_unmuteChannel => 'Kanal Stummschaltung aufheben';

  @override
  String get channels_deleteChannel => 'Lösche den Kanal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return '\"$name\" mit allen Nachrichten löschen? Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Kanal $name konnte nicht gelöscht werden';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Kanal \"$name\" gelöscht';
  }

  @override
  String get channels_addChannel => 'Kanal hinzufügen';

  @override
  String get channels_channelIndexLabel => 'Kanalindex';

  @override
  String get channels_channelName => 'Kanalname';

  @override
  String get channels_usePublicChannel => 'Verwende öffentlichen Kanal';

  @override
  String get channels_standardPublicPsk => 'Öffentliche Standard PSK';

  @override
  String get channels_generateRandomPsk => 'Zufällige PSK generieren';

  @override
  String get channels_addChannelConfirmation =>
      'Möchten Sie den folgenden Kanal hinzufügen?';

  @override
  String get channels_noAvailableChannelSlots => 'Keine freien Kanalplätze.';

  @override
  String get appSettings_mentionNotifications =>
      'Benachrichtigungen bei Erwähnung';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Wenn jemand Sie erwähnt oder Ihnen antwortet — auch in stummgeschalteten Kanälen';

  @override
  String notification_mentionIn(String channelName) {
    return 'Erwähnung in $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Kanal \"$name\" hinzugefügt';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Bearbeiteter Kanal $index';
  }

  @override
  String get channels_smazCompression => 'SMAZ-Komprimierung';

  @override
  String channels_channelUpdated(String name) {
    return 'Kanal \"$name\" aktualisiert';
  }

  @override
  String get channels_sortBy => 'Sortiere nach';

  @override
  String get channels_sortManual => 'Manuell';

  @override
  String get channels_sortAZ => 'A bis Z';

  @override
  String get channels_sortLatestMessages => 'Letzte Nachrichten';

  @override
  String get channels_sortUnread => 'Ungelesen';

  @override
  String get channels_createPrivateChannel => 'Erstelle einen privaten Kanal';

  @override
  String get channels_createPrivateChannelDesc =>
      'Verschlüsselt mit einem geheimen Schlüssel.';

  @override
  String get channels_joinPublicChannel => 'Tritt dem öffentlichen Kanal bei';

  @override
  String get channels_joinPublicChannelDesc =>
      'Jeder kann diesem Kanal beitreten.';

  @override
  String get channels_scanQrCode => 'Scannen Sie einen QR-Code';

  @override
  String get channels_scanQrCodeComingSoon => 'Bald verfügbar';

  @override
  String get channels_keepCapitals => 'Großbuchstaben behalten';

  @override
  String get chat_noMessages => 'Noch keine Nachrichten.';

  @override
  String get chat_sendMessage => 'Nachricht senden';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Sende eine Nachricht an $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Eine Nachricht senden, um anzufangen.';

  @override
  String get chat_originalMessageNotFound => 'Originalmeldung nicht gefunden';

  @override
  String chat_replyingTo(String name) {
    return 'Antworten an $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Antwort an $name';
  }

  @override
  String get chat_location => 'Ort';

  @override
  String get common_copiedToClipboard => 'In die Zwischenablage kopiert';

  @override
  String get common_copyToClipboard => 'In die Zwischenablage kopieren';

  @override
  String get chat_typeMessage => 'Eine Nachricht eingeben...';

  @override
  String get chat_searchMessages => 'Nachrichten durchsuchen';

  @override
  String get chat_searchNoMatches => 'Keine Treffer';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Nachricht ist zu lang (max $maxBytes Bytes).';
  }

  @override
  String get chat_messageCopied => 'Nachricht kopiert';

  @override
  String get chat_copyPath => 'Pfad kopieren';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Sprünge',
      one: '1 Sprung',
    );
    return '$sender → mir, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pfad kopiert ($count Sprünge)',
      one: 'Pfad kopiert (1 Sprung)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Text auswählen';

  @override
  String get chat_messageDeleted => 'Nachricht gelöscht';

  @override
  String get chat_sendGif => 'GIF senden';

  @override
  String get chat_reply => 'Beantworten';

  @override
  String get chat_newMessages => 'NEUE NACHRICHTEN';

  @override
  String get chat_addReaction => 'Reaktion hinzufügen';

  @override
  String get chat_mention => 'Erwähnen';

  @override
  String get dmChannel_menuLabel => 'Direktnachricht';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'DM an $name senden';
  }

  @override
  String get dmChannel_pickerHint =>
      'Prüfen Sie den Schlüssel und wann der Kontakt zuletzt gesehen wurde — Namen sind nicht eindeutig.';

  @override
  String get dmChannel_warningTitle => 'Ist das wirklich die richtige Person?';

  @override
  String get dmChannel_warningBody =>
      'Namen in Kanälen sind selbst gewählt und können von jedem nachgeahmt werden. Prüfen Sie bei sensiblen Dingen zuerst auf anderem Weg den öffentlichen Schlüssel dieses Kontakts.';

  @override
  String get dmChannel_dontShowAgain => 'Nicht mehr anzeigen';

  @override
  String get batterySleep_title => 'MeshTrax aktiv halten';

  @override
  String get batterySleep_bodySamsung =>
      'Samsung-Handys versetzen Apps in den Ruhezustand, um Akku zu sparen – dadurch wird Ihr Funkgerät getrennt. Öffnen Sie Einstellungen → Apps → MeshTrax → Akku und wählen Sie Nicht eingeschränkt. Prüfen Sie außerdem Akku → Grenzen für Hintergrundnutzung und stellen Sie sicher, dass MeshTrax nicht unter Apps im Standby oder Apps im Tiefschlaf steht.';

  @override
  String get batterySleep_bodyGeneric =>
      'Ihr Handy kann MeshTrax im Hintergrund beenden, um Akku zu sparen – dadurch wird Ihr Funkgerät getrennt. Öffnen Sie die Akku-Einstellungen und stellen Sie MeshTrax auf Uneingeschränkt (oder Keine Einschränkungen). Auf manchen Handys müssen Sie außerdem Autostart für MeshTrax einschalten.';

  @override
  String get batterySleep_openSettings => 'Einstellungen öffnen';

  @override
  String get batterySleep_notNow => 'Nicht jetzt';

  @override
  String get batterySleep_settingsTile =>
      'MeshTrax im Hintergrund aktiv halten';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Verhindern, dass der Akkusparmodus MeshTrax in den Ruhezustand versetzt';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'DM an $name noch nicht möglich';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Sie haben den Schlüssel dieses Kontakts noch nicht, und zum Antworten braucht er Ihren — Schlüssel werden nur über Ankündigungen verteilt. „Meine Ankündigung senden“ sendet Ihre direkt von hier. „Im Kanal fragen“ schreibt eine Bitte ins Nachrichtenfeld, die Sie dann senden.';

  @override
  String get dmChannel_askInChannel => 'Im Kanal fragen';

  @override
  String get dmChannel_sendMyAdvert => 'Meine Ankündigung senden';

  @override
  String get dmChannel_askText =>
      'bitte eine Ankündigung senden, damit ich eine DM schicken kann';

  @override
  String get dmChannel_watching =>
      'Warte auf die Ankündigung — Sie werden hier gefragt, sobald sie eintrifft.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name ist jetzt erreichbar';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Zoomstufe';

  @override
  String get common_reset => 'Zurücksetzen';

  @override
  String get chat_reactionsTitle => 'Reaktionen';

  @override
  String get chat_reactionUnknownSender => 'Unbekannt';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender hat auf eine Nachricht reagiert, die nicht in diesem Chat ist';
  }

  @override
  String get chat_me => 'Ich';

  @override
  String get emojiCategorySmileys => 'Emoticons';

  @override
  String get emojiCategoryGestures => 'Gesten';

  @override
  String get emojiCategoryHearts => 'Herz';

  @override
  String get emojiCategoryObjects => 'Objekte';

  @override
  String get gifPicker_title => 'Wähle ein GIF';

  @override
  String get gifPicker_searchHint => 'Suche nach GIFs...';

  @override
  String get gifPicker_poweredBy => 'Bereitgestellt von GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Keine GIFs gefunden';

  @override
  String get gifPicker_failedLoad => 'GIF-Datei konnten nicht geladen werden.';

  @override
  String get gifPicker_failedSearch => 'Suche nach GIFs fehlgeschlagen';

  @override
  String get gifPicker_noInternet => 'Keine Internetverbindung';

  @override
  String get debugLog_appTitle => 'App-Debug-Protokoll';

  @override
  String get debugLog_bleTitle => 'BLE-Debug-Protokoll';

  @override
  String get debugLog_copyLog => 'Kopieren des Protokolls';

  @override
  String get debugLog_saveLog => 'Protokoll als Datei speichern';

  @override
  String get debugLog_saved => 'Protokoll gespeichert';

  @override
  String get debugLog_saveCancelled => 'Speichern abgebrochen';

  @override
  String get debugLog_filterAll => 'Alle';

  @override
  String get debugLog_filterWarnings => 'Warnungen';

  @override
  String get debugLog_filterErrors => 'Fehler';

  @override
  String get debugLog_clearLog => 'Protokoll löschen';

  @override
  String get debugLog_copied => 'Debug-Protokoll kopiert';

  @override
  String get debugLog_bleCopied => 'BLE-Protokoll kopiert';

  @override
  String get debugLog_noEntries => 'No Debug-Protokolle noch verfügbar';

  @override
  String get debugLog_enableInSettings =>
      'Aktivieren Sie das App-Debug-Logging in den Einstellungen';

  @override
  String get debugLog_frames => 'Rahmen';

  @override
  String get debugLog_rawLogRx => 'Roh-Log-RX';

  @override
  String get debugLog_noBleActivity => 'Bisher keine BLE-Aktivität';

  @override
  String debugFrame_length(int count) {
    return 'Rahmenlänge: $count Bytes';
  }

  @override
  String debugFrame_command(String value) {
    return 'Befehl: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Textnachrichten Frame:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Ziel-Public-Schlüssel: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Zeitstempel: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Flags: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Textart: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'CLI-Befehl';

  @override
  String get debugFrame_textTypePlain => 'Einfach';

  @override
  String debugFrame_text(String text) {
    return '- Text: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Hex-Dump:';

  @override
  String get chat_hopSingular => 'Sprung';

  @override
  String get chat_hopPlural => 'Sprünge';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sprünge',
      one: 'Sprung',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => 'Lege benutzerdefinierten Pfad fest';

  @override
  String get chat_fullPath => 'Vollständiger Pfad';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Die Pfaddetails sind noch nicht verfügbar. Versuchen Sie, eine Nachricht zu senden, um zu aktualisieren.';

  @override
  String get chat_type => 'Gebe ein';

  @override
  String get chat_path => 'Pfad';

  @override
  String get chat_publicKey => 'Öffentlicher Schlüssel';

  @override
  String get chat_compressOutgoingMessages =>
      'Komprimieren ausgehender Nachrichten';

  @override
  String get chat_floodForced => 'Geflutet (erzwungen)';

  @override
  String get chat_directForced => 'Direkt (erzwungen)';

  @override
  String chat_hopsForced(int count) {
    return '$count Sprünge (erzwungen)';
  }

  @override
  String get chat_floodAuto => 'Geflutet (automatisch)';

  @override
  String get chat_direct => 'Direkt';

  @override
  String get chat_poiShared => 'Geteilter POI';

  @override
  String chat_unread(int count) {
    return 'Ungelesen: $count';
  }

  @override
  String get chat_openLink => 'Link öffnen?';

  @override
  String get chat_openLinkConfirmation =>
      'Möchten Sie diesen Link in Ihrem Browser öffnen?';

  @override
  String get chat_open => 'Öffnen';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Link konnte nicht geöffnet werden: $url';
  }

  @override
  String get chat_invalidLink => 'Ungültiges Link-Format';

  @override
  String get map_noNodesWithLocation => 'Keine Knoten mit Standortdaten';

  @override
  String get map_nodesNeedGps =>
      'Nur Knoten, die GPS teilen, erscheinen auf der Karte';

  @override
  String map_nodesCount(int count) {
    return 'Knoten: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Pins: $count';
  }

  @override
  String get map_chat => 'Benutzer';

  @override
  String get map_repeater => 'Repeater';

  @override
  String get map_room => 'Raum';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Pin (Kontakt)';

  @override
  String get map_pinPrivate => 'Pin (Channel)';

  @override
  String get map_pinPublic => 'Pin (Public)';

  @override
  String get map_lastSeen => 'Letzte Sichtung';

  @override
  String get map_disconnectConfirm =>
      'Sind Sie sicher, dass Sie sich von diesem Gerät trennen möchten?';

  @override
  String get map_from => 'Von';

  @override
  String get map_source => 'Quelle';

  @override
  String get map_flags => 'Flags';

  @override
  String get map_shareMarkerHere => 'Teilen Sie den Marker hier.';

  @override
  String get map_lastKnown => 'Zuletzt bekannt';

  @override
  String map_lastKnownAt(String time) {
    return 'Zuletzt bekannt · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Start: Ihr zuletzt bekannter Standort, möglicherweise veraltet';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Start: Ihr zuletzt bekannter Standort ($time), möglicherweise veraltet';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Start: wo Sie um $time waren';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Beginnt $distance von Ihrem Startpunkt entfernt, abseits aller kartierten Wege';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax kennt keine Sperrungen, Ausspülungen oder Straßen, die Allrad brauchen. Prüfen Sie vor dem Aufbruch die aktuelle Lage.';

  @override
  String route_dataDate(String date) {
    return 'Kartendaten vom $date';
  }

  @override
  String get gps_lastKnown =>
      'Ihr zuletzt bekannter Standort, möglicherweise veraltet';

  @override
  String gps_lastKnownAt(String time) {
    return 'Ihr zuletzt bekannter Standort ($time), möglicherweise veraltet';
  }

  @override
  String get map_setAsMyLocation => 'Als meine aktuelle Position festlegen';

  @override
  String get map_pinLabel => 'Pin Name';

  @override
  String get map_label => 'Label';

  @override
  String get map_pointOfInterest => 'Punkt von Interesse';

  @override
  String get map_sendToContact => 'Senden an Kontakt';

  @override
  String get map_sendToChannel => 'Senden an Kanal';

  @override
  String get map_noChannelsAvailable => 'Keine Kanäle verfügbar';

  @override
  String get map_publicLocationShare => 'Öffentliche Standortfreigabe';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Einen Ort in $channelLabel teilen? Er ist öffentlich: Jeder kann ihn sehen.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Verbinde ein Gerät, um Marker zu teilen';

  @override
  String get map_filterNodes => 'Knotenfilter';

  @override
  String get map_chatNodes => 'Chat-Knoten';

  @override
  String get map_repeaters => 'Repeater';

  @override
  String get map_otherNodes => 'Andere Knoten';

  @override
  String get map_showOverlaps => 'Überlappungen der Repeater-Taste';

  @override
  String get map_keyPrefix => 'Schlüsselpräfix';

  @override
  String get map_filterByKeyPrefix => 'Filter nach Schlüsselpräfix';

  @override
  String get map_publicKeyPrefix => 'Schlüsselpräfix';

  @override
  String get map_showDiscoveryContacts => 'Entdeckungs-Kontakte anzeigen';

  @override
  String get map_guessedLocation => 'Geschätzter Ort';

  @override
  String get map_whichOne => 'Welcher?';

  @override
  String get map_lastSeenTime => 'Letzte Sichtung';

  @override
  String get map_timeFilterPins =>
      'Pins älter als „Letzte Sichtung“ ausblenden';

  @override
  String get map_sharedPin => 'Gemeinsames Passwort';

  @override
  String get map_joinRoom => 'Beitreten Sie dem Raum';

  @override
  String get map_manageRepeater => 'Repeater verwalten';

  @override
  String get map_tapToAdd =>
      'Tippen Sie auf Knoten, um sie zum Pfad hinzuzufügen.';

  @override
  String get map_runTrace => 'Pfadverlauf ausführen';

  @override
  String get map_runTraceWithReturnPath =>
      'Auf dem gleichen Pfad zurückkehren.';

  @override
  String get map_removeLast => 'Letztes Entfernen';

  @override
  String get map_pathTraceCancelled => 'Pfadverfolgung abgebrochen.';

  @override
  String get time_justNow => 'Gerade eben';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes Minuten her';
  }

  @override
  String time_hoursAgo(int hours) {
    return '$hours Stunden her';
  }

  @override
  String time_daysAgo(int days) {
    return '$days Tage/Tage zuvor';
  }

  @override
  String get time_hour => 'Stunde';

  @override
  String get time_hours => 'Stunden';

  @override
  String get time_day => 'Tag';

  @override
  String get time_days => 'Tage';

  @override
  String get time_week => 'Woche';

  @override
  String get time_weeks => 'Wochen';

  @override
  String get time_month => 'Monat';

  @override
  String get time_months => 'Monate';

  @override
  String get time_minutes => 'Minuten';

  @override
  String get time_allTime => 'Ganzer Zeitraum';

  @override
  String get dialog_disconnect => 'Trennen';

  @override
  String get dialog_disconnectConfirm =>
      'Sind Sie sicher, dass Sie sich von diesem Gerät trennen möchten?';

  @override
  String get login_repeaterLogin => 'Beim Repeater anmelden';

  @override
  String get login_roomLogin => 'Raum-Login';

  @override
  String get login_password => 'Passwort';

  @override
  String get login_enterPassword => 'Passwort eingeben';

  @override
  String get login_savePassword => 'Passwort speichern';

  @override
  String get login_autoLogin => 'Automatisch anmelden';

  @override
  String get login_autoLoggingIn => 'Anmeldung mit dem gespeicherten Passwort…';

  @override
  String get login_cancelAutoLogin => 'Automatische Anmeldung abbrechen';

  @override
  String get login_savePasswordSubtitle =>
      'Das Passwort wird auf diesem Gerät sicher gespeichert.';

  @override
  String get login_repeaterDescription =>
      'Geben Sie das Repeater-Passwort ein, um auf Einstellungen und Status zuzugreifen.';

  @override
  String get login_roomDescription =>
      'Geben Sie das Raumkennwort ein, um auf die Einstellungen und den Status zuzugreifen.';

  @override
  String get login_login => 'Anmelden';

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
    return 'Versuche $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Anmeldung… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Angemeldet';

  @override
  String get repeater_noAnswer => 'Keine Antwort';

  @override
  String login_failed(String error) {
    return 'Anmeldung fehlgeschlagen: $error';
  }

  @override
  String get login_failedMessage =>
      'Anmeldung fehlgeschlagen. Entweder ist das Passwort falsch oder der Repeater ist nicht erreichbar.';

  @override
  String get common_reload => 'Neu laden';

  @override
  String get common_clear => 'Löschen';

  @override
  String get path_hexPrefixInstructions =>
      'Gebe für jeden Zwischen-Hop das 2-stellige Hex-Präfix ein, getrennt durch Kommas.';

  @override
  String get path_hexPrefixExample =>
      'Beispiel: A1,F2,3C (jeder Knoten verwendet den ersten Byte seines öffentlichen Schlüssels)';

  @override
  String get path_helperMaxHops =>
      'Max 64 Sprünge. Jede Präfixe ist 2 Hexadezimalzeichen (1 Byte)';

  @override
  String get repeater_management => 'Repeater-Verwaltung';

  @override
  String get room_management => 'Raum-Server-Verwaltung';

  @override
  String get repeater_guest => 'Informationen zu Repeatern';

  @override
  String get repeater_readOnly => 'Repeater-Informationen, schreibgeschützt';

  @override
  String get room_guest => 'Informationen zum Room Server';

  @override
  String get repeater_managementTools => 'Verwaltungs-Tools';

  @override
  String get repeater_guestTools => 'Gastwerkzeuge';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Status, Statistiken und Nachbarn anzeigen';

  @override
  String get repeater_telemetry => 'Telemetrie';

  @override
  String get repeater_telemetrySubtitle =>
      'Sensordaten und Systemwerte anzeigen';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Sende Befehle an den Repeater';

  @override
  String get repeater_neighbors => 'Nachbarn';

  @override
  String get repeater_neighborsSubtitle => 'Anzahl der Hop-Nachbarn anzeigen.';

  @override
  String get repeater_settings => 'Einstellungen';

  @override
  String get repeater_settingsSubtitle => 'Repeater-parameter konfigurieren';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Uhrzeit-Synchronisation nach dem Anmelden';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Automatisch \"Uhrzeit-Synchronisierung\" nach erfolgreicher Anmeldung senden.';

  @override
  String get repeater_statusTitle => 'Repeaterstatus';

  @override
  String get repeater_refresh => 'Aktualisieren';

  @override
  String get repeater_statusRequestTimeout =>
      'Statusanfrage durch Timeout fehlgeschlagen.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Fehler beim Laden des Status: $error';
  }

  @override
  String get repeater_systemInformation => 'Systeminformation';

  @override
  String get repeater_battery => 'Akku';

  @override
  String get repeater_clockAtLogin => 'Uhr (bei Anmeldung)';

  @override
  String get repeater_uptime => 'Verfügbarkeit';

  @override
  String get repeater_queueLength => 'Warteschlangenlänge';

  @override
  String get repeater_debugFlags => 'Fehlerbehebungsoptionen';

  @override
  String get repeater_radioStatistics => 'Funk-Statistik';

  @override
  String get repeater_lastRssi => 'Letzter RSSI';

  @override
  String get repeater_lastSnr => 'Letzter SNR';

  @override
  String get repeater_noiseFloor => 'Rauschpegel';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Paketstatistiken';

  @override
  String get repeater_sent => 'Gesendet';

  @override
  String get repeater_received => 'Empfangen';

  @override
  String get repeater_duplicates => 'Duplikate';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days Tage ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Gesamt: $total, Flut: $flood, Direkt: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Gesamt: $total, Flut: $flood, Direkt: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Flut: $flood, Direkt: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Gesamt: $total';
  }

  @override
  String get repeater_settingsTitle => 'Repeater Einstellungen';

  @override
  String get repeater_basicSettings => 'Grundlegende Einstellungen';

  @override
  String get repeater_repeaterName => 'Repeater Name';

  @override
  String get repeater_repeaterNameHelper => 'Anzeigename für diesen Repeater';

  @override
  String get repeater_ownerInfo => 'Besitzerangaben';

  @override
  String get repeater_ownerInfoHelper =>
      'Wer ihn betreibt und wie man ihn erreicht';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Benötigt Firmware 1.12 oder neuer';

  @override
  String get repeater_adminPassword => 'Admin-Passwort';

  @override
  String get repeater_adminPasswordHelper => 'Vollzugriffspasswort';

  @override
  String get repeater_guestPassword => 'Gast-Passwort';

  @override
  String get repeater_guestPasswordHelper =>
      'Schreibgeschütztes Zugriffspasswort';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Mitglieder melden sich mit diesem Passwort an und schreiben damit';

  @override
  String get repeater_radioSettings => 'Funk Einstellungen';

  @override
  String get repeater_frequencyMhz => 'Frequenz (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Bandbreite';

  @override
  String get repeater_spreadingFactor => 'Verteilungsfaktor';

  @override
  String get repeater_codingRate => 'Kodierungsrate';

  @override
  String get repeater_locationSettings => 'Standort Einstellungen';

  @override
  String get repeater_latitude => 'Breitengrad';

  @override
  String get repeater_latitudeHelper => 'Dezimalgrad (z.B. 37,7749)';

  @override
  String get repeater_longitude => 'Längengrad';

  @override
  String get repeater_longitudeHelper => 'Dezimalgrad (z.B. -122,4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Funktionen';

  @override
  String get repeater_packetForwarding => 'Paketweiterleitung';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Aktivieren Sie den Repeater, um Pakete weiterzuleiten.';

  @override
  String get repeater_guestAccess => 'Gastzugriff';

  @override
  String get repeater_guestAccessSubtitle =>
      'Gast-Zugriff mit beschränkten Rechten zulassen';

  @override
  String get repeater_privacyMode => 'Privatsphäreeinstellung';

  @override
  String get repeater_privacyModeSubtitle =>
      'Verstecken Sie Name/Ort in Ankündigungen';

  @override
  String get repeater_advertisementSettings => 'Ankündigungseinstellungen';

  @override
  String get repeater_localAdvertInterval =>
      'Intervall der lokalen Ankündigungen';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes Minuten';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Intervall der gefluteten Ankündigungen';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours Stunden';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Intervall der verschlüsselten Ankündigung';

  @override
  String get repeater_dangerZone => 'Gefahrenzone';

  @override
  String get repeater_rebootRepeater => 'Neustart Repeater';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Repeater-Gerät neu starten.';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Sind Sie sicher, dass Sie diesen Repeater neu starten möchten?';

  @override
  String get repeater_radioChangeTitle => 'Funkeinstellungen ändern?';

  @override
  String get repeater_radioChangeBody =>
      'Sie gelten, sobald der Repeater neu startet. Danach erreicht dieses Funkgerät ihn nur mit denselben Einstellungen.';

  @override
  String get repeater_regenerateIdentityKey =>
      'Schlüssel für die Identitätswiederherstellung';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Neuen öffentlichen/privaten Schlüsselpaar generieren';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Dies generiert eine neue Identität für den Repeater. Fortfahren?';

  @override
  String get repeater_eraseFileSystem => 'Dateisystem löschen';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formatiere die Repeater-Dateisystemdatei';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'WARNUNG: Dies löscht alle Daten auf dem Repeater. Dies kann nicht rückgängig gemacht werden!';

  @override
  String get repeater_eraseSerialOnly =>
      'Löschen ist nur über die serielle Konsole möglich.';

  @override
  String repeater_commandSent(String command) {
    return 'Befehl gesendet: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Fehler beim Senden des Befehls: $error';
  }

  @override
  String get repeater_confirm => 'Bestätigen';

  @override
  String get repeater_settingsSaved => 'Einstellungen erfolgreich gespeichert';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Fehler beim Speichern der Einstellungen: $error';
  }

  @override
  String get repeater_refreshBasicSettings =>
      'Grundlegende Einstellungen aktualisieren';

  @override
  String get repeater_refreshRadioSettings =>
      'Radio-Einstellungen aktualisieren';

  @override
  String get repeater_refreshTxPower => 'Sendeleistung aktualisieren';

  @override
  String get repeater_refreshLocationSettings =>
      'Aktualisieren Sie die Standort Einstellungen';

  @override
  String get repeater_refreshPacketForwarding =>
      'Aktualisieren Paketweiterleitung';

  @override
  String get repeater_refreshGuestAccess => 'Aktualisieren Sie den Gastzugriff';

  @override
  String get repeater_refreshPrivacyMode =>
      'Wiederherstellen des Datenschutzzustands';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Aktualisieren Sie die Ankündigungseinstellungen';

  @override
  String repeater_refreshed(String label) {
    return '$label wurde aktualisiert';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Fehler beim Aktualisieren von $label';
  }

  @override
  String get repeater_cliTitle => 'Repeater CLI';

  @override
  String get repeater_debugNextCommand => 'Fehlersuche des nächsten Befehls';

  @override
  String get repeater_commandHelp => 'Hilfe';

  @override
  String get repeater_clearHistory => 'Löschen der Historie';

  @override
  String get repeater_noCommandsSent => 'Noch keine Befehle gesendet.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Geben Sie unten einen Befehl ein oder verwenden Sie die Schnellbefehle';

  @override
  String get repeater_enterCommandHint => 'Geben Sie den Befehl ein...';

  @override
  String get repeater_previousCommand => 'Vorhergehende Aktion';

  @override
  String get repeater_nextCommand => 'Nächste Aktion';

  @override
  String get repeater_enterCommandFirst => 'Geben Sie zuerst einen Befehl ein';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI-Befehlsfenster';

  @override
  String repeater_cliCommandError(String error) {
    return 'Fehler: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Name erhalten';

  @override
  String get repeater_cliQuickGetRadio => 'Radio empfangen';

  @override
  String get repeater_cliQuickGetTx => 'Erhalte TX';

  @override
  String get repeater_cliQuickNeighbors => 'Nachbarn';

  @override
  String get repeater_cliQuickVersion => 'Version';

  @override
  String get repeater_cliQuickAdvertise => 'Ankündigungen';

  @override
  String get repeater_cliQuickClock => 'Uhr';

  @override
  String get repeater_cliQuickClockSync => 'Uhr Synchronisieren';

  @override
  String get repeater_cliQuickDiscovery => 'Entdecke Nachbarn';

  @override
  String get repeater_cliQuickRepeatOn => 'Weiterleiten an';

  @override
  String get repeater_cliQuickRepeatOff => 'Weiterleiten aus';

  @override
  String get repeater_cliHelpAdvert => 'Sendet eine Ankündigung';

  @override
  String get repeater_cliHelpReboot =>
      'Startet das Gerät neu. (Beachten Sie, dass es möglicherweise zu einer \'Timeout\'-Situation kommt, was normal ist.)';

  @override
  String get repeater_cliHelpClock =>
      'Zeigt die aktuelle Uhrzeit pro Gerät an.';

  @override
  String get repeater_cliHelpPassword =>
      'Legt ein neues Administrator-Passwort für das Gerät fest.';

  @override
  String get repeater_cliHelpVersion =>
      'Zeigt die Geräteversion und das Datum des Firmware-Builds an.';

  @override
  String get repeater_cliHelpClearStats =>
      'Setzt verschiedene Statistikberechnungen auf Null zurück.';

  @override
  String get repeater_cliHelpSetAf => 'Legt den Luftzeitfaktor fest.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Aktiviert oder deaktiviert die Repeater-Rolle für diesen Knoten.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Raumspeicher) Wenn \'an\', dann wird die Anmeldung mit einem leeren Passwort erlaubt sein, aber es kann nicht in den Raum gesendet werden. (nur lesen möglich).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Legt die maximale Anzahl an Hops für Pakete der eingehenden Flut (wenn >= max, wird das Paket nicht weitergeleitet)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Legt den Interferenzeniveau (in dB) fest. Der Standardwert ist 14. Auf 0 setzen, um die Erkennung von Kanalinterferenzen zu deaktivieren.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Legt das Intervall für das Zurücksetzen des Auto Gain Controllers fest. Auf 0 setzen, um die Funktion zu deaktivieren.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Aktiviert oder deaktiviert die Funktion \'Doppel-ACKs\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Legt das Timer-Intervall in Minuten fest, um ein lokales (ohne-Weiterleitung) Ankündigungspaket zu senden. Auf 0 setzen, um die Funktion zu deaktivieren.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Legt das Timer-Intervall in Stunden für den Versand eines Flut-Ankündigungspacket fest. Auf 0 setzen, um es zu deaktivieren.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Legt/aktualisiert das Gastpasswort fest. (für Repeater können Gast-Logins die \"Get Stats\"-Anfrage senden)';

  @override
  String get repeater_cliHelpSetName => 'Legt den Anzeigenamen fest.';

  @override
  String get repeater_cliHelpSetLat =>
      'Legt die Breitengrad der Ankündigung fest. (dezimale Grad)';

  @override
  String get repeater_cliHelpSetLon =>
      'Legt die Längengrade der Ankündigung fest. (dezimale Grad)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Legt komplett neue Radio-Parameter fest und speichert diese als Präferenzen. Benötigt einen \"Reboot\"-Befehl, um sie anzuwenden.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Fügt eine leichte Verzögerung bei empfangenen Paketen hinzu, basierend auf Signalstärke/Punktzahl. Auf 0 setzen, um die Funktion zu deaktivieren.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Legt einen Faktor fest, der mit der Zeit bei voller Zuluft für ein Flood-Mode-Paket und mit einem zufälligen Slot-System multipliziert wird, um dessen Weiterleitung zu verzögern (um Kollisionen zu vermeiden).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Ähnlich wie txdelay, aber zum Anwenden einer zufälligen Verzögerung bei der Weiterleitung von Direktmodus-Paketen.';

  @override
  String get repeater_cliHelpSetBridgeEnabled =>
      'Brücke aktivieren/deaktivieren.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Setze Verzögerung vor erneuter Übertragung von Paketen.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Wählen Sie, ob über die Brücke empfangene oder gesendete Pakete erneut übertragen soll.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Setze die serielle Link-Baudrate für RS232-Brücken.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Richte das Brückenpassword ein.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Legt einen benutzerdefinierten Faktor zur Anpassung der gemeldeten Batteriewirkspannung fest (nur auf ausgewählten Boards unterstützt).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Legt vorübergehende Funkparameter für die angegebene Anzahl von Minuten fest und kehrt anschließend zu den ursprünglichen Funkparametern zurück (wird nicht in den Einstellungen gespeichert).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Ändert die ACL. Entfernt das passende Eintragen (durch Pubkey-Präfix), wenn \"permissions\" auf 0 steht. Fügt ein neues Eintragen hinzu, wenn die Pubkey-Hex-Länge vollständig ist und nicht bereits in der ACL vorhanden ist. Aktualisiert das Eintragen anhand des übereinstimmenden Pubkey-Präfix. Berechtigungsbits variieren je nach Firmware-Rolle, aber die unteren 2 Bits sind: 0 (Gast), 1 (Nur Lesen), 2 (Lesen/Schreiben), 3 (Admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Ruft Brückentyp: none, rs232, espnow ab.';

  @override
  String get repeater_cliHelpLogStart =>
      'Beginnt die Paketprotokollierung in das Dateisystem.';

  @override
  String get repeater_cliHelpLogStop =>
      'Stoppt das Paketprotokollieren in das Dateisystem.';

  @override
  String get repeater_cliHelpLogErase =>
      'Löscht die Paketprotokolle aus dem Dateisystem.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Zeigt eine Liste anderer Repeater-Knoten an, die über Zero-Hop-Ankündigung gehört wurden. Jede Zeile ist id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Entfernt das erste übereinstimmende Element (über Pubkey-Präfix (hex)) aus der Liste der Nachbarn.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'Hinweis: Dies ist ein spezieller Mehrbefehl-Aufruf. Jeder nachfolgende Befehl ist ein Regionsname (eingerückt mit Leerzeichen zur Angabe der übergeordneten Hierarchie, mit mindestens einem Leerzeichen). Beendet durch das Senden einer Leerzeile.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Sucht die Region mit dem gegebenen Namenspräfix (oder \"\\\" für den globalen Scope) und antwortet mit \"-> region-name (parent-name) \'F\'\".';

  @override
  String get repeater_cliHelpRegionPut =>
      'Fügt eine Region-Definition mit dem angegebenen Namen hinzu oder aktualisiert diese.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Löscht eine Regiondefinition mit dem angegebenen Namen. (muss genau übereinstimmen und keine Kindregionen haben)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Legt die \'Flut\'-Berechtigung für die angegebene Region fest. (\'\' für den globalen/legacy-Bereich)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Entfernt die \"F\"lood-Berechtigung für die angegebene Region. (ANMERKUNG: in dieser Phase wird nicht empfohlen, dies auf dem globalen/legacy-Bereich zu verwenden!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Antwortet mit der aktuellen \'Home\'-Region. (Hinweis wurde bisher nirgendwo angewendet, für zukünftige Zwecke reserviert)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Legt die \'Home\'-Region fest.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Speichert die Regionenliste/Karte in den Speicher.';

  @override
  String get repeater_cliHelpGps =>
      'Zeigt GPS-Status an. Wenn GPS deaktiviert ist, antwortet es nur mit \"aus\", wenn es eingeschaltet ist, antwortet es mit \"an\", \"Status\", \"Fix\" und Satellitenanzahl.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Schaltet die GPS-Leistung ein/aus.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Synchronisiert die Knotenzeit mit der GPS-Uhr.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Setze die Position des Knotens auf GPS-Koordinaten und speichere die Präferenzen.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Gibt Konfiguration für die Standortanzeige des Knotens:\n- none: Standort nicht in Anzeigen einbeziehen\n- share: GPS-Standort teilen (von SensorManager)\n- prefs: Standort aus Einstellungen anzeigen';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Legt die Standort-Anzeigekonfiguration fest.';

  @override
  String get repeater_cliHelpIntro =>
      'Tippen Sie auf einen Befehl, um ihn ins Eingabefeld zu übernehmen, und ersetzen Sie dann die Teile in geschweiften Klammern. Tippen Sie auf eine get-Schaltfläche, um diese Einstellung auszulesen. Dies sind die Befehle der Firmware 1.18; ältere Firmware hat eventuell nicht alle.';

  @override
  String get repeater_cliSectionRadio => 'Funk';

  @override
  String get repeater_cliSectionPower => 'Stromversorgung';

  @override
  String get repeater_cliSectionRegions => 'Regionen';

  @override
  String get repeater_cliSectionSensors => 'Sensoren';

  @override
  String get repeater_cliSectionRoom => 'Raumserver';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Sendet eine Ankündigung, die nur Funkgeräte in direkter Reichweite hören. Repeater leiten sie nicht weiter.';

  @override
  String get repeater_cliHelpClockSync =>
      'Stellt die Uhr des Geräts auf die Zeit Ihres Handys. Die Uhr kann nur vorgestellt werden.';

  @override
  String get repeater_cliHelpTime =>
      'Stellt die Uhr auf eine Unix-Zeit in Sekunden. Die Uhr kann nur vorgestellt werden.';

  @override
  String get repeater_cliHelpBoard => 'Zeigt Hersteller und Modell des Boards.';

  @override
  String get repeater_cliHelpGetRole =>
      'Zeigt die Rolle der Firmware, etwa Repeater oder Raumserver.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Zeigt den öffentlichen Schlüssel des Geräts.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Stellt die Uhr auf Mai 2024 zurück und startet neu. Nutzen Sie das, wenn die Uhr vorgeht, und führen Sie danach clock sync aus.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Schaltet das Gerät aus, bis seine Taste gedrückt oder die Stromversorgung kurz unterbrochen wird. shutdown macht dasselbe.';

  @override
  String get repeater_cliHelpStartOta =>
      'Startet ein drahtloses Firmware-Update, auf Boards, die das unterstützen. Die Antwort erklärt, wie Sie sich verbinden.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Postet eine Nachricht im Raum, vom Raumserver selbst.';

  @override
  String get repeater_cliHelpGetFreq => 'Zeigt die Funkfrequenz in MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Legt die LoRa-Sendeleistung in dBm fest. Sie gilt sofort.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Legt fest, welchen Anteil der Zeit das Funkgerät senden darf, in Prozent. Das ist der Luftzeitfaktor in anderen Einheiten.';

  @override
  String get repeater_cliHelpSetCad =>
      'Schaltet die Kanalaktivitätserkennung ein oder aus: Das Funkgerät horcht vor dem Senden auf andere LoRa-Signale.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Schaltet die erhöhte Empfangsverstärkung ein oder aus, bei Funkgeräten, die sie haben.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Nur LR2021-Funkgeräte: Horcht zusätzlich auf bis zu drei weitere Spreizfaktoren.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Legt die Besitzerangaben fest, die das Gerät auf Anfrage mit Name und Version mitteilt. Verwenden Sie | für eine neue Zeile.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Wie flood.max, aber für geflutete Pakete, die ohne Region gesendet werden.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Wie flood.max, aber für Ankündigungen. Standard ist 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Legt fest, wie streng der Repeater geflutete Pakete verwirft, die im Kreis laufen. Standard ist minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Legt fest, wie viele Bytes jeder Hop dem Pfad eines Pakets hinzufügt: 0 für 1 Byte, 1 für 2 Bytes, 2 für 3 Bytes.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Ersetzt die Identität des Geräts durch diesen privaten Schlüssel. Zum Übernehmen neu starten. Die alte Identität geht verloren, sofern Sie ihren Schlüssel nicht gesichert haben.';

  @override
  String get repeater_cliHelpPower =>
      'Zeigt die Akkuspannung und ob USB, Solar oder eine andere externe Stromquelle angeschlossen ist.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Zeigt, ob der Energiesparmodus an ist.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Schaltet den Energiesparmodus ein oder aus. nRF52-Boards sparen sofort, ESP32-Boards nach 2 Minuten.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Zeigt, ob das Board eine Energieverwaltung hat.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Zeigt, ob das Gerät mit externem Strom oder mit seinem Akku läuft.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Zeigt, warum das Gerät zuletzt gestartet und warum es zuletzt heruntergefahren ist.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Zeigt die Akkuspannung beim letzten Start des Geräts.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Zeigt die Bootloader-Version, bei nRF52-Boards.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Bittet Repeater in der Nähe zu antworten, um die Nachbarliste zu füllen.';

  @override
  String get repeater_cliHelpRegions =>
      'Listet die Regionen auf und welche davon fluten dürfen (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Fügt Regionen mit einem Befehl hinzu: Jeder Name kommt unter den vorherigen. Schreiben Sie name|parent, um den nächsten Namen stattdessen unter diese übergeordnete Region zu setzen.';

  @override
  String get repeater_cliHelpRegionList =>
      'Listet die Regionen auf, die fluten dürfen (allowed) oder nicht (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Zeigt die Standardregion: die, in der die eigenen gefluteten Pakete dieses Geräts gesendet werden.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Legt die Standardregion fest, oder <null> für keine. Ein neuer Name wird als Region hinzugefügt. Wird sofort gespeichert.';

  @override
  String get repeater_cliHelpGpsDiag => 'Zeigt GPS-Details zur Fehlersuche.';

  @override
  String get repeater_cliHelpSensorList =>
      'Listet die Sensoreinstellungen des Boards auf. Geben Sie eine Zahl an, um weiter unten in der Liste zu beginnen.';

  @override
  String get repeater_cliHelpSensorGet => 'Zeigt eine Sensoreinstellung.';

  @override
  String get repeater_cliHelpSensorSet => 'Ändert eine Sensoreinstellung.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Legt den WLAN-Kanal für ESP-NOW-Brücken fest.';

  @override
  String get repeater_commandsListTitle => 'Befehlsliste';

  @override
  String get repeater_commandsListNote =>
      'ACHTUNG: Für die verschiedenen „set ...“-Befehle gibt es auch einen „get ...“-Befehl.';

  @override
  String get repeater_general => 'Allgemein';

  @override
  String get repeater_settingsCategory => 'Einstellungen';

  @override
  String get repeater_bridge => 'Brücke';

  @override
  String get repeater_logging => 'Protokollierung';

  @override
  String get repeater_neighborsRepeaterOnly => 'Nachbarn (nur Repeater)';

  @override
  String get repeater_regionNote =>
      'Region-Befehle wurden eingeführt, um Region-Definitionen und Berechtigungen zu verwalten.';

  @override
  String get repeater_gpsManagement => 'GPS-Verwaltung';

  @override
  String get repeater_gpsNote =>
      'Der GPS-Befehl wurde eingeführt, um Standortbezogene Themen zu verwalten.';

  @override
  String get telemetry_requestTimeout =>
      'Telemetry-Anfrage hat zu lange gedauert.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Fehler beim Laden der Telemetrie: $error';
  }

  @override
  String get telemetry_noData => 'Keine Telemetriedaten verfügbar.';

  @override
  String telemetry_updated(String time) {
    return 'Aktualisiert $time';
  }

  @override
  String get telemetry_thisRepeater => 'Dieser Repeater';

  @override
  String telemetry_sensor(int channel) {
    return 'Sensor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Luftfeuchtigkeit';

  @override
  String get telemetry_pressureLabel => 'Luftdruck';

  @override
  String get telemetry_lightLabel => 'Licht';

  @override
  String get telemetry_batteryLabel => 'Akku';

  @override
  String get telemetry_voltageLabel => 'Spannung';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU Temperatur';

  @override
  String get telemetry_temperatureLabel => 'Temperatur';

  @override
  String get telemetry_currentLabel => 'Aktuell';

  @override
  String telemetry_voltageValue(String volts) {
    return '$volts Volt';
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
  String get neighbors_receivedData => 'Empfangene Nachbarsdaten';

  @override
  String get neighbors_requestTimedOut =>
      'Anfrage durch Timeout fehlgeschlagen.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Fehler beim Laden der Nachbarn: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Nachbarn';

  @override
  String get neighbors_noData => 'Keine Nachbarsdaten verfügbar.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Unbekannt $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Gehört vor: $time';
  }

  @override
  String get channelPath_title => 'Paketpfad';

  @override
  String get channelPath_viewMap => 'Karte anzeigen';

  @override
  String get channelPath_otherObservedPaths => 'Sonstige beobachtete Pfade';

  @override
  String get channelPath_repeaterHops => 'Repeater-Sprünge';

  @override
  String get channelPath_noHopDetails =>
      'Die Detailangaben für dieses Paket sind nicht verfügbar.';

  @override
  String get channelPath_messageDetails => 'Nachrichtendetails';

  @override
  String get channelPath_senderLabel => 'Sender';

  @override
  String get channelPath_timeLabel => 'Zeit';

  @override
  String get channelPath_repeatsLabel => 'Wiederholungen';

  @override
  String channelPath_pathLabel(int index) {
    return 'Pfad $index';
  }

  @override
  String get channelPath_observedLabel => 'Beobachtet';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Beobachteter Pfad $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Keine Standortdaten';

  @override
  String get channelPath_unknownPath => 'Unbekannt';

  @override
  String get channelPath_floodPath => 'Geflutet';

  @override
  String get channelPath_directPath => 'Direkt';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'noch $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Zu lang für MeshTrax: wird als Standardnachricht gesendet';

  @override
  String get chat_standardMode => 'Standard';

  @override
  String get chat_switchToStandard =>
      'Diesem Kontakt Standardnachrichten senden';

  @override
  String get chat_switchToMeshTrax =>
      'Diesem Kontakt MeshTrax-Nachrichten senden';

  @override
  String get chat_sentStandard => 'Standardnachricht';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Unterwegs aufgefangen, noch ausstehend: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 von $total Sprüngen';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed von $total Sprüngen';
  }

  @override
  String get channelPath_mapTitle => 'Pfadkarte';

  @override
  String get channelPath_noRepeaterLocations =>
      'Für diesen Pfad stehen keine Repeater-Positionen zur Verfügung.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Pfad $index (Primär)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Pfad';

  @override
  String get channelPath_observedPathHeader => 'Beobachteter Pfad';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Keine Informationen zu dieser Paketroute verfügbar.';

  @override
  String get channelPath_unknownRepeater => 'Unbekannter Repeater';

  @override
  String get community_title => 'Community';

  @override
  String get community_create => 'Erstelle Community';

  @override
  String get community_createDesc =>
      'Erstelle eine neue Community und teile sie über den QR-Code.';

  @override
  String get community_join => 'Beitreten';

  @override
  String get community_joinTitle => 'Tritt der Community bei';

  @override
  String community_joinConfirmation(String name) {
    return 'Möchten Sie sich der Community \"$name\" anschließen?';
  }

  @override
  String get community_scanQr => 'Scannen Sie die Community QR-Code';

  @override
  String get community_scanInstructions =>
      'Richten Sie die Kamera auf einen Community-QR-Code.';

  @override
  String get community_showQr => 'Zeige QR-Code';

  @override
  String get community_publicChannel => 'Community Öffentlich';

  @override
  String get community_hashtagChannel => 'Community Hashtag';

  @override
  String get community_name => 'Community Name';

  @override
  String get community_enterName => 'Bitte Community-Name eingeben';

  @override
  String community_created(String name) {
    return 'Community \"$name\" wurde erstellt';
  }

  @override
  String community_joined(String name) {
    return 'Community \"$name\" beigetreten';
  }

  @override
  String get community_qrTitle => 'Teile Community';

  @override
  String community_qrInstructions(String name) {
    return 'Scannen Sie diesen QR-Code, um sich \"$name\" anzuschließen.';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Community-Hashtag-Kanäle können nur von Mitgliedern der Community betreten werden';

  @override
  String get community_invalidQrCode => 'Ungültiger Community-QR-Code';

  @override
  String get community_alreadyMember => 'Bereits registriert';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Sie sind bereits Mitglied von \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Füge einen öffentlichen Community-Kanal hinzu';

  @override
  String get community_addPublicChannelHint =>
      'Automatisch den öffentlichen Kanal für diese Community hinzufügen';

  @override
  String get community_noCommunities => 'Noch keiner Community beigetreten';

  @override
  String get community_scanOrCreate =>
      'Scannen Sie einen QR-Code oder eine Community erstellen, um loszulegen.';

  @override
  String get community_manageCommunities => 'Verwalten von Communities';

  @override
  String get community_delete => 'Verlasse Community';

  @override
  String community_deleteConfirm(String name) {
    return '\"$name\" verlassen?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Dies löscht auch $count Kanal/Kanäle und deren Nachrichten.';
  }

  @override
  String community_deleted(String name) {
    return 'Community \"$name\" verlassen';
  }

  @override
  String get community_regenerateSecret => 'Neugenerierung des Schlüssels';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Nehmen Sie den geheimen Schlüssel für \"$name\" neu auf? Alle Mitglieder müssen den neuen QR-Code scannen, um die Kommunikation fortzusetzen.';
  }

  @override
  String get community_regenerate => 'Neu generieren';

  @override
  String community_secretRegenerated(String name) {
    return 'Wiederherstellung des Schlüssels für \"$name\" erfolgreich';
  }

  @override
  String get community_updateSecret => 'Aktualisieren Sie den Schlüssel';

  @override
  String community_secretUpdated(String name) {
    return 'Schlüssel für \"$name\" aktualisiert';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scannen Sie den neuen QR-Code, um das Geheimnis für \"$name\" zu aktualisieren.';
  }

  @override
  String get community_addHashtagChannel =>
      'Füge einen Community-Hashtag hinzu';

  @override
  String get community_addHashtagChannelDesc =>
      'Füge einen Hashtag-Kanal für diese Community hinzu';

  @override
  String get community_selectCommunity => 'Wählen Sie eine Community';

  @override
  String get community_regularHashtag => 'Regulärer Hashtag';

  @override
  String get community_regularHashtagDesc =>
      'Öffentlicher Hashtag (jeder kann teilnehmen)';

  @override
  String get community_communityHashtag => 'Community Hashtag';

  @override
  String get community_communityHashtagDesc =>
      'Nur für Mitglieder der Community';

  @override
  String community_forCommunity(String name) {
    return 'Für $name';
  }

  @override
  String get listFilter_tooltip => 'Filteren und sortieren';

  @override
  String get listFilter_sortBy => 'Sortiere nach';

  @override
  String get listFilter_latestMessages => 'Letzte Nachrichten';

  @override
  String get listFilter_heardRecently => 'Kürzlich gehört';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filtere';

  @override
  String get listFilter_source => 'Quelle';

  @override
  String get listFilter_saved => 'Gespeichert';

  @override
  String get listFilter_discovered => 'Entdeckt';

  @override
  String get listFilter_all => 'Alle';

  @override
  String get listFilter_favorites => 'Favoriten';

  @override
  String get listFilter_addToFavorites => 'Zu Favoriten hinzufügen';

  @override
  String get listFilter_removeFromFavorites => 'Aus Favoriten entfernen';

  @override
  String get listFilter_users => 'Benutzer';

  @override
  String get listFilter_repeaters => 'Repeater';

  @override
  String get listFilter_roomServers => 'Raumserver';

  @override
  String get listFilter_unreadOnly => 'Nicht gelesen';

  @override
  String get listFilter_newGroup => 'Neue Gruppe';

  @override
  String get pathTrace_you => 'Du';

  @override
  String get pathTrace_failed => 'Pfadverfolgung fehlgeschlagen.';

  @override
  String get pathTrace_notAvailable => 'Pfadverfolgung nicht verfügbar.';

  @override
  String get pathTrace_refreshTooltip => 'Path Trace aktualisieren.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Bei einer oder mehreren Knoten fehlt der Standort!';

  @override
  String get pathTrace_clearTooltip => 'Pfad löschen';

  @override
  String get pathTrace_tapDestination =>
      'Den Repeater antippen, den Sie erreichen möchten.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder hat den Weg gewählt. Zum Testen auf „Verfolgen“ tippen.';

  @override
  String get pathTrace_pickWay =>
      'Repeater der Reihe nach antippen oder eingeben.';

  @override
  String get pathTrace_pickNext =>
      'Nächsten Repeater antippen oder eingeben, oder auf „Verfolgen“ tippen.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder kennt noch keinen Weg zu $name. Repeater der Reihe nach antippen oder eingeben.';
  }

  @override
  String get pathTrace_to => 'Ziel';

  @override
  String get pathTrace_out => 'Hin';

  @override
  String get pathTrace_back => 'Zurück';

  @override
  String get pathTrace_backIsGuess =>
      'Derselbe Weg zurück: Ein Rückweg ist noch nicht bekannt.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Pathfinder-Weg $n';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% wahrscheinlich';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Hin über Weg $n von $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Zurück über Weg $n von $count';
  }

  @override
  String get pathTrace_otherWays => 'Andere Wege';

  @override
  String get pathTrace_trace => 'Verfolgen';

  @override
  String get pathTrace_chooseMyself => 'Weg selbst wählen';

  @override
  String get pathTrace_letPathfinder => 'Pathfinder wählen lassen';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder kennt noch keinen Weg zu $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Zu $name';
  }

  @override
  String customPath_full(int n) {
    return 'Ein Pfad fasst höchstens $n Repeater.';
  }

  @override
  String get repeaterBox_label => 'Per Code oder Name hinzufügen';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Jeder Code hat $chars Zeichen.';
  }

  @override
  String get repeaterBox_noSuchName => 'Kein Repeater hat diesen Namen.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Kein Kontakt hat $code. + fügt ihn trotzdem hinzu.';
  }

  @override
  String get pathTrace_backSameWay => 'Auf demselben Weg zurück';

  @override
  String get pathTrace_levelStrong => 'Stark';

  @override
  String get pathTrace_levelGood => 'Gut';

  @override
  String get pathTrace_levelFair => 'Mittel';

  @override
  String get pathTrace_levelWeak => 'Schwach';

  @override
  String get pathTrace_levelVeryWeak => 'Schlecht';

  @override
  String get pathTrace_waiting => 'Gesendet. Warten, bis sie zurückkommt.';

  @override
  String get pathTrace_notSent => 'Nicht gesendet';

  @override
  String get pathTrace_showOnMap => 'Auf der Karte zeigen';

  @override
  String get repeaterPing_pinging => 'Wird gepingt…';

  @override
  String get repeaterPing_again => 'Erneut pingen';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Eine Verfolgung braucht 1-Byte- oder 2-Byte-Repeater-Codes. Dieser Weg ist in $width-Byte-Codes geschrieben.';
  }

  @override
  String get pathTrace_notSentRefused =>
      'Das Funkgerät hat die Verfolgung nicht angenommen.';

  @override
  String get pathTrace_notSentOffline => 'Nicht mit dem Funkgerät verbunden.';

  @override
  String get pathTrace_tracing => 'Wird verfolgt…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Versuch $n von $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Neuer Versuch';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Noch keine Antwort. Jeder Repeater sendet eine Verfolgung nur einmal, ein kurzer Engpass genügt also, um sie zu verlieren.';

  @override
  String get pathTrace_reached => 'Erreicht';

  @override
  String get pathTrace_noAnswer => 'Keine Antwort';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · erster Versuch';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · Versuch $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Sie kam zurück, nachdem die Versuche schon aufgegeben waren.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n Versuche',
      one: '1 Versuch',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Hin und zurück.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Die schwächste Verbindung ist von $from zu $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'Die Verfolgung kam nicht zurück.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'Die Verfolgung kam auch über den zweitbesten Weg von Pathfinder nicht zurück.';

  @override
  String get pathTrace_again => 'Erneut verfolgen';

  @override
  String get pathTrace_changeWay => 'Weg ändern';

  @override
  String get contacts_pathTrace => 'Pfadverfolgung';

  @override
  String get contacts_ping => 'Pingen';

  @override
  String get contacts_showOnMap => 'Auf der Karte zeigen';

  @override
  String get contacts_repeaterPathTrace => 'Pfadverfolgung zum Repeater';

  @override
  String get contacts_repeaterPing => 'Repeater pingen';

  @override
  String get contacts_roomPathTrace => 'Pfadverfolgung zum Raumserver';

  @override
  String get contacts_roomPing => 'Raumserver anpingen';

  @override
  String get contacts_chatTraceRoute => 'Pfadverfolgungsroute';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Route nach $name verfolgen';
  }

  @override
  String get contacts_clipboardEmpty => 'Die Zwischenablage ist leer.';

  @override
  String get contacts_invalidAdvertFormat => 'Ungültige Kontaktdaten';

  @override
  String get contacts_contactImported => 'Kontakt wurde importiert.';

  @override
  String get contacts_contactImportFailed =>
      'Kontakt konnte nicht importiert werden';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name ist bereits in Ihren Kontakten.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Zero-Hop-Ankündigung';

  @override
  String get contacts_floodAdvert => 'Flut-Ankündigung';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Ankündigung in die Zwischenablage kopieren';

  @override
  String get contacts_addContactFromClipboard =>
      'Kontakt aus Zwischenablage hinzufügen';

  @override
  String get contacts_ShareContactZeroHop => 'Kontakt über Anzeige teilen';

  @override
  String get contacts_shareByAdvertFailed =>
      'Das Funkgerät konnte diesen Kontakt nicht teilen. Es muss zuerst seine Anzeige empfangen.';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Kontakt über Anzeige gesendet';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Kontakt konnte nicht gesendet werden.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Kopieren der Ankündigung in die Zwischenablage fehlgeschlagen.';

  @override
  String get contacts_addContact => 'Kontakt hinzufügen';

  @override
  String get notification_activityTitle => 'MeshCore Aktivität';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nachrichten',
      one: 'Nachricht',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kanalnachrichten',
      one: 'Kanalnachricht',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'neue Knoten',
      one: 'neuer Knoten',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Neuer $contactType entdeckt';
  }

  @override
  String get notification_receivedNewMessage => 'Neue Nachricht empfangen';

  @override
  String get settings_gpxExportRepeaters =>
      'Repeater und Raumserver als GPX exportieren';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exportiert Repeater und Raumserver mit einem Standort in eine GPX-Datei.';

  @override
  String get settings_gpxExportContacts => 'Kontakte als GPX exportieren';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exportiert Kontakte mit einem Ort in eine GPX-Datei.';

  @override
  String get settings_gpxExportAll => 'Alle Knoten als GPX exportieren';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exportiert alle Knoten mit einem Standort in eine GPX-Datei.';

  @override
  String get settings_gpxExportSuccess => 'GPX-Datei erfolgreich exportiert.';

  @override
  String get settings_gpxExportNoContacts => 'Keine Kontakte zum Exportieren.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Nicht auf Ihrem Gerät/Betriebssystem unterstützt';

  @override
  String get settings_gpxExportError =>
      'Beim Export ist ein Fehler aufgetreten.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Repeater- und Raumserver-Standorte';

  @override
  String get settings_gpxExportChat => 'Kontaktstandorte';

  @override
  String get settings_gpxExportAllContacts => 'Alle Kontaktstandorte';

  @override
  String get settings_gpxExportShareText =>
      'GPX-Kartendaten aus MeshTrax exportiert';

  @override
  String get settings_gpxExportShareSubject =>
      'GPX-Kartendaten aus MeshTrax exportieren';

  @override
  String get snrIndicator_nearByRepeaters => 'In der Nähe befindliche Repeater';

  @override
  String get channelLoad_title => 'Kanalauslastung an diesem Funkgerät';

  @override
  String get channelLoad_measuring => 'Wird gemessen, etwa 2 Minuten...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% belegt · $errors% Fehler';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get nearbyHelp_tooltip => 'Über diese Liste';

  @override
  String get nearbyHelp_intro =>
      'Die Repeater, die Ihr Funkgerät direkt hört, und welche davon Sie hören können. Ihre Nachrichten gelangen über einen davon ins Mesh.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Bittet jeden Repeater in Reichweite zu antworten. Wer antwortet, kann Sie gerade hören. Ein Repeater antwortet höchstens 4-mal alle 2 Minuten.';

  @override
  String get nearbyHelp_listHead => 'Die Liste';

  @override
  String get nearbyHelp_answered =>
      'Hat auf die letzte Discover-Anfrage geantwortet: Er hört Sie.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Hat auf eine frühere Discover-Anfrage geantwortet, nicht auf die letzte.';

  @override
  String get nearbyHelp_heardOnly =>
      'Nur gehört: Ihr Funkgerät hört ihn, aber er hat nicht geantwortet.';

  @override
  String get nearbyHelp_shared =>
      'Über einen kurzen Code gehört, den mehrere Kontakte teilen. Der kursive Name ist der nächstgelegene davon. Tippen Sie auf die Zeile, um alle zu sehen.';

  @override
  String get nearbyHelp_location => 'Sein Standort ist bekannt.';

  @override
  String get nearbyHelp_regions =>
      'Die Regionen, die er weiterleitet, abgefragt nach einer Discover-Anfrage, die Sie starten.';

  @override
  String get nearbyHelp_up =>
      'Aufwärts: wie gut er Sie gehört hat. SNR in dB, höher ist besser.';

  @override
  String get nearbyHelp_down =>
      'Abwärts: wie gut Sie ihn hören. SNR in dB, höher ist besser.';

  @override
  String get nearbyHelp_tap =>
      'Tippen Sie auf einen Repeater, um sich dort anzumelden.';

  @override
  String get channelLoad_helpTitle => 'Kanalauslastung';

  @override
  String get channelLoad_helpBusy =>
      '„Belegt“ ist der Anteil der Zeit, in der dieses Funkgerät den Kanal belegt hört.';

  @override
  String get channelLoad_helpTick =>
      'Der Balken zeigt die letzten 5 Minuten. Der Strich darauf zeigt die letzte Stunde.';

  @override
  String get channelLoad_helpLimit =>
      'Funkgeräte in einem Mesh wechseln sich nicht ab, daher stoßen Pakete schon lange vor einem vollen Kanal zusammen. Über 25% wird das Mesh langsamer. Über 40% gehen viele Nachrichten verloren.';

  @override
  String get channelLoad_helpErrors =>
      'Fehler sind Pakete, die dieses Funkgerät gehört, aber nicht lesen konnte, meist wegen Kollisionen oder schwacher Signale.';

  @override
  String get channelLoad_helpHere =>
      'All das ist die Sicht Ihres eigenen Funkgeräts, dort, wo es gerade ist. Der Standort zählt: Bewegen Sie es, ändern sich Liste und Auslastung. Ein Repeater auf einem Hügel hört mehr vom Mesh und kann viel stärker belegt sein.';

  @override
  String get snrIndicator_lastSeen => 'Zuletzt gesehen';

  @override
  String get contactsSettings_title => 'Kontakteinstellungen';

  @override
  String get contactsSettings_autoAddTitle => 'Automatische Erkennung';

  @override
  String get contactsSettings_otherTitle =>
      'Weitere Einstellungen zu Kontakten';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Automatische Hinzufügung von Benutzern';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Ermöglichen Sie dem Begleiter, automatisch entdeckte Benutzer hinzuzufügen';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Automatisch Repeater hinzufügen';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Ermöglichen Sie dem Begleiter, automatisch entdeckte Repeater hinzuzufügen.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Automatisch Raumservers hinzufügen';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Ermöglichen Sie dem Begleiter, entdeckte Raumserver automatisch hinzuzufügen';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Automatisch Sensoren hinzufügen';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Ermöglichen Sie dem Begleiter, automatisch entdeckte Sensoren hinzuzufügen';

  @override
  String get contactsSettings_overwriteOldestTitle =>
      'Überschreiben des Ältesten';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Wenn die Kontaktliste voll ist, wird der älteste nicht favorisierte Kontakt ersetzt.';

  @override
  String get discoveredContacts_Title => 'Entdeckte Kontakte';

  @override
  String get discoveredContacts_noMatching => 'Keine passenden Kontakte';

  @override
  String get listFilter_searchHint => 'Suchen...';

  @override
  String get discoveredContacts_searchHint => 'Entdeckte Kontakte suchen';

  @override
  String get discoveredContacts_contactAdded => 'Kontakt hinzugefügt';

  @override
  String get discoveredContacts_addContact => 'Kontakt hinzufügen';

  @override
  String get discoveredContacts_deleteContact => 'Kontakt löschen';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Entdeckte Kontakte löschen';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Sind Sie sicher, dass Sie alle gefundenen Kontakte löschen möchten?';

  @override
  String get chat_sendCooldown =>
      'Bitte warten Sie einen Moment, bevor Sie erneut senden.';

  @override
  String get chat_notConnected =>
      'Nicht mit einem Funkgerät verbunden. Nachricht nicht gesendet.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Zum ältesten, nicht gelesenen Eintrag springen';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Wenn Sie ein Chatfenster öffnen, in dem Nachrichten vorhanden sind, die noch nicht gelesen wurden, scrollen Sie zu der ersten unlesenen Nachricht, anstatt zur neuesten.';

  @override
  String get appSettings_languageHu => 'Ungarisch';

  @override
  String get appSettings_languageJa => 'Japanisch';

  @override
  String get appSettings_languageKo => 'Koreanisch';

  @override
  String get radioStats_screenTitle => 'Senderinformationen';

  @override
  String get radioStats_notConnected =>
      'Verbinden Sie ein Gerät, um Radiostatisiken anzuzeigen.';

  @override
  String get radioStats_firmwareTooOld =>
      'Für die Verwendung der Funkstatistiken ist die Firmware-Version 8 oder höher erforderlich.';

  @override
  String get radioStats_waiting => 'Warte auf Daten…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Rauschpegel: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Letzter RSSI-Wert: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Letzter SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Gesamt-TX-Zeit: $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Gesamt-RX-Zeit: $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Rauschpegel (dBm) basierend auf den letzten Messwerten.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Rauschpegel: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Abrufen von Radiostatus…';

  @override
  String get radioStats_settingsTile => 'Senderinformationen';

  @override
  String get radioStats_settingsSubtitle =>
      'Rauschpegel, RSSI, Signal-Rausch-Verhältnis (SNR) und Nutzzeit';

  @override
  String get translation_title => 'Übersetzung';

  @override
  String get translation_enableTitle => 'Aktivieren Sie die Übersetzung';

  @override
  String get translation_enableSubtitle =>
      'Nachrichten empfangen und übersetzen sowie die Möglichkeit bieten, Nachrichten vor dem Versenden zu übersetzen.';

  @override
  String get translation_composerTitle => 'Übersetzen Sie vor dem Versenden';

  @override
  String get translation_composerSubtitle =>
      'Steuert den Standardzustand des Icons für die Übersetzung des Komponisten.';

  @override
  String get translation_targetLanguage => 'Zielsprache';

  @override
  String get translation_useAppLanguage => 'Verwenden Sie die App-Sprache';

  @override
  String get translation_downloadedModelLabel => 'Heruntergeladenes Modell';

  @override
  String get translation_presetModelLabel =>
      'Vordefinierter Hugging Face-Modell';

  @override
  String get translation_manualUrlLabel => 'URL für das manuelle Modell';

  @override
  String get translation_downloadModel => 'Modell herunterladen';

  @override
  String get translation_downloading => 'Herunterladen...';

  @override
  String get translation_working => 'Arbeiten...';

  @override
  String get translation_stop => 'Stopp';

  @override
  String get translation_mergingChunks =>
      'Zusammenführen der heruntergeladenen Teile in die finale Datei...';

  @override
  String get translation_downloadedModels => 'Heruntergeladene Modelle';

  @override
  String get translation_deleteModel => 'Modell löschen';

  @override
  String get translation_modelDownloaded =>
      'Übersetzungsmotor heruntergeladen.';

  @override
  String get translation_downloadStopped => 'Herunterladen abgebrochen.';

  @override
  String translation_downloadFailed(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get translation_enterUrlFirst =>
      'Geben Sie zunächst die URL eines Modells ein.';

  @override
  String get scanner_linuxPairingShowPin => 'PIN anzeigen';

  @override
  String get scanner_linuxPairingHidePin => 'PIN ausblenden';

  @override
  String get scanner_linuxPairingPinTitle => 'Bluetooth-Paarungs-PIN';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Geben Sie die PIN für $deviceName ein (leer lassen, falls keine).';
  }

  @override
  String get translation_messageTranslation => 'Nachricht übersetzen';

  @override
  String get translation_translateBeforeSending =>
      'Übersetzen Sie vor dem Versenden';

  @override
  String get translation_composerEnabledHint =>
      'Die Nachrichten werden vor dem Versenden übersetzt.';

  @override
  String get translation_composerDisabledHint =>
      'Nachrichten in der ursprünglichen, getippten Sprache senden.';

  @override
  String translation_translateTo(String language) {
    return 'Übersetzen Sie auf $language';
  }

  @override
  String get translation_translationOptions => 'Übersetzungsmöglichkeiten';

  @override
  String get translation_systemLanguage => 'Sprache des Systems';

  @override
  String get routing_title => 'Routing';

  @override
  String routing_route(String route) {
    return 'Gespeicherter Pfad: $route';
  }

  @override
  String get routing_noRoute =>
      'noch keiner — die nächste Nachricht wird geflutet und lernt einen';

  @override
  String get routing_noRoutePathfinder => 'noch keiner';

  @override
  String get routing_auto => 'Automatisch';

  @override
  String get routing_autoSubtitle =>
      'Den gespeicherten Pfad des Funkgeräts verwenden. Empfohlen.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder an: probiert zuerst gelernte Routen';

  @override
  String get routing_flood => 'Immer fluten';

  @override
  String get routing_floodSubtitle => 'Jede Nachricht geht an das ganze Mesh';

  @override
  String get routing_custom => 'Eigener Pfad';

  @override
  String get routing_customSubtitle => 'Die Repeater selbst wählen';

  @override
  String get routing_forget => 'Pfad zurücksetzen';

  @override
  String get routing_forgetDone =>
      'Pfad zurückgesetzt. Die nächste Nachricht wird geflutet und lernt einen neuen.';

  @override
  String get routing_forgetDonePathfinder => 'Pfad zurückgesetzt.';

  @override
  String get routing_pathfinder => 'Was Pathfinder weiß';

  @override
  String get routing_pathfinderSubtitle =>
      'Repeater, die Sie und den Kontakt hören, und gelernte Routen hin und zurück';

  @override
  String get path_direct => 'Direkt — keine Repeater';

  @override
  String get path_directSubtitle =>
      'Nur wenn der Kontakt dieses Funkgerät selbst hören kann';

  @override
  String get chat_kindFlood => 'geflutet';

  @override
  String get chat_kindDirect => 'direkt';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sprünge',
      one: 'Sprung',
    );
    return 'Route ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'In Warteschlange';

  @override
  String get chat_channelNoSign => 'Gesendet · kein Zeichen, wer sie erhielt';

  @override
  String chat_sentByItsClock(String time) {
    return 'gesendet $time laut Uhr des Absenders';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'Das Funkgerät von $name sendet kurze Repeater-Codes (1 Byte). Pathfinder kann keine Routen dorthin lernen, bis dieses Funkgerät 2-Byte-Codes verwendet.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Wird gesendet · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Neuer Versuch · $kind · Versuch $attempt von $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Empfangen · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Empfangen bei Versuch $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Verspätet empfangen · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Empfangen · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'Versuchen',
      one: 'Versuch',
    );
    return 'Fehlgeschlagen nach $attempts $_temp0 · zum erneuten Senden tippen';
  }

  @override
  String get chat_statusFailedShort =>
      'Fehlgeschlagen · zum erneuten Senden tippen';

  @override
  String get chat_resending => 'Erneutes Senden';

  @override
  String get pathfinderHelp_title => 'Was Pathfinder macht';

  @override
  String get pathfinderHelp_what =>
      'Ihr Funkgerät merkt sich eine Route zu jedem Kontakt. Kommt eine Nachricht auf dieser Route nicht an, flutet MeshTrax stattdessen das ganze Mesh. Pathfinder hört alles mit, was das Funkgerät empfängt: Ankündigungen von Repeatern, Gespräche in Kanälen, Nachrichten anderer Leute. Daraus erstellt Pathfinder eine Karte, die zeigt, welche Repeater einander hören, von welchen Sie gehört werden und von welchen jeder Ihrer Kontakte gehört wird.';

  @override
  String get pathfinderHelp_how =>
      'Wenn Sie eine Nachricht senden, probiert Pathfinder zuerst seine beste Route, dann die nächstbeste, und flutet nur, wenn alles andere scheitert. Ein bernsteinfarbenes Pfadsymbol kennzeichnet eine Nachricht, die über eine Pathfinder-Route gesendet wurde.';

  @override
  String get pathfinderHelp_learning =>
      'Pathfinder braucht Zeit. Eine neue Karte ist leer, deshalb fluten Ihre Nachrichten anfangs das Netz, bis Pathfinder eine Route gelernt hat. Nach einigen Stunden Zuhören an einem Ort beginnt Pathfinder, Routen anzubieten, und jede Zustellung und jeder Fehlschlag bringt ihm mehr bei. Erwarten Sie am ersten Tag nicht viel davon, und nach jedem Ortswechsel zunächst wieder weniger.';

  @override
  String get pathfinderHelp_discover =>
      'Ist Pathfinder nicht sicher, von welchen Repeatern Sie hier gehört werden, sendet er eine kurze Discover-Anfrage (höchstens alle 10 Minuten und nur nach einem fehlgeschlagenen Sendeversuch). Hat Ihr Funkgerät GPS, merkt sich Pathfinder auf diesem Handy für jedes Gebiet von etwa 500 m, von welchen Repeatern Sie dort gehört wurden – aber nie Ihren genauen Standort.';

  @override
  String get pathfinderHelp_off =>
      'Schalten Sie Pathfinder aus, routet das Funkgerät wieder genau wie vorher.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Nicht mehr anzeigen';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Lernt Routen aus allem, was das Funkgerät hört, und probiert beim Senden einer DM zuerst die besten. Ein bernsteinfarbenes Pfadsymbol kennzeichnet eine Nachricht, die über eine Pathfinder-Route gesendet wurde.';

  @override
  String get map_routeAndTrace => 'Route & Verfolgung';

  @override
  String get map_pathfinderTrace => 'Hin und zurück verfolgen';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Hin auf der besten Route von Pathfinder, zurück auf seiner besten Rückroute';

  @override
  String get map_routeBackMirrored =>
      'Noch keine Rückroute bekannt — zurück auf demselben Weg';

  @override
  String get map_traceHelpTitle => 'Schaltflächen der Pfadverfolgung';

  @override
  String get map_traceHelpCustom => 'Repeater selbst eingeben oder auswählen.';

  @override
  String get map_traceHelpRun =>
      'Sendet eine Verfolgung entlang der angetippten Repeater, in eine Richtung.';

  @override
  String get map_traceHelpThereAndBack => 'Hin und zurück';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Sendet die Verfolgung hin und dann in umgekehrter Reihenfolge über dieselben Repeater zurück.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder wählt die beste Route über die zwei zuletzt angetippten Repeater und die beste Route zurück zu Ihnen. Das Ergebnis zeigt Pathfinder, welche Verbindungen wirklich funktionieren. Dafür müssen zwei Repeater angetippt sein.';

  @override
  String get map_traceHelpRemoveLast =>
      'Entfernt den letzten Repeater aus dem Pfad.';

  @override
  String get map_traceHelpCancel =>
      'Beendet das Erstellen der Verfolgung. Wird angezeigt, bevor ein Repeater angetippt ist.';

  @override
  String get chat_resendingByRoute =>
      'Erneutes Senden über die festgelegte Route';

  @override
  String get room_mute => 'Raum stummschalten';

  @override
  String get room_unmute => 'Stummschaltung des Raums aufheben';

  @override
  String get room_roleAdmin => 'Admin';

  @override
  String get room_roleMember => 'Mitglied';

  @override
  String get room_roleReadOnly => 'nur Lesen';

  @override
  String room_clockOff(int minutes) {
    return 'Die Uhr des Raums weicht um etwa $minutes Min. ab — Nachrichtenzeiten können falsch sein';
  }

  @override
  String get room_fixClock => 'Uhr stellen';

  @override
  String get room_clockSyncSent => 'Zeitabgleich an den Raum gesendet';

  @override
  String get room_readOnlyNotice =>
      'Nur Lesen: Der Raum hat dein Passwort nicht akzeptiert, deine Nachrichten erreichen andere Mitglieder nicht.';

  @override
  String get room_postAnnouncement => 'Ankündigung senden';

  @override
  String get room_postAnnouncementSubtitle =>
      'Eine Nachricht im Namen des Raums an alle Mitglieder senden';

  @override
  String get room_announcementSent => 'Ankündigung veröffentlicht';

  @override
  String get room_announcementFailed => 'Senden der Ankündigung fehlgeschlagen';

  @override
  String get room_users => 'Raum-Benutzer';

  @override
  String get room_usersSubtitle => 'Admins ansehen und Rollen festlegen';

  @override
  String get room_usersAdminsNote =>
      'Der Raum listet nur seine Admins. Mitglieder mit Raum-Passwort werden nicht angezeigt.';

  @override
  String get room_usersLoadFailed => 'Admin-Liste konnte nicht geladen werden';

  @override
  String get room_setUserRole => 'Benutzerrolle festlegen';

  @override
  String get room_removeAccess => 'Zugang entfernen';

  @override
  String get room_removeOnlyUnknown =>
      'Dieser Benutzer ist nicht in deinen Kontakten und kann daher nur entfernt, nicht geändert werden.';

  @override
  String get room_roleUpdated => 'Rolle aktualisiert';

  @override
  String get room_roleUpdateFailed => 'Rollenänderung fehlgeschlagen';

  @override
  String get room_postsStored => 'Gespeicherte Beiträge';

  @override
  String get room_postsDelivered => 'Zugestellte Beiträge';

  @override
  String get room_reloadPosts => 'Letzte Beiträge neu laden';

  @override
  String get room_reloadPostsExplain =>
      'Bittet den Raum, seine letzten Beiträge erneut zu senden (er speichert bis zu 32). Du wirst nach dem Raum-Passwort gefragt. Vorhandene Nachrichten bleiben erhalten.';

  @override
  String get room_reloadFailed =>
      'Raum konnte auf dem Funkgerät nicht zurückgesetzt werden';

  @override
  String get companionCli_title => 'Befehlszeile';

  @override
  String get companionCli_settingsSubtitle =>
      'Textbefehle für dieses Funkgerät eingeben';

  @override
  String get companionCli_rebooting => 'Funkgerät wird neu gestartet…';

  @override
  String get companionCli_cancelled => 'Abgebrochen';

  @override
  String get companionCli_poweringOff => 'Funkgerät wird ausgeschaltet…';

  @override
  String get companionCli_noReply =>
      'Keine Antwort vom Funkgerät. Bitte erneut versuchen.';

  @override
  String get companionCli_powerOffTitle => 'Funkgerät ausschalten?';

  @override
  String get companionCli_powerOffBody =>
      'Es bleibt aus, bis Sie seine Taste drücken oder es an den Strom anschließen.';

  @override
  String get companionCli_powerOff => 'Ausschalten';

  @override
  String get companionCli_quickBoard => 'Platine';

  @override
  String get companionCli_quickWifiStatus => 'WLAN-Status';

  @override
  String get companionCli_quickWifiAddress => 'WLAN-Adresse';

  @override
  String get companionCli_helpBoard =>
      'Zeigt Hersteller und Modell der Platine.';

  @override
  String get companionCli_helpReboot => 'Startet das Funkgerät neu.';

  @override
  String get companionCli_helpPowerOff => 'Schaltet das Funkgerät aus.';

  @override
  String get companionCli_helpSetPin =>
      'Legt die Bluetooth-Kopplungs-PIN fest. Gilt nach einem Neustart.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Legt die Stunden fest, die für die Uhr auf dem eigenen Display des Funkgeräts zu UTC addiert werden (-12 bis +14).';

  @override
  String get companionCli_helpSetTx =>
      'Legt die Sendeleistung in dBm fest. Gilt sofort.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Legt die Störschwelle in dB fest. 0 schaltet die Störungserkennung aus.';

  @override
  String get companionCli_helpSetCad =>
      'Hört vor dem Senden auf andere Funkgeräte (Kanalaktivitätserkennung).';

  @override
  String get companionCli_helpSetRxGain =>
      'Erhöhte Empfangsverstärkung, bei Funkgeräten mit SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bytes pro Repeater in einer Route: 0 = 1 Byte, 1 = 2 Bytes, 2 = 3 Bytes.';

  @override
  String get companionCli_helpWifiStatus =>
      'Zeigt, ob das Funkgerät im WLAN ist.';

  @override
  String get companionCli_helpWifiIp =>
      'Zeigt die Adresse des Funkgeräts im WLAN.';

  @override
  String get companionCli_helpWifiSsid =>
      'Legt den WLAN-Namen fest. Gilt nach einem Neustart.';

  @override
  String get companionCli_helpWifiPwd =>
      'Legt das WLAN-Passwort fest. Gilt nach einem Neustart.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Schaltet WLAN ein (1) oder aus (0). Gilt nach einem Neustart.';

  @override
  String get companionCli_helpWifiClear =>
      'Vergisst das WLAN. Gilt nach einem Neustart.';

  @override
  String get companionCli_remoteNoReply =>
      'Keine Antwort. Das andere Funkgerät braucht Firmware 1.18 oder neuer und muss Ihnen die Nutzung seiner Befehlszeile erlauben.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Gesendet. Ein Funkgerät antwortet nicht auf einen Neustart oder das Ausschalten.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name hat versucht, die Befehlszeile Ihres Funkgeräts zu nutzen: „$command“. Das wurde nicht erlaubt.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Hat versucht, die Befehlszeile Ihres Funkgeräts zu nutzen: „$command“. Das wurde nicht erlaubt.';
  }

  @override
  String get contact_remoteCli => 'Fernzugriff auf Befehlszeile erlauben';

  @override
  String get contact_remoteCliSubtitle =>
      'Lässt diesen Kontakt Befehle auf Ihrem Funkgerät ausführen';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return '$name Ihr Funkgerät steuern lassen?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name kann dann die Einstellungen Ihres Funkgeräts ändern, Ihr WLAN-Passwort lesen, Ihr Funkgerät umbenennen und es neu starten oder ausschalten. Erlauben Sie das nur jemandem, dem Sie voll vertrauen.';
  }

  @override
  String get contact_remoteCliAllow => 'Erlauben';

  @override
  String get connection_secondApp =>
      'Eine andere App ist mit diesem Funkgerät verbunden. Nachrichten und Einstellungen können durcheinandergeraten. Schließen Sie die andere App.';

  @override
  String get wifi_title => 'WLAN';

  @override
  String get wifi_settingsSubtitle => 'Netzwerk, Passwort und Verbindung';

  @override
  String get wifi_use => 'WLAN verwenden';

  @override
  String get wifi_networkName => 'Netzwerkname';

  @override
  String get wifi_password => 'Passwort';

  @override
  String get wifi_passwordUnchanged => 'Unverändert';

  @override
  String get wifi_showPassword => 'Passwort anzeigen';

  @override
  String get wifi_nameMissing => 'Netzwerknamen eingeben';

  @override
  String get wifi_nameTooLong =>
      'Der Netzwerkname ist zu lang (höchstens 32 Bytes)';

  @override
  String get wifi_passwordTooLong =>
      'Das Passwort ist zu lang (höchstens 63 Bytes)';

  @override
  String get wifi_savedRestart =>
      'Gespeichert. WLAN-Änderungen gelten nach dem Neustart des Funkgeräts.';

  @override
  String get wifi_forget => 'Netzwerk vergessen';

  @override
  String get wifi_forgetConfirm =>
      'Dieses WLAN vergessen? Nach dem Neustart nutzt das Funkgerät kein WLAN mehr.';

  @override
  String wifi_notAccepted(String reply) {
    return 'Das Funkgerät hat das nicht akzeptiert: $reply';
  }

  @override
  String get wifi_noReply =>
      'Keine Antwort vom Funkgerät. Bitte erneut versuchen.';

  @override
  String get wifi_restartTitle => 'Funkgerät neu starten?';

  @override
  String get wifi_later => 'Später';

  @override
  String get wifi_loadFailed =>
      'Die WLAN-Einstellungen konnten nicht vom Funkgerät gelesen werden.';

  @override
  String wifi_connectedTo(String address) {
    return 'Verbunden · $address';
  }

  @override
  String get wifi_notConnected => 'Nicht mit WLAN verbunden';

  @override
  String wifi_portNote(int port) {
    return 'Apps im selben Netzwerk können sich über Port $port verbinden';
  }

  @override
  String get wifi_connectOverWifi => 'Über WLAN verbinden';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax trennt die Verbindung zu diesem Funkgerät und öffnet den TCP-Bildschirm mit $address, Port $port bereits ausgefüllt. Tippen Sie dort auf Verbinden.';
  }

  @override
  String get wifi_noteRestart =>
      'Änderungen gelten nach dem Neustart des Funkgeräts.';

  @override
  String get wifi_noteSecurity =>
      'Jeder in Ihrem WLAN kann sich über Port 5000 mit dem Funkgerät verbinden. Dafür gibt es kein Passwort.';

  @override
  String get wifi_noteBattery =>
      'WLAN hält das Funkgerät wach, daher ist der Akku schneller leer.';

  @override
  String get wifi_noteWrongPassword =>
      'Ist das Passwort falsch, versucht es das Funkgerät alle paar Sekunden erneut. Bluetooth funktioniert weiter.';

  @override
  String get room_selfDemoteWarning =>
      'Du änderst deinen eigenen Zugang. Gibst du deine Admin-Rolle ab, kann nur die Konsole des Raums sie zurückgeben.';

  @override
  String get scanner_offlineMaps => 'Offline-Karten';

  @override
  String get appSettings_offlineMaps => 'Offline-Karten';

  @override
  String get appSettings_offlineMapsNone => 'Keine heruntergeladen';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Regionen',
      one: '1 Region',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Seekartengebiete',
      one: '1 Seekartengebiet',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Updates verfügbar',
      one: '1 Update verfügbar',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Nur über WLAN herunterladen';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Downloads warten auf WLAN';

  @override
  String get offlineMaps_title => 'Offline-Karten';

  @override
  String get offlineMaps_tabMaps => 'Karten';

  @override
  String get offlineMaps_tabCharts => 'Seekarten';

  @override
  String get offlineMaps_chartsNotice => 'Nicht zur Navigation · Warum?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Vorgeschlagen · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Seekartengebiete nach Küste';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gebiete',
      one: '1 Gebiet',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '$count heruntergeladen';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '$count ausgewählt';
  }

  @override
  String get offlineMaps_selectAll => 'Alle auswählen';

  @override
  String get offlineMaps_clearSelection => 'Aufheben';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Auch in $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Noch nicht verfügbar';

  @override
  String get offlineMaps_chartsHint =>
      'NOAA-Seekarten werden nach Küste im Tab Seekarten ausgewählt.';

  @override
  String offlineMaps_chartsName(String area) {
    return 'NOAA-Seekarten $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Gebiete',
      one: '1 Gebiet',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Heruntergeladen';

  @override
  String get offlineMaps_refresh => 'Nach neuen Karten suchen';

  @override
  String get offlineMaps_loading => 'Verfügbare Karten werden geladen…';

  @override
  String get offlineMaps_serverError => 'Kartenserver nicht erreichbar';

  @override
  String get offlineMaps_unavailable => 'Noch keine Karten verfügbar';

  @override
  String get offlineMaps_unavailableHint => 'Später erneut prüfen.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Noch keine NOAA-Seekarten verfügbar';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Liste vom $date wird angezeigt';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Aktualisieren Sie MeshTrax, um die neuesten Karten zu erhalten.';

  @override
  String get offlineMaps_world => 'Welt';

  @override
  String get offlineMaps_suggested => 'Vorgeschlagen';

  @override
  String get offlineMaps_regions => 'Regionen';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regionen in $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count darin';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size Offline-Karten auf diesem Gerät';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size Offline-Karten auf der SD-Karte';
  }

  @override
  String get offlineMaps_storeOn => 'Karten speichern auf';

  @override
  String get offlineMaps_storeOnCard => 'SD-Karte';

  @override
  String get offlineMaps_storeOnPhone => 'Dieses Handy';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size frei';
  }

  @override
  String get offlineMaps_cardNotIn => 'Nicht im Handy';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Karten werden auf die SD-Karte verschoben: $done von $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Karten werden auf dieses Handy verschoben: $done von $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Die Karten sind kopiert. Schließen Sie MeshTrax und öffnen Sie es erneut, um das Verschieben abzuschließen.';

  @override
  String get offlineMaps_moveWaiting =>
      'Die Karten sind kopiert. Um das Verschieben abzuschließen, lassen Sie die Karten-Downloads fertig werden oder brechen Sie sie ab, schließen Sie dann MeshTrax und öffnen Sie es erneut.';

  @override
  String get offlineMaps_moveReopen =>
      'Schließen Sie MeshTrax und öffnen Sie es erneut, um Karten auf diesem Handy zu speichern.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Nicht genug Platz zum Verschieben der Karten: $needed nötig, $free frei.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Nicht genug Platz zum Herunterladen: $needed nötig, $free frei.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Verschieben der Karten abgebrochen: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'Die SD-Karte mit Ihren Karten ist nicht im Handy. Setzen Sie sie wieder ein und öffnen Sie MeshTrax erneut, oder speichern Sie Karten auf diesem Handy.';

  @override
  String get offlineMaps_cardTakenOut =>
      'Die SD-Karte mit Ihren Karten wurde entfernt. Setzen Sie sie wieder ein, schließen Sie dann MeshTrax und öffnen Sie es erneut.';

  @override
  String get offlineMaps_cardBack =>
      'Die SD-Karte ist wieder da. Schließen Sie MeshTrax und öffnen Sie es erneut, um ihre Karten zu nutzen.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Downloads warten: Die SD-Karte mit Ihren Karten ist nicht eingesetzt.';

  @override
  String offlineMaps_updates(int count) {
    return 'Updates ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Alle aktualisieren $size';
  }

  @override
  String get offlineMaps_downloading => 'Wird heruntergeladen';

  @override
  String get offlineMaps_update => 'Aktualisieren';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Heruntergeladen am $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Update verfügbar';

  @override
  String get offlineMaps_otherFiles => 'Andere Kartendateien';

  @override
  String get offlineMaps_emptyTitle => 'Noch keine Offline-Karten';

  @override
  String get offlineMaps_emptyBody =>
      'Laden Sie eine Region herunter, um die Karte ohne Verbindung zu nutzen.';

  @override
  String get offlineMaps_findMaps => 'Karten finden';

  @override
  String offlineMaps_deleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Dadurch werden $size frei. Sie können sie später erneut herunterladen.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Dadurch werden $size frei. Diese Datei ist nicht im Kartenkatalog und kann daher nicht erneut heruntergeladen werden.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name gelöscht';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done von $total';
  }

  @override
  String get offlineMaps_kindMap => 'Karte';

  @override
  String get offlineMaps_kindMapDetail => 'OpenStreetMap: Straßen, Wege, Orte';

  @override
  String get offlineMaps_kindContours => 'Höhenlinien';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Linien gleicher Höhe, auch für die Sichtlinie genutzt';

  @override
  String get offlineMaps_kindUsgs => 'USGS-Topokarte';

  @override
  String get offlineMaps_kindUsgsDetail => 'Wege, Bäche, Schutzgebiete';

  @override
  String get offlineMaps_kindTerrain => 'Reliefschattierung';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Hügel und Berge, schattiert unter der Karte';

  @override
  String get offlineMaps_kindCharts => 'NOAA-Seekarten';

  @override
  String get offlineMaps_usOnly => 'Nur USA';

  @override
  String offlineMaps_download(String size) {
    return '$size herunterladen';
  }

  @override
  String get offlineMaps_downloadTotal => 'Herunterladen';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Großer Download ($size). Nutzen Sie WLAN und lassen Sie Ihr Gerät dabei laden.';
  }

  @override
  String get offlineMaps_waiting => 'Warten…';

  @override
  String get offlineMaps_checking => 'Download wird geprüft…';

  @override
  String get offlineMaps_retrying => 'Neuer Versuch…';

  @override
  String offlineMaps_failed(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String get offlineMaps_pause => 'Pausieren';

  @override
  String get offlineMaps_resume => 'Fortsetzen';

  @override
  String get offlineMaps_deleteRegion => 'Region löschen';

  @override
  String get offlineMaps_notInCatalogue => 'Für diese Region nicht verfügbar';

  @override
  String get offlineMaps_notificationRunning => 'Wird heruntergeladen';

  @override
  String get offlineMaps_notificationPaused => 'Download pausiert';

  @override
  String get offlineMaps_notificationFailed => 'Download fehlgeschlagen';

  @override
  String get map_notForNavigation => 'Nicht zur Navigation';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax zeichnet diese Karten aus den Seekartendaten der NOAA, damit Sie das Wasser rund um Ihre Funkgeräte sehen und planen können. Es sind keine amtlichen Seekarten. Navigieren Sie nicht danach.';

  @override
  String get map_chartsNoticeWhy => 'Warum:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Sie veralten. Die NOAA berichtigt ihre Seekarten ständig; eine heruntergeladene Karte bleibt unverändert, bis Sie sie unter Offline-Karten aktualisieren.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Sie lassen Dinge weg. Viele Kartensymbole, Feuersektoren und Hinweise werden nicht gezeichnet, und manche Beschriftungen erscheinen erst beim Hineinzoomen.';

  @override
  String get map_chartsNoticePositions =>
      'Positionen können falsch oder veraltet sein. GPS kann 10 m (30 ft) oder mehr danebenliegen, und ein Knoten ist nur dort, wo er sich zuletzt gemeldet hat.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax ist kein zertifizierter Kartenplotter.';

  @override
  String get map_chartsNoticeUse =>
      'Verwenden Sie zur Navigation amtliche, aktuelle NOAA-Seekarten (auf Papier oder NOAA-ENCs in einem zertifizierten Kartenplotter) mit den neuesten Nachrichten für Seefahrer.';

  @override
  String get map_downloadForDetail => 'Region für mehr Details herunterladen';

  @override
  String get map_noCharts => 'Hier keine Seekarten';

  @override
  String get map_myLocation => 'Mein Standort';

  @override
  String get map_zoomIn => 'Vergrößern';

  @override
  String get map_zoomOut => 'Verkleinern';

  @override
  String get gps_on => 'GPS an';

  @override
  String get gps_off => 'GPS aus';

  @override
  String get gps_noPosition =>
      'Noch keine Position. Im Freien kann die erste einige Minuten dauern.';

  @override
  String get gps_position => 'Position';

  @override
  String get gps_altitude => 'Höhe';

  @override
  String get gps_turnOnTitle => 'GPS einschalten?';

  @override
  String get gps_turnOnBody =>
      'Das GPS des Funkgeräts ist aus. Ein Fix kann einige Minuten dauern.';

  @override
  String get gps_turnOn => 'Einschalten';

  @override
  String get gps_notNow => 'Nicht jetzt';

  @override
  String get map_zoomInForCharts => 'Hineinzoomen, um Ihre Seekarten zu sehen';

  @override
  String map_downloadRegion(String region, String size) {
    return '$region herunterladen · $size';
  }

  @override
  String get mapLayers_title => 'Kartenebenen';

  @override
  String get mapLayers_mapType => 'Kartentyp';

  @override
  String get mapLayers_standard => 'Standard';

  @override
  String get mapLayers_usgs => 'USGS-Topo';

  @override
  String get mapLayers_charts => 'Seekarten';

  @override
  String get mapLayers_notDownloaded => 'Nicht heruntergeladen';

  @override
  String get mapLayers_details => 'Kartendetails';

  @override
  String get mapLayers_contours => 'Höhenlinien';

  @override
  String get mapLayers_hillShading => 'Reliefschattierung';

  @override
  String get mapLayers_places => 'Orte';

  @override
  String get mapLayers_parks => 'Parks';

  @override
  String get mapLayers_dark => 'Dunkle Karte';

  @override
  String get mapLayers_downloadedAreas => 'Heruntergeladene Gebiete';

  @override
  String get mapLayers_nodes => 'Knoten';

  @override
  String get mapLayers_pins => 'Pins';

  @override
  String get mapLayers_guessed => 'Geschätzt';

  @override
  String get mapLayers_moreFilters => 'Weitere Filter';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Zuletzt gesehen, Schlüsselpräfix, Überlappungen';

  @override
  String get map_legend => 'Legende';

  @override
  String get scanner_map => 'Karte';

  @override
  String get structured_openMap => 'Karte öffnen';

  @override
  String get structured_addToCalendar => 'Zum Kalender hinzufügen';

  @override
  String get structured_details => 'Details';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Termin';

  @override
  String get structured_notice => 'Hinweis';

  @override
  String get structured_repeaterStatus => 'Repeater-Status';

  @override
  String get repeaterStatus_stateCritical => 'kritisch';

  @override
  String get repeaterStatus_stateVeryLow => 'sehr niedrig';

  @override
  String get repeaterStatus_stateLow => 'niedrig';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'wartet auf seine Anzeige';

  @override
  String get repeaterStatus_unreachable => 'nicht erreichbar';

  @override
  String get repeaterStatus_noReading => 'kein Messwert';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'Weiterleiten an';

  @override
  String get repeaterStatus_repeatOff => 'Weiterleiten aus';

  @override
  String repeaterStatus_minutes(int count) {
    return '$count Min.';
  }

  @override
  String repeaterStatus_hours(int count) {
    return '$count Std.';
  }

  @override
  String repeaterStatus_days(int count) {
    return '$count T.';
  }

  @override
  String repeaterStatus_ago(String time) {
    return 'vor $time';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'nächste Abfrage in $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abfragen verpasst',
      one: '1 Abfrage verpasst',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'war $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'letzte Stufe $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'für $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'Messwert $value verworfen';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Seite $page von $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Nur Simulation';

  @override
  String get structured_allDay => 'Ganztägig';

  @override
  String get structured_calendarFailed =>
      'Kalender konnte nicht geöffnet werden';

  @override
  String get structured_today => 'Heute';

  @override
  String get structured_tomorrow => 'Morgen';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count Tagen',
      one: 'In 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Vorbei';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Tag $day von $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Tage',
      one: '1 Tag',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Enddatum';

  @override
  String get dialog_eventSameDay => 'Gleicher Tag';

  @override
  String get structured_map => 'Karte';

  @override
  String get structured_navigate => 'Navigieren';

  @override
  String get route_otherApp => 'In anderer App öffnen';

  @override
  String get navigate_otherApp => 'Andere App';

  @override
  String get navigate_showDownload => 'Download anzeigen';

  @override
  String get navigate_pickStart => 'Start wählen';

  @override
  String navigate_routingMissing(String region) {
    return 'Offline-Routen für $region sind nicht auf diesem Telefon.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Der Download hat $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Für dieses Gebiet gibt es noch keine Offline-Routen.';

  @override
  String get navigate_noPosition =>
      'Keine GPS-Position. Wählen Sie einen Start auf der Karte oder nutzen Sie eine andere App.';

  @override
  String get structured_channel => 'Kanal';

  @override
  String get structured_contact => 'Kontakt';

  @override
  String get structured_room => 'Raum';

  @override
  String get structured_repeater => 'Repeater';

  @override
  String get structured_sensor => 'Sensor';

  @override
  String get structured_joinChannel => 'Kanal beitreten';

  @override
  String get structured_addContact => 'Kontakt hinzufügen';

  @override
  String get structured_addRoom => 'Raum hinzufügen';

  @override
  String get structured_addRepeater => 'Repeater hinzufügen';

  @override
  String get structured_addSensor => 'Sensor hinzufügen';

  @override
  String get structured_open => 'Chat öffnen';

  @override
  String get structured_added => 'Hinzugefügt';

  @override
  String get tray_add => 'Hinzufügen';

  @override
  String get tray_myLocation => 'Mein Standort';

  @override
  String get tray_pointOnMap => 'Punkt auf der Karte';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Termin';

  @override
  String get tray_notice => 'Hinweis';

  @override
  String get tray_noRadioPosition =>
      'Ihr Funkgerät hat noch keine Position. Wählen Sie eine auf der Karte.';

  @override
  String get location_sendPositionOnly => 'Nur die Position';

  @override
  String get location_sendWithMotion =>
      'Position, Richtung, Geschwindigkeit und Höhe';

  @override
  String get location_time => 'Zeitpunkt';

  @override
  String get location_timeNow => 'Jetzt';

  @override
  String get location_motionNotKnown =>
      'Richtung und Geschwindigkeit sind noch nicht bekannt';

  @override
  String get add_title => 'Neuer Kanal oder Kontakt';

  @override
  String get add_or => 'Oder';

  @override
  String get add_hashtagRow => 'Einem Hashtag-Kanal beitreten';

  @override
  String get add_hashtagRowHelp => 'Geben Sie den Namen nach dem # ein';

  @override
  String get add_keyRow => 'Name und Schlüssel eingeben';

  @override
  String get add_keyRowHelp =>
      'Geheimer Schlüssel eines Kanals oder öffentlicher Schlüssel eines Kontakts';

  @override
  String get add_name => 'Name';

  @override
  String get add_key => 'Schlüssel';

  @override
  String get add_keyInvalid =>
      'Der Schlüssel eines Kanals hat 32 Zeichen, der eines Kontakts 64.';

  @override
  String get add_typePerson => 'Person';

  @override
  String get add_box => 'Einfügen oder eingeben';

  @override
  String get add_boxHint =>
      'Ein meshcore://-Link, <key:type:name>, #hashtag oder ein Schlüssel';

  @override
  String get add_paste => 'Einfügen';

  @override
  String get add_clipboardEmpty => 'Es gibt nichts zum Einfügen.';

  @override
  String get add_unreadableTitle => 'Noch nichts zum Hinzufügen';

  @override
  String get add_unreadable =>
      'Für einen Kontakt: ein meshcore://-Link, <key:type:name>, eine Kontaktkarte oder ein Schlüssel mit 64 Zeichen. Für einen Kanal: ein meshcore://-Link, ein #hashtag oder ein geheimer Schlüssel mit 32 Zeichen samt Namen.';

  @override
  String get add_contactName => 'Name (optional)';

  @override
  String get add_scanInstructions =>
      'QR-Code eines Kontakts oder Kanals scannen';

  @override
  String get add_scanUnreadable =>
      'Dieser QR-Code ist weder ein Kontakt noch ein Kanal.';

  @override
  String get copy_link => 'Link kopieren';

  @override
  String get copy_asText => 'Als Text kopieren';

  @override
  String get share_asText => 'Als Text';

  @override
  String get dialog_insert => 'Einfügen';

  @override
  String get dialog_eventTitle => 'Titel';

  @override
  String get dialog_eventDate => 'Datum';

  @override
  String get dialog_eventStart => 'Beginn';

  @override
  String get dialog_eventEnd => 'Ende';

  @override
  String get dialog_eventNoEnd => 'Keine Endzeit';

  @override
  String get dialog_eventPlace => 'Ort (optional)';

  @override
  String get dialog_pickOnMap => 'Auf der Karte wählen';

  @override
  String get dialog_sosTitle => 'SOS senden';

  @override
  String get dialog_sosText => 'Was ist passiert?';

  @override
  String get sos_alsoPublic => 'Auch an Public senden';

  @override
  String get sos_alsoPublicHint =>
      'Jeder in Reichweite kann es samt Ihrer Position lesen. Wird einmal gesendet.';

  @override
  String get sos_askingRadio => 'Funkgerät wird nach seiner Position gefragt …';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Position des Funkgeräts von $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Keine neue Position. Letzte bekannte: $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Letzte bekannte Position, Alter unbekannt.';

  @override
  String get sos_positionTyped =>
      'Ihre eigene Position: Jede Wiederholung sendet sie.';

  @override
  String get sos_repeats =>
      'Wiederholt sich alle 2 Min. mit Ihrer Position, bis Sie abbrechen; nach einem „Verstanden“ alle 5 Min.';

  @override
  String get sos_publicOnce => 'In Public geht es einmal raus.';

  @override
  String get sos_traxOnly => 'TRAX-Modus: Nur TRAX-Funkgeräte hören es.';

  @override
  String sos_replacesOther(String chat) {
    return 'Damit wird Ihr SOS in $chat abgebrochen.';
  }

  @override
  String get sos_active => 'Ihr SOS ist aktiv';

  @override
  String sos_lastSent(String time) {
    return 'Zuletzt gesendet $time';
  }

  @override
  String get sos_waitingForRadio => 'Wartet auf das Funkgerät zum Senden';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Verstanden ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Noch kein „Verstanden“';

  @override
  String get sos_cancel => 'SOS abbrechen';

  @override
  String sos_cancelBody(String chat) {
    return 'Alle in $chat erhalten „SOS cancelled“.';
  }

  @override
  String get sos_keep => 'SOS behalten';

  @override
  String get sos_cancelPending =>
      'SOS abgebrochen. Wird gesendet, sobald das Funkgerät verbunden ist.';

  @override
  String sos_stopped(String time) {
    return 'SOS beendet, als MeshTrax geschlossen wurde. Zuletzt gesendet $time.';
  }

  @override
  String get sos_sendAgain => 'Erneut senden';

  @override
  String get sos_gotIt => 'Verstanden';

  @override
  String sos_updated(String time) {
    return 'Aktualisiert $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Abgebrochen $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Gesendet $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Ihr SOS ist aktiv · zuletzt gesendet $time';
  }

  @override
  String get sos_activeWaiting =>
      'Ihr SOS ist aktiv · wartet auf das Funkgerät';

  @override
  String get sos_stoppedSendAgain => 'Ihr SOS wurde beendet · Erneut senden';

  @override
  String get sos_cancelledWaiting =>
      'SOS abgebrochen · wartet auf das Funkgerät';

  @override
  String get sos_dndStepsSamsung =>
      'Die Einstellungen öffnen sich bei „Nicht stören“. Tippen Sie auf „App-Benachrichtigungen“, dann auf „Apps hinzufügen“, wählen Sie MeshTrax und schalten Sie nur „SOS-Alarme“ ein.';

  @override
  String get sos_dndStepsOther =>
      'Die Einstellungen öffnen sich bei „SOS-Alarme“: Schalten Sie „Bitte nicht stören“ ignorieren ein. Hat Ihr Handy dort keinen solchen Schalter, öffnen Sie „Bitte nicht stören“, suchen Sie die Apps, die unterbrechen dürfen, fügen Sie MeshTrax hinzu und schalten Sie „SOS-Alarme“ ein.';

  @override
  String get notification_sosChannel => 'SOS-Alarme';

  @override
  String get notification_sosChannelDescription =>
      'Ein SOS an Sie oder in einem Ihrer Chats';

  @override
  String notification_sosFrom(String name) {
    return 'SOS von $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS von $name abgebrochen';
  }

  @override
  String get notification_mySosChannel => 'Ihr SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Ihr eigenes SOS, solange es aktiv ist';

  @override
  String get appSettings_sosAlerts => 'SOS-Alarme';

  @override
  String get appSettings_sosAlways =>
      'Ein SOS alarmiert immer, auch in einem stummgeschalteten Chat oder bei ausgeschalteten Nachrichtenbenachrichtigungen.';

  @override
  String get appSettings_sosThroughDnd =>
      'Er ertönt auch bei „Bitte nicht stören“.';

  @override
  String get appSettings_sosLetThroughDnd =>
      '„Bitte nicht stören“ schaltet ihn stumm. Tippen, um ihn durchzulassen.';

  @override
  String get appSettings_sosBlocked =>
      'Das Telefon hat SOS-Alarme ausgeschaltet. Tippen, um sie einzuschalten.';

  @override
  String get appSettings_sosApple =>
      'Fokus und Stummmodus können ihn auf diesem Gerät weiterhin stummschalten.';

  @override
  String get appSettings_sosOff =>
      'Benachrichtigungen sind aus, daher auch SOS-Alarme.';

  @override
  String get dialog_noticeTitle => 'Hinweis';

  @override
  String get dialog_noticeText => 'Was sollen alle wissen?';

  @override
  String get dialog_labelTitle => 'Punkt auf der Karte';

  @override
  String get dialog_note => 'Notiz (optional)';

  @override
  String get paste_convertLocation =>
      'Sieht aus wie ein Kartenlink. In einen Standort umwandeln?';

  @override
  String get paste_convertEvent =>
      'Sieht aus wie ein geteilter Kalendertermin. In einen Termin umwandeln?';

  @override
  String get paste_convert => 'Umwandeln';

  @override
  String get paste_resolveFailed => 'Link konnte nicht aufgelöst werden';

  @override
  String get paste_shortLinkNoPosition =>
      'Dieser Kurzlink enthält keine Position. Öffnen Sie ihn in Ihrer Karten-App und kopieren Sie die Koordinaten.';

  @override
  String get pinned_dismiss => 'Ausblenden';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Kanal $name beitreten?';
  }

  @override
  String link_addContactBody(String name) {
    return '$name zu Ihren Kontakten hinzufügen?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Sie sind bereits in $name';
  }

  @override
  String link_channelJoined(String name) {
    return '$name beigetreten';
  }

  @override
  String get map_pickPositionHint =>
      'Tippen Sie auf die Karte, um eine Position zu wählen';

  @override
  String get map_legendMesh => 'Mesh';

  @override
  String get chartLegend_title => 'Seekartensymbole';

  @override
  String get chartLegend_sectionBuoys => 'Tonnen und Baken';

  @override
  String get chartLegend_sectionLights => 'Leuchtfeuer';

  @override
  String get chartLegend_sectionHazards => 'Gefahren';

  @override
  String get chartLegend_sectionTides => 'Gezeiten und Strömungen';

  @override
  String get chartLegend_sectionDepths => 'Tiefen und Meeresgrund';

  @override
  String get chartLegend_sectionAreas => 'Gebiete, Wege und Linien';

  @override
  String get chartLegend_sectionLandmarks => 'Landmarken';

  @override
  String get chartLegend_sectionAbbreviations => 'Abkürzungen';

  @override
  String get chartLegend_chartNo1 => 'Alle Kartensymbole: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Grüne Stumpftonne';

  @override
  String get chartLegend_portBuoyHint => 'Von See kommend links liegen lassen';

  @override
  String get chartLegend_starboardBuoy => 'Rote Spitztonne';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Beim Einlaufen rechts liegen lassen: Rot liegt auf dem Rückweg rechts';

  @override
  String get chartLegend_junctionBuoy => 'Gebänderte Tonne';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Eine Fahrwassergabelung: wie die Farbe ihres obersten Bandes behandeln';

  @override
  String get chartLegend_safeWaterBuoy => 'Rot-weiße Streifen';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Ringsum sicheres Wasser, oft an einer Fahrwassereinfahrt';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Schwarz-rote Bänder';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Kleine Gefahrenstelle mit sicherem Wasser ringsum: Abstand halten';

  @override
  String get chartLegend_specialBuoy => 'Gelbe Tonne';

  @override
  String get chartLegend_specialBuoyHint =>
      'Sonderzeichen, nicht zum Navigieren: Ankerplatz, Kabel, Forschung';

  @override
  String get chartLegend_cardinalBuoy => 'Schwarz und gelb';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Kardinalzeichen: auf der Seite passieren, nach der es benannt ist (in den USA selten)';

  @override
  String get chartLegend_mooringBuoy => 'Festmachertonne';

  @override
  String get chartLegend_portBeacon => 'Grüne viereckige Bake';

  @override
  String get chartLegend_portBeaconHint =>
      'Wie eine grüne Tonne: beim Einlaufen links liegen lassen';

  @override
  String get chartLegend_starboardBeacon => 'Rote dreieckige Bake';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Wie eine rote Tonne: beim Einlaufen rechts liegen lassen';

  @override
  String get chartLegend_otherBeacon => 'Rautenförmige Bake';

  @override
  String get chartLegend_otherBeaconHint =>
      'Information oder Warnung, keine Fahrwasserseite';

  @override
  String get chartLegend_beaconTower => 'Leuchtturm oder Bakengerüst';

  @override
  String get chartLegend_topmark => 'Toppzeichen';

  @override
  String get chartLegend_topmarkHint =>
      'Die Form oben auf einem Zeichen ergänzt seine Bedeutung';

  @override
  String get chartLegend_light => 'Leuchtfeuer';

  @override
  String get chartLegend_lightHint =>
      'Das magentafarbene Lichtsymbol markiert ein Feuer; seine Beschriftung zeigt die Kennung';

  @override
  String get chartLegend_lightExample => 'Grünes Blitzfeuer, alle 4 Sekunden';

  @override
  String get chartLegend_lightExampleHint =>
      'Beschriftung eines Feuers: Kennung, Farbe, dann Wiederkehr';

  @override
  String get chartLegend_lightFixed => 'Festfeuer';

  @override
  String get chartLegend_lightFixedHint => 'Ein gleichbleibendes Licht';

  @override
  String get chartLegend_lightFlashing => 'Blitzfeuer';

  @override
  String get chartLegend_lightFlashingHint =>
      'Kurze Blitze, dazwischen längere Dunkelheit';

  @override
  String get chartLegend_lightGroup => 'Gruppenblitz';

  @override
  String get chartLegend_lightGroupHint =>
      'Blitze in Gruppen, hier 2, dann dunkel';

  @override
  String get chartLegend_lightComposite => 'Zusammengesetzte Gruppe';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 Blitze, dann 1: markiert eine Fahrwassergabelung';

  @override
  String get chartLegend_lightQuick => 'Funkelfeuer';

  @override
  String get chartLegend_lightQuickHint => 'Etwa ein Blitz pro Sekunde';

  @override
  String get chartLegend_lightIsophase => 'Gleichtaktfeuer';

  @override
  String get chartLegend_lightIsophaseHint =>
      'Licht und Dunkelheit gleich lang';

  @override
  String get chartLegend_lightOcculting => 'Unterbrochenes Feuer';

  @override
  String get chartLegend_lightOccultingHint => 'Länger an als aus';

  @override
  String get chartLegend_lightMorse => 'Morsezeichen A';

  @override
  String get chartLegend_lightMorseHint => 'Kurz, lang: sicheres Wasser';

  @override
  String get chartLegend_lightAlternating => 'Wechselfeuer';

  @override
  String get chartLegend_lightAlternatingHint => 'Wechselt die Farbe';

  @override
  String get chartLegend_lightColours => 'Weiß, rot, grün, gelb';

  @override
  String get chartLegend_lightPeriod => 'Wiederkehr';

  @override
  String get chartLegend_lightPeriodHint => 'Sekunden für einen vollen Zyklus';

  @override
  String get chartLegend_rock => 'Unterwasserfelsen';

  @override
  String get chartLegend_rockHint => 'Immer bedeckt, kann aber flach liegen';

  @override
  String get chartLegend_rockAwash => 'Fels in Wasserhöhe';

  @override
  String get chartLegend_rockAwashHint =>
      'Bei Niedrigwasser nahe der Oberfläche';

  @override
  String get chartLegend_rockCovers => 'Trockenfallender Fels';

  @override
  String get chartLegend_rockCoversHint =>
      'Bei Niedrigwasser sichtbar, bei Hochwasser bedeckt';

  @override
  String get chartLegend_wreckDangerous => 'Gefährliches Wrack';

  @override
  String get chartLegend_wreckDangerousHint => 'Flach genug, um aufzulaufen';

  @override
  String get chartLegend_wreck => 'Wrack';

  @override
  String get chartLegend_wreckHint =>
      'Tief genug für Boote an der Oberfläche; nicht ankern';

  @override
  String get chartLegend_wreckShowing => 'Sichtbares Wrack';

  @override
  String get chartLegend_wreckShowingHint => 'Ein Teil ragt aus dem Wasser';

  @override
  String get chartLegend_obstruction => 'Hindernis';

  @override
  String get chartLegend_obstructionHint =>
      'Etwas am Grund; mit Tiefe, falls bekannt';

  @override
  String get chartLegend_foulGround => 'Unreiner Grund';

  @override
  String get chartLegend_foulGroundHint =>
      'Überfahren ist sicher, aber nicht ankern oder mit Schleppnetz fischen';

  @override
  String get chartLegend_hazardArea => 'Grenze eines Gefahrengebiets';

  @override
  String get chartLegend_hazardAreaHint =>
      'Felsen, Wracks oder Hindernisse darin';

  @override
  String get chartLegend_pile => 'Pfahl oder Pfosten';

  @override
  String get chartLegend_floodStream => 'Flutstrom';

  @override
  String get chartLegend_floodStreamHint =>
      'Gezeitenstrom bei steigendem Wasser';

  @override
  String get chartLegend_ebbStream => 'Ebbstrom';

  @override
  String get chartLegend_ebbStreamHint => 'Gezeitenstrom bei fallendem Wasser';

  @override
  String get chartLegend_current => 'Strömung';

  @override
  String get chartLegend_currentHint =>
      'Fließt unabhängig von der Gezeit in dieselbe Richtung';

  @override
  String get chartLegend_rips => 'Stromkabbelung oder Wirbel';

  @override
  String get chartLegend_ripsHint => 'Unruhiges, wirbelndes Wasser';

  @override
  String get chartLegend_breakers => 'Brandung';

  @override
  String get chartLegend_breakersHint => 'Wellen, die über Untiefen brechen';

  @override
  String get chartLegend_sounding => 'Lotung';

  @override
  String get chartLegend_soundingHint =>
      'Tiefe bei durchschnittlichem Niedrigwasser';

  @override
  String get chartLegend_depthContour => 'Tiefenlinie';

  @override
  String get chartLegend_depthContourHint =>
      'Ihre Beschriftung gibt die Tiefe an';

  @override
  String get chartLegend_drying => 'Fällt bei Niedrigwasser trocken';

  @override
  String get chartLegend_dredged => 'Ausgebaggertes Fahrwasser';

  @override
  String get chartLegend_dredgedHint => 'Auf der angegebenen Tiefe gehalten';

  @override
  String get chartLegend_swept => 'Abgesuchtes Gebiet';

  @override
  String get chartLegend_sweptHint =>
      'Bis zur angegebenen Tiefe als frei geprüft';

  @override
  String get chartLegend_unsurveyed => 'Nicht vermessen';

  @override
  String get chartLegend_unsurveyedHint => 'Keine Tiefen gemessen';

  @override
  String get chartLegend_weed => 'Kelp oder Seetang';

  @override
  String get chartLegend_restricted => 'Beschränkungsgebiet';

  @override
  String get chartLegend_restrictedHint =>
      'Zugang eingeschränkt; die Striche zeigen nach innen';

  @override
  String get chartLegend_regulatedLimit => 'Grenze eines geregelten Gebiets';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Ankerplatz, Kabelgebiet, Schießgebiet und mehr: siehe Beschriftung';

  @override
  String get chartLegend_greyLimit =>
      'Verklappungsgebiet, Fischgrund oder Aquakultur';

  @override
  String get chartLegend_anchorage => 'Ankerplatz';

  @override
  String get chartLegend_anchorBerth => 'Ankerliegeplatz';

  @override
  String get chartLegend_noAnchoring => 'Ankern verboten';

  @override
  String get chartLegend_caution => 'Warngebiet';

  @override
  String get chartLegend_cautionHint => 'Hier besonders vorsichtig sein';

  @override
  String get chartLegend_trafficLane => 'Einbahnweg';

  @override
  String get chartLegend_trafficLaneHint =>
      'Große Schiffe, eine Richtung: rechtwinklig queren';

  @override
  String get chartLegend_separationZone => 'Trennzone';

  @override
  String get chartLegend_separationZoneHint =>
      'Zwischen Einbahnwegen: nicht befahren';

  @override
  String get chartLegend_precautionary => 'Vorsichtsgebiet';

  @override
  String get chartLegend_precautionaryHint =>
      'Schiffe laufen zusammen: Vorsicht';

  @override
  String get chartLegend_fairway => 'Fahrwasser';

  @override
  String get chartLegend_fairwayHint => 'Ein Hauptfahrwasser';

  @override
  String get chartLegend_track => 'Empfohlene Kurslinie';

  @override
  String get chartLegend_ferry => 'Fährlinie';

  @override
  String get chartLegend_leadingLine => 'Leitlinie';

  @override
  String get chartLegend_leadingLineHint =>
      'Die beiden Marken in Deckung halten, um im Fahrwasser zu bleiben';

  @override
  String get chartLegend_cable => 'Unterwasserkabel';

  @override
  String get chartLegend_cableHint => 'Nicht ankern';

  @override
  String get chartLegend_pipeline => 'Unterwasser-Rohrleitung';

  @override
  String get chartLegend_pipelineHint => 'Nicht ankern';

  @override
  String get chartLegend_overhead => 'Freileitung';

  @override
  String get chartLegend_overheadHint =>
      'Ihre Durchfahrtshöhe ist mit VC beschriftet';

  @override
  String get chartLegend_tower => 'Turm';

  @override
  String get chartLegend_windTurbine => 'Windkraftanlage';

  @override
  String get chartLegend_chimney => 'Schornstein';

  @override
  String get chartLegend_mast => 'Mast oder Antenne';

  @override
  String get chartLegend_church => 'Kirche oder Kirchturm';

  @override
  String get chartLegend_flagstaff => 'Flaggenmast';

  @override
  String get chartLegend_dome => 'Kuppel';

  @override
  String get chartLegend_landmark => 'Sonstige Landmarke';

  @override
  String get chartLegend_abbrAnch => 'Ankerplatz';

  @override
  String get chartLegend_abbrWk => 'Wrack';

  @override
  String get chartLegend_abbrBr => 'Brandung';

  @override
  String get chartLegend_abbrWd => 'Seetang';

  @override
  String get chartLegend_abbrVar => 'Missweisung';

  @override
  String get chartLegend_abbrVc =>
      'Durchfahrtshöhe unter einer Brücke oder Leitung';

  @override
  String get chartLegend_abbrTr => 'Turm';

  @override
  String get chartLegend_abbrCh => 'Kirche';

  @override
  String get chartLegend_abbrChy => 'Schornstein';

  @override
  String get chartLegend_abbrFs => 'Flaggenmast';

  @override
  String get chartLegend_abbrTk => 'Tank';

  @override
  String get chartLegend_abbrRBn => 'Funkfeuer';

  @override
  String get chartLegend_abbrCg => 'Station der Küstenwache';

  @override
  String get chartLegend_abbrRacon => 'Radarantwortbake: im Radar sichtbar';

  @override
  String get chartLegend_abbrFog =>
      'Nebelsignal: Horn, Glocke, Gong, Pfeife oder Sirene';

  @override
  String get chartLegend_abbrVAis =>
      'Virtuelles Seezeichen: nur per AIS sichtbar';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from bis $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Tiefer als $depth';
  }

  @override
  String get parkLegend_title => 'Park- und Wegsymbole';

  @override
  String get parkLegend_campsite => 'Campingplatz';

  @override
  String get parkLegend_picnicSite => 'Picknickplatz';

  @override
  String get parkLegend_shelter => 'Schutzhütte';

  @override
  String get parkLegend_toilets => 'Toiletten';

  @override
  String get parkLegend_drinkingWater => 'Trinkwasser';

  @override
  String get parkLegend_parking => 'Parkplatz';

  @override
  String get parkLegend_viewpoint => 'Aussichtspunkt';

  @override
  String get parkLegend_attraction => 'Sehenswürdigkeit';

  @override
  String get parkLegend_gate => 'Tor';

  @override
  String get parkLegend_telephone => 'Telefon';

  @override
  String get parkLegend_information => 'Infotafel';

  @override
  String get parkLegend_guidepost => 'Wegweiser';

  @override
  String get roadLegend_title => 'Straßen, Wege und Linien';

  @override
  String get roadLegend_freeway => 'Autobahn';

  @override
  String get roadLegend_majorRoad => 'Fernstraße oder Hauptstraße';

  @override
  String get roadLegend_road => 'Straße';

  @override
  String get roadLegend_track => 'Schotterstraße oder Feldweg';

  @override
  String get roadLegend_trail => 'Wanderweg';

  @override
  String get roadLegend_walkway => 'Fußweg oder Radweg';

  @override
  String get roadLegend_interstate => 'Interstate-Highway';

  @override
  String get roadLegend_usRoute => 'US-Highway';

  @override
  String get roadLegend_stateRoute => 'State Route';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Eisenbahn';

  @override
  String get roadLegend_stream => 'Fluss oder Bach';

  @override
  String get roadLegend_contour => 'Höhenlinie';

  @override
  String get roadLegend_park => 'Parkgrenze';

  @override
  String get roadLegend_wilderness => 'Wildnisgebiet oder Nationalforst';

  @override
  String get roadLegend_boundary => 'Bundesstaats- oder Countygrenze';

  @override
  String get dialog_noticeExpires => 'Gültig bis';

  @override
  String get dialog_noticeNoExpiry => 'Unbegrenzt';

  @override
  String get dialog_noticeExpiryRequired =>
      'Datum wählen (in Räumen erforderlich)';

  @override
  String get dialog_noticeExpiryTime => 'Uhrzeit';

  @override
  String get dialog_noticeEndOfDay => 'Ende des Tages';

  @override
  String structured_until(String when) {
    return 'Bis $when';
  }

  @override
  String get structured_expired => 'Abgelaufen';

  @override
  String get structured_announcement => 'Ankündigung';

  @override
  String structured_locationOf(String name) {
    return 'Standort von $name';
  }

  @override
  String get reaction_searchHint => 'Emoji suchen';

  @override
  String get reaction_noResults => 'Keine Emojis gefunden';

  @override
  String get share_qrAndLink => 'QR-Code und Link teilen';

  @override
  String get share_roomTitle => 'Raum teilen';

  @override
  String get share_contactTitle => 'Kontakt teilen';

  @override
  String get share_roomInstructions =>
      'Scannen, um diesen Raum hinzuzufügen. Zum Anmelden wird das Raum-Passwort benötigt.';

  @override
  String get share_contactInstructions =>
      'Scannen, um diesen Kontakt hinzuzufügen.';

  @override
  String get clearChat_body =>
      'Nachrichten dieses Chats auf diesem Gerät löschen. Neue Nachrichten kommen weiterhin hier an.';

  @override
  String get clearChat_olderThanDay => 'Älter als 1 Tag';

  @override
  String get clearChat_olderThanWeek => 'Älter als 1 Woche';

  @override
  String get clearChat_olderThanMonth => 'Älter als 1 Monat';

  @override
  String get clearChat_everything => 'Alle Nachrichten';

  @override
  String get chats_markAllRead => 'Alle als gelesen markieren';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Chats als gelesen markieren?',
      one: '1 Chat als gelesen markieren?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Markieren';

  @override
  String get chats_nothingUnread => 'Keine ungelesenen Nachrichten';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Die $count angezeigten Chats als gelesen markieren?',
      one: 'Den 1 angezeigten Chat als gelesen markieren?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Alle';

  @override
  String get chats_filterUnread => 'Ungelesen';

  @override
  String get chats_filterChannels => 'Kanäle';

  @override
  String get chats_filterPeople => 'Personen';

  @override
  String get chats_filterRooms => 'Räume';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Keine Kanäle',
      'people': 'Keine Chats mit Personen',
      'rooms': 'Keine Räume',
      'other': 'Keine Chats',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Keine ungelesenen Kanäle',
      'people': 'Keine ungelesenen Chats mit Personen',
      'rooms': 'Keine ungelesenen Räume',
      'other': 'Keine ungelesenen Chats',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Alle anzeigen';

  @override
  String get chats_draft => 'Entwurf';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Stummgeschaltet';

  @override
  String get chats_pin => 'Anheften';

  @override
  String get chats_unpin => 'Loslösen';

  @override
  String get chats_pinned => 'Angeheftet';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sie können bis zu $count Chats anheften',
      one: 'Sie können 1 Chat anheften',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Symbol ändern';

  @override
  String get chatIcon_onlyHere => 'Nur auf diesem Handy';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Symbole';

  @override
  String get chatIcon_photo => 'Foto';

  @override
  String get chatIcon_moreEmoji => 'Weitere Emojis';

  @override
  String get chatIcon_pickEmoji => 'Emoji auswählen';

  @override
  String get chatIcon_choosePhoto => 'Foto auswählen';

  @override
  String get chatIcon_takePhoto => 'Foto aufnehmen';

  @override
  String get chatIcon_remove => 'Symbol entfernen';

  @override
  String get chatIcon_cropTitle => 'Verschieben und skalieren';

  @override
  String get chatIcon_usePhoto => 'Foto verwenden';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Funkmast';

  @override
  String get chatIconName_radio => 'Funkgerät';

  @override
  String get chatIconName_test => 'Test';

  @override
  String get chatIconName_signal => 'Signal';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Warnung';

  @override
  String get chatIconName_medical => 'Medizin';

  @override
  String get chatIconName_fire => 'Brand';

  @override
  String get chatIconName_quake => 'Erdbeben';

  @override
  String get chatIconName_power => 'Strom';

  @override
  String get chatIconName_weather => 'Wetter';

  @override
  String get chatIconName_sun => 'Sonne';

  @override
  String get chatIconName_snow => 'Schnee';

  @override
  String get chatIconName_mountain => 'Berg';

  @override
  String get chatIconName_forest => 'Wald';

  @override
  String get chatIconName_water => 'Wasser';

  @override
  String get chatIconName_map => 'Karte';

  @override
  String get chatIconName_flag => 'Flagge';

  @override
  String get chatIconName_camp => 'Lager';

  @override
  String get chatIconName_waves => 'Wellen';

  @override
  String get chatIconName_sailing => 'Segeln';

  @override
  String get chatIconName_anchor => 'Anker';

  @override
  String get chatIconName_hike => 'Wandern';

  @override
  String get chatIconName_vehicle => 'Fahrzeug';

  @override
  String get chatIconName_motorcycle => 'Motorrad';

  @override
  String get chatIconName_bicycle => 'Fahrrad';

  @override
  String get chatIconName_boat => 'Boot';

  @override
  String get chatIconName_aircraft => 'Flugzeug';

  @override
  String get chatIconName_city => 'Stadt';

  @override
  String get chatIconName_home => 'Zuhause';

  @override
  String get chatIconName_group => 'Gruppe';

  @override
  String get chatIconName_family => 'Familie';

  @override
  String get chatIconName_heart => 'Herz';

  @override
  String get chatIconName_star => 'Stern';

  @override
  String get chatIconName_chat => 'Chat';

  @override
  String get chatIconName_news => 'Neuigkeiten';

  @override
  String get chatIconName_event => 'Veranstaltung';

  @override
  String get chatIconName_fun => 'Spaß';

  @override
  String get chatIconName_book => 'Buch';

  @override
  String get chatIconName_code => 'Code';

  @override
  String get contact_teleBlockedTitle => 'Von Ihrem Funkgerät gesperrt';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Die Datenschutzeinstellungen Ihres Funkgeräts teilen das mit niemandem, daher erhält $name es nicht. Ändern, damit die Kontakte, denen Sie es erlauben, es erhalten?';
  }

  @override
  String get contact_teleNotNow => 'Nicht jetzt';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Ihr Funkgerät teilt das mit niemandem ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Ihr Funkgerät teilt das mit allen ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Kann Ihren Standort abrufen';

  @override
  String get pathfinder_meshTitle => 'Ein anderes Mesh?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'Die meisten Repeater, die seit dem Verbinden zu hören waren, stehen in der Pathfinder-Karte „$other“, nicht in „$graph“. Zu ihr wechseln?';
  }

  @override
  String get pathfinder_meshSwitch => 'Wechseln';

  @override
  String get pathfinder_meshKeep => 'Diese behalten';

  @override
  String get pathfinder_graphNameTitle => 'Name der neuen Karte';

  @override
  String get pathfinder_graphNameHint => 'Zum Beispiel Washington';

  @override
  String get pathfinder_graphCreate => 'Anlegen';

  @override
  String get route_pathPaved => 'Asphalt';

  @override
  String get route_pathDirt => 'Schotter';

  @override
  String get route_pathHiking => 'Zu Fuß';

  @override
  String route_minutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String route_hoursMinutes(int hours, int minutes) {
    return '$hours Std. $minutes Min.';
  }

  @override
  String route_to(String destination) {
    return 'Ziel: $destination';
  }

  @override
  String get route_clear => 'Route entfernen';

  @override
  String get route_finding => 'Route wird berechnet…';

  @override
  String get route_none => 'Keine Route gefunden';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Die Route endet $distance vor $destination, wo der Asphalt aufhört.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Die Route endet $distance vor $destination, wo die Straße aufhört.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Die Route endet $distance vor $destination, wo die Wege aufhören.';
  }

  @override
  String get route_directions => 'Wegbeschreibung';

  @override
  String get route_here => 'Route hierher';

  @override
  String route_destinationNow(String destination) {
    return 'Aktuelles Ziel: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Aktueller Startpunkt: $start';
  }

  @override
  String get route_startNowYou => 'Aktueller Startpunkt: Ihr Standort';

  @override
  String route_from(String start) {
    return 'Start: $start';
  }

  @override
  String get route_fromYou => 'Start: Ihr Standort';

  @override
  String get route_useMyPosition => 'Meinen Standort verwenden';

  @override
  String get route_noHeights => 'Keine Höhendaten für dieses Gebiet.';

  @override
  String get route_noHeightsHiking =>
      'Keine Höhendaten für dieses Gebiet, daher berücksichtigt die Zeitangabe keine Anstiege.';

  @override
  String get route_options => 'Routenoptionen';

  @override
  String get route_optionsReset => 'Zurücksetzen';

  @override
  String get route_prefer => 'Bevorzugen';

  @override
  String get route_dirtFastest => 'Schnellste';

  @override
  String get route_dirtBalanced => 'Ausgewogen';

  @override
  String get route_dirtDirect => 'Kürzeste';

  @override
  String get route_dirtFastestHelp =>
      'Schotterstraßen nur, wo sie schneller sind.';

  @override
  String get route_dirtBalancedHelp =>
      'Schotterstraßen, wenn sie deutlich abkürzen.';

  @override
  String get route_dirtDirectHelp =>
      'Der kürzeste Weg, auch über langsame Pisten.';

  @override
  String get route_avoid => 'Vermeiden';

  @override
  String get route_avoidHighways => 'Autobahnen';

  @override
  String get route_avoidTolls => 'Mautstraßen';

  @override
  String get route_avoidFerries => 'Fähren';

  @override
  String get route_hardestTrail => 'Höchster Schwierigkeitsgrad';

  @override
  String get route_trailT1 => 'T1 Wandern';

  @override
  String get route_trailT2 => 'T2 Bergwandern';

  @override
  String get route_trailT3 => 'T3 anspruchsvolles Bergwandern';

  @override
  String get route_trailT4 => 'T4 Alpinwandern';

  @override
  String get route_trailT5 => 'T5 anspruchsvolles Alpinwandern';

  @override
  String get route_trailT6 => 'T6 schwieriges Alpinwandern';

  @override
  String get route_climbs => 'Anstiege';

  @override
  String get route_climbsAvoid => 'Vermeiden';

  @override
  String get route_climbsSome => 'Mäßig';

  @override
  String get route_climbsAny => 'Beliebig';

  @override
  String get route_pace => 'Tempo';

  @override
  String get route_paceSlow => 'Langsam';

  @override
  String get route_paceNormal => 'Mittel';

  @override
  String get route_paceFast => 'Schnell';

  @override
  String get place_nrhp => 'National Register of Historic Places';

  @override
  String get place_textCredit => 'Text: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Auf Wikipedia lesen';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Orte, Adressen oder Koordinaten suchen';

  @override
  String get search_noPlaces =>
      'Laden Sie „Interessante Orte“ herunter, um Orte zu suchen. Koordinaten gehen auch ohne.';

  @override
  String get search_noResults => 'Keine Treffer';

  @override
  String search_near(String name) {
    return 'bei $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Dezimalgrad';

  @override
  String get coordFormat_degreesMinutes => 'Grad und Minuten';

  @override
  String get coordFormat_dms => 'Grad, Minuten, Sekunden';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Maidenhead-Locator';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Gipfel';

  @override
  String get poiKind_volcano => 'Vulkan';

  @override
  String get poiKind_saddle => 'Sattel';

  @override
  String get poiKind_pass => 'Bergpass';

  @override
  String get poiKind_spring => 'Quelle';

  @override
  String get poiKind_hotSpring => 'Heiße Quelle';

  @override
  String get poiKind_waterfall => 'Wasserfall';

  @override
  String get poiKind_cave => 'Höhle';

  @override
  String get poiKind_arch => 'Felsbogen';

  @override
  String get poiKind_glacier => 'Gletscher';

  @override
  String get poiKind_rock => 'Felsen';

  @override
  String get poiKind_cliff => 'Felswand';

  @override
  String get poiKind_beach => 'Strand';

  @override
  String get poiKind_trailhead => 'Ausgangspunkt';

  @override
  String get poiKind_campground => 'Campingplatz';

  @override
  String get poiKind_picnicSite => 'Picknickplatz';

  @override
  String get poiKind_hut => 'Hütte';

  @override
  String get poiKind_shelter => 'Schutzhütte';

  @override
  String get poiKind_drinkingWater => 'Trinkwasser';

  @override
  String get poiCaveat_spring => 'Kann trocken oder unsicher sein';

  @override
  String get poiCaveat_drinkingWater => 'Kann abgestellt sein';

  @override
  String get poiKind_toilets => 'Toiletten';

  @override
  String get poiKind_viewpoint => 'Aussichtspunkt';

  @override
  String get poiKind_attraction => 'Sehenswürdigkeit';

  @override
  String get poiKind_observatory => 'Sternwarte';

  @override
  String get poiKind_zoo => 'Zoo';

  @override
  String get poiKind_themePark => 'Freizeitpark';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Bergwerk';

  @override
  String get poiKind_mineShaft => 'Bergwerksschacht';

  @override
  String get poiKind_adit => 'Stollen';

  @override
  String get poiKind_ghostTown => 'Geisterstadt';

  @override
  String get poiKind_ruins => 'Ruine';

  @override
  String get poiKind_monument => 'Denkmal';

  @override
  String get poiKind_memorial => 'Gedenkstätte';

  @override
  String get poiKind_fort => 'Festung';

  @override
  String get poiKind_historic => 'Historische Stätte';

  @override
  String get poiKind_rangerStation => 'Rangerstation';

  @override
  String get poiKind_visitorCenter => 'Besucherzentrum';

  @override
  String get poiKind_hospital => 'Krankenhaus';

  @override
  String get poiKind_police => 'Polizei';

  @override
  String get poiKind_fireStation => 'Feuerwehr';

  @override
  String get poiKind_emergencyPhone => 'Notruftelefon';

  @override
  String get poiKind_fuel => 'Tankstelle';

  @override
  String get poiKind_restArea => 'Rastplatz';

  @override
  String get poiKind_travelCenter => 'Raststätte';

  @override
  String get poiKind_museum => 'Museum';

  @override
  String get poiKind_city => 'Stadt';

  @override
  String get poiKind_town => 'Ortschaft';

  @override
  String get poiKind_locality => 'Gebiet';

  @override
  String get poiKind_lake => 'See';

  @override
  String get poiKind_river => 'Fluss';

  @override
  String get poiKind_valley => 'Tal';

  @override
  String get poiKind_range => 'Bergkette';

  @override
  String get poiKind_trail => 'Wanderweg';

  @override
  String get poiKind_dirtRoad => 'Schotterstraße';

  @override
  String get poiKind_road => 'Straße';

  @override
  String get poiKind_address => 'Adresse';

  @override
  String get poiKind_place => 'Ort';

  @override
  String get offlineMaps_kindRouting => 'Routenplanung';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Routen auf Wanderwegen, Schotter- und Asphaltstraßen';

  @override
  String get offlineMaps_kindPoi => 'Interessante Orte';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Orte für die Suche, mit Wikipedia-Texten';

  @override
  String get offlineMaps_kindAddresses => 'Adressen';

  @override
  String get offlineMaps_kindAddressesDetail => 'Hausadressen für die Suche';

  @override
  String get offlineMaps_useDrive => 'Laufwerk verwenden';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Karten vom Laufwerk $name, Stand $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Zurück zum Internet';

  @override
  String get offlineMaps_keepOpen =>
      'Installation vom Laufwerk. Lassen Sie MeshTrax geöffnet.';

  @override
  String get offlineMaps_driveRemoved =>
      'Das Laufwerk wurde entfernt. Es werden wieder die Internetkarten angezeigt.';

  @override
  String get offlineMaps_readingDrive => 'Laufwerk wird gelesen…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Dort sind keine MeshTrax-Karten. Wählen Sie den Ordner MeshTrax-maps auf dem Laufwerk.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Laufwerk nicht lesbar: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle => 'Installation vom Laufwerk beenden?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Bereits Installiertes bleibt auf diesem Gerät.';

  @override
  String get offlineMaps_stopDrive => 'Beenden';

  @override
  String get offlineMaps_keepInstalling => 'Weiter installieren';

  @override
  String offlineMaps_install(String size) {
    return '$size installieren';
  }

  @override
  String get offlineMaps_installTotal => 'Installieren';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Dieses Gerät hat neuere Routendaten als das Laufwerk.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Die Routendaten auf dem Laufwerk decken nicht alle Regionen dieses Geräts ab.';

  @override
  String get offlineMaps_kindWaterRouting => 'Wasser-Routenplanung';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Routen auf dem Wasser';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Routen auf dem Wasser. Die zugehörige Seekarte kommt mit.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Routen auf dem Wasser. Die zugehörige Seekarte wird mit aktualisiert.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Wird für neue Seekarten neu erstellt';

  @override
  String get map_search => 'Suchen';

  @override
  String get map_fullScreen => 'Vollbild';

  @override
  String get map_leaveFullScreen => 'Vollbild beenden';

  @override
  String get map_fullScreenHintBack =>
      'Zum Beenden des Vollbilds Zurück drücken oder dieselbe Schaltfläche antippen.';

  @override
  String get map_fullScreenHintTap =>
      'Zum Beenden des Vollbilds dieselbe Schaltfläche antippen.';

  @override
  String get map_fullScreenHintKey =>
      'Zum Beenden des Vollbilds Esc drücken oder dieselbe Schaltfläche anklicken.';

  @override
  String get route_fromHere => 'Route von hier';

  @override
  String get route_startSet =>
      'Startpunkt festgelegt. Wählen Sie jetzt ein Ziel.';

  @override
  String get route_noStart =>
      'Kein Startpunkt. Drücken Sie lange auf die Karte und wählen Sie „Route von hier“.';

  @override
  String get route_noData =>
      'Laden Sie „Routenplanung“ für diese Region unter Offline-Karten herunter.';

  @override
  String get route_pin => 'Markierter Ort';

  @override
  String get water_yourBoat => 'Ihr Boot';

  @override
  String get water_yourBoatIntro =>
      'Jede Fahrt auf dem Wasser richtet sich nach diesen Werten. Ändern Sie sie später unter „Routenoptionen“.';

  @override
  String water_boatDraft(String draft, String keel) {
    return '$draft Tiefgang + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance vom Land';
  }

  @override
  String water_boatMast(String height) {
    return '$height Mast';
  }

  @override
  String get water_classRestricted => 'Beschränkungsgebiet';

  @override
  String get water_classCaution => 'Warngebiet';

  @override
  String get water_classMilitary => 'Militärgebiet';

  @override
  String get water_classAnchorage => 'Ankerplatz';

  @override
  String get water_classDumping => 'Verklappungsgebiet';

  @override
  String get water_classTrafficLane => 'Einbahnweg';

  @override
  String get water_classSeparation => 'Trennzone';

  @override
  String get water_classPrecautionary => 'Vorsichtsgebiet';

  @override
  String get water_classInshoreTraffic => 'Küstenverkehrszone';

  @override
  String get water_classMarineFarm => 'Aquakultur';

  @override
  String get water_classBridge => 'Brücke';

  @override
  String get water_classCable => 'Freileitung';

  @override
  String get water_classPipe => 'Rohrbrücke';

  @override
  String get water_classConveyor => 'Förderband';

  @override
  String get water_classGate => 'Tor';

  @override
  String get water_movedLand =>
      'Der Punkt liegt an Land oder außerhalb der Seekarten';

  @override
  String get water_movedShallow => 'Dort ist es zu flach';

  @override
  String get water_movedHazard =>
      'Der Punkt liegt nahe einer Gefahrenstelle, die für das Boot zu flach liegt';

  @override
  String get water_movedNoEntry => 'Dort ist die Einfahrt verboten';

  @override
  String get water_movedMast => 'Dort ist etwas niedriger als der Mast';

  @override
  String water_startMoved(String distance, String why) {
    return 'Beginnt $distance vom gewählten Punkt entfernt: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Endet $distance vom gewählten Punkt entfernt: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Die Route endet $distance vor $destination: laut Karte $band tief. Boote mit bis zu $draft Tiefgang kommen durch.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Die Route endet $distance vor $destination: laut Karte $band tief, zu flach zum Durchkommen.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Die Route endet $distance vor $destination: $objects zu niedrig für den Mast.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Die Route endet $distance vor $destination: Kein kartiertes Gewässer führt dorthin.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Die Route endet $distance vor $destination: zu lang für eine Route. Planen Sie sie in Etappen.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Geringste Tiefe: laut Karte $depth';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Geringste Durchfahrtshöhe $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Geringste Durchfahrtshöhe $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Flacher als $depth';
  }

  @override
  String get water_poorSurvey => 'Schlecht vermessen';

  @override
  String get water_needsOpening => 'muss geöffnet werden';

  @override
  String get water_magneticModelOld =>
      'Peilungen aus einem Magnetfeldmodell, gültig bis 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'Näher als $distance am Land';
  }

  @override
  String get water_onTheWay => 'Unterwegs';

  @override
  String water_stretch(String length, String from) {
    return '$length, ab $from auf der Route';
  }

  @override
  String get water_speed => 'Geschwindigkeit';

  @override
  String get water_draft => 'Tiefgang';

  @override
  String get water_underKeel => 'Wasser unter dem Kiel';

  @override
  String get water_preferDepth => 'Bevorzugte Tiefe';

  @override
  String get water_none => 'Keine';

  @override
  String get water_mastHeight => 'Masthöhe';

  @override
  String get water_offLand => 'Abstand zum Land';

  @override
  String get water_avoidLanes => 'Einbahnwege';

  @override
  String get water_avoidSecurity => 'Sicherheitszonen';

  @override
  String get water_avoidOpening => 'Bewegliche Brücken';

  @override
  String get water_notForNavigation => 'Nicht zur Navigation';

  @override
  String get water_noData =>
      'Laden Sie „Wasser-Routenplanung“ für dieses Seekartengebiet unter Offline-Karten herunter.';

  @override
  String water_routingMissing(String area) {
    return 'Wasser-Routenplanung für $area ist nicht auf diesem Telefon.';
  }

  @override
  String get route_onLand => 'Route an Land';

  @override
  String get route_onWater => 'Route auf dem Wasser';

  @override
  String get water_noTiles => 'Keine Wasser-Routenplanung hier';

  @override
  String get water_mixedBuilds =>
      'Aktualisieren Sie die Wasser-Routenplanung unter Offline-Karten: Die Gebiete stammen aus verschiedenen Versionen.';

  @override
  String get water_noWater =>
      'Hier gibt es kein Wasser, das das Boot befahren kann';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Unter $count Durchfahrten ohne Höhenangabe in der Karte',
      one: 'Unter 1 Durchfahrt ohne Höhenangabe in der Karte',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Koordinatenformat';

  @override
  String get map_copyPosition => 'Position kopieren';

  @override
  String get sheet_copyKey => 'Schlüssel kopieren';

  @override
  String get poiKind_park => 'Park';

  @override
  String get poiKind_protectedArea => 'Schutzgebiet';

  @override
  String get common_more => 'Mehr';

  @override
  String get common_less => 'Weniger';

  @override
  String get locationSharing_noPosition =>
      'Ihr Funkgerät hat noch keinen Standort, also kann ihn niemand sehen';

  @override
  String get locationSharing_adverts => 'Standort in Ankündigungen';

  @override
  String get dialog_positionHint =>
      'Koordinaten oder einen Kartenlink einfügen';

  @override
  String get dialog_positionUnreadable => 'Hier ist keine Position lesbar';

  @override
  String get locationSharing_share => 'Meinen Standort teilen';

  @override
  String get chats_advertise => 'Ankündigen';

  @override
  String get tray_drawing => 'Zeichnung';

  @override
  String get drawing_tabDraw => 'Zeichnen';

  @override
  String get drawing_tabPaste => 'SVG einfügen';

  @override
  String get drawing_toolPen => 'Stift';

  @override
  String get drawing_toolLine => 'Linie';

  @override
  String get drawing_toolRect => 'Rechteck';

  @override
  String get drawing_toolCircle => 'Kreis';

  @override
  String get drawing_toolEllipse => 'Ellipse';

  @override
  String get drawing_toolArrow => 'Pfeil';

  @override
  String get drawing_undo => 'Rückgängig';

  @override
  String get drawing_caption => 'Bildunterschrift';

  @override
  String get drawing_captionHint => 'Optional, erscheint unter dem Bild';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max Bytes';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Punkte',
      one: '1 Punkt',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Alle gezeichneten Punkte bleiben erhalten.';

  @override
  String drawing_simplified(String percent) {
    return 'Vereinfacht: Linien weichen um höchstens $percent% der Zeichnungsgröße ab.';
  }

  @override
  String get drawing_tooDetailed =>
      'Zu detailliert für eine Nachricht, auch nach dem Vereinfachen. Machen Sie einen Strich rückgängig oder verwenden Sie Formen, die viel weniger Platz brauchen.';

  @override
  String get drawing_empty =>
      'Zeichnen Sie mit dem Finger oder wählen Sie eine Form.';

  @override
  String get drawing_pasteHint =>
      'Eine SVG-Datei oder Pfaddaten wie M10 10h80v80H10z einfügen';

  @override
  String get drawing_pasteUse => 'SVG übernehmen';

  @override
  String get drawing_pasteNote =>
      'Farben und Füllungen werden nicht übertragen: Das SVG kommt als Linien in der Stiftfarbe des Empfängers an.';

  @override
  String get drawing_pasteEmpty =>
      'Fügen Sie zuerst SVG-Code oder Pfaddaten ein.';

  @override
  String get drawing_pasteTooBig =>
      'Das ist zu groß oder zu detailliert zum Einlesen. Fügen Sie ein kleineres SVG ein.';

  @override
  String get drawing_pasteUnreadable =>
      'Das ist kein SVG, das die App lesen kann.';

  @override
  String get drawing_pasteNothing =>
      'Dieses SVG enthält nichts Sichtbares zum Zeichnen.';

  @override
  String get drawing_copySvg => 'SVG kopieren';

  @override
  String get appSettings_drawings => 'Zeichnungen';

  @override
  String get appSettings_drawingsSubtitle =>
      'Als SVG gesendete Bilder und wie sie hier aussehen';

  @override
  String get drawingSettings_show => 'Zeichnungen anzeigen';

  @override
  String get drawingSettings_showSubtitle =>
      'Aus zeigt stattdessen den SVG-Code';

  @override
  String get drawingSettings_penColor => 'Stiftfarbe';

  @override
  String get drawingSettings_colorCode => 'Farbcode';

  @override
  String get drawingSettings_lineWidth => 'Strichstärke';

  @override
  String get drawingSettings_glow => 'Leuchten';

  @override
  String get drawingSettings_scanlines => 'Rasterzeilen';

  @override
  String get drawing_toolRoute => 'Route';

  @override
  String get drawing_toolX => 'Kreuz';

  @override
  String get drawing_routeHint =>
      'Tippen Sie, um Punkte zu setzen. Tippen Sie zum Abschließen erneut auf den letzten Punkt.';

  @override
  String get drawing_mapNone => 'Keine';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Hier zeichnen';

  @override
  String get drawing_moveMap => 'Karte verschieben';

  @override
  String get drawing_mapHint =>
      'Verschieben und zoomen Sie die Karte zur gewünschten Stelle und tippen Sie dann auf „Hier zeichnen“.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance breit';
  }

  @override
  String get drawing_mapNotDownloaded =>
      'Dieses Gebiet ist nicht heruntergeladen';

  @override
  String get listFilter_hopsAway => 'Hops entfernt';

  @override
  String get listFilter_lastHeard => 'Zuletzt gehört';

  @override
  String get listFilter_heardAnyTime => 'Jederzeit';

  @override
  String get listFilter_heardHour => 'Letzte Stunde';

  @override
  String get listFilter_heardTwoDays => 'Letzte 48 Stunden';

  @override
  String get listFilter_heardWeek => 'Letzte 7 Tage';

  @override
  String settings_radioFirmware(String version) {
    return 'Funkgerät-Firmware $version';
  }

  @override
  String get settings_locationTapMap =>
      'Tippe auf die Karte, um die Position zu setzen, oder gib die Zahlen ein.';

  @override
  String get settings_locationGpsNote =>
      'Bei eingeschaltetem GPS ersetzt das Funkgerät diese Position, sobald sein GPS einen Fix hat.';

  @override
  String get settings_gpsSleep => 'GPS-Ruhezeit';

  @override
  String get settings_gpsSleepAlwaysOn => 'Immer an';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wacht alle $count Minuten auf',
      one: 'Wacht jede Minute auf',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wacht alle $count Stunden auf',
      one: 'Wacht jede Stunde auf',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Spart Strom. Die Position kann so alt sein.';

  @override
  String get settings_gpsSleepFailed =>
      'Das Funkgerät hat die GPS-Ruhezeit nicht geändert';

  @override
  String get settings_gpsSleepTrax =>
      'TRAX lässt es an, bis Sie TRAX verlassen';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Hops',
      one: '1 Hop',
      zero: 'Direkt',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Sichtlinie';

  @override
  String get los_reachFromMe => 'Funkreichweite von meinem Standort aus';

  @override
  String get los_lineFromMe => 'Sichtlinie von meinem Standort aus';

  @override
  String get los_reachFromHere => 'Funkreichweite von hier aus';

  @override
  String los_reachFrom(String name) {
    return 'Funkreichweite von $name';
  }

  @override
  String get los_reach => 'Funkreichweite';

  @override
  String get los_clear => 'Frei';

  @override
  String get los_marginal => 'Knapp';

  @override
  String get los_blocked => 'Blockiert';

  @override
  String get los_cantTell => 'Unklar';

  @override
  String get los_checking => 'Wird geprüft…';

  @override
  String get los_failed => 'Die Sichtlinie ließ sich hier nicht berechnen.';

  @override
  String get los_pickTarget =>
      'Tippen Sie auf der Karte auf eine Person oder einen Ort.';

  @override
  String get los_noPosition =>
      'Ihre Position ist noch nicht bekannt. Tippen Sie auf die Karte, um dort zu beginnen.';

  @override
  String get los_nothingInWay => 'Nichts im Weg.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Das Gelände $distance von Ihnen entfernt ragt $height über die Sichtlinie.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Das Gelände $distance vom Startpunkt entfernt ragt $height über die Sichtlinie.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Das Gelände $distance von Ihnen entfernt kommt der Sichtlinie bis auf $height nahe.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Das Gelände $distance vom Startpunkt entfernt kommt der Sichtlinie bis auf $height nahe.';
  }

  @override
  String get los_higherHelps =>
      'Ein höherer Standort oder eine höhere Antenne hilft.';

  @override
  String los_noContours(String length) {
    return 'Für $length dieser Strecke fehlen Höhenlinien.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Für $length dieser Strecke fehlen Höhenlinien ($regions).';
  }

  @override
  String get los_noContoursArea =>
      'Für einen Teil dieses Gebiets fehlen Höhenlinien.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Für einen Teil dieses Gebiets fehlen Höhenlinien ($regions).';
  }

  @override
  String get los_noHeightData =>
      'Für dieses Gebiet gibt es noch keine Höhendaten.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Höhenlinien für $regions herunterladen ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Laden Sie hier vor der Tour Höhenlinien herunter (braucht Internet).';

  @override
  String get los_spotBelowLowest => 'Unter dem Meeresspiegel: Höhe unbekannt.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name ist unter dem Meeresspiegel: Höhe unbekannt.';
  }

  @override
  String get los_youBelowLowest =>
      'Sie sind unter dem Meeresspiegel: Höhe unbekannt. Bei eingeschaltetem GPS gilt die Höhe des Funkgeräts.';

  @override
  String get los_noLinesNear =>
      'Keine Höhenlinien nahe diesem Ende: Höhe unbekannt.';

  @override
  String get los_from => 'Von';

  @override
  String get los_to => 'Nach';

  @override
  String get los_thisRadio => 'Dieses Funkgerät';

  @override
  String get los_me => 'Ich';

  @override
  String los_meAgo(String age) {
    return 'Ich, $age';
  }

  @override
  String get los_meByHand => 'Ich, Position von Hand gesetzt';

  @override
  String get los_meNotYetGps => 'Ich, Position noch nicht per GPS aktualisiert';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antenne';

  @override
  String get los_handHeld => 'Handgerät';

  @override
  String get los_vehicle => 'Fahrzeug';

  @override
  String get los_raised => 'Erhöht';

  @override
  String get los_raisedTitle => 'Erhöhte Antenne';

  @override
  String get los_raisedLabel => 'Höhe über dem Boden';

  @override
  String get los_terrainOnly => 'Nur Gelände, aus Ihren Höhenlinien.';

  @override
  String los_credits(String credits) {
    return 'Höhen: $credits';
  }

  @override
  String get los_aboutTitle => 'Über die Sichtlinie';

  @override
  String get los_helpBody =>
      'Die Antwort beruht allein auf dem Gelände, gelesen aus den heruntergeladenen Höhenlinien. Bäume, Gebäude, Menschen, Stromleitungen oder andere Antennen kennt sie nicht, und ein Gipfel kann um bis zu eine Höhenlinie höher liegen als eingezeichnet.\n\n„Frei“ heißt, das Gelände ist nicht im Weg. Das ist keine Garantie, dass eine Nachricht durchkommt. „Knapp“ heißt, das Gelände kommt der Linie nahe. „Blockiert“ heißt, das Gelände ist im Weg: Eine Nachricht kommt vielleicht noch über einen niedrigen Kamm, aber verlassen Sie sich nicht darauf.\n\nTesten Sie es vor Ort mit Ihren eigenen Funkgeräten, bevor Sie sich darauf verlassen.';

  @override
  String los_reachShaded(String distance) {
    return 'Schattiert: kein Gelände im Weg zu einem Handgerät, bis $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Manches Gelände ist nicht berechenbar (unter dem Meeresspiegel), daher nicht schattiert.';

  @override
  String get los_reachTapHint =>
      'Tippen Sie auf die Karte oder einen Namen, um die Sichtlinie dorthin zu sehen.';

  @override
  String get los_positionGuessed => 'Position geschätzt';

  @override
  String los_positionGuessedVia(String names) {
    return 'Position geschätzt, gehört über $names';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Weiter schauen ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Niemand mit Position im Umkreis von $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Höhenlinien für die Sichtlinie';

  @override
  String get contacts_deleteComesBack =>
      'Dein Funkgerät speichert diese Art Kontakt von selbst, daher kommt er zurück, sobald er wieder gehört wird.';

  @override
  String get tray_contact => 'Kontakt';

  @override
  String get shareContact_title => 'Kontakt teilen';

  @override
  String get shareContact_myContact => 'Mein Kontakt';

  @override
  String get regions_title => 'Regionen';

  @override
  String get regions_settingsSubtitle =>
      'Nachrichten eines Kanals in einem Gebiet halten';

  @override
  String get regions_intro =>
      'Eine Region hält die Nachrichten eines Kanals bei den Repeatern, die ein Gebiet versorgen. Ein Repeater, der die Region nicht kennt, gibt die Nachricht nicht weiter. Verwende also die Namen, die die Repeater in deinem Gebiet nutzen.';

  @override
  String get regions_yourRegions => 'Deine Regionen';

  @override
  String get regions_empty =>
      'Noch keine Regionen. Füge den Namen hinzu, den die Repeater in deinem Gebiet nutzen.';

  @override
  String get regions_add => 'Region hinzufügen';

  @override
  String get regions_nameLabel => 'Name der Region';

  @override
  String get regions_nameHelp =>
      'Großbuchstaben zählen: SF und sf sind zwei verschiedene Regionen.';

  @override
  String get regions_nameBadCharacter =>
      'Leerzeichen, Punkte, Kommas und die meisten Satzzeichen sind nicht erlaubt.';

  @override
  String get regions_nameTooLong => 'Zu lang: höchstens 30 Bytes.';

  @override
  String get regions_nameExists => 'Schon in deiner Liste.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Von $count Kanälen genutzt',
      one: 'Von 1 Kanal genutzt',
      zero: 'Kein Kanal nutzt sie',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return '$name löschen?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Kanäle nutzen diese Region. Sie haben danach keine Region mehr.',
      one: '1 Kanal nutzt diese Region. Er hat danach keine Region mehr.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Standardregion des Funkgeräts';

  @override
  String get regions_radioDefaultHelp =>
      'Auf dem Funkgerät gespeichert. Kanäle ohne eigene Region, Direktnachrichten und Adverts nutzen sie, egal welche App sendet.';

  @override
  String get regions_none => 'Keine';

  @override
  String get regions_radioNoAnswer =>
      'Das Funkgerät hat die Änderung nicht übernommen. Versuche es noch einmal.';

  @override
  String get regions_inQr => 'Region in Kanal-QR-Codes';

  @override
  String get regions_inQrSubtitle =>
      'Wenn an, trägt der QR-Code eines Kanals seine Region, und das Scannen eines Codes setzt die Region, die er trägt.';

  @override
  String get regions_unsupported =>
      'Die Firmware dieses Funkgeräts ist zu alt für Regionen.';

  @override
  String get channelRegion_title => 'Region';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Keine (Standard des Funkgeräts: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Überall (keine Region)';

  @override
  String get channelRegion_help =>
      'Nachrichten in diesem Kanal laufen nur über Repeater, die seine Region kennen.';

  @override
  String get channelRegion_manage => 'Regionen verwalten';

  @override
  String channelRegion_qrLine(String name) {
    return 'Region: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Welche Regionen dieser Repeater weitergibt';

  @override
  String get repeaterRegions_reading =>
      'Regionen des Repeaters werden gelesen…';

  @override
  String get repeaterRegions_tooOld =>
      'Die Firmware dieses Repeaters ist zu alt, um seine Regionen hier zu verwalten. Sie braucht 1.15 oder neuer.';

  @override
  String get repeaterRegions_noAnswer =>
      'Der Repeater hat nicht geantwortet. Versuche es noch einmal.';

  @override
  String get repeaterRegions_noRegion => 'Nachrichten ohne Region wiederholen';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Die meisten senden ohne Region. Ausgeschaltet gibt dieser Repeater ihre Nachrichten nicht mehr weiter.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Nachrichten ohne Region nicht mehr wiederholen?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Alle in der Nähe, die keine Region nutzen, werden von diesem Repeater nicht mehr wiederholt.';

  @override
  String get repeaterRegions_turnOff => 'Ausschalten';

  @override
  String get repeaterRegions_own => 'Eigene Region des Repeaters';

  @override
  String get repeaterRegions_ownHelp =>
      'Seine Adverts nutzen sie, und auch seine Antworten, wenn er nicht erkennt, in welcher Region eine Anfrage kam.';

  @override
  String get repeaterRegions_onRepeater => 'Regionen auf diesem Repeater';

  @override
  String get repeaterRegions_empty =>
      'Noch keine Regionen. Eine Nachricht mit Region wird hier erst wiederholt, wenn ihre Region hinzugefügt ist.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'Die Liste des Repeaters ist lang und seine Antwort wurde abgeschnitten, daher fehlen hier vielleicht Regionen.';

  @override
  String get repeaterRegions_repeated => 'Wird wiederholt';

  @override
  String get repeaterRegions_notRepeated => 'Wird nicht wiederholt';

  @override
  String repeaterRegions_removeTitle(String name) {
    return '$name vom Repeater entfernen?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Der Repeater hat unter dieser Region noch weitere Regionen. Entfernen Sie diese zuerst.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Der Repeater sagt: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Aus deinen Regionen';

  @override
  String get repeaterRegions_alreadyThere => 'Schon auf diesem Repeater.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Region $name mit aufnehmen';
  }

  @override
  String get channelRegion_nearbyOption => 'Nur in der Nähe (keine Repeater)';

  @override
  String get channelRegion_nearby => 'Nur in der Nähe';

  @override
  String get channelRegion_nearbyHelp =>
      'Nur Funkgeräte in Reichweite hören es. Einmal gesendet, ohne Wiederholungen.';

  @override
  String get channelRegion_nearbyTrip =>
      'TRAX-Meldungen in diesem Kanal werden von anderen Funkgeräten nicht weitergeleitet.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regionen: $names und Nachrichten ohne Region';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regionen: nur $names, keine Nachrichten ohne Region';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Keine Regionen';

  @override
  String get nearbyRegions_nothing =>
      'Wiederholt nichts: keine Regionen und keine Nachrichten ohne Region';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · vor $ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Repeater in der Nähe',
      one: '1 Repeater in der Nähe',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Kein Repeater in der Nähe trägt sie';

  @override
  String get regions_heardNearby => 'Von Repeatern in der Nähe gehört';

  @override
  String regions_nearbySpelling(String name) {
    return 'Repeater in der Nähe schreiben es $name';
  }

  @override
  String get regions_useSpelling => 'Übernehmen';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Eine, die du nicht kennst (Code $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'In $region gesendet · kein Zeichen, wer es bekam. Repeater, die $region nicht kennen, verwerfen es.';
  }

  @override
  String get myLocation_title => 'Mein Standort';

  @override
  String get myLocation_onlyYou => 'Nur Sie';

  @override
  String get myLocation_people => 'Von Ihnen gewählte Personen können fragen';

  @override
  String get myLocation_everyone =>
      'Alle, die auf Ihrem Funkgerät gespeichert sind, können fragen';

  @override
  String get myLocation_adverts => 'In Ihren Ankündigungen';

  @override
  String get myLocation_gpsNoFix => 'GPS an, noch kein Fix';

  @override
  String get myLocation_radioGps => 'GPS des Funkgeräts';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Fix vor $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Noch kein Fix.';

  @override
  String get myLocation_offSaves => 'Aus schont den Akku.';

  @override
  String myLocation_lastFix(String time) {
    return 'Letzter Fix um $time.';
  }

  @override
  String get myLocation_inAdverts => 'In meinen Ankündigungen';

  @override
  String get myLocation_advertsHint => 'Jeder, der Ihr Funkgerät hört';

  @override
  String get myLocation_advertsInfo =>
      'Ihre Ankündigungen übermitteln Ihren Standort an jeden, der sie hört: den GPS-Fix oder, bei ausgeschaltetem GPS, den letzten Fix oder einen eingegebenen Standort. Sie werden nur gesendet, wenn Sie eine senden oder TRAX das tut.';

  @override
  String get myLocation_peopleWho => 'Wer fragen kann';

  @override
  String get myLocation_nobody => 'Niemand';

  @override
  String myLocation_allSaved(int count) {
    return 'Alle, die auf Ihrem Funkgerät gespeichert sind ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Stattdessen Personen wählen';

  @override
  String get myLocation_batterySensors => 'Akku und Sensoren';

  @override
  String get myLocation_peopleHint =>
      'Diese Personen können Ihr Funkgerät fragen, wo es ist, und nach seinem Akku.';

  @override
  String get myLocation_addSomeone => 'Jemanden hinzufügen';

  @override
  String myLocation_search(int count) {
    return '$count Kontakte durchsuchen';
  }

  @override
  String get myLocation_recent => 'Letzte Nachrichten';

  @override
  String get myLocation_canAsk => 'Kann fragen';

  @override
  String get myLocation_gpsFix => 'GPS-Fix';

  @override
  String get myLocation_fix3d => '3D-Fix';

  @override
  String get myLocation_fix2d => '2D-Fix';

  @override
  String get myLocation_fixNow => 'Fix';

  @override
  String get myLocation_noFixNow => 'Kein Fix';

  @override
  String get myLocation_satellitesLabel => 'Genutzte Satelliten';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Satelliten',
      one: '1 Satellit',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Suche nach Fix';

  @override
  String myLocation_searching(String time) {
    return 'Sucht seit $time';
  }

  @override
  String get myLocation_gpsPeriod => 'GPS-Intervall';

  @override
  String myLocation_every(String time) {
    return 'Alle $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Nächster Fix';

  @override
  String myLocation_nextFix(String time) {
    return 'Nächster Fix in $time';
  }

  @override
  String get myLocation_gpsSwitch => 'GPS-Schalter';

  @override
  String get myLocation_switchedOff => 'Am Funkgerät aus';

  @override
  String get myLocation_locateNow => 'Jetzt orten';

  @override
  String get myLocation_locateFailed => 'Das GPS ist nicht aufgewacht';

  @override
  String get iconHelp_title => 'Was die Symbole bedeuten';

  @override
  String get iconHelp_tap =>
      'Tippen Sie auf ein Symbol in der Leiste, um es zu öffnen.';

  @override
  String get iconHelp_radio => 'Funkgerät';

  @override
  String get iconHelp_battery => 'Akku des Funkgeräts';

  @override
  String get iconHelp_batteryText => 'Tippen für Volt.';

  @override
  String get iconHelp_signal => 'Signal';

  @override
  String get iconHelp_signalText =>
      'Wie gut Ihr Funkgerät den besten Repeater in Ihrer Nähe hört. Tippen für die Liste.';

  @override
  String get iconHelp_repeaters => 'Gehörte Repeater';

  @override
  String get iconHelp_repeatersText =>
      'Wie viele · Code des besten · wie lange her';

  @override
  String get iconHelp_traxOff => 'TRAX-Modus aus';

  @override
  String get iconHelp_traxOn => 'TRAX-Modus an';

  @override
  String get iconHelp_traxOnText =>
      'Ihr Funkgerät ist auf der Frequenz der Gruppe.';

  @override
  String get iconHelp_who => 'Mein Standort: wer ihn sehen kann';

  @override
  String get iconHelp_people => 'Von Ihnen gewählte Personen';

  @override
  String get iconHelp_peopleText =>
      'Diese Personen können Ihr Funkgerät fragen, wo es ist.';

  @override
  String get iconHelp_advertsText => 'Jeder, der Ihr Funkgerät hört.';

  @override
  String get iconHelp_gps => 'Mein Standort: GPS des Funkgeräts';

  @override
  String get iconHelp_filled => 'Gefüllt: GPS an';

  @override
  String get iconHelp_outline => 'Umriss: GPS aus';

  @override
  String get iconHelp_dashed => 'Gestrichelt: noch kein GPS-Fix';

  @override
  String get iconHelp_red => 'Rot: kein Fix, und jemand kann ihn sehen';

  @override
  String get traxGuide_title => 'So funktioniert TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX teilt allein über Ihre Funkgeräte, wo alle sind: ohne Mobilfunknetz, ohne Repeater. Angenommen, Sie gehen vorne, Freunde sind hinter Ihnen, und morgen kommen weitere dazu.';

  @override
  String get traxGuide_beforeTitle => 'Vor dem Aufbruch';

  @override
  String get traxGuide_before =>
      'Erstellen Sie einen privaten Kanal für die Tour. Alle treten ihm bei, fügen einander als Kontakte hinzu und schreiben einmal darin.';

  @override
  String get traxGuide_trailheadTitle => 'Am Ausgangspunkt';

  @override
  String get traxGuide_trailhead =>
      'Sobald Ihr Funkgerät einen GPS-Fix hat, tippen Sie auf den Stiefelabdruck und dann auf „Zu TRAX wechseln“. Ihr Funkgerät wechselt auf die Frequenz der Gruppe, und die anderen erhalten „Auch wechseln?“.';

  @override
  String get traxGuide_trailTitle => 'Auf dem Weg';

  @override
  String get traxGuide_trail =>
      'Jedes Handy sendet alle ein bis zwei Minuten den Standort seines Funkgeräts an den Tour-Kanal und ab und zu seine Spur. Die Schaltfläche mit den drei Personen auf der Karte listet alle auf: wie weit, in welche Richtung, wann gehört.';

  @override
  String get traxGuide_behindTitle => 'Freunde hinter Ihnen';

  @override
  String get traxGuide_behind =>
      'Jedes Funkgerät leitet die Nachrichten der anderen weiter, so erreichen deren Nachrichten über Sie die Spitze. Die anderen sehen Sie als Ihr Symbol auf der Karte; ein Tippen zeigt Ihre Spur zum Folgen.';

  @override
  String get traxGuide_quietTitle => 'Jemand meldet sich nicht?';

  @override
  String get traxGuide_quiet =>
      'Auf der Infokarte steht, wann die Person zuletzt gehört wurde. Fragen Sie ihr Funkgerät: Es antwortet von selbst, auch bei ausgeschaltetem Handy.';

  @override
  String get traxGuide_joinTitle => 'Am nächsten Tag dazukommen';

  @override
  String get traxGuide_join =>
      'Fügen Sie den Tour-Kanal hinzu. Wählen Sie ihn in den TRAX-Einstellungen, dazu das Ende der Tour und „Große Reichweite“, falls die Gruppe sie nutzt. Wechseln Sie dann. Die Spuren aller aus den letzten 2 Tagen kommen nach und nach an.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'Tippen Sie im Tour-Chat auf + und dann auf SOS. Die Gruppe erhält Ihren Standort alle 2 Minuten, bis Sie abbrechen.';

  @override
  String get traxGuide_endTitle => 'Wenn die Tour endet';

  @override
  String get traxGuide_end =>
      'MeshTrax bittet Sie, TRAX zu verlassen. Bis dahin hört Sie das normale Mesh nicht.';

  @override
  String get traxGuide_iconsTitle => 'Die Symbole';

  @override
  String get traxGuide_member => 'Ein Mitglied, mit seinem gewählten Symbol';

  @override
  String get traxGuide_memberText =>
      'Ihres finden Sie in den TRAX-Einstellungen.';

  @override
  String get traxGuide_old => 'Grau: Die GPS-Position ist evtl. veraltet';

  @override
  String get traxGuide_you => 'Sie';

  @override
  String get traxGuide_yourTrack => 'Ihre Spur';

  @override
  String get traxGuide_theirTrack =>
      'Die Spur eines Mitglieds, solange seine Infokarte offen ist';

  @override
  String get traxGuide_tripChannel => 'Der Tour-Kanal';

  @override
  String get traxGuide_tripChannelText =>
      'Ganz oben in „Chats“, solange TRAX an ist.';

  @override
  String get traxGuide_dontShowAgain => 'Nicht mehr anzeigen';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importieren';

  @override
  String get trex_importing => 'Wird importiert…';

  @override
  String get trex_empty => 'Noch keine TREX';

  @override
  String get trex_emptyHint =>
      'Importieren Sie GPX-Dateien oder ein ZIP davon, um sie auf der Karte zu sehen und ihnen zu folgen.';

  @override
  String get trex_search => 'TREX durchsuchen';

  @override
  String get trex_sort => 'Sortieren';

  @override
  String get trex_sortNearMe => 'In meiner Nähe';

  @override
  String get trex_sortName => 'Name';

  @override
  String get trex_sortNewest => 'Neueste';

  @override
  String get trex_sortLength => 'Länge';

  @override
  String trex_importAdded(int count) {
    return '$count TREX importiert';
  }

  @override
  String trex_importDuplicates(int count) {
    return '$count schon in TREX';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos zurückgeholt',
      one: '1 Foto zurückgeholt',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Fotos waren nicht lesbar',
      one: '1 Foto war nicht lesbar',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien hatten keine Linie',
      one: '1 Datei hatte keine Linie',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dateien waren nicht lesbar',
      one: '1 Datei war nicht lesbar',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Nichts zu importieren';

  @override
  String trex_away(String distance) {
    return '$distance entfernt';
  }

  @override
  String trex_climbFact(String height) {
    return '$height Anstieg';
  }

  @override
  String get trex_descent => 'Abstieg';

  @override
  String trex_atLeast(String value) {
    return 'mindestens $value';
  }

  @override
  String get trex_noContours =>
      'Keine Höhen: Hier sind keine Höhenlinien heruntergeladen.';

  @override
  String get trex_downloadContours => 'Höhenlinien herunterladen';

  @override
  String get trex_workingOutHeights => 'Höhen werden berechnet…';

  @override
  String get trex_caveat =>
      'MeshTrax kennt keine Sperrungen, Ausspülungen oder Wege, die Allrad brauchen.';

  @override
  String get trex_waypoints => 'Wegpunkte';

  @override
  String trex_offLine(String distance) {
    return '$distance abseits des TREX';
  }

  @override
  String get trex_follow => 'Folgen';

  @override
  String get trex_stopFollowing => 'Nicht mehr folgen';

  @override
  String get trex_exportGpx => 'GPX exportieren';

  @override
  String get trex_showOnMap => 'Auf Karte zeigen';

  @override
  String get trex_rename => 'Umbenennen';

  @override
  String get trex_colour => 'Farbe';

  @override
  String get trex_select => 'Auswählen';

  @override
  String trex_selected(int count) {
    return '$count ausgewählt';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count TREX löschen?',
      one: 'Diesen TREX löschen?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Dies kann nicht rückgängig gemacht werden.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Fotos werden mitgelöscht. Dies kann nicht rückgängig gemacht werden.',
      one: 'Das Foto wird mitgelöscht. Dies kann nicht rückgängig gemacht werden.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Nicht exportiert';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Vom Ende folgen';

  @override
  String get trex_turnAround => 'Umkehren';

  @override
  String get trex_waitingForPosition =>
      'Warte auf eine Position vom GPS Ihres Funkgeräts. Es braucht freie Sicht zum Himmel.';

  @override
  String get trex_offWarning => 'Warnen beim Abweichen vom TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Ton, Vibration und Benachrichtigung, wenn Sie 30 s lang mehr als $distance abseits sind';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Wieder auf $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Für $distance dieses TREX ist keine Karte heruntergeladen';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Für $distance dieses TREX fehlen Höhenlinien';
  }

  @override
  String get trex_download => 'Herunterladen';

  @override
  String get trex_saveMyTrack => 'Meine Spur als TREX speichern';

  @override
  String get trex_saveTrackTitle => 'Ihre Spur als TREX speichern?';

  @override
  String get trex_saveTrackText =>
      'Die Linie hinter Ihnen, um ihr erneut zu folgen oder sie zu teilen. Unterbrechungen bleiben Lücken.';

  @override
  String get trex_sinceTrax => 'Seit Beginn des TRAX-Modus';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Die letzten $hours Stunden',
      one: 'Die letzte Stunde',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Alles, die letzten $hours Stunden';
  }

  @override
  String get trex_noTrackYet => 'Noch keine Spur zum Speichern';

  @override
  String trex_trackName(String when) {
    return 'Spur $when';
  }

  @override
  String get trex_alreadyKept => 'Schon in TREX';

  @override
  String trex_savedAs(String name) {
    return 'Gespeichert als $name';
  }

  @override
  String get trex_open => 'Öffnen';

  @override
  String get trex_fromTrax => 'Aus Ihrer TRAX-Spur';

  @override
  String get trex_edit => 'Bearbeiten';

  @override
  String get trex_editTitle => 'TREX bearbeiten';

  @override
  String get trex_undo => 'Rückgängig';

  @override
  String get trex_redo => 'Wiederholen';

  @override
  String get trex_editHint =>
      'Tippen Sie auf einen Punkt, um ihn zu ändern, auf die Linie, um einen hinzuzufügen, oder drücken Sie lange für einen Wegpunkt.';

  @override
  String get trex_pointHint =>
      'Tippen Sie auf die Karte, um diesen Punkt zu verschieben.';

  @override
  String get trex_startHere => 'Hier beginnen';

  @override
  String get trex_endHere => 'Hier enden';

  @override
  String get trex_splitHere => 'Hier aufteilen';

  @override
  String get trex_deletePoint => 'Punkt löschen';

  @override
  String get trex_keepTwoPoints => 'Eine Linie braucht zwei Punkte';

  @override
  String trex_splitTitle(String name) {
    return '$name hier aufteilen?';
  }

  @override
  String get trex_splitText =>
      'Der Teil nach diesem Punkt wird ein eigener TREX. Ihre bisherigen Änderungen werden dabei gespeichert und können danach nicht mehr rückgängig gemacht werden.';

  @override
  String get trex_split => 'Aufteilen';

  @override
  String trex_splitPartName(String name) {
    return '$name, Teil 2';
  }

  @override
  String get trex_splitDone => 'In zwei Teile aufgeteilt';

  @override
  String get trex_join => 'Anderen TREX anhängen';

  @override
  String trex_joinTitle(String name) {
    return '$name am Ende anhängen?';
  }

  @override
  String get trex_joinStraight => 'Mit gerader Strecke dazwischen';

  @override
  String get trex_joinGap => 'Mit Lücke dazwischen';

  @override
  String get trex_joinButton => 'Anhängen';

  @override
  String get trex_waypoint => 'Wegpunkt';

  @override
  String get trex_waypointName => 'Name';

  @override
  String get trex_waypointNote => 'Notiz';

  @override
  String get trex_change => 'Ändern';

  @override
  String get trex_move => 'Verschieben';

  @override
  String get trex_waypointMoveHint =>
      'Tippen Sie auf die Karte, wo der Wegpunkt hin soll.';

  @override
  String get trex_leaveTitle => 'Ohne Speichern verlassen?';

  @override
  String trex_leaveText(String name) {
    return 'Ihre Änderungen an $name gehen verloren.';
  }

  @override
  String get trex_keepEditing => 'Weiter bearbeiten';

  @override
  String get trex_leave => 'Verlassen';

  @override
  String get trex_new => 'Neuer TREX';

  @override
  String get trex_newTitle => 'Neuer TREX';

  @override
  String get trex_newName => 'Neuer TREX';

  @override
  String get trex_nameTitle => 'TREX benennen';

  @override
  String get trex_noRouteHere =>
      'Hier kein Weg entlang von Pfaden: gerade Strecke';

  @override
  String get trex_findingWay => 'Weg wird gesucht…';

  @override
  String get trex_buildFirstHint => 'Tippen Sie auf die Karte, wo es losgeht.';

  @override
  String get trex_buildNextHint =>
      'Tippen Sie auf die Karte für den nächsten Halt.';

  @override
  String get trex_noRoutingData =>
      'Keine Routendaten heruntergeladen, daher sind die Strecken gerade.';

  @override
  String trex_offPaths(String distance) {
    return '$distance abseits von Wegen';
  }

  @override
  String get trex_straight => 'Gerade';

  @override
  String get trex_backToStart => 'Zurück zum Start';

  @override
  String get trex_returnSameWay => 'Gleicher Weg zurück';

  @override
  String get trex_saveFailed =>
      'Der TREX konnte nicht gespeichert werden. Versuchen Sie es erneut.';

  @override
  String trex_redoLastAs(String type) {
    return 'Letzte Strecke neu: $type';
  }

  @override
  String get trex_leaveNewText => 'Dieser neue TREX geht verloren.';

  @override
  String get trex_saveRoute => 'Als TREX speichern';

  @override
  String trex_routeName(String destination) {
    return 'Nach $destination';
  }

  @override
  String get trex_buildModeHint =>
      'Mit den Schaltflächen unten wählen Sie, wie es dorthin geht.';

  @override
  String get trex_share => 'Teilen';

  @override
  String get trex_shareOn => 'Teilen in';

  @override
  String trex_shareTitle(String name, String channel) {
    return '$name in $channel teilen?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets Pakete',
      one: '1 Paket',
    );
    return '$_temp0, etwa wie ein Foto. Alle im Kanal mit MeshTrax können den TREX speichern. Notizen und Fotos bleiben auf diesem Handy.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel ist ein Hashtag-Kanal: Jeder, der seinen Namen kennt, kann diese Route lesen, mit Start, Ziel und Wegpunkten. Nur MeshTrax zeigt sie an, die meisten dort werden sie also nicht sehen, aber jeder Repeater sendet sie komplett noch einmal.';
  }

  @override
  String get trex_noChannel =>
      'TREX werden in privaten Kanälen und Hashtag-Kanälen geteilt. Fügen Sie einen hinzu, um zu teilen.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Die letzten $count Wegpunkte passen nicht hinein und werden nicht gesendet.',
      one: 'Der letzte Wegpunkt passt nicht hinein und wird nicht gesendet.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Verbinden Sie ein Funkgerät, um zu teilen';

  @override
  String get trex_radioTooOld =>
      'Die Firmware dieses Funkgeräts ist zu alt, um einen TREX zu teilen. Sie braucht 1.15 oder neuer.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Paket $packet von $packets';
  }

  @override
  String get trex_notSent => 'Nicht gesendet';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Wegpunkte',
      one: '1 Wegpunkt',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Von $name';
  }

  @override
  String get trex_saved => 'Gespeichert';

  @override
  String get trex_cantRead => 'Dieser TREX kann nicht gelesen werden';

  @override
  String get trex_waitTitle => 'Mit dem Teilen warten';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Warten Sie $minutes Minuten',
      one: 'Warten Sie eine Minute',
    );
    return '$_temp0: Auf MeshCore-Frequenzen teilen sich Fotos und TREX über Repeater den Funkkanal.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX von $name: $have von $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance vor Ihnen auf dem TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance hinter Ihnen auf dem TREX';
  }

  @override
  String get trex_withYou => 'Bei Ihnen auf dem TREX';

  @override
  String get trex_gpsOff =>
      'Das GPS Ihres Funkgeräts ist aus, daher kein Fortschritt';

  @override
  String get trex_notConnectedFollow =>
      'Verbinden Sie Ihr Funkgerät, um zu folgen';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Funkgerät nicht verbunden · zuletzt bekannt $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Zuletzt bekannt $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Noch $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance geschafft';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance bis $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Er liegt Richtung $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Abseits des TREX: $distance von $name. Er liegt Richtung $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Sie folgen $name nicht mehr';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Sie folgen $name in Gegenrichtung';
  }

  @override
  String trex_followingName(String name) {
    return 'Sie folgen $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX sind die Spuren hinter Ihnen. TREX sind die Routen vor Ihnen.';

  @override
  String get trexGuide_title => 'So funktioniert TREX';

  @override
  String get trexGuide_lead =>
      'TRAX sind die Spuren hinter den Leuten. TREX sind die Routen, denen sie folgen: eine Linie auf der Karte, ihre Wegpunkte und ihre Höhen.';

  @override
  String get trexGuide_getTitle => 'TREX bekommen';

  @override
  String get trexGuide_get =>
      'Importieren Sie GPX-Dateien oder ein ZIP davon, speichern Sie Ihre TRAX-Spur, bauen Sie mit „Neuer TREX“ einen Halt für Halt, oder speichern Sie einen, den ein Freund in einem Chat geteilt hat.';

  @override
  String get trexGuide_followTitle => 'Folgen';

  @override
  String get trexGuide_follow =>
      'Tippen Sie auf einen TREX und dann auf „Folgen“. Die Leiste über der Karte zeigt die restliche Strecke und den nächsten Wegpunkt. Mit „Vom Ende folgen“ geht es in die Gegenrichtung.';

  @override
  String get trexGuide_offTitle => 'Abseits des TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Sind Sie 30 s lang mehr als $distance davon entfernt, warnt Ihr Handy und sagt, in welcher Richtung er liegt. Grundlage ist das GPS Ihres Funkgeräts: Bei ausgeschaltetem GPS oder veralteter Position zeigt die Leiste das an und warnt nicht.';
  }

  @override
  String get trexGuide_straightTitle => 'Gestrichelte Strecken';

  @override
  String get trexGuide_straight =>
      'Eine gestrichelte Strecke verläuft gerade, abseits von Wegen: durch ein trockenes Flussbett, Dünen oder offenes Gelände. Nichts sagt, dass Sie dort durchkommen.';

  @override
  String get trexGuide_heightsTitle => 'Höhen';

  @override
  String get trexGuide_shareOn =>
      '„Teilen“ sendet einen TREX per Funk in einem privaten Kanal oder einem Hashtag-Kanal, in wenigen Paketen, im Tempo eines Fotos. In einem Hashtag-Kanal kann jeder, der dessen Namen kennt, die Route lesen.';

  @override
  String get trexGuide_heights =>
      'Anstieg und Höhenprofil kommen aus Ihren heruntergeladenen Höhenlinien, nicht aus der Datei. So wird jeder TREX gleich gemessen.';

  @override
  String get trexGuide_shareTitle => 'Teilen';

  @override
  String get trexGuide_photosTitle => 'Fotos';

  @override
  String get trexGuide_photos =>
      'Tippen Sie auf einen TREX, um Fotos hinzuzufügen, platziert dort, wo sie aufgenommen wurden. Ein Foto, das Sie in MeshTrax aufnehmen, landet auch in den Fotos Ihres Handys. Fotos sind nicht in Backups enthalten: Ein Export als GPX mit Fotos sichert sie mit dem TREX.';

  @override
  String get trex_sendAgain => 'Erneut senden';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'TREX von $name kam nicht vollständig an ($have von $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'TREX teilen';

  @override
  String get trex_openTrex => 'TREX öffnen';

  @override
  String trex_waypointAlong(String distance, String name) {
    return 'Nach $distance auf $name';
  }

  @override
  String get trex_selectAll => 'Alle auswählen';

  @override
  String trex_importCouldntRead(String names) {
    return 'Nicht lesbar: $names';
  }

  @override
  String get trex_symbolPlace => 'Ort';

  @override
  String get trex_symbolFlag => 'Flagge';

  @override
  String get trex_symbolCamp => 'Lager';

  @override
  String get trex_symbolWater => 'Wasser';

  @override
  String get trex_symbolLodge => 'Lodge oder Hütte';

  @override
  String get trex_symbolMine => 'Bergwerk';

  @override
  String get trex_symbolInfo => 'Information';

  @override
  String get trex_colourPurple => 'Lila';

  @override
  String get trex_colourPink => 'Rosa';

  @override
  String get trex_colourTeal => 'Petrol';

  @override
  String get trex_colourBrown => 'Braun';

  @override
  String get trex_colourOlive => 'Oliv';

  @override
  String get trex_colourIndigo => 'Indigo';

  @override
  String get trex_photos => 'Fotos';

  @override
  String get trex_addPhoto => 'Foto hinzufügen';

  @override
  String get trex_photoUntitled => 'Foto';

  @override
  String get trex_openPhoto => 'Foto öffnen';

  @override
  String get trex_takePhoto => 'Foto aufnehmen';

  @override
  String get trex_fromPhotos => 'Aus Ihren Fotos';

  @override
  String get trex_placePhotoTitle => 'Wo wurde es aufgenommen?';

  @override
  String get trex_placeTaken => 'Aus dem Foto';

  @override
  String get trex_placeHere => 'Wo ich bin';

  @override
  String get trex_placeOnMap => 'Auf der Karte wählen';

  @override
  String trex_alongTrex(String distance) {
    return 'Nach $distance auf dem TREX';
  }

  @override
  String get trex_photoCaption => 'Beschriftung';

  @override
  String get trex_add => 'Hinzufügen';

  @override
  String get trex_next => 'Weiter';

  @override
  String get trex_photoBackupHint =>
      'Fotos sind nicht in Backups enthalten: Ein Export als GPX mit Fotos sichert sie.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Hinzugefügt am $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, nach $distance';
  }

  @override
  String get trex_photoAdded => 'Foto hinzugefügt';

  @override
  String get trex_photoAddedSaved =>
      'Foto hinzugefügt und in den Fotos Ihres Handys gespeichert';

  @override
  String get trex_photoNotKept => 'Das Foto konnte nicht gespeichert werden';

  @override
  String get trex_photoMissing => 'Foto nicht auf diesem Handy';

  @override
  String get trex_photoMissingHint =>
      'Fotos sind nicht in Backups enthalten. Ein Export als GPX mit Fotos sichert sie.';

  @override
  String get trex_photoBringBack =>
      'Importieren Sie das ZIP aus dem Export als GPX mit Fotos, um es zurückzuholen.';

  @override
  String get trex_coverSet => 'Als Titelbild verwenden';

  @override
  String get trex_coverIs => 'Titelbild';

  @override
  String get trex_movePhoto => 'Verschieben';

  @override
  String get trex_deletePhotoTitle => 'Dieses Foto löschen?';

  @override
  String get trex_deletePhotoBody =>
      'Es wird vom TREX und von diesem Handy entfernt.';

  @override
  String get trex_placePickHint =>
      'Tippen Sie auf die Karte, wo das Foto aufgenommen wurde.';

  @override
  String get trex_placeHereButton => 'Hier platzieren';

  @override
  String get trex_exportGpxOnly => 'Nur GPX';

  @override
  String get trex_exportWithPhotos => 'GPX mit Fotos';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return 'Nach $distance auf $name · hinzugefügt am $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Bei Beobachtern in $region prüfen';
  }

  @override
  String get channelRegion_observersOn =>
      'Fragt Beobachter, ob jede Sendung hier gehört wurde';

  @override
  String get channelRegion_observersOff =>
      'Hier keine Prüfung bei Beobachtern und kein erneutes Senden, wenn nur ein Repeater weitergeleitet hat';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Kein Beobachter hat die letzten $count Sendungen hier gehört. Neuer Versuch am $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'YouTube-Vorschaubilder';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Zeigt ein Bild zu YouTube-Links in Chats, von YouTube geladen';

  @override
  String get appSettings_autoPlayGifs => 'GIFs automatisch abspielen';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Aus: Ein GIF zeigt sein erstes Bild, bis Sie darauf tippen';

  @override
  String get alert_warning => 'Wetterwarnung';

  @override
  String get alert_watch => 'Wettervorwarnung';

  @override
  String get alert_advisory => 'Wetterhinweis';

  @override
  String get alert_statement => 'Wettermitteilung';

  @override
  String get alert_general => 'Warnmeldung';

  @override
  String alert_updated(String time) {
    return 'Aktualisiert $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Aufgehoben $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Aufhebung durch $name, nicht verifiziert';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Aktualisierung durch $name, nicht verifiziert';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Von $source · weitergeleitet';
  }

  @override
  String get alert_relayed => 'Weitergeleitete Warnmeldung';

  @override
  String get weather_report => 'Wetter';

  @override
  String weather_forecast(String period) {
    return 'Vorhersage · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'klar',
      'sunny': 'sonnig',
      'fair': 'heiter',
      'partly': 'teils bewölkt',
      'cloudy': 'bewölkt',
      'overcast': 'bedeckt',
      'fog': 'Nebel',
      'frz_fog': 'gefrierender Nebel',
      'mist': 'feuchter Dunst',
      'haze': 'Dunst',
      'smoke': 'Rauch',
      'dust': 'Staub',
      'sand': 'Sand',
      'ash': 'Asche',
      'drizzle': 'Nieselregen',
      'rain': 'Regen',
      'showers': 'Schauer',
      'tstorm': 'Gewitter',
      'snow': 'Schnee',
      'blsnow': 'Schneetreiben',
      'sleet': 'Eiskörner',
      'frz_rain': 'gefrierender Regen',
      'hail': 'Hagel',
      'wind': 'Wind',
      'funnel': 'Trichterwolke',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky, leicht';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky, stark';
  }

  @override
  String get weather_skyLabel => 'Himmel';

  @override
  String get weather_temperature => 'Temperatur';

  @override
  String weather_feelsLike(String value) {
    return 'Gefühlt $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Taupunkt $value';
  }

  @override
  String weather_high(String value) {
    return 'Höchstwert $value';
  }

  @override
  String weather_low(String value) {
    return 'Tiefstwert $value';
  }

  @override
  String weather_sea(String value) {
    return 'Meer $value';
  }

  @override
  String get weather_humidity => 'Luftfeuchtigkeit';

  @override
  String get weather_wind => 'Wind';

  @override
  String weather_gusts(String speed) {
    return 'Böen $speed';
  }

  @override
  String get weather_pressure => 'Luftdruck';

  @override
  String get weather_visibility => 'Sichtweite';

  @override
  String get weather_cloud => 'Bewölkung';

  @override
  String get weather_rain => 'Regen';

  @override
  String get weather_snow => 'Schnee';

  @override
  String get weather_rainChance => 'Regen- oder Schneewahrscheinlichkeit';

  @override
  String get weather_uv => 'UV-Index';

  @override
  String get weather_airQuality => 'Luftqualität';

  @override
  String get weather_lightning => 'Nächster Blitz in den letzten 15 Minuten';

  @override
  String get weather_waves => 'Wellen';

  @override
  String get weather_tide => 'Gezeiten';

  @override
  String get weather_river => 'Flusspegel / Hochwasserschwelle';

  @override
  String get weather_space => 'Weltraumwetter';

  @override
  String get weather_sun => 'Sonnenaufgang und -untergang';

  @override
  String get weather_station => 'Station';

  @override
  String get weather_alertInForce => 'Gültige Warnmeldung';

  @override
  String get tray_voice => 'Sprachnachricht';

  @override
  String get voice_settingsTitle => 'Sprachnachrichten';

  @override
  String voice_enableHint(String size) {
    return 'Sprachnachrichten über das Funkgerät aufnehmen, senden und abspielen. Benötigt das $size große Audiomodell auf diesem Handy.';
  }

  @override
  String get voice_modelTitle => 'Audiomodell';

  @override
  String voice_modelNeeded(String size) {
    return 'Zum Aufnehmen und Abspielen von Sprachnachrichten nötig: $size';
  }

  @override
  String get voice_downloadModel => 'Audiomodell herunterladen';

  @override
  String get voice_deleteModel => 'Audiomodell löschen';

  @override
  String get voice_deleteModelTitle => 'Audiomodell löschen?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Sprachnachrichten können erst wieder aufgenommen oder abgespielt werden, wenn es erneut heruntergeladen ist ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Audiomodell ($index von $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Lizenz des Audiomodells ($index von $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Lizenzen';
  }

  @override
  String get voice_licencesTitle => 'Lizenzen des Audiomodells';

  @override
  String get voice_licencesIntro =>
      'Sprachnachrichten werden mit Mimi von Kyutai (CC BY 4.0) codiert und mit RNNoise von Xiph (BSD-3-Clause) von Hintergrundgeräuschen befreit. Dies sind die Hinweise und Lizenzen, die dazugehören.';

  @override
  String get voice_licencesMissing =>
      'Die Lizenztexte werden mit dem Audiomodell heruntergeladen.';

  @override
  String get voice_noiseFilter => 'Rauschfilter';

  @override
  String get voice_noiseFilterHint =>
      'Entfernt Hintergrundgeräusche, bevor eine Nachricht gesendet wird';

  @override
  String get voice_quality => 'Klangqualität';

  @override
  String get voice_qualityLow => 'Niedrig';

  @override
  String get voice_qualityMedium => 'Mittel';

  @override
  String get voice_qualityHigh => 'Hoch';

  @override
  String get voice_qualityDrops =>
      'Bei einer längeren Nachricht sinkt die Qualität, damit sie passt';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Etwa $seconds s Sprache pro Paket';
  }

  @override
  String get voice_title => 'Sprachnachricht';

  @override
  String get voice_cantRead =>
      'Diese Sprachnachricht kann nicht gelesen werden';

  @override
  String get voice_newer =>
      'Diese Sprachnachricht braucht eine neuere MeshTrax-Version';

  @override
  String get voice_playOnPhone => 'Spielen Sie sie auf Ihrem Handy ab';

  @override
  String get voice_getVoice => 'Sprachnachrichten einschalten';

  @override
  String voice_getVoiceHint(String size) {
    return 'Um sie abzuspielen, braucht dieses Handy das Audiomodell: $size.';
  }

  @override
  String get voice_offHint =>
      'Sprachnachrichten sind auf diesem Handy ausgeschaltet.';

  @override
  String get voice_getVoiceTitle => 'Sprachnachrichten einschalten?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax lädt das Audiomodell ($size) herunter, damit es Sprachnachrichten aufnehmen und abspielen kann. Lassen Sie MeshTrax geöffnet, bis der Download fertig ist; der Fortschritt erscheint auch in den App-Einstellungen unter „Nachrichten“, „Sprachnachrichten“.';
  }

  @override
  String get voice_play => 'Abspielen';

  @override
  String get voice_stop => 'Stopp';

  @override
  String get voice_preparing => 'Wird vorbereitet…';

  @override
  String voice_partial(int have, int count) {
    return '$have von $count Paketen';
  }

  @override
  String get voice_noMemory =>
      'Nicht genug freier Arbeitsspeicher. Schließen Sie andere Apps und versuchen Sie es erneut.';

  @override
  String get voice_playFailed => 'Die Nachricht konnte nicht abgespielt werden';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Sprachnachricht von $name: $have von $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Sprachnachricht von $name kam nicht vollständig an ($have von $count)';
  }

  @override
  String get voice_playWhatCame => 'Abspielen, was ankam';

  @override
  String get voice_notConnected =>
      'Verbinden Sie ein Funkgerät, um eine Sprachnachricht zu senden';

  @override
  String get voice_radioTooOld =>
      'Die Firmware dieses Funkgeräts ist zu alt, um Sprachnachrichten zu senden. Sie braucht 1.15 oder neuer.';

  @override
  String get voice_waitTitle => 'Mit dem Senden warten';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Warten Sie $minutes Minuten',
      one: 'Warten Sie eine Minute',
    );
    return '$_temp0: Auf MeshCore-Frequenzen teilen sich Fotos, TREX und Sprachnachrichten über Repeater den Funkkanal.';
  }

  @override
  String get voice_starting => 'Wird vorbereitet…';

  @override
  String get voice_recording => 'Aufnahme läuft';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · noch etwa $left';
  }

  @override
  String get voice_recordHint =>
      'Pausen werden gekürzt. Die Aufnahme stoppt von selbst, wenn die Nachricht voll ist.';

  @override
  String get voice_finishing => 'Wird abgeschlossen…';

  @override
  String get voice_full => 'Die Nachricht ist voll';

  @override
  String voice_droppedTo(String quality) {
    return 'Qualität: $quality, damit sie passt';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets Paketen',
      one: '1 Paket',
    );
    return '$length in $_temp0 + Reparaturpaket';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Danach warten Fotos, TREX und Sprachnachrichten über Repeater $minutes Min.';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel ist offen: Jeder, der beitritt, kann das hören.';
  }

  @override
  String get voice_send => 'Senden';

  @override
  String get voice_listen => 'Anhören';

  @override
  String get voice_again => 'Neu aufnehmen';

  @override
  String get voice_nothingHeard => 'Es war keine Sprache zu hören';

  @override
  String get voice_noMicrophone =>
      'MeshTrax darf das Mikrofon nicht verwenden. Erlauben Sie es in den Einstellungen des Handys.';

  @override
  String get voice_failed => 'Die Aufnahme wurde abgebrochen';

  @override
  String get repair_settingsTitle => 'Anderen beim Rest helfen';

  @override
  String get repair_settingsHint =>
      'Fehlt jemandem ein Teil eines Fotos, einer Sprachnachricht oder eines TREX, das Sie erhalten haben, kann Ihr Handy ihn senden. Das Handy, das der Person am nächsten ist, sendet zuerst.';

  @override
  String get repair_offerTitle => 'Anderen beim Rest helfen?';

  @override
  String repair_offerBody(String channel) {
    return 'Fotos, Sprachnachrichten und TREX reisen in kleinen Stücken über das Mesh. Manchmal geht ein Stück verloren, und wem es fehlt, tippt auf „Rest anfordern“.\n\nJemand in $channel hat gerade danach gefragt, und Ihr Handy hat die fehlenden Stücke.\n\nSchalten Sie dies ein, kann Ihr Handy diese Stücke für die Person senden. Das Handy, das ihr am nächsten ist, sendet zuerst, sodass meist nur eines sendet.\n\nDas braucht ab und zu etwas Sendezeit Ihres Funkgeräts. Sie können es jederzeit in den Einstellungen ändern.';
  }

  @override
  String get repair_notNow => 'Nicht jetzt';

  @override
  String get repair_turnOn => 'Einschalten';

  @override
  String keyClash_strip(int count) {
    return '$count Kontakte auf dem Funkgerät haben denselben Schlüsselanfang';
  }

  @override
  String get keyClash_title => 'Schlüsselkonflikt auf dem Funkgerät';

  @override
  String get keyClash_risk =>
      'Standard-DMs können beim falschen Kontakt landen oder im falschen Chat erscheinen';

  @override
  String keyClash_messaged(String when) {
    return 'Zuletzt angeschrieben: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Nie angeschrieben';

  @override
  String get keyClash_removeOthers => 'Die anderen vom Funkgerät entfernen';

  @override
  String keyClash_removeConfirm(String names) {
    return '$names vom Funkgerät entfernen? Ihre Chats mit ihnen werden ebenfalls gelöscht.';
  }

  @override
  String keyClash_with(String names) {
    return 'Schlüsselkonflikt mit $names';
  }

  @override
  String get gif_cantLoad =>
      'GIF kann nicht geladen werden\nZum Wiederholen tippen';

  @override
  String get gif_tapToLoad => 'Tippen, um das GIF zu laden';

  @override
  String get contacts_clockCorrected =>
      'Die Uhr des Absenders geht falsch – angezeigt wird die Empfangszeit';

  @override
  String get appSettings_privacy => 'Datenschutz';

  @override
  String get appSettings_termsOfUse => 'Nutzungsbedingungen';

  @override
  String get appSettings_noBlocked =>
      'Keine blockierten Nutzer. Halten Sie eine Nachricht gedrückt, um den Absender zu blockieren oder zu melden.';

  @override
  String get appSettings_blockedContact => 'Blockierter Kontakt';

  @override
  String get appSettings_blockedChannelSender => 'Blockierter Kanal-Absender';

  @override
  String get appSettings_unblock => 'Freigeben';

  @override
  String get appSettings_connection => 'Verbindung';

  @override
  String get appSettings_autoConnect => 'Beim Start automatisch verbinden';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Beim Öffnen der App automatisch mit dem zuletzt verwendeten Bluetooth-Gerät verbinden. Trennen Sie die Verbindung über das Menü, um ein anderes Gerät zu wählen.';

  @override
  String get appSettings_autoFavorite =>
      'Beim Chatten automatisch als Favorit markieren';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Markiert einen Kontakt automatisch als Favorit, wenn Sie einen Chat beginnen. Das Funkgerät überschreibt womöglich Kontakte, die keine Favoriten sind; daher wird empfohlen, dies eingeschaltet zu lassen.';

  @override
  String get appSettings_autoFavoriteOn =>
      'Automatische Favoriten eingeschaltet';

  @override
  String get appSettings_autoFavoriteOff =>
      'Automatische Favoriten ausgeschaltet';

  @override
  String get appSettings_inlineGifs => 'GIFs im Chat';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Zeigt Giphy-Links im Chat als animierte GIFs';

  @override
  String get appSettings_gifsAsLinks => 'GIFs als Links senden';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Sendet einen https-Link zu Giphy statt eines g:-Codes. Wer eine App nutzt, die g:-Codes nicht lesen kann, tippt auf den Link, um das GIF zu sehen.';

  @override
  String get signal_wait => 'Warten';

  @override
  String notification_reacted(String emoji) {
    return 'Hat mit $emoji reagiert';
  }

  @override
  String get notification_sentGif => 'Hat ein GIF gesendet';

  @override
  String get notification_sentDrawing => 'Hat eine Zeichnung gesendet';

  @override
  String get background_title => 'MeshTrax läuft';

  @override
  String get background_text => 'Hält die Verbindung zum Funkgerät';

  @override
  String get background_channelName => 'MeshTrax im Hintergrund';

  @override
  String get background_channelDescription =>
      'Hält MeshTrax im Hintergrund am Laufen.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Entdeckte Kontakte von diesem Gerät entfernen.';

  @override
  String get discoveredContacts_includeRepeaters => 'Repeater einbeziehen';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Älter als $days Tage',
      one: 'Älter als 1 Tag',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Entdeckte Kontakte älter als $days Tage gelöscht.',
      one: 'Entdeckte Kontakte älter als 1 Tag gelöscht.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Alle entdeckten Kontakte';

  @override
  String get discoveredContacts_deletedAll =>
      'Alle entdeckten Kontakte gelöscht.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed von $total fehlgeschlagen: $first',
      one: '1 von $total fehlgeschlagen: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Neuer Versuch ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'über $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Unbekannt [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'z. B. ab12';

  @override
  String get common_unknown => 'Unbekannt';

  @override
  String get backup_abortedNotConnected =>
      'Sicherung abgebrochen: Das Funkgerät ist nicht verbunden';

  @override
  String backup_abortedTimeout(String step) {
    return 'Sicherung abgebrochen: Zeitüberschreitung beim $step';
  }

  @override
  String get backup_stepChannelSync => 'Synchronisieren der Kanäle';

  @override
  String get backup_stepContactSync => 'Synchronisieren der Kontakte';

  @override
  String get backup_stepFullContactSync =>
      'vollständigen Synchronisieren der Kontakte';

  @override
  String get restore_identityNotAccepted =>
      'Der Identitätsschlüssel des Funkgeräts wurde nicht angenommen';

  @override
  String restore_notAccepted(String what) {
    return '$what wurde nicht angenommen';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return '„$command“ wurde nicht angenommen';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Keine Antwort auf „$command“';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Kanal „$name“ wurde nicht angenommen';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Kanalplatz $slot wurde nicht angenommen';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Kanalplatz $slot wurde nicht geleert';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Kontakt „$name“ wurde nicht angenommen';
  }

  @override
  String get restore_identityNotConfirmed =>
      'Das Funkgerät hat die wiederhergestellte Identität nicht rechtzeitig bestätigt';

  @override
  String get restore_contactsStillSyncing =>
      'Die Kontaktliste wurde noch synchronisiert, als die Wiederherstellung fertig war';

  @override
  String channelHealth_noName(int slot) {
    return 'Platz $slot hat einen Schlüssel, aber keinen Namen.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Doppelter Kanal: Die Plätze $slots haben denselben Schlüssel ($name). Löschen Sie den überzähligen Platz.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Die Kanäle $names haben denselben Funk-Hash – die Zustellung funktioniert weiter, aber das Entschlüsseln dauert länger, und für Mithörende sieht der Verkehr gleich aus.';
  }

  @override
  String get restore_whyNotInBackup => 'nicht in der Sicherung';

  @override
  String get restore_whyUnsupported =>
      'von der Firmware dieses Funkgeräts nicht unterstützt';

  @override
  String get restore_whyOnOffOnly =>
      'dieses Funkgerät kann es nur ein- oder ausschalten, und die Sicherung erlaubt manche Typen, andere nicht';

  @override
  String get restore_whyNoWifi => 'dieses Funkgerät hat kein WLAN';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Die Weiterleitung durch das Funkgerät wurde ausgeschaltet: Auf der gesicherten Frequenz ist Weiterleiten nicht erlaubt';

  @override
  String get restore_wifiPasswordNote =>
      'WLAN-Passwort (Sicherungen enthalten es nie: Geben Sie es in den WLAN-Einstellungen ein und starten Sie dann das Funkgerät neu)';

  @override
  String get restore_labelRadioSettings => 'Funkeinstellungen';

  @override
  String get restore_labelTxPower => 'Sendeleistung';

  @override
  String get restore_labelPathHashSize => 'Pfad-Hash-Größe';

  @override
  String get restore_labelTelemetryAdvert =>
      'Telemetrie- und Ankündigungseinstellungen';

  @override
  String get restore_labelAutoAddSettings =>
      'Einstellungen zum automatischen Hinzufügen von Kontakten';

  @override
  String get restore_labelFloodScope => 'Standardregion für geflutete Pakete';

  @override
  String get restore_labelTuning => 'Feinabstimmung';

  @override
  String restore_labelSetting(String key) {
    return 'Einstellung $key';
  }

  @override
  String get restore_labelClientRepeat => 'Weiterleitung durch das Funkgerät';

  @override
  String get restore_labelTelemetrySharing => 'Telemetrie-Freigabe';

  @override
  String get restore_labelAutoAdd => 'Kontakte automatisch hinzufügen';

  @override
  String get restore_labelAutoAddHops =>
      'Hop-Grenze für automatisches Hinzufügen';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Funkeinstellungen $names';
  }

  @override
  String get restore_labelCliSettings => 'Befehlszeilen-Einstellungen';

  @override
  String get restore_labelWifi => 'WLAN';

  @override
  String get backup_notSavedTelemetry => 'Telemetrie-Freigabe';

  @override
  String get backup_notSavedAdvertLocation => 'Standort in Ankündigungen';

  @override
  String get backup_notSavedMultiAcks => 'Mehrfachbestätigungen';

  @override
  String get backup_notSavedAutoAdd => 'automatisches Hinzufügen von Kontakten';

  @override
  String get backup_notSavedAutoAddHops =>
      'Hop-Grenze für automatisches Hinzufügen';

  @override
  String get backup_notSavedClientRepeat => 'Weiterleitung durch das Funkgerät';

  @override
  String get backup_notSavedPathHash => 'Pfad-Hash-Größe';

  @override
  String get backup_notSavedFloodScope => 'Standardregion für geflutete Pakete';

  @override
  String get backup_notSavedTuning => 'Feinabstimmung';

  @override
  String get backup_notSavedCli => 'Befehlszeilen-Einstellungen';

  @override
  String get settings_infoFirmwareVersion => 'Firmware-Version';

  @override
  String get settings_infoProtocolVersion => 'Protokollversion';

  @override
  String get settings_infoTransportType => 'Verbindungsart';

  @override
  String get settings_infoCurrentTxPower => 'Aktuelle Sendeleistung';

  @override
  String get settings_infoMaxTxPower => 'Maximale Sendeleistung';

  @override
  String get settings_infoFrequency => 'Frequenz';

  @override
  String get settings_infoSpreadingFactor => 'Spreizfaktor (SF)';

  @override
  String get settings_infoCodingRate => 'Kodierrate (CR)';

  @override
  String get settings_pathHashSize => 'Pfad-Hash-Größe';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Pfad-Hash-Größe festlegen (1–2 Bytes)';

  @override
  String get settings_forgetRoutes => 'Alle Routen vergessen';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Lernt jede Route mit der aktuellen Pfad-Hash-Größe neu. Die nächste Nachricht an jeden Kontakt wird einmal geflutet.';

  @override
  String get settings_purgeContacts => 'Kontakte bereinigen';

  @override
  String get settings_purgeContactsSubtitle =>
      'Nicht favorisierte Kontakte vom Gerät entfernen';

  @override
  String get settings_backUp => 'Dieses Funkgerät sichern';

  @override
  String get settings_backUpSubtitle =>
      'Identität, Einstellungen, Kanäle und Kontakte des Funkgeräts sowie die App-Einstellungen in einer Datei speichern';

  @override
  String get settings_restore => 'Dieses Funkgerät wiederherstellen';

  @override
  String get settings_restoreSubtitle =>
      'Funkgerät aus einer Sicherungsdatei einrichten';

  @override
  String get settings_noLearnedRoutes =>
      'Das Funkgerät hat keine gelernten Routen.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'Das Funkgerät kennt $routes gelernte Routen',
      one: 'Das Funkgerät kennt 1 gelernte Route',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes Bytes',
      one: '1 Byte',
    );
    return '$_temp0, jede mit der Hash-Größe, mit der sie gelernt wurde. Wenn Sie sie vergessen, wird die nächste Nachricht an jeden Kontakt einmal geflutet und lernt die Route mit $_temp1 neu.';
  }

  @override
  String get settings_forget => 'Vergessen';

  @override
  String get settings_forgettingRoutes => 'Routen werden vergessen…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Routen vergessen.',
      one: '1 Route vergessen.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Wählen Sie die Anzahl Bytes pro Hop. Größere Hashes verringern Kollisionen, aber auch die maximale Hop-Zahl (1 Byte ≈ 64 Hops, 2 Bytes ≈ 32 Hops).';

  @override
  String settings_pathHashBytes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Bytes',
      one: '1 Byte',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeUpdated => 'Pfad-Hash-Größe aktualisiert.';

  @override
  String get settings_purgeContactsConfirm =>
      'Dadurch werden Kontakte aus dem Gerätespeicher entfernt. Ohne Sicherung lässt sich das nicht rückgängig machen.';

  @override
  String get settings_purgeIncludeFavorites => 'Favoriten einbeziehen';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Wenn aktiviert, werden auch markierte Kontakte entfernt.';

  @override
  String get settings_purge => 'Bereinigen';

  @override
  String get settings_backUpConfirmTitle => 'Dieses Funkgerät sichern?';

  @override
  String get settings_backUpConfirm =>
      'Die Sicherung speichert Identität, Namen, Funkeinstellungen, Kanäle und Kontakte des Funkgeräts sowie die Einstellungen dieser App.\n\nDie Datei enthält den privaten Schlüssel des Funkgeräts, die Kanalschlüssel und gespeicherte Repeater-Passwörter. Wer die Datei hat, kann Ihre Nachrichten lesen und als dieses Funkgerät senden. Bewahren Sie sie daher sicher auf.\n\nGespeichert werden nur Einstellungen, die die Firmware dieses Funkgeräts meldet. Einstellungen, die es nur auf dem eigenen Bildschirm des Funkgeräts gibt (etwa der Summer), sind nicht enthalten.';

  @override
  String get settings_backUpAction => 'Sichern';

  @override
  String get settings_backupReadingSettings =>
      'Funkeinstellungen werden gelesen...';

  @override
  String get settings_backingUp => 'Sicherung läuft';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Kontakt $done von $total wird gelesen...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Sicherung fehlgeschlagen: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Sicherung gespeichert unter: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'unbekannte Version';

  @override
  String get settings_backupSavedNoKey =>
      'Sicherung ohne Identitätsschlüssel gespeichert';

  @override
  String get settings_backupSaved => 'Sicherung gespeichert';

  @override
  String get settings_backupNoKeyExplained =>
      'Die Firmware dieses Funkgeräts erlaubt nicht, den Identitätsschlüssel zu exportieren. Beim Wiederherstellen dieser Sicherung erhält das Funkgerät eine neue Identität, und Ihre Kontakte müssen erst von ihm hören, bevor sie ihm schreiben können.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Die Firmware dieses Funkgeräts ($firmware) meldet diese Einstellungen nicht, daher wurden sie nicht gespeichert: $settings. Beim Wiederherstellen dieser Sicherung bleiben sie auf dem Funkgerät, wie sie sind.';
  }

  @override
  String get settings_backupParseFailed =>
      'Die Sicherungsdaten konnten nicht gelesen werden. Stellen Sie sicher, dass es eine gültige MeshTrax-Sicherungsdatei ist.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Kontakte werden wiederhergestellt...',
      one: '1 Kontakt wird wiederhergestellt...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored =>
      'Kontakte erfolgreich wiederhergestellt.';

  @override
  String get settings_restoreConfirmTitle =>
      'Dieses Funkgerät wiederherstellen?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts Kontakten',
      one: '1 Kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels Kanälen',
      one: '1 Kanal',
    );
    return 'Sicherung von „$name“ mit $_temp0 und $_temp1.';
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
      other: '$contacts Kontakten',
      one: '1 Kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels Kanälen',
      one: '1 Kanal',
    );
    return 'Sicherung von „$name“ vom $made mit $_temp0 und $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Dadurch wird alles auf dem verbundenen Funkgerät ersetzt – Identität, Name, Funkeinstellungen, Kanäle und Kontakte. Das lässt sich nicht rückgängig machen.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Dadurch wird alles auf dem verbundenen Funkgerät ersetzt – Identität, Name, Funkeinstellungen, Kanäle und Kontakte. Sie können auch die Einstellungen dieser App mit denen aus der Sicherung überschreiben. Das lässt sich nicht rückgängig machen.';

  @override
  String get settings_restoreNoIdentity =>
      'Diese Sicherung enthält keinen Identitätsschlüssel, daher behält das Funkgerät seine jetzige Identität.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Die Sicherung stammt von einem Funkgerät mit neuerer Firmware ($backup) als dieses ($radio). Einstellungen, die dieses Funkgerät nicht hat, bleiben, wie sie sind.';
  }

  @override
  String get settings_restoreRadioOnly => 'Nur Funkgerät';

  @override
  String get settings_restoreRadioAndApp => 'Funkgerät + App-Einstellungen';

  @override
  String get settings_restoreAction => 'Wiederherstellen';

  @override
  String get settings_restoreStarting => 'Wird gestartet...';

  @override
  String get settings_restoring => 'Wiederherstellung läuft';

  @override
  String get settings_restoreStepIdentity =>
      'Identität wird wiederhergestellt...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Einstellungen werden geschrieben ($done von $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Kanäle werden geschrieben ($done von $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Kontakte, die nicht in der Sicherung sind, werden entfernt ($done von $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Kontakte werden geschrieben ($done von $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Funkgerät wird neu eingelesen...';

  @override
  String settings_restoreFailed(String error) {
    return 'Wiederherstellung fehlgeschlagen: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts Kontakte',
      one: '1 Kontakt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels Kanäle',
      one: '1 Kanal',
    );
    return '$_temp0 und $_temp1 wiederhergestellt.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'Das Funkgerät nutzt jetzt die gesicherte Identität. Ist das ursprüngliche Funkgerät noch eingerichtet, lassen Sie nur eines von beiden eingeschaltet.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Die Firmware dieses Funkgeräts erlaubt keinen Import eines Identitätsschlüssels, daher behält es seine eigene Identität.';

  @override
  String get settings_restoreIdentityMissing =>
      'Die Sicherung enthält keinen Identitätsschlüssel, daher behält das Funkgerät seine eigene Identität.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Kontakte, die nicht in der Sicherung waren, wurden vom Funkgerät entfernt.',
      one: '1 Kontakt, der nicht in der Sicherung war, wurde vom Funkgerät entfernt.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count Kanäle passten nicht auf dieses Funkgerät und wurden übersprungen.',
      one: '1 Kanal passte nicht auf dieses Funkgerät und wurde übersprungen.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Probleme:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Unverändert:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Starten Sie die App neu, damit alle wiederhergestellten App-Einstellungen wirksam werden.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Wiederherstellung mit Problemen abgeschlossen';

  @override
  String get settings_restoreComplete => 'Wiederherstellung abgeschlossen';

  @override
  String get settings_restoreRestartRadio => 'Funkgerät neu starten';

  @override
  String get settings_restoreDone => 'Fertig';

  @override
  String get nearby_listening => 'Hört zu...';

  @override
  String get nearby_repeater => 'Repeater';

  @override
  String get nearby_up => '↑ Auf';

  @override
  String get nearby_down => '↓ Ab';

  @override
  String get nearby_waiting => 'Warten auf Antworten...';

  @override
  String get nearby_noneHeard => 'Noch keine Repeater gehört.';

  @override
  String get nearby_asking => 'Die Repeater, die Sie hören, werden gefragt...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bisher haben $count Repeater geantwortet...',
      one: 'Bisher hat 1 Repeater geantwortet...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Tippen Sie auf Discover, um zu fragen, welche Repeater Sie gerade hören.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Kein Repeater hat geantwortet (vor $ago). Repeater antworten höchstens 4-mal alle 2 Minuten, versuchen Sie es also gleich noch einmal.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Repeater haben geantwortet (vor $ago)',
      one: '1 Repeater hat geantwortet (vor $ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'hat vor $ago geantwortet';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'vor $ago gehört';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count teilen $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'nächster $distance';
  }

  @override
  String get nearby_noPosition => 'kein Standort';

  @override
  String get nearby_notInContacts => 'Nicht in den Kontakten';

  @override
  String nearby_ambiguous(int count) {
    return '$count Kontakte teilen diesen Code – nicht erkennbar, welcher';
  }

  @override
  String get nearby_codeOnly =>
      'Nur sein Code ist bekannt – Discover, um sich anzumelden';

  @override
  String contacts_autoAdded(String name) {
    return '$name wurde automatisch zu den Kontakten hinzugefügt.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return '$name konnte nicht in den Kontakten gespeichert werden.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Kamera wird nicht unterstützt.\nVerwenden Sie die Galerie-Schaltfläche.';

  @override
  String get qr_cameraPermissionDenied =>
      'Kamerazugriff verweigert.\nBitte erlauben Sie den Kamerazugriff in den Einstellungen.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Die Kamera wird auf diesem Gerät nicht unterstützt.';

  @override
  String qr_cameraFailed(String details) {
    return 'Kamera konnte nicht gestartet werden.\n$details';
  }

  @override
  String get map_failedToLoad => 'Die Karte konnte nicht geladen werden.';

  @override
  String get offlineMaps_startFailed =>
      'Der Download konnte nicht gestartet werden';

  @override
  String get offlineMaps_restartFailed =>
      'Der Download konnte nicht fortgesetzt werden';

  @override
  String get offlineMaps_installFailed =>
      'Die Karte konnte nicht installiert werden';

  @override
  String get offlineMaps_copyDriveRemoved => 'Das Laufwerk wurde entfernt';

  @override
  String get terms_title => 'Community-Richtlinien';

  @override
  String get terms_body =>
      'Mit MeshTrax tauschen Sie Nachrichten über ein dezentrales LoRa-Mesh aus. Wenn Sie fortfahren, stimmen Sie unseren Nutzungsbedingungen zu:\n\n• Keine anstößigen, beleidigenden, belästigenden oder illegalen Inhalte.\n• Für solche Inhalte und solches Verhalten gilt null Toleranz.\n• Sie können Inhalte melden und Nutzer über jede Nachricht blockieren.\n\nInhalte gehen direkt von Gerät zu Gerät; der Entwickler hostet oder kontrolliert sie nicht, geht aber Meldungen nach. Die vollständigen Bedingungen finden Sie unter Einstellungen → Datenschutz.';

  @override
  String get terms_decline => 'Ablehnen';

  @override
  String get terms_agree => 'Zustimmen';

  @override
  String get report_noEmailApp =>
      'Keine E-Mail-App zum Senden der Meldung vorhanden.';

  @override
  String get offlineMaps_fileMissing => 'Die heruntergeladene Datei fehlt';

  @override
  String get offlineMaps_checkFailed =>
      'Die Datei hat die Prüfung nicht bestanden';

  @override
  String get offlineMaps_notOnDrive => 'Die Datei ist nicht auf dem Laufwerk';

  @override
  String get offlineMaps_copyFailed =>
      'Die Datei konnte nicht vom Laufwerk kopiert werden';

  @override
  String get offlineMaps_couldNotCheck =>
      'Die heruntergeladene Datei konnte nicht geprüft werden';

  @override
  String get offlineMaps_noConnection => 'Keine Verbindung zum Server';

  @override
  String get offlineMaps_storageOrNetworkError =>
      'Speicher- oder Netzwerkfehler';

  @override
  String get offlineMaps_badAddress => 'Ungültige Download-Adresse';

  @override
  String get offlineMaps_resumeFailed =>
      'Der Download konnte nicht dort fortgesetzt werden, wo er unterbrochen wurde';

  @override
  String get offlineMaps_unknownError => 'Unbekannter Fehler';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Die heruntergeladene Datei konnte nicht installiert werden';

  @override
  String get healthRule_radioNameTitle =>
      'Das Funkgerät hat noch seinen Standardnamen';

  @override
  String get healthRule_radioNameWhy =>
      'Ihr Funkgerät trägt noch seinen Standardnamen, eine Folge aus Buchstaben und Ziffern, sodass niemand erkennt, wer Sie sind.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'Das Funkgerät nutzt keine regionale Voreinstellung';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Die Einstellungen des Funkgeräts passen zu keiner regionalen Voreinstellung der App. Nutzt Ihr lokales Mesh eine Voreinstellung, hören Sie es womöglich nicht oder werden nicht gehört.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'Das Funkgerät ist noch auf seiner Werksfrequenz';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Außerhalb der EU, des Vereinigten Königreichs und der Schweiz wählen Sie die Voreinstellung Ihrer Region, damit Sie Ihr lokales Mesh hören und von ihm gehört werden. Passt dies schon zu Ihrem lokalen Mesh, tippen Sie auf „Nicht mehr anzeigen“.';

  @override
  String get healthRule_radioPositionTitle =>
      'Das Funkgerät hat keine Position';

  @override
  String get healthRule_radioGpsTitle => 'GPS ist aus';

  @override
  String get healthRule_radioGpsFix => 'GPS einschalten.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Automatisches Hinzufügen von Benutzern ist aus';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Personen, die Sie hören, werden nicht auf Ihrem Funkgerät gespeichert, und es kann Direktnachrichten nur von gespeicherten Kontakten lesen. Jemand Neues erreicht Sie erst, wenn Sie ihn hinzufügen.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Automatisches Hinzufügen von Benutzern einschalten.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Automatisches Hinzufügen von Repeatern ist an';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Jeder Repeater, den Sie hören, belegt einen Platz in der begrenzten Kontaktliste des Funkgeräts, sodass weniger Platz für Personen bleibt. Die App listet die gehörten Repeater trotzdem auf, sodass Sie einen hinzufügen können, wenn Sie ihn brauchen.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Automatisches Hinzufügen von Repeatern ausschalten.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Automatisches Hinzufügen von Raumservern ist an';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Jeder Raumserver, den Sie hören, belegt einen Platz in der begrenzten Kontaktliste des Funkgeräts, sodass weniger Platz für Personen bleibt. Die App listet die gehörten Raumserver trotzdem auf, sodass Sie die hinzufügen können, die Sie nutzen.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Automatisches Hinzufügen von Raumservern ausschalten.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Automatisches Hinzufügen von Sensoren ist an';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Jeder Sensor, den Sie hören, belegt einen Platz in der begrenzten Kontaktliste des Funkgeräts, sodass weniger Platz für Personen bleibt. Die App listet die gehörten Sensoren trotzdem auf, sodass Sie die hinzufügen können, die Sie nutzen.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Automatisches Hinzufügen von Sensoren ausschalten.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Das Überschreiben des ältesten Kontakts ist aus';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Ist die Kontaktliste voll, werden neue Kontakte nicht gespeichert. Diese Einstellung schafft Platz, indem sie den ältesten Kontakt ersetzt, der kein Favorit ist. Ein ersetzter Kontakt verschwindet aus Ihren Chats, sobald seine Nachrichten gelesen sind, und die Nachrichten bleiben erhalten. Eine Antwort fügt ihn wieder hinzu.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Das Überschreiben des ältesten Kontakts einschalten.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Dieses Funkgerät wiederholt den Funkverkehr anderer';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'Die Client-Wiederholung ist an. Ein mit dem Telefon verbundenes Funkgerät, das wiederholt, bringt zusätzliches Rauschen ins Mesh und leert seinen Akku schneller.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'Das Funkgerät nutzt 1-Byte-Repeater-Codes';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder kann aus 1-Byte-Codes nicht lernen, weil zu viele Repeater denselben Code haben, und funktioniert deshalb nicht richtig. Wechseln Sie zu 2-Byte-Codes. Repeater mit einer Firmware älter als 1.14 leiten diese nicht weiter.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Dieses Funkgerät auf 2-Byte-Repeater-Codes umstellen.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Die Firmware des Funkgeräts ist älter als $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Neuere Firmware behebt Fehler und bringt Funktionen, die diese App nutzen kann. Für das Update brauchen Sie einen Computer mit Chrome oder Edge.';

  @override
  String get healthRule_firmwareFlasher => 'Firmware-Flasher öffnen';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Dieses Funkgerät kann nicht weiterleiten, daher funktioniert der TRAX-Modus nicht';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'Im TRAX-Modus muss das Funkgerät für die Gruppe weiterleiten, und das braucht Firmware 1.13 oder neuer. Unterwegs gibt es kein Internet für ein Update, aktualisieren Sie es also vor der Tour.';

  @override
  String get healthRule_radioClockTitle =>
      'Die Uhr des Funkgeräts geht stark falsch';

  @override
  String get healthRule_radioClockWhy =>
      'Das Funkgerät versieht seine Ankündigungen mit seiner eigenen Uhrzeit, ebenso die Angabe, wann es jeden Kontakt zuletzt gehört hat. Geht die Uhr stark falsch, zeigen andere Funkgeräte für Sie womöglich eine falsche Zeit an und ignorieren unter Umständen Ihre Ankündigungen.';

  @override
  String get healthRule_radioClockFix =>
      'Die Uhr des Funkgeräts nach diesem Gerät stellen.';

  @override
  String get healthRule_radioClockAhead =>
      'Die Uhr des Funkgeräts geht gegenüber diesem Gerät vor. Die Firmware stellt eine Uhr nicht zurück, daher kann die App das nicht beheben.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'Die Kontakttabelle ist fast voll';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Ist die Kontaktliste des Funkgeräts voll, kann es niemanden Neues hinzufügen, außer es überschreibt den ältesten Kontakt, der kein Favorit ist.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'Der Speicher des Funkgeräts ist fast voll';

  @override
  String get healthRule_radioStorageFullWhy =>
      'Das Funkgerät speichert Kontakte und Einstellungen in einem kleinen Flash-Speicher. Ist er voll, kann das Speichern fehlschlagen.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'Der Akku des Funkgeräts ist schwach';

  @override
  String get healthRule_radioChannelsTitle =>
      'Kanalplätze müssen geprüft werden';

  @override
  String get healthRule_radioChannelsWhy =>
      'Zwei Plätze haben denselben Schlüssel, ein Platz mit Schlüssel hat keinen Namen, oder zwei Kanäle sehen auf Funk gleich aus. Die Einzelheiten stehen unten.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Eine andere App scheint dieses Funkgerät zu nutzen';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Nachrichten und Einstellungen können durcheinandergeraten. Schließen Sie die andere App. Diese Warnung bleibt, bis Sie neu verbinden.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Repeater in der Nähe wiederholen nur Nachrichten mit Region';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Die Repeater, die zuletzt auf Ihr Discover geantwortet haben, geben Nachrichten ohne Region wie Public nicht weiter. Legen Sie Ihre Kanäle in eine Region, die sie weitergeben: Einstellungen → Regionen zeigt sie.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'Die Region eines Kanals wird in der Nähe nicht weitergegeben';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Kein Repeater, der zuletzt auf Ihr Discover geantwortet hat, gibt diese Regionen weiter, daher kommen die Nachrichten dieser Kanäle nicht weiter als bis zu den Funkgeräten in Reichweite.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Downloads über mobile Daten erlaubt';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Nur über WLAN herunterladen.';

  @override
  String get healthRule_appMapThemeTitle => 'Kartenstil';

  @override
  String get healthRule_appMapThemeFix => 'Den hellen Kartenstil verwenden.';

  @override
  String get healthRule_appNotificationsOffTitle =>
      'Benachrichtigungen sind aus';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Sie erfahren nichts von neuen Nachrichten, solange die App nicht geöffnet ist.';

  @override
  String get healthRule_appNotificationsOffFix =>
      'Benachrichtigungen einschalten.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Dieses Gerät blockiert Benachrichtigungen';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Benachrichtigungen sind in MeshTrax an, aber dieses Gerät lässt nicht alle zu, daher erscheinen einige oder alle nicht.';

  @override
  String get healthRule_appSosDndTitle =>
      'SOS-Alarme kommen nicht durch „Bitte nicht stören“';

  @override
  String get healthRule_appSosDndWhy =>
      'Sendet jemand aus Ihrer Gruppe nachts ein SOS, während dieses Telefon auf „Bitte nicht stören“ steht, bleibt es stumm oder erscheint gar nicht und weckt Sie nicht. Erlauben Sie SOS-Alarmen, „Bitte nicht stören“ zu übergehen.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Die Weckerlautstärke ist aus oder leise';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Ein SOS-Alarm klingelt mit der Weckerlautstärke dieses Telefons, die auch sein Wecker nutzt, nicht mit der Klingelton- oder Medienlautstärke. Ist sie aus oder leise, weckt Sie ein SOS in der Nacht womöglich nicht.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Benachrichtigungen für Direktnachrichten sind aus';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Sie erfahren nicht, dass Ihnen jemand eine Direktnachricht geschickt hat, solange die App nicht geöffnet ist.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Benachrichtigungen für Direktnachrichten einschalten.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Benachrichtigungen für Kanalnachrichten sind aus';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Sie erfahren nichts von neuen Nachrichten in Ihren Kanälen, solange die App nicht geöffnet ist. Ist ein Kanal zu lebhaft, schalten Sie stattdessen diesen Kanal stumm.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Benachrichtigungen für Kanalnachrichten einschalten.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Benachrichtigungen für Erwähnungen sind aus';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Sie erfahren nicht, wenn jemand Sie erwähnt oder Ihnen antwortet. Sind sie an, erfahren Sie davon sogar in Kanälen, die Sie stummgeschaltet haben.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Benachrichtigungen für Erwähnungen einschalten.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Benachrichtigungen für Ankündigungen sind an';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Sie bekommen jedes Mal eine Benachrichtigung, wenn ein neues Funkgerät oder ein neuer Repeater gehört wird, und in einem belebten Mesh summiert sich das schnell.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Benachrichtigungen für Ankündigungen ausschalten.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Der Public-Kanal schickt Ihnen Benachrichtigungen';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Jeder im Mesh kann in Public schreiben, daher kann er Sie oft benachrichtigen. Schalten Sie ihn stumm und lassen Sie die Benachrichtigungen für Erwähnungen an: Sie erfahren trotzdem, wenn jemand mit Ihnen oder über Sie spricht.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Den Public-Kanal stummschalten.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Die Nachrichtenverfolgung ist aus';

  @override
  String get healthRule_appMessageTracingFix =>
      'Die Nachrichtenverfolgung einschalten.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Direktnachrichten bekommen zu wenige Versuche';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Mit weniger als 4 Versuchen bekommt eine Direktnachricht einen Versuch auf einer Route, bevor die App das ganze Mesh flutet. Mit 4 oder 5 kann sie zuerst einen zweiten Versuch auf einer Route bekommen, falls die App eine zum Versuchen hat, sodass mehr Nachrichten ohne Fluten ankommen. Falls nicht, flutet der zusätzliche Versuch.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Versuche für Direktnachrichten auf 4 setzen.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Wiederholungen für Kanalnachrichten';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Wiederholungen für Kanalnachrichten auf 1 setzen.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Ungehörten Kanalnachrichten mehr Versuche geben';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Hört Ihr Funkgerät keinen Repeater, der eine Kanalnachricht weitergibt, sendet MeshTrax sie höchstens einmal erneut. Ist „Sendungen bei Beobachtern prüfen“ an, fragt es zuerst den Beobachter-Server und sendet nie eine Nachricht erneut, die ein Beobachter gehört hat, sodass zusätzliche Versuche nur an Nachrichten gehen, die wirklich nicht hinausgekommen sind. „Beheben“ setzt die Kanalwiederholungen auf 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Wiederholungen für Kanalnachrichten auf 2 setzen.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Neue Chats werden nicht als Favoriten markiert';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Ist die Kontaktliste voll, kann das Funkgerät einen Kontakt überschreiben, der kein Favorit ist. Markieren Sie Personen beim Start eines Chats als Favoriten, bleiben sie auf dem Funkgerät.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Neue Chats automatisch als Favoriten markieren.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Chats öffnen bei der neuesten Nachricht';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Ein Chat mit ungelesenen Nachrichten öffnet bei der neuesten, sodass Sie die davor verpassen können. Mit dem Sprung zur ältesten ungelesenen Nachricht beginnen Sie bei der ersten, die Sie noch nicht gelesen haben.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Den Sprung zur ältesten ungelesenen Nachricht einschalten.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Alle Absender in Kanälen haben dieselbe Namensfarbe';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Bekommt jeder Absender seine eigene Farbe, sehen Sie in einem lebhaften Kanal leichter, wer was gesagt hat.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Farbige Absendernamen einschalten.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'Die Textformatierung ist aus';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Nachrichten zeigen die rohen Zeichen, etwa **fett**, statt der Formatierung, für die sie stehen.';

  @override
  String get healthRule_appTextFormattingFix =>
      'Die Textformatierung einschalten.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'Automatisches Verbinden mit dem letzten Funkgerät ist aus';

  @override
  String get healthRule_appAutoConnectFix =>
      'Automatisches Verbinden mit dem letzten Funkgerät einschalten.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Kontakte werden bei jeder Verbindung vollständig geladen';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Bei jeder Verbindung lädt die App Ihre ganze Kontaktliste herunter, was mit ein paar hundert Kontakten 25 Sekunden dauern kann. Der inkrementelle Kontaktabgleich fragt nur nach Änderungen, sodass das erneute Verbinden viel schneller geht.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Den inkrementellen Kontaktabgleich einschalten.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder ist aus';

  @override
  String get healthRule_appPathfinderWhy =>
      'Ihr Funkgerät merkt sich eine Route zu jedem Kontakt und flutet das ganze Mesh, wenn diese Route versagt. Pathfinder lernt Routen aus allem, was das Funkgerät hört, versucht zuerst seine besten und flutet nur als letzten Ausweg. Es braucht einige Stunden Zuhören, bevor es hilft, und bis es eine Route gelernt hat, werden Nachrichten an diesen Kontakt geflutet.';

  @override
  String get healthRule_appPathfinderFix => 'Pathfinder einschalten.';

  @override
  String get healthRule_appDebugLogTitle => 'Das App-Debug-Log ist an';

  @override
  String get healthRule_appDebugLogWhy =>
      'Das Debug-Log hält bis zu 20.000 Zeilen, im Speicher und in einer Datei. Schalten Sie es aus, außer Sie gehen gerade einem Problem nach.';

  @override
  String get healthRule_appDebugLogFix => 'Das Debug-Log ausschalten.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Ihr Telefon schickt MeshTrax womöglich in den Ruhezustand';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Dieses Telefon kann Apps im Hintergrund beenden, um Akku zu sparen, und trennt damit Ihr Funkgerät. Bei ausgeschaltetem Bildschirm kommen dann womöglich keine Nachrichten mehr an.';
}
