// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get tray_photo => 'Foto';

  @override
  String get photo_settingsTitle => 'Foto';

  @override
  String photo_enableHint(String size) {
    return 'Invia e guarda foto tramite la radio. Serve il modello per le foto ($size) su questo telefono.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Foto per $channel';
  }

  @override
  String get photo_squareIntro =>
      'Scegli una foto, poi il quadrato da inviare.';

  @override
  String get photo_takePhoto => 'Scatta una foto';

  @override
  String get photo_choosePhoto => 'Scegli una foto';

  @override
  String get photo_chooseAnother => 'Scegli un\'altra foto';

  @override
  String get photo_cropHint =>
      'Sposta e usa lo zoom finché ciò che conta non riempie il quadrato.';

  @override
  String get photo_preview => 'Anteprima';

  @override
  String get photo_changeCrop => 'Cambia ritaglio';

  @override
  String get photo_checkingAndCoding => 'Verifica e codifica della foto…';

  @override
  String get photo_modelMissing =>
      'Il modello per le foto non è su questo dispositivo. Attiva Foto in Impostazioni App, Messaggi, per scaricarlo.';

  @override
  String get photo_previewNoMemory =>
      'Memoria insufficiente qui per mostrare cosa vedranno gli altri. Puoi comunque inviarla.';

  @override
  String get photo_rebuildingPreview =>
      'Ricostruzione di ciò che vedranno gli altri… circa 20 secondi';

  @override
  String photo_prepareFailed(String error) {
    return 'Impossibile preparare la foto: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Questa foto non può essere inviata: il controllo di sicurezza l\'ha segnalata.';

  @override
  String get photo_tagTitle => 'Etichetta (facoltativa)';

  @override
  String get photo_blurFaces => 'Sfoca i volti';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count volti sfocati',
      one: '1 volto sfocato',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count volti coperti di grigio: sfocata, la foto non superava il controllo di sicurezza',
      one: '1 volto coperto di grigio: sfocata, la foto non superava il controllo di sicurezza',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Includi la posizione';

  @override
  String get photo_noPosition => 'La tua radio non ha una posizione';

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
    return '$position, con un margine di circa $distance';
  }

  @override
  String get photo_zeroHop => 'Zero salti';

  @override
  String get photo_subjectOnly => 'Solo il soggetto';

  @override
  String get photo_autoCrop => 'Ritaglio automatico';

  @override
  String get photo_tapWhatMatters =>
      'Tocca ciò che conta. Tocca altre cose per aggiungerle.';

  @override
  String get photo_outlining => 'Scontorno…';

  @override
  String get photo_clearTaps => 'Cancella';

  @override
  String get photo_nothingThere =>
      'Lì non c\'è niente da scontornare. Tocca il centro dell\'oggetto.';

  @override
  String get photo_zeroHopNearbyOnly =>
      'Questo canale è impostato su «Solo vicino»';

  @override
  String get photo_repairPacket => 'Pacchetto di riparazione';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pacchetti',
      one: '1 pacchetto',
    );
    return '$_temp0 · circa $sendTime di invio';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Sulle frequenze MeshCore, una radio invia una foto tramite ripetitori ogni $gap minuti. Potrai inviarne un\'altra tramite ripetitori tra $minutes min, oppure una a zero salti adesso.';
  }

  @override
  String get photo_send => 'Invia';

  @override
  String get photo_sending => 'Invio…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Pacchetto $sent di $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Pacchetto $sent di $total (riparazione)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Pacchetto $sent di $total, di nuovo';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Pacchetto $sent di $total: verifica con gli osservatori';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Pacchetto $sent di $total: in attesa di un ripetitore che senta questa radio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Prossima foto tramite ripetitori tra $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Sulle frequenze MeshCore, le foto condividono l\'etere con tutti: dopo una foto di $packets pacchetti tramite ripetitori, la successiva attende $gap minuti. Una foto a zero salti raggiunge solo le radio vicine a te, e può partire subito.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Le foto tramite ripetitori attendono dopo la tua ultima';

  @override
  String photo_getPhotosHint(String size) {
    return 'Per vederla, questo telefono ha bisogno del modello per le foto: $size.';
  }

  @override
  String get photo_photosOffHint =>
      'Le foto sono disattivate su questo telefono.';

  @override
  String get photo_getPhotos => 'Attiva le foto';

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
  String get photo_getPhotosTitle => 'Attivare le foto?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax scarica il modello per le foto, $size, per poter mostrare le foto che ricevi. Tieni aperto MeshTrax finché non ha finito; l\'avanzamento appare anche in Impostazioni App, Messaggi, Foto.';
  }

  @override
  String get photo_getPhotosWifi => 'Il download attende il Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got di $total pacchetti';
  }

  @override
  String photo_receivingLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost persi',
      one: '$lost perso',
    );
    return '$_temp0';
  }

  @override
  String get photo_askForRest => 'Chiedi il resto';

  @override
  String photo_askIn(String time) {
    return 'Chiedi tra $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacchetti richiesti',
      one: '1 pacchetto richiesto',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Richiesta…';

  @override
  String get photo_othersAsked => 'Qualcuno ha chiesto; in attesa';

  @override
  String get photo_askFailed => 'Impossibile chiedere il resto';

  @override
  String get photo_waitingToSend => 'In attesa di invio';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Inviata · i ripetitori hanno inoltrato $heard dei suoi $total pacchetti';
  }

  @override
  String get photo_stopSending => 'Interrompi l\'invio';

  @override
  String get photo_sendStopped => 'Invio interrotto';

  @override
  String photo_notSent(String error) {
    return 'Non inviata: $error';
  }

  @override
  String get photo_errorNotConnected => 'non connesso a una radio';

  @override
  String get photo_errorNoAnswer => 'la radio non ha risposto';

  @override
  String get photo_errorUnheard => 'nessun ripetitore ha sentito questa radio';

  @override
  String photo_errorRefused(int code) {
    return 'la radio ha rifiutato un pacchetto (errore $code)';
  }

  @override
  String get photo_confirmTitle => 'Invia foto';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Foto su $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'Qui la maggior parte delle persone non la vedrà: solo MeshTrax mostra le foto.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Questa foto richiede $airtime di trasmissione, quanto $messages messaggi di testo.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Ogni ripetitore che la inoltra la rimanda tutta, su una frequenza che condividono tutti intorno a te.';

  @override
  String get photo_openChannelBetter =>
      'Meglio: zero salti quando le persone sono vicine, o un canale privato con chi vuole le foto. Ritaglia stretto: un\'immagine più semplice sono meno pacchetti.';

  @override
  String get photo_dontShowAgain => 'Non mostrare più';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets pacchetti, $airtime di trasmissione: quanto $messages messaggi di testo.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Chiunque su $channel usi MeshTrax può vederla. Le altre app non mostrano le foto.';
  }

  @override
  String get photo_confirmFlood => 'Ogni ripetitore che la sente la rinvia.';

  @override
  String get photo_confirmZeroHop =>
      'Zero salti: la ricevono solo le radio a portata diretta.';

  @override
  String get photo_label => 'Ricostruita dall\'AI';

  @override
  String get photo_tapToView => 'Tocca per vedere';

  @override
  String get photo_enhance => 'Migliora 4×';

  @override
  String get photo_enhancing => 'Miglioramento…';

  @override
  String get photo_save => 'Salva';

  @override
  String get photo_saved => 'Salvata nelle tue foto';

  @override
  String get photo_saveFailed => 'Impossibile salvare la foto.';

  @override
  String get photo_details => 'Informazioni su questa foto';

  @override
  String photo_caption(int bytes) {
    return 'Ricostruita da un modello di AI a partire da $bytes byte. I dettagli fini sono generati, non inviati: cartelli e scritte non arrivano. Non documenta ciò che c\'era.';
  }

  @override
  String get photo_enlargedNote =>
      'Migliorata 4× su questo telefono: i dettagli fini potrebbero essere inventati.';

  @override
  String get photo_enlargeNoMemory =>
      'Memoria libera insufficiente per ingrandirla ora. Chiudi altre app, poi riprova.';

  @override
  String get photo_enlargeFlagged =>
      'L\'immagine ingrandita non ha superato il controllo di sicurezza, quindi non viene mostrata.';

  @override
  String get photo_enlargeFailed => 'Impossibile ingrandire la foto.';

  @override
  String get photo_enlargeAutomatically =>
      'Ingrandisci automaticamente le foto';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Disattivato: tocca una foto a schermo intero per ingrandirla 4×. Attivato: si ingrandisce appena si apre.';

  @override
  String get photo_liftWaits => 'Emergenza: nessuna attesa tra le foto';

  @override
  String get photo_liftWaitsHint =>
      'Per un\'ora, le tue foto passano tramite ripetitori senza l\'attesa dopo l\'ultima. Poi l\'attesa torna.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Attivato: ancora $minutes min, poi l\'attesa torna';
  }

  @override
  String get photo_liftWaitsTitle => 'Togliere l\'attesa tra le foto?';

  @override
  String get photo_liftWaitsBody =>
      'Sulle frequenze MeshCore, le foto condividono l\'etere con tutti, e l\'attesa tra una e l\'altra lo lascia libero per i messaggi. Toglila solo in caso di emergenza: per la prossima ora, le tue foto passano tramite ripetitori senza attendere. Poi l\'attesa torna.';

  @override
  String get photo_liftWaitsOn => 'Attiva';

  @override
  String get photo_rebuilding => 'Ricostruzione… circa 20 s';

  @override
  String get photo_hiddenFlagged =>
      'Immagine nascosta: segnalata come inappropriata';

  @override
  String get photo_hiddenReported => 'Foto nascosta: l\'hai segnalata';

  @override
  String get photo_noMemory =>
      'Al momento non c\'è memoria sufficiente per ricostruire questa foto. Chiudi altre app o riavvia MeshTrax, poi riprova.';

  @override
  String get photo_rebuildFailed =>
      'Non è stato possibile ricostruire questa foto.';

  @override
  String get photo_report => 'Segnala';

  @override
  String photo_block(String name) {
    return 'Blocca $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Hai bloccato $name';
  }

  @override
  String get photo_reportTitle => 'Segnala questa foto';

  @override
  String get photo_reportBody =>
      'La foto viene nascosta su questo telefono subito e per sempre, e l\'app invia una segnalazione allo sviluppatore di MeshTrax, ora o quando c\'è internet. Nient\'altro viene inviato dal tuo telefono.';

  @override
  String get photo_reportInclude => 'Includi la foto';

  @override
  String get photo_reportIncludeHint =>
      'Il suo codice, qualche centinaio di byte, da cui può essere ricostruita. Non l\'immagine stessa.';

  @override
  String get photo_reportReason => 'Qual è il problema? (facoltativo)';

  @override
  String get photo_reportedSent =>
      'Foto nascosta e segnalazione inviata. Grazie.';

  @override
  String get photo_reportedQueued =>
      'Foto nascosta. La segnalazione verrà inviata quando c\'è internet.';

  @override
  String photo_reportPending(String name) {
    return 'Segnalazione foto: $name';
  }

  @override
  String get photo_reportPendingHint => 'In attesa di internet per l\'invio';

  @override
  String get photo_reportStillWaiting =>
      'Ancora niente internet. Verrà inviata più tardi.';

  @override
  String get photo_autoRebuild =>
      'Ricostruisci automaticamente le foto ricevute';

  @override
  String get photo_autoRebuildHint =>
      'Disattivato: tocca una foto per ricostruirla. Attivato: ogni foto viene ricostruita appena arriva, mentre MeshTrax è aperto e il telefono ha memoria sufficiente.';

  @override
  String get photo_modelTitle => 'Modello per le foto';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done di $total';
  }

  @override
  String get photo_modelChecking => 'Verifica del download…';

  @override
  String get photo_modelRetrying => 'Nuovo tentativo…';

  @override
  String get photo_modelPaused => 'In pausa';

  @override
  String get photo_modelWaitingWifi =>
      'In attesa: i download attendono il Wi‑Fi';

  @override
  String get photo_modelWaiting => 'In attesa…';

  @override
  String photo_modelInstalled(String size) {
    return 'Su questo dispositivo ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Download non riuscito: $error';
  }

  @override
  String get photo_modelNoReason => 'nessun motivo indicato';

  @override
  String photo_modelNeeded(String size) {
    return 'Necessario per inviare e ricostruire le foto: $size';
  }

  @override
  String get photo_keepOpen =>
      'Tieni aperto MeshTrax finché il download non è finito. L\'avanzamento appare anche in Mappe offline.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licenze';
  }

  @override
  String get photo_cancelDownload => 'Annulla il download';

  @override
  String get photo_downloadModel => 'Scarica il modello per le foto';

  @override
  String get photo_tryAgain => 'Riprova';

  @override
  String get photo_deleteModel => 'Elimina il modello per le foto';

  @override
  String get photo_downloadLicences => 'Scarica i testi delle licenze';

  @override
  String get photo_deleteModelTitle => 'Eliminare il modello per le foto?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Non si potranno inviare né ricostruire foto finché non verrà scaricato di nuovo ($size).';
  }

  @override
  String get photo_keep => 'Mantieni';

  @override
  String photo_downloadName(int index, int count) {
    return 'Modello per le foto ($index di $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licenza del modello per le foto ($index di $count)';
  }

  @override
  String get photo_licencesTitle => 'Licenze del modello per le foto';

  @override
  String get photo_licencesIntro =>
      'Il modello che ricostruisce le foto si basa su SD-Turbo di Stability AI, con il codec di immagini AEIC e il decoder di AdcSR; il controllo di sicurezza usa un classificatore di immagini basato su SwiftFormer. Questi sono l\'avviso e le licenze che li accompagnano.';

  @override
  String get photo_licencesMissing =>
      'I testi delle licenze si scaricano con il modello per le foto.';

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
    return '📷 Foto $id incompleta: $got di $total pacchetti';
  }

  @override
  String get photo_incompleteTitle => 'Foto incompleta';

  @override
  String photo_unreadable(String id) {
    return '📷 Foto $id illeggibile';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Foto $id: serve un MeshTrax più recente';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Nodo $id';
  }

  @override
  String get photo_chatPhoto => '📷 Foto';

  @override
  String get photo_cameraDenied =>
      'MeshTrax non può usare la fotocamera. Puoi consentirlo nelle impostazioni del telefono.';

  @override
  String photo_pickFailed(String error) {
    return 'Nessuna foto: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Chat';

  @override
  String get chats_title => 'Chat';

  @override
  String get newChat_title => 'Seleziona contatto';

  @override
  String newChat_contactCount(int count) {
    return '$count contatti';
  }

  @override
  String get newChat_myContacts => 'I miei contatti';

  @override
  String get newChat_discovered => 'Scoperti';

  @override
  String get repeaters_title => 'Gestisci ripetitori';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ripetitori',
      one: '1 ripetitore',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ripetitori',
      one: '1 ripetitore',
    );
    return '$shown di $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Elimina ripetitori';

  @override
  String get repeaters_olderThan => 'Più vecchi di';

  @override
  String get repeaters_anyAge => 'Qualsiasi età';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours h ($days giorni)';
  }

  @override
  String get repeaters_favoritesKept => 'I preferiti vengono mantenuti.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ripetitori eliminati',
      one: '1 ripetitore eliminato',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Contatti';

  @override
  String get nav_channels => 'Canali';

  @override
  String get nav_map => 'Mappa';

  @override
  String get common_cancel => 'Annulla';

  @override
  String get common_syncing_device_info => 'Lettura info dispositivo...';

  @override
  String get common_syncing_contacts => 'Lettura contatti...';

  @override
  String get common_syncing_channels => 'Lettura canali...';

  @override
  String get common_syncing_messages => 'Lettura messaggi...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'SPERIMENTALE';

  @override
  String get common_connect => 'Connetti';

  @override
  String get common_unknownDevice => 'Dispositivo sconosciuto';

  @override
  String get common_save => 'Salva';

  @override
  String get common_delete => 'Elimina';

  @override
  String get common_deleteAll => 'Elimina tutto';

  @override
  String get common_close => 'Chiudi';

  @override
  String get common_edit => 'Modifica';

  @override
  String get common_add => 'Aggiungi';

  @override
  String get common_settings => 'Impostazioni';

  @override
  String get common_disconnect => 'Disconnetti';

  @override
  String get common_connected => 'Connesso';

  @override
  String get common_disconnected => 'Disconnesso';

  @override
  String get common_connectionLost => 'Connessione persa. Riconnessione...';

  @override
  String get common_reconnecting => 'Riconnessione...';

  @override
  String get common_create => 'Crea';

  @override
  String get common_continue => 'Continua';

  @override
  String get common_share => 'Condividi';

  @override
  String get common_copy => 'Copia';

  @override
  String get common_retry => 'Riprova';

  @override
  String get common_hide => 'Nascondi';

  @override
  String get common_remove => 'Elimina';

  @override
  String get common_enable => 'Abilita';

  @override
  String get common_disable => 'Disattivare';

  @override
  String get common_reboot => 'Riavvia';

  @override
  String get common_loading => 'Caricamento...';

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
  String get tcpScreenTitle => 'Stabilire una connessione tramite TCP';

  @override
  String get tcpHostLabel => 'Indirizzo IP';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Porta';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Inserisci l\'endpoint e connettiti.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Connessione a $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'È necessario fornire un indirizzo IP.';

  @override
  String get tcpErrorPortInvalid =>
      'La dimensione della porta deve essere compresa tra 1 e 65535.';

  @override
  String get tcpErrorUnsupported =>
      'Il protocollo TCP non è supportato su questa piattaforma.';

  @override
  String get tcpErrorTimedOut => 'La connessione TCP è scaduta.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Impossibile stabilire la connessione TCP: $error';
  }

  @override
  String get usbScreenTitle => 'Connessione tramite USB';

  @override
  String get usbScreenSubtitle =>
      'Seleziona il dispositivo seriale rilevato e connettilo direttamente al tuo nodo MeshCore.';

  @override
  String get usbScreenStatus => 'Seleziona un dispositivo USB';

  @override
  String get usbScreenNote =>
      'La comunicazione seriale USB è attiva sui dispositivi Android supportati e sulle piattaforme desktop.';

  @override
  String get usbScreenEmptyState =>
      'Nessun dispositivo USB rilevato. Collegare uno e aggiornare.';

  @override
  String get usbErrorPermissionDenied =>
      'È stato negato l\'accesso tramite USB.';

  @override
  String get usbErrorDeviceMissing =>
      'Il dispositivo USB selezionato non è più disponibile.';

  @override
  String get usbErrorInvalidPort => 'Seleziona un dispositivo USB valido.';

  @override
  String get usbErrorBusy =>
      'Un\'altra richiesta di connessione tramite USB è già in corso.';

  @override
  String get usbErrorNotConnected => 'Non è collegato alcun dispositivo USB.';

  @override
  String get usbErrorOpenFailed =>
      'Impossibile aprire il dispositivo USB selezionato.';

  @override
  String get usbErrorConnectFailed =>
      'Impossibile connettersi al dispositivo USB selezionato.';

  @override
  String get usbErrorUnsupported =>
      'La comunicazione seriale tramite USB non è supportata su questa piattaforma.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'In questa versione manca la libreria seriale USB, quindi i dispositivi USB non possono essere aperti. Reinstalla MeshTrax o segnala questa versione come difettosa.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Questo browser non supporta Web Serial. Usa Chrome o Edge su HTTPS (o localhost).';

  @override
  String get usbErrorAlreadyActive => 'La connessione USB è già attiva.';

  @override
  String get usbErrorNoDeviceSelected =>
      'Non è stato selezionato alcun dispositivo USB.';

  @override
  String get usbErrorPortClosed => 'La connessione USB non è attiva.';

  @override
  String get usbErrorConnectTimedOut =>
      'La connessione è scaduta. Assicurarsi che il dispositivo abbia il firmware USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Dispositivo seriale USB';

  @override
  String get usbStatus_notConnected => 'Seleziona un dispositivo USB';

  @override
  String get usbStatus_connecting => 'Connessione al dispositivo USB...';

  @override
  String get usbStatus_searching => 'Ricerca di dispositivi USB...';

  @override
  String usbConnectionFailed(String error) {
    return 'Errore nella connessione USB: $error';
  }

  @override
  String get scanner_scanning => 'Scansione in corso per i dispositivi...';

  @override
  String get scanner_connecting => 'Connessione...';

  @override
  String get scanner_disconnecting => 'Disconnessione...';

  @override
  String get scanner_notConnected => 'Non connesso';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Connesso a $deviceName';
  }

  @override
  String get scanner_showAllDevices => 'Mostra tutti i dispositivi Bluetooth';

  @override
  String get scanner_showMeshCoreOnly => 'Mostra solo radio MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'La radio non risponde. Potrebbe essere necessario associarla: apri le impostazioni Bluetooth, aggiungi la radio e inserisci il suo PIN, poi riprova.';

  @override
  String get scanner_pairingFailed =>
      'L\'associazione Bluetooth è stata annullata o non è riuscita. Assicurati che nient\'altro (come il tuo telefono) sia connesso alla radio, poi riprova e inserisci il suo PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Connessione fallita: $error';
  }

  @override
  String get scanner_stop => 'Interrompere';

  @override
  String get scanner_scan => 'Scansiona';

  @override
  String get scanner_scanFromImage => 'Scansiona da immagine';

  @override
  String get scanner_noQrFoundInImage =>
      'Nessun codice QR valido trovato nell\'immagine';

  @override
  String get scanner_bluetoothOff => 'Il Bluetooth è disattivato.';

  @override
  String get scanner_bluetoothOffMessage =>
      'Si prega di attivare il Bluetooth per effettuare la scansione dei dispositivi.';

  @override
  String get scanner_chromeRequired => 'Browser Chrome richiesto';

  @override
  String get scanner_chromeRequiredMessage =>
      'Questa applicazione web richiede Google Chrome o un browser basato su Chromium per il supporto Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Abilita il Bluetooth';

  @override
  String get device_quickSwitch => 'Passa velocemente';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Controllo di stato';

  @override
  String get healthCheck_subtitle =>
      'Controlla le impostazioni dell\'app e della radio';

  @override
  String get healthCheck_running => 'Controllo delle impostazioni…';

  @override
  String get healthCheck_waitingForSync =>
      'La radio si sta ancora sincronizzando. Il controllo inizierà al termine.';

  @override
  String get healthCheck_noRadio =>
      'Nessuna radio collegata, quindi le sue impostazioni non sono state controllate.';

  @override
  String get healthCheck_partial =>
      'Non è stato possibile leggere alcune impostazioni della radio, quindi questi risultati potrebbero non essere aggiornati. Ricontrolla tra poco.';

  @override
  String get healthCheck_allClear => 'Sembra tutto a posto.';

  @override
  String get healthCheck_problems => 'Problemi';

  @override
  String get healthCheck_suggestions => 'Suggerimenti';

  @override
  String get healthCheck_tips => 'Consigli';

  @override
  String healthCheck_passed(int count) {
    return 'Controlli superati: $count';
  }

  @override
  String get healthCheck_runAgain => 'Controlla di nuovo';

  @override
  String get healthCheck_fix => 'Correggi';

  @override
  String get healthCheck_fixFailed =>
      'La modifica non è andata a buon fine. Controlla il collegamento con la radio e riprova.';

  @override
  String get healthCheck_openFailed =>
      'Impossibile aprire quella pagina di impostazioni. Modificalo nelle impostazioni del dispositivo.';

  @override
  String get healthCheck_hide => 'Non mostrare più';

  @override
  String healthCheck_showHidden(int count) {
    return 'Mostra avvisi nascosti: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Correggi tutto ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Applicare queste modifiche?';

  @override
  String get healthCheck_promptTitle => 'Eseguire un controllo di stato?';

  @override
  String get healthCheck_promptBody =>
      'Scopri cosa potrebbe funzionare meglio nelle impostazioni dell\'app e della radio, anche per ricevere meno notifiche.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Scopri cosa potrebbe funzionare meglio nelle impostazioni dell\'app e della radio.';

  @override
  String get healthCheck_promptRun => 'Esegui controllo';

  @override
  String get healthCheck_promptLater => 'Non ora';

  @override
  String get settings_title => 'Impostazioni';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'La modalità TRAX è attiva';

  @override
  String get trax_isOff => 'La modalità TRAX è disattivata';

  @override
  String get trax_intro =>
      'Porta la tua radio sulla frequenza del gruppo. La mesh abituale non ti sente finché non esci.';

  @override
  String get trax_now => 'Ora';

  @override
  String get trax_inTrax => 'In modalità TRAX';

  @override
  String get trax_repeatOn => '«Ripetizione \"fuori dalla rete\"» attiva';

  @override
  String get trax_savedNote => '«Esci da TRAX» ripristina le tue impostazioni.';

  @override
  String trax_until(String time) {
    return 'Fino a $time';
  }

  @override
  String get trax_noEnd =>
      'Imposta la fine dell\'uscita nelle impostazioni TRAX.';

  @override
  String get trax_tellsNot => 'Non avvisa il gruppo.';

  @override
  String get trax_noChannel =>
      'Scegli un canale dell\'uscita nelle impostazioni TRAX, oppure disattiva «Avvisa il gruppo».';

  @override
  String get trax_trailhead =>
      'Passa al punto di partenza, quando la radio ha una posizione GPS.';

  @override
  String get trax_settings => 'Impostazioni TRAX';

  @override
  String get trax_switch => 'Passa a TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sentiti su TRAX ($count): $names',
      zero: 'Ancora nessuno sentito su TRAX',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Controlla di nuovo';

  @override
  String get trax_noSaved =>
      'Nessuna impostazione salvata su questo telefono: «Esci da TRAX» chiede a quale preimpostazione tornare.';

  @override
  String get trax_leave => 'Esci da TRAX';

  @override
  String get trax_unsupported =>
      'Il firmware di questa radio non può ritrasmettere per gli altri. Aggiornalo per usare la modalità TRAX.';

  @override
  String get trax_stepTelling => 'Avviso al gruppo…';

  @override
  String get trax_stepSwitching => 'Passaggio in corso…';

  @override
  String get trax_stepChecking => 'Invio del controllo del gruppo…';

  @override
  String get trax_stepLeaving => 'Uscita in corso…';

  @override
  String get trax_errorBusy =>
      'La radio è ancora occupata. Riprova tra un momento.';

  @override
  String get trax_errorRefused =>
      'La radio non ha accettato le impostazioni. Non è cambiato nulla.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Questa radio non può ritrasmettere su $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Messaggio TRAX non confermato. Avvisa il gruppo in un altro modo.';

  @override
  String get trax_preset => 'Preimpostazione';

  @override
  String get trax_presetMesh => 'Quella della mesh';

  @override
  String get trax_presetLongRange => 'Lungo raggio';

  @override
  String get trax_presetLongRangeHint =>
      'Arriva un po\' più lontano; i messaggi impiegano ~3× tanto.';

  @override
  String get trax_tripChannel => 'Canale dell\'uscita';

  @override
  String get trax_tripChannelHint => 'Solo canali privati';

  @override
  String get trax_none => 'Nessuno';

  @override
  String get trax_tripEnds => 'Fine dell\'uscita';

  @override
  String get trax_notSet => 'Non impostata';

  @override
  String get trax_tellGroup => 'Avvisa il gruppo';

  @override
  String get trax_tellGroupHint =>
      'Pubblica nel canale dell\'uscita; gli altri seguono con un tocco.';

  @override
  String get trax_keepTrack => 'Conserva la mia traccia';

  @override
  String get trax_keepTrackHint =>
      'Quanto indietro arriva la tua linea, per te e per il gruppo. Le parti più vecchie vengono eliminate su ogni telefono.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours ore';
  }

  @override
  String get trax_keepTrackWeek => '1 settimana';

  @override
  String get trax_icon => 'La tua icona';

  @override
  String get trax_iconHint => 'Come ti vede il gruppo sulla mappa.';

  @override
  String get trax_iconHike => 'Escursione';

  @override
  String get trax_iconVehicle => 'Veicolo';

  @override
  String get trax_iconBoat => 'Barca';

  @override
  String get trax_iconMotorcycle => 'Moto';

  @override
  String get trax_iconBicycle => 'Bicicletta';

  @override
  String get trax_iconAircraft => 'Aereo';

  @override
  String get trax_iconCamp => 'Accampamento';

  @override
  String trax_followBody(String name, String time) {
    return '$name è passato alla modalità TRAX fino a $time. Passi anche tu?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Porta la tua radio su $settings. La mesh abituale non ti sente finché non esci.';
  }

  @override
  String get trax_switchToo => 'Passa anche tu';

  @override
  String get trax_notNow => 'Non ora';

  @override
  String trax_leaveBody(String name) {
    return '$name esce dalla modalità TRAX. Esci anche tu?';
  }

  @override
  String get trax_leaveToo => 'Esci anche tu';

  @override
  String get trax_stillOn => 'Ancora in modalità TRAX. Uscire?';

  @override
  String get trax_pickPreset => 'Tornare a quale preimpostazione?';

  @override
  String get trax_pickPresetHint =>
      'Questo telefono non ha impostazioni salvate per questa radio: l\'ha cambiata un altro telefono.';

  @override
  String trax_cardOn(String name) {
    return '$name è passato alla modalità TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name esce dalla modalità TRAX';
  }

  @override
  String get trax_cardYouOn => 'Sei passato alla modalità TRAX';

  @override
  String get trax_cardYouOff => 'Sei uscito dalla modalità TRAX';

  @override
  String get trax_youreOn => 'Sei su TRAX';

  @override
  String get trax_ended => 'Terminata';

  @override
  String get trax_notificationText =>
      'La mesh abituale non ti sente. Apri MeshTrax per uscire.';

  @override
  String get trax_endedTitle => 'La tua uscita è terminata';

  @override
  String get trax_endedText =>
      'Ancora in modalità TRAX: la mesh abituale non ti sente.';

  @override
  String get trip_members => 'Membri dell\'uscita';

  @override
  String get trip_pickChannel =>
      'Scegli un canale dell\'uscita: chi ci scrive è un membro.';

  @override
  String get trip_noPosts =>
      'Nessuno ha ancora scritto nel canale dell\'uscita.';

  @override
  String get trip_notContact => 'Non è un contatto su questa radio';

  @override
  String get trip_canAsk => 'Può interrogare la tua radio';

  @override
  String get trip_addMember => 'Aggiungi un membro';

  @override
  String get trip_askMyRadio => 'I membri possono interrogare la mia radio';

  @override
  String get trip_askMyRadioHint =>
      'Dov\'è, e la sua batteria. Accende il GPS. Finisce quando esci da TRAX dopo l\'uscita.';

  @override
  String trip_shareOff(String setting) {
    return '$setting è disattivato: i membri non possono interrogare.';
  }

  @override
  String get trip_advertsHint =>
      'In modalità TRAX. Chiunque sia a portata può leggerla.';

  @override
  String get trip_sosTitle => 'Far suonare un SOS anche con Non disturbare?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on su $total su TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: non ancora sentito';
  }

  @override
  String trip_asking(String name) {
    return '$name: interrogo la sua radio…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: nessuna risposta';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'La tua posizione va all\'uscita ogni $minutes min.';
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
      'Il firmware di questa radio non può inviare la tua posizione all\'uscita. Aggiornalo.';

  @override
  String get trax_locationsNoChannel =>
      'Scegli un canale dell\'uscita nelle impostazioni TRAX per condividere le posizioni.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: ancora nessuna posizione';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Aggiorna MeshTrax per vedere $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Aggiorna MeshTrax per vedere qualcuno di questa uscita';

  @override
  String get trax_mayBeOld => 'potrebbe essere vecchia';

  @override
  String get trax_askTrack => 'Chiedi la traccia';

  @override
  String trax_trackAsked(String time) {
    return 'Traccia chiesta alle $time';
  }

  @override
  String get trax_group => 'Gruppo TRAX';

  @override
  String get trax_tripChannelLocation =>
      'In modalità TRAX la tua posizione va su questo canale.';

  @override
  String get map_lastHeard => 'Ultimo ascolto';

  @override
  String get map_fromYou => 'Da te';

  @override
  String get map_heading => 'Direzione';

  @override
  String get map_speed => 'Velocità';

  @override
  String get map_notMoving => 'Fermo';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'dalle $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Fermo da $minutes min';
  }

  @override
  String get map_elevation => 'Altitudine';

  @override
  String get map_radioBattery => 'Batteria della radio';

  @override
  String get settings_deviceInfo => 'Informazioni Dispositivo';

  @override
  String get settings_appSettings => 'Impostazioni App';

  @override
  String get settings_appSettingsSubtitle =>
      'Notifiche, messaggi e preferenze della mappa';

  @override
  String get settings_nodeSettings => 'Impostazioni Nodo';

  @override
  String get settings_nodeName => 'Nome Nodo';

  @override
  String get settings_nodeNameNotSet => 'Non impostato';

  @override
  String get settings_nodeNameHint => 'Inserisci nome nodo';

  @override
  String get settings_nodeNameUpdated => 'Nome aggiornato';

  @override
  String get blePin_title => 'PIN Bluetooth';

  @override
  String get blePin_default => 'Predefinito della radio';

  @override
  String get blePin_defaultSubtitle =>
      'Casuale sul suo schermo, o 123456 se non ne ha uno';

  @override
  String get blePin_fixed => 'PIN fisso';

  @override
  String get blePin_hint => '6 cifre';

  @override
  String get blePin_noLeadingZero => 'Non può iniziare con 0';

  @override
  String get blePin_rebootNote => 'La radio lo usa dopo un riavvio.';

  @override
  String get blePin_saved => 'PIN salvato. La radio lo usa dopo un riavvio.';

  @override
  String get blePin_failed => 'Impossibile salvare il PIN';

  @override
  String get bleName_title => 'Nome Bluetooth';

  @override
  String get bleName_label => 'Nome';

  @override
  String get bleName_help =>
      'Il nome che questa radio mostra quando la cerchi via Bluetooth. Lascialo vuoto per usare il nome originale della radio. La radio lo usa dopo un riavvio. Una radio con un nome personalizzato compare nella scansione solo con il pulsante del filtro attivo.';

  @override
  String get bleName_badChars => 'Un nome non può contenere [ ] \\ : , ? o *';

  @override
  String get bleName_tooLong => 'Questo nome è troppo lungo';

  @override
  String get bleName_saved => 'Nome salvato. La radio lo usa dopo un riavvio.';

  @override
  String get bleName_failed => 'La radio non ha accettato il nome';

  @override
  String get buzzer_title => 'Cicalino';

  @override
  String get buzzer_subtitle =>
      'La radio emette un bip per un messaggio finché nessuna app è collegata';

  @override
  String get buzzer_failed => 'La radio non ha cambiato il cicalino';

  @override
  String get settings_radioSettings => 'Impostazioni Radio';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frequenza, potenza, fattore di dispersione';

  @override
  String get settings_traxSettingsSubtitle =>
      'Preimpostazione fuori rete, canale e fine dell\'uscita';

  @override
  String get settings_radioSettingsUpdated => 'Impostazioni radio aggiornate';

  @override
  String get settings_location => 'Posizione';

  @override
  String get settings_locationSubtitle => 'coordinate GPS';

  @override
  String get settings_locationUpdated => 'Posizione aggiornata';

  @override
  String get settings_locationBothRequired =>
      'Inserire sia la latitudine che la longitudine.';

  @override
  String get settings_locationInvalid => 'Latitudine o longitudine non valida.';

  @override
  String get settings_locationGPSEnable => 'Abilita GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Abilita l\'aggiornamento automatico della posizione tramite GPS.';

  @override
  String get settings_latitude => 'Latitudine';

  @override
  String get settings_longitude => 'Longitudine';

  @override
  String get settings_contactSettings => 'Impostazioni di contatto';

  @override
  String get settings_contactSettingsSubtitle =>
      'Impostazioni per l\'aggiunta dei contatti';

  @override
  String get settings_privacyMode => 'Modalità Privacy';

  @override
  String get settings_privacyModeSubtitle =>
      'Nascondere nome/luogo negli annunci';

  @override
  String get settings_privacyModeToggle =>
      'Attiva la modalità privacy per nascondere il tuo nome e la tua posizione negli annunci.';

  @override
  String get settings_privacyModeEnabled => 'Modalità privacy abilitata';

  @override
  String get settings_privacyModeDisabled => 'Modalità privacy disabilitata';

  @override
  String get settings_privacy => 'Impostazioni sulla privacy';

  @override
  String get settings_privacySubtitle =>
      'Controlla le informazioni che vengono condivise.';

  @override
  String get settings_privacySettingsDescription =>
      'Scegli le informazioni che il tuo dispositivo condivide con gli altri.';

  @override
  String get settings_denyAll => 'Negare tutto';

  @override
  String get settings_allowByContact => 'Consenti in base ai flag di contatto';

  @override
  String get settings_allowAll => 'Consenti tutto';

  @override
  String get settings_telemetryBaseMode => 'Modalità di base di telemetria';

  @override
  String get settings_telemetryLocationMode =>
      'Modalità di posizionamento telemetrico';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Modalità di ambiente di telemetria';

  @override
  String get settings_advertLocation => 'Posizione dell\'annuncio';

  @override
  String get settings_advertLocationSubtitle =>
      'Includi la posizione nell\'annuncio';

  @override
  String get settings_telemetryModeUpdated => 'Modalità telemetria aggiornata';

  @override
  String get settings_actions => 'Azioni';

  @override
  String get settings_sendAdvertisement => 'Invia Annuncio';

  @override
  String get settings_sendAdvertisementSubtitle => 'Presenza trasmessa ora';

  @override
  String get settings_advertisementSent => 'Annuncio inviato';

  @override
  String get settings_syncTime => 'Tempo di sincronizzazione';

  @override
  String get settings_syncTimeSubtitle =>
      'Imposta l\'orologio del dispositivo sull\'ora del telefono';

  @override
  String get settings_timeSynchronized => 'Sincronizzato nel tempo';

  @override
  String get settings_refreshContacts => 'Aggiorna Contatti';

  @override
  String get settings_refreshContactsSubtitle =>
      'Ricaricare l\'elenco dei contatti dal dispositivo';

  @override
  String get settings_rebootDevice => 'Riavvia Dispositivo';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Riavviare il dispositivo MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Sei sicuro di voler riavviare il dispositivo? Sarai disconnesso.';

  @override
  String get settings_debug => 'Risoluzione dei problemi';

  @override
  String get settings_bleDebugLog => 'Log di Debug BLE';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Comandi, risposte e dati grezzi BLE';

  @override
  String get settings_appDebugLog => 'Log di Debug dell\'App';

  @override
  String get settings_appDebugLogSubtitle =>
      'Messaggi di debug dell\'applicazione';

  @override
  String get settings_exportDatabase => 'Esporta database dei messaggi';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Una copia di tutte le chat e i contatti, per il debug. Tienila privata.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Database salvato in: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Esportazione non riuscita: $error';
  }

  @override
  String get settings_about => 'Informazioni';

  @override
  String get remoteBench_pill => 'Remote bench';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'Progetto Open Source MeshCore 2024';

  @override
  String get settings_aboutDescription =>
      'Un client Flutter open-source per i dispositivi di rete mesh LoRa Core di MeshCore.';

  @override
  String get settings_reportBug => 'Segnala un bug';

  @override
  String get settings_reportBugSubtitle =>
      'Apre una segnalazione di bug su GitHub';

  @override
  String get settings_infoName => 'Nome';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Stato';

  @override
  String get settings_infoBattery => 'Batteria';

  @override
  String get settings_infoPublicKey => 'Chiave Pubblica';

  @override
  String get settings_infoContactsCount => 'Numero contatti';

  @override
  String get settings_infoChannelCount => 'Numero Canale';

  @override
  String get settings_presets => 'Preset';

  @override
  String get settings_presetSaveAs => 'Salva come preset';

  @override
  String get settings_presetName => 'Nome';

  @override
  String get settings_presetNameTaken => 'Esiste già un preset con questo nome';

  @override
  String get settings_presetDelete => 'Elimina preset';

  @override
  String get settings_frequency => 'Frequenza (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2500,0';

  @override
  String get settings_frequencyInvalid => 'Frequenza non valida (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Larghezza di banda';

  @override
  String get settings_spreadingFactor => 'Fattore di Spettro';

  @override
  String get settings_codingRate => 'Tasso di Codifica';

  @override
  String get settings_txPower => 'TX Potenza (dBm)';

  @override
  String get settings_txPowerInvalid => 'Potere TX non valido';

  @override
  String get settings_clientRepeat => 'Ripetizione \"fuori dalla rete\"';

  @override
  String get settings_clientRepeatSubtitle =>
      'Permetti a questo dispositivo di ripetere i pacchetti di rete per gli altri.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Per la comunicazione fuori rete, è necessario utilizzare frequenze di 433, 869 o 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Errore: $message';
  }

  @override
  String get appSettings_title => 'Impostazioni App';

  @override
  String get appSettings_appearance => 'Aspetto';

  @override
  String get appSettings_theme => 'Tema';

  @override
  String get appSettings_themeSystem => 'Impostazione predefinita del sistema';

  @override
  String get appSettings_themeLight => 'Luce';

  @override
  String get appSettings_themeDark => 'Scuro';

  @override
  String get appSettings_language => 'Lingua';

  @override
  String get appSettings_languageSystem => 'Predefinito di sistema';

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
  String get appSettings_languageRu => 'Russo';

  @override
  String get appSettings_languageUk => 'Ucraino';

  @override
  String get appSettings_enableMessageTracing =>
      'Abilita tracciamento messaggi';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Mostra metadati dettagliati su instradamento e tempi per i messaggi';

  @override
  String get appSettings_senderNameColors => 'Nomi mittente colorati';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Dà a ogni mittente del canale un colore del nome tutto suo. Se disattivato, tutti usano il colore del tema.';

  @override
  String get appSettings_mutedCount =>
      'Conteggio non letti nelle chat silenziate';

  @override
  String get colorName_red => 'Rosso';

  @override
  String get colorName_grey => 'Grigio';

  @override
  String get colorName_blue => 'Blu';

  @override
  String get colorName_teal => 'Verde acqua';

  @override
  String get colorName_green => 'Verde';

  @override
  String get colorName_amber => 'Ambra';

  @override
  String get colorName_orange => 'Arancione';

  @override
  String get colorName_pink => 'Rosa';

  @override
  String get colorName_purple => 'Viola';

  @override
  String get colorName_indigo => 'Indaco';

  @override
  String get colorName_brown => 'Marrone';

  @override
  String get appSettings_showTextFormatting => 'Mostra formattazione del testo';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown nei messaggi: **grassetto**, *corsivo*, ||testo nascosto||, titoli, elenchi e link. Le altre app MeshCore mostrano i caratteri grezzi.';

  @override
  String get appSettings_notifications => 'Notifiche';

  @override
  String get appSettings_enableNotifications => 'Abilita Notifiche';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Ricevi notifiche per messaggi e annunci';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Permesso di notifica negato';

  @override
  String get appSettings_notificationsEnabled => 'Notifiche abilitate';

  @override
  String get appSettings_notificationsDisabled => 'Notifiche disattivate';

  @override
  String get appSettings_messageNotifications => 'Notifiche Messaggi';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Mostra notifica all\'arrivo di nuovi messaggi';

  @override
  String get appSettings_channelMessageNotifications =>
      'Notifiche Messaggi Canale';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Mostra notifica all\'arrivo di messaggi nel canale';

  @override
  String get appSettings_advertisementNotifications =>
      'Notifiche Pubblicitarie';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Mostra notifica quando vengono scoperti nuovi nodi';

  @override
  String get appSettings_messaging => 'Messaggi';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Tentativi massimi messaggi diretti';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Tentativi di invio prima che un messaggio diretto o un post in una stanza venga segnato come non riuscito. I percorsi noti ricevono i primi tentativi; il resto va in inondazione.';

  @override
  String get appSettings_messageWaitLimit => 'Attendi un ripetitore';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Quanto un messaggio diretto attende un ripetitore che senta la tua radio prima di fallire.';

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
      'Tentativi massimi messaggi canale';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Riproverà fino a questo numero di volte finché non sente almeno una ripetizione';

  @override
  String get appSettings_heardCheck => 'Verifica gli invii con gli osservatori';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Prima di reinviare un messaggio di canale, chiedi a un server di osservatori se è stato sentito';

  @override
  String get appSettings_heardServer => 'Server degli osservatori';

  @override
  String get appSettings_heardServerNotSet => 'Non impostato';

  @override
  String get appSettings_heardServerAbout =>
      'Gli osservatori sono radio che riferiscono a un server ciò che sentono. MeshTrax invia a quel server un\'impronta di ogni messaggio di canale che invii, mai il testo. Il server vede il tuo indirizzo internet e quando hai inviato.';

  @override
  String get appSettings_heardServerOther => 'Altro indirizzo';

  @override
  String get appSettings_heardServerAddress => 'Indirizzo del server';

  @override
  String get appSettings_heardServerChecking => 'Verifica del server…';

  @override
  String get appSettings_heardServerNoAnswer =>
      'Nessuna risposta da questo indirizzo';

  @override
  String get appSettings_heardServerSaveAnyway => 'Salva comunque';

  @override
  String get appSettings_heardServerAnswered => 'Il server ha risposto';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Server degli osservatori cambiato';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'Il server degli osservatori della California del Nord si è spostato su $server. MeshTrax ora controlla lì i tuoi invii. Non cambia nient\'altro.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sentito da $count osservatori',
      one: 'Sentito da 1 osservatore',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'diretto';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tramite $count ripetitori',
      one: 'tramite 1 ripetitore',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Batteria';

  @override
  String get appSettings_batteryChemistry => 'Chimica della batteria';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Impostazione per dispositivo ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Connetti a un dispositivo per scegliere';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6-3,65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_mapDisplay => 'Visualizzazione Mappa';

  @override
  String get appSettings_showRepeaters => 'Mostra Ripetitori';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Mostra i nodi ripetitori sulla mappa';

  @override
  String get appSettings_showChatNodes => 'Mostra Nodi Chat';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Mostra i nodi di chat sulla mappa';

  @override
  String get appSettings_showOtherNodes => 'Mostra altri nodi';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Mostra altri tipi di nodo sulla mappa';

  @override
  String get appSettings_timeFilter => 'Filtro Temporale';

  @override
  String get appSettings_timeFilterShowAll => 'Mostra tutti i nodi';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Mostra i nodi delle ultime $hours ore';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filtro Tempo Mappa';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Mostra i nodi scoperti all\'interno di:';

  @override
  String get appSettings_allTime => 'Tutto il tempo';

  @override
  String get appSettings_lastHour => 'Ultima ora';

  @override
  String get appSettings_last6Hours => 'Ultimi 6 ore';

  @override
  String get appSettings_last24Hours => 'Ultime 24 ore';

  @override
  String get appSettings_lastWeek => 'La settimana scorsa';

  @override
  String get appSettings_unitsTitle => 'Unità';

  @override
  String get appSettings_unitsMetric => 'Metrico (m/km)';

  @override
  String get appSettings_unitsImperial => 'Imperiale (ft / mi)';

  @override
  String get appSettings_debugCard => 'Risoluzione dei problemi';

  @override
  String get appSettings_appDebugLogging => 'Registrazione Debug App';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Messaggi di debug dell\'app Log per la risoluzione dei problemi';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Logging di debug dell\'app abilitato';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Logging del debug dell\'app disabilitato';

  @override
  String get appSettings_incrementalContactSync =>
      'Sincronizzazione incrementale dei contatti';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Alla riconnessione, chiedi alla radio solo i contatti cambiati dall\'ultima volta';

  @override
  String get contacts_title => 'Contatti';

  @override
  String get contacts_noContacts => 'Nessun contatto ancora';

  @override
  String get contacts_shareMyQrCode => 'Condividi il mio codice QR';

  @override
  String get contacts_shareQrCodeDesc =>
      'Fai scansionare agli altri per aggiungerti come contatto';

  @override
  String get contacts_contactsWillAppear =>
      'I contatti appariranno quando i dispositivi pubblicizzano.';

  @override
  String get contacts_unread => 'Non letti';

  @override
  String get contacts_searchContactsNoNumber => 'Cerca Contatti...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Cerca contatti...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Cerca $number$str Preferiti...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Cerca $number$str Utenti...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Cerca $number$str Ripetitori...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Cerca $number$str server Room...';
  }

  @override
  String get contacts_noUnreadContacts => 'Nessun contatto non letto';

  @override
  String get contacts_noContactsFound => 'Nessun contatto o gruppo trovato.';

  @override
  String get contacts_deleteContact => 'Elimina Contatto';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Vuoi davvero eliminare $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Contatto $contactName eliminato.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Impossibile eliminare $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Nessun contatto corrisponde al filtro.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Eliminare $contactName dai contatti?';
  }

  @override
  String get contacts_manageRepeater => 'Gestisci Ripetitore';

  @override
  String get contacts_manageRoom => 'Gestisci Server Camera';

  @override
  String get contacts_roomLogin => 'Login Camera';

  @override
  String get contacts_openChat => 'Apri Chat';

  @override
  String get contacts_editGroup => 'Modifica Gruppo';

  @override
  String get contacts_deleteGroup => 'Elimina Gruppo';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Eliminare \"$groupName\"?';
  }

  @override
  String get contacts_newGroup => 'Nuovo Gruppo';

  @override
  String get contacts_groupName => 'Nome gruppo';

  @override
  String get contacts_groupNameRequired => 'Il nome del gruppo è obbligatorio.';

  @override
  String get contacts_groupNameReserved => 'Questo nome del gruppo è riservato';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Il gruppo \"$name\" esiste già.';
  }

  @override
  String get contacts_filterContacts => 'Filtra i contatti...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Nessun contatto corrisponde al tuo filtro';

  @override
  String get contacts_noMembers => 'Nessun membro';

  @override
  String get contacts_lastSeenNow => 'Ultimo avvistamento ora';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Ultimo visto $minutes minuti fa';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Ultimo visto 1 ora fa';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Ultimo visto $hours ore fa';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Ultimo visto 1 giorno fa';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Ultimo visto $days giorni fa';
  }

  @override
  String get contact_info => 'Informazioni di Contatto';

  @override
  String get contact_settings => 'Impostazioni di contatto';

  @override
  String get contact_telemetry => 'Telemetria';

  @override
  String radioAsk_title(String name) {
    return 'Chiedi alla radio di $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Funziona con il telefono spento';

  @override
  String get radioAsk_waiting => 'In attesa di un\'altra richiesta';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Richiesta… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Nuovo controllo… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Nuovo controllo alle $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Radio di $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Nessuna posizione GPS';

  @override
  String get radioAsk_noFix => 'Potrebbe essere vecchia: nessun fix GPS';

  @override
  String get radioAsk_unchanged =>
      'Potrebbe essere vecchia: nessun cambiamento in 1 min';

  @override
  String get radioAsk_notChecked => 'Seconda richiesta non riuscita';

  @override
  String get radioAsk_noAnswer => 'Nessuna risposta';

  @override
  String get radioAsk_showOnMap => 'Mostra sulla mappa';

  @override
  String get radioAsk_askAgain => 'Chiedi di nuovo';

  @override
  String get radioAsk_trackAsked =>
      'Chiesta anche la traccia al suo telefono; compare sulla mappa.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Radio di $name · $time';
  }

  @override
  String get contact_nickname => 'Soprannome';

  @override
  String get contact_fullName => 'Nome completo';

  @override
  String get contact_note => 'Nota';

  @override
  String get contact_nameAndNoteHint =>
      'Resta su questo dispositivo e nei backup della radio. Mai inviato.';

  @override
  String get contact_lastSeen => 'Ultimo accesso';

  @override
  String get contact_clearChat => 'Cancella chat';

  @override
  String get contact_teleBase => 'Base di telemetria';

  @override
  String get contact_teleBaseSubtitle =>
      'Consenti la condivisione del livello della batteria e della telemetria di base';

  @override
  String get contact_teleLoc => 'Posizione telemetria';

  @override
  String get contact_teleLocSubtitle =>
      'Consenti la condivisione dei dati di posizione';

  @override
  String get contact_teleEnv => 'Ambiente di telemetria';

  @override
  String get contact_teleEnvSubtitle =>
      'Consenti la condivisione dei dati del sensore ambientale';

  @override
  String get contacts_publicKey => 'Chiave pubblica';

  @override
  String get channels_title => 'Canali';

  @override
  String get channels_noChannelsConfigured => 'Nessun canale configurato';

  @override
  String get channels_addPublicChannel => 'Aggiungi Canale Pubblico';

  @override
  String get channels_searchChannels => 'Cerca canali...';

  @override
  String get channels_noChannelsFound => 'Nessun canale trovato';

  @override
  String channels_channelIndex(int index) {
    return 'Canale $index';
  }

  @override
  String get channels_hashtagChannel => 'Canale hashtag';

  @override
  String get channels_public => 'Pubblico';

  @override
  String get channels_private => 'Privato';

  @override
  String get channels_publicChannel => 'Canale pubblico';

  @override
  String get channels_privateChannel => 'Canale privato';

  @override
  String get channels_editChannel => 'Modifica canale';

  @override
  String get channels_shareChannel => 'Condividi canale';

  @override
  String get channels_shareChannelInstructions =>
      'Scansiona il codice QR per aggiungere il canale.';

  @override
  String get channels_secretKey => 'Chiave segreta';

  @override
  String get channels_meshcoreUri => 'URI MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Attenzione: chiunque scansioni questo codice QR avrà accesso a questo canale.';

  @override
  String get channels_muteChannel => 'Silenzia canale';

  @override
  String get channels_unmuteChannel => 'Attiva notifiche canale';

  @override
  String get channels_deleteChannel => 'Elimina canale';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Eliminare \"$name\" e tutti i suoi messaggi? Non può essere annullato.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Impossibile eliminare il canale \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Canale \"$name\" eliminato';
  }

  @override
  String get channels_addChannel => 'Aggiungi Canale';

  @override
  String get channels_channelIndexLabel => 'Indice Canale';

  @override
  String get channels_channelName => 'Nome canale';

  @override
  String get channels_usePublicChannel => 'Utilizza il canale pubblico';

  @override
  String get channels_standardPublicPsk => 'PSK pubblico standard';

  @override
  String get channels_generateRandomPsk =>
      'Genera una chiave di permutazione casuale';

  @override
  String get channels_addChannelConfirmation =>
      'Vuoi aggiungere il seguente canale?';

  @override
  String get channels_noAvailableChannelSlots =>
      'Nessuno spazio libero per i canali.';

  @override
  String get appSettings_mentionNotifications => 'Notifiche delle menzioni';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Quando qualcuno ti menziona o ti risponde — anche nei canali silenziati';

  @override
  String notification_mentionIn(String channelName) {
    return 'Menzione in $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Canale \"$name\" aggiunto';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Modifica Canale $index';
  }

  @override
  String get channels_smazCompression => 'Compressione SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Canale \"$name\" aggiornato';
  }

  @override
  String get channels_sortBy => 'Ordina per';

  @override
  String get channels_sortManual => 'Manuale';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Ultimi messaggi';

  @override
  String get channels_sortUnread => 'Non letto';

  @override
  String get channels_createPrivateChannel => 'Crea un Canale Privato';

  @override
  String get channels_createPrivateChannelDesc =>
      'Protetta con una chiave segreta.';

  @override
  String get channels_joinPublicChannel => 'Unisciti al Canale Pubblico';

  @override
  String get channels_joinPublicChannelDesc =>
      'Chiunque può unirsi a questo canale.';

  @override
  String get channels_scanQrCode => 'Scansiona un codice QR';

  @override
  String get channels_scanQrCodeComingSoon => 'Arriverà presto';

  @override
  String get channels_keepCapitals => 'Mantieni le maiuscole';

  @override
  String get chat_noMessages => 'Nessun messaggio ancora';

  @override
  String get chat_sendMessage => 'Invia messaggio';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Invia un messaggio a $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Invia un messaggio per iniziare';

  @override
  String get chat_originalMessageNotFound => 'Messaggio originale non trovato';

  @override
  String chat_replyingTo(String name) {
    return 'Rispondere a $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Rispondi a $name';
  }

  @override
  String get chat_location => 'Posizione';

  @override
  String get common_copiedToClipboard => 'Copiato negli appunti';

  @override
  String get common_copyToClipboard => 'Copia negli appunti';

  @override
  String get chat_typeMessage => 'Digita un messaggio...';

  @override
  String get chat_searchMessages => 'Cerca messaggi';

  @override
  String get chat_searchNoMatches => 'Nessun risultato';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Messaggio troppo lungo (massimo $maxBytes byte).';
  }

  @override
  String get chat_messageCopied => 'Messaggio copiato';

  @override
  String get chat_copyPath => 'Copia percorso';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salti',
      one: '1 salto',
    );
    return '$sender → me, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Percorso copiato ($count salti)',
      one: 'Percorso copiato (1 salto)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Seleziona testo';

  @override
  String get chat_messageDeleted => 'Messaggio eliminato';

  @override
  String get chat_sendGif => 'Invia GIF';

  @override
  String get chat_reply => 'Rispondi';

  @override
  String get chat_newMessages => 'NUOVI MESSAGGI';

  @override
  String get chat_addReaction => 'Aggiungi Reazione';

  @override
  String get chat_mention => 'Menziona';

  @override
  String get dmChannel_menuLabel => 'Messaggio diretto';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Messaggio diretto a $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Controlla la chiave e l\'ultimo accesso — i nomi non sono univoci.';

  @override
  String get dmChannel_warningTitle => 'È davvero questa persona?';

  @override
  String get dmChannel_warningBody =>
      'I nomi nei canali sono scelti liberamente e chiunque può imitarli. Per qualsiasi cosa delicata, verifica prima la chiave pubblica di questo contatto in un altro modo.';

  @override
  String get dmChannel_dontShowAgain => 'Non mostrare più';

  @override
  String get batterySleep_title => 'Mantieni attivo MeshTrax';

  @override
  String get batterySleep_bodySamsung =>
      'I telefoni Samsung sospendono le app per risparmiare batteria, e così la tua radio viene scollegata. Apri Impostazioni → Applicazioni → MeshTrax → Batteria e scegli Senza restrizioni. Controlla anche Batteria → Limiti utilizzo in background e assicurati che MeshTrax non sia tra le Applicazioni in sospensione o le Applicazioni in sospensione profonda.';

  @override
  String get batterySleep_bodyGeneric =>
      'Il telefono potrebbe fermare MeshTrax in background per risparmiare batteria, e così la tua radio viene scollegata. Apri le impostazioni della batteria e imposta MeshTrax su Senza restrizioni (o Nessuna restrizione). Su alcuni telefoni devi anche attivare l\'Avvio automatico per MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Apri impostazioni';

  @override
  String get batterySleep_notNow => 'Non ora';

  @override
  String get batterySleep_settingsTile =>
      'Mantieni MeshTrax attivo in background';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Impedisci al risparmio batteria del telefono di sospendere MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Non puoi ancora inviare un DM a $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Non hai ancora la sua chiave, e gli servirà la tua per rispondere — le chiavi viaggiano solo negli annunci. «Invia il mio annuncio» trasmette il tuo da qui. «Chiedi nel canale» scrive una richiesta nella casella del messaggio, che poi invii tu.';

  @override
  String get dmChannel_askInChannel => 'Chiedi nel canale';

  @override
  String get dmChannel_sendMyAdvert => 'Invia il mio annuncio';

  @override
  String get dmChannel_askText =>
      'per favore invia un annuncio così posso scriverti in privato';

  @override
  String get dmChannel_watching =>
      'In attesa del suo annuncio — riceverai un avviso qui quando arriva.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name ora è raggiungibile';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Livello di zoom';

  @override
  String get common_reset => 'Ripristina';

  @override
  String get chat_reactionsTitle => 'Reazioni';

  @override
  String get chat_reactionUnknownSender => 'Sconosciuto';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender ha reagito a un messaggio che non è in questa chat';
  }

  @override
  String get chat_me => 'Me';

  @override
  String get emojiCategorySmileys => 'Emoji';

  @override
  String get emojiCategoryGestures => 'Gesti';

  @override
  String get emojiCategoryHearts => 'Cuori';

  @override
  String get emojiCategoryObjects => 'Oggetti';

  @override
  String get gifPicker_title => 'Scegli un GIF';

  @override
  String get gifPicker_searchHint => 'Cerca GIF...';

  @override
  String get gifPicker_poweredBy => 'Potenziato da GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Nessun GIF trovato';

  @override
  String get gifPicker_failedLoad => 'Impossibile caricare i GIF';

  @override
  String get gifPicker_failedSearch => 'Impossibile trovare GIF';

  @override
  String get gifPicker_noInternet => 'Nessuna connessione internet';

  @override
  String get debugLog_appTitle => 'Log di Debug dell\'App';

  @override
  String get debugLog_bleTitle => 'Log di Debug BLE';

  @override
  String get debugLog_copyLog => 'Copia log';

  @override
  String get debugLog_saveLog => 'Salva log su file';

  @override
  String get debugLog_saved => 'Log salvato';

  @override
  String get debugLog_saveCancelled => 'Salvataggio annullato';

  @override
  String get debugLog_filterAll => 'Tutti';

  @override
  String get debugLog_filterWarnings => 'Avvisi';

  @override
  String get debugLog_filterErrors => 'Errori';

  @override
  String get debugLog_clearLog => 'Cancella log';

  @override
  String get debugLog_copied => 'Log di debug copiato';

  @override
  String get debugLog_bleCopied => 'Log BLE copiato';

  @override
  String get debugLog_noEntries => 'Non ci sono ancora log di debug.';

  @override
  String get debugLog_enableInSettings =>
      'Abilita il logging di debug dell\'app nelle impostazioni';

  @override
  String get debugLog_frames => 'Frame';

  @override
  String get debugLog_rawLogRx => 'Log Raw-RX';

  @override
  String get debugLog_noBleActivity => 'Nessuna attività BLE rilevata ancora.';

  @override
  String debugFrame_length(int count) {
    return 'Lunghezza del Frame: $count byte';
  }

  @override
  String debugFrame_command(String value) {
    return 'Comando: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Messaggio di testo:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destinazione PubChiave: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Timestamp: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Flag: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return 'Tipo di testo: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Comando CLI';

  @override
  String get debugFrame_textTypePlain => 'Semplice';

  @override
  String debugFrame_text(String text) {
    return '- Testo: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Dumpa Esadecimale:';

  @override
  String get chat_hopSingular => 'salta';

  @override
  String get chat_hopPlural => 'salta';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'salti',
      one: 'salto',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_setCustomPath => 'Imposta Percorso Personalizzato';

  @override
  String get chat_fullPath => 'Percorso Completo';

  @override
  String get chat_pathDetailsNotAvailable =>
      'I dettagli del percorso non sono ancora disponibili. Prova a inviare un messaggio per ricaricare.';

  @override
  String get chat_type => 'Digita';

  @override
  String get chat_path => 'Percorso';

  @override
  String get chat_publicKey => 'Chiave Pubblica';

  @override
  String get chat_compressOutgoingMessages => 'Comprimi messaggi in uscita';

  @override
  String get chat_floodForced => 'Inondazione (forzata)';

  @override
  String get chat_directForced => 'Riavvia (forzato)';

  @override
  String chat_hopsForced(int count) {
    return '$count salti (forzati)';
  }

  @override
  String get chat_floodAuto => 'Inondazione (auto)';

  @override
  String get chat_direct => 'Salva';

  @override
  String get chat_poiShared => 'Punti di Interesse Condivisi';

  @override
  String chat_unread(int count) {
    return 'Non letti: $count';
  }

  @override
  String get chat_openLink => 'Aprire il link?';

  @override
  String get chat_openLinkConfirmation =>
      'Vuoi aprire questo link nel tuo browser?';

  @override
  String get chat_open => 'Apri';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Impossibile aprire il link: $url';
  }

  @override
  String get chat_invalidLink => 'Formato di link non valido';

  @override
  String get map_noNodesWithLocation => 'Nessun nodo con dati di posizione';

  @override
  String get map_nodesNeedGps =>
      'Sulla mappa compaiono solo i nodi che condividono il GPS';

  @override
  String map_nodesCount(int count) {
    return 'Nodi: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Puntatori: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Ripetitore';

  @override
  String get map_room => 'Stanza';

  @override
  String get map_sensor => 'Sensore';

  @override
  String get map_pinDm => 'Codice PIN (DM)';

  @override
  String get map_pinPrivate => 'Blocco (Privato)';

  @override
  String get map_pinPublic => 'Pin (Pubblico)';

  @override
  String get map_lastSeen => 'Ultimo visto';

  @override
  String get map_disconnectConfirm =>
      'Sei sicuro di voler disconnetterti da questo dispositivo?';

  @override
  String get map_from => 'Da';

  @override
  String get map_source => 'Fonte';

  @override
  String get map_flags => 'Bandiere';

  @override
  String get map_shareMarkerHere => 'Condividi marcatore qui';

  @override
  String get map_lastKnown => 'Ultima posizione';

  @override
  String map_lastKnownAt(String time) {
    return 'Ultima posizione · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Dalla tua ultima posizione nota, potrebbe essere vecchia';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Dalla tua ultima posizione nota ($time), potrebbe essere vecchia';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Da dove eri alle $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Inizia a $distance dal tuo punto di partenza, fuori da ogni sentiero mappato';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax non conosce chiusure, smottamenti o strade che richiedono un 4x4. Controlla le condizioni attuali prima di partire.';

  @override
  String route_dataDate(String date) {
    return 'Dati della mappa del $date';
  }

  @override
  String get gps_lastKnown =>
      'La tua ultima posizione nota, potrebbe essere vecchia';

  @override
  String gps_lastKnownAt(String time) {
    return 'La tua ultima posizione nota ($time), potrebbe essere vecchia';
  }

  @override
  String get map_setAsMyLocation => 'Imposta come la mia posizione';

  @override
  String get map_pinLabel => 'Etichetta PIN';

  @override
  String get map_label => 'Etichetta';

  @override
  String get map_pointOfInterest => 'Punto di interesse';

  @override
  String get map_sendToContact => 'Invia a contatto';

  @override
  String get map_sendToChannel => 'Invia al canale';

  @override
  String get map_noChannelsAvailable => 'Nessun canale disponibile';

  @override
  String get map_publicLocationShare => 'Condividi in una posizione pubblica';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Condividere una posizione in $channelLabel? È pubblica: chiunque può vederla.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Connetti a un dispositivo per condividere i segnaposti';

  @override
  String get map_filterNodes => 'Filtra Nodi';

  @override
  String get map_chatNodes => 'Nodi di Chat';

  @override
  String get map_repeaters => 'Ripetitori';

  @override
  String get map_otherNodes => 'Altri Nodi';

  @override
  String get map_showOverlaps => 'Sovrapposizioni della chiave ripetitore';

  @override
  String get map_keyPrefix => 'Prefisso Chiave';

  @override
  String get map_filterByKeyPrefix => 'Filtra per prefisso chiave';

  @override
  String get map_publicKeyPrefix => 'Prefisso chiave pubblica';

  @override
  String get map_showDiscoveryContacts => 'Mostra Contatti di Discovery';

  @override
  String get map_guessedLocation => 'Località indovinata';

  @override
  String get map_whichOne => 'Quale?';

  @override
  String get map_lastSeenTime => 'Ultimo Tempo di Visualizzazione';

  @override
  String get map_timeFilterPins =>
      'Nascondi i segnaposti più vecchi di «Ultimo Tempo di Visualizzazione»';

  @override
  String get map_sharedPin => 'Condividi PIN';

  @override
  String get map_joinRoom => 'Unisciti alla stanza';

  @override
  String get map_manageRepeater => 'Gestisci Ripetitore';

  @override
  String get map_tapToAdd => 'Tocca i nodi per aggiungerli al percorso.';

  @override
  String get map_runTrace => 'Esegui Path Trace';

  @override
  String get map_runTraceWithReturnPath =>
      'Tornare indietro sullo stesso percorso';

  @override
  String get map_removeLast => 'Rimuovi ultimo';

  @override
  String get map_pathTraceCancelled => 'Tracciamento del percorso annullato.';

  @override
  String get time_justNow => 'Proprio ora';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minuti fa';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h fa';
  }

  @override
  String time_daysAgo(int days) {
    return '$days giorni fa';
  }

  @override
  String get time_hour => 'ora';

  @override
  String get time_hours => 'ore';

  @override
  String get time_day => 'giorno';

  @override
  String get time_days => 'giorni';

  @override
  String get time_week => 'settimana';

  @override
  String get time_weeks => 'settimane';

  @override
  String get time_month => 'mese';

  @override
  String get time_months => 'mesi';

  @override
  String get time_minutes => 'minuti';

  @override
  String get time_allTime => 'Tutto il Tempo';

  @override
  String get dialog_disconnect => 'Disconnetti';

  @override
  String get dialog_disconnectConfirm =>
      'Sei sicuro di voler disconnetterti da questo dispositivo?';

  @override
  String get login_repeaterLogin => 'Login Ripetitore';

  @override
  String get login_roomLogin => 'Login Camera';

  @override
  String get login_password => 'Password';

  @override
  String get login_enterPassword => 'Inserisci password';

  @override
  String get login_savePassword => 'Salva password';

  @override
  String get login_autoLogin => 'Accesso automatico';

  @override
  String get login_autoLoggingIn => 'Accesso con la password salvata…';

  @override
  String get login_cancelAutoLogin => 'Annulla accesso automatico';

  @override
  String get login_savePasswordSubtitle =>
      'La password verrà memorizzata in modo sicuro su questo dispositivo.';

  @override
  String get login_repeaterDescription =>
      'Inserisci la password del ripetitore per accedere alle impostazioni e allo stato.';

  @override
  String get login_roomDescription =>
      'Inserisci la password della stanza per accedere alle impostazioni e allo stato.';

  @override
  String get login_login => 'Accedi';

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
    return 'Prova $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Accesso… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Accesso effettuato';

  @override
  String get repeater_noAnswer => 'Nessuna risposta';

  @override
  String login_failed(String error) {
    return 'Accesso fallito: $error';
  }

  @override
  String get login_failedMessage =>
      'Accesso fallito. La password non è corretta oppure il ripetitore non è raggiungibile.';

  @override
  String get common_reload => 'Ricaricare';

  @override
  String get common_clear => 'Cancella';

  @override
  String get path_hexPrefixInstructions =>
      'Inserire i prefissi esadecimali a 2 caratteri per ogni salto, separati da virgole.';

  @override
  String get path_hexPrefixExample =>
      'Esempio: A1,F2,3C (ogni nodo utilizza il primo byte della sua chiave pubblica)';

  @override
  String get path_helperMaxHops =>
      'Massimo 64 salti. Ogni prefisso è composto da 2 caratteri esadecimali (1 byte)';

  @override
  String get repeater_management => 'Gestione Ripetitori';

  @override
  String get room_management => 'Gestione del Server di Camera';

  @override
  String get repeater_guest => 'Informazioni sul ripetitore';

  @override
  String get repeater_readOnly => 'Informazioni sul ripetitore, sola lettura';

  @override
  String get room_guest => 'Informazioni sul server';

  @override
  String get repeater_managementTools => 'Strumenti di Gestione';

  @override
  String get repeater_guestTools => 'Strumenti per gli ospiti';

  @override
  String get repeater_status => 'Stato';

  @override
  String get repeater_statusSubtitle =>
      'Visualizza lo stato, le statistiche e i vicini del ripetitore';

  @override
  String get repeater_telemetry => 'Telemetry';

  @override
  String get repeater_telemetrySubtitle =>
      'Visualizza i dati di telemetria dei sensori e le statistiche di sistema';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Invia comandi al ripetitore';

  @override
  String get repeater_neighbors => 'Vicini';

  @override
  String get repeater_neighborsSubtitle =>
      'Visualizza vicini di salto pari a zero.';

  @override
  String get repeater_settings => 'Impostazioni';

  @override
  String get repeater_settingsSubtitle =>
      'Configura i parametri del ripetitore';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Sincronizzazione dell\'orologio dopo il login';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Invia automaticamente il comando \"sincronizzazione dell\'orologio\" dopo un login riuscito.';

  @override
  String get repeater_statusTitle => 'Stato del Ripetitore';

  @override
  String get repeater_refresh => 'Aggiorna';

  @override
  String get repeater_statusRequestTimeout => 'Richiesta stato scaduta.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Errore nel caricamento dello stato: $error';
  }

  @override
  String get repeater_systemInformation => 'Informazioni di sistema';

  @override
  String get repeater_battery => 'Batteria';

  @override
  String get repeater_clockAtLogin => 'Orologio (all\'accesso)';

  @override
  String get repeater_uptime => 'Disponibilità';

  @override
  String get repeater_queueLength => 'Lunghezza della coda';

  @override
  String get repeater_debugFlags => 'Impostazioni Debug';

  @override
  String get repeater_radioStatistics => 'Statistiche Radio';

  @override
  String get repeater_lastRssi => 'Ultimo RSSI';

  @override
  String get repeater_lastSnr => 'Ultimo SNR';

  @override
  String get repeater_noiseFloor => 'Livello del Rumore';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Statistiche del Pacchetto';

  @override
  String get repeater_sent => 'Inviato';

  @override
  String get repeater_received => 'Ricevuto';

  @override
  String get repeater_duplicates => 'Duplicati';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days giorni ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Totale: $total, Inondazione: $flood, Diretto: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Totale: $total, Inondazione: $flood, Diretto: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Inondazione: $flood, Diretto: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Totale: $total';
  }

  @override
  String get repeater_settingsTitle => 'Impostazioni Ripetitore';

  @override
  String get repeater_basicSettings => 'Impostazioni di Base';

  @override
  String get repeater_repeaterName => 'Nome Ripetitore';

  @override
  String get repeater_repeaterNameHelper =>
      'Visualizza il nome di questo ripetitore';

  @override
  String get repeater_ownerInfo => 'Dati del proprietario';

  @override
  String get repeater_ownerInfoHelper => 'Chi lo gestisce e come contattarlo';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Serve il firmware 1.12 o successivo';

  @override
  String get repeater_adminPassword => 'Password Amministratore';

  @override
  String get repeater_adminPasswordHelper => 'Accesso completo password';

  @override
  String get repeater_guestPassword => 'Password Ospite';

  @override
  String get repeater_guestPasswordHelper =>
      'Accesso in sola lettura con password';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'I membri accedono e pubblicano con questa password';

  @override
  String get repeater_radioSettings => 'Impostazioni Radio';

  @override
  String get repeater_frequencyMhz => 'Frequenza (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Potenza';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Larghezza di banda';

  @override
  String get repeater_spreadingFactor => 'Spreading Factor';

  @override
  String get repeater_codingRate => 'Tasso di Codifica';

  @override
  String get repeater_locationSettings => 'Impostazioni Luogo';

  @override
  String get repeater_latitude => 'Latitudine';

  @override
  String get repeater_latitudeHelper => 'Grado decimale (ad esempio, 37.7749)';

  @override
  String get repeater_longitude => 'Longitudine';

  @override
  String get repeater_longitudeHelper =>
      'Grado decimale (ad esempio, -122,4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Caratteristiche';

  @override
  String get repeater_packetForwarding => 'Instradamento Pacchetti';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Abilita il ripetitore per inoltrare i pacchetti';

  @override
  String get repeater_guestAccess => 'Accesso Ospite';

  @override
  String get repeater_guestAccessSubtitle =>
      'Consenti l\'accesso ospite in sola lettura';

  @override
  String get repeater_privacyMode => 'Modalità Privacy';

  @override
  String get repeater_privacyModeSubtitle =>
      'Nascondere nome/luogo negli annunci';

  @override
  String get repeater_advertisementSettings => 'Impostazioni Annuncio';

  @override
  String get repeater_localAdvertInterval => 'Intervallo Pubblicità Locale';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minuti';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Intervallo Pubblicità Inondazione';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours ore';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Intervallo Pubblicitario Crittografato';

  @override
  String get repeater_dangerZone => 'Zona Pericolosa';

  @override
  String get repeater_rebootRepeater => 'Riavvia Ripetitore';

  @override
  String get repeater_rebootRepeaterSubtitle =>
      'Riavvia il dispositivo ripetitore';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Sei sicuro di voler riavviare questo ripetitore?';

  @override
  String get repeater_radioChangeTitle => 'Cambiare le impostazioni radio?';

  @override
  String get repeater_radioChangeBody =>
      'Hanno effetto al riavvio del ripetitore. Dopo, questa radio lo raggiunge solo con le stesse impostazioni.';

  @override
  String get repeater_regenerateIdentityKey => 'Rigenera Chiave Identità';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Genera una nuova coppia di chiavi pubblica/privata';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Questo genererà una nuova identità per il ripetitore. Procedere?';

  @override
  String get repeater_eraseFileSystem => 'Elimina File System';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formatta il file system del ripetitore';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'ATTENZIONE: Ciò cancellerà tutti i dati sul ripetitore. Non può essere annullato!';

  @override
  String get repeater_eraseSerialOnly =>
      'Elimina è disponibile solo tramite console seriale.';

  @override
  String repeater_commandSent(String command) {
    return 'Comando inviato: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Errore nell\'invio del comando: $error';
  }

  @override
  String get repeater_confirm => 'Conferma';

  @override
  String get repeater_settingsSaved => 'Impostazioni salvate con successo';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Errore durante il salvataggio delle impostazioni: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Aggiorna Impostazioni Base';

  @override
  String get repeater_refreshRadioSettings => 'Aggiorna le Impostazioni Radio';

  @override
  String get repeater_refreshTxPower => 'Aggiorna TX potenza';

  @override
  String get repeater_refreshLocationSettings =>
      'Aggiorna le Impostazioni della Posizione';

  @override
  String get repeater_refreshPacketForwarding =>
      'Aggiorna il inoltro pacchetti';

  @override
  String get repeater_refreshGuestAccess => 'Aggiorna Accesso Ospite';

  @override
  String get repeater_refreshPrivacyMode => 'Aggiorna Modalità Privacy';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Aggiorna le Impostazioni dell\'Annuncio';

  @override
  String repeater_refreshed(String label) {
    return '$label aggiornato';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Errore durante il ricaricamento di $label';
  }

  @override
  String get repeater_cliTitle => 'Riprova CLI';

  @override
  String get repeater_debugNextCommand => 'Riavvia Comando Prossimo';

  @override
  String get repeater_commandHelp => 'Aiuto';

  @override
  String get repeater_clearHistory => 'Cancella Cronologia';

  @override
  String get repeater_noCommandsSent => 'Nessun comando inviato ancora';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Digita un comando qui sotto o usa comandi rapidi';

  @override
  String get repeater_enterCommandHint => 'Inserisci comando...';

  @override
  String get repeater_previousCommand => 'Comando precedente';

  @override
  String get repeater_nextCommand => 'Prossimo comando';

  @override
  String get repeater_enterCommandFirst => 'Inserisci un comando prima';

  @override
  String get repeater_cliCommandFrameTitle => 'Finestra Comando CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Errore: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Ottieni Nome';

  @override
  String get repeater_cliQuickGetRadio => 'Ottieni Radio';

  @override
  String get repeater_cliQuickGetTx => 'Ottieni TX';

  @override
  String get repeater_cliQuickNeighbors => 'Vicini';

  @override
  String get repeater_cliQuickVersion => 'Versione';

  @override
  String get repeater_cliQuickAdvertise => 'Pubblicare';

  @override
  String get repeater_cliQuickClock => 'Orologio';

  @override
  String get repeater_cliQuickClockSync => 'Sincronizzazione dell\'orologio';

  @override
  String get repeater_cliQuickDiscovery => 'Scopri i Vicini';

  @override
  String get repeater_cliQuickRepeatOn => 'Attiva ripetizione';

  @override
  String get repeater_cliQuickRepeatOff => 'Disattiva ripetizione';

  @override
  String get repeater_cliHelpAdvert => 'Invia un pacchetto pubblicitario';

  @override
  String get repeater_cliHelpReboot =>
      'Riavvia il dispositivo. (nota, potresti ottenere \'Timeout\' che è normale)';

  @override
  String get repeater_cliHelpClock =>
      'Mostra l\'ora corrente per l\'orologio di ciascun dispositivo.';

  @override
  String get repeater_cliHelpPassword =>
      'Imposta una nuova password di amministratore per il dispositivo.';

  @override
  String get repeater_cliHelpVersion =>
      'Mostra la versione del dispositivo e la data di costruzione del firmware.';

  @override
  String get repeater_cliHelpClearStats =>
      'Resetta vari numerosi contatori di statistiche a zero.';

  @override
  String get repeater_cliHelpSetAf =>
      'Imposta il fattore di tempo di trasmissione.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Abilita o disabilita il ruolo del ripetitore per questo nodo.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Server della stanza) Se \'on\', allora l\'accesso con una password vuota sarà consentito, ma non sarà possibile pubblicare nella stanza. (solo lettura).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Imposta il numero massimo di salti per i pacchetti di inondazione in entrata (se >= max, il pacchetto non viene inoltrato)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Imposta il Limite di Interferenza (in dB). Il valore predefinito è 14. Imposta su 0 per disabilitare il rilevamento delle interferenze del canale.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Imposta l\'intervallo per resettare il controllore Automatico del Guadagno. Imposta su 0 per disabilitare.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Abilita o disabilita la funzione \'double ACKs\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Imposta l\'intervallo del timer in minuti per inviare un pacchetto di pubblicità locale (senza salto). Imposta su 0 per disabilitare.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Imposta l\'intervallo del timer in ore per inviare un pacchetto pubblicitario di massa. Imposta su 0 per disabilitare.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Imposta/aggiorna la password dell\'ospite. (per ripetitori, gli accessi degli ospiti possono inviare la richiesta \"Get Stats\")';

  @override
  String get repeater_cliHelpSetName => 'Imposta il nome dell\'annuncio.';

  @override
  String get repeater_cliHelpSetLat =>
      'Imposta la latitudine della mappa pubblicitaria. (gradi decimali)';

  @override
  String get repeater_cliHelpSetLon =>
      'Imposta la longitudine della mappa pubblicitaria. (gradi decimali)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Imposta completamente nuovi parametri radio e li salva nelle preferenze. Richiede un comando \"reboot\" per l\'applicazione.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Impostazioni (experimental) base (deve essere > 1 per l\'effetto) per applicare un leggero ritardo ai pacchetti ricevuti, in base alla forza del segnale/punteggio. Imposta a 0 per disabilitare.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Imposta un fattore moltiplicato con il tempo di mantenimento per un pacchetto di modalità allagamento e con un sistema di slot casuale, per ritardarne la trasmissione (per diminuire la probabilità di collisioni).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Uguale a txdelay, ma per applicare un ritardo casuale alla inoltrata di pacchetti in modalità diretta.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Abilita/Disabilita ponte.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Imposta il ritardo prima di ritrasmettere i pacchetti.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Scegliere se il ponte dovrà ritrasmettere i pacchetti ricevuti o i pacchetti trasmessi.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Imposta la velocità di trasmissione per i ponti rs232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Imposta il segreto per i ponti espnow.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Imposta un fattore personalizzato per regolare la tensione della batteria riportata (supportato solo su schede selezionate).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Imposta parametri radio temporanei per il numero specificato di minuti, per poi tornare ai parametri radio originali. (non salva nelle preferenze).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifica l\'ACL. Rimuove l\'entrata corrispondente (per prefisso di pubkey) se \"permissions\" è zero. Aggiunge una nuova entrata se il pubkey-hex ha lunghezza completa e non è attualmente nell\'ACL. Aggiorna l\'entrata per corrispondenza del prefisso di pubkey. I bit di permesso variano per ogni ruolo di firmware, ma i primi 2 bit sono: 0 (Guest), 1 (solo lettura), 2 (lettura/scrittura), 3 (Admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Ottiene tipo ponte nessuno, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Avvia registrazione pacchetti nel file system.';

  @override
  String get repeater_cliHelpLogStop =>
      'Interrompi la registrazione dei pacchetti al file system.';

  @override
  String get repeater_cliHelpLogErase =>
      'Elimina i log del pacchetto dal file system.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Mostra un elenco di altri nodi repeater ricevuti tramite annunci zero-hop. Ogni riga è id-prefisso-esadecimale:timestamp:snr-volte-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Rimuove la prima corrispondenza in base al prefisso (esadecimale) della pubkey, dalla lista dei vicini.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'NOTA: questo è un\'invocazione multi-comando speciale. Ogni comando successivo è un nome di regione (indentato con spazi per indicare la gerarchia parentale, con almeno uno spazio). Terminata inviando una riga vuota/comando.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Cerca la regione con il prefisso del nome dato (o \"\" per l\'ambito globale). Risponde con \"-> nome-regione (nome-genitore) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Aggiunge o aggiorna una definizione di regione con il nome specificato.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Rimuove una definizione di regione con il dato nome. (deve corrispondere esattamente e non avere regioni figlio)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Imposta il permesso di \'F\'lood per la regione specificata. (\'\' per lo scope globale/legacy)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Rimuove il permesso \'F\'lood per la regione specificata. (NOTA: a questo stadio non è consigliato utilizzarlo sullo scope globale/legacy!!).';

  @override
  String get repeater_cliHelpRegionHome =>
      'Risposte con la regione \'home\' corrente. (Nota applicata finora, riservata per il futuro)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Imposta la regione \'home\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Persiste l\'elenco/mappa delle regioni all\'archiviazione.';

  @override
  String get repeater_cliHelpGps =>
      'Mostra lo stato del GPS. Quando il GPS è spento, risponde solo \"spento\", se è acceso risponde con \"acceso\", \"stato\", \"fix\" e numero di satelliti.';

  @override
  String get repeater_cliHelpGpsOnOff =>
      'Attiva/disattiva l\'alimentazione del GPS.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Sincronizza l\'orario del nodo con l\'orologio GPS.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Imposta la posizione del nodo alle coordinate GPS e salva le preferenze.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Fornisce la configurazione dell\'annuncio per il nodo:\n- nessuno: non includere la posizione negli annunci\n- condividi: condividi la posizione GPS (dal SensorManager)\n- preferenze: annuncia la posizione memorizzata nelle preferenze';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Imposta la configurazione dell\'annuncio sulla posizione.';

  @override
  String get repeater_cliHelpIntro =>
      'Tocca un comando per metterlo nella casella, poi sostituisci le parti tra parentesi graffe. Tocca un pulsante get per leggere quell\'impostazione. Questi sono i comandi del firmware 1.18; un firmware più vecchio potrebbe non averli tutti.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Alimentazione';

  @override
  String get repeater_cliSectionRegions => 'Regioni';

  @override
  String get repeater_cliSectionSensors => 'Sensori';

  @override
  String get repeater_cliSectionRoom => 'Server della stanza';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Invia un annuncio che sentono solo le radio a portata diretta. I ripetitori non lo inoltrano.';

  @override
  String get repeater_cliHelpClockSync =>
      'Imposta l\'orologio del dispositivo sull\'ora del tuo telefono. L\'orologio può solo andare avanti.';

  @override
  String get repeater_cliHelpTime =>
      'Imposta l\'orologio su un tempo Unix in secondi. L\'orologio può solo andare avanti.';

  @override
  String get repeater_cliHelpBoard =>
      'Mostra produttore e modello della scheda.';

  @override
  String get repeater_cliHelpGetRole =>
      'Mostra il ruolo del firmware, ad esempio ripetitore o server della stanza.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Mostra la chiave pubblica del dispositivo.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Riporta l\'orologio a maggio 2024 e riavvia. Usalo quando l\'orologio è avanti, poi esegui clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Spegne il dispositivo finché non si preme il suo pulsante o non si stacca e riattacca l\'alimentazione. shutdown fa lo stesso.';

  @override
  String get repeater_cliHelpStartOta =>
      'Avvia un aggiornamento del firmware senza fili, sulle schede che lo supportano. La risposta indica come collegarsi.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Pubblica un messaggio nella stanza dal server della stanza stesso.';

  @override
  String get repeater_cliHelpGetFreq => 'Mostra la frequenza radio in MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Imposta la potenza di trasmissione LoRa in dBm. Si applica subito.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Imposta la quota di tempo che la radio può passare a trasmettere, in percentuale. È il fattore di tempo di trasmissione in un\'altra unità.';

  @override
  String get repeater_cliHelpSetCad =>
      'Attiva o disattiva il rilevamento di attività sul canale: la radio ascolta se ci sono altri segnali LoRa prima di trasmettere.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Attiva o disattiva il guadagno di ricezione potenziato, sulle radio che lo hanno.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Solo radio LR2021: ascolta anche fino a tre spreading factor in più.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Imposta i dati del proprietario che il dispositivo fornisce con nome e versione quando glieli si chiede. Usa | per andare a capo.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Come flood.max, ma per i pacchetti di inondazione inviati senza regione.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Come flood.max, ma per gli annunci. Il valore predefinito è 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Imposta con quanta severità il ripetitore scarta i pacchetti di inondazione che girano in tondo. Il valore predefinito è minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Imposta quanti byte aggiunge ogni salto al percorso di un pacchetto: 0 per 1 byte, 1 per 2 byte, 2 per 3 byte.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Sostituisce l\'identità del dispositivo con questa chiave privata. Riavvia per applicarla. La vecchia identità va persa, a meno che tu non ne abbia salvato la chiave.';

  @override
  String get repeater_cliHelpPower =>
      'Mostra la tensione della batteria e se è collegata un\'alimentazione esterna: USB, solare o altra.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Mostra se il risparmio energetico è attivo.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Attiva o disattiva il risparmio energetico. Le schede nRF52 iniziano a risparmiare subito, le schede ESP32 dopo 2 minuti.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Mostra se la scheda ha la gestione dell\'alimentazione.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Mostra se il dispositivo funziona con alimentazione esterna o con la sua batteria.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Mostra perché il dispositivo si è avviato l\'ultima volta e perché si è spento l\'ultima volta.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Mostra la tensione della batteria all\'ultimo avvio del dispositivo.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Mostra la versione del bootloader, sulle schede nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Chiede ai ripetitori vicini di rispondere, per riempire l\'elenco dei vicini.';

  @override
  String get repeater_cliHelpRegions =>
      'Elenca le regioni e quali vengono ripetute (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Aggiunge regioni con un solo comando: ogni nome va sotto il precedente. Scrivi name|parent per mettere invece il nome successivo sotto quel genitore.';

  @override
  String get repeater_cliHelpRegionList =>
      'Elenca le regioni che vengono ripetute (allowed) o no (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Mostra la regione predefinita: quella in cui escono i pacchetti di inondazione del dispositivo stesso.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Imposta la regione predefinita, o <null> per nessuna. Un nome nuovo viene aggiunto come regione. Salvata subito.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Mostra dettagli sul GPS per trovare i problemi.';

  @override
  String get repeater_cliHelpSensorList =>
      'Elenca le impostazioni dei sensori della scheda. Aggiungi un numero per iniziare più in basso nell\'elenco.';

  @override
  String get repeater_cliHelpSensorGet =>
      'Mostra un\'impostazione del sensore.';

  @override
  String get repeater_cliHelpSensorSet =>
      'Modifica un\'impostazione del sensore.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Imposta il canale Wi-Fi dei ponti ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Elenco Comandi';

  @override
  String get repeater_commandsListNote =>
      'NOTA: per i vari comandi \"set...\", esiste anche un comando \"get...\".';

  @override
  String get repeater_general => 'Generale';

  @override
  String get repeater_settingsCategory => 'Impostazioni';

  @override
  String get repeater_bridge => 'Ponte';

  @override
  String get repeater_logging => 'Registrazione';

  @override
  String get repeater_neighborsRepeaterOnly => 'Vicini (solo ripetitore)';

  @override
  String get repeater_regionNote =>
      'Sono state introdotte le comandi di regione per gestire le definizioni e le autorizzazioni delle regioni.';

  @override
  String get repeater_gpsManagement => 'Gestione GPS';

  @override
  String get repeater_gpsNote =>
      'è stata introdotta una funzione gps per gestire le tematiche relative alla posizione.';

  @override
  String get telemetry_requestTimeout => 'Richiesta di telemetria scaduta.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Errore nel caricamento della telemetria: $error';
  }

  @override
  String get telemetry_noData => 'Nessun dato di telemetria disponibile.';

  @override
  String telemetry_updated(String time) {
    return 'Aggiornato $time';
  }

  @override
  String get telemetry_thisRepeater => 'Questo ripetitore';

  @override
  String telemetry_sensor(int channel) {
    return 'Sensore $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Umidità';

  @override
  String get telemetry_pressureLabel => 'Pressione';

  @override
  String get telemetry_lightLabel => 'Luce';

  @override
  String get telemetry_batteryLabel => 'Batteria';

  @override
  String get telemetry_voltageLabel => 'Tensione';

  @override
  String get telemetry_mcuTemperatureLabel => 'Temperatura MCU';

  @override
  String get telemetry_temperatureLabel => 'Temperatura';

  @override
  String get telemetry_currentLabel => 'Attuale';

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
  String get neighbors_receivedData => 'Ricevute dati vicini';

  @override
  String get neighbors_requestTimedOut => 'I vicini richiedono un timeout.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Errore nel caricamento dei vicini: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Ripetitori Vicini';

  @override
  String get neighbors_noData => 'Nessun dato sugli vicini disponibile.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Chiave pubblica sconosciuta $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Sentito: $time fa';
  }

  @override
  String get channelPath_title => 'Percorso Pacchetto';

  @override
  String get channelPath_viewMap => 'Visualizza la mappa';

  @override
  String get channelPath_otherObservedPaths => 'Altri Percorsi Osservati';

  @override
  String get channelPath_repeaterHops => 'Passaggi Ripetitore';

  @override
  String get channelPath_noHopDetails =>
      'I dettagli relativi a questo pacchetto non sono forniti.';

  @override
  String get channelPath_messageDetails => 'Dettagli Messaggio';

  @override
  String get channelPath_senderLabel => 'Mittente';

  @override
  String get channelPath_timeLabel => 'Tempo';

  @override
  String get channelPath_repeatsLabel => 'Ripeti';

  @override
  String channelPath_pathLabel(int index) {
    return 'Percorso $index';
  }

  @override
  String get channelPath_observedLabel => 'Osservato';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Percorso osservato $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Nessun dato di posizione';

  @override
  String get channelPath_unknownPath => 'Sconosciuto';

  @override
  String get channelPath_floodPath => 'Inondazione';

  @override
  String get channelPath_directPath => 'Salva';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return '$count rimasti';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Troppo lungo per MeshTrax: parte come messaggio standard';

  @override
  String get chat_standardMode => 'Standard';

  @override
  String get chat_switchToStandard =>
      'Invia messaggi standard a questo contatto';

  @override
  String get chat_switchToMeshTrax =>
      'Invia messaggi MeshTrax a questo contatto';

  @override
  String get chat_sentStandard => 'Messaggio standard';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Captato lungo il percorso, mancava: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 di $total salti';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed di $total salti';
  }

  @override
  String get channelPath_mapTitle => 'Mappa del Percorso';

  @override
  String get channelPath_noRepeaterLocations =>
      'Non sono disponibili posizioni per i ripetitori per questo percorso.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Percorso $index (Primario)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Percorso';

  @override
  String get channelPath_observedPathHeader => 'Percorso Osservato';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Non sono disponibili i dettagli del salto per questo pacchetto.';

  @override
  String get channelPath_unknownRepeater => 'Ripetitore sconosciuto';

  @override
  String get community_title => 'Comunità';

  @override
  String get community_create => 'Crea Comunità';

  @override
  String get community_createDesc =>
      'Crea una nuova comunità e condividila tramite codice QR.';

  @override
  String get community_join => 'Unisciti';

  @override
  String get community_joinTitle => 'Unisciti alla Community';

  @override
  String community_joinConfirmation(String name) {
    return 'Vuoi unirti alla community \"$name\"?';
  }

  @override
  String get community_scanQr => 'Scansiona il QR Code della Community';

  @override
  String get community_scanInstructions =>
      'Punta la fotocamera su un codice QR della comunità';

  @override
  String get community_showQr => 'Mostra il codice QR';

  @override
  String get community_publicChannel => 'Comunità Pubblica';

  @override
  String get community_hashtagChannel => 'Hashtag della Comunità';

  @override
  String get community_name => 'Nome della Comunità';

  @override
  String get community_enterName => 'Inserisci il nome della comunità';

  @override
  String community_created(String name) {
    return 'Comunità \"$name\" creata';
  }

  @override
  String community_joined(String name) {
    return 'Unito alla comunità \"$name\"';
  }

  @override
  String get community_qrTitle => 'Condividi Comunità';

  @override
  String community_qrInstructions(String name) {
    return 'Scansiona questo codice QR per unirti a $name';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'I canali hashtag della community sono accessibili solo ai membri della community';

  @override
  String get community_invalidQrCode => 'Codice QR della community non valido';

  @override
  String get community_alreadyMember => 'Già membro';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Sei già un membro di \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Aggiungi Canale Pubblico della Comunità';

  @override
  String get community_addPublicChannelHint =>
      'Aggiungi automaticamente il canale pubblico per questa community';

  @override
  String get community_noCommunities => 'Nessun gruppo aggiunto finora';

  @override
  String get community_scanOrCreate =>
      'Scansiona un codice QR o crea una community per iniziare.';

  @override
  String get community_manageCommunities => 'Gestisci Comunità';

  @override
  String get community_delete => 'Lascia la Comunità';

  @override
  String community_deleteConfirm(String name) {
    return 'Uscire da \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Questo eliminerà anche $count canale/i e i loro messaggi.';
  }

  @override
  String community_deleted(String name) {
    return 'Hai lasciato la comunità \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Ri genera la chiave segreta';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regenera la chiave segreta per \"$name\"? Tutti i membri dovranno scansionare il nuovo codice QR per continuare a comunicare.';
  }

  @override
  String get community_regenerate => 'Rigenera';

  @override
  String community_secretRegenerated(String name) {
    return 'Codice segreto rigenerato per \"$name\"';
  }

  @override
  String get community_updateSecret => 'Aggiorna Segreto';

  @override
  String community_secretUpdated(String name) {
    return 'Segreto aggiornato per \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scansiona il nuovo codice QR per aggiornare il segreto di \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Aggiungi Hashtag della Community';

  @override
  String get community_addHashtagChannelDesc =>
      'Aggiungi un canale con hashtag per questa community';

  @override
  String get community_selectCommunity => 'Seleziona Comunità';

  @override
  String get community_regularHashtag => 'Hashtag regolare';

  @override
  String get community_regularHashtagDesc =>
      'Hashtag pubblico (chiunque può unirsi)';

  @override
  String get community_communityHashtag => 'Hashtag della Comunità';

  @override
  String get community_communityHashtagDesc =>
      'Visibile solo ai membri della comunità';

  @override
  String community_forCommunity(String name) {
    return 'Per $name';
  }

  @override
  String get listFilter_tooltip => 'Filtra e ordina';

  @override
  String get listFilter_sortBy => 'Ordina per';

  @override
  String get listFilter_latestMessages => 'Ultimi messaggi';

  @override
  String get listFilter_heardRecently => 'Sentito di recente';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filtri';

  @override
  String get listFilter_source => 'Origine';

  @override
  String get listFilter_saved => 'Salvati';

  @override
  String get listFilter_discovered => 'Scoperti';

  @override
  String get listFilter_all => 'Tutti';

  @override
  String get listFilter_favorites => 'Preferiti';

  @override
  String get listFilter_addToFavorites => 'Aggiungi ai preferiti';

  @override
  String get listFilter_removeFromFavorites => 'Rimuovi dai preferiti';

  @override
  String get listFilter_users => 'Utenti';

  @override
  String get listFilter_repeaters => 'Ripetitori';

  @override
  String get listFilter_roomServers => 'Server della stanza';

  @override
  String get listFilter_unreadOnly => 'Solo non letto';

  @override
  String get listFilter_newGroup => 'Nuovo gruppo';

  @override
  String get pathTrace_you => 'Tu';

  @override
  String get pathTrace_failed => 'Tracciamento del percorso fallito.';

  @override
  String get pathTrace_notAvailable =>
      'Tracciamento del percorso non disponibile.';

  @override
  String get pathTrace_refreshTooltip => 'Aggiorna Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Uno o più dei luppoli mancano di una posizione!';

  @override
  String get pathTrace_clearTooltip => 'Pulisci percorso';

  @override
  String get pathTrace_tapDestination =>
      'Tocca il ripetitore che vuoi raggiungere.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder ha scelto il percorso. Tocca Traccia per provarlo.';

  @override
  String get pathTrace_pickWay => 'Tocca o scrivi i ripetitori in ordine.';

  @override
  String get pathTrace_pickNext =>
      'Tocca o scrivi il ripetitore successivo, oppure tocca Traccia.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder non conosce ancora un percorso verso $name. Tocca o scrivi i ripetitori in ordine.';
  }

  @override
  String get pathTrace_to => 'Verso';

  @override
  String get pathTrace_out => 'Andata';

  @override
  String get pathTrace_back => 'Ritorno';

  @override
  String get pathTrace_backIsGuess =>
      'Lo stesso percorso al ritorno: nessun percorso di ritorno è ancora noto.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Percorso $n di Pathfinder';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% di probabilità';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Andata per il percorso $n di $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Ritorno per il percorso $n di $count';
  }

  @override
  String get pathTrace_otherWays => 'Altri percorsi';

  @override
  String get pathTrace_trace => 'Traccia';

  @override
  String get pathTrace_chooseMyself => 'Scelgo io il percorso';

  @override
  String get pathTrace_letPathfinder => 'Lascia scegliere a Pathfinder';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder non conosce ancora un percorso verso $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Verso $name';
  }

  @override
  String customPath_full(int n) {
    return 'Un percorso contiene al massimo $n ripetitori.';
  }

  @override
  String get repeaterBox_label => 'Aggiungi per codice o nome';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Ogni codice è di $chars caratteri.';
  }

  @override
  String get repeaterBox_noSuchName => 'Nessun ripetitore ha questo nome.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Nessun contatto ha $code. + lo aggiunge comunque.';
  }

  @override
  String get pathTrace_backSameWay => 'Torna per lo stesso percorso';

  @override
  String get pathTrace_levelStrong => 'Forte';

  @override
  String get pathTrace_levelGood => 'Buono';

  @override
  String get pathTrace_levelFair => 'Discreto';

  @override
  String get pathTrace_levelWeak => 'Debole';

  @override
  String get pathTrace_levelVeryWeak => 'Scarso';

  @override
  String get pathTrace_waiting => 'Inviata. In attesa che torni.';

  @override
  String get pathTrace_notSent => 'Non inviata';

  @override
  String get pathTrace_showOnMap => 'Mostra sulla mappa';

  @override
  String get repeaterPing_pinging => 'Ping in corso…';

  @override
  String get repeaterPing_again => 'Ripeti il ping';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Una traccia richiede codici ripetitore da 1 o 2 byte. Questo percorso è scritto in codici da $width byte.';
  }

  @override
  String get pathTrace_notSentRefused =>
      'La radio non ha accettato la traccia.';

  @override
  String get pathTrace_notSentOffline => 'Non connesso alla radio.';

  @override
  String get pathTrace_tracing => 'Tracciamento…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Tentativo $n di $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Nuovo tentativo';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Ancora nessuna risposta. Ogni ripetitore invia una traccia una sola volta, quindi basta un momento di traffico per perderla.';

  @override
  String get pathTrace_reached => 'Raggiunto';

  @override
  String get pathTrace_noAnswer => 'Nessuna risposta';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · primo tentativo';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · tentativo $n';
  }

  @override
  String get pathTrace_cameLate =>
      'È tornata dopo che i tentativi erano stati abbandonati.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tentativi',
      one: '1 tentativo',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Andata e ritorno.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'Il collegamento più debole è da $from a $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'La traccia non è tornata.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'La traccia non è tornata, nemmeno sul secondo miglior percorso di Pathfinder.';

  @override
  String get pathTrace_again => 'Traccia di nuovo';

  @override
  String get pathTrace_changeWay => 'Cambia percorso';

  @override
  String get contacts_pathTrace => 'Traccia Percorso';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_showOnMap => 'Mostra sulla mappa';

  @override
  String get contacts_repeaterPathTrace => 'Traccia percorso al ripetitore';

  @override
  String get contacts_repeaterPing => 'Ripetitore ping';

  @override
  String get contacts_roomPathTrace =>
      'Traccia del percorso al server della stanza';

  @override
  String get contacts_roomPing => 'Ping al server della stanza';

  @override
  String get contacts_chatTraceRoute => 'Traccia percorso path';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Traccia percorso verso $name';
  }

  @override
  String get contacts_clipboardEmpty => 'La clipboard è vuota.';

  @override
  String get contacts_invalidAdvertFormat => 'Dati di contatto non validi';

  @override
  String get contacts_contactImported => 'Il contatto è stato importato.';

  @override
  String get contacts_contactImportFailed =>
      'Contatto non importato con successo.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name è già nei tuoi contatti.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Annuncio Zero Hop';

  @override
  String get contacts_floodAdvert => 'Annuncio alluvionale';

  @override
  String get contacts_copyAdvertToClipboard => 'Copia Annuncio negli Appunti';

  @override
  String get contacts_addContactFromClipboard =>
      'Aggiungere contatto dalla clipboard';

  @override
  String get contacts_ShareContactZeroHop =>
      'Condividi contatto tramite annuncio';

  @override
  String get contacts_shareByAdvertFailed =>
      'La radio non ha potuto condividere questo contatto. Prima deve sentire il suo annuncio.';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Inviato contatto tramite annuncio.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Invio del contatto non riuscito.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Copia dell\'annuncio nella Clipboard non riuscita.';

  @override
  String get contacts_addContact => 'Aggiungi contatto';

  @override
  String get notification_activityTitle => 'Attività MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'messaggi',
      one: 'messaggio',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'messaggi del canale',
      one: 'messaggio del canale',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nuovi nodi',
      one: 'nuovo nodo',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Nuovo $contactType scoperto';
  }

  @override
  String get notification_receivedNewMessage => 'Nuovo messaggio ricevuto';

  @override
  String get settings_gpxExportRepeaters =>
      'Esporta ripetitori / server di stanza in GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Esporta ripetitori / roomserver con una posizione in un file GPX.';

  @override
  String get settings_gpxExportContacts => 'Esporta compagni in GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Esporta i compagni con una posizione in un file GPX.';

  @override
  String get settings_gpxExportAll => 'Esporta tutti i contatti in GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Esporta tutti i contatti con una posizione in un file GPX.';

  @override
  String get settings_gpxExportSuccess =>
      'Esportazione del file GPX completata con successo.';

  @override
  String get settings_gpxExportNoContacts => 'Nessun contatto da esportare.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Non supportato sul tuo dispositivo/Sistema Operativo';

  @override
  String get settings_gpxExportError =>
      'Si è verificato un errore durante l\'esportazione.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Posizioni del server ripetitore e della stanza';

  @override
  String get settings_gpxExportChat => 'Posizioni dei compagni';

  @override
  String get settings_gpxExportAllContacts => 'Tutte le posizioni dei contatti';

  @override
  String get settings_gpxExportShareText => 'Dati mappa esportati da MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax esportazione dati mappa GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Ripetitori vicini';

  @override
  String get channelLoad_title => 'Carico del canale su questa radio';

  @override
  String get channelLoad_measuring => 'Misurazione, circa 2 minuti...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% occupato · $errors% errori';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'Informazioni su questo elenco';

  @override
  String get nearbyHelp_intro =>
      'I ripetitori che la tua radio sente direttamente, e quali di loro possono sentirti. I tuoi messaggi entrano nella rete mesh attraverso uno di questi.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Chiede a ogni ripetitore a portata di rispondere. Quelli che rispondono possono sentirti in questo momento. Un ripetitore risponde al massimo 4 volte ogni 2 minuti.';

  @override
  String get nearbyHelp_listHead => 'L\'elenco';

  @override
  String get nearbyHelp_answered =>
      'Ha risposto all\'ultimo Discover: ti sente.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Ha risposto a un Discover precedente, non all\'ultimo.';

  @override
  String get nearbyHelp_heardOnly =>
      'Solo sentito: la tua radio lo sente, ma non ha risposto.';

  @override
  String get nearbyHelp_shared =>
      'Sentito tramite un codice corto condiviso da più contatti. Il nome in corsivo è il più vicino tra loro. Tocca la riga per vederli tutti.';

  @override
  String get nearbyHelp_location => 'La sua posizione è nota.';

  @override
  String get nearbyHelp_regions =>
      'Le regioni che ripete, chieste dopo un Discover avviato da te.';

  @override
  String get nearbyHelp_up =>
      'Salita: quanto bene ti ha sentito. SNR in dB, più alto è meglio.';

  @override
  String get nearbyHelp_down =>
      'Discesa: quanto bene lo senti tu. SNR in dB, più alto è meglio.';

  @override
  String get nearbyHelp_tap => 'Tocca un ripetitore per accedervi.';

  @override
  String get channelLoad_helpTitle => 'Carico del canale';

  @override
  String get channelLoad_helpBusy =>
      'Occupato è la parte del tempo in cui questa radio sente il canale in uso.';

  @override
  String get channelLoad_helpTick =>
      'La barra mostra gli ultimi 5 minuti. La tacca che la attraversa mostra l\'ultima ora.';

  @override
  String get channelLoad_helpLimit =>
      'Le radio di una rete mesh non fanno a turno, quindi i pacchetti iniziano a scontrarsi molto prima che il canale sia pieno. Oltre il 25% la rete rallenta. Oltre il 40% molti messaggi vanno persi.';

  @override
  String get channelLoad_helpErrors =>
      'Gli errori sono pacchetti che questa radio ha sentito ma non è riuscita a leggere, per lo più per collisioni o segnali deboli.';

  @override
  String get channelLoad_helpHere =>
      'Tutto questo è ciò che vede la tua radio, dove si trova ora. La posizione conta: spostala e cambiano l\'elenco e il carico. Un ripetitore su una collina sente una parte più grande della rete e può essere molto più occupato.';

  @override
  String get snrIndicator_lastSeen => 'Ultimo accesso';

  @override
  String get contactsSettings_title => 'Impostazioni dei contatti';

  @override
  String get contactsSettings_autoAddTitle => 'Scoperta automatica';

  @override
  String get contactsSettings_otherTitle =>
      'Altre impostazioni relative ai contatti';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Aggiungere utenti automaticamente';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Consenti al compagno di aggiungere automaticamente gli utenti scoperti.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Aggiungere ripetitori automaticamente';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Consenti al compagno di aggiungere automaticamente i ripetitori scoperti.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Aggiungere automaticamente i server delle stanze';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Consenti al compagno di aggiungere automaticamente i server delle stanze scoperte.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Aggiungere automaticamente i sensori';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Consenti al compagno di aggiungere automaticamente i sensori scoperti';

  @override
  String get contactsSettings_overwriteOldestTitle =>
      'Sostituisci il più vecchio';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Quando l\'elenco dei contatti è pieno, il contatto più vecchio non tra i preferiti verrà sostituito.';

  @override
  String get discoveredContacts_Title => 'Contatti scoperti';

  @override
  String get discoveredContacts_noMatching => 'Nessun contatto corrispondente';

  @override
  String get listFilter_searchHint => 'Cerca...';

  @override
  String get discoveredContacts_searchHint => 'Cerca contatti scoperti';

  @override
  String get discoveredContacts_contactAdded => 'Contatto aggiunto';

  @override
  String get discoveredContacts_addContact => 'Aggiungi contatto';

  @override
  String get discoveredContacts_deleteContact => 'Elimina Contatto';

  @override
  String get discoveredContacts_deleteContactAll => 'Elimina contatti scoperti';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Sei sicuro di voler eliminare tutti i contatti scoperti?';

  @override
  String get chat_sendCooldown =>
      'Si prega di attendere un momento prima di inviare nuovamente.';

  @override
  String get chat_notConnected =>
      'Non connesso a una radio. Messaggio non inviato.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Vai al messaggio più vecchio non letto';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Quando si apre una chat con messaggi non letti, scorrete verso l\'alto fino al primo messaggio non letto, invece che al più recente.';

  @override
  String get appSettings_languageHu => 'Ungherese';

  @override
  String get appSettings_languageJa => 'Giapponese';

  @override
  String get appSettings_languageKo => 'Coreano';

  @override
  String get radioStats_screenTitle => 'Statistiche radio';

  @override
  String get radioStats_notConnected =>
      'Connettiti a un dispositivo per visualizzare le statistiche radio.';

  @override
  String get radioStats_firmwareTooOld =>
      'Le statistiche radio richiedono il firmware versione 8 o successiva.';

  @override
  String get radioStats_waiting => 'In attesa dei dati…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Livello di rumore: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Ultimo valore RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Ultimo SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Tempo di trasmissione in diretta (totale): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Tempo di trasmissione RX (totale): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Livello di rumore (dBm) misurato su campioni recenti.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Livello di rumore: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Recupero delle statistiche radio…';

  @override
  String get radioStats_settingsTile => 'Statistiche radio';

  @override
  String get radioStats_settingsSubtitle =>
      'Livello di rumore, RSSI, rapporto segnale/rumore (SNR) e tempo di trasmissione';

  @override
  String get translation_title => 'Traduzione';

  @override
  String get translation_enableTitle => 'Abilitare la traduzione';

  @override
  String get translation_enableSubtitle =>
      'Tradurre i messaggi in arrivo e consentire la traduzione preventiva prima dell\'invio.';

  @override
  String get translation_composerTitle => 'Tradurre prima di inviare';

  @override
  String get translation_composerSubtitle =>
      'Controlla lo stato predefinito dell\'icona di traduzione del compositore.';

  @override
  String get translation_targetLanguage => 'Lingua di destinazione';

  @override
  String get translation_useAppLanguage => 'Utilizza la lingua dell\'app';

  @override
  String get translation_downloadedModelLabel => 'Modello scaricato';

  @override
  String get translation_presetModelLabel =>
      'Modello predefinito di Hugging Face';

  @override
  String get translation_manualUrlLabel => 'URL del modello manuale';

  @override
  String get translation_downloadModel => 'Scarica il modello';

  @override
  String get translation_downloading => 'Inizio download...';

  @override
  String get translation_working => 'Lavoro...';

  @override
  String get translation_stop => 'Smetta';

  @override
  String get translation_mergingChunks =>
      'Unione dei frammenti scaricati in un unico file...';

  @override
  String get translation_downloadedModels => 'Modelli scaricati';

  @override
  String get translation_deleteModel => 'Elimina modello';

  @override
  String get translation_modelDownloaded => 'Modello di traduzione scaricato.';

  @override
  String get translation_downloadStopped => 'Il download è stato interrotto.';

  @override
  String translation_downloadFailed(String error) {
    return 'Download fallito: $error';
  }

  @override
  String get translation_enterUrlFirst =>
      'Inserite innanzitutto l\'URL del modello.';

  @override
  String get scanner_linuxPairingShowPin => 'Mostra PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Nascondi il PIN';

  @override
  String get scanner_linuxPairingPinTitle =>
      'PIN per l\'accoppiamento Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Inserire il codice PIN per $deviceName (lasciare vuoto se non presente).';
  }

  @override
  String get translation_messageTranslation => 'Traduzione del messaggio';

  @override
  String get translation_translateBeforeSending => 'Tradurre prima di inviare';

  @override
  String get translation_composerEnabledHint =>
      'I messaggi verranno tradotti prima di essere inviati.';

  @override
  String get translation_composerDisabledHint =>
      'Invia messaggi utilizzando la lingua originale, scritta.';

  @override
  String translation_translateTo(String language) {
    return 'Tradurre in $language';
  }

  @override
  String get translation_translationOptions => 'Opzioni di traduzione';

  @override
  String get translation_systemLanguage => 'Lingua del sistema';

  @override
  String get routing_title => 'Instradamento';

  @override
  String routing_route(String route) {
    return 'Percorso salvato: $route';
  }

  @override
  String get routing_noRoute =>
      'nessuno per ora — il prossimo messaggio va in inondazione e ne impara uno';

  @override
  String get routing_noRoutePathfinder => 'nessuno per ora';

  @override
  String get routing_auto => 'Automatico';

  @override
  String get routing_autoSubtitle =>
      'Usa il percorso salvato nella radio. Consigliato.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder attivo: prova prima i percorsi appresi';

  @override
  String get routing_flood => 'Sempre in inondazione';

  @override
  String get routing_floodSubtitle => 'Ogni messaggio va a tutta la rete mesh';

  @override
  String get routing_custom => 'Percorso personalizzato';

  @override
  String get routing_customSubtitle => 'Scegli tu i ripetitori';

  @override
  String get routing_forget => 'Azzera percorso';

  @override
  String get routing_forgetDone =>
      'Percorso azzerato. Il prossimo messaggio va in inondazione e ne impara uno nuovo.';

  @override
  String get routing_forgetDonePathfinder => 'Percorso azzerato.';

  @override
  String get routing_pathfinder => 'Cosa sa Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Ripetitori che sentono te e questo contatto, e percorsi appresi di andata e ritorno';

  @override
  String get path_direct => 'Diretto — nessun ripetitore';

  @override
  String get path_directSubtitle =>
      'Solo se il contatto sente direttamente questa radio';

  @override
  String get chat_kindFlood => 'inondazione';

  @override
  String get chat_kindDirect => 'diretto';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'salti',
      one: 'salto',
    );
    return 'percorso ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'In coda';

  @override
  String get chat_channelNoSign =>
      'Inviato · nessun segno di chi l\'ha ricevuto';

  @override
  String chat_sentByItsClock(String time) {
    return 'inviato $time secondo l\'orologio del mittente';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'La radio di $name invia codici ripetitore corti (1 byte). Pathfinder non può apprendere percorsi verso questo contatto finché la sua radio non usa codici da 2 byte.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Invio · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Nuovo tentativo · $kind · tentativo $attempt di $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Ricevuto · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Ricevuto al tentativo $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Ricevuto in ritardo · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Ricevuto · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'tentativi',
      one: 'tentativo',
    );
    return 'Fallito dopo $attempts $_temp0 · tocca per reinviare';
  }

  @override
  String get chat_statusFailedShort => 'Fallito · tocca per reinviare';

  @override
  String get chat_resending => 'Reinvio';

  @override
  String get pathfinderHelp_title => 'Cosa fa Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'La tua radio ricorda un percorso per ogni contatto. Quando un messaggio su quel percorso fallisce, MeshTrax lo manda in inondazione a tutta la rete mesh. Pathfinder ascolta tutto ciò che la radio sente: annunci dei ripetitori, conversazioni nei canali, messaggi di altre persone. Da tutto questo costruisce una mappa di quali ripetitori si sentono tra loro, quali sentono te e quali sentono ciascuno dei tuoi contatti.';

  @override
  String get pathfinderHelp_how =>
      'Quando invii un messaggio, Pathfinder prova prima il suo percorso migliore, poi il secondo migliore, e ricorre all\'inondazione solo come ultima risorsa. Un\'icona percorso ambra indica un messaggio partito su un percorso di Pathfinder.';

  @override
  String get pathfinderHelp_learning =>
      'Ha bisogno di tempo. Una mappa appena creata non sa nulla, quindi all\'inizio i tuoi messaggi usano l\'inondazione finché non impara un percorso. Dopo qualche ora di ascolto nello stesso luogo comincia a proporre percorsi, e ogni consegna o fallimento gli insegna qualcosa in più. Il primo giorno non aspettarti molto, e ogni volta che ti sposti in un posto nuovo tornerà a rendere meno.';

  @override
  String get pathfinderHelp_discover =>
      'Quando non è sicuro di quali ripetitori possano sentirti qui, Pathfinder invia un breve Discover (al massimo uno ogni 10 minuti, e solo dopo un invio fallito) e, se la tua radio ha il GPS, ricorda su questo telefono quali ripetitori ti hanno sentito in ogni zona di circa 500 m, mai la tua posizione esatta.';

  @override
  String get pathfinderHelp_off =>
      'Se disattivi Pathfinder, la radio instrada i messaggi esattamente come prima.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Non mostrare più';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Apprende percorsi da tutto ciò che la radio sente e prova prima i migliori quando invii un DM. Un\'icona percorso ambra indica un messaggio inviato su un percorso di Pathfinder.';

  @override
  String get map_routeAndTrace => 'Percorso e traccia';

  @override
  String get map_pathfinderTrace => 'Traccia andata e ritorno';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Andata sul miglior percorso di Pathfinder, ritorno sul suo miglior percorso di ritorno';

  @override
  String get map_routeBackMirrored =>
      'Nessun percorso di ritorno ancora noto — si torna per la stessa strada';

  @override
  String get map_traceHelpTitle => 'Pulsanti della traccia percorso';

  @override
  String get map_traceHelpCustom => 'Scrivi o scegli tu i ripetitori.';

  @override
  String get map_traceHelpRun =>
      'Invia una traccia lungo i ripetitori toccati, solo andata.';

  @override
  String get map_traceHelpThereAndBack => 'Andata e ritorno';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Invia la traccia all\'andata, poi al ritorno sugli stessi ripetitori in ordine inverso.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder sceglie il percorso migliore attraverso gli ultimi due ripetitori toccati, e il percorso migliore per tornare da te. Il risultato insegna a Pathfinder quali collegamenti funzionano davvero. Servono due ripetitori toccati.';

  @override
  String get map_traceHelpRemoveLast =>
      'Toglie l\'ultimo ripetitore dal percorso.';

  @override
  String get map_traceHelpCancel =>
      'Interrompe la costruzione della traccia. Mostrato prima di toccare qualsiasi ripetitore.';

  @override
  String get chat_resendingByRoute => 'Reinvio tramite il percorso impostato';

  @override
  String get room_mute => 'Silenzia stanza';

  @override
  String get room_unmute => 'Riattiva stanza';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'membro';

  @override
  String get room_roleReadOnly => 'sola lettura';

  @override
  String room_clockOff(int minutes) {
    return 'L\'orologio della stanza è sfasato di circa $minutes min — gli orari dei messaggi possono essere errati';
  }

  @override
  String get room_fixClock => 'Correggi orologio';

  @override
  String get room_clockSyncSent =>
      'Sincronizzazione orologio inviata alla stanza';

  @override
  String get room_readOnlyNotice =>
      'Sola lettura: la stanza non ha accettato la tua password, i tuoi messaggi non raggiungeranno gli altri membri.';

  @override
  String get room_postAnnouncement => 'Pubblica annuncio';

  @override
  String get room_postAnnouncementSubtitle =>
      'Invia un messaggio della stanza stessa a tutti i membri';

  @override
  String get room_announcementSent => 'Annuncio pubblicato';

  @override
  String get room_announcementFailed =>
      'Pubblicazione dell\'annuncio non riuscita';

  @override
  String get room_users => 'Utenti della stanza';

  @override
  String get room_usersSubtitle => 'Vedi gli admin e assegna i ruoli';

  @override
  String get room_usersAdminsNote =>
      'La stanza elenca solo i suoi admin. I membri con la password della stanza non compaiono.';

  @override
  String get room_usersLoadFailed =>
      'Impossibile caricare l\'elenco degli admin';

  @override
  String get room_setUserRole => 'Assegna ruolo';

  @override
  String get room_removeAccess => 'Rimuovi accesso';

  @override
  String get room_removeOnlyUnknown =>
      'Questo utente non è nei tuoi contatti: può solo essere rimosso, non modificato.';

  @override
  String get room_roleUpdated => 'Ruolo aggiornato';

  @override
  String get room_roleUpdateFailed => 'Cambio ruolo non riuscito';

  @override
  String get room_postsStored => 'Messaggi memorizzati';

  @override
  String get room_postsDelivered => 'Messaggi consegnati';

  @override
  String get room_reloadPosts => 'Ricarica messaggi recenti';

  @override
  String get room_reloadPostsExplain =>
      'Chiede alla stanza di inviare di nuovo i messaggi recenti (ne conserva fino a 32). Ti verrà chiesta la password della stanza. I messaggi già presenti restano.';

  @override
  String get room_reloadFailed =>
      'Impossibile ripristinare la stanza sulla radio';

  @override
  String get companionCli_title => 'Riga di comando';

  @override
  String get companionCli_settingsSubtitle =>
      'Digita comandi di testo per questa radio';

  @override
  String get companionCli_rebooting => 'Riavvio della radio…';

  @override
  String get companionCli_cancelled => 'Annullato';

  @override
  String get companionCli_poweringOff => 'Spegnimento della radio…';

  @override
  String get companionCli_noReply => 'Nessuna risposta dalla radio. Riprova.';

  @override
  String get companionCli_powerOffTitle => 'Spegnere la radio?';

  @override
  String get companionCli_powerOffBody =>
      'Resta spenta finché non premi il suo pulsante o la colleghi all\'alimentazione.';

  @override
  String get companionCli_powerOff => 'Spegni';

  @override
  String get companionCli_quickBoard => 'Scheda';

  @override
  String get companionCli_quickWifiStatus => 'Stato WiFi';

  @override
  String get companionCli_quickWifiAddress => 'Indirizzo WiFi';

  @override
  String get companionCli_helpBoard =>
      'Mostra produttore e modello della scheda.';

  @override
  String get companionCli_helpReboot => 'Riavvia la radio.';

  @override
  String get companionCli_helpPowerOff => 'Spegne la radio.';

  @override
  String get companionCli_helpSetPin =>
      'Imposta il PIN di associazione Bluetooth. Si applica dopo un riavvio.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Imposta le ore da aggiungere a UTC per l\'orologio sullo schermo della radio (da -12 a +14).';

  @override
  String get companionCli_helpSetTx =>
      'Imposta la potenza di trasmissione in dBm. Si applica subito.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Imposta la soglia di interferenza in dB. 0 disattiva il rilevamento delle interferenze.';

  @override
  String get companionCli_helpSetCad =>
      'Ascolta se ci sono altre radio prima di trasmettere (rilevamento di attività sul canale).';

  @override
  String get companionCli_helpSetRxGain =>
      'Guadagno di ricezione potenziato, sulle radio SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Byte per ripetitore in un percorso: 0 = 1 byte, 1 = 2 byte, 2 = 3 byte.';

  @override
  String get companionCli_helpWifiStatus =>
      'Mostra se la radio è connessa alla rete WiFi.';

  @override
  String get companionCli_helpWifiIp =>
      'Mostra l\'indirizzo della radio sulla rete WiFi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Imposta il nome della rete WiFi. Si applica dopo un riavvio.';

  @override
  String get companionCli_helpWifiPwd =>
      'Imposta la password WiFi. Si applica dopo un riavvio.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Attiva (1) o disattiva (0) il WiFi. Si applica dopo un riavvio.';

  @override
  String get companionCli_helpWifiClear =>
      'Dimentica la rete WiFi. Si applica dopo un riavvio.';

  @override
  String get companionCli_remoteNoReply =>
      'Nessuna risposta. L\'altra radio richiede il firmware 1.18 o successivo e deve permetterti di usare la sua riga di comando.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Inviato. Una radio non risponde a un riavvio o a uno spegnimento.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name ha provato a usare la riga di comando della tua radio: «$command». Non è stato consentito.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Ha provato a usare la riga di comando della tua radio: «$command». Non è stato consentito.';
  }

  @override
  String get contact_remoteCli => 'Consenti riga di comando remota';

  @override
  String get contact_remoteCliSubtitle =>
      'Permette a questo contatto di eseguire comandi sulla tua radio';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Lasciare che $name controlli la tua radio?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name potrà cambiare le impostazioni della tua radio, leggere la tua password WiFi, rinominare la radio e riavviarla o spegnerla. Consentilo solo a qualcuno di cui ti fidi completamente.';
  }

  @override
  String get contact_remoteCliAllow => 'Consenti';

  @override
  String get connection_secondApp =>
      'Un\'altra app è connessa a questa radio. Messaggi e impostazioni possono confondersi. Chiudi l\'altra app.';

  @override
  String get wifi_title => 'WiFi';

  @override
  String get wifi_settingsSubtitle => 'Rete, password e connessione';

  @override
  String get wifi_use => 'Usa WiFi';

  @override
  String get wifi_networkName => 'Nome rete';

  @override
  String get wifi_password => 'Password';

  @override
  String get wifi_passwordUnchanged => 'Invariata';

  @override
  String get wifi_showPassword => 'Mostra password';

  @override
  String get wifi_nameMissing => 'Inserisci il nome della rete';

  @override
  String get wifi_nameTooLong =>
      'Il nome della rete è troppo lungo (massimo 32 byte)';

  @override
  String get wifi_passwordTooLong =>
      'La password è troppo lunga (massimo 63 byte)';

  @override
  String get wifi_savedRestart =>
      'Salvato. Le modifiche al WiFi si applicano dopo il riavvio della radio.';

  @override
  String get wifi_forget => 'Dimentica rete';

  @override
  String get wifi_forgetConfirm =>
      'Dimenticare questa rete WiFi? La radio smetterà di usare il WiFi dopo il riavvio.';

  @override
  String wifi_notAccepted(String reply) {
    return 'La radio non l\'ha accettato: $reply';
  }

  @override
  String get wifi_noReply => 'Nessuna risposta dalla radio. Riprova.';

  @override
  String get wifi_restartTitle => 'Riavviare la radio?';

  @override
  String get wifi_later => 'Più tardi';

  @override
  String get wifi_loadFailed =>
      'Impossibile leggere le impostazioni WiFi dalla radio.';

  @override
  String wifi_connectedTo(String address) {
    return 'Connesso · $address';
  }

  @override
  String get wifi_notConnected => 'Non connesso al WiFi';

  @override
  String wifi_portNote(int port) {
    return 'Le app sulla stessa rete possono connettersi sulla porta $port';
  }

  @override
  String get wifi_connectOverWifi => 'Connetti tramite WiFi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax si disconnetterà da questa radio e aprirà la schermata TCP con $address, porta $port già compilati. Lì tocca Connetti.';
  }

  @override
  String get wifi_noteRestart =>
      'Le modifiche si applicano dopo il riavvio della radio.';

  @override
  String get wifi_noteSecurity =>
      'Chiunque sulla tua rete WiFi può connettersi alla radio sulla porta 5000. Non serve alcuna password.';

  @override
  String get wifi_noteBattery =>
      'Il WiFi tiene sveglia la radio, quindi la batteria si scarica più in fretta.';

  @override
  String get wifi_noteWrongPassword =>
      'Se la password è sbagliata, la radio riprova ogni pochi secondi. Il Bluetooth continua a funzionare.';

  @override
  String get room_selfDemoteWarning =>
      'Stai cambiando il tuo stesso accesso. Se rinunci al ruolo di admin, solo la console della stanza può restituirtelo.';

  @override
  String get scanner_offlineMaps => 'Mappe offline';

  @override
  String get appSettings_offlineMaps => 'Mappe offline';

  @override
  String get appSettings_offlineMapsNone => 'Nessuna scaricata';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regioni',
      one: '1 regione',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aree di carte nautiche',
      one: '1 area di carte nautiche',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiornamenti disponibili',
      one: '1 aggiornamento disponibile',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Scarica solo con Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'I download attendono il Wi‑Fi';

  @override
  String get offlineMaps_title => 'Mappe offline';

  @override
  String get offlineMaps_tabMaps => 'Mappe';

  @override
  String get offlineMaps_tabCharts => 'Carte nautiche';

  @override
  String get offlineMaps_chartsNotice => 'Non per la navigazione · Perché?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Suggerimento · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Aree di carte per costa';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aree',
      one: '1 area',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Scaricate: $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Selezionate: $count';
  }

  @override
  String get offlineMaps_selectAll => 'Seleziona tutto';

  @override
  String get offlineMaps_clearSelection => 'Cancella';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Anche in $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Non ancora disponibile';

  @override
  String get offlineMaps_chartsHint =>
      'Le carte nautiche NOAA si scelgono per costa, nella scheda Carte nautiche.';

  @override
  String offlineMaps_chartsName(String area) {
    return 'Carte nautiche NOAA $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aree',
      one: '1 area',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Scaricate';

  @override
  String get offlineMaps_refresh => 'Cerca nuove mappe';

  @override
  String get offlineMaps_loading => 'Caricamento delle mappe disponibili…';

  @override
  String get offlineMaps_serverError =>
      'Impossibile raggiungere il server delle mappe';

  @override
  String get offlineMaps_unavailable => 'Nessuna mappa ancora disponibile';

  @override
  String get offlineMaps_unavailableHint => 'Riprova più tardi.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Nessuna carta nautica NOAA ancora disponibile';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Elenco del $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Aggiorna MeshTrax per avere le mappe più recenti.';

  @override
  String get offlineMaps_world => 'Mondo';

  @override
  String get offlineMaps_suggested => 'Suggerimenti';

  @override
  String get offlineMaps_regions => 'Regioni';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regioni in $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count all\'interno';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size di mappe offline su questo dispositivo';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size di mappe offline sulla scheda SD';
  }

  @override
  String get offlineMaps_storeOn => 'Salva le mappe su';

  @override
  String get offlineMaps_storeOnCard => 'Scheda SD';

  @override
  String get offlineMaps_storeOnPhone => 'Questo telefono';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size liberi';
  }

  @override
  String get offlineMaps_cardNotIn => 'Non è nel telefono';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Spostamento delle mappe sulla scheda SD: $done di $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Spostamento delle mappe su questo telefono: $done di $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Le mappe sono copiate. Chiudi MeshTrax e riaprilo per finire di spostarle.';

  @override
  String get offlineMaps_moveWaiting =>
      'Le mappe sono copiate. Per finire di spostarle, lascia che i download delle mappe finiscano o annullali, poi chiudi MeshTrax e riaprilo.';

  @override
  String get offlineMaps_moveReopen =>
      'Chiudi MeshTrax e riaprilo per salvare le mappe su questo telefono.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Spazio insufficiente per spostare le mappe: servono $needed, liberi $free.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Spazio insufficiente per scaricare: servono $needed, liberi $free.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Lo spostamento delle mappe si è interrotto: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'La scheda SD con le tue mappe non è nel telefono. Rimettila e riapri MeshTrax, oppure salva le mappe su questo telefono.';

  @override
  String get offlineMaps_cardTakenOut =>
      'La scheda SD con le tue mappe è stata rimossa. Rimettila, poi chiudi MeshTrax e riaprilo.';

  @override
  String get offlineMaps_cardBack =>
      'La scheda SD è di nuovo inserita. Chiudi MeshTrax e riaprilo per usarne le mappe.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'I download attendono: la scheda SD con le tue mappe non è inserita.';

  @override
  String offlineMaps_updates(int count) {
    return 'Aggiornamenti ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Aggiorna tutto ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Download in corso';

  @override
  String get offlineMaps_update => 'Aggiorna';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Scaricato il $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Aggiornamento disponibile';

  @override
  String get offlineMaps_otherFiles => 'Altri file di mappa';

  @override
  String get offlineMaps_emptyTitle => 'Ancora nessuna mappa offline';

  @override
  String get offlineMaps_emptyBody =>
      'Scarica una regione per usare la mappa senza connessione.';

  @override
  String get offlineMaps_findMaps => 'Trova mappe';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Libera $size. Potrai scaricarlo di nuovo più tardi.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Libera $size. Non è nel catalogo delle mappe, quindi non si può scaricare di nuovo.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return 'Eliminato: $name';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done di $total';
  }

  @override
  String get offlineMaps_kindMap => 'Mappa';

  @override
  String get offlineMaps_kindMapDetail =>
      'Strade, sentieri e luoghi OpenStreetMap';

  @override
  String get offlineMaps_kindContours => 'Curve di livello';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Linee di quota, usate anche per la linea di vista';

  @override
  String get offlineMaps_kindUsgs => 'Mappa topografica USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Sentieri, corsi d\'acqua, riserve';

  @override
  String get offlineMaps_kindTerrain => 'Ombreggiatura del rilievo';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Colline e montagne, ombreggiate sotto la mappa';

  @override
  String get offlineMaps_kindCharts => 'Carte nautiche NOAA';

  @override
  String get offlineMaps_usOnly => 'Solo Stati Uniti';

  @override
  String offlineMaps_download(String size) {
    return 'Scarica ($size)';
  }

  @override
  String get offlineMaps_downloadTotal => 'Scarica';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Download pesante ($size). Usa il Wi‑Fi e tieni il dispositivo in carica.';
  }

  @override
  String get offlineMaps_waiting => 'In attesa…';

  @override
  String get offlineMaps_checking => 'Verifica del download…';

  @override
  String get offlineMaps_retrying => 'Nuovo tentativo…';

  @override
  String offlineMaps_failed(String error) {
    return 'Download non riuscito: $error';
  }

  @override
  String get offlineMaps_pause => 'Pausa';

  @override
  String get offlineMaps_resume => 'Riprendi';

  @override
  String get offlineMaps_deleteRegion => 'Elimina regione';

  @override
  String get offlineMaps_notInCatalogue => 'Non disponibile per questa regione';

  @override
  String get offlineMaps_notificationRunning => 'Download in corso';

  @override
  String get offlineMaps_notificationPaused => 'Download in pausa';

  @override
  String get offlineMaps_notificationFailed => 'Download non riuscito';

  @override
  String get map_notForNavigation => 'Non per la navigazione';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax disegna queste carte dai dati NOAA per aiutarti a vedere l\'acqua intorno alle tue radio e a pianificare. Non sono carte ufficiali. Non usarle per navigare.';

  @override
  String get map_chartsNoticeWhy => 'Perché:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Diventano obsolete. NOAA corregge continuamente le sue carte; una carta scaricata resta com\'è finché non la aggiorni in Mappe offline.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Omettono delle cose. Molti simboli, settori dei fari e note non vengono disegnati, e alcune etichette compaiono solo ingrandendo.';

  @override
  String get map_chartsNoticePositions =>
      'Le posizioni possono essere sbagliate o vecchie. Il GPS può sbagliare di 10 m (30 ft) o più, e un nodo si trova solo dove ha comunicato l\'ultima volta.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax non è un plotter cartografico certificato.';

  @override
  String get map_chartsNoticeUse =>
      'Per navigare, usa carte NOAA ufficiali e aggiornate (cartacee, o ENC NOAA in un plotter cartografico certificato) con gli ultimi Avvisi ai naviganti.';

  @override
  String get map_downloadForDetail =>
      'Scarica una regione per vedere i dettagli';

  @override
  String get map_noCharts => 'Nessuna carta qui';

  @override
  String get map_myLocation => 'La mia posizione';

  @override
  String get map_zoomIn => 'Ingrandisci';

  @override
  String get map_zoomOut => 'Riduci';

  @override
  String get gps_on => 'GPS attivo';

  @override
  String get gps_off => 'GPS spento';

  @override
  String get gps_noPosition =>
      'Ancora nessuna posizione. All\'aperto, la prima può richiedere qualche minuto.';

  @override
  String get gps_position => 'Posizione';

  @override
  String get gps_altitude => 'Altitudine';

  @override
  String get gps_turnOnTitle => 'Attivare il GPS?';

  @override
  String get gps_turnOnBody =>
      'Il GPS della radio è spento. Un fix può richiedere qualche minuto.';

  @override
  String get gps_turnOn => 'Attiva';

  @override
  String get gps_notNow => 'Non ora';

  @override
  String get map_zoomInForCharts => 'Ingrandisci per vedere le tue carte';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Scarica $region · $size';
  }

  @override
  String get mapLayers_title => 'Livelli mappa';

  @override
  String get mapLayers_mapType => 'Tipo di mappa';

  @override
  String get mapLayers_standard => 'Standard';

  @override
  String get mapLayers_usgs => 'Topografica USGS';

  @override
  String get mapLayers_charts => 'Carte nautiche';

  @override
  String get mapLayers_notDownloaded => 'Non scaricata';

  @override
  String get mapLayers_details => 'Dettagli mappa';

  @override
  String get mapLayers_contours => 'Curve di livello';

  @override
  String get mapLayers_hillShading => 'Ombreggiatura del rilievo';

  @override
  String get mapLayers_places => 'Luoghi';

  @override
  String get mapLayers_parks => 'Parchi';

  @override
  String get mapLayers_dark => 'Mappa scura';

  @override
  String get mapLayers_downloadedAreas => 'Aree scaricate';

  @override
  String get mapLayers_nodes => 'Nodi';

  @override
  String get mapLayers_pins => 'Segnaposti';

  @override
  String get mapLayers_guessed => 'Posizioni stimate';

  @override
  String get mapLayers_moreFilters => 'Altri filtri';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Ultimo accesso, prefisso chiave, sovrapposizioni';

  @override
  String get map_legend => 'Legenda';

  @override
  String get scanner_map => 'Mappa';

  @override
  String get structured_openMap => 'Apri mappa';

  @override
  String get structured_addToCalendar => 'Aggiungi al calendario';

  @override
  String get structured_details => 'Dettagli';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Evento';

  @override
  String get structured_notice => 'Avviso';

  @override
  String get structured_repeaterStatus => 'Stato dei ripetitori';

  @override
  String get repeaterStatus_stateCritical => 'critico';

  @override
  String get repeaterStatus_stateVeryLow => 'molto basso';

  @override
  String get repeaterStatus_stateLow => 'basso';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'in attesa del suo annuncio';

  @override
  String get repeaterStatus_unreachable => 'irraggiungibile';

  @override
  String get repeaterStatus_noReading => 'nessuna lettura';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'ripetizione attiva';

  @override
  String get repeaterStatus_repeatOff => 'ripetizione disattivata';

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
    return '$count g';
  }

  @override
  String repeaterStatus_ago(String time) {
    return '$time fa';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'prossima interrogazione tra $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count interrogazioni perse',
      one: '$count interrogazione persa',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'era $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'ultimo livello $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'per $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'lettura $value ignorata';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Pagina $page di $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Solo simulazione';

  @override
  String get structured_allDay => 'Tutto il giorno';

  @override
  String get structured_calendarFailed => 'Impossibile aprire il calendario';

  @override
  String get structured_today => 'Oggi';

  @override
  String get structured_tomorrow => 'Domani';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tra $count giorni',
      one: 'Tra 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Passato';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Giorno $day di $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni',
      one: '1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Data di fine';

  @override
  String get dialog_eventSameDay => 'Stesso giorno';

  @override
  String get structured_map => 'Mappa';

  @override
  String get structured_navigate => 'Indicazioni';

  @override
  String get route_otherApp => 'Apri in un’altra app';

  @override
  String get navigate_otherApp => 'Altra app';

  @override
  String get navigate_showDownload => 'Mostra download';

  @override
  String get navigate_pickStart => 'Scegli partenza';

  @override
  String navigate_routingMissing(String region) {
    return 'Gli itinerari offline per $region non sono su questo telefono.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'Il download è di $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Per questa zona non ci sono ancora itinerari offline.';

  @override
  String get navigate_noPosition =>
      'Nessuna posizione GPS. Scegli una partenza sulla mappa o usa un’altra app.';

  @override
  String get structured_channel => 'Canale';

  @override
  String get structured_contact => 'Contatto';

  @override
  String get structured_room => 'Stanza';

  @override
  String get structured_repeater => 'Ripetitore';

  @override
  String get structured_sensor => 'Sensore';

  @override
  String get structured_joinChannel => 'Unisciti al canale';

  @override
  String get structured_addContact => 'Aggiungi contatto';

  @override
  String get structured_addRoom => 'Aggiungi stanza';

  @override
  String get structured_addRepeater => 'Aggiungi ripetitore';

  @override
  String get structured_addSensor => 'Aggiungi sensore';

  @override
  String get structured_open => 'Apri chat';

  @override
  String get structured_added => 'Aggiunto';

  @override
  String get tray_add => 'Aggiungi';

  @override
  String get tray_myLocation => 'La mia posizione';

  @override
  String get tray_pointOnMap => 'Punto sulla mappa';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Evento';

  @override
  String get tray_notice => 'Avviso';

  @override
  String get tray_noRadioPosition =>
      'La tua radio non ha ancora una posizione. Scegline una sulla mappa.';

  @override
  String get location_sendPositionOnly => 'Solo la posizione';

  @override
  String get location_sendWithMotion =>
      'Posizione, direzione, velocità e altitudine';

  @override
  String get location_time => 'Data e ora';

  @override
  String get location_timeNow => 'Adesso';

  @override
  String get location_motionNotKnown =>
      'Direzione e velocità non sono ancora note';

  @override
  String get add_title => 'Nuovo canale o contatto';

  @override
  String get add_or => 'Oppure';

  @override
  String get add_hashtagRow => 'Unisciti a un canale hashtag';

  @override
  String get add_hashtagRowHelp => 'Scrivi il suo nome dopo il #';

  @override
  String get add_keyRow => 'Inserisci un nome e una chiave';

  @override
  String get add_keyRowHelp =>
      'La chiave segreta di un canale, o la chiave pubblica di un contatto';

  @override
  String get add_name => 'Nome';

  @override
  String get add_key => 'Chiave';

  @override
  String get add_keyInvalid =>
      'La chiave di un canale ha 32 caratteri, quella di un contatto 64.';

  @override
  String get add_typePerson => 'Persona';

  @override
  String get add_box => 'Incolla o scrivi';

  @override
  String get add_boxHint =>
      'Un link meshcore://, <key:type:name>, un #hashtag o una chiave';

  @override
  String get add_paste => 'Incolla';

  @override
  String get add_clipboardEmpty => 'Non c\'è niente da incollare.';

  @override
  String get add_unreadableTitle => 'Ancora niente da aggiungere';

  @override
  String get add_unreadable =>
      'Per un contatto: un link meshcore://, <key:type:name>, una scheda contatto o una chiave di 64 caratteri. Per un canale: un link meshcore://, un #hashtag, o una chiave segreta di 32 caratteri con il suo nome.';

  @override
  String get add_contactName => 'Nome (facoltativo)';

  @override
  String get add_scanInstructions =>
      'Scansiona il codice QR di un contatto o di un canale';

  @override
  String get add_scanUnreadable =>
      'Quel codice QR non è né un contatto né un canale.';

  @override
  String get copy_link => 'Copia link';

  @override
  String get copy_asText => 'Copia come testo';

  @override
  String get share_asText => 'Come testo';

  @override
  String get dialog_insert => 'Inserisci';

  @override
  String get dialog_eventTitle => 'Titolo';

  @override
  String get dialog_eventDate => 'Data';

  @override
  String get dialog_eventStart => 'Inizio';

  @override
  String get dialog_eventEnd => 'Fine';

  @override
  String get dialog_eventNoEnd => 'Nessun orario di fine';

  @override
  String get dialog_eventPlace => 'Luogo (facoltativo)';

  @override
  String get dialog_pickOnMap => 'Scegli sulla mappa';

  @override
  String get dialog_sosTitle => 'Invia SOS';

  @override
  String get dialog_sosText => 'Cosa è successo?';

  @override
  String get sos_alsoPublic => 'Invia anche su Public';

  @override
  String get sos_alsoPublicHint =>
      'Chiunque a portata può leggerlo, con la tua posizione. Inviato una volta.';

  @override
  String get sos_askingRadio => 'Richiesta della posizione alla radio…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Posizione della radio delle $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Nessuna nuova posizione. Ultima nota: $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Ultima posizione nota, età sconosciuta.';

  @override
  String get sos_positionTyped =>
      'La tua posizione: ogni ripetizione la invia.';

  @override
  String get sos_repeats =>
      'Si ripete ogni 2 min con la tua posizione finché non annulli; ogni 5 min dopo un «Ricevuto».';

  @override
  String get sos_publicOnce => 'In Public parte una volta.';

  @override
  String get sos_traxOnly => 'Modalità TRAX: lo sentono solo le radio TRAX.';

  @override
  String sos_replacesOther(String chat) {
    return 'Questo annulla il tuo SOS in $chat.';
  }

  @override
  String get sos_active => 'Il tuo SOS è attivo';

  @override
  String sos_lastSent(String time) {
    return 'Ultimo invio $time';
  }

  @override
  String get sos_waitingForRadio => 'In attesa della radio per inviarlo';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Ricevuto ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Ancora nessun «Ricevuto»';

  @override
  String get sos_cancel => 'Annulla SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Tutti in $chat ricevono «SOS cancelled».';
  }

  @override
  String get sos_keep => 'Mantieni SOS';

  @override
  String get sos_cancelPending =>
      'SOS annullato. Parte quando la radio si connette.';

  @override
  String sos_stopped(String time) {
    return 'SOS fermato alla chiusura di MeshTrax. Ultimo invio $time.';
  }

  @override
  String get sos_sendAgain => 'Invia di nuovo';

  @override
  String get sos_gotIt => 'Ricevuto';

  @override
  String sos_updated(String time) {
    return 'Aggiornato $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Annullato $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Inviato $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Il tuo SOS è attivo · ultimo invio $time';
  }

  @override
  String get sos_activeWaiting => 'Il tuo SOS è attivo · in attesa della radio';

  @override
  String get sos_stoppedSendAgain => 'Il tuo SOS si è fermato · Invia di nuovo';

  @override
  String get sos_cancelledWaiting => 'SOS annullato · in attesa della radio';

  @override
  String get sos_dndStepsSamsung =>
      'Le Impostazioni si aprono su «Non disturbare». Tocca «Notifiche delle app», poi «Aggiungi app», scegli MeshTrax e attiva solo «Avvisi SOS».';

  @override
  String get sos_dndStepsOther =>
      'Le Impostazioni si aprono su «Avvisi SOS»: attiva «Ignora Non disturbare». Se il telefono non ha questo interruttore lì, apri «Non disturbare», trova le app che possono interrompere, aggiungi MeshTrax e attiva «Avvisi SOS».';

  @override
  String get notification_sosChannel => 'Avvisi SOS';

  @override
  String get notification_sosChannelDescription =>
      'Un SOS inviato a te o in una chat di cui fai parte';

  @override
  String notification_sosFrom(String name) {
    return 'SOS da $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS annullato da $name';
  }

  @override
  String get notification_mySosChannel => 'Il tuo SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Il tuo SOS, finché è attivo';

  @override
  String get appSettings_sosAlerts => 'Avvisi SOS';

  @override
  String get appSettings_sosAlways =>
      'Un SOS avvisa sempre, anche in una chat silenziata o con le notifiche dei messaggi disattivate.';

  @override
  String get appSettings_sosThroughDnd => 'Suona anche con Non disturbare.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'Non disturbare lo silenzia. Tocca per lasciarlo passare.';

  @override
  String get appSettings_sosBlocked =>
      'Il telefono ha disattivato gli avvisi SOS. Tocca per attivarli.';

  @override
  String get appSettings_sosApple =>
      'Full immersion e la modalità silenziosa possono ancora silenziarlo su questo dispositivo.';

  @override
  String get appSettings_sosOff =>
      'Le notifiche sono disattivate, quindi anche gli avvisi SOS.';

  @override
  String get dialog_noticeTitle => 'Avviso';

  @override
  String get dialog_noticeText => 'Cosa dovrebbero sapere tutti?';

  @override
  String get dialog_labelTitle => 'Punto sulla mappa';

  @override
  String get dialog_note => 'Nota (facoltativa)';

  @override
  String get paste_convertLocation =>
      'Sembra un link di mappe. Convertirlo in una Posizione?';

  @override
  String get paste_convertEvent =>
      'Sembra un evento di calendario condiviso. Convertirlo in un Evento?';

  @override
  String get paste_convert => 'Converti';

  @override
  String get paste_resolveFailed => 'Impossibile risolvere il link';

  @override
  String get paste_shortLinkNoPosition =>
      'Questo link breve non contiene una posizione. Aprilo nella tua app di mappe e copia le coordinate.';

  @override
  String get pinned_dismiss => 'Ignora';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Unirsi al canale $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Aggiungere $name ai tuoi contatti?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Sei già in $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Ti sei unito a $name';
  }

  @override
  String get map_pickPositionHint =>
      'Tocca la mappa per scegliere una posizione';

  @override
  String get map_legendMesh => 'Rete mesh';

  @override
  String get chartLegend_title => 'Simboli delle carte nautiche';

  @override
  String get chartLegend_sectionBuoys => 'Boe e mede';

  @override
  String get chartLegend_sectionLights => 'Luci';

  @override
  String get chartLegend_sectionHazards => 'Pericoli';

  @override
  String get chartLegend_sectionTides => 'Maree e correnti';

  @override
  String get chartLegend_sectionDepths => 'Profondità e fondale';

  @override
  String get chartLegend_sectionAreas => 'Zone, corsie e linee';

  @override
  String get chartLegend_sectionLandmarks => 'Punti cospicui';

  @override
  String get chartLegend_sectionAbbreviations => 'Abbreviazioni';

  @override
  String get chartLegend_chartNo1 => 'Tutti i simboli: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Boa cilindrica verde';

  @override
  String get chartLegend_portBuoyHint =>
      'Lasciala alla tua sinistra entrando dal mare';

  @override
  String get chartLegend_starboardBuoy => 'Boa conica rossa';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Lasciala alla tua destra entrando: rosso a destra al rientro';

  @override
  String get chartLegend_junctionBuoy => 'Boa a fasce';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Biforcazione del canale: considerala del colore della fascia superiore';

  @override
  String get chartLegend_safeWaterBuoy => 'Strisce rosse e bianche';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Acque sicure tutt\'intorno, spesso all\'ingresso di un canale';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Fasce nere e rosse';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Piccolo pericolo con acque sicure intorno: stanne lontano';

  @override
  String get chartLegend_specialBuoy => 'Boa gialla';

  @override
  String get chartLegend_specialBuoyHint =>
      'Uso speciale, non per orientarsi: ancoraggio, cavo, ricerca';

  @override
  String get chartLegend_cardinalBuoy => 'Nera e gialla';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Segnale cardinale: passa dal lato da cui prende il nome (raro negli USA)';

  @override
  String get chartLegend_mooringBuoy => 'Boa d\'ormeggio';

  @override
  String get chartLegend_portBeacon => 'Meda quadrata verde';

  @override
  String get chartLegend_portBeaconHint =>
      'Come una boa verde: lasciala a sinistra entrando';

  @override
  String get chartLegend_starboardBeacon => 'Meda triangolare rossa';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Come una boa rossa: lasciala a destra entrando';

  @override
  String get chartLegend_otherBeacon => 'Meda a rombo';

  @override
  String get chartLegend_otherBeaconHint =>
      'Informazione o avvertimento, non un lato del canale';

  @override
  String get chartLegend_beaconTower => 'Torre luminosa o struttura di meda';

  @override
  String get chartLegend_topmark => 'Miraglio';

  @override
  String get chartLegend_topmarkHint =>
      'La forma in cima a un segnale ne precisa il significato';

  @override
  String get chartLegend_light => 'Luce';

  @override
  String get chartLegend_lightHint =>
      'Il bagliore magenta indica una luce; l\'etichetta dice come lampeggia';

  @override
  String get chartLegend_lightExample => 'Lampi verdi, ogni 4 secondi';

  @override
  String get chartLegend_lightExampleHint =>
      'Etichetta di una luce: ritmo, colore, poi periodo';

  @override
  String get chartLegend_lightFixed => 'Fissa';

  @override
  String get chartLegend_lightFixedHint => 'Una luce costante';

  @override
  String get chartLegend_lightFlashing => 'A lampi';

  @override
  String get chartLegend_lightFlashingHint =>
      'Lampi brevi, pause di buio più lunghe';

  @override
  String get chartLegend_lightGroup => 'A gruppi di lampi';

  @override
  String get chartLegend_lightGroupHint => 'Lampi a gruppi, qui da 2, poi buio';

  @override
  String get chartLegend_lightComposite => 'Gruppi composti';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 lampi, poi 1: indica una biforcazione del canale';

  @override
  String get chartLegend_lightQuick => 'Scintillante';

  @override
  String get chartLegend_lightQuickHint => 'Circa un lampo al secondo';

  @override
  String get chartLegend_lightIsophase => 'Isofase';

  @override
  String get chartLegend_lightIsophaseHint => 'Luce e buio di uguale durata';

  @override
  String get chartLegend_lightOcculting => 'Intermittente';

  @override
  String get chartLegend_lightOccultingHint => 'Accesa più a lungo che spenta';

  @override
  String get chartLegend_lightMorse => 'Codice Morse A';

  @override
  String get chartLegend_lightMorseHint => 'Breve, lungo: acque sicure';

  @override
  String get chartLegend_lightAlternating => 'Alternata';

  @override
  String get chartLegend_lightAlternatingHint => 'Cambia colore';

  @override
  String get chartLegend_lightColours => 'Bianca, rossa, verde, gialla';

  @override
  String get chartLegend_lightPeriod => 'Periodo';

  @override
  String get chartLegend_lightPeriodHint => 'Secondi per un ciclo completo';

  @override
  String get chartLegend_rock => 'Scoglio sommerso';

  @override
  String get chartLegend_rockHint =>
      'Sempre coperto, ma può essere poco profondo';

  @override
  String get chartLegend_rockAwash => 'Scoglio a fior d\'acqua';

  @override
  String get chartLegend_rockAwashHint =>
      'Vicino alla superficie con la bassa marea';

  @override
  String get chartLegend_rockCovers => 'Scoglio che copre e scopre';

  @override
  String get chartLegend_rockCoversHint =>
      'Emerge con la bassa marea, coperto con l\'alta marea';

  @override
  String get chartLegend_wreckDangerous => 'Relitto pericoloso';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Abbastanza poco profondo da urtarlo';

  @override
  String get chartLegend_wreck => 'Relitto';

  @override
  String get chartLegend_wreckHint =>
      'Abbastanza profondo per le barche in superficie; non ancorare';

  @override
  String get chartLegend_wreckShowing => 'Relitto emergente';

  @override
  String get chartLegend_wreckShowingHint => 'Una parte sporge dall\'acqua';

  @override
  String get chartLegend_obstruction => 'Ostruzione';

  @override
  String get chartLegend_obstructionHint =>
      'Qualcosa sul fondo; la sua profondità, se nota';

  @override
  String get chartLegend_foulGround => 'Fondale sporco';

  @override
  String get chartLegend_foulGroundHint =>
      'Si può passare sopra, ma non ancorare né pescare a strascico';

  @override
  String get chartLegend_hazardArea => 'Limite di una zona pericolosa';

  @override
  String get chartLegend_hazardAreaHint =>
      'Scogli, relitti od ostruzioni all\'interno';

  @override
  String get chartLegend_pile => 'Palo o pilone';

  @override
  String get chartLegend_floodStream => 'Corrente di flusso';

  @override
  String get chartLegend_floodStreamHint =>
      'Corrente di marea mentre la marea sale';

  @override
  String get chartLegend_ebbStream => 'Corrente di riflusso';

  @override
  String get chartLegend_ebbStreamHint =>
      'Corrente di marea mentre la marea scende';

  @override
  String get chartLegend_current => 'Corrente';

  @override
  String get chartLegend_currentHint =>
      'Scorre nello stesso verso qualunque sia la marea';

  @override
  String get chartLegend_rips => 'Ribollimenti o vortici';

  @override
  String get chartLegend_ripsHint => 'Acqua agitata e vorticosa';

  @override
  String get chartLegend_breakers => 'Frangenti';

  @override
  String get chartLegend_breakersHint => 'Onde che si rompono sui bassifondi';

  @override
  String get chartLegend_sounding => 'Scandaglio';

  @override
  String get chartLegend_soundingHint => 'Profondità con una bassa marea media';

  @override
  String get chartLegend_depthContour => 'Isobata';

  @override
  String get chartLegend_depthContourHint =>
      'L\'etichetta indica la profondità';

  @override
  String get chartLegend_drying => 'Scopre con la bassa marea';

  @override
  String get chartLegend_dredged => 'Canale dragato';

  @override
  String get chartLegend_dredgedHint => 'Mantenuto alla profondità indicata';

  @override
  String get chartLegend_swept => 'Zona rastrellata';

  @override
  String get chartLegend_sweptHint =>
      'Verificata sgombra fino alla profondità indicata';

  @override
  String get chartLegend_unsurveyed => 'Non rilevato';

  @override
  String get chartLegend_unsurveyedHint => 'Nessuna profondità misurata';

  @override
  String get chartLegend_weed => 'Alghe o laminarie';

  @override
  String get chartLegend_restricted => 'Zona ad accesso limitato';

  @override
  String get chartLegend_restrictedHint =>
      'Accesso limitato; i trattini puntano verso l\'interno';

  @override
  String get chartLegend_regulatedLimit => 'Limite di zona regolamentata';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Ancoraggio, zona cavi, zona di tiro e altro: vedi l\'etichetta';

  @override
  String get chartLegend_greyLimit =>
      'Zona di scarico, zona di pesca o allevamento';

  @override
  String get chartLegend_anchorage => 'Ancoraggio';

  @override
  String get chartLegend_anchorBerth => 'Posto di fonda';

  @override
  String get chartLegend_noAnchoring => 'Divieto di ancoraggio';

  @override
  String get chartLegend_caution => 'Zona di attenzione';

  @override
  String get chartLegend_cautionHint => 'Presta particolare attenzione qui';

  @override
  String get chartLegend_trafficLane => 'Corsia di traffico';

  @override
  String get chartLegend_trafficLaneHint =>
      'Grandi navi, senso unico: attraversa ad angolo retto';

  @override
  String get chartLegend_separationZone => 'Zona di separazione';

  @override
  String get chartLegend_separationZoneHint =>
      'Tra le corsie di traffico: non entrare';

  @override
  String get chartLegend_precautionary => 'Zona di precauzione';

  @override
  String get chartLegend_precautionaryHint => 'Le navi convergono: attenzione';

  @override
  String get chartLegend_fairway => 'Canale navigabile';

  @override
  String get chartLegend_fairwayHint => 'Un canale principale';

  @override
  String get chartLegend_track => 'Rotta raccomandata';

  @override
  String get chartLegend_ferry => 'Rotta dei traghetti';

  @override
  String get chartLegend_leadingLine => 'Allineamento';

  @override
  String get chartLegend_leadingLineHint =>
      'Allinea i suoi due segnali per restare nel canale';

  @override
  String get chartLegend_cable => 'Cavo sottomarino';

  @override
  String get chartLegend_cableHint => 'Non ancorare';

  @override
  String get chartLegend_pipeline => 'Condotta sottomarina';

  @override
  String get chartLegend_pipelineHint => 'Non ancorare';

  @override
  String get chartLegend_overhead => 'Cavo aereo';

  @override
  String get chartLegend_overheadHint =>
      'La sua altezza libera è indicata con VC';

  @override
  String get chartLegend_tower => 'Torre';

  @override
  String get chartLegend_windTurbine => 'Turbina eolica';

  @override
  String get chartLegend_chimney => 'Ciminiera';

  @override
  String get chartLegend_mast => 'Traliccio o antenna';

  @override
  String get chartLegend_church => 'Chiesa o campanile';

  @override
  String get chartLegend_flagstaff => 'Asta della bandiera';

  @override
  String get chartLegend_dome => 'Cupola';

  @override
  String get chartLegend_landmark => 'Altro punto cospicuo';

  @override
  String get chartLegend_abbrAnch => 'Ancoraggio';

  @override
  String get chartLegend_abbrWk => 'Relitto';

  @override
  String get chartLegend_abbrBr => 'Frangenti';

  @override
  String get chartLegend_abbrWd => 'Alghe';

  @override
  String get chartLegend_abbrVar => 'Declinazione magnetica';

  @override
  String get chartLegend_abbrVc => 'Altezza libera sotto un ponte o un cavo';

  @override
  String get chartLegend_abbrTr => 'Torre';

  @override
  String get chartLegend_abbrCh => 'Chiesa';

  @override
  String get chartLegend_abbrChy => 'Ciminiera';

  @override
  String get chartLegend_abbrFs => 'Asta della bandiera';

  @override
  String get chartLegend_abbrTk => 'Serbatoio';

  @override
  String get chartLegend_abbrRBn => 'Radiofaro';

  @override
  String get chartLegend_abbrCg => 'Stazione della Guardia Costiera';

  @override
  String get chartLegend_abbrRacon => 'Radarfaro: compare sul radar';

  @override
  String get chartLegend_abbrFog =>
      'Segnale da nebbia: tromba, campana, gong, fischio o sirena';

  @override
  String get chartLegend_abbrVAis => 'Segnale virtuale: visibile solo su AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return 'Da $from a $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Oltre $depth';
  }

  @override
  String get parkLegend_title => 'Simboli di parchi e sentieri';

  @override
  String get parkLegend_campsite => 'Campeggio';

  @override
  String get parkLegend_picnicSite => 'Area picnic';

  @override
  String get parkLegend_shelter => 'Riparo';

  @override
  String get parkLegend_toilets => 'Bagni';

  @override
  String get parkLegend_drinkingWater => 'Acqua potabile';

  @override
  String get parkLegend_parking => 'Parcheggio';

  @override
  String get parkLegend_viewpoint => 'Punto panoramico';

  @override
  String get parkLegend_attraction => 'Attrazione';

  @override
  String get parkLegend_gate => 'Cancello';

  @override
  String get parkLegend_telephone => 'Telefono';

  @override
  String get parkLegend_information => 'Pannello informativo';

  @override
  String get parkLegend_guidepost => 'Palo segnaletico';

  @override
  String get roadLegend_title => 'Strade, sentieri e linee';

  @override
  String get roadLegend_freeway => 'Autostrada';

  @override
  String get roadLegend_majorRoad => 'Superstrada o strada principale';

  @override
  String get roadLegend_road => 'Strada';

  @override
  String get roadLegend_track => 'Strada sterrata o carrareccia';

  @override
  String get roadLegend_trail => 'Sentiero';

  @override
  String get roadLegend_walkway => 'Percorso pedonale o pista ciclabile';

  @override
  String get roadLegend_interstate => 'Autostrada interstatale';

  @override
  String get roadLegend_usRoute => 'Strada federale USA';

  @override
  String get roadLegend_stateRoute => 'Strada statale';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Ferrovia';

  @override
  String get roadLegend_stream => 'Fiume o torrente';

  @override
  String get roadLegend_contour => 'Curva di livello';

  @override
  String get roadLegend_park => 'Confine del parco';

  @override
  String get roadLegend_wilderness => 'Area wilderness o foresta nazionale';

  @override
  String get roadLegend_boundary => 'Confine statale o di contea';

  @override
  String get dialog_noticeExpires => 'Scade';

  @override
  String get dialog_noticeNoExpiry => 'Mai';

  @override
  String get dialog_noticeExpiryRequired =>
      'Scegli una data (obbligatoria in una stanza)';

  @override
  String get dialog_noticeExpiryTime => 'Ora';

  @override
  String get dialog_noticeEndOfDay => 'Fine giornata';

  @override
  String structured_until(String when) {
    return 'Fino a $when';
  }

  @override
  String get structured_expired => 'Scaduto';

  @override
  String get structured_announcement => 'Annuncio';

  @override
  String structured_locationOf(String name) {
    return 'Posizione di $name';
  }

  @override
  String get reaction_searchHint => 'Cerca emoji';

  @override
  String get reaction_noResults => 'Nessuna emoji trovata';

  @override
  String get share_qrAndLink => 'Condividi codice QR e link';

  @override
  String get share_roomTitle => 'Condividi stanza';

  @override
  String get share_contactTitle => 'Condividi contatto';

  @override
  String get share_roomInstructions =>
      'Scansiona per aggiungere questa stanza. Per accedere ti servirà la sua password.';

  @override
  String get share_contactInstructions =>
      'Scansiona per aggiungere questo contatto.';

  @override
  String get clearChat_body =>
      'Cancella i messaggi di questa chat solo su questo dispositivo. I nuovi messaggi continueranno ad arrivare qui.';

  @override
  String get clearChat_olderThanDay => 'Più vecchi di 1 giorno';

  @override
  String get clearChat_olderThanWeek => 'Più vecchi di 1 settimana';

  @override
  String get clearChat_olderThanMonth => 'Più vecchi di 1 mese';

  @override
  String get clearChat_everything => 'Tutti i messaggi';

  @override
  String get chats_markAllRead => 'Segna tutto come letto';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Segnare $count chat come lette?',
      one: 'Segnare 1 chat come letta?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Segna come letto';

  @override
  String get chats_nothingUnread => 'Nessun messaggio non letto';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Segnare come lette le $count chat mostrate?',
      one: 'Segnare come letta la chat mostrata?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Tutte';

  @override
  String get chats_filterUnread => 'Non lette';

  @override
  String get chats_filterChannels => 'Canali';

  @override
  String get chats_filterPeople => 'Persone';

  @override
  String get chats_filterRooms => 'Stanze';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Nessun canale',
      'people': 'Nessuna chat con persone',
      'rooms': 'Nessuna stanza',
      'other': 'Nessuna chat',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Nessun canale non letto',
      'people': 'Nessuna chat non letta con persone',
      'rooms': 'Nessuna stanza non letta',
      'other': 'Nessuna chat non letta',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Mostra tutte';

  @override
  String get chats_draft => 'Bozza';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Silenziata';

  @override
  String get chats_pin => 'Fissa';

  @override
  String get chats_unpin => 'Rimuovi fissaggio';

  @override
  String get chats_pinned => 'Fissata';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puoi fissare fino a $count chat',
      one: 'Puoi fissare 1 chat',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Cambia icona';

  @override
  String get chatIcon_onlyHere => 'Solo su questo telefono';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Icone';

  @override
  String get chatIcon_photo => 'Foto';

  @override
  String get chatIcon_moreEmoji => 'Altre emoji';

  @override
  String get chatIcon_pickEmoji => 'Scegli un\'emoji';

  @override
  String get chatIcon_choosePhoto => 'Scegli una foto';

  @override
  String get chatIcon_takePhoto => 'Scatta una foto';

  @override
  String get chatIcon_remove => 'Rimuovi icona';

  @override
  String get chatIcon_cropTitle => 'Sposta e ridimensiona';

  @override
  String get chatIcon_usePhoto => 'Usa foto';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Torre';

  @override
  String get chatIconName_radio => 'Radio';

  @override
  String get chatIconName_test => 'Test';

  @override
  String get chatIconName_signal => 'Segnale';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Allerta';

  @override
  String get chatIconName_medical => 'Medico';

  @override
  String get chatIconName_fire => 'Fuoco';

  @override
  String get chatIconName_quake => 'Terremoto';

  @override
  String get chatIconName_power => 'Energia';

  @override
  String get chatIconName_weather => 'Meteo';

  @override
  String get chatIconName_sun => 'Sole';

  @override
  String get chatIconName_snow => 'Neve';

  @override
  String get chatIconName_mountain => 'Montagna';

  @override
  String get chatIconName_forest => 'Foresta';

  @override
  String get chatIconName_water => 'Acqua';

  @override
  String get chatIconName_map => 'Mappa';

  @override
  String get chatIconName_flag => 'Bandiera';

  @override
  String get chatIconName_camp => 'Accampamento';

  @override
  String get chatIconName_waves => 'Onde';

  @override
  String get chatIconName_sailing => 'Vela';

  @override
  String get chatIconName_anchor => 'Ancora';

  @override
  String get chatIconName_hike => 'Escursione';

  @override
  String get chatIconName_vehicle => 'Veicolo';

  @override
  String get chatIconName_motorcycle => 'Moto';

  @override
  String get chatIconName_bicycle => 'Bicicletta';

  @override
  String get chatIconName_boat => 'Barca';

  @override
  String get chatIconName_aircraft => 'Aereo';

  @override
  String get chatIconName_city => 'Città';

  @override
  String get chatIconName_home => 'Casa';

  @override
  String get chatIconName_group => 'Gruppo';

  @override
  String get chatIconName_family => 'Famiglia';

  @override
  String get chatIconName_heart => 'Cuore';

  @override
  String get chatIconName_star => 'Stella';

  @override
  String get chatIconName_chat => 'Chat';

  @override
  String get chatIconName_news => 'Notizie';

  @override
  String get chatIconName_event => 'Evento';

  @override
  String get chatIconName_fun => 'Divertimento';

  @override
  String get chatIconName_book => 'Libro';

  @override
  String get chatIconName_code => 'Codice';

  @override
  String get contact_teleBlockedTitle => 'Bloccato dalla tua radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'Le impostazioni di privacy della tua radio non lo condividono con nessuno, quindi $name non lo riceverà. Cambiarle perché lo ricevano i contatti che autorizzi?';
  }

  @override
  String get contact_teleNotNow => 'Non ora';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'La tua radio non lo condivide con nessuno ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'La tua radio lo condivide con tutti ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Può ottenere la tua posizione';

  @override
  String get pathfinder_meshTitle => 'Un\'altra rete mesh?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'La maggior parte dei ripetitori sentiti dalla connessione è nella mappa di Pathfinder «$other», non in «$graph». Passare a quella?';
  }

  @override
  String get pathfinder_meshSwitch => 'Cambia';

  @override
  String get pathfinder_meshKeep => 'Tieni questa';

  @override
  String get pathfinder_graphNameTitle => 'Nome della nuova mappa';

  @override
  String get pathfinder_graphNameHint => 'Per esempio, Washington';

  @override
  String get pathfinder_graphCreate => 'Crea';

  @override
  String get route_pathPaved => 'Asfalto';

  @override
  String get route_pathDirt => 'Sterrato';

  @override
  String get route_pathHiking => 'A piedi';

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
    return 'Verso $destination';
  }

  @override
  String get route_clear => 'Cancella itinerario';

  @override
  String get route_finding => 'Calcolo dell\'itinerario…';

  @override
  String get route_none => 'Nessun itinerario trovato';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Termina $distance prima di $destination, dove finisce l\'asfalto.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Termina $distance prima di $destination, dove finisce la strada.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Termina $distance prima di $destination, dove finiscono i sentieri.';
  }

  @override
  String get route_directions => 'Indicazioni';

  @override
  String get route_here => 'Itinerario fino a qui';

  @override
  String route_destinationNow(String destination) {
    return 'Destinazione attuale: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Partenza attuale: $start';
  }

  @override
  String get route_startNowYou => 'Partenza attuale: la tua posizione';

  @override
  String route_from(String start) {
    return 'Da $start';
  }

  @override
  String get route_fromYou => 'Dalla tua posizione';

  @override
  String get route_useMyPosition => 'Usa la mia posizione';

  @override
  String get route_noHeights => 'Nessun dato altimetrico per quest\'area.';

  @override
  String get route_noHeightsHiking =>
      'Nessun dato altimetrico per quest\'area: il tempo non tiene conto delle salite.';

  @override
  String get route_options => 'Opzioni itinerario';

  @override
  String get route_optionsReset => 'Ripristina';

  @override
  String get route_prefer => 'Preferisci';

  @override
  String get route_dirtFastest => 'Più veloce';

  @override
  String get route_dirtBalanced => 'Bilanciato';

  @override
  String get route_dirtDirect => 'Più diretto';

  @override
  String get route_dirtFastestHelp =>
      'Strade sterrate solo dove sono più rapide.';

  @override
  String get route_dirtBalancedHelp =>
      'Una strada sterrata, se accorcia davvero il tragitto.';

  @override
  String get route_dirtDirectHelp =>
      'La via più breve, per quanto lenti siano gli sterrati.';

  @override
  String get route_avoid => 'Evita';

  @override
  String get route_avoidHighways => 'Autostrade';

  @override
  String get route_avoidTolls => 'Pedaggi';

  @override
  String get route_avoidFerries => 'Traghetti';

  @override
  String get route_hardestTrail => 'Difficoltà massima';

  @override
  String get route_trailT1 => 'T1 Escursione';

  @override
  String get route_trailT2 => 'T2 Escursione di montagna';

  @override
  String get route_trailT3 => 'T3 Escursione di montagna impegnativa';

  @override
  String get route_trailT4 => 'T4 Itinerario alpino';

  @override
  String get route_trailT5 => 'T5 Itinerario alpino impegnativo';

  @override
  String get route_trailT6 => 'T6 Itinerario alpino difficile';

  @override
  String get route_climbs => 'Salite';

  @override
  String get route_climbsAvoid => 'Evita';

  @override
  String get route_climbsSome => 'Alcune';

  @override
  String get route_climbsAny => 'Non importa';

  @override
  String get route_pace => 'Andatura';

  @override
  String get route_paceSlow => 'Lenta';

  @override
  String get route_paceNormal => 'Normale';

  @override
  String get route_paceFast => 'Veloce';

  @override
  String get place_nrhp => 'Registro nazionale dei luoghi storici';

  @override
  String get place_textCredit => 'Testo: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Leggi su Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Cerca luoghi, indirizzi o coordinate';

  @override
  String get search_noPlaces =>
      'Scarica Punti di interesse per cercare luoghi. Le coordinate funzionano anche senza.';

  @override
  String get search_noResults => 'Nessun risultato';

  @override
  String search_near(String name) {
    return 'vicino a $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Gradi decimali';

  @override
  String get coordFormat_degreesMinutes => 'Gradi e minuti';

  @override
  String get coordFormat_dms => 'Gradi, minuti, secondi';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Griglia Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Vetta';

  @override
  String get poiKind_volcano => 'Vulcano';

  @override
  String get poiKind_saddle => 'Sella';

  @override
  String get poiKind_pass => 'Valico';

  @override
  String get poiKind_spring => 'Sorgente';

  @override
  String get poiKind_hotSpring => 'Sorgente termale';

  @override
  String get poiKind_waterfall => 'Cascata';

  @override
  String get poiKind_cave => 'Grotta';

  @override
  String get poiKind_arch => 'Arco naturale';

  @override
  String get poiKind_glacier => 'Ghiacciaio';

  @override
  String get poiKind_rock => 'Roccia';

  @override
  String get poiKind_cliff => 'Parete rocciosa';

  @override
  String get poiKind_beach => 'Spiaggia';

  @override
  String get poiKind_trailhead => 'Inizio sentiero';

  @override
  String get poiKind_campground => 'Campeggio';

  @override
  String get poiKind_picnicSite => 'Area picnic';

  @override
  String get poiKind_hut => 'Rifugio';

  @override
  String get poiKind_shelter => 'Riparo';

  @override
  String get poiKind_drinkingWater => 'Acqua potabile';

  @override
  String get poiCaveat_spring => 'Può essere secca o non sicura';

  @override
  String get poiCaveat_drinkingWater => 'Può essere chiusa';

  @override
  String get poiKind_toilets => 'Bagni';

  @override
  String get poiKind_viewpoint => 'Punto panoramico';

  @override
  String get poiKind_attraction => 'Attrazione';

  @override
  String get poiKind_observatory => 'Osservatorio';

  @override
  String get poiKind_zoo => 'Zoo';

  @override
  String get poiKind_themePark => 'Parco divertimenti';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Miniera';

  @override
  String get poiKind_mineShaft => 'Pozzo minerario';

  @override
  String get poiKind_adit => 'Imbocco di miniera';

  @override
  String get poiKind_ghostTown => 'Città fantasma';

  @override
  String get poiKind_ruins => 'Rovine';

  @override
  String get poiKind_monument => 'Monumento';

  @override
  String get poiKind_memorial => 'Memoriale';

  @override
  String get poiKind_fort => 'Forte';

  @override
  String get poiKind_historic => 'Luogo storico';

  @override
  String get poiKind_rangerStation => 'Stazione dei ranger';

  @override
  String get poiKind_visitorCenter => 'Centro visitatori';

  @override
  String get poiKind_hospital => 'Ospedale';

  @override
  String get poiKind_police => 'Polizia';

  @override
  String get poiKind_fireStation => 'Vigili del fuoco';

  @override
  String get poiKind_emergencyPhone => 'Telefono di emergenza';

  @override
  String get poiKind_fuel => 'Distributore di carburante';

  @override
  String get poiKind_restArea => 'Area di sosta';

  @override
  String get poiKind_travelCenter => 'Area di servizio';

  @override
  String get poiKind_museum => 'Museo';

  @override
  String get poiKind_city => 'Città';

  @override
  String get poiKind_town => 'Paese';

  @override
  String get poiKind_locality => 'Località';

  @override
  String get poiKind_lake => 'Lago';

  @override
  String get poiKind_river => 'Fiume';

  @override
  String get poiKind_valley => 'Valle';

  @override
  String get poiKind_range => 'Catena montuosa';

  @override
  String get poiKind_trail => 'Sentiero';

  @override
  String get poiKind_dirtRoad => 'Strada sterrata';

  @override
  String get poiKind_road => 'Strada';

  @override
  String get poiKind_address => 'Indirizzo';

  @override
  String get poiKind_place => 'Luogo';

  @override
  String get offlineMaps_kindRouting => 'Itinerari sui sentieri';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Su sentieri, strade sterrate e asfaltate';

  @override
  String get offlineMaps_kindPoi => 'Punti di interesse';

  @override
  String get offlineMaps_kindPoiDetail => 'Luoghi da cercare, con Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Indirizzi';

  @override
  String get offlineMaps_kindAddressesDetail => 'Indirizzi civici da cercare';

  @override
  String get offlineMaps_useDrive => 'Usa un\'unità';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Mappe dall\'unità $name, del $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Torna a internet';

  @override
  String get offlineMaps_keepOpen =>
      'Installazione dall\'unità. Tieni aperto MeshTrax.';

  @override
  String get offlineMaps_driveRemoved =>
      'L\'unità è stata rimossa. Vengono mostrate di nuovo le mappe da internet.';

  @override
  String get offlineMaps_readingDrive => 'Lettura dell\'unità…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Lì non ci sono mappe MeshTrax. Scegli la cartella MeshTrax-maps sull\'unità.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Impossibile leggere l\'unità: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      'Interrompere l\'installazione dall\'unità?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Ciò che è già installato resta su questo dispositivo.';

  @override
  String get offlineMaps_stopDrive => 'Interrompi';

  @override
  String get offlineMaps_keepInstalling => 'Continua';

  @override
  String offlineMaps_install(String size) {
    return 'Installa $size';
  }

  @override
  String get offlineMaps_installTotal => 'Installa';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Questo dispositivo ha dati degli itinerari più recenti dell\'unità.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'I dati degli itinerari dell\'unità non coprono tutte le regioni di questo dispositivo.';

  @override
  String get offlineMaps_kindWaterRouting => 'Itinerari sull\'acqua';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Percorsi sull\'acqua';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Percorsi sull\'acqua. Si scarica anche la sua carta nautica.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Percorsi sull\'acqua. Si aggiorna anche la sua carta nautica.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'In ricostruzione per le nuove carte nautiche';

  @override
  String get map_search => 'Cerca';

  @override
  String get map_fullScreen => 'Schermo intero';

  @override
  String get map_leaveFullScreen => 'Esci da schermo intero';

  @override
  String get map_fullScreenHintBack =>
      'Per uscire da schermo intero, premi Indietro o tocca lo stesso pulsante.';

  @override
  String get map_fullScreenHintTap =>
      'Per uscire da schermo intero, tocca lo stesso pulsante.';

  @override
  String get map_fullScreenHintKey =>
      'Per uscire da schermo intero, premi Esc o fai clic sullo stesso pulsante.';

  @override
  String get route_fromHere => 'Itinerario da qui';

  @override
  String get route_startSet => 'Partenza impostata. Ora scegli dove andare.';

  @override
  String get route_noStart =>
      'Nessuna posizione di partenza. Premi a lungo la mappa e scegli Itinerario da qui.';

  @override
  String get route_noData =>
      'Scarica Itinerari sui sentieri per questa regione in Mappe offline.';

  @override
  String get route_pin => 'Segnaposto';

  @override
  String get water_yourBoat => 'La tua barca';

  @override
  String get water_yourBoatIntro =>
      'Ogni itinerario sull\'acqua li rispetta. Cambiali più tardi in Opzioni itinerario.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'pescaggio $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return 'a $distance da terra';
  }

  @override
  String water_boatMast(String height) {
    return 'albero di $height';
  }

  @override
  String get water_classRestricted => 'Zona ad accesso limitato';

  @override
  String get water_classCaution => 'Zona di attenzione';

  @override
  String get water_classMilitary => 'Zona militare';

  @override
  String get water_classAnchorage => 'Ancoraggio';

  @override
  String get water_classDumping => 'Zona di scarico';

  @override
  String get water_classTrafficLane => 'Corsia di traffico';

  @override
  String get water_classSeparation => 'Zona di separazione';

  @override
  String get water_classPrecautionary => 'Zona di precauzione';

  @override
  String get water_classInshoreTraffic => 'Zona di navigazione costiera';

  @override
  String get water_classMarineFarm => 'Allevamento marino';

  @override
  String get water_classBridge => 'Ponte';

  @override
  String get water_classCable => 'Cavo aereo';

  @override
  String get water_classPipe => 'Condotta aerea';

  @override
  String get water_classConveyor => 'Nastro trasportatore';

  @override
  String get water_classGate => 'Paratoia';

  @override
  String get water_movedLand =>
      'quel punto è sulla terraferma o fuori dalle carte';

  @override
  String get water_movedShallow => 'lì l\'acqua è troppo bassa';

  @override
  String get water_movedHazard =>
      'è vicino a un pericolo a profondità troppo bassa per la barca';

  @override
  String get water_movedNoEntry => 'lì l\'accesso è vietato';

  @override
  String get water_movedMast => 'lì c\'è qualcosa più basso dell\'albero';

  @override
  String water_startMoved(String distance, String why) {
    return 'Inizia a $distance dal punto scelto: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Termina a $distance dal punto scelto: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Termina $distance prima di $destination: $band secondo la carta. Passano pescaggi fino a $draft.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Termina $distance prima di $destination: $band secondo la carta, troppo poco profondo per passare.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Termina $distance prima di $destination: l\'albero non passa sotto $objects.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Termina $distance prima di $destination: le carte non mostrano acqua che li colleghi.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Termina $distance prima di $destination: troppo lungo per un solo itinerario. Pianificalo a tappe.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Profondità minima: $depth secondo la carta';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Altezza libera minima $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Altezza libera minima $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Profondità inferiore a $depth';
  }

  @override
  String get water_poorSurvey => 'Poco rilevato';

  @override
  String get water_needsOpening => 'deve aprirsi';

  @override
  String get water_magneticModelOld =>
      'Direzioni da un modello magnetico valido fino al 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'A meno di $distance da terra';
  }

  @override
  String get water_onTheWay => 'Lungo il percorso';

  @override
  String water_stretch(String length, String from) {
    return '$length, a $from dall\'inizio';
  }

  @override
  String get water_speed => 'Velocità';

  @override
  String get water_draft => 'Pescaggio';

  @override
  String get water_underKeel => 'Margine sotto la chiglia';

  @override
  String get water_preferDepth => 'Profondità preferita';

  @override
  String get water_none => 'Nessuna';

  @override
  String get water_mastHeight => 'Altezza dell\'albero';

  @override
  String get water_offLand => 'Distanza da terra';

  @override
  String get water_avoidLanes => 'Corsie di traffico';

  @override
  String get water_avoidSecurity => 'Zone di sicurezza';

  @override
  String get water_avoidOpening => 'Ponti mobili';

  @override
  String get water_notForNavigation => 'Non per la navigazione';

  @override
  String get water_noData =>
      'Scarica Itinerari sull\'acqua per quest\'area di carte in Mappe offline.';

  @override
  String water_routingMissing(String area) {
    return 'Gli itinerari sull\'acqua per $area non sono su questo telefono.';
  }

  @override
  String get route_onLand => 'Itinerario via terra';

  @override
  String get route_onWater => 'Itinerario via acqua';

  @override
  String get water_noTiles => 'Qui non ci sono itinerari sull\'acqua';

  @override
  String get water_mixedBuilds =>
      'Aggiorna Itinerari sull\'acqua in Mappe offline: le sue aree sono di versioni diverse.';

  @override
  String get water_noWater => 'Qui non c\'è acqua che la barca possa usare';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sotto $count campate senza altezza libera indicata sulla carta',
      one: 'Sotto 1 campata senza altezza libera indicata sulla carta',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Formato coordinate';

  @override
  String get map_copyPosition => 'Copia posizione';

  @override
  String get sheet_copyKey => 'Copia chiave';

  @override
  String get poiKind_park => 'Parco';

  @override
  String get poiKind_protectedArea => 'Area protetta';

  @override
  String get common_more => 'Mostra altro';

  @override
  String get common_less => 'Mostra meno';

  @override
  String get locationSharing_noPosition =>
      'La tua radio non ha ancora una posizione, quindi nessuno può vederla';

  @override
  String get locationSharing_adverts => 'Posizione negli annunci';

  @override
  String get dialog_positionHint => 'Incolla coordinate o un link di mappe';

  @override
  String get dialog_positionUnreadable => 'Qui non si legge una posizione';

  @override
  String get locationSharing_share => 'Condividi la mia posizione';

  @override
  String get chats_advertise => 'Annuncia';

  @override
  String get tray_drawing => 'Disegno';

  @override
  String get drawing_tabDraw => 'Disegna';

  @override
  String get drawing_tabPaste => 'Incolla';

  @override
  String get drawing_toolPen => 'Penna';

  @override
  String get drawing_toolLine => 'Linea';

  @override
  String get drawing_toolRect => 'Rettangolo';

  @override
  String get drawing_toolCircle => 'Cerchio';

  @override
  String get drawing_toolEllipse => 'Ellisse';

  @override
  String get drawing_toolArrow => 'Freccia';

  @override
  String get drawing_undo => 'Annulla';

  @override
  String get drawing_caption => 'Didascalia';

  @override
  String get drawing_captionHint => 'Facoltativa, appare sotto l\'immagine';

  @override
  String drawing_bytes(int used, int max) {
    return '$used / $max byte';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count punti',
      one: '1 punto',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll =>
      'Tutti i punti che hai disegnato vengono mantenuti.';

  @override
  String drawing_simplified(String percent) {
    return 'Semplificato: scostamento massimo $percent% delle dimensioni del disegno.';
  }

  @override
  String get drawing_tooDetailed =>
      'Troppo dettagliato per un solo messaggio, anche semplificato. Annulla un tratto o usa le forme, che occupano molto meno spazio.';

  @override
  String get drawing_empty => 'Disegna con il dito o scegli una forma.';

  @override
  String get drawing_pasteHint =>
      'Incolla un file SVG o dati di tracciato come M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Usa questo SVG';

  @override
  String get drawing_pasteNote =>
      'Colori e riempimenti non vengono trasmessi: l\'SVG viene inviato come linee, nel colore della penna di chi lo legge.';

  @override
  String get drawing_pasteEmpty =>
      'Incolla prima un SVG o dei dati di tracciato.';

  @override
  String get drawing_pasteTooBig =>
      'È troppo grande o troppo dettagliato per essere letto. Incolla un SVG più piccolo.';

  @override
  String get drawing_pasteUnreadable =>
      'Non è un SVG che l\'app riesce a leggere.';

  @override
  String get drawing_pasteNothing =>
      'In questo SVG non c\'è nulla di visibile da disegnare.';

  @override
  String get drawing_copySvg => 'Copia SVG';

  @override
  String get appSettings_drawings => 'Disegni';

  @override
  String get appSettings_drawingsSubtitle =>
      'Immagini inviate come SVG e come appaiono qui';

  @override
  String get drawingSettings_show => 'Mostra i disegni';

  @override
  String get drawingSettings_showSubtitle =>
      'Se disattivato, mostra invece il codice SVG';

  @override
  String get drawingSettings_penColor => 'Colore della penna';

  @override
  String get drawingSettings_colorCode => 'Codice colore';

  @override
  String get drawingSettings_lineWidth => 'Spessore della linea';

  @override
  String get drawingSettings_glow => 'Bagliore';

  @override
  String get drawingSettings_scanlines => 'Linee di scansione';

  @override
  String get drawing_toolRoute => 'Itinerario';

  @override
  String get drawing_toolX => 'Segno a X';

  @override
  String get drawing_routeHint =>
      'Tocca per aggiungere punti. Tocca di nuovo l\'ultimo per terminare.';

  @override
  String get drawing_mapNone => 'Nessuna';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Disegna qui';

  @override
  String get drawing_moveMap => 'Sposta la mappa';

  @override
  String get drawing_mapHint =>
      'Sposta la mappa e usa lo zoom per inquadrare il luogo, poi tocca Disegna qui.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance di larghezza';
  }

  @override
  String get drawing_mapNotDownloaded => 'Quest\'area non è scaricata';

  @override
  String get listFilter_hopsAway => 'Salti di distanza';

  @override
  String get listFilter_lastHeard => 'Ultimo ascolto';

  @override
  String get listFilter_heardAnyTime => 'In qualsiasi momento';

  @override
  String get listFilter_heardHour => 'Ultima ora';

  @override
  String get listFilter_heardTwoDays => 'Ultime 48 ore';

  @override
  String get listFilter_heardWeek => 'Ultimi 7 giorni';

  @override
  String settings_radioFirmware(String version) {
    return 'Firmware della radio $version';
  }

  @override
  String get settings_locationTapMap =>
      'Tocca la mappa per impostare la posizione, oppure digita i numeri.';

  @override
  String get settings_locationGpsNote =>
      'Con il GPS acceso, la radio sostituisce questa posizione appena il GPS ha un fix.';

  @override
  String get settings_gpsSleep => 'Riposo del GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Sempre acceso';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Si attiva ogni $count minuti',
      one: 'Si attiva ogni minuto',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Si attiva ogni $count ore',
      one: 'Si attiva ogni ora',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Risparmia energia. La posizione può avere quest\'età.';

  @override
  String get settings_gpsSleepFailed =>
      'La radio non ha cambiato il riposo del GPS';

  @override
  String get settings_gpsSleepTrax => 'TRAX lo tiene acceso finché non esci';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salti',
      one: '1 salto',
      zero: 'Diretto',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Linea di vista';

  @override
  String get los_reachFromMe => 'Portata radio dalla mia posizione';

  @override
  String get los_lineFromMe => 'Linea di vista dalla mia posizione';

  @override
  String get los_reachFromHere => 'Portata radio da qui';

  @override
  String los_reachFrom(String name) {
    return 'Portata radio da $name';
  }

  @override
  String get los_reach => 'Portata radio';

  @override
  String get los_clear => 'Libera';

  @override
  String get los_marginal => 'Al limite';

  @override
  String get los_blocked => 'Bloccata';

  @override
  String get los_cantTell => 'Non si sa';

  @override
  String get los_checking => 'Verifica…';

  @override
  String get los_failed =>
      'Qui non è stato possibile calcolare la linea di vista.';

  @override
  String get los_pickTarget => 'Tocca una persona o un luogo sulla mappa.';

  @override
  String get los_noPosition =>
      'La tua posizione non è ancora nota. Tocca la mappa per partire da lì.';

  @override
  String get los_nothingInWay => 'Nessun ostacolo.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'Il terreno a $distance da te è $height sopra la linea.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'Il terreno a $distance dalla partenza è $height sopra la linea.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'Il terreno a $distance da te arriva a $height dalla linea.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'Il terreno a $distance dalla partenza arriva a $height dalla linea.';
  }

  @override
  String get los_higherHelps =>
      'Un punto più alto o un\'antenna più alta aiuta.';

  @override
  String los_noContours(String length) {
    return 'Mancano le curve di livello per $length di questa linea.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Mancano le curve di livello per $length di questa linea ($regions).';
  }

  @override
  String get los_noContoursArea =>
      'Mancano le curve di livello per parte di quest\'area.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Mancano le curve di livello per parte di quest\'area ($regions).';
  }

  @override
  String get los_noHeightData =>
      'Non ci sono ancora dati di quota per quest\'area.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Scarica le curve di livello: $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Scarica qui le curve di livello prima di partire (serve internet).';

  @override
  String get los_spotBelowLowest =>
      'Sotto il livello del mare: quota sconosciuta.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name è sotto il livello del mare: quota sconosciuta.';
  }

  @override
  String get los_youBelowLowest =>
      'Sei sotto il livello del mare: quota sconosciuta. Con il GPS acceso, si usa l\'altitudine della radio.';

  @override
  String get los_noLinesNear =>
      'Nessuna curva di livello vicino a questa estremità: quota sconosciuta.';

  @override
  String get los_from => 'Da';

  @override
  String get los_to => 'A';

  @override
  String get los_thisRadio => 'Questa radio';

  @override
  String get los_me => 'Io';

  @override
  String los_meAgo(String age) {
    return 'Io, $age';
  }

  @override
  String get los_meByHand => 'Io, posizione inserita a mano';

  @override
  String get los_meNotYetGps => 'Io, posizione non ancora aggiornata dal GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antenna';

  @override
  String get los_handHeld => 'Portatile';

  @override
  String get los_vehicle => 'Veicolo';

  @override
  String get los_raised => 'Rialzata';

  @override
  String get los_raisedTitle => 'Antenna rialzata';

  @override
  String get los_raisedLabel => 'Altezza dal suolo';

  @override
  String get los_terrainOnly => 'Solo terreno, dalle tue curve di livello.';

  @override
  String los_credits(String credits) {
    return 'Quote: $credits';
  }

  @override
  String get los_aboutTitle => 'Informazioni sulla linea di vista';

  @override
  String get los_helpBody =>
      'La risposta si basa solo sul terreno, letto dalle curve di livello che hai scaricato. Non sa nulla di alberi, edifici, persone, linee elettriche o altre antenne, e una cima può essere fino a una curva di livello più alta di quanto disegnato.\n\n«Libera» significa che il terreno non è d\'intralcio. Non garantisce che un messaggio arrivi. «Al limite» significa che il terreno si avvicina alla linea. «Bloccata» significa che il terreno è d\'intralcio: un messaggio potrebbe comunque superare una cresta bassa, ma non contarci.\n\nProvala sul campo con le tue radio prima di fidarti.';

  @override
  String los_reachShaded(String distance) {
    return 'Ombreggiato: il terreno non ostacola una radio portatile, fino a $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Parte del terreno non si può calcolare (sotto il livello del mare), quindi non è ombreggiata.';

  @override
  String get los_reachTapHint =>
      'Tocca la mappa o un nome per vedere la linea di vista fin lì.';

  @override
  String get los_positionGuessed => 'Posizione stimata';

  @override
  String los_positionGuessedVia(String names) {
    return 'Posizione stimata (via $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Guarda più lontano ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Nessuno con una posizione entro $distance.';
  }

  @override
  String get offlineMaps_losContours =>
      'Curve di livello per la linea di vista';

  @override
  String get contacts_deleteComesBack =>
      'La radio salva da sola questo tipo di contatto, quindi tornerà la prossima volta che verrà sentito.';

  @override
  String get tray_contact => 'Contatto';

  @override
  String get shareContact_title => 'Condividi un contatto';

  @override
  String get shareContact_myContact => 'Il mio contatto';

  @override
  String get regions_title => 'Regioni';

  @override
  String get regions_settingsSubtitle =>
      'Tenere i messaggi di un canale in una zona';

  @override
  String get regions_intro =>
      'Una regione tiene i messaggi di un canale sui ripetitori che servono una zona. Un ripetitore che non conosce la regione non inoltra il messaggio, quindi usa i nomi usati dai ripetitori della tua zona.';

  @override
  String get regions_yourRegions => 'Le tue regioni';

  @override
  String get regions_empty =>
      'Ancora nessuna regione. Aggiungi il nome usato dai ripetitori della tua zona.';

  @override
  String get regions_add => 'Aggiungi regione';

  @override
  String get regions_nameLabel => 'Nome della regione';

  @override
  String get regions_nameHelp =>
      'Le maiuscole contano: SF e sf sono due regioni diverse.';

  @override
  String get regions_nameBadCharacter =>
      'Spazi, punti, virgole e quasi tutta la punteggiatura non sono ammessi.';

  @override
  String get regions_nameTooLong => 'Troppo lungo: al massimo 30 byte.';

  @override
  String get regions_nameExists => 'Già nella tua lista.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usata da $count canali',
      one: 'Usata da 1 canale',
      zero: 'Nessun canale la usa',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canali usano questa regione. Resteranno senza regione.',
      one: '1 canale usa questa regione. Resterà senza regione.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Regione predefinita della radio';

  @override
  String get regions_radioDefaultHelp =>
      'Salvata sulla radio. La usano i canali senza una regione propria, i messaggi diretti e gli annunci, da qualsiasi app.';

  @override
  String get regions_none => 'Nessuna';

  @override
  String get regions_radioNoAnswer =>
      'La radio non ha accettato la modifica. Riprova.';

  @override
  String get regions_inQr => 'Regione nei codici QR dei canali';

  @override
  String get regions_inQrSubtitle =>
      'Se attivo, il codice QR di un canale porta la sua regione, e scansionare un codice imposta la regione che porta.';

  @override
  String get regions_unsupported =>
      'Il firmware di questa radio è troppo vecchio per le regioni.';

  @override
  String get channelRegion_title => 'Regione';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Nessuna (predefinita della radio: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Ovunque (nessuna regione)';

  @override
  String get channelRegion_help =>
      'I messaggi di questo canale passano solo dai ripetitori che conoscono la sua regione.';

  @override
  String get channelRegion_manage => 'Gestisci regioni';

  @override
  String channelRegion_qrLine(String name) {
    return 'Regione: $name';
  }

  @override
  String get repeaterRegions_subtitle =>
      'Quali regioni inoltra questo ripetitore';

  @override
  String get repeaterRegions_reading => 'Lettura delle regioni del ripetitore…';

  @override
  String get repeaterRegions_tooOld =>
      'Il firmware di questo ripetitore è troppo vecchio per gestirne le regioni qui. Serve la 1.15 o successiva.';

  @override
  String get repeaterRegions_noAnswer =>
      'Il ripetitore non ha risposto. Riprova.';

  @override
  String get repeaterRegions_noRegion => 'Ripeti i messaggi senza regione';

  @override
  String get repeaterRegions_noRegionHelp =>
      'Quasi tutti inviano senza regione. Se disattivato, questo ripetitore smette di inoltrare i loro messaggi.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Smettere di ripetere i messaggi senza regione?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Chi nei dintorni non usa una regione non sarà più ripetuto da questo ripetitore.';

  @override
  String get repeaterRegions_turnOff => 'Disattiva';

  @override
  String get repeaterRegions_own => 'Regione propria del ripetitore';

  @override
  String get repeaterRegions_ownHelp =>
      'La usano i suoi annunci, e anche le sue risposte quando non sa in quale regione è arrivata una richiesta.';

  @override
  String get repeaterRegions_onRepeater => 'Regioni su questo ripetitore';

  @override
  String get repeaterRegions_empty =>
      'Ancora nessuna regione. Un messaggio con una regione viene ripetuto qui solo quando la sua regione è aggiunta.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'L\'elenco del ripetitore è lungo e la risposta è stata tagliata, quindi qui potrebbero mancare delle regioni.';

  @override
  String get repeaterRegions_repeated => 'Ripetuta';

  @override
  String get repeaterRegions_notRepeated => 'Non ripetuta';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Rimuovere $name dal ripetitore?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'Il ripetitore ha ancora regioni sotto questa. Rimuovile prima.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'Il ripetitore ha risposto: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Dalle tue regioni';

  @override
  String get repeaterRegions_alreadyThere => 'Già su questo ripetitore.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Includi la regione $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Solo vicino (senza ripetitori)';

  @override
  String get channelRegion_nearby => 'Solo vicino';

  @override
  String get channelRegion_nearbyHelp =>
      'Lo sentono solo le radio a portata. Inviato una volta, senza ritentare.';

  @override
  String get channelRegion_nearbyTrip =>
      'I rapporti TRAX di questo canale non verranno inoltrati dalle altre radio.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regioni: $names e messaggi senza regione';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regioni: solo $names, non i messaggi senza regione';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Nessuna regione';

  @override
  String get nearbyRegions_nothing =>
      'Non ripete nulla: né regioni né messaggi senza regione';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · $ago fa';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ripetitori vicini',
      one: '1 ripetitore vicino',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Nessun ripetitore vicino la porta';

  @override
  String get regions_heardNearby => 'Sentite dai ripetitori vicini';

  @override
  String regions_nearbySpelling(String name) {
    return 'I ripetitori vicini la scrivono $name';
  }

  @override
  String get regions_useSpelling => 'Usala';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Una che non conosci (codice $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Inviato in $region · nessun segno di chi l\'ha ricevuto. I ripetitori che non conoscono $region lo scartano.';
  }

  @override
  String get myLocation_title => 'La mia posizione';

  @override
  String get myLocation_onlyYou => 'Solo tu';

  @override
  String get myLocation_people =>
      'Le persone che hai scelto possono interrogare';

  @override
  String get myLocation_everyone =>
      'Tutti quelli salvati sulla tua radio possono interrogare';

  @override
  String get myLocation_adverts => 'Nei tuoi annunci';

  @override
  String get myLocation_gpsNoFix => 'GPS attivo, ancora nessun fix';

  @override
  String get myLocation_radioGps => 'GPS della radio';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Fix $ago fa · $position';
  }

  @override
  String get myLocation_noFix => 'Ancora nessun fix.';

  @override
  String get myLocation_offSaves => 'Spento, risparmia batteria.';

  @override
  String myLocation_lastFix(String time) {
    return 'Ultimo fix alle $time.';
  }

  @override
  String get myLocation_inAdverts => 'Nei miei annunci';

  @override
  String get myLocation_advertsHint => 'Chiunque senta la tua radio';

  @override
  String get myLocation_advertsInfo =>
      'I tuoi annunci portano la tua posizione a chiunque li senta: il fix GPS o, con il GPS spento, l\'ultimo fix o una posizione digitata. Partono solo quando ne invii uno tu, o lo fa TRAX.';

  @override
  String get myLocation_peopleWho => 'Persone che possono interrogare';

  @override
  String get myLocation_nobody => 'Nessuno';

  @override
  String myLocation_allSaved(int count) {
    return 'Tutti quelli salvati sulla tua radio ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Scegli invece delle persone';

  @override
  String get myLocation_batterySensors => 'Batteria e sensori';

  @override
  String get myLocation_peopleHint =>
      'Possono chiedere alla tua radio dov\'è, e la sua batteria.';

  @override
  String get myLocation_addSomeone => 'Aggiungi qualcuno';

  @override
  String myLocation_search(int count) {
    return 'Cerca tra $count contatti';
  }

  @override
  String get myLocation_recent => 'Messaggi recenti';

  @override
  String get myLocation_canAsk => 'Può interrogare';

  @override
  String get myLocation_gpsFix => 'Fix GPS';

  @override
  String get myLocation_fix3d => 'Fix 3D';

  @override
  String get myLocation_fix2d => 'Fix 2D';

  @override
  String get myLocation_fixNow => 'Fix';

  @override
  String get myLocation_noFixNow => 'Nessun fix';

  @override
  String get myLocation_satellitesLabel => 'Satelliti in uso';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satelliti',
      one: '1 satellite',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Ricerca del fix';

  @override
  String myLocation_searching(String time) {
    return 'In ricerca da $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Intervallo GPS';

  @override
  String myLocation_every(String time) {
    return 'Ogni $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Prossimo fix';

  @override
  String myLocation_nextFix(String time) {
    return 'Prossimo fix tra $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Interruttore GPS';

  @override
  String get myLocation_switchedOff => 'Spento sulla radio';

  @override
  String get myLocation_locateNow => 'Localizza ora';

  @override
  String get myLocation_locateFailed => 'Il GPS non si è svegliato';

  @override
  String get iconHelp_title => 'Cosa significano le icone';

  @override
  String get iconHelp_tap => 'Tocca un\'icona nella barra per aprirla.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Batteria della radio';

  @override
  String get iconHelp_batteryText => 'Tocca per vedere i volt.';

  @override
  String get iconHelp_signal => 'Segnale';

  @override
  String get iconHelp_signalText =>
      'Quanto bene la tua radio sente il miglior ripetitore vicino a te. Tocca per l\'elenco.';

  @override
  String get iconHelp_repeaters => 'Ripetitori sentiti';

  @override
  String get iconHelp_repeatersText =>
      'Quanti · il codice del migliore · quanto tempo fa';

  @override
  String get iconHelp_traxOff => 'Modalità TRAX disattivata';

  @override
  String get iconHelp_traxOn => 'Modalità TRAX attiva';

  @override
  String get iconHelp_traxOnText =>
      'La tua radio è sulla frequenza del gruppo.';

  @override
  String get iconHelp_who => 'La mia posizione: chi può vederla';

  @override
  String get iconHelp_people => 'Persone che hai scelto';

  @override
  String get iconHelp_peopleText => 'Possono chiedere alla tua radio dov\'è.';

  @override
  String get iconHelp_advertsText => 'Chiunque senta la tua radio.';

  @override
  String get iconHelp_gps => 'La mia posizione: GPS della radio';

  @override
  String get iconHelp_filled => 'Pieno: GPS attivo';

  @override
  String get iconHelp_outline => 'Contorno: GPS spento';

  @override
  String get iconHelp_dashed => 'Tratteggiato: ancora nessun fix GPS';

  @override
  String get iconHelp_red => 'Rosso: nessun fix, e qualcuno può vederla';

  @override
  String get traxGuide_title => 'Come funziona TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX condivide dove si trova ognuno solo via radio: niente rete cellulare, niente ripetitori. Mettiamo che tu sia davanti, che degli amici siano dietro di te e che altri si uniscano domani.';

  @override
  String get traxGuide_beforeTitle => 'Prima di partire';

  @override
  String get traxGuide_before =>
      'Crea un canale privato per l\'uscita. Tutti vi si uniscono, si aggiungono a vicenda come contatti e ci scrivono una volta.';

  @override
  String get traxGuide_trailheadTitle => 'Al punto di partenza';

  @override
  String get traxGuide_trailhead =>
      'Quando la tua radio ha una posizione GPS, tocca l\'impronta dello scarpone e poi «Passa a TRAX». La tua radio passa sulla frequenza del gruppo e gli altri ricevono «Passi anche tu?».';

  @override
  String get traxGuide_trailTitle => 'Sul sentiero';

  @override
  String get traxGuide_trail =>
      'Ogni telefono invia la posizione della sua radio al canale dell\'uscita ogni minuto o due, e la sua traccia di tanto in tanto. Il pulsante con le tre persone sulla mappa elenca tutti: quanto lontano, in che direzione, quando sono stati sentiti.';

  @override
  String get traxGuide_behindTitle => 'Amici dietro di te';

  @override
  String get traxGuide_behind =>
      'Ogni radio ritrasmette i messaggi degli altri, così i loro arrivano in testa al gruppo attraverso di te. Ti vedono come la tua icona sulla mappa; un tocco mostra la tua traccia da seguire.';

  @override
  String get traxGuide_quietTitle => 'Qualcuno tace?';

  @override
  String get traxGuide_quiet =>
      'La sua scheda dice quando è stato sentito l\'ultima volta. Chiedi alla sua radio: risponde da sola, anche con il suo telefono spento.';

  @override
  String get traxGuide_joinTitle => 'Unirsi il giorno dopo';

  @override
  String get traxGuide_join =>
      'Aggiungi il canale dell\'uscita. Nelle impostazioni TRAX sceglilo insieme alla fine dell\'uscita, e Lungo raggio se il gruppo lo usa. Poi passa. La traccia di tutti degli ultimi 2 giorni arriva un po\' alla volta.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'Nella chat dell\'uscita, tocca + e poi SOS. Il gruppo riceve la tua posizione ogni 2 minuti finché non annulli.';

  @override
  String get traxGuide_endTitle => 'Quando l\'uscita finisce';

  @override
  String get traxGuide_end =>
      'MeshTrax ti chiede di uscire da TRAX. Finché non lo fai, la mesh abituale non ti sente.';

  @override
  String get traxGuide_iconsTitle => 'Le icone';

  @override
  String get traxGuide_member => 'Un membro, con l\'icona che ha scelto';

  @override
  String get traxGuide_memberText => 'La tua è nelle impostazioni TRAX.';

  @override
  String get traxGuide_old =>
      'Grigio: la sua posizione GPS potrebbe essere vecchia';

  @override
  String get traxGuide_you => 'Tu';

  @override
  String get traxGuide_yourTrack => 'La tua traccia';

  @override
  String get traxGuide_theirTrack =>
      'La sua traccia, mentre la sua scheda è aperta';

  @override
  String get traxGuide_tripChannel => 'Il canale dell\'uscita';

  @override
  String get traxGuide_tripChannelText => 'Primo in Chat finché TRAX è attivo.';

  @override
  String get traxGuide_dontShowAgain => 'Non mostrare più';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importa';

  @override
  String get trex_importing => 'Importazione…';

  @override
  String get trex_empty => 'Ancora nessun TREX';

  @override
  String get trex_emptyHint =>
      'Importa file GPX, o uno zip che li contiene, per vederli sulla mappa e seguirli.';

  @override
  String get trex_search => 'Cerca TREX';

  @override
  String get trex_sort => 'Ordina';

  @override
  String get trex_sortNearMe => 'Vicino a me';

  @override
  String get trex_sortName => 'Nome';

  @override
  String get trex_sortNewest => 'Più recenti';

  @override
  String get trex_sortLength => 'Lunghezza';

  @override
  String trex_importAdded(int count) {
    return 'TREX importati: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Già in TREX: $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto recuperate',
      one: '1 foto recuperata',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto non leggibili',
      one: '1 foto non leggibile',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non contenevano una linea',
      one: '1 file non conteneva una linea',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count file non leggibili',
      one: '1 file non leggibile',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Niente da importare';

  @override
  String trex_away(String distance) {
    return 'A $distance da qui';
  }

  @override
  String trex_climbFact(String height) {
    return '$height di salita';
  }

  @override
  String get trex_descent => 'Discesa';

  @override
  String trex_atLeast(String value) {
    return 'almeno $value';
  }

  @override
  String get trex_noContours =>
      'Nessuna quota: qui non ci sono curve di livello scaricate.';

  @override
  String get trex_downloadContours => 'Scarica le curve di livello';

  @override
  String get trex_workingOutHeights => 'Calcolo delle quote…';

  @override
  String get trex_caveat =>
      'MeshTrax non conosce chiusure, smottamenti o piste che richiedono un 4x4.';

  @override
  String get trex_waypoints => 'Waypoint';

  @override
  String trex_offLine(String distance) {
    return 'A $distance dal TREX';
  }

  @override
  String get trex_follow => 'Segui';

  @override
  String get trex_stopFollowing => 'Smetti di seguire';

  @override
  String get trex_exportGpx => 'Esporta GPX';

  @override
  String get trex_showOnMap => 'Mostra sulla mappa';

  @override
  String get trex_rename => 'Rinomina';

  @override
  String get trex_colour => 'Colore';

  @override
  String get trex_select => 'Seleziona';

  @override
  String trex_selected(int count) {
    return 'Selezionati: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eliminare $count TREX?',
      one: 'Eliminare questo TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Non si può annullare.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vengono eliminate anche $count foto. Non si può annullare.',
      one: 'Viene eliminata anche la sua foto. Non si può annullare.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Non esportato';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Segui dalla fine';

  @override
  String get trex_turnAround => 'Inverti direzione';

  @override
  String get trex_waitingForPosition =>
      'In attesa di una posizione dal GPS della tua radio. Le serve una vista libera del cielo.';

  @override
  String get trex_offWarning => 'Avvisa se esci dal TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Un suono, una vibrazione e una notifica dopo 30 s a più di $distance dal TREX';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'Di nuovo su $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Nessuna mappa scaricata per $distance di questo TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Mancano le curve di livello per $distance di questo TREX';
  }

  @override
  String get trex_download => 'Scarica';

  @override
  String get trex_saveMyTrack => 'Salva la mia traccia come TREX';

  @override
  String get trex_saveTrackTitle => 'Salvare la tua traccia come TREX?';

  @override
  String get trex_saveTrackText =>
      'La linea dietro di te, da seguire di nuovo o condividere. Le interruzioni non vengono riempite.';

  @override
  String get trex_sinceTrax => 'Da quando è iniziata la modalità TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Le ultime $hours ore',
      one: 'L\'ultima ora',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Tutta, le ultime $hours ore';
  }

  @override
  String get trex_noTrackYet => 'Ancora nessuna traccia da salvare';

  @override
  String trex_trackName(String when) {
    return 'Traccia del $when';
  }

  @override
  String get trex_alreadyKept => 'Già in TREX';

  @override
  String trex_savedAs(String name) {
    return 'Salvato come $name';
  }

  @override
  String get trex_open => 'Apri';

  @override
  String get trex_fromTrax => 'Dalla tua traccia TRAX';

  @override
  String get trex_edit => 'Modifica';

  @override
  String get trex_editTitle => 'Modifica TREX';

  @override
  String get trex_undo => 'Annulla';

  @override
  String get trex_redo => 'Ripeti';

  @override
  String get trex_editHint =>
      'Tocca un punto per cambiarlo, tocca la linea per aggiungerne uno, o premi a lungo per aggiungere un waypoint.';

  @override
  String get trex_pointHint => 'Tocca la mappa per spostare questo punto.';

  @override
  String get trex_startHere => 'Inizia qui';

  @override
  String get trex_endHere => 'Finisci qui';

  @override
  String get trex_splitHere => 'Dividi qui';

  @override
  String get trex_deletePoint => 'Elimina punto';

  @override
  String get trex_keepTwoPoints => 'Una linea ha bisogno di due punti';

  @override
  String trex_splitTitle(String name) {
    return 'Dividere $name qui?';
  }

  @override
  String get trex_splitText =>
      'La parte dopo questo punto diventa un TREX a sé. Le modifiche fatte finora vengono salvate con essa e dopo non si potranno annullare.';

  @override
  String get trex_split => 'Dividi';

  @override
  String trex_splitPartName(String name) {
    return '$name, parte 2';
  }

  @override
  String get trex_splitDone => 'Diviso in due';

  @override
  String get trex_join => 'Unisci un altro TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Unire $name alla fine?';
  }

  @override
  String get trex_joinStraight => 'Con un tratto dritto in mezzo';

  @override
  String get trex_joinGap => 'Con un\'interruzione in mezzo';

  @override
  String get trex_joinButton => 'Unisci';

  @override
  String get trex_waypoint => 'Waypoint';

  @override
  String get trex_waypointName => 'Nome';

  @override
  String get trex_waypointNote => 'Nota';

  @override
  String get trex_change => 'Cambia';

  @override
  String get trex_move => 'Sposta';

  @override
  String get trex_waypointMoveHint => 'Tocca la mappa dove va il waypoint.';

  @override
  String get trex_leaveTitle => 'Uscire senza salvare?';

  @override
  String trex_leaveText(String name) {
    return 'Le modifiche a $name andranno perse.';
  }

  @override
  String get trex_keepEditing => 'Continua a modificare';

  @override
  String get trex_leave => 'Esci';

  @override
  String get trex_new => 'Nuovo TREX';

  @override
  String get trex_newTitle => 'Nuovo TREX';

  @override
  String get trex_newName => 'Nuovo TREX';

  @override
  String get trex_nameTitle => 'Dai un nome al TREX';

  @override
  String get trex_noRouteHere =>
      'Nessun percorso su sentieri qui: tratto dritto';

  @override
  String get trex_findingWay => 'Ricerca del percorso…';

  @override
  String get trex_buildFirstHint => 'Tocca la mappa dove inizia.';

  @override
  String get trex_buildNextHint => 'Tocca la mappa per la prossima tappa.';

  @override
  String get trex_noRoutingData =>
      'Nessun dato per gli itinerari scaricato, quindi i tratti sono dritti.';

  @override
  String trex_offPaths(String distance) {
    return '$distance fuori sentiero';
  }

  @override
  String get trex_straight => 'Dritto';

  @override
  String get trex_backToStart => 'Torna all\'inizio';

  @override
  String get trex_returnSameWay => 'Torna per la stessa strada';

  @override
  String get trex_saveFailed => 'Impossibile salvare il TREX. Riprova.';

  @override
  String trex_redoLastAs(String type) {
    return 'Rifai l\'ultimo tratto: $type';
  }

  @override
  String get trex_leaveNewText => 'Questo nuovo TREX andrà perso.';

  @override
  String get trex_saveRoute => 'Salva come TREX';

  @override
  String trex_routeName(String destination) {
    return 'Verso $destination';
  }

  @override
  String get trex_buildModeHint =>
      'I pulsanti qui sotto scelgono come arrivarci.';

  @override
  String get trex_share => 'Condividi';

  @override
  String get trex_shareOn => 'Condividi su';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Condividere $name su $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pacchetti',
      one: '1 pacchetto',
    );
    return '$_temp0, più o meno come una foto. Chiunque sul canale usi MeshTrax può salvarlo. Le sue note e foto restano su questo telefono.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel è un canale hashtag: chiunque ne conosca il nome può leggere questo percorso, con partenza, arrivo e waypoint. Solo MeshTrax lo mostra, quindi lì la maggior parte delle persone non lo vedrà, ma ogni ripetitore lo rimanda tutto.';
  }

  @override
  String get trex_noChannel =>
      'I TREX passano sui canali privati e sui canali hashtag. Aggiungine uno per condividere.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Gli ultimi $count waypoint non ci stanno, quindi non vengono inviati.',
      one: 'L\'ultimo waypoint non ci sta, quindi non viene inviato.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Connetti una radio per condividere';

  @override
  String get trex_radioTooOld =>
      'Il firmware di questa radio è troppo vecchio per condividere un TREX. Serve la 1.15 o successiva.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Pacchetto $packet di $packets';
  }

  @override
  String get trex_notSent => 'Non inviato';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waypoint',
      one: '1 waypoint',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'Da $name';
  }

  @override
  String get trex_saved => 'Salvato';

  @override
  String get trex_cantRead => 'Impossibile leggere questo TREX';

  @override
  String get trex_waitTitle => 'Attendi per condividere';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Attendi $minutes minuti',
      one: 'Attendi un minuto',
    );
    return '$_temp0: sulle frequenze MeshCore, le foto e i TREX inviati tramite ripetitori condividono l\'etere.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX da $name: $have di $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance davanti a te sul TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance dietro di te sul TREX';
  }

  @override
  String get trex_withYou => 'Con te sul TREX';

  @override
  String get trex_gpsOff =>
      'Il GPS della tua radio è spento, quindi nessun avanzamento';

  @override
  String get trex_notConnectedFollow => 'Connetti la tua radio per seguire';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radio non connessa · ultima posizione $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Ultima posizione $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Mancano $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance percorsi';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance fino a $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Direzione $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Fuori dal TREX: a $distance da $name. Direzione $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Non segui più $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Stai seguendo $name nell\'altro senso';
  }

  @override
  String trex_followingName(String name) {
    return 'Stai seguendo $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX sono le tracce dietro di te. TREX sono i percorsi davanti a te.';

  @override
  String get trexGuide_title => 'Come funziona TREX';

  @override
  String get trexGuide_lead =>
      'TRAX sono le tracce che le persone lasciano dietro di sé. TREX sono i percorsi che seguono: una linea sulla mappa, i suoi waypoint e le sue quote.';

  @override
  String get trexGuide_getTitle => 'Ottenerne uno';

  @override
  String get trexGuide_get =>
      'Importa file GPX o uno zip che li contiene, salva la tua traccia TRAX, creane uno tappa per tappa con Nuovo TREX, o salva quello che un amico ha condiviso in una chat.';

  @override
  String get trexGuide_followTitle => 'Seguirlo';

  @override
  String get trexGuide_follow =>
      'Tocca un TREX, poi Segui. La barra sopra la mappa mostra quanto manca e il prossimo waypoint. Segui dalla fine per andare nell\'altro senso.';

  @override
  String get trexGuide_offTitle => 'Fuori dal TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Se ne sei a più di $distance per 30 s, il telefono ti avvisa e ti dice da che parte si trova. Si basa sul GPS della tua radio: con il GPS spento o una posizione vecchia, la barra lo dice e non avvisa.';
  }

  @override
  String get trexGuide_straightTitle => 'Tratti tratteggiati';

  @override
  String get trexGuide_straight =>
      'Un tratto tratteggiato va dritto, fuori sentiero: attraverso un letto asciutto, dune o terreno aperto. Niente garantisce che si possa passare di lì.';

  @override
  String get trexGuide_heightsTitle => 'Quote';

  @override
  String get trexGuide_shareOn =>
      'Condividi invia un TREX via radio su un canale privato o un canale hashtag, in pochi pacchetti, al ritmo di una foto. Su un canale hashtag chiunque ne conosca il nome può leggere il percorso.';

  @override
  String get trexGuide_heights =>
      'La salita e il profilo altimetrico vengono dalle tue curve di livello scaricate, non dal file, così ogni TREX è misurato allo stesso modo.';

  @override
  String get trexGuide_shareTitle => 'Condividerlo';

  @override
  String get trexGuide_photosTitle => 'Foto';

  @override
  String get trexGuide_photos =>
      'Aggiungi foto a un TREX dalla sua scheda, posizionate dove sono state scattate. Quelle scattate in MeshTrax vengono salvate anche nelle foto del telefono. Restano fuori dai backup: Esporta GPX con foto le conserva insieme al TREX.';

  @override
  String get trex_sendAgain => 'Invia di nuovo';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'Il TREX di $name non è arrivato completo ($have di $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Condividi un TREX';

  @override
  String get trex_openTrex => 'Apri il TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return 'A $distance lungo $name';
  }

  @override
  String get trex_selectAll => 'Seleziona tutto';

  @override
  String trex_importCouldntRead(String names) {
    return 'Impossibile leggere $names';
  }

  @override
  String get trex_symbolPlace => 'Luogo';

  @override
  String get trex_symbolFlag => 'Bandiera';

  @override
  String get trex_symbolCamp => 'Accampamento';

  @override
  String get trex_symbolWater => 'Acqua';

  @override
  String get trex_symbolLodge => 'Rifugio o baita';

  @override
  String get trex_symbolMine => 'Miniera';

  @override
  String get trex_symbolInfo => 'Informazioni';

  @override
  String get trex_colourPurple => 'Viola';

  @override
  String get trex_colourPink => 'Rosa';

  @override
  String get trex_colourTeal => 'Verde acqua';

  @override
  String get trex_colourBrown => 'Marrone';

  @override
  String get trex_colourOlive => 'Verde oliva';

  @override
  String get trex_colourIndigo => 'Indaco';

  @override
  String get trex_photos => 'Foto';

  @override
  String get trex_addPhoto => 'Aggiungi foto';

  @override
  String get trex_photoUntitled => 'Foto';

  @override
  String get trex_openPhoto => 'Apri foto';

  @override
  String get trex_takePhoto => 'Scatta una foto';

  @override
  String get trex_fromPhotos => 'Dalle tue foto';

  @override
  String get trex_placePhotoTitle => 'Dove è stata scattata?';

  @override
  String get trex_placeTaken => 'Dalla foto';

  @override
  String get trex_placeHere => 'Dove sono';

  @override
  String get trex_placeOnMap => 'Scegli sulla mappa';

  @override
  String trex_alongTrex(String distance) {
    return 'A $distance lungo il TREX';
  }

  @override
  String get trex_photoCaption => 'Didascalia';

  @override
  String get trex_add => 'Aggiungi';

  @override
  String get trex_next => 'Avanti';

  @override
  String get trex_photoBackupHint =>
      'Le foto restano fuori dai backup: Esporta GPX con foto le conserva.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Aggiunta il $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, a $distance lungo il TREX';
  }

  @override
  String get trex_photoAdded => 'Foto aggiunta';

  @override
  String get trex_photoAddedSaved =>
      'Foto aggiunta e salvata nelle foto del telefono';

  @override
  String get trex_photoNotKept => 'Impossibile conservare la foto';

  @override
  String get trex_photoMissing => 'Foto non presente su questo telefono';

  @override
  String get trex_photoMissingHint =>
      'Le foto restano fuori dai backup. Esporta GPX con foto le conserva.';

  @override
  String get trex_photoBringBack =>
      'Importa lo zip di Esporta GPX con foto per recuperarla.';

  @override
  String get trex_coverSet => 'Usa come copertina';

  @override
  String get trex_coverIs => 'Foto di copertina';

  @override
  String get trex_movePhoto => 'Sposta';

  @override
  String get trex_deletePhotoTitle => 'Eliminare questa foto?';

  @override
  String get trex_deletePhotoBody =>
      'Viene tolta dal TREX e da questo telefono.';

  @override
  String get trex_placePickHint =>
      'Tocca la mappa dove è stata scattata la foto.';

  @override
  String get trex_placeHereButton => 'Posiziona qui';

  @override
  String get trex_exportGpxOnly => 'Solo GPX';

  @override
  String get trex_exportWithPhotos => 'GPX con foto';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return 'A $distance lungo $name · aggiunta il $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Verifica con gli osservatori in $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Chiede agli osservatori se ogni invio qui è stato sentito';

  @override
  String get channelRegion_observersOff =>
      'Nessuna verifica con gli osservatori qui, e nessun invio in più dopo un solo ripetitore';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Nessun osservatore ha sentito gli ultimi $count invii qui. Nuovo tentativo $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Anteprime di YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Mostra un\'immagine per i link di YouTube nelle chat, scaricata da YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Riproduci GIF automaticamente';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Disattivato: un GIF mostra il primo fotogramma finché non lo tocchi';

  @override
  String get alert_warning => 'Allerta meteo';

  @override
  String get alert_watch => 'Preallerta meteo';

  @override
  String get alert_advisory => 'Avviso meteo';

  @override
  String get alert_statement => 'Comunicato meteo';

  @override
  String get alert_general => 'Allerta';

  @override
  String alert_updated(String time) {
    return 'Aggiornato $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Annullato $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Annullamento da $name, non verificato';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Aggiornamento da $name, non verificato';
  }

  @override
  String get alert_test => 'Test';

  @override
  String alert_relayedFrom(String source) {
    return 'Da $source · ritrasmesso';
  }

  @override
  String get alert_relayed => 'Allerta ritrasmessa';

  @override
  String get weather_report => 'Meteo';

  @override
  String weather_forecast(String period) {
    return 'Previsioni · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'sereno',
      'sunny': 'soleggiato',
      'fair': 'poco nuvoloso',
      'partly': 'parzialmente nuvoloso',
      'cloudy': 'nuvoloso',
      'overcast': 'coperto',
      'fog': 'nebbia',
      'frz_fog': 'nebbia congelantesi',
      'mist': 'foschia',
      'haze': 'caligine',
      'smoke': 'fumo',
      'dust': 'polvere',
      'sand': 'sabbia',
      'ash': 'cenere',
      'drizzle': 'pioviggine',
      'rain': 'pioggia',
      'showers': 'rovescio',
      'tstorm': 'temporale',
      'snow': 'neve',
      'blsnow': 'scaccianeve',
      'sleet': 'nevischio',
      'frz_rain': 'pioggia congelantesi',
      'hail': 'grandine',
      'wind': 'vento',
      'funnel': 'nube a imbuto',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky debole';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky forte';
  }

  @override
  String get weather_skyLabel => 'Cielo';

  @override
  String get weather_temperature => 'Temperatura';

  @override
  String weather_feelsLike(String value) {
    return 'Percepita $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Punto di rugiada $value';
  }

  @override
  String weather_high(String value) {
    return 'Massima $value';
  }

  @override
  String weather_low(String value) {
    return 'Minima $value';
  }

  @override
  String weather_sea(String value) {
    return 'Mare $value';
  }

  @override
  String get weather_humidity => 'Umidità';

  @override
  String get weather_wind => 'Vento';

  @override
  String weather_gusts(String speed) {
    return 'raffiche a $speed';
  }

  @override
  String get weather_pressure => 'Pressione';

  @override
  String get weather_visibility => 'Visibilità';

  @override
  String get weather_cloud => 'Nuvolosità';

  @override
  String get weather_rain => 'Pioggia';

  @override
  String get weather_snow => 'Neve';

  @override
  String get weather_rainChance => 'Probabilità di pioggia o neve';

  @override
  String get weather_uv => 'Indice UV';

  @override
  String get weather_airQuality => 'Qualità dell\'aria';

  @override
  String get weather_lightning => 'Fulmine più vicino negli ultimi 15 minuti';

  @override
  String get weather_waves => 'Onde';

  @override
  String get weather_tide => 'Marea';

  @override
  String get weather_river => 'Livello del fiume / soglia di piena';

  @override
  String get weather_space => 'Meteo spaziale';

  @override
  String get weather_sun => 'Alba e tramonto';

  @override
  String get weather_station => 'Stazione';

  @override
  String get weather_alertInForce => 'Allerta in vigore';

  @override
  String get tray_voice => 'Messaggio vocale';

  @override
  String get voice_settingsTitle => 'Messaggi vocali';

  @override
  String voice_enableHint(String size) {
    return 'Registra, invia e ascolta messaggi vocali tramite la radio. Serve il modello vocale ($size) su questo telefono.';
  }

  @override
  String get voice_modelTitle => 'Modello vocale';

  @override
  String voice_modelNeeded(String size) {
    return 'Necessario per registrare e ascoltare i messaggi vocali: $size';
  }

  @override
  String get voice_downloadModel => 'Scarica il modello vocale';

  @override
  String get voice_deleteModel => 'Elimina il modello vocale';

  @override
  String get voice_deleteModelTitle => 'Eliminare il modello vocale?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Non si potranno registrare né ascoltare messaggi vocali finché non verrà scaricato di nuovo ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Modello vocale ($index di $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licenza del modello vocale ($index di $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licenze';
  }

  @override
  String get voice_licencesTitle => 'Licenze del modello vocale';

  @override
  String get voice_licencesIntro =>
      'I messaggi vocali vengono codificati con Mimi di Kyutai (CC BY 4.0) e ripuliti dal rumore di fondo con RNNoise di Xiph (BSD-3-Clause). Questi sono gli avvisi e le licenze che li accompagnano.';

  @override
  String get voice_licencesMissing =>
      'I testi delle licenze si scaricano con il modello vocale.';

  @override
  String get voice_noiseFilter => 'Filtro antirumore';

  @override
  String get voice_noiseFilterHint =>
      'Toglie il rumore di fondo prima di inviare un messaggio';

  @override
  String get voice_quality => 'Qualità del suono';

  @override
  String get voice_qualityLow => 'Bassa';

  @override
  String get voice_qualityMedium => 'Media';

  @override
  String get voice_qualityHigh => 'Alta';

  @override
  String get voice_qualityDrops =>
      'Un messaggio più lungo passa a una qualità inferiore per starci';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Circa $seconds s di parlato in ogni pacchetto';
  }

  @override
  String get voice_title => 'Messaggio vocale';

  @override
  String get voice_cantRead => 'Impossibile leggere questo messaggio vocale';

  @override
  String get voice_newer =>
      'Questo messaggio vocale richiede un MeshTrax più recente';

  @override
  String get voice_playOnPhone => 'Ascoltalo sul telefono';

  @override
  String get voice_getVoice => 'Attiva i messaggi vocali';

  @override
  String voice_getVoiceHint(String size) {
    return 'Per ascoltarlo, questo telefono ha bisogno del modello vocale: $size.';
  }

  @override
  String get voice_offHint =>
      'I messaggi vocali sono disattivati su questo telefono.';

  @override
  String get voice_getVoiceTitle => 'Attivare i messaggi vocali?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax scarica il modello vocale, $size, per poter registrare e ascoltare i messaggi vocali. Tieni aperto MeshTrax finché non ha finito; l\'avanzamento appare anche in Impostazioni App, Messaggi, Messaggi vocali.';
  }

  @override
  String get voice_play => 'Riproduci';

  @override
  String get voice_stop => 'Interrompi';

  @override
  String get voice_preparing => 'Preparazione…';

  @override
  String voice_partial(int have, int count) {
    return '$have di $count pacchetti';
  }

  @override
  String get voice_noMemory =>
      'Memoria libera insufficiente. Chiudi altre app, poi riprova.';

  @override
  String get voice_playFailed => 'Impossibile riprodurlo';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Messaggio vocale da $name: $have di $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'Il messaggio vocale di $name non è arrivato completo ($have di $count)';
  }

  @override
  String get voice_playWhatCame => 'Riproduci ciò che è arrivato';

  @override
  String get voice_notConnected =>
      'Connetti una radio per inviare un messaggio vocale';

  @override
  String get voice_radioTooOld =>
      'Il firmware di questa radio è troppo vecchio per inviare messaggi vocali. Serve la 1.15 o successiva.';

  @override
  String get voice_waitTitle => 'Attendi per inviare';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Attendi $minutes minuti',
      one: 'Attendi un minuto',
    );
    return '$_temp0: sulle frequenze MeshCore, le foto, i TREX e i messaggi vocali inviati tramite ripetitori condividono l\'etere.';
  }

  @override
  String get voice_starting => 'Avvio…';

  @override
  String get voice_recording => 'In registrazione';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · restano circa $left';
  }

  @override
  String get voice_recordHint =>
      'Le pause vengono accorciate. La registrazione si ferma da sola quando il messaggio è pieno.';

  @override
  String get voice_finishing => 'Completamento…';

  @override
  String get voice_full => 'Il messaggio è pieno';

  @override
  String voice_droppedTo(String quality) {
    return 'Qualità: $quality, così ci sta';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pacchetti',
      one: '1 pacchetto',
    );
    return '$length in $_temp0 + pacchetto di riparazione';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Poi foto, TREX e messaggi vocali tramite ripetitori attendono $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel è aperto: chiunque ci entri può ascoltarlo.';
  }

  @override
  String get voice_send => 'Invia';

  @override
  String get voice_listen => 'Ascolta';

  @override
  String get voice_again => 'Registra di nuovo';

  @override
  String get voice_nothingHeard => 'Non si è sentita nessuna voce';

  @override
  String get voice_noMicrophone =>
      'MeshTrax non ha il permesso di usare il microfono. Consentilo nelle impostazioni del telefono.';

  @override
  String get voice_failed => 'La registrazione si è interrotta';

  @override
  String get repair_settingsTitle => 'Aiuta gli altri a ricevere il resto';

  @override
  String get repair_settingsHint =>
      'Quando a qualcuno manca una parte di una foto, di un messaggio vocale o di un TREX che hai ricevuto, il tuo telefono può inviargliela. Invia per primo il telefono più vicino a quella persona.';

  @override
  String get repair_offerTitle => 'Aiutare gli altri a ricevere il resto?';

  @override
  String repair_offerBody(String channel) {
    return 'Foto, messaggi vocali e TREX viaggiano sulla rete mesh in piccoli pezzi. A volte un pezzo si perde e chi non lo ha tocca Chiedi il resto.\n\nQualcuno su $channel lo ha appena chiesto, e il tuo telefono ha i pezzi che gli mancano.\n\nAttiva questa opzione e il tuo telefono potrà inviargli quei pezzi. Invia per primo il telefono più vicino a quella persona, quindi di solito ne invia solo uno.\n\nOgni tanto usa un po\' del tempo della tua radio. Puoi cambiarlo quando vuoi nelle Impostazioni.';
  }

  @override
  String get repair_notNow => 'Non ora';

  @override
  String get repair_turnOn => 'Attiva';

  @override
  String keyClash_strip(int count) {
    return '$count contatti sulla radio hanno lo stesso inizio di chiave';
  }

  @override
  String get keyClash_title => 'Conflitto di chiavi sulla radio';

  @override
  String get keyClash_risk =>
      'I DM standard possono finire al contatto sbagliato o comparire nella chat sbagliata';

  @override
  String keyClash_messaged(String when) {
    return 'Ultimo invio: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Nessun messaggio inviato';

  @override
  String get keyClash_removeOthers => 'Rimuovi gli altri dalla radio';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Rimuovere $names dalla radio? Anche le chat con loro vengono eliminate.';
  }

  @override
  String keyClash_with(String names) {
    return 'Conflitto di chiave con $names';
  }

  @override
  String get gif_cantLoad => 'Impossibile caricare la GIF\nTocca per riprovare';

  @override
  String get gif_tapToLoad => 'Tocca per caricare la GIF';

  @override
  String get contacts_clockCorrected =>
      'L\'orologio del mittente è sbagliato: viene mostrata l\'ora di ricezione';

  @override
  String get appSettings_privacy => 'Privacy';

  @override
  String get appSettings_termsOfUse => 'Termini di utilizzo';

  @override
  String get appSettings_noBlocked =>
      'Nessun utente bloccato. Tieni premuto un messaggio per bloccare o segnalare il mittente.';

  @override
  String get appSettings_blockedContact => 'Contatto bloccato';

  @override
  String get appSettings_blockedChannelSender => 'Mittente del canale bloccato';

  @override
  String get appSettings_unblock => 'Sblocca';

  @override
  String get appSettings_connection => 'Connessione';

  @override
  String get appSettings_autoConnect => 'Connessione automatica all\'avvio';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Si connette automaticamente all\'ultimo dispositivo Bluetooth quando apri l\'app. Disconnettiti dal menu per scegliere un altro dispositivo.';

  @override
  String get appSettings_autoFavorite => 'Imposta come preferito quando chatti';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Segna automaticamente un contatto come preferito quando inizi una chat. La radio potrebbe sovrascrivere un contatto non preferito, quindi è consigliabile lasciarlo attivo.';

  @override
  String get appSettings_autoFavoriteOn => 'Preferito automatico attivato';

  @override
  String get appSettings_autoFavoriteOff => 'Preferito automatico disattivato';

  @override
  String get appSettings_inlineGifs => 'GIF nella chat';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Mostra i link di Giphy come GIF animate nella chat';

  @override
  String get appSettings_gifsAsLinks => 'Invia le GIF come link';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Invia un link https di Giphy invece di un codice g:. Chi usa app che non leggono i codici g: può toccare il link per vedere la GIF.';

  @override
  String get signal_wait => 'Attendi';

  @override
  String notification_reacted(String emoji) {
    return 'Ha reagito con $emoji';
  }

  @override
  String get notification_sentGif => 'Ha inviato una GIF';

  @override
  String get notification_sentDrawing => 'Ha inviato un disegno';

  @override
  String get background_title => 'MeshTrax in esecuzione';

  @override
  String get background_text => 'Mantiene la radio connessa';

  @override
  String get background_channelName => 'MeshTrax in background';

  @override
  String get background_channelDescription =>
      'Mantiene MeshTrax attivo in background.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Rimuove i contatti scoperti da questo dispositivo.';

  @override
  String get discoveredContacts_includeRepeaters => 'Includi i ripetitori';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Più vecchi di $days giorni',
      one: 'Più vecchi di 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Eliminati i contatti scoperti più vecchi di $days giorni.',
      one: 'Eliminati i contatti scoperti più vecchi di 1 giorno.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Tutti i contatti scoperti';

  @override
  String get discoveredContacts_deletedAll =>
      'Eliminati tutti i contatti scoperti.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed su $total non riusciti: $first',
      one: '1 su $total non riuscito: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Nuovo tentativo ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'tramite $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Sconosciuto [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'es. ab12';

  @override
  String get common_unknown => 'Sconosciuto';

  @override
  String get backup_abortedNotConnected =>
      'Backup interrotto: la radio non è connessa';

  @override
  String backup_abortedTimeout(String step) {
    return 'Backup interrotto: $step non è terminata in tempo';
  }

  @override
  String get backup_stepChannelSync => 'la sincronizzazione dei canali';

  @override
  String get backup_stepContactSync => 'la sincronizzazione dei contatti';

  @override
  String get backup_stepFullContactSync =>
      'la sincronizzazione completa dei contatti';

  @override
  String get restore_identityNotAccepted =>
      'La chiave di identità della radio non è stata accettata';

  @override
  String restore_notAccepted(String what) {
    return 'Non accettato: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'Il comando «$command» non è stato accettato';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'Il comando «$command» non ha ricevuto risposta';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'Il canale «$name» non è stato accettato';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'Lo slot del canale $slot non è stato accettato';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'Lo slot del canale $slot non è stato svuotato';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'Il contatto «$name» non è stato accettato';
  }

  @override
  String get restore_identityNotConfirmed =>
      'La radio non ha confermato in tempo l\'identità ripristinata';

  @override
  String get restore_contactsStillSyncing =>
      'L\'elenco dei contatti era ancora in sincronizzazione quando il ripristino è terminato';

  @override
  String channelHealth_noName(int slot) {
    return 'Lo slot $slot ha una chiave ma nessun nome.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Canale duplicato: gli slot $slots condividono la stessa chiave ($name). Elimina lo slot in più.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'I canali $names condividono lo stesso hash in onda: la consegna funziona ancora, ma la decodifica è più lenta e chi ascolta vede un traffico identico.';
  }

  @override
  String get restore_whyNotInBackup => 'non presente nel backup';

  @override
  String get restore_whyUnsupported =>
      'non supportato dal firmware di questa radio';

  @override
  String get restore_whyOnOffOnly =>
      'questa radio può solo attivarlo o disattivarlo, e il backup consente alcuni tipi ma non altri';

  @override
  String get restore_whyNoWifi => 'questa radio non ha il WiFi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'La ripetizione del client è stata disattivata: la frequenza salvata non consente la ripetizione';

  @override
  String get restore_wifiPasswordNote =>
      'Password WiFi (i backup non la conservano mai: inseriscila nelle impostazioni WiFi, poi riavvia la radio)';

  @override
  String get restore_labelRadioSettings => 'Impostazioni radio';

  @override
  String get restore_labelTxPower => 'Potenza di trasmissione';

  @override
  String get restore_labelPathHashSize => 'Dimensione dell\'hash del percorso';

  @override
  String get restore_labelTelemetryAdvert =>
      'Impostazioni di telemetria e annunci';

  @override
  String get restore_labelAutoAddSettings =>
      'Impostazioni di aggiunta automatica dei contatti';

  @override
  String get restore_labelFloodScope => 'Regione di inondazione predefinita';

  @override
  String get restore_labelTuning => 'Impostazioni di regolazione';

  @override
  String restore_labelSetting(String key) {
    return 'Impostazione $key';
  }

  @override
  String get restore_labelClientRepeat => 'Ripetizione del client';

  @override
  String get restore_labelTelemetrySharing => 'Condivisione della telemetria';

  @override
  String get restore_labelAutoAdd => 'Aggiunta automatica dei contatti';

  @override
  String get restore_labelAutoAddHops =>
      'Limite di salti per l\'aggiunta automatica';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Impostazioni radio $names';
  }

  @override
  String get restore_labelCliSettings => 'Impostazioni da riga di comando';

  @override
  String get restore_labelWifi => 'WiFi';

  @override
  String get backup_notSavedTelemetry => 'condivisione della telemetria';

  @override
  String get backup_notSavedAdvertLocation => 'posizione negli annunci';

  @override
  String get backup_notSavedMultiAcks => 'conferme multiple';

  @override
  String get backup_notSavedAutoAdd => 'aggiunta automatica dei contatti';

  @override
  String get backup_notSavedAutoAddHops =>
      'limite di salti per l\'aggiunta automatica';

  @override
  String get backup_notSavedClientRepeat => 'ripetizione del client';

  @override
  String get backup_notSavedPathHash => 'dimensione dell\'hash del percorso';

  @override
  String get backup_notSavedFloodScope => 'regione di inondazione predefinita';

  @override
  String get backup_notSavedTuning => 'regolazione';

  @override
  String get backup_notSavedCli => 'impostazioni da riga di comando';

  @override
  String get settings_infoFirmwareVersion => 'Versione del firmware';

  @override
  String get settings_infoProtocolVersion => 'Versione del protocollo';

  @override
  String get settings_infoTransportType => 'Tipo di connessione';

  @override
  String get settings_infoCurrentTxPower => 'Potenza di trasmissione attuale';

  @override
  String get settings_infoMaxTxPower => 'Potenza di trasmissione massima';

  @override
  String get settings_infoFrequency => 'Frequenza';

  @override
  String get settings_infoSpreadingFactor => 'Fattore di spreading (SF)';

  @override
  String get settings_infoCodingRate => 'Tasso di codifica (CR)';

  @override
  String get settings_pathHashSize => 'Dimensione dell\'hash del percorso';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Imposta la dimensione dell\'hash del percorso (1-2 byte)';

  @override
  String get settings_forgetRoutes => 'Dimentica tutti i percorsi';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Reimpara ogni percorso con la dimensione dell\'hash attuale. Il prossimo messaggio a ogni contatto viene inviato una volta per inondazione.';

  @override
  String get settings_purgeContacts => 'Elimina contatti';

  @override
  String get settings_purgeContactsSubtitle =>
      'Rimuovi dal dispositivo i contatti non preferiti';

  @override
  String get settings_backUp => 'Esegui il backup di questa radio';

  @override
  String get settings_backUpSubtitle =>
      'Salva in un file l\'identità, le impostazioni, i canali e i contatti della radio e le impostazioni dell\'app';

  @override
  String get settings_restore => 'Ripristina questa radio';

  @override
  String get settings_restoreSubtitle =>
      'Configura la radio da un file di backup';

  @override
  String get settings_noLearnedRoutes => 'La radio non ha percorsi appresi.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'La radio conserva $routes percorsi appresi',
      one: 'La radio conserva 1 percorso appreso',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes byte',
      one: '1 byte',
    );
    return '$_temp0, ognuno con la dimensione dell\'hash con cui è stato appreso. Dimenticarli fa sì che il prossimo messaggio a ogni contatto venga inviato una volta per inondazione e reimpari il percorso a $_temp1.';
  }

  @override
  String get settings_forget => 'Dimentica';

  @override
  String get settings_forgettingRoutes => 'Eliminazione dei percorsi…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count percorsi dimenticati.',
      one: '1 percorso dimenticato.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Scegli il numero di byte per salto. Hash più grandi riducono le collisioni ma diminuiscono il numero massimo di salti (1 byte ≈ 64 salti, 2 byte ≈ 32 salti).';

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
      'Dimensione dell\'hash del percorso aggiornata.';

  @override
  String get settings_purgeContactsConfirm =>
      'Questo rimuoverà i contatti dalla memoria del dispositivo. Non si può annullare se non hai un backup.';

  @override
  String get settings_purgeIncludeFavorites => 'Includi i preferiti';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Se selezionato, verranno rimossi anche i contatti con la stella.';

  @override
  String get settings_purge => 'Elimina';

  @override
  String get settings_backUpConfirmTitle =>
      'Eseguire il backup di questa radio?';

  @override
  String get settings_backUpConfirm =>
      'Il backup salva l\'identità, il nome, le impostazioni radio, i canali e i contatti della radio, oltre alle impostazioni di questa app.\n\nIl file contiene la chiave privata della radio, le chiavi dei canali e le password salvate dei ripetitori. Chiunque abbia il file può leggere i tuoi messaggi e inviare come questa radio, quindi conservalo in un posto sicuro.\n\nVengono salvate solo le impostazioni che il firmware di questa radio comunica. Quelle che esistono solo sullo schermo della radio stessa (come il cicalino) non sono incluse.';

  @override
  String get settings_backUpAction => 'Esegui backup';

  @override
  String get settings_backupReadingSettings =>
      'Lettura delle impostazioni radio...';

  @override
  String get settings_backingUp => 'Backup in corso';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Lettura del contatto $done di $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Backup non riuscito: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Backup salvato in: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'versione sconosciuta';

  @override
  String get settings_backupSavedNoKey =>
      'Backup salvato senza la chiave di identità';

  @override
  String get settings_backupSaved => 'Backup salvato';

  @override
  String get settings_backupNoKeyExplained =>
      'Il firmware di questa radio non consente di esportare la chiave di identità. Ripristinando questo backup la radio avrà una nuova identità, e i tuoi contatti dovranno prima riceverla prima di poterle scrivere.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'Il firmware di questa radio ($firmware) non comunica queste impostazioni, quindi non sono state salvate: $settings. Ripristinando questo backup restano come sono sulla radio.';
  }

  @override
  String get settings_backupParseFailed =>
      'Impossibile leggere i dati del backup. Assicurati che sia un file di backup MeshTrax valido.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ripristino di $count contatti...',
      one: 'Ripristino di 1 contatto...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored =>
      'Contatti ripristinati correttamente.';

  @override
  String get settings_restoreConfirmTitle => 'Ripristinare questa radio?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contatti',
      one: '1 contatto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canali',
      one: '1 canale',
    );
    return 'Backup di «$name», con $_temp0 e $_temp1.';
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
      other: '$contacts contatti',
      one: '1 contatto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canali',
      one: '1 canale',
    );
    return 'Backup di «$name», creato il $made, con $_temp0 e $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Questo sostituisce tutto sulla radio connessa: identità, nome, impostazioni radio, canali e contatti. Non si può annullare.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Questo sostituisce tutto sulla radio connessa: identità, nome, impostazioni radio, canali e contatti. Puoi anche sovrascrivere le impostazioni di questa app con quelle del backup. Non si può annullare.';

  @override
  String get settings_restoreNoIdentity =>
      'Questo backup non ha la chiave di identità, quindi la radio mantiene l\'identità attuale.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'Il backup proviene da una radio con firmware più recente ($backup) di questa ($radio). Le impostazioni che questa radio non ha restano come sono.';
  }

  @override
  String get settings_restoreRadioOnly => 'Solo la radio';

  @override
  String get settings_restoreRadioAndApp => 'Radio + impostazioni dell\'app';

  @override
  String get settings_restoreAction => 'Ripristina';

  @override
  String get settings_restoreStarting => 'Avvio...';

  @override
  String get settings_restoring => 'Ripristino in corso';

  @override
  String get settings_restoreStepIdentity => 'Ripristino dell\'identità...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Scrittura delle impostazioni ($done di $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Scrittura dei canali ($done di $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Rimozione dei contatti non presenti nel backup ($done di $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Scrittura dei contatti ($done di $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Rilettura della radio...';

  @override
  String settings_restoreFailed(String error) {
    return 'Ripristino non riuscito: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contatti',
      one: '1 contatto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canali',
      one: '1 canale',
    );
    return '$_temp0 e $_temp1 ripristinati.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'La radio ora usa l\'identità del backup. Se la radio originale è ancora configurata, tieni accesa solo una delle due.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'Il firmware di questa radio non consente di importare una chiave di identità, quindi mantiene la propria.';

  @override
  String get settings_restoreIdentityMissing =>
      'Il backup non ha la chiave di identità, quindi la radio mantiene la propria.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count contatti non presenti nel backup sono stati rimossi dalla radio.',
      one: '1 contatto non presente nel backup è stato rimosso dalla radio.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count canali non entravano in questa radio e sono stati saltati.',
      one: '1 canale non entrava in questa radio ed è stato saltato.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problemi:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Lasciato invariato:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Riavvia l\'app per applicare tutte le impostazioni ripristinate.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Ripristino terminato con problemi';

  @override
  String get settings_restoreComplete => 'Ripristino completato';

  @override
  String get settings_restoreRestartRadio => 'Riavvia la radio';

  @override
  String get settings_restoreDone => 'Fatto';

  @override
  String get nearby_listening => 'In ascolto...';

  @override
  String get nearby_repeater => 'Ripetitore';

  @override
  String get nearby_up => '↑ Su';

  @override
  String get nearby_down => '↓ Giù';

  @override
  String get nearby_waiting => 'In attesa di risposte...';

  @override
  String get nearby_noneHeard => 'Nessun ripetitore sentito finora.';

  @override
  String get nearby_asking => 'Richiesta ai ripetitori che ti sentono...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Finora hanno risposto $count ripetitori...',
      one: 'Finora ha risposto 1 ripetitore...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Tocca Discover per chiedere quali ripetitori ti sentono in questo momento.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Nessun ripetitore ha risposto ($ago fa). I ripetitori rispondono al massimo 4 volte ogni 2 minuti, quindi riprova tra poco.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Hanno risposto $count ripetitori ($ago fa)',
      one: 'Ha risposto 1 ripetitore ($ago fa)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'ha risposto $ago fa';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'sentito $ago fa';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count condividono $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'il più vicino a $distance';
  }

  @override
  String get nearby_noPosition => 'nessuna posizione';

  @override
  String get nearby_notInContacts => 'Non è nei contatti';

  @override
  String nearby_ambiguous(int count) {
    return '$count contatti condividono questo codice: impossibile sapere quale';
  }

  @override
  String get nearby_codeOnly =>
      'Se ne conosce solo il codice: usa Discover per accedere';

  @override
  String contacts_autoAdded(String name) {
    return '$name è stato aggiunto automaticamente ai contatti.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'Impossibile salvare $name nei contatti.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Fotocamera non supportata.\nUsa il pulsante della galleria.';

  @override
  String get qr_cameraPermissionDenied =>
      'Permesso fotocamera negato.\nAttiva l\'accesso alla fotocamera nelle impostazioni.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Fotocamera non supportata su questo dispositivo.';

  @override
  String qr_cameraFailed(String details) {
    return 'Impossibile avviare la fotocamera.\n$details';
  }

  @override
  String get map_failedToLoad => 'Impossibile caricare la mappa.';

  @override
  String get offlineMaps_startFailed => 'Impossibile avviare il download';

  @override
  String get offlineMaps_restartFailed => 'Impossibile riprendere il download';

  @override
  String get offlineMaps_installFailed => 'Impossibile installare la mappa';

  @override
  String get offlineMaps_copyDriveRemoved => 'L\'unità è stata rimossa';

  @override
  String get terms_title => 'Linee guida della community';

  @override
  String get terms_body =>
      'MeshTrax ti permette di scambiare messaggi su una rete mesh LoRa decentralizzata. Continuando accetti i nostri Termini d\'uso:\n\n• Nessun contenuto discutibile, offensivo, molesto o illegale.\n• Tolleranza zero per questi contenuti e comportamenti.\n• Puoi segnalare contenuti e bloccare utenti da qualsiasi messaggio.\n\nI contenuti viaggiano da dispositivo a dispositivo; lo sviluppatore non li ospita né li controlla, ma interviene sulle segnalazioni. Trovi i Termini completi in Impostazioni → Privacy.';

  @override
  String get terms_decline => 'Rifiuta';

  @override
  String get terms_agree => 'Accetto';

  @override
  String get report_noEmailApp =>
      'Nessuna app email disponibile per inviare la segnalazione.';

  @override
  String get offlineMaps_fileMissing => 'Il file scaricato non si trova';

  @override
  String get offlineMaps_checkFailed => 'Il file non ha superato la verifica';

  @override
  String get offlineMaps_notOnDrive => 'Il file non è sull\'unità';

  @override
  String get offlineMaps_copyFailed => 'Impossibile copiare dall\'unità';

  @override
  String get offlineMaps_couldNotCheck =>
      'Impossibile verificare il file scaricato';

  @override
  String get offlineMaps_noConnection => 'Nessuna connessione al server';

  @override
  String get offlineMaps_storageOrNetworkError =>
      'Errore di archiviazione o di rete';

  @override
  String get offlineMaps_badAddress => 'Indirizzo di download non valido';

  @override
  String get offlineMaps_resumeFailed =>
      'Impossibile continuare il download da dove si era interrotto';

  @override
  String get offlineMaps_unknownError => 'Errore sconosciuto';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Impossibile installare il file scaricato';

  @override
  String get healthRule_radioNameTitle =>
      'La radio ha ancora il nome predefinito';

  @override
  String get healthRule_radioNameWhy =>
      'La tua radio usa ancora il nome predefinito, una sequenza di lettere e numeri, quindi nessuno capisce chi sei.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'La radio non usa una preimpostazione regionale';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Le impostazioni della radio non corrispondono a nessuna preimpostazione regionale dell\'app. Se la tua rete locale usa una preimpostazione, potresti non sentirla o non essere sentito.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'La radio è ancora sulla frequenza di fabbrica';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Fuori da UE, Regno Unito e Svizzera, scegli la preimpostazione della tua regione per sentire la tua rete locale ed essere sentito. Se corrisponde già alla tua rete locale, tocca «Non mostrare più».';

  @override
  String get healthRule_radioPositionTitle => 'La radio non ha una posizione';

  @override
  String get healthRule_radioGpsTitle => 'Il GPS è spento';

  @override
  String get healthRule_radioGpsFix => 'Accendi il GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'L\'aggiunta automatica degli utenti è disattivata';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Le persone che senti non vengono salvate sulla radio, che può leggere i messaggi diretti solo dai contatti salvati. Una persona nuova non può raggiungerti finché non la aggiungi.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Attiva l\'aggiunta automatica degli utenti.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'L\'aggiunta automatica dei ripetitori è attiva';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Ogni ripetitore che senti occupa un posto nell\'elenco dei contatti limitato della radio, lasciando meno spazio alle persone. L\'app elenca comunque quelli che sente, quindi puoi aggiungerne uno quando ti serve.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Disattiva l\'aggiunta automatica dei ripetitori.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'L\'aggiunta automatica dei server delle stanze è attiva';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Ogni server delle stanze che senti occupa un posto nell\'elenco dei contatti limitato della radio, lasciando meno spazio alle persone. L\'app elenca comunque quelli che sente, quindi puoi aggiungere quelli che usi.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Disattiva l\'aggiunta automatica dei server delle stanze.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'L\'aggiunta automatica dei sensori è attiva';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Ogni sensore che senti occupa un posto nell\'elenco dei contatti limitato della radio, lasciando meno spazio alle persone. L\'app elenca comunque quelli che sente, quindi puoi aggiungere quelli che usi.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Disattiva l\'aggiunta automatica dei sensori.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'La sostituzione del contatto più vecchio è disattivata';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Quando l\'elenco dei contatti è pieno, i nuovi contatti non vengono salvati. Questa impostazione fa spazio sostituendo il contatto più vecchio che non è tra i preferiti. Un contatto sostituito esce dalle tue chat quando i suoi messaggi sono stati letti, e i messaggi restano. Rispondergli lo aggiunge di nuovo.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Attiva la sostituzione del contatto più vecchio.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Questa radio ripete il traffico degli altri';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'La ripetizione client è attiva. Una radio collegata al telefono che ripete aggiunge rumore alla rete e consuma la batteria più in fretta.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'La radio usa codici ripetitore da 1 byte';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder non può imparare dai codici da 1 byte perché troppi ripetitori hanno lo stesso, quindi non funzionerà bene. Passa ai codici da 2 byte. I ripetitori con firmware precedente alla 1.14 non li inoltrano.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Passa questa radio ai codici ripetitore da 2 byte.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'Il firmware della radio è precedente alla $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Un firmware più recente corregge errori e aggiunge funzioni che questa app può usare. Per aggiornarlo serve un computer con Chrome o Edge.';

  @override
  String get healthRule_firmwareFlasher => 'Apri il flasher del firmware';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Questa radio non può inoltrare, quindi la modalità TRAX non funzionerà';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'La modalità TRAX ha bisogno che la radio inoltri per il gruppo, e per questo serve il firmware 1.13 o più recente. Sul campo non c\'è internet per aggiornarla, quindi aggiornala prima del viaggio.';

  @override
  String get healthRule_radioClockTitle =>
      'L\'orologio della radio è molto sbagliato';

  @override
  String get healthRule_radioClockWhy =>
      'La radio mette la propria ora sui suoi annunci e sul momento in cui ha sentito per l\'ultima volta ogni contatto. Quando l\'orologio è molto sbagliato, le altre radio possono mostrare per te un\'ora sbagliata e potrebbero ignorare i tuoi annunci.';

  @override
  String get healthRule_radioClockFix =>
      'Imposta l\'orologio della radio da questo dispositivo.';

  @override
  String get healthRule_radioClockAhead =>
      'L\'orologio della radio è avanti rispetto a questo dispositivo. Il firmware non porta indietro un orologio, quindi l\'app non può correggerlo.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'La tabella dei contatti è quasi piena';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Quando l\'elenco dei contatti della radio è pieno, non può aggiungere nessuno di nuovo, a meno che non sostituisca il contatto più vecchio che non è tra i preferiti.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'La memoria della radio è quasi piena';

  @override
  String get healthRule_radioStorageFullWhy =>
      'La radio conserva contatti e impostazioni in una piccola memoria flash. Quando si riempie, i salvataggi possono non riuscire.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'La batteria della radio è scarica';

  @override
  String get healthRule_radioChannelsTitle =>
      'Gli slot dei canali richiedono attenzione';

  @override
  String get healthRule_radioChannelsWhy =>
      'Due slot hanno la stessa chiave, uno slot con chiave non ha nome, oppure due canali sembrano uguali in onda. I dettagli sono qui sotto.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Un\'altra app sembra usare questa radio';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Messaggi e impostazioni possono confondersi. Chiudi l\'altra app. Questo avviso resta finché non ti riconnetti.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'I ripetitori vicini ripetono solo i messaggi con una regione';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'I ripetitori che hanno risposto di recente al tuo Discover non inoltrano i messaggi senza regione, come Public. Metti i tuoi canali in una regione che inoltrano: Impostazioni → Regioni le elenca.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'La regione di un canale non viene inoltrata qui vicino';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Nessun ripetitore che ha risposto di recente al tuo Discover inoltra queste regioni, quindi i messaggi di questi canali non vanno oltre le radio a portata.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Download consentiti con i dati mobili';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Scarica solo con Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Tema della mappa';

  @override
  String get healthRule_appMapThemeFix => 'Usa il tema chiaro della mappa.';

  @override
  String get healthRule_appNotificationsOffTitle =>
      'Le notifiche sono disattivate';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Non saprai dei nuovi messaggi se l\'app non è aperta.';

  @override
  String get healthRule_appNotificationsOffFix => 'Attiva le notifiche.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Questo dispositivo blocca le notifiche';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Le notifiche sono attive in MeshTrax, ma questo dispositivo non le consente tutte, quindi alcune o tutte non compariranno.';

  @override
  String get healthRule_appSosDndTitle =>
      'Gli avvisi SOS non superano Non disturbare';

  @override
  String get healthRule_appSosDndWhy =>
      'Se qualcuno del tuo gruppo invia un SOS di notte mentre questo telefono è in Non disturbare, il telefono lo tiene in silenzio o non lo mostra affatto, quindi non ti sveglierà. Consenti agli avvisi SOS di ignorare Non disturbare.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'Il volume della sveglia è spento o basso';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Un avviso SOS suona al volume della sveglia di questo telefono, quello che usa la sua sveglia, non al volume della suoneria o dei contenuti multimediali. Se è spento o basso, un SOS di notte potrebbe non svegliarti.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Le notifiche dei messaggi diretti sono disattivate';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Non saprai che qualcuno ti ha inviato un messaggio diretto se l\'app non è aperta.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Attiva le notifiche dei messaggi diretti.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Le notifiche dei messaggi dei canali sono disattivate';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Non saprai dei nuovi messaggi nei tuoi canali se l\'app non è aperta. Se un canale è troppo attivo, silenzia invece quel canale.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Attiva le notifiche dei messaggi dei canali.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Le notifiche delle menzioni sono disattivate';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Non saprai quando qualcuno ti menziona o ti risponde. Con queste attive, lo vieni a sapere anche nei canali che hai silenziato.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Attiva le notifiche delle menzioni.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Le notifiche degli annunci sono attive';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Ricevi una notifica ogni volta che si sente una nuova radio o un nuovo ripetitore, e su una rete affollata si accumulano in fretta.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Disattiva le notifiche degli annunci.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'Il canale Public ti invia notifiche';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Chiunque sulla rete può scrivere in Public, quindi può notificarti spesso. Silenzialo e lascia attive le notifiche delle menzioni: saprai comunque quando qualcuno parla con te o di te.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Silenzia il canale Public.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'Il tracciamento dei messaggi è disattivato';

  @override
  String get healthRule_appMessageTracingFix =>
      'Attiva il tracciamento dei messaggi.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'I messaggi diretti hanno troppo pochi tentativi';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Con meno di 4 tentativi, un messaggio diretto ha un tentativo su un percorso prima che l\'app lo mandi in inondazione su tutta la rete. Con 4 o 5 può avere prima un secondo tentativo su un percorso, se l\'app ne ha uno da provare, così più messaggi arrivano senza inondazione. Altrimenti il tentativo in più va in inondazione.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Imposta i tentativi dei messaggi diretti a 4.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Ripetizioni dei messaggi dei canali';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Imposta le ripetizioni dei messaggi dei canali a 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Dai più tentativi ai messaggi dei canali non sentiti';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Quando la tua radio non sente nessun ripetitore inoltrare un messaggio di canale, MeshTrax lo invia di nuovo al massimo una volta. Con «Verifica gli invii con gli osservatori» attivo, chiede prima al server degli osservatori e non reinvia mai un messaggio che un osservatore ha sentito, quindi i tentativi in più vanno solo ai messaggi che davvero non sono partiti. «Correggi» imposta le ripetizioni dei canali a 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Imposta le ripetizioni dei messaggi dei canali a 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Le nuove chat non vengono messe tra i preferiti';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Quando l\'elenco dei contatti è pieno, la radio può sostituire un contatto che non è tra i preferiti. Mettere le persone tra i preferiti quando inizi una chat le tiene sulla radio.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Metti automaticamente le nuove chat tra i preferiti.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Le chat si aprono all\'ultimo messaggio';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Una chat con messaggi non letti si apre al più recente, quindi puoi perdere quelli precedenti. Con «Vai al messaggio più vecchio non letto» parti dal primo che non hai letto.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Attiva «Vai al messaggio più vecchio non letto».';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Tutti i mittenti del canale hanno lo stesso colore del nome';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Dare a ogni mittente il proprio colore rende più facile vedere chi ha detto cosa in un canale affollato.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Attiva i nomi mittente colorati.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'La formattazione del testo è disattivata';

  @override
  String get healthRule_appTextFormattingWhy =>
      'I messaggi mostrano i caratteri grezzi, come **grassetto**, invece della formattazione che indicano.';

  @override
  String get healthRule_appTextFormattingFix =>
      'Attiva la formattazione del testo.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'La connessione automatica all\'ultima radio è disattivata';

  @override
  String get healthRule_appAutoConnectFix =>
      'Attiva la connessione automatica all\'ultima radio.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'I contatti vengono scaricati per intero a ogni connessione';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Ogni volta che l\'app si connette scarica tutto l\'elenco dei contatti, il che può richiedere 25 secondi con qualche centinaio di contatti. La sincronizzazione incrementale chiede solo ciò che è cambiato, quindi riconnettersi è molto più veloce.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Attiva la sincronizzazione incrementale dei contatti.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder è disattivato';

  @override
  String get healthRule_appPathfinderWhy =>
      'La tua radio ricorda un percorso per ogni contatto e manda in inondazione tutta la rete quando quel percorso non funziona. Pathfinder impara i percorsi da tutto ciò che la radio sente, prova prima i migliori e ricorre all\'inondazione solo come ultima risorsa. Ha bisogno di qualche ora di ascolto prima di aiutare, e finché non ha imparato un percorso, i messaggi a quel contatto vanno in inondazione.';

  @override
  String get healthRule_appPathfinderFix => 'Attiva Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'Il log di debug dell\'app è attivo';

  @override
  String get healthRule_appDebugLogWhy =>
      'Il log di debug conserva fino a 20.000 righe, in memoria e in un file. Disattivalo, a meno che tu non stia cercando la causa di un problema.';

  @override
  String get healthRule_appDebugLogFix => 'Disattiva il log di debug.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Il telefono potrebbe mettere MeshTrax in sospensione';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Questo telefono può fermare le app in background per risparmiare batteria, e così interrompe la radio. I messaggi possono smettere di arrivare a schermo spento.';
}
