// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get tray_photo => 'Foto';

  @override
  String get photo_settingsTitle => 'Fotos';

  @override
  String photo_enableHint(String size) {
    return 'Envía y ve fotos por la radio. Necesita el modelo de fotos ($size) en este teléfono.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Foto para $channel';
  }

  @override
  String get photo_squareIntro =>
      'Elige una foto y luego el cuadrado que quieres enviar.';

  @override
  String get photo_takePhoto => 'Tomar una foto';

  @override
  String get photo_choosePhoto => 'Elegir una foto';

  @override
  String get photo_chooseAnother => 'Elegir otra foto';

  @override
  String get photo_cropHint =>
      'Mueve y haz zoom hasta que lo importante llene el cuadrado.';

  @override
  String get photo_preview => 'Vista previa';

  @override
  String get photo_changeCrop => 'Cambiar el recorte';

  @override
  String get photo_checkingAndCoding => 'Comprobando y codificando la foto…';

  @override
  String get photo_modelMissing =>
      'El modelo de fotos no está en este dispositivo. Activa Fotos en Configuración de la App, Mensajería, para descargarlo.';

  @override
  String get photo_previewNoMemory =>
      'No hay memoria suficiente aquí para mostrar lo que verán los demás. Aun así puedes enviarla.';

  @override
  String get photo_rebuildingPreview =>
      'Reconstruyendo lo que verán los demás… unos 20 segundos';

  @override
  String photo_prepareFailed(String error) {
    return 'No se pudo preparar la foto: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Esta foto no se puede enviar: el control de seguridad la marcó.';

  @override
  String get photo_tagTitle => 'Etiqueta (opcional)';

  @override
  String get photo_blurFaces => 'Difuminar caras';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count caras difuminadas',
      one: '1 cara difuminada',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count caras cubiertas de gris: difuminada, la foto no pasaba el control de seguridad',
      one: '1 cara cubierta de gris: difuminada, la foto no pasaba el control de seguridad',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Incluir la ubicación';

  @override
  String get photo_noPosition => 'Tu radio no tiene ubicación';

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
    return '$position, con un margen de unos $distance';
  }

  @override
  String get photo_zeroHop => 'Cero saltos';

  @override
  String get photo_subjectOnly => 'Solo el sujeto';

  @override
  String get photo_autoCrop => 'Recorte automático';

  @override
  String get photo_tapWhatMatters =>
      'Toca lo importante. Toca más cosas para añadirlas.';

  @override
  String get photo_outlining => 'Delineando…';

  @override
  String get photo_clearTaps => 'Borrar';

  @override
  String get photo_nothingThere =>
      'Ahí no hay nada que delinear. Toca en el centro del objeto.';

  @override
  String get photo_zeroHopNearbyOnly => 'Este canal está en «Solo cerca»';

  @override
  String get photo_repairPacket => 'Paquete de reparación';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paquetes',
      one: '1 paquete',
    );
    return '$_temp0 · unos $sendTime de envío';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'En las frecuencias de MeshCore, una radio envía una foto a través de repetidores cada $gap minutos. Puedes enviar otra a través de repetidores en $minutes min, o una con cero saltos ahora.';
  }

  @override
  String get photo_send => 'Enviar';

  @override
  String get photo_sending => 'Enviando…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Paquete $sent de $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Paquete $sent de $total (reparación)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Paquete $sent de $total, otra vez';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Paquete $sent de $total: preguntando a los observadores';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Paquete $sent de $total: esperando a un repetidor que oiga esta radio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Próxima foto a través de repetidores en $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'En las frecuencias de MeshCore, las fotos comparten las ondas con todos: tras una foto de $packets paquetes a través de repetidores, la siguiente espera $gap minutos. Una foto con cero saltos solo llega a las radios cercanas a ti, y puede salir ya.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'Las fotos a través de repetidores esperan tras la última';

  @override
  String photo_getPhotosHint(String size) {
    return 'Para verla, este teléfono necesita el modelo de fotos: $size.';
  }

  @override
  String get photo_photosOffHint =>
      'Las fotos están desactivadas en este teléfono.';

  @override
  String get photo_getPhotos => 'Activar fotos';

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
  String get photo_getPhotosTitle => '¿Activar fotos?';

  @override
  String photo_getPhotosBody(String size) {
    return 'MeshTrax descarga el modelo de fotos, $size, para poder mostrar las fotos que recibes. Mantén MeshTrax abierto hasta que termine; también se ve en Configuración de la App, Mensajería, Fotos.';
  }

  @override
  String get photo_getPhotosWifi => 'La descarga espera al Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got de $total paquetes';
  }

  @override
  String photo_receivingLost(int lost) {
    String _temp0 = intl.Intl.pluralLogic(
      lost,
      locale: localeName,
      other: '$lost perdidos',
      one: '$lost perdido',
    );
    return '$_temp0';
  }

  @override
  String get photo_askForRest => 'Pedir el resto';

  @override
  String photo_askIn(String time) {
    return 'Pedir en $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count paquetes pedidos',
      one: '1 paquete pedido',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Pidiendo…';

  @override
  String get photo_othersAsked => 'Alguien lo pidió; esperando';

  @override
  String get photo_askFailed => 'No se pudo pedir el resto';

  @override
  String get photo_waitingToSend => 'Esperando para enviar';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Enviada · los repetidores retransmitieron $heard de sus $total paquetes';
  }

  @override
  String get photo_stopSending => 'Detener el envío';

  @override
  String get photo_sendStopped => 'Envío detenido';

  @override
  String photo_notSent(String error) {
    return 'No enviada: $error';
  }

  @override
  String get photo_errorNotConnected => 'no hay conexión con una radio';

  @override
  String get photo_errorNoAnswer => 'la radio no respondió';

  @override
  String get photo_errorUnheard => 'ningún repetidor oyó esta radio';

  @override
  String photo_errorRefused(int code) {
    return 'la radio rechazó un paquete (error $code)';
  }

  @override
  String get photo_confirmTitle => 'Enviar foto';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Fotos en $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'La mayoría aquí no la verá: solo MeshTrax muestra fotos.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Esta foto ocupa $airtime de emisión, tanto como $messages mensajes de texto.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Cada repetidor que la retransmite la vuelve a enviar entera, en una frecuencia que comparten todos a tu alrededor.';

  @override
  String get photo_openChannelBetter =>
      'Mejor: cero saltos cuando las personas están cerca, o un canal privado con quienes quieren fotos. Recorta ajustado: una imagen más simple son menos paquetes.';

  @override
  String get photo_dontShowAgain => 'No volver a mostrar';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets paquetes, $airtime de emisión: tanto como $messages mensajes de texto.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Cualquiera en $channel que use MeshTrax puede verla. Otras apps no muestran fotos.';
  }

  @override
  String get photo_confirmFlood =>
      'Cada repetidor que la oye la vuelve a enviar.';

  @override
  String get photo_confirmZeroHop =>
      'Cero saltos: solo la reciben las radios al alcance directo.';

  @override
  String get photo_label => 'Reconstruida por IA';

  @override
  String get photo_tapToView => 'Toca para ver';

  @override
  String get photo_enhance => 'Mejorar 4×';

  @override
  String get photo_enhancing => 'Mejorando…';

  @override
  String get photo_save => 'Guardar';

  @override
  String get photo_saved => 'Guardada en tus fotos';

  @override
  String get photo_saveFailed => 'No se pudo guardar la foto.';

  @override
  String get photo_details => 'Acerca de esta foto';

  @override
  String photo_caption(int bytes) {
    return 'Reconstruida por un modelo de IA a partir de $bytes bytes. Los detalles finos se generan, no se envían: los letreros y el texto no llegan. No es un registro de lo que había allí.';
  }

  @override
  String get photo_enlargedNote =>
      'Mejorada 4× en este teléfono: los detalles finos pueden ser inventados.';

  @override
  String get photo_enlargeNoMemory =>
      'No hay memoria libre suficiente para ampliarla ahora. Cierra otras apps y vuelve a intentarlo.';

  @override
  String get photo_enlargeFlagged =>
      'La imagen ampliada no pasó el control de seguridad, así que no se muestra.';

  @override
  String get photo_enlargeFailed => 'No se pudo ampliar la foto.';

  @override
  String get photo_enlargeAutomatically => 'Ampliar las fotos automáticamente';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Desactivado: toca una foto a pantalla completa para ampliarla 4×. Activado: se amplía al abrirse.';

  @override
  String get photo_liftWaits => 'Emergencia: sin espera entre fotos';

  @override
  String get photo_liftWaitsHint =>
      'Durante una hora, tus fotos van a través de repetidores sin la espera tras la última. Después vuelve la espera.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Activado: $minutes min más, luego vuelve la espera';
  }

  @override
  String get photo_liftWaitsTitle => '¿Quitar la espera entre fotos?';

  @override
  String get photo_liftWaitsBody =>
      'En las frecuencias de MeshCore, las fotos comparten las ondas con todos, y la espera entre ellas las deja libres para los mensajes. Quítala solo en una emergencia: durante la próxima hora, tus fotos van a través de repetidores sin esperar. Después vuelve la espera.';

  @override
  String get photo_liftWaitsOn => 'Activar';

  @override
  String get photo_rebuilding => 'Reconstruyendo… unos 20 s';

  @override
  String get photo_hiddenFlagged => 'Imagen oculta: marcada como inapropiada';

  @override
  String get photo_hiddenReported => 'Foto oculta: la denunciaste';

  @override
  String get photo_noMemory =>
      'Ahora no hay memoria suficiente para reconstruir esta foto. Cierra otras apps o reinicia MeshTrax y vuelve a intentarlo.';

  @override
  String get photo_rebuildFailed => 'No se pudo reconstruir esta foto.';

  @override
  String get photo_report => 'Denunciar';

  @override
  String photo_block(String name) {
    return 'Bloquear a $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Bloqueaste a $name';
  }

  @override
  String get photo_reportTitle => 'Denunciar esta foto';

  @override
  String get photo_reportBody =>
      'La foto se oculta en este teléfono al momento y para siempre, y la app envía una denuncia al desarrollador de MeshTrax, ahora o cuando haya internet. No se envía nada más de tu teléfono.';

  @override
  String get photo_reportInclude => 'Incluir la foto';

  @override
  String get photo_reportIncludeHint =>
      'Su código, unos cientos de bytes, a partir del cual se puede reconstruir. No la imagen en sí.';

  @override
  String get photo_reportReason => '¿Cuál es el problema? (opcional)';

  @override
  String get photo_reportedSent => 'Foto oculta y denuncia enviada. Gracias.';

  @override
  String get photo_reportedQueued =>
      'Foto oculta. La denuncia se enviará cuando haya internet.';

  @override
  String photo_reportPending(String name) {
    return 'Denuncia de foto: $name';
  }

  @override
  String get photo_reportPendingHint => 'Esperando internet para enviarse';

  @override
  String get photo_reportStillWaiting =>
      'Sigue sin haber internet. Se enviará más tarde.';

  @override
  String get photo_autoRebuild =>
      'Reconstruir automáticamente las fotos recibidas';

  @override
  String get photo_autoRebuildHint =>
      'Desactivado: toca una foto para reconstruirla. Activado: cada foto se reconstruye al llegar, mientras MeshTrax esté abierto y el teléfono tenga memoria suficiente.';

  @override
  String get photo_modelTitle => 'Modelo de fotos';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String get photo_modelChecking => 'Comprobando la descarga…';

  @override
  String get photo_modelRetrying => 'Reintentando…';

  @override
  String get photo_modelPaused => 'En pausa';

  @override
  String get photo_modelWaitingWifi =>
      'Esperando: las descargas esperan al Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Esperando…';

  @override
  String photo_modelInstalled(String size) {
    return 'En este dispositivo ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Error en la descarga: $error';
  }

  @override
  String get photo_modelNoReason => 'sin motivo indicado';

  @override
  String photo_modelNeeded(String size) {
    return 'Necesario para enviar y reconstruir fotos: $size';
  }

  @override
  String get photo_keepOpen =>
      'Mantén MeshTrax abierto hasta que termine la descarga. El progreso también se muestra en Mapas sin conexión.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licencias';
  }

  @override
  String get photo_cancelDownload => 'Cancelar la descarga';

  @override
  String get photo_downloadModel => 'Descargar el modelo de fotos';

  @override
  String get photo_tryAgain => 'Reintentar';

  @override
  String get photo_deleteModel => 'Eliminar el modelo de fotos';

  @override
  String get photo_downloadLicences => 'Descargar los textos de las licencias';

  @override
  String get photo_deleteModelTitle => '¿Eliminar el modelo de fotos?';

  @override
  String photo_deleteModelBody(String size) {
    return 'No se podrán enviar ni reconstruir fotos hasta que se vuelva a descargar ($size).';
  }

  @override
  String get photo_keep => 'Conservar';

  @override
  String photo_downloadName(int index, int count) {
    return 'Modelo de fotos ($index de $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licencia del modelo de fotos ($index de $count)';
  }

  @override
  String get photo_licencesTitle => 'Licencias del modelo de fotos';

  @override
  String get photo_licencesIntro =>
      'El modelo que reconstruye las fotos se basa en SD-Turbo de Stability AI, con el códec de imagen AEIC y el decodificador de AdcSR; el control de seguridad usa un clasificador de imágenes basado en SwiftFormer. Estos son el aviso y las licencias que los acompañan.';

  @override
  String get photo_licencesMissing =>
      'Los textos de las licencias se descargan con el modelo de fotos.';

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
    return '📷 Foto $id incompleta: $got de $total paquetes';
  }

  @override
  String get photo_incompleteTitle => 'Foto incompleta';

  @override
  String photo_unreadable(String id) {
    return '📷 Foto $id ilegible';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Foto $id: requiere un MeshTrax más reciente';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Nodo $id';
  }

  @override
  String get photo_chatPhoto => '📷 Foto';

  @override
  String get photo_cameraDenied =>
      'MeshTrax no puede usar la cámara. Puedes permitirlo en los ajustes del teléfono.';

  @override
  String photo_pickFailed(String error) {
    return 'Sin foto: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Chats';

  @override
  String get chats_title => 'Chats';

  @override
  String get newChat_title => 'Elegir contacto';

  @override
  String newChat_contactCount(int count) {
    return '$count contactos';
  }

  @override
  String get newChat_myContacts => 'Mis contactos';

  @override
  String get newChat_discovered => 'Descubiertos';

  @override
  String get repeaters_title => 'Gestionar repetidores';

  @override
  String repeaters_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetidores',
      one: '1 repetidor',
    );
    return '$_temp0';
  }

  @override
  String repeaters_countOf(int shown, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetidores',
      one: '1 repetidor',
    );
    return '$shown de $_temp0';
  }

  @override
  String get repeaters_deleteTitle => 'Eliminar repetidores';

  @override
  String get repeaters_olderThan => 'Más antiguos que';

  @override
  String get repeaters_anyAge => 'Cualquier antigüedad';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours h ($days días)';
  }

  @override
  String get repeaters_favoritesKept => 'Los favoritos se conservan.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se eliminaron $count repetidores',
      one: 'Se eliminó 1 repetidor',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Contactos';

  @override
  String get nav_channels => 'Canales';

  @override
  String get nav_map => 'Mapa';

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_syncing_device_info =>
      'Leyendo información del dispositivo...';

  @override
  String get common_syncing_contacts => 'Leyendo contactos...';

  @override
  String get common_syncing_channels => 'Leyendo canales...';

  @override
  String get common_syncing_messages => 'Leyendo mensajes...';

  @override
  String get common_ok => 'De acuerdo';

  @override
  String get common_experimental => 'EXPERIMENTAL';

  @override
  String get common_connect => 'Conectar';

  @override
  String get common_unknownDevice => 'Dispositivo Desconocido';

  @override
  String get common_save => 'Guardar';

  @override
  String get common_delete => 'Eliminar';

  @override
  String get common_deleteAll => 'Eliminar todo';

  @override
  String get common_close => 'Cerrar';

  @override
  String get common_edit => 'Editar';

  @override
  String get common_add => 'Añadir';

  @override
  String get common_settings => 'Configuración';

  @override
  String get common_disconnect => 'Desconectar';

  @override
  String get common_connected => 'Conectado';

  @override
  String get common_disconnected => 'Desconectado';

  @override
  String get common_connectionLost => 'Conexión perdida. Reconectando...';

  @override
  String get common_reconnecting => 'Reconectando...';

  @override
  String get common_create => 'Crear';

  @override
  String get common_continue => 'Continuar';

  @override
  String get common_share => 'Compartir';

  @override
  String get common_copy => 'Copiar';

  @override
  String get common_retry => 'Intentar';

  @override
  String get common_hide => 'Ocultar';

  @override
  String get common_remove => 'Eliminar';

  @override
  String get common_enable => 'Activar';

  @override
  String get common_disable => 'Desactivar';

  @override
  String get common_reboot => 'Reiniciar';

  @override
  String get common_loading => 'Cargando...';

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
  String get tcpScreenTitle => 'Establecer conexión a través de TCP';

  @override
  String get tcpHostLabel => 'Dirección IP';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Puerto';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Ingrese la dirección final y conecte.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Conectándose a $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'Se requiere la dirección IP.';

  @override
  String get tcpErrorPortInvalid => 'El puerto debe estar entre 1 y 65535.';

  @override
  String get tcpErrorUnsupported =>
      'El protocolo de transporte TCP no está soportado en esta plataforma.';

  @override
  String get tcpErrorTimedOut => 'La conexión TCP ha caducado.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Error en la conexión TCP: $error';
  }

  @override
  String get usbScreenTitle => 'Conecte mediante USB';

  @override
  String get usbScreenSubtitle =>
      'Seleccione el dispositivo de serie detectado y conéctelo directamente a su nodo MeshCore.';

  @override
  String get usbScreenStatus => 'Seleccione un dispositivo USB';

  @override
  String get usbScreenNote =>
      'La comunicación serial a través de USB está activa en dispositivos Android compatibles y en plataformas de escritorio.';

  @override
  String get usbScreenEmptyState =>
      'No se encontraron dispositivos USB. Conecte uno y vuelva a intentar.';

  @override
  String get usbErrorPermissionDenied =>
      'Se denegó el permiso de acceso a través de USB.';

  @override
  String get usbErrorDeviceMissing =>
      'El dispositivo USB seleccionado ya no está disponible.';

  @override
  String get usbErrorInvalidPort => 'Seleccione un dispositivo USB válido.';

  @override
  String get usbErrorBusy =>
      'Ya se ha iniciado una solicitud de conexión USB adicional.';

  @override
  String get usbErrorNotConnected => 'No hay ningún dispositivo USB conectado.';

  @override
  String get usbErrorOpenFailed =>
      'No se pudo abrir el dispositivo USB seleccionado.';

  @override
  String get usbErrorConnectFailed =>
      'No se pudo conectar con el dispositivo USB seleccionado.';

  @override
  String get usbErrorUnsupported =>
      'La comunicación serial a través de USB no está soportada en esta plataforma.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'A esta versión le falta su biblioteca serie USB, así que no se pueden abrir dispositivos USB. Reinstala MeshTrax o informa de que esta versión está defectuosa.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Este navegador no admite Web Serial. Usa Chrome o Edge con HTTPS (o localhost).';

  @override
  String get usbErrorAlreadyActive => 'La conexión USB ya está activa.';

  @override
  String get usbErrorNoDeviceSelected =>
      'No se ha seleccionado ningún dispositivo USB.';

  @override
  String get usbErrorPortClosed => 'La conexión USB no está activa.';

  @override
  String get usbErrorConnectTimedOut =>
      'La conexión ha caducado. Asegúrese de que el dispositivo tenga el firmware USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Dispositivo serie USB';

  @override
  String get usbStatus_notConnected => 'Seleccione un dispositivo USB';

  @override
  String get usbStatus_connecting => 'Conectándose al dispositivo USB...';

  @override
  String get usbStatus_searching => 'Buscando dispositivos USB...';

  @override
  String usbConnectionFailed(String error) {
    return 'Error al conectar mediante USB: $error';
  }

  @override
  String get scanner_scanning => 'Escaneando dispositivos...';

  @override
  String get scanner_connecting => 'Conectando...';

  @override
  String get scanner_disconnecting => 'Desconectando...';

  @override
  String get scanner_notConnected => 'No está conectado';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Conectado a $deviceName';
  }

  @override
  String get scanner_showAllDevices =>
      'Mostrar todos los dispositivos Bluetooth';

  @override
  String get scanner_showMeshCoreOnly => 'Mostrar solo radios MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'La radio no responde. Puede que haya que emparejarla: abre los ajustes de Bluetooth, añade la radio e introduce su PIN, y vuelve a intentarlo.';

  @override
  String get scanner_pairingFailed =>
      'El emparejamiento Bluetooth se canceló o falló. Asegúrate de que nada más (como tu teléfono) esté conectado a la radio, vuelve a intentarlo e introduce su PIN.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Error de conexión: $error';
  }

  @override
  String get scanner_stop => 'Detener';

  @override
  String get scanner_scan => 'Escanea';

  @override
  String get scanner_scanFromImage => 'Escanear desde imagen';

  @override
  String get scanner_noQrFoundInImage =>
      'No se encontró ningún código QR válido en la imagen';

  @override
  String get scanner_bluetoothOff => 'Bluetooth está desactivado.';

  @override
  String get scanner_bluetoothOffMessage =>
      'Por favor, active el Bluetooth para escanear dispositivos.';

  @override
  String get scanner_chromeRequired => 'Navegador Chrome requerido';

  @override
  String get scanner_chromeRequiredMessage =>
      'Esta aplicación web requiere Google Chrome o un navegador basado en Chromium para el soporte de Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Habilitar Bluetooth';

  @override
  String get device_quickSwitch => 'Cambiar rápidamente';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Revisión de estado';

  @override
  String get healthCheck_subtitle =>
      'Comprueba la configuración de la app y de la radio';

  @override
  String get healthCheck_running => 'Comprobando la configuración…';

  @override
  String get healthCheck_waitingForSync =>
      'La radio aún se está sincronizando. La comprobación empezará cuando termine.';

  @override
  String get healthCheck_noRadio =>
      'No hay ninguna radio conectada, así que no se comprobó su configuración.';

  @override
  String get healthCheck_partial =>
      'No se pudo leer parte de la configuración de la radio, así que estos resultados pueden estar desactualizados. Vuelve a comprobarlo en un momento.';

  @override
  String get healthCheck_allClear => 'Todo parece correcto.';

  @override
  String get healthCheck_problems => 'Problemas';

  @override
  String get healthCheck_suggestions => 'Sugerencias';

  @override
  String get healthCheck_tips => 'Consejos';

  @override
  String healthCheck_passed(int count) {
    return 'Comprobaciones superadas: $count';
  }

  @override
  String get healthCheck_runAgain => 'Comprobar de nuevo';

  @override
  String get healthCheck_fix => 'Corregir';

  @override
  String get healthCheck_fixFailed =>
      'El cambio no se aplicó. Comprueba la conexión con la radio e inténtalo de nuevo.';

  @override
  String get healthCheck_openFailed =>
      'No se pudo abrir esa página de configuración. Cámbialo en la configuración de tu dispositivo.';

  @override
  String get healthCheck_hide => 'No volver a mostrar';

  @override
  String healthCheck_showHidden(int count) {
    return 'Mostrar avisos ocultos: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Corregir todo ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => '¿Hacer estos cambios?';

  @override
  String get healthCheck_promptTitle => '¿Hacer una revisión de estado?';

  @override
  String get healthCheck_promptBody =>
      'Mira qué podría funcionar mejor en la configuración de la app y de la radio, incluidas formas de recibir menos notificaciones.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Mira qué podría funcionar mejor en la configuración de la app y de la radio.';

  @override
  String get healthCheck_promptRun => 'Revisar';

  @override
  String get healthCheck_promptLater => 'Ahora no';

  @override
  String get settings_title => 'Configuración';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'El modo TRAX está activado';

  @override
  String get trax_isOff => 'El modo TRAX está desactivado';

  @override
  String get trax_intro =>
      'Pasa tu radio a la frecuencia del grupo. La malla habitual no te oye hasta que salgas.';

  @override
  String get trax_now => 'Ahora';

  @override
  String get trax_inTrax => 'En modo TRAX';

  @override
  String get trax_repeatOn => '«Repetir sin conexión» activado';

  @override
  String get trax_savedNote => '«Salir de TRAX» restaura tus ajustes.';

  @override
  String trax_until(String time) {
    return 'Hasta $time';
  }

  @override
  String get trax_noEnd => 'Indica el fin de la salida en los ajustes de TRAX.';

  @override
  String get trax_tellsNot => 'No avisa al grupo.';

  @override
  String get trax_noChannel =>
      'Elige un canal de la salida en los ajustes de TRAX, o desactiva «Avisar al grupo».';

  @override
  String get trax_trailhead =>
      'Cambia en el punto de partida, cuando la radio tenga posición GPS.';

  @override
  String get trax_settings => 'Ajustes de TRAX';

  @override
  String get trax_switch => 'Cambiar a TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Oídos en TRAX ($count): $names',
      zero: 'Aún no se ha oído a nadie en TRAX',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Comprobar de nuevo';

  @override
  String get trax_noSaved =>
      'No hay ajustes guardados en este teléfono: «Salir de TRAX» pregunta a qué preajuste volver.';

  @override
  String get trax_leave => 'Salir de TRAX';

  @override
  String get trax_unsupported =>
      'El firmware de esta radio no puede retransmitir para otros. Actualízalo para usar el modo TRAX.';

  @override
  String get trax_stepTelling => 'Avisando al grupo…';

  @override
  String get trax_stepSwitching => 'Cambiando…';

  @override
  String get trax_stepChecking => 'Enviando la comprobación del grupo…';

  @override
  String get trax_stepLeaving => 'Saliendo…';

  @override
  String get trax_errorBusy =>
      'La radio sigue ocupada. Inténtalo de nuevo en un momento.';

  @override
  String get trax_errorRefused =>
      'La radio no aceptó los ajustes. No ha cambiado nada.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Esta radio no puede retransmitir en $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Mensaje TRAX no confirmado. Avisa al grupo de otra forma.';

  @override
  String get trax_preset => 'Preajuste';

  @override
  String get trax_presetMesh => 'El de la malla';

  @override
  String get trax_presetLongRange => 'Largo alcance';

  @override
  String get trax_presetLongRangeHint =>
      'Llega un poco más lejos; los mensajes tardan ~3× más.';

  @override
  String get trax_tripChannel => 'Canal de la salida';

  @override
  String get trax_tripChannelHint => 'Solo canales privados';

  @override
  String get trax_none => 'Ninguno';

  @override
  String get trax_tripEnds => 'Fin de la salida';

  @override
  String get trax_notSet => 'Sin definir';

  @override
  String get trax_tellGroup => 'Avisar al grupo';

  @override
  String get trax_tellGroupHint =>
      'Publica en el canal de la salida; los demás siguen con un toque.';

  @override
  String get trax_keepTrack => 'Guardar mi recorrido';

  @override
  String get trax_keepTrackHint =>
      'Hasta dónde llega tu línea hacia atrás, para ti y para el grupo. Las partes más antiguas se borran en todos los teléfonos.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours horas';
  }

  @override
  String get trax_keepTrackWeek => '1 semana';

  @override
  String get trax_icon => 'Tu icono';

  @override
  String get trax_iconHint => 'Cómo te ve el grupo en el mapa.';

  @override
  String get trax_iconHike => 'Senderismo';

  @override
  String get trax_iconVehicle => 'Vehículo';

  @override
  String get trax_iconBoat => 'Barco';

  @override
  String get trax_iconMotorcycle => 'Moto';

  @override
  String get trax_iconBicycle => 'Bicicleta';

  @override
  String get trax_iconAircraft => 'Avión';

  @override
  String get trax_iconCamp => 'Campamento';

  @override
  String trax_followBody(String name, String time) {
    return '$name ha cambiado al modo TRAX hasta el $time. ¿Cambiar tú también?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Pasa tu radio a $settings. La malla habitual no te oye hasta que salgas.';
  }

  @override
  String get trax_switchToo => 'Cambiar también';

  @override
  String get trax_notNow => 'Ahora no';

  @override
  String trax_leaveBody(String name) {
    return '$name sale del modo TRAX. ¿Salir tú también?';
  }

  @override
  String get trax_leaveToo => 'Salir también';

  @override
  String get trax_stillOn => 'Sigues en modo TRAX. ¿Salir?';

  @override
  String get trax_pickPreset => '¿A qué preajuste volver?';

  @override
  String get trax_pickPresetHint =>
      'Este teléfono no tiene ajustes guardados de esta radio: otro teléfono la cambió.';

  @override
  String trax_cardOn(String name) {
    return '$name ha cambiado al modo TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name sale del modo TRAX';
  }

  @override
  String get trax_cardYouOn => 'Has cambiado al modo TRAX';

  @override
  String get trax_cardYouOff => 'Has salido del modo TRAX';

  @override
  String get trax_youreOn => 'Estás en TRAX';

  @override
  String get trax_ended => 'Terminado';

  @override
  String get trax_notificationText =>
      'La malla habitual no te oye. Abre MeshTrax para salir.';

  @override
  String get trax_endedTitle => 'Tu salida ha terminado';

  @override
  String get trax_endedText =>
      'Sigues en modo TRAX: la malla habitual no te oye.';

  @override
  String get trip_members => 'Miembros de la salida';

  @override
  String get trip_pickChannel =>
      'Elige un canal de la salida: quien escriba en él es miembro.';

  @override
  String get trip_noPosts => 'Nadie ha escrito aún en el canal de la salida.';

  @override
  String get trip_notContact => 'No es un contacto en esta radio';

  @override
  String get trip_canAsk => 'Puede preguntar a tu radio';

  @override
  String get trip_addMember => 'Añadir un miembro';

  @override
  String get trip_askMyRadio => 'Los miembros pueden preguntar a mi radio';

  @override
  String get trip_askMyRadioHint =>
      'Dónde está, y su batería. Activa el GPS. Termina al salir de TRAX después de la salida.';

  @override
  String trip_shareOff(String setting) {
    return '$setting está desactivado: los miembros no pueden preguntar.';
  }

  @override
  String get trip_advertsHint =>
      'En modo TRAX. Cualquiera a su alcance puede leerla.';

  @override
  String get trip_sosTitle => '¿Que un SOS suene aunque esté No molestar?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on de $total en TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: aún no se le oye';
  }

  @override
  String trip_asking(String name) {
    return '$name: preguntando a su radio…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: sin respuesta';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Tu ubicación se envía a la salida cada $minutes min.';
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
      'El firmware de esta radio no puede enviar tu ubicación a la salida. Actualízalo.';

  @override
  String get trax_locationsNoChannel =>
      'Elige un canal de la salida en los ajustes de TRAX para compartir ubicaciones.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: aún sin ubicación';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Actualiza MeshTrax para ver a $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Actualiza MeshTrax para ver a alguien de esta salida';

  @override
  String get trax_mayBeOld => 'puede ser antigua';

  @override
  String get trax_askTrack => 'Pedir el recorrido';

  @override
  String trax_trackAsked(String time) {
    return 'Recorrido pedido a las $time';
  }

  @override
  String get trax_group => 'Grupo TRAX';

  @override
  String get trax_tripChannelLocation =>
      'En modo TRAX, tu ubicación se envía a este canal.';

  @override
  String get map_lastHeard => 'Última vez oído';

  @override
  String get map_fromYou => 'Desde ti';

  @override
  String get map_heading => 'Rumbo';

  @override
  String get map_speed => 'Velocidad';

  @override
  String get map_notMoving => 'Sin moverse';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'desde $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Sin moverse $minutes min';
  }

  @override
  String get map_elevation => 'Altitud';

  @override
  String get map_radioBattery => 'Batería de la radio';

  @override
  String get settings_deviceInfo => 'Información del dispositivo';

  @override
  String get settings_appSettings => 'Configuración de la App';

  @override
  String get settings_appSettingsSubtitle =>
      'Notificaciones, mensajes y preferencias de mapa';

  @override
  String get settings_nodeSettings => 'Configuración del Nodo';

  @override
  String get settings_nodeName => 'Nombre del nodo';

  @override
  String get settings_nodeNameNotSet => 'No está configurado';

  @override
  String get settings_nodeNameHint => 'Introducir nombre de nodo';

  @override
  String get settings_nodeNameUpdated => 'Nombre actualizado';

  @override
  String get blePin_title => 'PIN de Bluetooth';

  @override
  String get blePin_default => 'Predeterminado de la radio';

  @override
  String get blePin_defaultSubtitle =>
      'Aleatorio en su pantalla, o 123456 si no tiene';

  @override
  String get blePin_fixed => 'PIN fijo';

  @override
  String get blePin_hint => '6 dígitos';

  @override
  String get blePin_noLeadingZero => 'No puede empezar por 0';

  @override
  String get blePin_rebootNote => 'La radio lo usa después de reiniciarse.';

  @override
  String get blePin_saved =>
      'PIN guardado. La radio lo usa después de reiniciarse.';

  @override
  String get blePin_failed => 'No se pudo guardar el PIN';

  @override
  String get bleName_title => 'Nombre Bluetooth';

  @override
  String get bleName_label => 'Nombre';

  @override
  String get bleName_help =>
      'El nombre que muestra esta radio cuando la buscas por Bluetooth. Déjalo vacío para usar el nombre original de la radio. La radio lo usa después de reiniciarse. Una radio con un nombre personalizado solo aparece en la búsqueda con el botón de filtro activado.';

  @override
  String get bleName_badChars =>
      'Un nombre no puede contener [ ] \\ : , ? ni *';

  @override
  String get bleName_tooLong => 'Ese nombre es demasiado largo';

  @override
  String get bleName_saved =>
      'Nombre guardado. La radio lo usa después de reiniciarse.';

  @override
  String get bleName_failed => 'La radio no aceptó el nombre';

  @override
  String get buzzer_title => 'Zumbador';

  @override
  String get buzzer_subtitle =>
      'La radio pita con cada mensaje mientras no haya ninguna app conectada a ella';

  @override
  String get buzzer_failed => 'La radio no cambió su zumbador';

  @override
  String get settings_radioSettings => 'Configuración de Radio';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frecuencia, potencia, factor de dispersión';

  @override
  String get settings_traxSettingsSubtitle =>
      'Preajuste fuera de red, canal y fin de la salida';

  @override
  String get settings_radioSettingsUpdated => 'Ajustes de radio actualizados';

  @override
  String get settings_location => 'Ubicación';

  @override
  String get settings_locationSubtitle => 'Coordenadas GPS';

  @override
  String get settings_locationUpdated => 'Ubicación actualizada';

  @override
  String get settings_locationBothRequired =>
      'Introduzca tanto la latitud como la longitud.';

  @override
  String get settings_locationInvalid => 'Latitud o longitud inválidos.';

  @override
  String get settings_locationGPSEnable => 'Habilitar GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Habilita la actualización automática de la ubicación mediante GPS.';

  @override
  String get settings_latitude => 'Latitud';

  @override
  String get settings_longitude => 'Longitud';

  @override
  String get settings_contactSettings => 'Configuración de contacto';

  @override
  String get settings_contactSettingsSubtitle =>
      'Configuración de cómo se agregan los contactos.';

  @override
  String get settings_privacyMode => 'Modo Privacidad';

  @override
  String get settings_privacyModeSubtitle =>
      'Ocultar nombre/ubicación en anuncios';

  @override
  String get settings_privacyModeToggle =>
      'Activar el modo de privacidad para ocultar tu nombre y ubicación en los anuncios.';

  @override
  String get settings_privacyModeEnabled => 'Modo de privacidad activado';

  @override
  String get settings_privacyModeDisabled => 'Modo de privacidad desactivado';

  @override
  String get settings_privacy => 'Configuración de privacidad';

  @override
  String get settings_privacySubtitle =>
      'Controlar qué información se comparte.';

  @override
  String get settings_privacySettingsDescription =>
      'Elige qué información comparte tu dispositivo con otros.';

  @override
  String get settings_denyAll => 'Denegar todo';

  @override
  String get settings_allowByContact => 'Permitir por banderas de contacto';

  @override
  String get settings_allowAll => 'Permitir todo';

  @override
  String get settings_telemetryBaseMode => 'Modo base de telemetría';

  @override
  String get settings_telemetryLocationMode =>
      'Modo de ubicación de telemetría';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Modo de entorno de telemetría';

  @override
  String get settings_advertLocation => 'Ubicación de anuncio';

  @override
  String get settings_advertLocationSubtitle => 'Incluir ubicación en anuncio';

  @override
  String get settings_telemetryModeUpdated => 'Modo de telemetría actualizado';

  @override
  String get settings_actions => 'Acciones';

  @override
  String get settings_sendAdvertisement => 'Enviar Anuncio';

  @override
  String get settings_sendAdvertisementSubtitle =>
      'Presencia de transmisión ahora';

  @override
  String get settings_advertisementSent => 'Anuncio enviado';

  @override
  String get settings_syncTime => 'Tiempo de Sincronización';

  @override
  String get settings_syncTimeSubtitle =>
      'Establecer la hora del dispositivo al tiempo del teléfono';

  @override
  String get settings_timeSynchronized => 'Sincronizado en el tiempo';

  @override
  String get settings_refreshContacts => 'Actualizar Contactos';

  @override
  String get settings_refreshContactsSubtitle =>
      'Recargar lista de contactos del dispositivo';

  @override
  String get settings_rebootDevice => 'Reiniciar Dispositivo';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Reiniciar el dispositivo MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      '¿Está seguro de que desea reiniciar el dispositivo? Se desconectará.';

  @override
  String get settings_debug => 'Depurar';

  @override
  String get settings_bleDebugLog => 'Registro de Depuración BLE';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Comandos, respuestas y datos brutos de BLE';

  @override
  String get settings_appDebugLog => 'Registro de Depuración de la App';

  @override
  String get settings_appDebugLogSubtitle =>
      'Mensajes de depuración de la aplicación';

  @override
  String get settings_exportDatabase => 'Exportar base de datos de mensajes';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Una copia de todos los chats y contactos, para depuración. Manténgala privada.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Base de datos guardada en: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Error al exportar: $error';
  }

  @override
  String get settings_about => 'Acerca de';

  @override
  String get remoteBench_pill => 'Remote bench';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => '2026 Proyecto Open Source MeshCore';

  @override
  String get settings_aboutDescription =>
      'Un cliente de código abierto de Flutter para dispositivos de red mesh LoRa de MeshCore.';

  @override
  String get settings_reportBug => 'Informar de un error';

  @override
  String get settings_reportBugSubtitle => 'Abre un informe de error en GitHub';

  @override
  String get settings_infoName => 'Nombre';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Estado';

  @override
  String get settings_infoBattery => 'Batería';

  @override
  String get settings_infoPublicKey => 'Clave Pública';

  @override
  String get settings_infoContactsCount => 'Número de contactos';

  @override
  String get settings_infoChannelCount => 'Número de canales';

  @override
  String get settings_presets => 'Preajustes';

  @override
  String get settings_presetSaveAs => 'Guardar como preajuste';

  @override
  String get settings_presetName => 'Nombre';

  @override
  String get settings_presetNameTaken => 'Ya hay un preajuste con ese nombre';

  @override
  String get settings_presetDelete => 'Eliminar preajuste';

  @override
  String get settings_frequency => 'Frecuencia (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2500,0';

  @override
  String get settings_frequencyInvalid => 'Frecuencia inválida (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Ancho de banda';

  @override
  String get settings_spreadingFactor => 'Factor de propagación';

  @override
  String get settings_codingRate => 'Tasa de Programación';

  @override
  String get settings_txPower => 'TX Potencia (dBm)';

  @override
  String get settings_txPowerInvalid => 'Potencia de TX inválida';

  @override
  String get settings_clientRepeat => 'Repetir sin conexión';

  @override
  String get settings_clientRepeatSubtitle =>
      'Permita que este dispositivo repita los paquetes de red para otros usuarios.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'Para la comunicación fuera de la red, se requiere una frecuencia de 433, 869 o 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Error: $message';
  }

  @override
  String get appSettings_title => 'Configuración de la App';

  @override
  String get appSettings_appearance => 'Apariencia';

  @override
  String get appSettings_theme => 'Tema';

  @override
  String get appSettings_themeSystem => 'Valor predeterminado del sistema';

  @override
  String get appSettings_themeLight => 'Luz';

  @override
  String get appSettings_themeDark => 'Oscuro';

  @override
  String get appSettings_language => 'Idioma';

  @override
  String get appSettings_languageSystem => 'Predeterminado del sistema';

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
  String get appSettings_languageRu => 'Ruso';

  @override
  String get appSettings_languageUk => 'Ucraniano';

  @override
  String get appSettings_enableMessageTracing =>
      'Habilitar seguimiento de mensajes';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Mostrar metadatos detallados de enrutamiento y tiempo para los mensajes';

  @override
  String get appSettings_senderNameColors => 'Nombres de remitente en color';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Da a cada remitente del canal su propio color de nombre. Desactivado, todos usan el color del tema.';

  @override
  String get appSettings_mutedCount =>
      'Contador de mensajes sin leer en chats silenciados';

  @override
  String get colorName_red => 'Rojo';

  @override
  String get colorName_grey => 'Gris';

  @override
  String get colorName_blue => 'Azul';

  @override
  String get colorName_teal => 'Verde azulado';

  @override
  String get colorName_green => 'Verde';

  @override
  String get colorName_amber => 'Ámbar';

  @override
  String get colorName_orange => 'Naranja';

  @override
  String get colorName_pink => 'Rosa';

  @override
  String get colorName_purple => 'Morado';

  @override
  String get colorName_indigo => 'Índigo';

  @override
  String get colorName_brown => 'Marrón';

  @override
  String get appSettings_showTextFormatting => 'Mostrar formato de texto';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown en los mensajes: **negrita**, *cursiva*, ||texto oculto||, encabezados, listas y enlaces. Otras apps de MeshCore muestran los caracteres sin formato.';

  @override
  String get appSettings_notifications => 'Notificaciones';

  @override
  String get appSettings_enableNotifications => 'Habilitar Notificaciones';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Recibir notificaciones para mensajes y anuncios';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Permiso de notificación denegado';

  @override
  String get appSettings_notificationsEnabled => 'Notificaciones activadas';

  @override
  String get appSettings_notificationsDisabled => 'Notificaciones desactivadas';

  @override
  String get appSettings_messageNotifications => 'Notificaciones de Mensaje';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Mostrar notificación al recibir nuevos mensajes';

  @override
  String get appSettings_channelMessageNotifications =>
      'Notificaciones de Mensajes del Canal';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Mostrar notificación al recibir mensajes del canal';

  @override
  String get appSettings_advertisementNotifications =>
      'Notificaciones de Anuncios';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Mostrar notificación cuando se descubren nuevos nodos';

  @override
  String get appSettings_messaging => 'Mensajería';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Intentos máx. de mensajes directos';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Intentos de envío antes de marcar como fallido un mensaje directo o una publicación en una sala. Las rutas conocidas reciben los primeros intentos; el resto va por inundación.';

  @override
  String get appSettings_messageWaitLimit => 'Esperar a un repetidor';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Cuánto espera un mensaje directo a un repetidor que oiga tu radio antes de fallar.';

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
      'Reintentos máx. de mensajes de canal';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Reintentará hasta este número de veces mientras no oiga al menos una repetición';

  @override
  String get appSettings_heardCheck => 'Comprobar envíos con observadores';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Antes de reenviar un mensaje de canal, preguntar a un servidor de observadores si se escuchó';

  @override
  String get appSettings_heardServer => 'Servidor de observadores';

  @override
  String get appSettings_heardServerNotSet => 'Sin configurar';

  @override
  String get appSettings_heardServerAbout =>
      'Los observadores son radios que informan a un servidor de lo que oyen. MeshTrax envía a ese servidor una huella de cada mensaje de canal que envías, nunca su texto. El servidor ve tu dirección de internet y cuándo enviaste.';

  @override
  String get appSettings_heardServerOther => 'Otra dirección';

  @override
  String get appSettings_heardServerAddress => 'Dirección del servidor';

  @override
  String get appSettings_heardServerChecking => 'Comprobando el servidor…';

  @override
  String get appSettings_heardServerNoAnswer =>
      'Sin respuesta de esta dirección';

  @override
  String get appSettings_heardServerSaveAnyway => 'Guardar de todos modos';

  @override
  String get appSettings_heardServerAnswered => 'El servidor respondió';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Servidor de observadores cambiado';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'El servidor de observadores del norte de California se ha trasladado a $server. MeshTrax ahora comprueba allí tus envíos. Nada más cambia.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Escuchado por $count observadores',
      one: 'Escuchado por 1 observador',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'directo';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'vía $count repetidores',
      one: 'vía 1 repetidor',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Batería';

  @override
  String get appSettings_batteryChemistry => 'Química de la batería';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Configuración por dispositivo ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Conéctate a un dispositivo para elegir';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3.0-4.2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2.6-3.65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3.0-4.2V)';

  @override
  String get appSettings_mapDisplay => 'Visualización del Mapa';

  @override
  String get appSettings_showRepeaters => 'Mostrar Repetidores';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Mostrar nodos de repetidor en el mapa';

  @override
  String get appSettings_showChatNodes => 'Mostrar Nodos de Chat';

  @override
  String get appSettings_showChatNodesSubtitle =>
      'Mostrar nodos de chat en el mapa';

  @override
  String get appSettings_showOtherNodes => 'Mostrar otros nodos';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Mostrar otros tipos de nodo en el mapa';

  @override
  String get appSettings_timeFilter => 'Filtro de Tiempo';

  @override
  String get appSettings_timeFilterShowAll => 'Mostrar todos los nodos';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Mostrar nodos de las últimas $hours horas';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filtro de Tiempo del Mapa';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Mostrar nodos descubiertos dentro de:';

  @override
  String get appSettings_allTime => 'Todo el tiempo';

  @override
  String get appSettings_lastHour => 'Última hora';

  @override
  String get appSettings_last6Hours => 'Últimas 6 horas';

  @override
  String get appSettings_last24Hours => 'Últimas 24 horas';

  @override
  String get appSettings_lastWeek => 'La semana pasada';

  @override
  String get appSettings_unitsTitle => 'Unidades';

  @override
  String get appSettings_unitsMetric => 'Métrico (m/km)';

  @override
  String get appSettings_unitsImperial => 'Imperial (pies/millas)';

  @override
  String get appSettings_debugCard => 'Depurar';

  @override
  String get appSettings_appDebugLogging => 'Registro de Depuración de la App';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Registrar mensajes de depuración de la app de registro para solucionar problemas';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Registro de depuración de la aplicación habilitado';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'El registro de depuración de la aplicación está desactivado';

  @override
  String get appSettings_incrementalContactSync =>
      'Sincronización incremental de contactos';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Al reconectar, pedir a la radio solo los contactos que cambiaron desde la última vez';

  @override
  String get contacts_title => 'Contactos';

  @override
  String get contacts_noContacts => 'Aún no hay contactos.';

  @override
  String get contacts_shareMyQrCode => 'Compartir mi código QR';

  @override
  String get contacts_shareQrCodeDesc =>
      'Deja que otros escaneen para añadirte como contacto';

  @override
  String get contacts_contactsWillAppear =>
      'Los contactos aparecerán cuando los dispositivos anuncien.';

  @override
  String get contacts_unread => 'No leído';

  @override
  String get contacts_searchContactsNoNumber => 'Buscar contactos...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Buscar contactos...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Buscar $number$str Favoritos...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Buscar $number$str Usuarios...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Buscar $number$str Repetidores...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Buscar $number$str servidores de sala...';
  }

  @override
  String get contacts_noUnreadContacts => 'No contactos sin leer';

  @override
  String get contacts_noContactsFound =>
      'No se encontraron contactos ni grupos.';

  @override
  String get contacts_deleteContact => 'Eliminar Contacto';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return '¿Seguro que quieres eliminar a $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Contacto $contactName eliminado.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'No se pudo eliminar a $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Ningún contacto coincide con el filtro.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Eliminar $contactName de los contactos?';
  }

  @override
  String get contacts_manageRepeater => 'Gestionar Repetidor';

  @override
  String get contacts_manageRoom => 'Gestionar Servidor de Habitación';

  @override
  String get contacts_roomLogin => 'Inicio de Sala';

  @override
  String get contacts_openChat => 'Abrir Chat';

  @override
  String get contacts_editGroup => 'Editar Grupo';

  @override
  String get contacts_deleteGroup => 'Eliminar Grupo';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Eliminar $groupName?';
  }

  @override
  String get contacts_newGroup => 'Nuevo Grupo';

  @override
  String get contacts_groupName => 'Nombre del grupo';

  @override
  String get contacts_groupNameRequired => 'El nombre del grupo es obligatorio';

  @override
  String get contacts_groupNameReserved =>
      'Este nombre de grupo está reservado';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'El grupo \"$name\" ya existe';
  }

  @override
  String get contacts_filterContacts => 'Filtrar contactos...';

  @override
  String get contacts_noContactsMatchFilter =>
      'No hay contactos que coincidan con tu filtro';

  @override
  String get contacts_noMembers => 'No miembros';

  @override
  String get contacts_lastSeenNow => 'Última vez que se vio ahora';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes min.';
  }

  @override
  String get contacts_lastSeenHourAgo => '~ 1 hora';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours horas';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1 día';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days días';
  }

  @override
  String get contact_info => 'Información de contacto';

  @override
  String get contact_settings => 'Configuración de contacto';

  @override
  String get contact_telemetry => 'Telemetría';

  @override
  String radioAsk_title(String name) {
    return 'Preguntar a la radio de $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Funciona con su teléfono apagado';

  @override
  String get radioAsk_waiting => 'Esperando otra consulta';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Preguntando… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Comprobando otra vez… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Comprobará otra vez a las $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Radio de $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Sin posición GPS';

  @override
  String get radioAsk_noFix => 'Puede ser antigua: sin señal GPS';

  @override
  String get radioAsk_unchanged => 'Puede ser antigua: sin cambios en 1 min';

  @override
  String get radioAsk_notChecked => 'Falló la segunda consulta';

  @override
  String get radioAsk_noAnswer => 'Sin respuesta';

  @override
  String get radioAsk_showOnMap => 'Ver en el mapa';

  @override
  String get radioAsk_askAgain => 'Preguntar otra vez';

  @override
  String get radioAsk_trackAsked =>
      'También se pidió su recorrido a su teléfono; aparece en el mapa.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Radio de $name · $time';
  }

  @override
  String get contact_nickname => 'Apodo';

  @override
  String get contact_fullName => 'Nombre completo';

  @override
  String get contact_note => 'Nota';

  @override
  String get contact_nameAndNoteHint =>
      'Se guarda en este dispositivo y en las copias de seguridad de la radio. Nunca se envía.';

  @override
  String get contact_lastSeen => 'Visto por última vez';

  @override
  String get contact_clearChat => 'Borrar chat';

  @override
  String get contact_teleBase => 'Base de Telemetría';

  @override
  String get contact_teleBaseSubtitle =>
      'Permitir el intercambio de nivel de batería y telemetría básica';

  @override
  String get contact_teleLoc => 'Ubicación de telemetría';

  @override
  String get contact_teleLocSubtitle =>
      'Permitir el intercambio de datos de ubicación';

  @override
  String get contact_teleEnv => 'Entorno de Telemetría';

  @override
  String get contact_teleEnvSubtitle =>
      'Permitir el intercambio de datos de sensores de entorno';

  @override
  String get contacts_publicKey => 'Clave pública';

  @override
  String get channels_title => 'Canales';

  @override
  String get channels_noChannelsConfigured => 'No se han configurado canales';

  @override
  String get channels_addPublicChannel => 'Añadir Canal Público';

  @override
  String get channels_searchChannels => 'Buscar canales...';

  @override
  String get channels_noChannelsFound => 'No se encontraron canales';

  @override
  String channels_channelIndex(int index) {
    return 'Canal $index';
  }

  @override
  String get channels_hashtagChannel => 'Canal con hashtag';

  @override
  String get channels_public => 'Público';

  @override
  String get channels_private => 'Privado';

  @override
  String get channels_publicChannel => 'Canal público';

  @override
  String get channels_privateChannel => 'Canal privado';

  @override
  String get channels_editChannel => 'Editar canal';

  @override
  String get channels_shareChannel => 'Compartir canal';

  @override
  String get channels_shareChannelInstructions =>
      'Escanea el código QR para añadir el canal.';

  @override
  String get channels_secretKey => 'Clave secreta';

  @override
  String get channels_meshcoreUri => 'URI de MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Aviso: cualquiera que escanee este código QR tendrá acceso a este canal.';

  @override
  String get channels_muteChannel => 'Silenciar canal';

  @override
  String get channels_unmuteChannel => 'Activar canal';

  @override
  String get channels_deleteChannel => 'Eliminar canal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return '¿Eliminar \"$name\" y todos sus mensajes? Esto no se puede deshacer.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'No se pudo eliminar el canal \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Canal \"$name\" eliminado';
  }

  @override
  String get channels_addChannel => 'Añadir Canal';

  @override
  String get channels_channelIndexLabel => 'Índice de Canal';

  @override
  String get channels_channelName => 'Nombre del canal';

  @override
  String get channels_usePublicChannel => 'Usar Canal Público';

  @override
  String get channels_standardPublicPsk => 'PSK estándar público';

  @override
  String get channels_generateRandomPsk => 'Generar PSK aleatorio';

  @override
  String get channels_addChannelConfirmation =>
      '¿Quieres añadir el siguiente canal?';

  @override
  String get channels_noAvailableChannelSlots =>
      'No quedan huecos libres para canales.';

  @override
  String get appSettings_mentionNotifications => 'Notificaciones de menciones';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Cuando alguien te menciona o te responde — incluso en canales silenciados';

  @override
  String notification_mentionIn(String channelName) {
    return 'Mención en $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Canal \"$name\" añadido';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Editar Canal $index';
  }

  @override
  String get channels_smazCompression => 'Compresión SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Canal \"$name\" actualizado';
  }

  @override
  String get channels_sortBy => 'Ordenar por';

  @override
  String get channels_sortManual => 'Manual';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Últimos mensajes';

  @override
  String get channels_sortUnread => 'Sin leer';

  @override
  String get channels_createPrivateChannel => 'Crear un Canal Privado';

  @override
  String get channels_createPrivateChannelDesc =>
      'Cifrado con una clave secreta.';

  @override
  String get channels_joinPublicChannel => 'Únete al Canal Público';

  @override
  String get channels_joinPublicChannelDesc =>
      'Cualquiera puede unirse a este canal.';

  @override
  String get channels_scanQrCode => 'Escanear un Código QR';

  @override
  String get channels_scanQrCodeComingSoon => 'Próximamente';

  @override
  String get channels_keepCapitals => 'Mantener mayúsculas';

  @override
  String get chat_noMessages => 'Aún no hay mensajes';

  @override
  String get chat_sendMessage => 'Enviar mensaje';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Enviar un mensaje a $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Enviar un mensaje para comenzar';

  @override
  String get chat_originalMessageNotFound => 'Mensaje original no encontrado';

  @override
  String chat_replyingTo(String name) {
    return 'Responder a $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Responder a $name';
  }

  @override
  String get chat_location => 'Ubicación';

  @override
  String get common_copiedToClipboard => 'Copiado al portapapeles';

  @override
  String get common_copyToClipboard => 'Copiar al portapapeles';

  @override
  String get chat_typeMessage => 'Escribe un mensaje...';

  @override
  String get chat_searchMessages => 'Buscar mensajes';

  @override
  String get chat_searchNoMatches => 'Sin coincidencias';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Mensaje demasiado largo (máximo $maxBytes bytes).';
  }

  @override
  String get chat_messageCopied => 'Mensaje copiado';

  @override
  String get chat_copyPath => 'Copiar ruta';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saltos',
      one: '1 salto',
    );
    return '$sender → mí, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ruta copiada ($count saltos)',
      one: 'Ruta copiada (1 salto)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Seleccionar texto';

  @override
  String get chat_messageDeleted => 'Mensaje borrado';

  @override
  String get chat_sendGif => 'Enviar GIF';

  @override
  String get chat_reply => 'Responder';

  @override
  String get chat_newMessages => 'MENSAJES NUEVOS';

  @override
  String get chat_addReaction => 'Añadir Reacción';

  @override
  String get chat_mention => 'Mencionar';

  @override
  String get dmChannel_menuLabel => 'Mensaje directo';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Mensaje directo a $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Comprueba la clave y la última vez visto — los nombres no son únicos.';

  @override
  String get dmChannel_warningTitle => '¿De verdad es esa persona?';

  @override
  String get dmChannel_warningBody =>
      'Los nombres en los canales los elige cada uno y cualquiera puede imitarlos. Para algo delicado, verifica antes la clave pública de este contacto por otro medio.';

  @override
  String get dmChannel_dontShowAgain => 'No volver a mostrar';

  @override
  String get batterySleep_title => 'Mantener MeshTrax activo';

  @override
  String get batterySleep_bodySamsung =>
      'Los teléfonos Samsung suspenden las apps para ahorrar batería, lo que corta tu radio. Abre Ajustes → Aplicaciones → MeshTrax → Batería y elige Sin restricciones. Revisa también Batería → Límites de uso en segundo plano y asegúrate de que MeshTrax no esté en Aplicaciones en suspensión ni en Aplicaciones en suspensión profunda.';

  @override
  String get batterySleep_bodyGeneric =>
      'Tu teléfono puede detener MeshTrax en segundo plano para ahorrar batería, lo que corta tu radio. Abre los ajustes de batería y pon MeshTrax en Sin restricciones (o Sin limitaciones). En algunos teléfonos también tienes que activar el Inicio automático para MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Abrir ajustes';

  @override
  String get batterySleep_notNow => 'Ahora no';

  @override
  String get batterySleep_settingsTile =>
      'Mantener MeshTrax activo en segundo plano';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Evita que el ahorro de batería del teléfono suspenda MeshTrax';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Aún no puedes enviar un mensaje directo a $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Aún no tienes su clave, y necesitará la tuya para responder — las claves solo viajan en los anuncios. «Enviar mi anuncio» difunde el tuyo desde aquí mismo. «Preguntar en el canal» escribe una petición en el cuadro de mensaje para que la envíes.';

  @override
  String get dmChannel_askInChannel => 'Preguntar en el canal';

  @override
  String get dmChannel_sendMyAdvert => 'Enviar mi anuncio';

  @override
  String get dmChannel_askText =>
      'por favor, envía un anuncio para que pueda mandarte un mensaje directo';

  @override
  String get dmChannel_watching =>
      'Esperando su anuncio — te avisaremos aquí cuando llegue.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name ya es accesible';
  }

  @override
  String get dmChannel_openDm => 'MD';

  @override
  String get appSettings_zoomLevel => 'Nivel de zoom';

  @override
  String get common_reset => 'Restablecer';

  @override
  String get chat_reactionsTitle => 'Reacciones';

  @override
  String get chat_reactionUnknownSender => 'Desconocido';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender reaccionó a un mensaje que no está en este chat';
  }

  @override
  String get chat_me => 'Yo';

  @override
  String get emojiCategorySmileys => 'Emoticones';

  @override
  String get emojiCategoryGestures => 'Gestos';

  @override
  String get emojiCategoryHearts => 'Corazones';

  @override
  String get emojiCategoryObjects => 'Objetos';

  @override
  String get gifPicker_title => 'Elegir un GIF';

  @override
  String get gifPicker_searchHint => 'Buscar GIFs...';

  @override
  String get gifPicker_poweredBy => 'Powered by GIPHY';

  @override
  String get gifPicker_noGifsFound => 'No se encontraron GIFs';

  @override
  String get gifPicker_failedLoad => 'No se pudo cargar los GIFs';

  @override
  String get gifPicker_failedSearch => 'No se encontraron GIFs';

  @override
  String get gifPicker_noInternet => 'No hay conexión a internet';

  @override
  String get debugLog_appTitle => 'Registro de Depuración de la App';

  @override
  String get debugLog_bleTitle => 'Registro de Depuración BLE';

  @override
  String get debugLog_copyLog => 'Copiar registro';

  @override
  String get debugLog_saveLog => 'Guardar registro en archivo';

  @override
  String get debugLog_saved => 'Registro guardado';

  @override
  String get debugLog_saveCancelled => 'Guardado cancelado';

  @override
  String get debugLog_filterAll => 'Todo';

  @override
  String get debugLog_filterWarnings => 'Advertencias';

  @override
  String get debugLog_filterErrors => 'Errores';

  @override
  String get debugLog_clearLog => 'Borrar registro';

  @override
  String get debugLog_copied => 'Registro de depuración copiado';

  @override
  String get debugLog_bleCopied => 'Registro BLE copiado';

  @override
  String get debugLog_noEntries => 'Aún no hay registros de depuración.';

  @override
  String get debugLog_enableInSettings =>
      'Habilitar el registro de depuración de la aplicación en la configuración';

  @override
  String get debugLog_frames => 'Marcos';

  @override
  String get debugLog_rawLogRx => 'Registro Crudo-RX';

  @override
  String get debugLog_noBleActivity => 'Aún no hay actividad BLE';

  @override
  String debugFrame_length(int count) {
    return 'Longitud del Marco: $count bytes';
  }

  @override
  String debugFrame_command(String value) {
    return 'Comando: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Mensaje de Texto:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destino PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Marca de tiempo: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Banderas: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Tipo de texto: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Comando CLI';

  @override
  String get debugFrame_textTypePlain => 'Sencillo';

  @override
  String debugFrame_text(String text) {
    return '- Texto: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Mapeo Hexadecimal:';

  @override
  String get chat_hopSingular => 'salta';

  @override
  String get chat_hopPlural => 'salta';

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
  String get chat_setCustomPath => 'Establecer Ruta Personalizada';

  @override
  String get chat_fullPath => 'Ruta completa';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Los detalles de la ruta aún no están disponibles. Intenta enviar un mensaje para refrescar.';

  @override
  String get chat_type => 'Escribe';

  @override
  String get chat_path => 'Ruta';

  @override
  String get chat_publicKey => 'Clave Pública';

  @override
  String get chat_compressOutgoingMessages => 'Comprimir mensajes salientes';

  @override
  String get chat_floodForced => 'Inundación (forzada)';

  @override
  String get chat_directForced => 'Directo (forzado)';

  @override
  String chat_hopsForced(int count) {
    return '$count saltos (forzados)';
  }

  @override
  String get chat_floodAuto => 'Inundación (automática)';

  @override
  String get chat_direct => 'Guardar';

  @override
  String get chat_poiShared => 'Punto de Interés Compartido';

  @override
  String chat_unread(int count) {
    return 'Sin leer: $count';
  }

  @override
  String get chat_openLink => '¿Abrir enlace?';

  @override
  String get chat_openLinkConfirmation =>
      '¿Quiere abrir este enlace en su navegador?';

  @override
  String get chat_open => 'Abrir';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'No se pudo abrir el enlace: $url';
  }

  @override
  String get chat_invalidLink => 'Formato de enlace no válido';

  @override
  String get map_noNodesWithLocation => 'No hay nodos con datos de ubicación';

  @override
  String get map_nodesNeedGps =>
      'Solo aparecen en el mapa los nodos que comparten GPS';

  @override
  String map_nodesCount(int count) {
    return 'Nodos: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Ganchos: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Repetidor';

  @override
  String get map_room => 'Habitación';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Pin (DM)';

  @override
  String get map_pinPrivate => 'Bloqueo (Privado)';

  @override
  String get map_pinPublic => 'Clave (Pública)';

  @override
  String get map_lastSeen => 'Última vez que se vio';

  @override
  String get map_disconnectConfirm =>
      '¿Está seguro de que desea desconectarse de este dispositivo?';

  @override
  String get map_from => 'De';

  @override
  String get map_source => 'Fuente';

  @override
  String get map_flags => 'Banderas';

  @override
  String get map_shareMarkerHere => 'Compartir marcador aquí';

  @override
  String get map_lastKnown => 'Última posición';

  @override
  String map_lastKnownAt(String time) {
    return 'Última posición · $time';
  }

  @override
  String get route_fromLastKnown =>
      'Desde tu última posición conocida, puede ser antigua';

  @override
  String route_fromLastKnownAt(String time) {
    return 'Desde tu última posición conocida ($time), puede ser antigua';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'Desde donde estabas a las $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Empieza a $distance de tu punto de partida, fuera de todo camino cartografiado';
  }

  @override
  String get route_conditionsCaveat =>
      'MeshTrax no sabe de cierres, deslaves ni qué caminos necesitan 4x4. Consulta el estado actual antes de salir.';

  @override
  String route_dataDate(String date) {
    return 'Datos del mapa del $date';
  }

  @override
  String get gps_lastKnown => 'Tu última posición conocida, puede ser antigua';

  @override
  String gps_lastKnownAt(String time) {
    return 'Tu última posición conocida ($time), puede ser antigua';
  }

  @override
  String get map_setAsMyLocation => 'Establecer mi ubicación';

  @override
  String get map_pinLabel => 'Etiqueta de marcador';

  @override
  String get map_label => 'Etiqueta';

  @override
  String get map_pointOfInterest => 'Punto de interés';

  @override
  String get map_sendToContact => 'Enviar a contacto';

  @override
  String get map_sendToChannel => 'Enviar a canal';

  @override
  String get map_noChannelsAvailable => 'No hay canales disponibles';

  @override
  String get map_publicLocationShare => 'Compartir ubicación pública';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return '¿Compartir una ubicación en $channelLabel? Es pública: cualquiera puede verla.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Conéctate a un dispositivo para compartir marcadores';

  @override
  String get map_filterNodes => 'Filtrar Nodos';

  @override
  String get map_chatNodes => 'Nodos de Chat';

  @override
  String get map_repeaters => 'Repetidores';

  @override
  String get map_otherNodes => 'Otros Nodos';

  @override
  String get map_showOverlaps => 'Superposiciones de tecla repetidora';

  @override
  String get map_keyPrefix => 'Prefijo de clave';

  @override
  String get map_filterByKeyPrefix => 'Filtrar por prefijo clave';

  @override
  String get map_publicKeyPrefix => 'Prefijo de clave pública';

  @override
  String get map_showDiscoveryContacts => 'Mostrar Contactos de Descubrimiento';

  @override
  String get map_guessedLocation => 'Ubicación estimada';

  @override
  String get map_whichOne => '¿Cuál?';

  @override
  String get map_lastSeenTime => 'Última vez que se vio';

  @override
  String get map_timeFilterPins =>
      'Ocultar marcadores anteriores a «Última vez que se vio»';

  @override
  String get map_sharedPin => 'Pin compartido';

  @override
  String get map_joinRoom => 'Únete a la sala';

  @override
  String get map_manageRepeater => 'Gestionar Repetidor';

  @override
  String get map_tapToAdd => 'Pulse en los nodos para agregarlos al camino.';

  @override
  String get map_runTrace => 'Ejecutar Rastreo de Ruta';

  @override
  String get map_runTraceWithReturnPath => 'Volver atrás por el mismo camino.';

  @override
  String get map_removeLast => 'Eliminar último';

  @override
  String get map_pathTraceCancelled => 'Rastreo de ruta cancelado.';

  @override
  String get time_justNow => 'Hace un momento';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minutos hace.';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h hace';
  }

  @override
  String time_daysAgo(int days) {
    return '$days días hace';
  }

  @override
  String get time_hour => 'hora';

  @override
  String get time_hours => 'horas';

  @override
  String get time_day => 'día';

  @override
  String get time_days => 'días';

  @override
  String get time_week => 'semana';

  @override
  String get time_weeks => 'semanas';

  @override
  String get time_month => 'mes';

  @override
  String get time_months => 'meses';

  @override
  String get time_minutes => 'minutos';

  @override
  String get time_allTime => 'Todas las veces';

  @override
  String get dialog_disconnect => 'Desconectar';

  @override
  String get dialog_disconnectConfirm =>
      '¿Está seguro de que desea desconectarse de este dispositivo?';

  @override
  String get login_repeaterLogin => 'Iniciar sesión en el Repetidor';

  @override
  String get login_roomLogin => 'Inicio de Sala';

  @override
  String get login_password => 'Contraseña';

  @override
  String get login_enterPassword => 'Introducir contraseña';

  @override
  String get login_savePassword => 'Guardar contraseña';

  @override
  String get login_autoLogin => 'Inicio de sesión automático';

  @override
  String get login_autoLoggingIn =>
      'Iniciando sesión con la contraseña guardada…';

  @override
  String get login_cancelAutoLogin => 'Cancelar inicio de sesión automático';

  @override
  String get login_savePasswordSubtitle =>
      'La contraseña se almacenará de forma segura en este dispositivo.';

  @override
  String get login_repeaterDescription =>
      'Ingrese la contraseña del repetidor para acceder a la configuración y el estado.';

  @override
  String get login_roomDescription =>
      'Ingrese la contraseña de la sala para acceder a la configuración y el estado.';

  @override
  String get login_login => 'Iniciar sesión';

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
    return 'Intentar $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Iniciando sesión… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Sesión iniciada';

  @override
  String get repeater_noAnswer => 'Sin respuesta';

  @override
  String login_failed(String error) {
    return 'Inicio fallido: $error';
  }

  @override
  String get login_failedMessage =>
      'Inicio fallido. La contraseña es incorrecta o el repetidor no está disponible.';

  @override
  String get common_reload => 'Recargar';

  @override
  String get common_clear => 'Borrar';

  @override
  String get path_hexPrefixInstructions =>
      'Introduzca los prefijos hexadecimales de 2 caracteres para cada salto, separados por comas.';

  @override
  String get path_hexPrefixExample =>
      'Ejemplo: A1,F2,3C (cada nodo utiliza el primer byte de su clave pública).';

  @override
  String get path_helperMaxHops =>
      'Máximo 64 saltos. Cada prefijo tiene 2 caracteres hexadecimales (1 byte).';

  @override
  String get repeater_management => 'Gestión de Repetidores';

  @override
  String get room_management => 'Administración del Servidor de Habitación';

  @override
  String get repeater_guest => 'Información sobre repetidores';

  @override
  String get repeater_readOnly => 'Información del repetidor, solo lectura';

  @override
  String get room_guest => 'Información del servidor';

  @override
  String get repeater_managementTools => 'Herramientas de Gestión';

  @override
  String get repeater_guestTools => 'Herramientas para invitados';

  @override
  String get repeater_status => 'Estado';

  @override
  String get repeater_statusSubtitle =>
      'Ver el estado, las estadísticas y los vecinos del repetidor';

  @override
  String get repeater_telemetry => 'Telemetry';

  @override
  String get repeater_telemetrySubtitle =>
      'Ver la telemetría de los sensores y las estadísticas del sistema';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Enviar comandos al repetidor';

  @override
  String get repeater_neighbors => 'Vecinos';

  @override
  String get repeater_neighborsSubtitle => 'Ver vecinos de salto cero.';

  @override
  String get repeater_settings => 'Configuración';

  @override
  String get repeater_settingsSubtitle => 'Configurar parámetros del repetidor';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Sincronización del reloj después de iniciar sesión';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Enviar automáticamente la función de \"sincronización de reloj\" después de un inicio de sesión exitoso.';

  @override
  String get repeater_statusTitle => 'Estado del Repetidor';

  @override
  String get repeater_refresh => 'Actualizar';

  @override
  String get repeater_statusRequestTimeout => 'Solicitud de estado caducó.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Error al cargar el estado: $error';
  }

  @override
  String get repeater_systemInformation => 'Información del sistema';

  @override
  String get repeater_battery => 'Batería';

  @override
  String get repeater_clockAtLogin => 'Reloj (al inicio de sesión)';

  @override
  String get repeater_uptime => 'Tiempo de actividad';

  @override
  String get repeater_queueLength => 'Longitud de la cola';

  @override
  String get repeater_debugFlags => 'Marcadores de Depuración';

  @override
  String get repeater_radioStatistics => 'Estadísticas de Radio';

  @override
  String get repeater_lastRssi => 'Último RSSI';

  @override
  String get repeater_lastSnr => 'Último SNR';

  @override
  String get repeater_noiseFloor => 'Nivel de Ruido';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Estadísticas del Paquete';

  @override
  String get repeater_sent => 'Enviado';

  @override
  String get repeater_received => 'Recibido';

  @override
  String get repeater_duplicates => 'Duplicados';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days días ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Total: $total, Inundación: $flood, Directo: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Total: $total, Inundación: $flood, Directo: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Inundación: $flood, Directo: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get repeater_settingsTitle => 'Configuración del Repetidor';

  @override
  String get repeater_basicSettings => 'Configuración Básica';

  @override
  String get repeater_repeaterName => 'Nombre del Repetidor';

  @override
  String get repeater_repeaterNameHelper =>
      'Mostrar nombre para este repetidor';

  @override
  String get repeater_ownerInfo => 'Datos del propietario';

  @override
  String get repeater_ownerInfoHelper => 'Quién lo gestiona y cómo contactarlo';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Necesita firmware 1.12 o posterior';

  @override
  String get repeater_adminPassword => 'Contraseña de Administrador';

  @override
  String get repeater_adminPasswordHelper => 'Contraseña de acceso completo';

  @override
  String get repeater_guestPassword => 'Contraseña de invitado';

  @override
  String get repeater_guestPasswordHelper =>
      'Acceso de solo lectura con contraseña';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Los miembros inician sesión y publican con esta contraseña';

  @override
  String get repeater_radioSettings => 'Configuración de Radio';

  @override
  String get repeater_frequencyMhz => 'Frecuencia (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Potencia';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Ancho de banda';

  @override
  String get repeater_spreadingFactor => 'Factor de propagación';

  @override
  String get repeater_codingRate => 'Tasa de Programación';

  @override
  String get repeater_locationSettings => 'Configuración de Ubicación';

  @override
  String get repeater_latitude => 'Latitud';

  @override
  String get repeater_latitudeHelper =>
      'Grados decimales (por ejemplo, 37.7749)';

  @override
  String get repeater_longitude => 'Longitud';

  @override
  String get repeater_longitudeHelper =>
      'Grados decimales (por ejemplo, -122.4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Características';

  @override
  String get repeater_packetForwarding => 'Enrutamiento de Paquetes';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Habilitar el repetidor para reenviar paquetes';

  @override
  String get repeater_guestAccess => 'Acceso de Invitados';

  @override
  String get repeater_guestAccessSubtitle =>
      'Permitir acceso de invitado en solo lectura';

  @override
  String get repeater_privacyMode => 'Modo Privacidad';

  @override
  String get repeater_privacyModeSubtitle =>
      'Ocultar nombre/ubicación en anuncios';

  @override
  String get repeater_advertisementSettings => 'Configuración de Anuncios';

  @override
  String get repeater_localAdvertInterval => 'Intervalo de Anuncio Local';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Intervalo de Anuncio de Inundación';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours horas';
  }

  @override
  String get repeater_encryptedAdvertInterval => 'Intervalo de Anuncio Cifrado';

  @override
  String get repeater_dangerZone => 'Zona de Peligro';

  @override
  String get repeater_rebootRepeater => 'Reiniciar Repetidor';

  @override
  String get repeater_rebootRepeaterSubtitle =>
      'Reiniciar el dispositivo repetidor';

  @override
  String get repeater_rebootRepeaterConfirm =>
      '¿Está seguro de que desea reiniciar este repetidor?';

  @override
  String get repeater_radioChangeTitle => '¿Cambiar los ajustes de radio?';

  @override
  String get repeater_radioChangeBody =>
      'Se aplican cuando el repetidor se reinicia. Después, esta radio solo lo alcanza con los mismos ajustes.';

  @override
  String get repeater_regenerateIdentityKey => 'Regenerar Clave de Identidad';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Generar nueva pareja de clave pública/privada';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Esto generará una nueva identidad para el repetidor. Continuar?';

  @override
  String get repeater_eraseFileSystem => 'Borrar Sistema de Archivos';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formatear el sistema de archivos del repetidor';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'ADVERTENCIA: Esto borrará todos los datos del repetidor. ¡Esto no se puede deshacer!';

  @override
  String get repeater_eraseSerialOnly =>
      'Borrar solo está disponible a través de la consola serial.';

  @override
  String repeater_commandSent(String command) {
    return 'Comando enviado: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Error al enviar el comando: $error';
  }

  @override
  String get repeater_confirm => 'Confirmar';

  @override
  String get repeater_settingsSaved => 'Guardado de ajustes exitoso';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Error al guardar la configuración: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Actualizar Configuración Básica';

  @override
  String get repeater_refreshRadioSettings => 'Actualizar Ajustes de Radio';

  @override
  String get repeater_refreshTxPower => 'Actualizar TX de energía';

  @override
  String get repeater_refreshLocationSettings =>
      'Actualizar Configuración de Ubicación';

  @override
  String get repeater_refreshPacketForwarding =>
      'Actualizar Enrutamiento de Paquetes';

  @override
  String get repeater_refreshGuestAccess => 'Actualizar Acceso Invitados';

  @override
  String get repeater_refreshPrivacyMode => 'Actualizar Modo Privacidad';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Actualizar Configuración de Anuncios';

  @override
  String repeater_refreshed(String label) {
    return '$label actualizado';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Error al refrescar $label';
  }

  @override
  String get repeater_cliTitle => 'Repetidor CLI';

  @override
  String get repeater_debugNextCommand => 'Siguiente Comando de Depuración';

  @override
  String get repeater_commandHelp => 'Ayuda';

  @override
  String get repeater_clearHistory => 'Borrar historial';

  @override
  String get repeater_noCommandsSent => 'Aún no se han enviado comandos.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Escriba un comando a continuación o use comandos rápidos';

  @override
  String get repeater_enterCommandHint => 'Escribir comando...';

  @override
  String get repeater_previousCommand => 'Comando anterior';

  @override
  String get repeater_nextCommand => 'Siguiente comando';

  @override
  String get repeater_enterCommandFirst => 'Escriba un comando primero';

  @override
  String get repeater_cliCommandFrameTitle => 'Marco de Comando CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Error: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Obtener Nombre';

  @override
  String get repeater_cliQuickGetRadio => 'Obtener Radio';

  @override
  String get repeater_cliQuickGetTx => 'Obtener TX';

  @override
  String get repeater_cliQuickNeighbors => 'Vecinos';

  @override
  String get repeater_cliQuickVersion => 'Versión';

  @override
  String get repeater_cliQuickAdvertise => 'Anunciar';

  @override
  String get repeater_cliQuickClock => 'Reloj';

  @override
  String get repeater_cliQuickClockSync => 'Sincronización del reloj';

  @override
  String get repeater_cliQuickDiscovery => 'Descubrir Vecinos';

  @override
  String get repeater_cliQuickRepeatOn => 'Activar repetición';

  @override
  String get repeater_cliQuickRepeatOff => 'Desactivar repetición';

  @override
  String get repeater_cliHelpAdvert => 'Envía un paquete de publicidad';

  @override
  String get repeater_cliHelpReboot =>
      'Reinicia el dispositivo. (ten en cuenta, es normal que aparezca \'Timeout\')';

  @override
  String get repeater_cliHelpClock =>
      'Muestra la hora actual según el reloj del dispositivo.';

  @override
  String get repeater_cliHelpPassword =>
      'Establece una nueva contraseña de administrador para el dispositivo.';

  @override
  String get repeater_cliHelpVersion =>
      'Muestra la versión del dispositivo y la fecha de compilación del firmware.';

  @override
  String get repeater_cliHelpClearStats =>
      'Reinicia varios contadores de estadísticas a cero.';

  @override
  String get repeater_cliHelpSetAf => 'Establece el factor de tiempo de aire.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Habilita o deshabilita el rol del repetidor para este nodo.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Servidor de la sala) Si está \"activado\", entonces el inicio de sesión con una contraseña en blanco estará permitido, pero no se podrá publicar en la sala. (solo lectura).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Establece el número máximo de saltos de paquetes de inundación entrantes (si es >= máximo, el paquete no se enruta).';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Establece el Umbral de Interferencia (en dB). El valor predeterminado es 14. Establecerlo en 0 desactiva la detección de interferencias del canal.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Establece el intervalo para restablecer el Control Automático de Ganancia. Establecer en 0 para desactivarlo.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Habilita o deshabilita la función de \'ACKs dobles\'.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Establece el intervalo del temporizador en minutos para enviar un paquete de anuncio local (sin salto). Establecer en 0 para desactivarlo.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Establece el intervalo del temporizador en horas para enviar un paquete de anuncio masivo. Establecer en 0 para desactivarlo.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Establece/actualiza la contraseña del invitado. (para repetidores, los inicios de sesión de invitado pueden enviar la solicitud \"Obtener Estadísticas\")';

  @override
  String get repeater_cliHelpSetName => 'Establece el nombre del anuncio.';

  @override
  String get repeater_cliHelpSetLat =>
      'Establece la latitud del mapa de publicidad. (grados decimales)';

  @override
  String get repeater_cliHelpSetLon =>
      'Establece la longitud del mapa de la publicidad. (grados decimales)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Establece parámetros de radio completamente nuevos y los guarda en las preferencias. Requiere un comando \"reboot\" para aplicarlos.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Configura (experimental) la base para aplicar un ligero retraso a los paquetes recibidos, según la fuerza de la señal/puntuación. Establece en 0 para desactivar.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Establece un factor multiplicado con el tiempo de aire para un paquete de modo de inundación y con un sistema de ranura aleatorio, para retrasar su reenvío (para disminuir la probabilidad de colisiones).';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Igual que txdelay, pero para aplicar un retraso aleatorio a la transferencia de paquetes en modo directo.';

  @override
  String get repeater_cliHelpSetBridgeEnabled =>
      'Habilitar/Deshabilitar puente.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Establecer retraso antes de retransmitir paquetes.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Elige si el puente retransmitirá paquetes recibidos o paquetes transmitidos.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Establecer la velocidad de baudios del enlace serial para los puentes rs232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Establecer secreto de puente para puentes espnow.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Establece un factor personalizado para ajustar el voltaje de la batería reportado (solo soportado en selectas placas).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Establece parámetros de radio temporales para el número dado de minutos, volviendo a los parámetros de radio originales posteriormente. (no guarda en preferencias).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifica el ACL. Elimina la entrada coincidente (por prefijo de pubkey) si \"permissions\" es cero. Añade una nueva entrada si el pubkey-hex tiene longitud completa y no está actualmente en el ACL. Actualiza la entrada mediante el prefijo de pubkey coincidente. Los bits de permiso varían según el rol del firmware, pero los dos bits inferiores son: 0 (Invitado), 1 (Solo lectura), 2 (Lectura/escritura), 3 (Administrador).';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Obtiene tipo de puente ninguno, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Inicia el registro de paquetes en el sistema de archivos.';

  @override
  String get repeater_cliHelpLogStop =>
      'Detener el registro de paquetes al sistema de archivos.';

  @override
  String get repeater_cliHelpLogErase =>
      'Elimina los registros del paquete del sistema de archivos.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Muestra una lista de otros nodos repetidores escuchados a través de anuncios de un solo salto. Cada línea es id-prefijo-hex:marca de tiempo:times-snr-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Elimina la primera entrada coincidente (por prefijo de pubkey (hex)) de la lista de vecinos.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'NOTA: este es un invocación multi-comando especial. Cada comando subsiguiente es un nombre de región (indentado con espacios para indicar la jerarquía padre, con un espacio mínimo). Terminado enviando una línea en blanco/comando.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Busca la región con el prefijo de nombre dado (o \"\" para el ámbito global). Responde con \"-> nombre-región (nombre-padre) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Agrega o actualiza una definición de región con el nombre dado.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Elimina una definición de región con el nombre dado. (debe coincidir exactamente y no tener regiones hijas)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Establece el permiso de \'F\'lujo para la región dada. (\'\' para el ámbito global/legado)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Elimina el permiso de \'F\'lood para la región especificada. (NOTA: en esta etapa NO se recomienda utilizarlo en el ámbito global/legado!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Responde con la región \'home\' actual. (Aún no se ha aplicado en ninguna parte, reservado para el futuro).';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Establece la región \'hogar\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Persiste la lista/mapa de regiones al almacenamiento.';

  @override
  String get repeater_cliHelpGps =>
      'Muestra el estado del GPS. Cuando el GPS está apagado, responde solo con \"apagado\", si está encendido, responde con \"encendido\", estado, fijación, número de satélites.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Activa o desactiva el modo GPS.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Sincroniza la hora del nodo con el reloj GPS.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Establece la posición del nodo a las coordenadas GPS y guarda las preferencias.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Da la configuración de la publicidad del nodo de ubicación:\n- ninguno: no incluir la ubicación en las publicidad\n- compartir: compartir la ubicación GPS (del SensorManager)\n- preferencias: publicidad la ubicación almacenada en preferencias';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Configura la configuración de la publicidad de la ubicación.';

  @override
  String get repeater_cliHelpIntro =>
      'Toca un comando para ponerlo en el cuadro y luego sustituye las partes entre llaves. Toca un botón get para leer ese ajuste. Estos son los comandos del firmware 1.18; un firmware más antiguo puede no tenerlos todos.';

  @override
  String get repeater_cliSectionRadio => 'Radio';

  @override
  String get repeater_cliSectionPower => 'Alimentación';

  @override
  String get repeater_cliSectionRegions => 'Regiones';

  @override
  String get repeater_cliSectionSensors => 'Sensores';

  @override
  String get repeater_cliSectionRoom => 'Servidor de sala';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Envía un anuncio que solo oyen las radios al alcance directo. Los repetidores no lo retransmiten.';

  @override
  String get repeater_cliHelpClockSync =>
      'Pone el reloj del dispositivo a la hora de tu teléfono. El reloj solo puede avanzar.';

  @override
  String get repeater_cliHelpTime =>
      'Pone el reloj en una hora Unix en segundos. El reloj solo puede avanzar.';

  @override
  String get repeater_cliHelpBoard =>
      'Muestra el fabricante y el modelo de la placa.';

  @override
  String get repeater_cliHelpGetRole =>
      'Muestra el rol del firmware, como repetidor o servidor de sala.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Muestra la clave pública del dispositivo.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Retrasa el reloj a mayo de 2024 y reinicia. Úsalo cuando el reloj vaya adelantado y luego ejecuta clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Apaga el dispositivo hasta que se pulse su botón o se corte y se restablezca su alimentación. shutdown hace lo mismo.';

  @override
  String get repeater_cliHelpStartOta =>
      'Inicia una actualización inalámbrica del firmware, en las placas que lo admiten. La respuesta indica cómo conectarse.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Publica un mensaje en la sala desde el propio servidor de sala.';

  @override
  String get repeater_cliHelpGetFreq =>
      'Muestra la frecuencia de radio en MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Define la potencia de transmisión LoRa en dBm. Se aplica al momento.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Define la parte del tiempo que la radio puede pasar transmitiendo, en porcentaje. Es el factor de tiempo de aire en otra unidad.';

  @override
  String get repeater_cliHelpSetCad =>
      'Activa o desactiva la detección de actividad en el canal: la radio escucha si hay otras señales LoRa antes de transmitir.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Activa o desactiva la ganancia de recepción aumentada, en las radios que la tienen.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Solo radios LR2021: escucha también hasta tres factores de propagación más.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Define los datos del propietario que el dispositivo da con su nombre y versión cuando se le piden. Usa | para una nueva línea.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Como flood.max, pero para los paquetes de inundación enviados sin región.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Como flood.max, pero para los anuncios. El valor predeterminado es 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Define con qué rigor el repetidor descarta los paquetes de inundación que circulan en bucle. El valor predeterminado es minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Define cuántos bytes añade cada salto a la ruta de un paquete: 0 para 1 byte, 1 para 2 bytes, 2 para 3 bytes.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Sustituye la identidad del dispositivo por esta clave privada. Reinicia para aplicarla. La identidad anterior se pierde a menos que hayas guardado su clave.';

  @override
  String get repeater_cliHelpPower =>
      'Muestra el voltaje de la batería y si hay conectada alimentación externa: USB, solar u otra.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Indica si el ahorro de energía está activado.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Activa o desactiva el ahorro de energía. Las placas nRF52 empiezan a ahorrar al momento; las ESP32, a los 2 minutos.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Indica si la placa tiene gestión de energía.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Indica si el dispositivo funciona con alimentación externa o con su batería.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Indica por qué se inició el dispositivo la última vez y por qué se apagó la última vez.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Muestra el voltaje de la batería en el último arranque del dispositivo.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Muestra la versión del bootloader, en las placas nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Pide a los repetidores cercanos que respondan, para llenar la lista de vecinos.';

  @override
  String get repeater_cliHelpRegions =>
      'Lista las regiones y cuáles se repiten (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Añade regiones en un solo comando: cada nombre va debajo del anterior. Escribe name|parent para poner en su lugar el siguiente nombre bajo ese padre.';

  @override
  String get repeater_cliHelpRegionList =>
      'Lista las regiones que se repiten (allowed) o no (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Muestra la región predeterminada: en la que salen los paquetes de inundación del propio dispositivo.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Define la región predeterminada, o <null> para ninguna. Un nombre nuevo se añade como región. Se guarda al momento.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Muestra detalles del GPS para encontrar problemas.';

  @override
  String get repeater_cliHelpSensorList =>
      'Lista los ajustes de sensores de la placa. Añade un número para empezar más abajo en la lista.';

  @override
  String get repeater_cliHelpSensorGet => 'Muestra un ajuste de sensor.';

  @override
  String get repeater_cliHelpSensorSet => 'Cambia un ajuste de sensor.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Define el canal Wi-Fi de los puentes ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Lista de comandos';

  @override
  String get repeater_commandsListNote =>
      'NOTA: para los diversos comandos \"set...\", también existe un comando \"get...\".';

  @override
  String get repeater_general => 'General';

  @override
  String get repeater_settingsCategory => 'Configuración';

  @override
  String get repeater_bridge => 'Puente';

  @override
  String get repeater_logging => 'Registrando';

  @override
  String get repeater_neighborsRepeaterOnly => 'Vecinos (solo repetidor)';

  @override
  String get repeater_regionNote =>
      'Se han introducido los comandos de región para gestionar las definiciones y permisos de la región.';

  @override
  String get repeater_gpsManagement => 'Gestión de GPS';

  @override
  String get repeater_gpsNote =>
      'Se ha introducido un comando GPS para gestionar temas relacionados con la ubicación.';

  @override
  String get telemetry_requestTimeout => 'Solicitud de telemetría ha expirado.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Error al cargar la telemetría: $error';
  }

  @override
  String get telemetry_noData => 'No hay datos de telemetría disponibles.';

  @override
  String telemetry_updated(String time) {
    return 'Actualizado $time';
  }

  @override
  String get telemetry_thisRepeater => 'Este repetidor';

  @override
  String telemetry_sensor(int channel) {
    return 'Sensor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Humedad';

  @override
  String get telemetry_pressureLabel => 'Presión';

  @override
  String get telemetry_lightLabel => 'Luz';

  @override
  String get telemetry_batteryLabel => 'Batería';

  @override
  String get telemetry_voltageLabel => 'Voltaje';

  @override
  String get telemetry_mcuTemperatureLabel => 'Temperatura del MCU';

  @override
  String get telemetry_temperatureLabel => 'Temperatura';

  @override
  String get telemetry_currentLabel => 'Actual';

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
  String get neighbors_receivedData => 'Recibidas Datos de Vecinos';

  @override
  String get neighbors_requestTimedOut =>
      'Los vecinos solicitan que se desconecte.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Error al cargar vecinos: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Repetidores Vecinos';

  @override
  String get neighbors_noData => 'No hay datos de vecinos disponibles.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Clave pública desconocida $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Escuchado: $time hace atrás';
  }

  @override
  String get channelPath_title => 'Ruta del Paquete';

  @override
  String get channelPath_viewMap => 'Ver mapa';

  @override
  String get channelPath_otherObservedPaths => 'Otros caminos observados';

  @override
  String get channelPath_repeaterHops => 'Saltos del Repetidor';

  @override
  String get channelPath_noHopDetails =>
      'Los detalles del paquete no están disponibles.';

  @override
  String get channelPath_messageDetails => 'Detalles del mensaje';

  @override
  String get channelPath_senderLabel => 'Remitente';

  @override
  String get channelPath_timeLabel => 'Tiempo';

  @override
  String get channelPath_repeatsLabel => 'Repetir';

  @override
  String channelPath_pathLabel(int index) {
    return 'Ruta $index';
  }

  @override
  String get channelPath_observedLabel => 'Observado';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Ruta observada $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'No datos de ubicación';

  @override
  String get channelPath_unknownPath => 'Desconocido';

  @override
  String get channelPath_floodPath => 'Inundación';

  @override
  String get channelPath_directPath => 'Guardar';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'quedan $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Demasiado largo para MeshTrax: sale como mensaje estándar';

  @override
  String get chat_standardMode => 'Estándar';

  @override
  String get chat_switchToStandard =>
      'Enviar mensajes estándar a este contacto';

  @override
  String get chat_switchToMeshTrax =>
      'Enviar mensajes de MeshTrax a este contacto';

  @override
  String get chat_sentStandard => 'Mensaje estándar';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Captado en camino, faltaba: $hops';
  }

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 de $total saltos';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed de $total saltos';
  }

  @override
  String get channelPath_mapTitle => 'Mapa de Rutas';

  @override
  String get channelPath_noRepeaterLocations =>
      'No hay ubicaciones disponibles para el repetidor en esta ruta.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Ruta $index (Principal)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Ruta';

  @override
  String get channelPath_observedPathHeader => 'Ruta Observada';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'No hay detalles de salto disponibles para este paquete.';

  @override
  String get channelPath_unknownRepeater => 'Repetidor Desconocido';

  @override
  String get community_title => 'Comunidad';

  @override
  String get community_create => 'Crear Comunidad';

  @override
  String get community_createDesc =>
      'Crear una nueva comunidad y compartir a través de código QR.';

  @override
  String get community_join => 'Únete';

  @override
  String get community_joinTitle => 'Únete a la comunidad';

  @override
  String community_joinConfirmation(String name) {
    return '¿Quieres unirte a la comunidad \"$name\"?';
  }

  @override
  String get community_scanQr => 'Escanear Código QR de la Comunidad';

  @override
  String get community_scanInstructions =>
      'Apunte la cámara a un código QR de la comunidad';

  @override
  String get community_showQr => 'Mostrar Código QR';

  @override
  String get community_publicChannel => 'Comunidad Pública';

  @override
  String get community_hashtagChannel => 'Hashtag de la Comunidad';

  @override
  String get community_name => 'Nombre de la comunidad';

  @override
  String get community_enterName => 'Introducir nombre de comunidad';

  @override
  String community_created(String name) {
    return 'Comunidad \"$name\" creada';
  }

  @override
  String community_joined(String name) {
    return 'Se unió a la comunidad \"$name\"';
  }

  @override
  String get community_qrTitle => 'Compartir Comunidad';

  @override
  String community_qrInstructions(String name) {
    return 'Escanear este código QR para unirte a $name';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Los canales de hashtag de la comunidad solo son accesibles para los miembros de la comunidad';

  @override
  String get community_invalidQrCode => 'Código QR de comunidad no válido';

  @override
  String get community_alreadyMember => 'Ya eres Miembro';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Ya eres miembro de \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Añadir Canal Público de la Comunidad';

  @override
  String get community_addPublicChannelHint =>
      'Añade automáticamente el canal público para esta comunidad.';

  @override
  String get community_noCommunities => 'Aún no se han unido comunidades.';

  @override
  String get community_scanOrCreate =>
      'Escanear un código QR o crear una comunidad para comenzar';

  @override
  String get community_manageCommunities => 'Gestionar Comunidades';

  @override
  String get community_delete => 'Salir de la Comunidad';

  @override
  String community_deleteConfirm(String name) {
    return '¿Salir de \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Esto también eliminará $count canal(es) y sus mensajes.';
  }

  @override
  String community_deleted(String name) {
    return 'Has salido de la comunidad \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Regenerar Contraseña Secreta';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regenerar la clave secreta para \"$name\"? Todos los miembros deberán escanear el nuevo código QR para seguir comunicándose.';
  }

  @override
  String get community_regenerate => 'Regenerar';

  @override
  String community_secretRegenerated(String name) {
    return 'Código secreto regenerado para \"$name\"';
  }

  @override
  String get community_updateSecret => 'Actualizar Contraseña';

  @override
  String community_secretUpdated(String name) {
    return 'Confidencialidad actualizada para \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Escanear el nuevo código QR para actualizar el secreto de \"$name\"';
  }

  @override
  String get community_addHashtagChannel => 'Añadir Hashtag de la Comunidad';

  @override
  String get community_addHashtagChannelDesc =>
      'Añadir un canal con hashtag para esta comunidad';

  @override
  String get community_selectCommunity => 'Seleccionar Comunidad';

  @override
  String get community_regularHashtag => 'Etiqueta de Hashtag Regular';

  @override
  String get community_regularHashtagDesc =>
      'Hashtag público (cualquiera puede unirse)';

  @override
  String get community_communityHashtag => 'Hashtag de la Comunidad';

  @override
  String get community_communityHashtagDesc =>
      'Exclusivo para miembros de la comunidad';

  @override
  String community_forCommunity(String name) {
    return 'Para $name';
  }

  @override
  String get listFilter_tooltip => 'Filtrar y ordenar';

  @override
  String get listFilter_sortBy => 'Ordenar por';

  @override
  String get listFilter_latestMessages => 'Últimos mensajes';

  @override
  String get listFilter_heardRecently => 'Escuchado recientemente';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filtros';

  @override
  String get listFilter_source => 'Origen';

  @override
  String get listFilter_saved => 'Guardados';

  @override
  String get listFilter_discovered => 'Descubiertos';

  @override
  String get listFilter_all => 'Todas';

  @override
  String get listFilter_favorites => 'Favoritos';

  @override
  String get listFilter_addToFavorites => 'Añadir a favoritos';

  @override
  String get listFilter_removeFromFavorites => 'Eliminar de las favoritas';

  @override
  String get listFilter_users => 'Usuarios';

  @override
  String get listFilter_repeaters => 'Repetidores';

  @override
  String get listFilter_roomServers => 'Servidores de la sala';

  @override
  String get listFilter_unreadOnly => 'Solo sin leer';

  @override
  String get listFilter_newGroup => 'Nuevo grupo';

  @override
  String get pathTrace_you => 'Tú';

  @override
  String get pathTrace_failed => 'El trazado de ruta falló.';

  @override
  String get pathTrace_notAvailable => 'El trazado de ruta no está disponible.';

  @override
  String get pathTrace_refreshTooltip => 'Actualizar Path Trace';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Uno o más de los lúpulos carecen de una ubicación';

  @override
  String get pathTrace_clearTooltip => 'Borrar ruta';

  @override
  String get pathTrace_tapDestination =>
      'Toca el repetidor al que quieres llegar.';

  @override
  String get pathTrace_pathfinderPicked =>
      'Pathfinder eligió el camino. Toca Rastrear para probarlo.';

  @override
  String get pathTrace_pickWay => 'Toca o escribe los repetidores en orden.';

  @override
  String get pathTrace_pickNext =>
      'Toca o escribe el siguiente repetidor, o toca Rastrear.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'Pathfinder aún no conoce ningún camino a $name. Toca o escribe los repetidores en orden.';
  }

  @override
  String get pathTrace_to => 'Destino';

  @override
  String get pathTrace_out => 'Ida';

  @override
  String get pathTrace_back => 'Vuelta';

  @override
  String get pathTrace_backIsGuess =>
      'El mismo camino de vuelta: aún no se conoce un camino de vuelta.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Camino $n de Pathfinder';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% de probabilidad';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Ida por el camino $n de $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Vuelta por el camino $n de $count';
  }

  @override
  String get pathTrace_otherWays => 'Otros caminos';

  @override
  String get pathTrace_trace => 'Rastrear';

  @override
  String get pathTrace_chooseMyself => 'Elegir yo el camino';

  @override
  String get pathTrace_letPathfinder => 'Dejar que elija Pathfinder';

  @override
  String pathTrace_noWayShort(String name) {
    return 'Pathfinder aún no conoce ningún camino a $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Hacia $name';
  }

  @override
  String customPath_full(int n) {
    return 'Una ruta admite como máximo $n repetidores.';
  }

  @override
  String get repeaterBox_label => 'Añadir por código o nombre';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Cada código tiene $chars caracteres.';
  }

  @override
  String get repeaterBox_noSuchName => 'Ningún repetidor tiene ese nombre.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Ningún contacto tiene $code. + lo añade igualmente.';
  }

  @override
  String get pathTrace_backSameWay => 'Volver por el mismo camino';

  @override
  String get pathTrace_levelStrong => 'Fuerte';

  @override
  String get pathTrace_levelGood => 'Buena';

  @override
  String get pathTrace_levelFair => 'Regular';

  @override
  String get pathTrace_levelWeak => 'Débil';

  @override
  String get pathTrace_levelVeryWeak => 'Mala';

  @override
  String get pathTrace_waiting => 'Enviado. Esperando a que vuelva.';

  @override
  String get pathTrace_notSent => 'No enviado';

  @override
  String get pathTrace_showOnMap => 'Ver en el mapa';

  @override
  String get repeaterPing_pinging => 'Haciendo ping…';

  @override
  String get repeaterPing_again => 'Pingar de nuevo';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Un rastreo necesita códigos de repetidor de 1 o 2 bytes. Este camino está escrito en códigos de $width bytes.';
  }

  @override
  String get pathTrace_notSentRefused => 'La radio no aceptó el rastreo.';

  @override
  String get pathTrace_notSentOffline => 'Sin conexión con la radio.';

  @override
  String get pathTrace_tracing => 'Rastreando…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Intento $n de $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Reintentando';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Aún sin respuesta. Cada repetidor envía un rastreo una sola vez, así que basta un momento de congestión para perderlo.';

  @override
  String get pathTrace_reached => 'Llegó';

  @override
  String get pathTrace_noAnswer => 'Sin respuesta';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · primer intento';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · intento $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Volvió después de que se abandonaran los intentos.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n intentos',
      one: '1 intento',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Ida y vuelta.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'El enlace más débil es de $from a $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'El rastreo no volvió.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'El rastreo no volvió, tampoco por el siguiente mejor camino de Pathfinder.';

  @override
  String get pathTrace_again => 'Rastrear de nuevo';

  @override
  String get pathTrace_changeWay => 'Cambiar el camino';

  @override
  String get contacts_pathTrace => 'Rastreo de caminos';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_showOnMap => 'Ver en el mapa';

  @override
  String get contacts_repeaterPathTrace => 'Rastrear ruta al repetidor';

  @override
  String get contacts_repeaterPing => 'Pingar repetidor';

  @override
  String get contacts_roomPathTrace =>
      'Rastreo de ruta al servidor de la habitación';

  @override
  String get contacts_roomPing => 'Pingar servidor de sala';

  @override
  String get contacts_chatTraceRoute => 'Ruta de trazado';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Rastrear ruta a $name';
  }

  @override
  String get contacts_clipboardEmpty => 'El portapapeles está vacío.';

  @override
  String get contacts_invalidAdvertFormat => 'Datos de contacto no válidos';

  @override
  String get contacts_contactImported => 'El contacto ha sido importado.';

  @override
  String get contacts_contactImportFailed =>
      'Contacto no se importó correctamente.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name ya está en tus contactos.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Anuncio de Zero Hop';

  @override
  String get contacts_floodAdvert => 'Anuncio de inundación';

  @override
  String get contacts_copyAdvertToClipboard => 'Copiar anuncio al portapapeles';

  @override
  String get contacts_addContactFromClipboard =>
      'Agregar contacto desde el portapapeles';

  @override
  String get contacts_ShareContactZeroHop => 'Compartir contacto por anuncio';

  @override
  String get contacts_shareByAdvertFailed =>
      'La radio no pudo compartir este contacto. Primero tiene que oír su anuncio.';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Envió contacto por anuncio.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'No se pudo enviar el contacto.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Copiar anuncio al Portapapeles ha fallado.';

  @override
  String get contacts_addContact => 'Añadir contacto';

  @override
  String get notification_activityTitle => 'Actividad de MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mensajes',
      one: 'mensaje',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mensajes de canal',
      one: 'mensaje de canal',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nuevos nodos',
      one: 'nuevo nodo',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Nuevo $contactType descubierto';
  }

  @override
  String get notification_receivedNewMessage => 'Nuevo mensaje recibido';

  @override
  String get settings_gpxExportRepeaters =>
      'Exportar repetidores / servidor de sala a GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exporta repetidores o roomserver con una ubicación a un archivo GPX.';

  @override
  String get settings_gpxExportContacts => 'Exportar compañeros a GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exporta compañeros con una ubicación a archivo GPX.';

  @override
  String get settings_gpxExportAll => 'Exportar todos los contactos a GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exporta todos los contactos con una ubicación a un archivo GPX.';

  @override
  String get settings_gpxExportSuccess => 'Archivo GPX exportado con éxito.';

  @override
  String get settings_gpxExportNoContacts => 'No hay contactos para exportar.';

  @override
  String get settings_gpxExportNotAvailable =>
      'No compatible con tu dispositivo/SO';

  @override
  String get settings_gpxExportError => 'Hubo un error al exportar.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Ubicaciones del servidor de repetidor y sala';

  @override
  String get settings_gpxExportChat => 'Ubicaciones de compañero';

  @override
  String get settings_gpxExportAllContacts =>
      'Todas las ubicaciones de contactos';

  @override
  String get settings_gpxExportShareText =>
      'Datos del mapa exportados desde MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax exportación de datos de mapa GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Repetidores cercanos';

  @override
  String get channelLoad_title => 'Carga del canal en esta radio';

  @override
  String get channelLoad_measuring => 'Midiendo, unos 2 minutos...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% ocupado · $errors% errores';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'Acerca de esta lista';

  @override
  String get nearbyHelp_intro =>
      'Los repetidores que tu radio oye directamente, y cuáles de ellos pueden oírte. Tus mensajes entran en la red mesh por uno de ellos.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Pide a cada repetidor al alcance que responda. Los que responden pueden oírte ahora mismo. Un repetidor responde como mucho 4 veces cada 2 minutos.';

  @override
  String get nearbyHelp_listHead => 'La lista';

  @override
  String get nearbyHelp_answered => 'Respondió al último Discover: te oye.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Respondió a un Discover anterior, no al último.';

  @override
  String get nearbyHelp_heardOnly =>
      'Solo oído: tu radio lo oye, pero no ha respondido.';

  @override
  String get nearbyHelp_shared =>
      'Oído por un código corto que comparten varios contactos. El nombre en cursiva es el más cercano de ellos. Toca la fila para verlos todos.';

  @override
  String get nearbyHelp_location => 'Se conoce su ubicación.';

  @override
  String get nearbyHelp_regions =>
      'Las regiones que repite, consultadas tras un Discover que inicias tú.';

  @override
  String get nearbyHelp_up =>
      'Subida: lo bien que te oyó. SNR en dB, cuanto más alto, mejor.';

  @override
  String get nearbyHelp_down =>
      'Bajada: lo bien que lo oyes tú. SNR en dB, cuanto más alto, mejor.';

  @override
  String get nearbyHelp_tap => 'Toca un repetidor para iniciar sesión en él.';

  @override
  String get channelLoad_helpTitle => 'Carga del canal';

  @override
  String get channelLoad_helpBusy =>
      'Ocupado es la parte del tiempo en que esta radio oye el canal en uso.';

  @override
  String get channelLoad_helpTick =>
      'La barra muestra los últimos 5 minutos. La marca que la cruza muestra la última hora.';

  @override
  String get channelLoad_helpLimit =>
      'Las radios de una red mesh no se turnan, así que los paquetes empiezan a chocar mucho antes de que el canal esté lleno. Por encima del 25% la red se ralentiza. Por encima del 40% se pierden muchos mensajes.';

  @override
  String get channelLoad_helpErrors =>
      'Los errores son paquetes que esta radio oyó pero no pudo leer, sobre todo por colisiones o señales débiles.';

  @override
  String get channelLoad_helpHere =>
      'Todo esto es lo que ve tu propia radio, donde está ahora. La ubicación importa: muévela y cambian la lista y la carga. Un repetidor en una colina oye más de la red y puede estar mucho más ocupado.';

  @override
  String get snrIndicator_lastSeen => 'Visto por última vez';

  @override
  String get contactsSettings_title => 'Configuración de contactos';

  @override
  String get contactsSettings_autoAddTitle => 'Detección automática';

  @override
  String get contactsSettings_otherTitle =>
      'Otras configuraciones relacionadas con el contacto';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Agregar usuarios automáticamente';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Permitir que el compañero agregue automáticamente a los usuarios descubiertos.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Agregar repetidores automáticamente';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Permitir que el compañero agregue automáticamente los repetidores descubiertos.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Agregar automáticamente servidores de sala';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Permitir que el compañero agregue automáticamente los servidores de salas descubiertos.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Agregar sensores automáticamente';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Permitir que el compañero agregue automáticamente los sensores descubiertos.';

  @override
  String get contactsSettings_overwriteOldestTitle =>
      'Sobreescribir el más antiguo';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Cuando la lista de contactos esté llena, se reemplazará el contacto no favorito más antiguo.';

  @override
  String get discoveredContacts_Title => 'Contactos descubiertos';

  @override
  String get discoveredContacts_noMatching =>
      'No se encontraron contactos coincidentes';

  @override
  String get listFilter_searchHint => 'Buscar...';

  @override
  String get discoveredContacts_searchHint => 'Buscar contactos descubiertos';

  @override
  String get discoveredContacts_contactAdded => 'Contacto agregado';

  @override
  String get discoveredContacts_addContact => 'Agregar contacto';

  @override
  String get discoveredContacts_deleteContact => 'Eliminar contacto';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Eliminar contactos descubiertos';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      '¿Está seguro de que desea eliminar todos los contactos descubiertos!';

  @override
  String get chat_sendCooldown =>
      'Por favor, espere un momento antes de reenviar.';

  @override
  String get chat_notConnected =>
      'No hay conexión con una radio. Mensaje no enviado.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Salta a los mensajes más antiguos sin leer';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Cuando abras una conversación con mensajes sin leer, desplázate hacia el primer mensaje sin leer en lugar del más reciente.';

  @override
  String get appSettings_languageHu => 'Húngaro';

  @override
  String get appSettings_languageJa => 'Japonés';

  @override
  String get appSettings_languageKo => 'Coreano';

  @override
  String get radioStats_screenTitle => 'Estadísticas de radio';

  @override
  String get radioStats_notConnected =>
      'Conéctese a un dispositivo para visualizar estadísticas de radio.';

  @override
  String get radioStats_firmwareTooOld =>
      'Las estadísticas de radio requieren un firmware compatible v8 o posterior.';

  @override
  String get radioStats_waiting => 'Esperando datos…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Nivel de ruido: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Último RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Último SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Tiempo de emisión en Texas (total): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Tiempo de transmisión de RX (total): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Nivel de ruido (dBm) en muestras recientes.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Nivel de ruido: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Obteniendo estadísticas de la radio…';

  @override
  String get radioStats_settingsTile => 'Estadísticas de radio';

  @override
  String get radioStats_settingsSubtitle =>
      'Nivel de ruido, RSSI, SNR y tiempo de transmisión';

  @override
  String get translation_title => 'Traducción';

  @override
  String get translation_enableTitle => 'Habilitar la traducción';

  @override
  String get translation_enableSubtitle =>
      'Traducir los mensajes entrantes y permitir la traducción previa al envío.';

  @override
  String get translation_composerTitle => 'Traducir antes de enviar';

  @override
  String get translation_composerSubtitle =>
      'Controla el estado predeterminado del icono de traducción del compositor.';

  @override
  String get translation_targetLanguage => 'Idioma de destino';

  @override
  String get translation_useAppLanguage =>
      'Utilizar el idioma de la aplicación';

  @override
  String get translation_downloadedModelLabel => 'Modelo descargado';

  @override
  String get translation_presetModelLabel =>
      'Modelo predefinido de Hugging Face';

  @override
  String get translation_manualUrlLabel => 'URL del modelo manual';

  @override
  String get translation_downloadModel => 'Descargar el modelo';

  @override
  String get translation_downloading => 'Descargando...';

  @override
  String get translation_working => 'Trabajando...';

  @override
  String get translation_stop => '¡Detente!';

  @override
  String get translation_mergingChunks =>
      'Combinando los fragmentos descargados en el archivo final...';

  @override
  String get translation_downloadedModels => 'Modelos descargados';

  @override
  String get translation_deleteModel => 'Eliminar modelo';

  @override
  String get translation_modelDownloaded => 'Modelo de traducción descargado.';

  @override
  String get translation_downloadStopped => 'La descarga se ha detenido.';

  @override
  String translation_downloadFailed(String error) {
    return 'No se pudo descargar: $error';
  }

  @override
  String get translation_enterUrlFirst =>
      'Primero, introduzca la URL del modelo.';

  @override
  String get scanner_linuxPairingShowPin => 'Mostrar código PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Ocultar PIN';

  @override
  String get scanner_linuxPairingPinTitle =>
      'PIN para emparejar dispositivos Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Introduzca el código PIN para $deviceName (deje en blanco si no hay ninguno).';
  }

  @override
  String get translation_messageTranslation => 'Traducción del mensaje';

  @override
  String get translation_translateBeforeSending => 'Traducir antes de enviar';

  @override
  String get translation_composerEnabledHint =>
      'Los mensajes serán traducidos antes de ser enviados.';

  @override
  String get translation_composerDisabledHint =>
      'Envía mensajes utilizando el lenguaje escrito original.';

  @override
  String translation_translateTo(String language) {
    return 'Traducir a $language';
  }

  @override
  String get translation_translationOptions => 'Opciones de traducción';

  @override
  String get translation_systemLanguage => 'Idioma del sistema';

  @override
  String get routing_title => 'Enrutamiento';

  @override
  String routing_route(String route) {
    return 'Ruta guardada: $route';
  }

  @override
  String get routing_noRoute =>
      'ninguna aún — el próximo mensaje irá por inundación y aprenderá una';

  @override
  String get routing_noRoutePathfinder => 'ninguna aún';

  @override
  String get routing_auto => 'Automático';

  @override
  String get routing_autoSubtitle =>
      'Usa la ruta guardada en la radio. Recomendado.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder activado: prueba primero las rutas aprendidas';

  @override
  String get routing_flood => 'Siempre por inundación';

  @override
  String get routing_floodSubtitle => 'Cada mensaje llega a toda la red mesh';

  @override
  String get routing_custom => 'Ruta personalizada';

  @override
  String get routing_customSubtitle => 'Elige tú los repetidores';

  @override
  String get routing_forget => 'Restablecer ruta';

  @override
  String get routing_forgetDone =>
      'Ruta restablecida. El próximo mensaje irá por inundación y aprenderá una nueva.';

  @override
  String get routing_forgetDonePathfinder => 'Ruta restablecida.';

  @override
  String get routing_pathfinder => 'Lo que sabe Pathfinder';

  @override
  String get routing_pathfinderSubtitle =>
      'Repetidores que te oyen a ti y a ese contacto, y rutas aprendidas de ida y vuelta';

  @override
  String get path_direct => 'Directo — sin repetidores';

  @override
  String get path_directSubtitle =>
      'Solo si el contacto oye directamente esta radio';

  @override
  String get chat_kindFlood => 'inundación';

  @override
  String get chat_kindDirect => 'directo';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saltos',
      one: 'salto',
    );
    return 'ruta ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'En cola';

  @override
  String get chat_channelNoSign => 'Enviado · sin señal de quién lo recibió';

  @override
  String chat_sentByItsClock(String time) {
    return 'enviado $time según el reloj del remitente';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'La radio de $name envía códigos de repetidor cortos (1 byte). Pathfinder no puede aprender rutas hacia este contacto hasta que su radio use códigos de 2 bytes.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Enviando · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Reintentando · $kind · intento $attempt de $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Recibido · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Recibido en el intento $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Recibido tarde · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Recibido · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'intentos',
      one: 'intento',
    );
    return 'Falló tras $attempts $_temp0 · toca para reenviar';
  }

  @override
  String get chat_statusFailedShort => 'Falló · toca para reenviar';

  @override
  String get chat_resending => 'Reenviando';

  @override
  String get pathfinderHelp_title => 'Qué hace Pathfinder';

  @override
  String get pathfinderHelp_what =>
      'Tu radio recuerda una ruta hacia cada contacto. Cuando un mensaje por esa ruta falla, MeshTrax lo envía por inundación a toda la red mesh. Pathfinder escucha todo lo que oye la radio: anuncios de repetidores, conversaciones en los canales, mensajes de otras personas. Con todo eso construye un mapa de qué repetidores se oyen entre sí, cuáles te oyen a ti y cuáles oyen a cada uno de tus contactos.';

  @override
  String get pathfinderHelp_how =>
      'Cuando envías un mensaje, Pathfinder prueba primero su mejor ruta, luego la siguiente mejor, y solo usa la inundación como último recurso. Un icono de ruta ámbar marca un mensaje que salió por una ruta de Pathfinder.';

  @override
  String get pathfinderHelp_learning =>
      'Necesita tiempo. Un mapa recién creado no sabe nada, así que al principio tus mensajes usan la inundación hasta que aprende una ruta. Tras unas horas escuchando en un mismo lugar empieza a ofrecer rutas, y cada entrega o fallo le enseña algo más. El primer día no esperes mucho de él, y cada vez que te muevas a un sitio nuevo volverá a rendir menos.';

  @override
  String get pathfinderHelp_discover =>
      'Cuando no está seguro de qué repetidores te oyen aquí, Pathfinder envía un breve Discover (como mucho uno cada 10 minutos, y solo después de un envío fallido) y, si tu radio tiene GPS, guarda en este teléfono qué repetidores te oyeron en cada zona de unos 500 m, nunca tu ubicación exacta.';

  @override
  String get pathfinderHelp_off =>
      'Si desactivas Pathfinder, la radio enruta exactamente como lo hacía antes.';

  @override
  String get pathfinderHelp_dontShowAgain => 'No volver a mostrar';

  @override
  String get pathfinderHelp_ok => 'De acuerdo';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Aprende rutas de todo lo que oye la radio y prueba primero las mejores cuando envías un mensaje directo. Un icono de ruta ámbar marca un mensaje enviado por una ruta de Pathfinder.';

  @override
  String get map_routeAndTrace => 'Ruta y rastreo';

  @override
  String get map_pathfinderTrace => 'Rastreo de ida y vuelta';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Ida por la mejor ruta de Pathfinder, vuelta por su mejor ruta de regreso';

  @override
  String get map_routeBackMirrored =>
      'Aún no se conoce una ruta de regreso — vuelve por el mismo camino';

  @override
  String get map_traceHelpTitle => 'Botones de rastreo de ruta';

  @override
  String get map_traceHelpCustom => 'Escribe o elige tú los repetidores.';

  @override
  String get map_traceHelpRun =>
      'Envía un rastreo por los repetidores que tocaste, solo de ida.';

  @override
  String get map_traceHelpThereAndBack => 'Ida y vuelta';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Envía el rastreo de ida y luego de vuelta por los mismos repetidores en orden inverso.';

  @override
  String get map_traceHelpPathfinder =>
      'Pathfinder elige la mejor ruta que pasa por los dos últimos repetidores que tocaste, y la mejor ruta de regreso a ti. El resultado enseña a Pathfinder qué enlaces funcionan de verdad. Hay que tocar dos repetidores.';

  @override
  String get map_traceHelpRemoveLast => 'Quita el último repetidor de la ruta.';

  @override
  String get map_traceHelpCancel =>
      'Deja de construir el rastreo. Se muestra antes de tocar ningún repetidor.';

  @override
  String get chat_resendingByRoute => 'Reenviando por la ruta establecida';

  @override
  String get room_mute => 'Silenciar sala';

  @override
  String get room_unmute => 'Dejar de silenciar sala';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'miembro';

  @override
  String get room_roleReadOnly => 'solo lectura';

  @override
  String room_clockOff(int minutes) {
    return 'El reloj de la sala difiere unos $minutes min — las horas de los mensajes pueden ser erróneas';
  }

  @override
  String get room_fixClock => 'Ajustar reloj';

  @override
  String get room_clockSyncSent => 'Sincronización de reloj enviada a la sala';

  @override
  String get room_readOnlyNotice =>
      'Solo lectura: la sala no aceptó tu contraseña, tus mensajes no llegarán a los demás miembros.';

  @override
  String get room_postAnnouncement => 'Publicar anuncio';

  @override
  String get room_postAnnouncementSubtitle =>
      'Enviar un mensaje de la propia sala a todos los miembros';

  @override
  String get room_announcementSent => 'Anuncio publicado';

  @override
  String get room_announcementFailed => 'No se pudo publicar el anuncio';

  @override
  String get room_users => 'Usuarios de la sala';

  @override
  String get room_usersSubtitle => 'Ver admins y asignar roles';

  @override
  String get room_usersAdminsNote =>
      'La sala solo lista sus admins. Los miembros con la contraseña de la sala no aparecen.';

  @override
  String get room_usersLoadFailed => 'No se pudo cargar la lista de admins';

  @override
  String get room_setUserRole => 'Asignar rol';

  @override
  String get room_removeAccess => 'Quitar acceso';

  @override
  String get room_removeOnlyUnknown =>
      'Este usuario no está en tus contactos, solo se puede quitar, no cambiar.';

  @override
  String get room_roleUpdated => 'Rol actualizado';

  @override
  String get room_roleUpdateFailed => 'No se pudo cambiar el rol';

  @override
  String get room_postsStored => 'Mensajes guardados';

  @override
  String get room_postsDelivered => 'Mensajes entregados';

  @override
  String get room_reloadPosts => 'Recargar mensajes recientes';

  @override
  String get room_reloadPostsExplain =>
      'Pide a la sala reenviar sus mensajes recientes (guarda hasta 32). Se te pedirá la contraseña de la sala. Los mensajes que ya tienes se conservan.';

  @override
  String get room_reloadFailed => 'No se pudo restablecer la sala en la radio';

  @override
  String get companionCli_title => 'Línea de comandos';

  @override
  String get companionCli_settingsSubtitle =>
      'Escribe comandos de texto para esta radio';

  @override
  String get companionCli_rebooting => 'Reiniciando la radio…';

  @override
  String get companionCli_cancelled => 'Cancelado';

  @override
  String get companionCli_poweringOff => 'Apagando la radio…';

  @override
  String get companionCli_noReply =>
      'La radio no responde. Inténtalo de nuevo.';

  @override
  String get companionCli_powerOffTitle => '¿Apagar la radio?';

  @override
  String get companionCli_powerOffBody =>
      'Seguirá apagada hasta que pulses su botón o la enchufes.';

  @override
  String get companionCli_powerOff => 'Apagar';

  @override
  String get companionCli_quickBoard => 'Placa';

  @override
  String get companionCli_quickWifiStatus => 'Estado WiFi';

  @override
  String get companionCli_quickWifiAddress => 'Dirección WiFi';

  @override
  String get companionCli_helpBoard =>
      'Muestra el fabricante y el modelo de la placa.';

  @override
  String get companionCli_helpReboot => 'Reinicia la radio.';

  @override
  String get companionCli_helpPowerOff => 'Apaga la radio.';

  @override
  String get companionCli_helpSetPin =>
      'Define el PIN de emparejamiento Bluetooth. Se aplica tras reiniciar.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Define las horas que se suman a UTC para el reloj de la pantalla de la radio (-12 a +14).';

  @override
  String get companionCli_helpSetTx =>
      'Define la potencia de transmisión en dBm. Se aplica al momento.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Define el umbral de interferencia en dB. 0 desactiva la detección de interferencias.';

  @override
  String get companionCli_helpSetCad =>
      'Escucha si hay otras radios antes de transmitir (detección de actividad en el canal).';

  @override
  String get companionCli_helpSetRxGain =>
      'Ganancia de recepción aumentada, en radios SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bytes por repetidor en una ruta: 0 = 1 byte, 1 = 2 bytes, 2 = 3 bytes.';

  @override
  String get companionCli_helpWifiStatus =>
      'Indica si la radio está conectada a la red WiFi.';

  @override
  String get companionCli_helpWifiIp =>
      'Muestra la dirección de la radio en la red WiFi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Define el nombre de la red WiFi. Se aplica tras reiniciar.';

  @override
  String get companionCli_helpWifiPwd =>
      'Define la contraseña WiFi. Se aplica tras reiniciar.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Activa (1) o desactiva (0) el WiFi. Se aplica tras reiniciar.';

  @override
  String get companionCli_helpWifiClear =>
      'Olvida la red WiFi. Se aplica tras reiniciar.';

  @override
  String get companionCli_remoteNoReply =>
      'Sin respuesta. La otra radio necesita firmware 1.18 o posterior y debe permitirte usar su línea de comandos.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Enviado. Una radio no responde a un reinicio ni a un apagado.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name intentó usar la línea de comandos de tu radio: «$command». No se permitió.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Intentó usar la línea de comandos de tu radio: «$command». No se permitió.';
  }

  @override
  String get contact_remoteCli => 'Permitir línea de comandos remota';

  @override
  String get contact_remoteCliSubtitle =>
      'Permite a este contacto ejecutar comandos en tu radio';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return '¿Dejar que $name controle tu radio?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name podrá cambiar los ajustes de tu radio, leer tu contraseña WiFi, renombrar tu radio y reiniciarla o apagarla. Permítelo solo a alguien de total confianza.';
  }

  @override
  String get contact_remoteCliAllow => 'Permitir';

  @override
  String get connection_secondApp =>
      'Otra app está conectada a esta radio. Los mensajes y ajustes pueden mezclarse. Cierra la otra app.';

  @override
  String get wifi_title => 'WiFi';

  @override
  String get wifi_settingsSubtitle => 'Red, contraseña y conexión';

  @override
  String get wifi_use => 'Usar WiFi';

  @override
  String get wifi_networkName => 'Nombre de la red';

  @override
  String get wifi_password => 'Contraseña';

  @override
  String get wifi_passwordUnchanged => 'Sin cambios';

  @override
  String get wifi_showPassword => 'Mostrar contraseña';

  @override
  String get wifi_nameMissing => 'Introduce el nombre de la red';

  @override
  String get wifi_nameTooLong =>
      'El nombre de la red es demasiado largo (32 bytes como máximo)';

  @override
  String get wifi_passwordTooLong =>
      'La contraseña es demasiado larga (63 bytes como máximo)';

  @override
  String get wifi_savedRestart =>
      'Guardado. Los cambios de WiFi se aplican cuando la radio se reinicia.';

  @override
  String get wifi_forget => 'Olvidar red';

  @override
  String get wifi_forgetConfirm =>
      '¿Olvidar esta red WiFi? La radio dejará de usar WiFi cuando se reinicie.';

  @override
  String wifi_notAccepted(String reply) {
    return 'La radio no lo aceptó: $reply';
  }

  @override
  String get wifi_noReply => 'La radio no responde. Inténtalo de nuevo.';

  @override
  String get wifi_restartTitle => '¿Reiniciar la radio?';

  @override
  String get wifi_later => 'Más tarde';

  @override
  String get wifi_loadFailed =>
      'No se pudieron leer los ajustes WiFi de la radio.';

  @override
  String wifi_connectedTo(String address) {
    return 'Conectado · $address';
  }

  @override
  String get wifi_notConnected => 'Sin conexión WiFi';

  @override
  String wifi_portNote(int port) {
    return 'Las apps de la misma red pueden conectarse por el puerto $port';
  }

  @override
  String get wifi_connectOverWifi => 'Conectar por WiFi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'MeshTrax se desconectará de esta radio y abrirá la pantalla TCP con $address, puerto $port ya rellenados. Toca Conectar allí.';
  }

  @override
  String get wifi_noteRestart =>
      'Los cambios se aplican cuando la radio se reinicia.';

  @override
  String get wifi_noteSecurity =>
      'Cualquiera en tu red WiFi puede conectarse a la radio por el puerto 5000. No hay contraseña para eso.';

  @override
  String get wifi_noteBattery =>
      'El WiFi mantiene despierta la radio, así que la batería se agota antes.';

  @override
  String get wifi_noteWrongPassword =>
      'Si la contraseña es incorrecta, la radio lo reintenta cada pocos segundos. El Bluetooth sigue funcionando.';

  @override
  String get room_selfDemoteWarning =>
      'Estás cambiando tu propio acceso. Si pierdes tu rol de admin, solo la consola de la sala puede devolvértelo.';

  @override
  String get scanner_offlineMaps => 'Mapas sin conexión';

  @override
  String get appSettings_offlineMaps => 'Mapas sin conexión';

  @override
  String get appSettings_offlineMapsNone => 'Ninguno descargado';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regiones',
      one: '1 región',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zonas de cartas náuticas',
      one: '1 zona de cartas náuticas',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actualizaciones disponibles',
      one: '1 actualización disponible',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Descargar solo con Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Las descargas esperan al Wi‑Fi';

  @override
  String get offlineMaps_title => 'Mapas sin conexión';

  @override
  String get offlineMaps_tabMaps => 'Mapas';

  @override
  String get offlineMaps_tabCharts => 'Cartas náuticas';

  @override
  String get offlineMaps_chartsNotice => 'No apto para navegar · ¿Por qué?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Sugerencia · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Zonas de cartas por costa';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zonas',
      one: '1 zona',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return 'Descargadas: $count';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return 'Seleccionadas: $count';
  }

  @override
  String get offlineMaps_selectAll => 'Seleccionar todo';

  @override
  String get offlineMaps_clearSelection => 'Borrar';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'También en $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Aún no disponible';

  @override
  String get offlineMaps_chartsHint =>
      'Las cartas náuticas de NOAA se eligen por costa, en la pestaña Cartas náuticas.';

  @override
  String offlineMaps_chartsName(String area) {
    return 'Cartas náuticas NOAA de $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zonas',
      one: '1 zona',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Descargados';

  @override
  String get offlineMaps_refresh => 'Buscar mapas nuevos';

  @override
  String get offlineMaps_loading => 'Cargando mapas disponibles…';

  @override
  String get offlineMaps_serverError =>
      'No se puede contactar con el servidor de mapas';

  @override
  String get offlineMaps_unavailable => 'Aún no hay mapas disponibles';

  @override
  String get offlineMaps_unavailableHint => 'Vuelve a mirar más tarde.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Aún no hay cartas náuticas de NOAA disponibles';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Mostrando la lista del $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Actualiza MeshTrax para obtener los mapas más recientes.';

  @override
  String get offlineMaps_world => 'Mundo';

  @override
  String get offlineMaps_suggested => 'Sugerencias';

  @override
  String get offlineMaps_regions => 'Regiones';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regiones de $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count dentro';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size de mapas sin conexión en este dispositivo';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size de mapas sin conexión en la tarjeta SD';
  }

  @override
  String get offlineMaps_storeOn => 'Guardar los mapas en';

  @override
  String get offlineMaps_storeOnCard => 'Tarjeta SD';

  @override
  String get offlineMaps_storeOnPhone => 'Este teléfono';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size libres';
  }

  @override
  String get offlineMaps_cardNotIn => 'No está en el teléfono';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Moviendo los mapas a la tarjeta SD: $done de $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Moviendo los mapas a este teléfono: $done de $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Los mapas están copiados. Cierra MeshTrax y vuelve a abrirlo para terminar de moverlos.';

  @override
  String get offlineMaps_moveWaiting =>
      'Los mapas están copiados. Para terminar de moverlos, deja que terminen las descargas de mapas o cancélalas, y luego cierra MeshTrax y vuelve a abrirlo.';

  @override
  String get offlineMaps_moveReopen =>
      'Cierra MeshTrax y vuelve a abrirlo para guardar los mapas en este teléfono.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'No hay espacio para mover los mapas: se necesitan $needed, hay $free libres.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'No hay espacio para descargar: se necesitan $needed, hay $free libres.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'Se detuvo el traslado de los mapas: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'La tarjeta SD con tus mapas no está en el teléfono. Vuelve a ponerla y abre MeshTrax de nuevo, o guarda los mapas en este teléfono.';

  @override
  String get offlineMaps_cardTakenOut =>
      'Se sacó la tarjeta SD con tus mapas. Vuelve a ponerla y luego cierra MeshTrax y vuelve a abrirlo.';

  @override
  String get offlineMaps_cardBack =>
      'La tarjeta SD ha vuelto. Cierra MeshTrax y vuelve a abrirlo para usar sus mapas.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Las descargas esperan: la tarjeta SD con tus mapas no está puesta.';

  @override
  String offlineMaps_updates(int count) {
    return 'Actualizaciones ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Actualizar todo ($size)';
  }

  @override
  String get offlineMaps_downloading => 'Descargando';

  @override
  String get offlineMaps_update => 'Actualizar';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Descargado el $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Actualización disponible';

  @override
  String get offlineMaps_otherFiles => 'Otros archivos de mapa';

  @override
  String get offlineMaps_emptyTitle => 'Aún no hay mapas sin conexión';

  @override
  String get offlineMaps_emptyBody =>
      'Descarga una región para usar el mapa sin conexión.';

  @override
  String get offlineMaps_findMaps => 'Buscar mapas';

  @override
  String offlineMaps_deleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Esto libera $size. Puedes volver a descargarlo más tarde.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Esto libera $size. No está en el catálogo de mapas, así que no se puede volver a descargar.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return 'Eliminado: $name';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String get offlineMaps_kindMap => 'Mapa';

  @override
  String get offlineMaps_kindMapDetail =>
      'Calles, senderos y lugares de OpenStreetMap';

  @override
  String get offlineMaps_kindContours => 'Curvas de nivel';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Líneas de altitud, también usadas para la línea de visión';

  @override
  String get offlineMaps_kindUsgs => 'Mapa topográfico USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Senderos, arroyos, reservas';

  @override
  String get offlineMaps_kindTerrain => 'Sombreado del relieve';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Colinas y montañas, sombreadas bajo el mapa';

  @override
  String get offlineMaps_kindCharts => 'Cartas náuticas NOAA';

  @override
  String get offlineMaps_usOnly => 'Solo Estados Unidos';

  @override
  String offlineMaps_download(String size) {
    return 'Descargar ($size)';
  }

  @override
  String get offlineMaps_downloadTotal => 'Descargar';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Descarga grande ($size). Usa Wi‑Fi y mantén el dispositivo cargando.';
  }

  @override
  String get offlineMaps_waiting => 'Esperando…';

  @override
  String get offlineMaps_checking => 'Comprobando la descarga…';

  @override
  String get offlineMaps_retrying => 'Reintentando…';

  @override
  String offlineMaps_failed(String error) {
    return 'Error en la descarga: $error';
  }

  @override
  String get offlineMaps_pause => 'Pausar';

  @override
  String get offlineMaps_resume => 'Reanudar';

  @override
  String get offlineMaps_deleteRegion => 'Eliminar región';

  @override
  String get offlineMaps_notInCatalogue => 'No disponible para esta región';

  @override
  String get offlineMaps_notificationRunning => 'Descargando';

  @override
  String get offlineMaps_notificationPaused => 'Descarga en pausa';

  @override
  String get offlineMaps_notificationFailed => 'Error en la descarga';

  @override
  String get map_notForNavigation => 'No apto para navegar';

  @override
  String get map_chartsNoticeIntro =>
      'MeshTrax dibuja estas cartas a partir de los datos de NOAA para ayudarte a ver el agua alrededor de tus radios y planificar. No son cartas oficiales. No navegues con ellas.';

  @override
  String get map_chartsNoticeWhy => 'Por qué:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Se quedan desactualizadas. NOAA corrige sus cartas constantemente; una carta descargada se queda igual hasta que la actualizas en Mapas sin conexión.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Omiten cosas. Muchos símbolos, sectores de luz y notas no se dibujan, y algunas etiquetas no aparecen hasta que acercas el zoom.';

  @override
  String get map_chartsNoticePositions =>
      'Las posiciones pueden ser erróneas o antiguas. El GPS puede desviarse 10 m (30 ft) o más, y un nodo solo está donde informó por última vez.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'MeshTrax no es un plóter de cartas certificado.';

  @override
  String get map_chartsNoticeUse =>
      'Para navegar, usa cartas oficiales y actualizadas de NOAA (en papel, o ENC de NOAA en un plóter certificado) con los últimos Avisos a los Navegantes.';

  @override
  String get map_downloadForDetail =>
      'Descarga una región para ver más detalle';

  @override
  String get map_noCharts => 'No hay cartas aquí';

  @override
  String get map_myLocation => 'Mi ubicación';

  @override
  String get map_zoomIn => 'Acercar';

  @override
  String get map_zoomOut => 'Alejar';

  @override
  String get gps_on => 'GPS activado';

  @override
  String get gps_off => 'GPS desactivado';

  @override
  String get gps_noPosition =>
      'Aún no hay posición. Al aire libre, la primera puede tardar unos minutos.';

  @override
  String get gps_position => 'Posición';

  @override
  String get gps_altitude => 'Altitud';

  @override
  String get gps_turnOnTitle => '¿Activar el GPS?';

  @override
  String get gps_turnOnBody =>
      'El GPS de la radio está desactivado. La posición puede tardar unos minutos.';

  @override
  String get gps_turnOn => 'Activar';

  @override
  String get gps_notNow => 'Ahora no';

  @override
  String get map_zoomInForCharts => 'Acerca el zoom para ver tus cartas';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Descargar $region · $size';
  }

  @override
  String get mapLayers_title => 'Capas del mapa';

  @override
  String get mapLayers_mapType => 'Tipo de mapa';

  @override
  String get mapLayers_standard => 'Estándar';

  @override
  String get mapLayers_usgs => 'Topográfico USGS';

  @override
  String get mapLayers_charts => 'Cartas náuticas';

  @override
  String get mapLayers_notDownloaded => 'No descargado';

  @override
  String get mapLayers_details => 'Detalles del mapa';

  @override
  String get mapLayers_contours => 'Curvas de nivel';

  @override
  String get mapLayers_hillShading => 'Sombreado del relieve';

  @override
  String get mapLayers_places => 'Lugares';

  @override
  String get mapLayers_parks => 'Parques';

  @override
  String get mapLayers_dark => 'Mapa oscuro';

  @override
  String get mapLayers_downloadedAreas => 'Zonas descargadas';

  @override
  String get mapLayers_nodes => 'Nodos';

  @override
  String get mapLayers_pins => 'Marcadores';

  @override
  String get mapLayers_guessed => 'Ubicaciones estimadas';

  @override
  String get mapLayers_moreFilters => 'Más filtros';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Visto por última vez, prefijo de clave, solapamientos';

  @override
  String get map_legend => 'Leyenda';

  @override
  String get scanner_map => 'Mapa';

  @override
  String get structured_openMap => 'Abrir mapa';

  @override
  String get structured_addToCalendar => 'Añadir al calendario';

  @override
  String get structured_details => 'Detalles';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Evento';

  @override
  String get structured_notice => 'Aviso';

  @override
  String get structured_repeaterStatus => 'Estado de repetidores';

  @override
  String get repeaterStatus_stateCritical => 'crítico';

  @override
  String get repeaterStatus_stateVeryLow => 'muy bajo';

  @override
  String get repeaterStatus_stateLow => 'bajo';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'esperando su anuncio';

  @override
  String get repeaterStatus_unreachable => 'inaccesible';

  @override
  String get repeaterStatus_noReading => 'sin lectura';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'repetición activada';

  @override
  String get repeaterStatus_repeatOff => 'repetición desactivada';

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
    return 'hace $time';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'próxima consulta en $time';
  }

  @override
  String repeaterStatus_missed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count consultas perdidas',
      one: '$count consulta perdida',
    );
    return '$_temp0';
  }

  @override
  String repeaterStatus_was(String state) {
    return 'era $state';
  }

  @override
  String repeaterStatus_lastStage(String state) {
    return 'último nivel $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'para $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'lectura $value descartada';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Solo simulación';

  @override
  String get structured_allDay => 'Todo el día';

  @override
  String get structured_calendarFailed => 'No se pudo abrir el calendario';

  @override
  String get structured_today => 'Hoy';

  @override
  String get structured_tomorrow => 'Mañana';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'En $count días',
      one: 'En 1 día',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Pasado';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Día $day de $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count días',
      one: '1 día',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Fecha de fin';

  @override
  String get dialog_eventSameDay => 'El mismo día';

  @override
  String get structured_map => 'Mapa';

  @override
  String get structured_navigate => 'Cómo llegar';

  @override
  String get route_otherApp => 'Abrir en otra app';

  @override
  String get navigate_otherApp => 'Otra app';

  @override
  String get navigate_showDownload => 'Ver descarga';

  @override
  String get navigate_pickStart => 'Elegir inicio';

  @override
  String navigate_routingMissing(String region) {
    return 'Las rutas sin conexión de $region no están en este teléfono.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'La descarga ocupa $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Todavía no hay rutas sin conexión para esta zona.';

  @override
  String get navigate_noPosition =>
      'Sin posición GPS. Elige un inicio en el mapa o usa otra app.';

  @override
  String get structured_channel => 'Canal';

  @override
  String get structured_contact => 'Contacto';

  @override
  String get structured_room => 'Sala';

  @override
  String get structured_repeater => 'Repetidor';

  @override
  String get structured_sensor => 'Sensor';

  @override
  String get structured_joinChannel => 'Unirse al canal';

  @override
  String get structured_addContact => 'Añadir contacto';

  @override
  String get structured_addRoom => 'Añadir sala';

  @override
  String get structured_addRepeater => 'Añadir repetidor';

  @override
  String get structured_addSensor => 'Añadir sensor';

  @override
  String get structured_open => 'Abrir chat';

  @override
  String get structured_added => 'Añadido';

  @override
  String get tray_add => 'Añadir';

  @override
  String get tray_myLocation => 'Mi ubicación';

  @override
  String get tray_pointOnMap => 'Punto en el mapa';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Evento';

  @override
  String get tray_notice => 'Aviso';

  @override
  String get tray_noRadioPosition =>
      'Tu radio aún no tiene posición. Elige una en el mapa.';

  @override
  String get location_sendPositionOnly => 'Solo la posición';

  @override
  String get location_sendWithMotion => 'Posición, rumbo, velocidad y altitud';

  @override
  String get location_time => 'Fecha y hora';

  @override
  String get location_timeNow => 'Ahora';

  @override
  String get location_motionNotKnown =>
      'El rumbo y la velocidad aún no se conocen';

  @override
  String get add_title => 'Nuevo canal o contacto';

  @override
  String get add_or => 'O';

  @override
  String get add_hashtagRow => 'Unirse a un canal con hashtag';

  @override
  String get add_hashtagRowHelp => 'Escribe su nombre después del #';

  @override
  String get add_keyRow => 'Introducir un nombre y una clave';

  @override
  String get add_keyRowHelp =>
      'La clave secreta de un canal, o la clave pública de un contacto';

  @override
  String get add_name => 'Nombre';

  @override
  String get add_key => 'Clave';

  @override
  String get add_keyInvalid =>
      'La clave de un canal tiene 32 caracteres; la de un contacto, 64.';

  @override
  String get add_typePerson => 'Persona';

  @override
  String get add_box => 'Pega o escribe';

  @override
  String get add_boxHint =>
      'Un enlace meshcore://, <key:type:name>, un #hashtag o una clave';

  @override
  String get add_paste => 'Pegar';

  @override
  String get add_clipboardEmpty => 'No hay nada que pegar.';

  @override
  String get add_unreadableTitle => 'Aún no hay nada que añadir';

  @override
  String get add_unreadable =>
      'Para un contacto: un enlace meshcore://, <key:type:name>, una tarjeta de contacto o una clave de 64 caracteres. Para un canal: un enlace meshcore://, un #hashtag, o una clave secreta de 32 caracteres con su nombre.';

  @override
  String get add_contactName => 'Nombre (opcional)';

  @override
  String get add_scanInstructions =>
      'Escanea el código QR de un contacto o de un canal';

  @override
  String get add_scanUnreadable =>
      'Ese código QR no es un contacto ni un canal.';

  @override
  String get copy_link => 'Copiar enlace';

  @override
  String get copy_asText => 'Copiar como texto';

  @override
  String get share_asText => 'Como texto';

  @override
  String get dialog_insert => 'Insertar';

  @override
  String get dialog_eventTitle => 'Título';

  @override
  String get dialog_eventDate => 'Fecha';

  @override
  String get dialog_eventStart => 'Inicio';

  @override
  String get dialog_eventEnd => 'Fin';

  @override
  String get dialog_eventNoEnd => 'Sin hora de fin';

  @override
  String get dialog_eventPlace => 'Lugar (opcional)';

  @override
  String get dialog_pickOnMap => 'Elegir en el mapa';

  @override
  String get dialog_sosTitle => 'Enviar SOS';

  @override
  String get dialog_sosText => '¿Qué ha pasado?';

  @override
  String get sos_alsoPublic => 'Enviar también a Public';

  @override
  String get sos_alsoPublicHint =>
      'Cualquiera al alcance puede leerlo con tu posición. Se envía una vez.';

  @override
  String get sos_askingRadio => 'Pidiendo a la radio su posición…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Posición de la radio de las $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Sin posición nueva. Última conocida: $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Última posición conocida, antigüedad desconocida.';

  @override
  String get sos_positionTyped =>
      'Tu propia posición: cada repetición la envía.';

  @override
  String get sos_repeats =>
      'Se repite cada 2 min con tu posición hasta que lo canceles; cada 5 min tras un «Recibido».';

  @override
  String get sos_publicOnce => 'En Public se envía una vez.';

  @override
  String get sos_traxOnly => 'Modo TRAX: solo lo oyen las radios TRAX.';

  @override
  String sos_replacesOther(String chat) {
    return 'Esto cancela tu SOS en $chat.';
  }

  @override
  String get sos_active => 'Tu SOS está activo';

  @override
  String sos_lastSent(String time) {
    return 'Último envío $time';
  }

  @override
  String get sos_waitingForRadio => 'Esperando a la radio para enviarlo';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Recibido ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Aún nadie dijo «Recibido»';

  @override
  String get sos_cancel => 'Cancelar SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Todos en $chat recibirán «SOS cancelled».';
  }

  @override
  String get sos_keep => 'Mantener SOS';

  @override
  String get sos_cancelPending =>
      'SOS cancelado. Se envía cuando la radio se conecte.';

  @override
  String sos_stopped(String time) {
    return 'El SOS se detuvo al cerrarse MeshTrax. Último envío $time.';
  }

  @override
  String get sos_sendAgain => 'Enviar de nuevo';

  @override
  String get sos_gotIt => 'Recibido';

  @override
  String sos_updated(String time) {
    return 'Actualizado $time';
  }

  @override
  String sos_cancelledAt(String time) {
    return 'Cancelado $time';
  }

  @override
  String sos_sentAt(String time) {
    return 'Enviado $time';
  }

  @override
  String sos_activeLastSent(String time) {
    return 'Tu SOS está activo · último envío $time';
  }

  @override
  String get sos_activeWaiting => 'Tu SOS está activo · esperando a la radio';

  @override
  String get sos_stoppedSendAgain => 'Tu SOS se detuvo · Enviar de nuevo';

  @override
  String get sos_cancelledWaiting => 'SOS cancelado · esperando a la radio';

  @override
  String get sos_dndStepsSamsung =>
      'Ajustes se abre en «No molestar». Toca «Notificaciones de aplicaciones», luego «Añadir aplicaciones», elige MeshTrax y activa solo «Alertas SOS».';

  @override
  String get sos_dndStepsOther =>
      'Ajustes se abre en «Alertas SOS»: activa «Anular No molestar». Si tu teléfono no tiene ese interruptor ahí, abre «No molestar», busca las aplicaciones que pueden interrumpir, añade MeshTrax y activa «Alertas SOS».';

  @override
  String get notification_sosChannel => 'Alertas SOS';

  @override
  String get notification_sosChannelDescription =>
      'Un SOS enviado a ti o a un chat en el que estás';

  @override
  String notification_sosFrom(String name) {
    return 'SOS de $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS cancelado por $name';
  }

  @override
  String get notification_mySosChannel => 'Tu SOS';

  @override
  String get notification_mySosChannelDescription =>
      'Tu propio SOS, mientras está activo';

  @override
  String get appSettings_sosAlerts => 'Alertas SOS';

  @override
  String get appSettings_sosAlways =>
      'Un SOS siempre avisa, incluso en un chat silenciado o con las notificaciones de mensajes desactivadas.';

  @override
  String get appSettings_sosThroughDnd =>
      'Suena aunque esté activado No molestar.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'No molestar lo silencia. Toca para dejarlo pasar.';

  @override
  String get appSettings_sosBlocked =>
      'El teléfono tiene las alertas SOS desactivadas. Toca para activarlas.';

  @override
  String get appSettings_sosApple =>
      'Los modos de concentración y el modo silencio aún pueden silenciarlo en este dispositivo.';

  @override
  String get appSettings_sosOff =>
      'Las notificaciones están desactivadas, así que las alertas SOS también.';

  @override
  String get dialog_noticeTitle => 'Aviso';

  @override
  String get dialog_noticeText => '¿Qué debería saber todo el mundo?';

  @override
  String get dialog_labelTitle => 'Punto en el mapa';

  @override
  String get dialog_note => 'Nota (opcional)';

  @override
  String get paste_convertLocation =>
      'Parece un enlace de mapas. ¿Convertirlo en una Ubicación?';

  @override
  String get paste_convertEvent =>
      'Parece un evento de calendario compartido. ¿Convertirlo en un Evento?';

  @override
  String get paste_convert => 'Convertir';

  @override
  String get paste_resolveFailed => 'No se pudo resolver el enlace';

  @override
  String get paste_shortLinkNoPosition =>
      'Este enlace corto no contiene ninguna posición. Ábrelo en tu app de mapas y copia las coordenadas.';

  @override
  String get pinned_dismiss => 'Descartar';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return '¿Unirse al canal $name?';
  }

  @override
  String link_addContactBody(String name) {
    return '¿Añadir a $name a tus contactos?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Ya estás en $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Te uniste a $name';
  }

  @override
  String get map_pickPositionHint => 'Toca el mapa para elegir una posición';

  @override
  String get map_legendMesh => 'Red mesh';

  @override
  String get chartLegend_title => 'Símbolos de las cartas náuticas';

  @override
  String get chartLegend_sectionBuoys => 'Boyas y balizas';

  @override
  String get chartLegend_sectionLights => 'Luces';

  @override
  String get chartLegend_sectionHazards => 'Peligros';

  @override
  String get chartLegend_sectionTides => 'Mareas y corrientes';

  @override
  String get chartLegend_sectionDepths => 'Profundidades y fondo';

  @override
  String get chartLegend_sectionAreas => 'Zonas, vías y líneas';

  @override
  String get chartLegend_sectionLandmarks => 'Puntos notables';

  @override
  String get chartLegend_sectionAbbreviations => 'Abreviaturas';

  @override
  String get chartLegend_chartNo1 => 'Todos los símbolos: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Boya cilíndrica verde';

  @override
  String get chartLegend_portBuoyHint =>
      'Déjala a tu izquierda al entrar desde el mar';

  @override
  String get chartLegend_starboardBuoy => 'Boya cónica roja';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Déjala a tu derecha al entrar: rojo a la derecha al volver';

  @override
  String get chartLegend_junctionBuoy => 'Boya con franjas';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Bifurcación de canal: tómala por el color de su franja superior';

  @override
  String get chartLegend_safeWaterBuoy => 'Franjas rojas y blancas';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Aguas navegables alrededor, a menudo en la entrada de un canal';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Franjas negras y rojas';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Un peligro pequeño con aguas navegables alrededor: mantente alejado';

  @override
  String get chartLegend_specialBuoy => 'Boya amarilla';

  @override
  String get chartLegend_specialBuoyHint =>
      'Uso especial, no sirve para orientarse: fondeadero, cable, investigación';

  @override
  String get chartLegend_cardinalBuoy => 'Negra y amarilla';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Marca cardinal: pasa por el lado que indica su nombre (rara en EE. UU.)';

  @override
  String get chartLegend_mooringBuoy => 'Boya de amarre';

  @override
  String get chartLegend_portBeacon => 'Baliza cuadrada verde';

  @override
  String get chartLegend_portBeaconHint =>
      'Como una boya verde: déjala a tu izquierda al entrar';

  @override
  String get chartLegend_starboardBeacon => 'Baliza triangular roja';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Como una boya roja: déjala a tu derecha al entrar';

  @override
  String get chartLegend_otherBeacon => 'Baliza en rombo';

  @override
  String get chartLegend_otherBeaconHint =>
      'Información o aviso, no un lado del canal';

  @override
  String get chartLegend_beaconTower => 'Torre de luz o estructura de baliza';

  @override
  String get chartLegend_topmark => 'Marca de tope';

  @override
  String get chartLegend_topmarkHint =>
      'La forma en lo alto de una marca completa su significado';

  @override
  String get chartLegend_light => 'Luz';

  @override
  String get chartLegend_lightHint =>
      'El destello magenta marca una luz; su etiqueta indica cómo destella';

  @override
  String get chartLegend_lightExample => 'Destellos verdes, cada 4 segundos';

  @override
  String get chartLegend_lightExampleHint =>
      'Etiqueta de una luz: ritmo, color y luego período';

  @override
  String get chartLegend_lightFixed => 'Fija';

  @override
  String get chartLegend_lightFixedHint => 'Una luz continua';

  @override
  String get chartLegend_lightFlashing => 'De destellos';

  @override
  String get chartLegend_lightFlashingHint =>
      'Destellos cortos, oscuridad más larga entre ellos';

  @override
  String get chartLegend_lightGroup => 'Grupos de destellos';

  @override
  String get chartLegend_lightGroupHint =>
      'Destellos en grupos, aquí de 2, y luego oscuridad';

  @override
  String get chartLegend_lightComposite => 'Grupos compuestos';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 destellos, luego 1: marca una bifurcación de canal';

  @override
  String get chartLegend_lightQuick => 'Centelleante';

  @override
  String get chartLegend_lightQuickHint =>
      'Alrededor de un destello por segundo';

  @override
  String get chartLegend_lightIsophase => 'Isofase';

  @override
  String get chartLegend_lightIsophaseHint => 'Luz y oscuridad iguales';

  @override
  String get chartLegend_lightOcculting => 'De ocultaciones';

  @override
  String get chartLegend_lightOccultingHint =>
      'Encendida más tiempo que apagada';

  @override
  String get chartLegend_lightMorse => 'Código Morse A';

  @override
  String get chartLegend_lightMorseHint => 'Corto, largo: aguas navegables';

  @override
  String get chartLegend_lightAlternating => 'Alternativa';

  @override
  String get chartLegend_lightAlternatingHint => 'Cambia de color';

  @override
  String get chartLegend_lightColours => 'Blanca, roja, verde, amarilla';

  @override
  String get chartLegend_lightPeriod => 'Período';

  @override
  String get chartLegend_lightPeriodHint => 'Segundos de un ciclo completo';

  @override
  String get chartLegend_rock => 'Roca sumergida';

  @override
  String get chartLegend_rockHint =>
      'Siempre cubierta, pero puede estar a poca profundidad';

  @override
  String get chartLegend_rockAwash => 'Roca a flor de agua';

  @override
  String get chartLegend_rockAwashHint => 'Cerca de la superficie en bajamar';

  @override
  String get chartLegend_rockCovers => 'Roca que cubre y descubre';

  @override
  String get chartLegend_rockCoversHint =>
      'Se ve en bajamar, cubierta en pleamar';

  @override
  String get chartLegend_wreckDangerous => 'Naufragio peligroso';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Lo bastante somero para chocar con él';

  @override
  String get chartLegend_wreck => 'Naufragio';

  @override
  String get chartLegend_wreckHint =>
      'Lo bastante profundo para barcos en superficie; no fondees';

  @override
  String get chartLegend_wreckShowing => 'Naufragio que vela';

  @override
  String get chartLegend_wreckShowingHint => 'Una parte asoma sobre el agua';

  @override
  String get chartLegend_obstruction => 'Obstrucción';

  @override
  String get chartLegend_obstructionHint =>
      'Algo en el fondo; su profundidad si se conoce';

  @override
  String get chartLegend_foulGround => 'Fondo sucio';

  @override
  String get chartLegend_foulGroundHint =>
      'Se puede pasar por encima, pero no fondees ni arrastres';

  @override
  String get chartLegend_hazardArea => 'Límite de una zona peligrosa';

  @override
  String get chartLegend_hazardAreaHint =>
      'Rocas, naufragios u obstrucciones en su interior';

  @override
  String get chartLegend_pile => 'Pilote o poste';

  @override
  String get chartLegend_floodStream => 'Corriente de flujo';

  @override
  String get chartLegend_floodStreamHint => 'Corriente de marea mientras sube';

  @override
  String get chartLegend_ebbStream => 'Corriente de reflujo';

  @override
  String get chartLegend_ebbStreamHint => 'Corriente de marea mientras baja';

  @override
  String get chartLegend_current => 'Corriente';

  @override
  String get chartLegend_currentHint =>
      'Fluye en el mismo sentido sea cual sea la marea';

  @override
  String get chartLegend_rips => 'Escarceos o remolinos';

  @override
  String get chartLegend_ripsHint => 'Agua agitada y arremolinada';

  @override
  String get chartLegend_breakers => 'Rompientes';

  @override
  String get chartLegend_breakersHint => 'Olas que rompen sobre bajos';

  @override
  String get chartLegend_sounding => 'Sonda';

  @override
  String get chartLegend_soundingHint => 'Profundidad en una bajamar media';

  @override
  String get chartLegend_depthContour => 'Isóbata';

  @override
  String get chartLegend_depthContourHint =>
      'Su etiqueta indica la profundidad';

  @override
  String get chartLegend_drying => 'Descubre en bajamar';

  @override
  String get chartLegend_dredged => 'Canal dragado';

  @override
  String get chartLegend_dredgedHint => 'Se mantiene a la profundidad indicada';

  @override
  String get chartLegend_swept => 'Zona rastreada';

  @override
  String get chartLegend_sweptHint =>
      'Comprobada libre hasta la profundidad indicada';

  @override
  String get chartLegend_unsurveyed => 'Sin sondar';

  @override
  String get chartLegend_unsurveyedHint => 'Sin profundidades medidas';

  @override
  String get chartLegend_weed => 'Algas o kelp';

  @override
  String get chartLegend_restricted => 'Zona restringida';

  @override
  String get chartLegend_restrictedHint =>
      'Acceso limitado; las marcas apuntan hacia dentro';

  @override
  String get chartLegend_regulatedLimit => 'Límite de una zona reglamentada';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Fondeadero, zona de cables, zona de tiro y más: mira su etiqueta';

  @override
  String get chartLegend_greyLimit =>
      'Zona de vertidos, caladero o acuicultura';

  @override
  String get chartLegend_anchorage => 'Fondeadero';

  @override
  String get chartLegend_anchorBerth => 'Puesto de fondeo';

  @override
  String get chartLegend_noAnchoring => 'Prohibido fondear';

  @override
  String get chartLegend_caution => 'Zona de advertencia';

  @override
  String get chartLegend_cautionHint => 'Extrema la precaución aquí';

  @override
  String get chartLegend_trafficLane => 'Vía de circulación';

  @override
  String get chartLegend_trafficLaneHint =>
      'Buques grandes, sentido único: crúzala en ángulo recto';

  @override
  String get chartLegend_separationZone => 'Zona de separación';

  @override
  String get chartLegend_separationZoneHint =>
      'Entre vías de circulación: no entres';

  @override
  String get chartLegend_precautionary => 'Zona de precaución';

  @override
  String get chartLegend_precautionaryHint =>
      'Los buques convergen: precaución';

  @override
  String get chartLegend_fairway => 'Canal navegable';

  @override
  String get chartLegend_fairwayHint => 'Un canal principal';

  @override
  String get chartLegend_track => 'Derrota recomendada';

  @override
  String get chartLegend_ferry => 'Ruta de ferri';

  @override
  String get chartLegend_leadingLine => 'Enfilación';

  @override
  String get chartLegend_leadingLineHint =>
      'Alinea sus dos marcas para seguir en el canal';

  @override
  String get chartLegend_cable => 'Cable submarino';

  @override
  String get chartLegend_cableHint => 'No fondees';

  @override
  String get chartLegend_pipeline => 'Tubería submarina';

  @override
  String get chartLegend_pipelineHint => 'No fondees';

  @override
  String get chartLegend_overhead => 'Cable aéreo';

  @override
  String get chartLegend_overheadHint => 'Su altura libre se indica con VC';

  @override
  String get chartLegend_tower => 'Torre';

  @override
  String get chartLegend_windTurbine => 'Aerogenerador';

  @override
  String get chartLegend_chimney => 'Chimenea';

  @override
  String get chartLegend_mast => 'Mástil o antena';

  @override
  String get chartLegend_church => 'Iglesia o campanario';

  @override
  String get chartLegend_flagstaff => 'Asta de bandera';

  @override
  String get chartLegend_dome => 'Cúpula';

  @override
  String get chartLegend_landmark => 'Otro punto notable';

  @override
  String get chartLegend_abbrAnch => 'Fondeadero';

  @override
  String get chartLegend_abbrWk => 'Naufragio';

  @override
  String get chartLegend_abbrBr => 'Rompientes';

  @override
  String get chartLegend_abbrWd => 'Algas';

  @override
  String get chartLegend_abbrVar => 'Declinación magnética';

  @override
  String get chartLegend_abbrVc => 'Altura libre bajo un puente o cable';

  @override
  String get chartLegend_abbrTr => 'Torre';

  @override
  String get chartLegend_abbrCh => 'Iglesia';

  @override
  String get chartLegend_abbrChy => 'Chimenea';

  @override
  String get chartLegend_abbrFs => 'Asta de bandera';

  @override
  String get chartLegend_abbrTk => 'Depósito';

  @override
  String get chartLegend_abbrRBn => 'Radiofaro';

  @override
  String get chartLegend_abbrCg => 'Estación de guardacostas';

  @override
  String get chartLegend_abbrRacon => 'Baliza radar: aparece en el radar';

  @override
  String get chartLegend_abbrFog =>
      'Señal de niebla: bocina, campana, gong, silbato o sirena';

  @override
  String get chartLegend_abbrVAis => 'Ayuda virtual: solo aparece en AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return 'De $from a $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Más de $depth';
  }

  @override
  String get parkLegend_title => 'Símbolos de parques y senderos';

  @override
  String get parkLegend_campsite => 'Zona de acampada';

  @override
  String get parkLegend_picnicSite => 'Zona de pícnic';

  @override
  String get parkLegend_shelter => 'Refugio';

  @override
  String get parkLegend_toilets => 'Aseos';

  @override
  String get parkLegend_drinkingWater => 'Agua potable';

  @override
  String get parkLegend_parking => 'Aparcamiento';

  @override
  String get parkLegend_viewpoint => 'Mirador';

  @override
  String get parkLegend_attraction => 'Atracción turística';

  @override
  String get parkLegend_gate => 'Puerta';

  @override
  String get parkLegend_telephone => 'Teléfono';

  @override
  String get parkLegend_information => 'Panel informativo';

  @override
  String get parkLegend_guidepost => 'Poste indicador';

  @override
  String get roadLegend_title => 'Carreteras, senderos y líneas';

  @override
  String get roadLegend_freeway => 'Autopista';

  @override
  String get roadLegend_majorRoad => 'Carretera principal';

  @override
  String get roadLegend_road => 'Carretera';

  @override
  String get roadLegend_track => 'Camino de tierra o pista';

  @override
  String get roadLegend_trail => 'Sendero';

  @override
  String get roadLegend_walkway => 'Vía peatonal o ciclovía';

  @override
  String get roadLegend_interstate => 'Autopista interestatal';

  @override
  String get roadLegend_usRoute => 'Carretera federal de EE. UU.';

  @override
  String get roadLegend_stateRoute => 'Carretera estatal';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Ferrocarril';

  @override
  String get roadLegend_stream => 'Río o arroyo';

  @override
  String get roadLegend_contour => 'Curva de nivel';

  @override
  String get roadLegend_park => 'Límite de parque';

  @override
  String get roadLegend_wilderness => 'Área silvestre o bosque nacional';

  @override
  String get roadLegend_boundary => 'Límite estatal o de condado';

  @override
  String get dialog_noticeExpires => 'Caduca';

  @override
  String get dialog_noticeNoExpiry => 'Nunca';

  @override
  String get dialog_noticeExpiryRequired =>
      'Elige una fecha (obligatoria en una sala)';

  @override
  String get dialog_noticeExpiryTime => 'Hora';

  @override
  String get dialog_noticeEndOfDay => 'Al final del día';

  @override
  String structured_until(String when) {
    return 'Hasta $when';
  }

  @override
  String get structured_expired => 'Caducado';

  @override
  String get structured_announcement => 'Anuncio';

  @override
  String structured_locationOf(String name) {
    return 'Ubicación de $name';
  }

  @override
  String get reaction_searchHint => 'Buscar emojis';

  @override
  String get reaction_noResults => 'No se encontraron emojis';

  @override
  String get share_qrAndLink => 'Compartir código QR y enlace';

  @override
  String get share_roomTitle => 'Compartir sala';

  @override
  String get share_contactTitle => 'Compartir contacto';

  @override
  String get share_roomInstructions =>
      'Escanea para añadir esta sala. Necesitarás su contraseña para iniciar sesión.';

  @override
  String get share_contactInstructions => 'Escanea para añadir este contacto.';

  @override
  String get clearChat_body =>
      'Borra mensajes de este chat solo en este dispositivo. Los mensajes nuevos seguirán llegando aquí.';

  @override
  String get clearChat_olderThanDay => 'De hace más de 1 día';

  @override
  String get clearChat_olderThanWeek => 'De hace más de 1 semana';

  @override
  String get clearChat_olderThanMonth => 'De hace más de 1 mes';

  @override
  String get clearChat_everything => 'Todos los mensajes';

  @override
  String get chats_markAllRead => 'Marcar todo como leído';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Marcar $count chats como leídos?',
      one: '¿Marcar 1 chat como leído?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Marcar como leído';

  @override
  String get chats_nothingUnread => 'No hay mensajes sin leer';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Marcar como leídos los $count chats mostrados?',
      one: '¿Marcar como leído el chat mostrado?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Todos';

  @override
  String get chats_filterUnread => 'Sin leer';

  @override
  String get chats_filterChannels => 'Canales';

  @override
  String get chats_filterPeople => 'Personas';

  @override
  String get chats_filterRooms => 'Salas';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'No hay canales',
      'people': 'No hay chats con personas',
      'rooms': 'No hay salas',
      'other': 'No hay chats',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'No hay canales sin leer',
      'people': 'No hay chats sin leer con personas',
      'rooms': 'No hay salas sin leer',
      'other': 'No hay chats sin leer',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Mostrar todos';

  @override
  String get chats_draft => 'Borrador';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Silenciado';

  @override
  String get chats_pin => 'Fijar';

  @override
  String get chats_unpin => 'Dejar de fijar';

  @override
  String get chats_pinned => 'Fijado';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Puedes fijar hasta $count chats',
      one: 'Puedes fijar 1 chat',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Cambiar icono';

  @override
  String get chatIcon_onlyHere => 'Solo en este teléfono';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Iconos';

  @override
  String get chatIcon_photo => 'Foto';

  @override
  String get chatIcon_moreEmoji => 'Más emojis';

  @override
  String get chatIcon_pickEmoji => 'Elegir un emoji';

  @override
  String get chatIcon_choosePhoto => 'Elegir una foto';

  @override
  String get chatIcon_takePhoto => 'Tomar una foto';

  @override
  String get chatIcon_remove => 'Quitar icono';

  @override
  String get chatIcon_cropTitle => 'Mover y escalar';

  @override
  String get chatIcon_usePhoto => 'Usar foto';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Torre';

  @override
  String get chatIconName_radio => 'Radio';

  @override
  String get chatIconName_test => 'Pruebas';

  @override
  String get chatIconName_signal => 'Señal';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Alerta';

  @override
  String get chatIconName_medical => 'Médico';

  @override
  String get chatIconName_fire => 'Fuego';

  @override
  String get chatIconName_quake => 'Terremoto';

  @override
  String get chatIconName_power => 'Energía';

  @override
  String get chatIconName_weather => 'Tiempo';

  @override
  String get chatIconName_sun => 'Sol';

  @override
  String get chatIconName_snow => 'Nieve';

  @override
  String get chatIconName_mountain => 'Montaña';

  @override
  String get chatIconName_forest => 'Bosque';

  @override
  String get chatIconName_water => 'Agua';

  @override
  String get chatIconName_map => 'Mapa';

  @override
  String get chatIconName_flag => 'Bandera';

  @override
  String get chatIconName_camp => 'Campamento';

  @override
  String get chatIconName_waves => 'Olas';

  @override
  String get chatIconName_sailing => 'Vela';

  @override
  String get chatIconName_anchor => 'Ancla';

  @override
  String get chatIconName_hike => 'Senderismo';

  @override
  String get chatIconName_vehicle => 'Vehículo';

  @override
  String get chatIconName_motorcycle => 'Moto';

  @override
  String get chatIconName_bicycle => 'Bicicleta';

  @override
  String get chatIconName_boat => 'Barco';

  @override
  String get chatIconName_aircraft => 'Avión';

  @override
  String get chatIconName_city => 'Ciudad';

  @override
  String get chatIconName_home => 'Casa';

  @override
  String get chatIconName_group => 'Grupo';

  @override
  String get chatIconName_family => 'Familia';

  @override
  String get chatIconName_heart => 'Corazón';

  @override
  String get chatIconName_star => 'Estrella';

  @override
  String get chatIconName_chat => 'Chat';

  @override
  String get chatIconName_news => 'Noticias';

  @override
  String get chatIconName_event => 'Evento';

  @override
  String get chatIconName_fun => 'Diversión';

  @override
  String get chatIconName_book => 'Libro';

  @override
  String get chatIconName_code => 'Código';

  @override
  String get contact_teleBlockedTitle => 'Bloqueado por tu radio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'La configuración de privacidad de tu radio no lo comparte con nadie, así que $name no lo recibirá. ¿Cambiarla para que lo reciban los contactos que permitas?';
  }

  @override
  String get contact_teleNotNow => 'Ahora no';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Tu radio no lo comparte con nadie ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Tu radio lo comparte con todos ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Puede obtener tu ubicación';

  @override
  String get pathfinder_meshTitle => '¿Otra red mesh?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'La mayoría de los repetidores oídos desde la conexión están en el mapa de Pathfinder «$other», no en «$graph». ¿Cambiar a ese mapa?';
  }

  @override
  String get pathfinder_meshSwitch => 'Cambiar';

  @override
  String get pathfinder_meshKeep => 'Mantener este';

  @override
  String get pathfinder_graphNameTitle => 'Nombre del mapa nuevo';

  @override
  String get pathfinder_graphNameHint => 'Por ejemplo, Washington';

  @override
  String get pathfinder_graphCreate => 'Crear';

  @override
  String get route_pathPaved => 'Asfalto';

  @override
  String get route_pathDirt => 'Tierra';

  @override
  String get route_pathHiking => 'A pie';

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
    return 'Hacia $destination';
  }

  @override
  String get route_clear => 'Borrar itinerario';

  @override
  String get route_finding => 'Buscando un itinerario…';

  @override
  String get route_none => 'No se ha encontrado ningún itinerario';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Termina a $distance de $destination, donde se acaba el asfalto.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Termina a $distance de $destination, donde se acaba el camino.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Termina a $distance de $destination, donde se acaban los senderos.';
  }

  @override
  String get route_directions => 'Indicaciones';

  @override
  String get route_here => 'Itinerario hasta aquí';

  @override
  String route_destinationNow(String destination) {
    return 'Destino actual: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Origen actual: $start';
  }

  @override
  String get route_startNowYou => 'Origen actual: tu posición';

  @override
  String route_from(String start) {
    return 'Desde $start';
  }

  @override
  String get route_fromYou => 'Desde tu posición';

  @override
  String get route_useMyPosition => 'Usar mi posición';

  @override
  String get route_noHeights => 'No hay datos de altitud para esta zona.';

  @override
  String get route_noHeightsHiking =>
      'No hay datos de altitud para esta zona, así que el tiempo no tiene en cuenta las subidas.';

  @override
  String get route_options => 'Opciones de itinerario';

  @override
  String get route_optionsReset => 'Restablecer';

  @override
  String get route_prefer => 'Preferir';

  @override
  String get route_dirtFastest => 'Más rápido';

  @override
  String get route_dirtBalanced => 'Equilibrado';

  @override
  String get route_dirtDirect => 'Más directo';

  @override
  String get route_dirtFastestHelp =>
      'Caminos de tierra solo donde sean más rápidos.';

  @override
  String get route_dirtBalancedHelp =>
      'Un camino de tierra cuando ahorra bastante distancia.';

  @override
  String get route_dirtDirectHelp =>
      'El trayecto más corto, por lentas que sean sus pistas.';

  @override
  String get route_avoid => 'Evitar';

  @override
  String get route_avoidHighways => 'Autopistas';

  @override
  String get route_avoidTolls => 'Peajes';

  @override
  String get route_avoidFerries => 'Ferris';

  @override
  String get route_hardestTrail => 'Dificultad máxima';

  @override
  String get route_trailT1 => 'T1 Senderismo';

  @override
  String get route_trailT2 => 'T2 Senderismo de montaña';

  @override
  String get route_trailT3 => 'T3 Senderismo de montaña exigente';

  @override
  String get route_trailT4 => 'T4 Senderismo alpino';

  @override
  String get route_trailT5 => 'T5 Senderismo alpino exigente';

  @override
  String get route_trailT6 => 'T6 Senderismo alpino difícil';

  @override
  String get route_climbs => 'Subidas';

  @override
  String get route_climbsAvoid => 'Evitar';

  @override
  String get route_climbsSome => 'Algunas';

  @override
  String get route_climbsAny => 'Me da igual';

  @override
  String get route_pace => 'Ritmo';

  @override
  String get route_paceSlow => 'Lento';

  @override
  String get route_paceNormal => 'Medio';

  @override
  String get route_paceFast => 'Rápido';

  @override
  String get place_nrhp => 'Registro Nacional de Lugares Históricos';

  @override
  String get place_textCredit => 'Texto: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Leer en Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Buscar lugares, direcciones o coordenadas';

  @override
  String get search_noPlaces =>
      'Descarga Puntos de interés para buscar lugares. Las coordenadas funcionan sin ello.';

  @override
  String get search_noResults => 'Sin resultados';

  @override
  String search_near(String name) {
    return 'cerca de $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Grados decimales';

  @override
  String get coordFormat_degreesMinutes => 'Grados y minutos';

  @override
  String get coordFormat_dms => 'Grados, minutos y segundos';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Cuadrícula Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Pico';

  @override
  String get poiKind_volcano => 'Volcán';

  @override
  String get poiKind_saddle => 'Collado';

  @override
  String get poiKind_pass => 'Puerto de montaña';

  @override
  String get poiKind_spring => 'Manantial';

  @override
  String get poiKind_hotSpring => 'Fuente termal';

  @override
  String get poiKind_waterfall => 'Cascada';

  @override
  String get poiKind_cave => 'Cueva';

  @override
  String get poiKind_arch => 'Arco natural';

  @override
  String get poiKind_glacier => 'Glaciar';

  @override
  String get poiKind_rock => 'Roca';

  @override
  String get poiKind_cliff => 'Acantilado';

  @override
  String get poiKind_beach => 'Playa';

  @override
  String get poiKind_trailhead => 'Inicio de sendero';

  @override
  String get poiKind_campground => 'Zona de acampada';

  @override
  String get poiKind_picnicSite => 'Zona de pícnic';

  @override
  String get poiKind_hut => 'Refugio de montaña';

  @override
  String get poiKind_shelter => 'Refugio';

  @override
  String get poiKind_drinkingWater => 'Agua potable';

  @override
  String get poiCaveat_spring => 'Puede estar seco o no ser seguro';

  @override
  String get poiCaveat_drinkingWater => 'Puede estar cerrada';

  @override
  String get poiKind_toilets => 'Aseos';

  @override
  String get poiKind_viewpoint => 'Mirador';

  @override
  String get poiKind_attraction => 'Atracción turística';

  @override
  String get poiKind_observatory => 'Observatorio';

  @override
  String get poiKind_zoo => 'Zoológico';

  @override
  String get poiKind_themePark => 'Parque temático';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Mina';

  @override
  String get poiKind_mineShaft => 'Pozo minero';

  @override
  String get poiKind_adit => 'Bocamina';

  @override
  String get poiKind_ghostTown => 'Pueblo fantasma';

  @override
  String get poiKind_ruins => 'Ruinas';

  @override
  String get poiKind_monument => 'Monumento';

  @override
  String get poiKind_memorial => 'Monumento conmemorativo';

  @override
  String get poiKind_fort => 'Fortaleza';

  @override
  String get poiKind_historic => 'Lugar histórico';

  @override
  String get poiKind_rangerStation => 'Puesto de guardabosques';

  @override
  String get poiKind_visitorCenter => 'Centro de visitantes';

  @override
  String get poiKind_hospital => 'Hospital';

  @override
  String get poiKind_police => 'Policía';

  @override
  String get poiKind_fireStation => 'Parque de bomberos';

  @override
  String get poiKind_emergencyPhone => 'Teléfono de emergencia';

  @override
  String get poiKind_fuel => 'Gasolinera';

  @override
  String get poiKind_restArea => 'Área de descanso';

  @override
  String get poiKind_travelCenter => 'Área de servicio';

  @override
  String get poiKind_museum => 'Museo';

  @override
  String get poiKind_city => 'Ciudad';

  @override
  String get poiKind_town => 'Pueblo';

  @override
  String get poiKind_locality => 'Zona';

  @override
  String get poiKind_lake => 'Lago';

  @override
  String get poiKind_river => 'Río';

  @override
  String get poiKind_valley => 'Valle';

  @override
  String get poiKind_range => 'Sierra';

  @override
  String get poiKind_trail => 'Sendero';

  @override
  String get poiKind_dirtRoad => 'Camino de tierra';

  @override
  String get poiKind_road => 'Carretera';

  @override
  String get poiKind_address => 'Dirección';

  @override
  String get poiKind_place => 'Lugar';

  @override
  String get offlineMaps_kindRouting => 'Itinerarios por senderos';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Itinerarios por senderos, caminos de tierra y carreteras asfaltadas';

  @override
  String get offlineMaps_kindPoi => 'Puntos de interés';

  @override
  String get offlineMaps_kindPoiDetail => 'Lugares para buscar, con Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Direcciones';

  @override
  String get offlineMaps_kindAddressesDetail =>
      'Direcciones postales para buscar';

  @override
  String get offlineMaps_useDrive => 'Usar una unidad';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Mapas de la unidad $name, del $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Volver a internet';

  @override
  String get offlineMaps_keepOpen =>
      'Instalando desde la unidad. Mantén MeshTrax abierto.';

  @override
  String get offlineMaps_driveRemoved =>
      'Se quitó la unidad. Se muestran de nuevo los mapas de internet.';

  @override
  String get offlineMaps_readingDrive => 'Leyendo la unidad…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Ahí no hay mapas de MeshTrax. Elige la carpeta MeshTrax-maps de la unidad.';

  @override
  String offlineMaps_driveError(String error) {
    return 'No se pudo leer la unidad: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle =>
      '¿Dejar de instalar desde la unidad?';

  @override
  String get offlineMaps_stopDriveBody =>
      'Lo que ya está instalado se queda en este dispositivo.';

  @override
  String get offlineMaps_stopDrive => 'Detener';

  @override
  String get offlineMaps_keepInstalling => 'Seguir instalando';

  @override
  String offlineMaps_install(String size) {
    return 'Instalar $size';
  }

  @override
  String get offlineMaps_installTotal => 'Instalar';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Este dispositivo tiene datos de itinerarios más recientes que la unidad.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Los datos de itinerarios de la unidad no cubren todas las regiones de este dispositivo.';

  @override
  String get offlineMaps_kindWaterRouting => 'Itinerarios por agua';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Itinerarios sobre el agua';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Itinerarios sobre el agua. Su carta náutica también se descarga.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Itinerarios sobre el agua. Su carta náutica también se actualiza.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Reconstruyéndose para las nuevas cartas náuticas';

  @override
  String get map_search => 'Buscar';

  @override
  String get map_fullScreen => 'Pantalla completa';

  @override
  String get map_leaveFullScreen => 'Salir de pantalla completa';

  @override
  String get map_fullScreenHintBack =>
      'Para salir de pantalla completa, pulsa Atrás o toca el mismo botón.';

  @override
  String get map_fullScreenHintTap =>
      'Para salir de pantalla completa, toca el mismo botón.';

  @override
  String get map_fullScreenHintKey =>
      'Para salir de pantalla completa, pulsa Esc o haz clic en el mismo botón.';

  @override
  String get route_fromHere => 'Itinerario desde aquí';

  @override
  String get route_startSet =>
      'Origen del itinerario fijado. Ahora elige adónde ir.';

  @override
  String get route_noStart =>
      'No hay posición de origen. Mantén pulsado el mapa y elige Itinerario desde aquí.';

  @override
  String get route_noData =>
      'Descarga Itinerarios por senderos de esta región en Mapas sin conexión.';

  @override
  String get route_pin => 'Marcador colocado';

  @override
  String get water_yourBoat => 'Tu barco';

  @override
  String get water_yourBoatIntro =>
      'Todos los itinerarios por agua los respetan. Cámbialos más tarde en Opciones de itinerario.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'calado $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return 'a $distance de tierra';
  }

  @override
  String water_boatMast(String height) {
    return 'mástil de $height';
  }

  @override
  String get water_classRestricted => 'Zona restringida';

  @override
  String get water_classCaution => 'Zona de advertencia';

  @override
  String get water_classMilitary => 'Zona militar';

  @override
  String get water_classAnchorage => 'Fondeadero';

  @override
  String get water_classDumping => 'Zona de vertidos';

  @override
  String get water_classTrafficLane => 'Vía de circulación';

  @override
  String get water_classSeparation => 'Zona de separación';

  @override
  String get water_classPrecautionary => 'Zona de precaución';

  @override
  String get water_classInshoreTraffic => 'Zona de navegación costera';

  @override
  String get water_classMarineFarm => 'Granja acuícola';

  @override
  String get water_classBridge => 'Puente';

  @override
  String get water_classCable => 'Cable aéreo';

  @override
  String get water_classPipe => 'Tubería aérea';

  @override
  String get water_classConveyor => 'Cinta transportadora';

  @override
  String get water_classGate => 'Compuerta';

  @override
  String get water_movedLand =>
      'ese punto está en tierra o fuera de las cartas';

  @override
  String get water_movedShallow => 'ahí hay muy poca profundidad';

  @override
  String get water_movedHazard =>
      'está cerca de un peligro a muy poca profundidad para el barco';

  @override
  String get water_movedNoEntry => 'ahí está prohibida la entrada';

  @override
  String get water_movedMast => 'ahí hay algo más bajo que el mástil';

  @override
  String water_startMoved(String distance, String why) {
    return 'Empieza a $distance del punto elegido: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Termina a $distance del punto elegido: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Termina a $distance de $destination: $band según la carta. Pasan calados de hasta $draft.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Termina a $distance de $destination: $band según la carta, demasiado poco profundo para pasar.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Termina a $distance de $destination: el mástil no pasa bajo $objects.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Termina a $distance de $destination: las cartas no muestran agua que los una.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Termina a $distance de $destination: demasiado largo para un solo itinerario. Planéalo por partes.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Profundidad mínima: $depth según la carta';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Altura libre mínima $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Altura libre mínima $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Menos de $depth de profundidad';
  }

  @override
  String get water_poorSurvey => 'Poco sondado';

  @override
  String get water_needsOpening => 'debe abrirse';

  @override
  String get water_magneticModelOld =>
      'Rumbos de un modelo magnético válido hasta 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'A menos de $distance de tierra';
  }

  @override
  String get water_onTheWay => 'Por el camino';

  @override
  String water_stretch(String length, String from) {
    return '$length, a $from del inicio';
  }

  @override
  String get water_speed => 'Velocidad';

  @override
  String get water_draft => 'Calado';

  @override
  String get water_underKeel => 'Margen bajo la quilla';

  @override
  String get water_preferDepth => 'Profundidad preferida';

  @override
  String get water_none => 'Ninguna';

  @override
  String get water_mastHeight => 'Altura del mástil';

  @override
  String get water_offLand => 'Distancia a tierra';

  @override
  String get water_avoidLanes => 'Vías de circulación';

  @override
  String get water_avoidSecurity => 'Zonas de seguridad';

  @override
  String get water_avoidOpening => 'Puentes móviles';

  @override
  String get water_notForNavigation => 'No apto para navegar';

  @override
  String get water_noData =>
      'Descarga Itinerarios por agua de esta zona de cartas en Mapas sin conexión.';

  @override
  String water_routingMissing(String area) {
    return 'Los itinerarios por agua de $area no están en este teléfono.';
  }

  @override
  String get route_onLand => 'Itinerario por tierra';

  @override
  String get route_onWater => 'Itinerario por agua';

  @override
  String get water_noTiles => 'Aquí no hay itinerarios por agua';

  @override
  String get water_mixedBuilds =>
      'Actualiza Itinerarios por agua en Mapas sin conexión: sus zonas son de versiones distintas.';

  @override
  String get water_noWater => 'Aquí no hay agua que el barco pueda usar';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bajo $count vanos sin altura libre indicada en la carta',
      one: 'Bajo 1 vano sin altura libre indicada en la carta',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Formato de coordenadas';

  @override
  String get map_copyPosition => 'Copiar posición';

  @override
  String get sheet_copyKey => 'Copiar clave';

  @override
  String get poiKind_park => 'Parque';

  @override
  String get poiKind_protectedArea => 'Área protegida';

  @override
  String get common_more => 'Más';

  @override
  String get common_less => 'Menos';

  @override
  String get locationSharing_noPosition =>
      'Tu radio aún no tiene ubicación, así que nadie puede verla';

  @override
  String get locationSharing_adverts => 'Ubicación en los anuncios';

  @override
  String get dialog_positionHint => 'Pega coordenadas o un enlace de mapas';

  @override
  String get dialog_positionUnreadable => 'No se puede leer una posición aquí';

  @override
  String get locationSharing_share => 'Compartir mi ubicación';

  @override
  String get chats_advertise => 'Anunciar';

  @override
  String get tray_drawing => 'Dibujo';

  @override
  String get drawing_tabDraw => 'Dibujar';

  @override
  String get drawing_tabPaste => 'Pegar';

  @override
  String get drawing_toolPen => 'Lápiz';

  @override
  String get drawing_toolLine => 'Línea';

  @override
  String get drawing_toolRect => 'Rectángulo';

  @override
  String get drawing_toolCircle => 'Círculo';

  @override
  String get drawing_toolEllipse => 'Elipse';

  @override
  String get drawing_toolArrow => 'Flecha';

  @override
  String get drawing_undo => 'Deshacer';

  @override
  String get drawing_caption => 'Pie de imagen';

  @override
  String get drawing_captionHint => 'Opcional, se muestra debajo del dibujo';

  @override
  String drawing_bytes(int used, int max) {
    return '$used de $max bytes';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puntos',
      one: '1 punto',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll => 'Se conservan todos los puntos que dibujaste.';

  @override
  String drawing_simplified(String percent) {
    return 'Simplificado: las líneas se desvían como mucho un $percent% del tamaño del dibujo.';
  }

  @override
  String get drawing_tooDetailed =>
      'Demasiado detallado para un solo mensaje, incluso simplificado. Deshaz un trazo o usa formas, que ocupan mucho menos.';

  @override
  String get drawing_empty => 'Dibuja con el dedo o elige una forma.';

  @override
  String get drawing_pasteHint =>
      'Pega un archivo SVG o datos de trazado como M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Usar este SVG';

  @override
  String get drawing_pasteNote =>
      'Los colores y rellenos no se envían: llega como líneas, en el color de lápiz de quien lo recibe.';

  @override
  String get drawing_pasteEmpty =>
      'Primero pega código SVG o datos de trazado.';

  @override
  String get drawing_pasteTooBig =>
      'Es demasiado grande o detallado para leerlo. Pega un SVG más pequeño.';

  @override
  String get drawing_pasteUnreadable => 'No es un SVG que la app pueda leer.';

  @override
  String get drawing_pasteNothing =>
      'Ese SVG no tiene nada visible que dibujar.';

  @override
  String get drawing_copySvg => 'Copiar SVG';

  @override
  String get appSettings_drawings => 'Dibujos';

  @override
  String get appSettings_drawingsSubtitle =>
      'Imágenes enviadas como SVG y cómo se ven aquí';

  @override
  String get drawingSettings_show => 'Mostrar dibujos';

  @override
  String get drawingSettings_showSubtitle =>
      'Desactivado, se muestra el código SVG en su lugar';

  @override
  String get drawingSettings_penColor => 'Color del lápiz';

  @override
  String get drawingSettings_colorCode => 'Código de color';

  @override
  String get drawingSettings_lineWidth => 'Grosor de línea';

  @override
  String get drawingSettings_glow => 'Resplandor';

  @override
  String get drawingSettings_scanlines => 'Líneas de barrido';

  @override
  String get drawing_toolRoute => 'Itinerario';

  @override
  String get drawing_toolX => 'Marca en X';

  @override
  String get drawing_routeHint =>
      'Toca para añadir puntos. Toca otra vez el último para terminar.';

  @override
  String get drawing_mapNone => 'Sin mapa';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Dibujar aquí';

  @override
  String get drawing_moveMap => 'Mover el mapa';

  @override
  String get drawing_mapHint =>
      'Mueve el mapa y usa el zoom hasta encontrar el lugar; luego toca Dibujar aquí.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance de ancho';
  }

  @override
  String get drawing_mapNotDownloaded => 'Esta zona no está descargada';

  @override
  String get listFilter_hopsAway => 'Saltos de distancia';

  @override
  String get listFilter_lastHeard => 'Última vez oído';

  @override
  String get listFilter_heardAnyTime => 'Cualquier momento';

  @override
  String get listFilter_heardHour => 'Última hora';

  @override
  String get listFilter_heardTwoDays => 'Últimas 48 horas';

  @override
  String get listFilter_heardWeek => 'Últimos 7 días';

  @override
  String settings_radioFirmware(String version) {
    return 'Firmware de la radio $version';
  }

  @override
  String get settings_locationTapMap =>
      'Toca el mapa para fijar la posición o escribe los números.';

  @override
  String get settings_locationGpsNote =>
      'Con el GPS encendido, la radio sustituye esta posición en cuanto su GPS tiene señal.';

  @override
  String get settings_gpsSleep => 'Reposo del GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Siempre encendido';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se activa cada $count minutos',
      one: 'Se activa cada minuto',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se activa cada $count horas',
      one: 'Se activa cada hora',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Ahorra batería. La posición puede tener esa antigüedad.';

  @override
  String get settings_gpsSleepFailed => 'La radio no cambió el reposo del GPS';

  @override
  String get settings_gpsSleepTrax =>
      'TRAX lo mantiene encendido hasta que salgas';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saltos',
      one: '1 salto',
      zero: 'Directo',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Línea de visión';

  @override
  String get los_reachFromMe => 'Alcance de radio desde mi posición';

  @override
  String get los_lineFromMe => 'Línea de visión desde mi posición';

  @override
  String get los_reachFromHere => 'Alcance de radio desde aquí';

  @override
  String los_reachFrom(String name) {
    return 'Alcance de radio desde $name';
  }

  @override
  String get los_reach => 'Alcance de radio';

  @override
  String get los_clear => 'Despejado';

  @override
  String get los_marginal => 'Al límite';

  @override
  String get los_blocked => 'Bloqueado';

  @override
  String get los_cantTell => 'No se sabe';

  @override
  String get los_checking => 'Comprobando…';

  @override
  String get los_failed => 'No se pudo calcular la línea de visión aquí.';

  @override
  String get los_pickTarget => 'Toca una persona o un lugar en el mapa.';

  @override
  String get los_noPosition =>
      'Aún no se conoce tu posición. Toca el mapa para empezar desde ahí.';

  @override
  String get los_nothingInWay => 'Nada en medio.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'El terreno a $distance de ti queda $height por encima de la línea.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'El terreno a $distance del inicio queda $height por encima de la línea.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'El terreno a $distance de ti llega a $height de la línea.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'El terreno a $distance del inicio llega a $height de la línea.';
  }

  @override
  String get los_higherHelps =>
      'Un punto más alto o una antena más alta ayuda.';

  @override
  String los_noContours(String length) {
    return 'No hay curvas de nivel para $length de esta línea.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'No hay curvas de nivel para $length de esta línea ($regions).';
  }

  @override
  String get los_noContoursArea =>
      'No hay curvas de nivel para parte de esta zona.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'No hay curvas de nivel para parte de esta zona ($regions).';
  }

  @override
  String get los_noHeightData => 'Aún no hay datos de altura para esta zona.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Descargar curvas de nivel de $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Descarga aquí las curvas de nivel antes de salir (requiere internet).';

  @override
  String get los_spotBelowLowest =>
      'Bajo el nivel del mar: altura desconocida.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name está bajo el nivel del mar: altura desconocida.';
  }

  @override
  String get los_youBelowLowest =>
      'Estás bajo el nivel del mar: altura desconocida. Con el GPS encendido, se usa la altitud de la radio.';

  @override
  String get los_noLinesNear =>
      'Sin curvas de nivel cerca de este extremo: altura desconocida.';

  @override
  String get los_from => 'De';

  @override
  String get los_to => 'A';

  @override
  String get los_thisRadio => 'Esta radio';

  @override
  String get los_me => 'Yo';

  @override
  String los_meAgo(String age) {
    return 'Yo, $age';
  }

  @override
  String get los_meByHand => 'Yo, posición fijada a mano';

  @override
  String get los_meNotYetGps => 'Yo, posición aún sin actualizar por GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antena';

  @override
  String get los_handHeld => 'De mano';

  @override
  String get los_vehicle => 'Vehículo';

  @override
  String get los_raised => 'Elevada';

  @override
  String get los_raisedTitle => 'Antena elevada';

  @override
  String get los_raisedLabel => 'Altura sobre el suelo';

  @override
  String get los_terrainOnly => 'Solo terreno, según tus curvas de nivel.';

  @override
  String los_credits(String credits) {
    return 'Alturas: $credits';
  }

  @override
  String get los_aboutTitle => 'Acerca de la línea de visión';

  @override
  String get los_helpBody =>
      'La respuesta sale solo del terreno, leído de las curvas de nivel que descargaste. No sabe nada de árboles, edificios, personas, tendidos eléctricos ni otras antenas, y una cima puede ser hasta una curva de nivel más alta de lo dibujado.\n\n«Despejado» significa que el terreno no se interpone. No garantiza que un mensaje llegue. «Al límite» significa que el terreno se acerca a la línea. «Bloqueado» significa que el terreno se interpone: un mensaje aún puede pasar por encima de una loma baja, pero no cuentes con ello.\n\nPruébalo en el campo con tus propias radios antes de fiarte de ello.';

  @override
  String los_reachShaded(String distance) {
    return 'Sombreado: el terreno no bloquea una radio de mano, hasta $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Parte del terreno no se puede calcular (bajo el nivel del mar), así que no se sombrea.';

  @override
  String get los_reachTapHint =>
      'Toca el mapa o un nombre para ver la línea de visión hasta allí.';

  @override
  String get los_positionGuessed => 'Ubicación estimada';

  @override
  String los_positionGuessedVia(String names) {
    return 'Ubicación estimada (vía $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Ver más lejos ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Nadie con posición a menos de $distance.';
  }

  @override
  String get offlineMaps_losContours =>
      'Curvas de nivel para la línea de visión';

  @override
  String get contacts_deleteComesBack =>
      'Tu radio guarda este tipo de contacto por sí sola, así que volverá la próxima vez que se oiga.';

  @override
  String get tray_contact => 'Contacto';

  @override
  String get shareContact_title => 'Compartir un contacto';

  @override
  String get shareContact_myContact => 'Mi contacto';

  @override
  String get regions_title => 'Regiones';

  @override
  String get regions_settingsSubtitle =>
      'Mantener los mensajes de un canal en una zona';

  @override
  String get regions_intro =>
      'Una región mantiene los mensajes de un canal en los repetidores que cubren una zona. Un repetidor que no conoce la región no pasa el mensaje, así que usa los nombres que usan los repetidores de tu zona.';

  @override
  String get regions_yourRegions => 'Tus regiones';

  @override
  String get regions_empty =>
      'Aún no hay regiones. Añade el nombre que usan los repetidores de tu zona.';

  @override
  String get regions_add => 'Añadir región';

  @override
  String get regions_nameLabel => 'Nombre de la región';

  @override
  String get regions_nameHelp =>
      'Las mayúsculas cuentan: SF y sf son dos regiones distintas.';

  @override
  String get regions_nameBadCharacter =>
      'No se permiten espacios, puntos, comas ni la mayoría de los signos.';

  @override
  String get regions_nameTooLong => 'Demasiado largo: 30 bytes como máximo.';

  @override
  String get regions_nameExists => 'Ya está en tu lista.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La usan $count canales',
      one: 'La usa 1 canal',
      zero: 'Ningún canal la usa',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return '¿Eliminar $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canales usan esta región. Se quedan sin región.',
      one: '1 canal usa esta región. Se queda sin región.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Región predeterminada de la radio';

  @override
  String get regions_radioDefaultHelp =>
      'Guardada en la radio. La usan los canales sin región propia, los mensajes directos y los anuncios, desde cualquier app.';

  @override
  String get regions_none => 'Ninguna';

  @override
  String get regions_radioNoAnswer =>
      'La radio no aceptó el cambio. Inténtalo de nuevo.';

  @override
  String get regions_inQr => 'Región en los códigos QR de canal';

  @override
  String get regions_inQrSubtitle =>
      'Si está activado, el código QR de un canal lleva su región, y al escanear un código se pone la región que lleva.';

  @override
  String get regions_unsupported =>
      'El firmware de esta radio es demasiado antiguo para las regiones.';

  @override
  String get channelRegion_title => 'Región';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Ninguna (predeterminada de la radio: $name)';
  }

  @override
  String get channelRegion_everywhere => 'En todas partes (sin región)';

  @override
  String get channelRegion_help =>
      'Los mensajes de este canal solo pasan por repetidores que conocen su región.';

  @override
  String get channelRegion_manage => 'Gestionar regiones';

  @override
  String channelRegion_qrLine(String name) {
    return 'Región: $name';
  }

  @override
  String get repeaterRegions_subtitle => 'Qué regiones pasa este repetidor';

  @override
  String get repeaterRegions_reading => 'Leyendo las regiones del repetidor…';

  @override
  String get repeaterRegions_tooOld =>
      'El firmware de este repetidor es demasiado antiguo para gestionar sus regiones aquí. Necesita 1.15 o posterior.';

  @override
  String get repeaterRegions_noAnswer =>
      'El repetidor no respondió. Inténtalo de nuevo.';

  @override
  String get repeaterRegions_noRegion => 'Repetir mensajes sin región';

  @override
  String get repeaterRegions_noRegionHelp =>
      'La mayoría envía sin región. Si lo desactivas, este repetidor deja de pasar sus mensajes.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      '¿Dejar de repetir mensajes sin región?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Nadie cercano que no use una región será repetido por este repetidor.';

  @override
  String get repeaterRegions_turnOff => 'Desactivar';

  @override
  String get repeaterRegions_own => 'Región propia del repetidor';

  @override
  String get repeaterRegions_ownHelp =>
      'La usan sus anuncios, y también sus respuestas cuando no sabe en qué región llegó una petición.';

  @override
  String get repeaterRegions_onRepeater => 'Regiones en este repetidor';

  @override
  String get repeaterRegions_empty =>
      'Aún no hay regiones. Un mensaje con región solo se repite aquí cuando se añade su región.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'La lista del repetidor es larga y su respuesta se cortó, así que pueden faltar regiones aquí.';

  @override
  String get repeaterRegions_repeated => 'Se repite';

  @override
  String get repeaterRegions_notRepeated => 'No se repite';

  @override
  String repeaterRegions_removeTitle(String name) {
    return '¿Quitar $name del repetidor?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'El repetidor aún tiene regiones bajo esta. Quítalas primero.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'El repetidor dijo: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'De tus regiones';

  @override
  String get repeaterRegions_alreadyThere => 'Ya está en este repetidor.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Incluir la región $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Solo cerca (sin repetidores)';

  @override
  String get channelRegion_nearby => 'Solo cerca';

  @override
  String get channelRegion_nearbyHelp =>
      'Solo lo oyen las radios al alcance. Se envía una vez, sin reintentos.';

  @override
  String get channelRegion_nearbyTrip =>
      'Otras radios no retransmitirán los informes TRAX de este canal.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regiones: $names y mensajes sin región';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regiones: solo $names, no mensajes sin región';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Sin regiones';

  @override
  String get nearbyRegions_nothing =>
      'No repite nada: ni regiones ni mensajes sin región';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · hace $ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetidores cercanos',
      one: '1 repetidor cercano',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Ningún repetidor cercano la lleva';

  @override
  String get regions_heardNearby => 'Oídas a repetidores cercanos';

  @override
  String regions_nearbySpelling(String name) {
    return 'Los repetidores cercanos la escriben $name';
  }

  @override
  String get regions_useSpelling => 'Usarla';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Una que no conoces (código $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Enviado en $region · sin señal de quién lo recibió. Los repetidores que no conocen $region lo descartan.';
  }

  @override
  String get myLocation_title => 'Mi ubicación';

  @override
  String get myLocation_onlyYou => 'Solo tú';

  @override
  String get myLocation_people => 'Las personas que elegiste pueden preguntar';

  @override
  String get myLocation_everyone =>
      'Todos los guardados en tu radio pueden preguntar';

  @override
  String get myLocation_adverts => 'En tus anuncios';

  @override
  String get myLocation_gpsNoFix => 'GPS activado, aún sin posición';

  @override
  String get myLocation_radioGps => 'GPS de la radio';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Posición de hace $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Aún sin posición.';

  @override
  String get myLocation_offSaves => 'Desactivado, ahorra batería.';

  @override
  String myLocation_lastFix(String time) {
    return 'Última posición a las $time.';
  }

  @override
  String get myLocation_inAdverts => 'En mis anuncios';

  @override
  String get myLocation_advertsHint => 'Cualquiera que oiga tu radio';

  @override
  String get myLocation_advertsInfo =>
      'Tus anuncios llevan tu ubicación a cualquiera que los oiga: la posición GPS o, con el GPS desactivado, la última posición o una ubicación escrita. Solo salen cuando envías uno, o cuando lo hace TRAX.';

  @override
  String get myLocation_peopleWho => 'Personas que pueden preguntar';

  @override
  String get myLocation_nobody => 'Nadie';

  @override
  String myLocation_allSaved(int count) {
    return 'Todos los guardados en tu radio ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Elegir personas en su lugar';

  @override
  String get myLocation_batterySensors => 'Batería y sensores';

  @override
  String get myLocation_peopleHint =>
      'Pueden preguntar a tu radio dónde está, y su batería.';

  @override
  String get myLocation_addSomeone => 'Añadir a alguien';

  @override
  String myLocation_search(int count) {
    return 'Buscar entre $count contactos';
  }

  @override
  String get myLocation_recent => 'Mensajes recientes';

  @override
  String get myLocation_canAsk => 'Puede preguntar';

  @override
  String get myLocation_gpsFix => 'Posición GPS';

  @override
  String get myLocation_fix3d => 'Posición 3D';

  @override
  String get myLocation_fix2d => 'Posición 2D';

  @override
  String get myLocation_fixNow => 'Con posición';

  @override
  String get myLocation_noFixNow => 'Sin posición';

  @override
  String get myLocation_satellitesLabel => 'Satélites en uso';

  @override
  String myLocation_satellites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count satélites',
      one: '1 satélite',
    );
    return '$_temp0';
  }

  @override
  String get myLocation_searchingLabel => 'Buscando posición';

  @override
  String myLocation_searching(String time) {
    return 'Buscando desde hace $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Intervalo del GPS';

  @override
  String myLocation_every(String time) {
    return 'Cada $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Próxima posición';

  @override
  String myLocation_nextFix(String time) {
    return 'Próxima posición en $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Interruptor del GPS';

  @override
  String get myLocation_switchedOff => 'Apagado en la radio';

  @override
  String get myLocation_locateNow => 'Localizar ahora';

  @override
  String get myLocation_locateFailed => 'El GPS no se despertó';

  @override
  String get iconHelp_title => 'Qué significan los iconos';

  @override
  String get iconHelp_tap => 'Toca un icono de la barra para abrirlo.';

  @override
  String get iconHelp_radio => 'Radio';

  @override
  String get iconHelp_battery => 'Batería de la radio';

  @override
  String get iconHelp_batteryText => 'Toca para ver los voltios.';

  @override
  String get iconHelp_signal => 'Señal';

  @override
  String get iconHelp_signalText =>
      'Lo bien que tu radio oye al mejor repetidor cercano. Toca para ver la lista.';

  @override
  String get iconHelp_repeaters => 'Repetidores oídos';

  @override
  String get iconHelp_repeatersText =>
      'Cuántos · el código del mejor · hace cuánto';

  @override
  String get iconHelp_traxOff => 'Modo TRAX desactivado';

  @override
  String get iconHelp_traxOn => 'Modo TRAX activado';

  @override
  String get iconHelp_traxOnText => 'Tu radio está en la frecuencia del grupo.';

  @override
  String get iconHelp_who => 'Mi ubicación: quién puede verla';

  @override
  String get iconHelp_people => 'Personas que elegiste';

  @override
  String get iconHelp_peopleText => 'Pueden preguntar a tu radio dónde está.';

  @override
  String get iconHelp_advertsText => 'Cualquiera que oiga tu radio.';

  @override
  String get iconHelp_gps => 'Mi ubicación: GPS de la radio';

  @override
  String get iconHelp_filled => 'Relleno: GPS activado';

  @override
  String get iconHelp_outline => 'Contorno: GPS desactivado';

  @override
  String get iconHelp_dashed => 'Discontinuo: aún sin posición GPS';

  @override
  String get iconHelp_red => 'Rojo: sin posición, y alguien puede verla';

  @override
  String get traxGuide_title => 'Cómo funciona TRAX';

  @override
  String get traxGuide_lead =>
      'TRAX comparte dónde está cada uno solo por radio: sin cobertura móvil, sin repetidores. Imagina que vas delante, que tus amigos van detrás y que mañana se unen más.';

  @override
  String get traxGuide_beforeTitle => 'Antes de salir';

  @override
  String get traxGuide_before =>
      'Crea un canal privado para la salida. Todos se unen a él, se añaden como contactos y escriben en él una vez.';

  @override
  String get traxGuide_trailheadTitle => 'En el punto de partida';

  @override
  String get traxGuide_trailhead =>
      'Cuando tu radio tenga posición GPS, toca la huella de bota y luego «Cambiar a TRAX». Tu radio pasa a la frecuencia del grupo y los demás reciben «¿Cambiar tú también?».';

  @override
  String get traxGuide_trailTitle => 'En el sendero';

  @override
  String get traxGuide_trail =>
      'Cada teléfono envía la ubicación de su radio al canal de la salida cada uno o dos minutos, y su recorrido de vez en cuando. El botón de las tres personas en el mapa muestra a todos: a qué distancia, en qué dirección, cuándo se les oyó.';

  @override
  String get traxGuide_behindTitle => 'Amigos detrás de ti';

  @override
  String get traxGuide_behind =>
      'Cada radio retransmite los mensajes de los demás, así que los suyos llegan a la cabeza del grupo a través de ti. Te ven como tu icono en el mapa; un toque muestra tu recorrido para seguirlo.';

  @override
  String get traxGuide_quietTitle => '¿Alguien en silencio?';

  @override
  String get traxGuide_quiet =>
      'Su tarjeta dice cuándo se le oyó por última vez. Pregunta a su radio: responde sola, incluso con su teléfono apagado.';

  @override
  String get traxGuide_joinTitle => 'Unirse al día siguiente';

  @override
  String get traxGuide_join =>
      'Añade el canal de la salida. En los ajustes de TRAX, elígelo junto con el fin de la salida, y Largo alcance si el grupo lo usa. Luego cambia. El recorrido de todos de los últimos 2 días llega poco a poco.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'En el chat de la salida, toca + y luego SOS. El grupo recibe tu ubicación cada 2 minutos hasta que lo canceles.';

  @override
  String get traxGuide_endTitle => 'Cuando termina la salida';

  @override
  String get traxGuide_end =>
      'MeshTrax te pide que salgas de TRAX. Hasta que lo hagas, la malla habitual no te oye.';

  @override
  String get traxGuide_iconsTitle => 'Los iconos';

  @override
  String get traxGuide_member => 'Un miembro, con el icono que eligió';

  @override
  String get traxGuide_memberText => 'El tuyo está en los ajustes de TRAX.';

  @override
  String get traxGuide_old => 'Gris: su posición GPS puede ser antigua';

  @override
  String get traxGuide_you => 'Tú';

  @override
  String get traxGuide_yourTrack => 'Tu recorrido';

  @override
  String get traxGuide_theirTrack =>
      'Su recorrido, mientras su tarjeta está abierta';

  @override
  String get traxGuide_tripChannel => 'El canal de la salida';

  @override
  String get traxGuide_tripChannelText =>
      'Primero en Chats mientras TRAX está activado.';

  @override
  String get traxGuide_dontShowAgain => 'No volver a mostrar';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importar';

  @override
  String get trex_importing => 'Importando…';

  @override
  String get trex_empty => 'Aún no hay TREX';

  @override
  String get trex_emptyHint =>
      'Importa archivos GPX, o un zip con ellos, para verlos en el mapa y seguirlos.';

  @override
  String get trex_search => 'Buscar TREX';

  @override
  String get trex_sort => 'Ordenar';

  @override
  String get trex_sortNearMe => 'Cerca de mí';

  @override
  String get trex_sortName => 'Nombre';

  @override
  String get trex_sortNewest => 'Más recientes';

  @override
  String get trex_sortLength => 'Longitud';

  @override
  String trex_importAdded(int count) {
    return 'TREX importados: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Ya estaban en TREX: $count';
  }

  @override
  String trex_importPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos recuperadas',
      one: '1 foto recuperada',
    );
    return '$_temp0';
  }

  @override
  String trex_importPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos no se pudieron leer',
      one: '1 foto no se pudo leer',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no tenían ninguna línea',
      one: '1 archivo no tenía ninguna línea',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count archivos no se pudieron leer',
      one: '1 archivo no se pudo leer',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Nada que importar';

  @override
  String trex_away(String distance) {
    return 'A $distance de aquí';
  }

  @override
  String trex_climbFact(String height) {
    return '$height de subida';
  }

  @override
  String get trex_descent => 'Bajada';

  @override
  String trex_atLeast(String value) {
    return 'al menos $value';
  }

  @override
  String get trex_noContours =>
      'Sin altitudes: aquí no hay curvas de nivel descargadas.';

  @override
  String get trex_downloadContours => 'Descargar curvas de nivel';

  @override
  String get trex_workingOutHeights => 'Calculando altitudes…';

  @override
  String get trex_caveat =>
      'MeshTrax no sabe de cierres, deslaves ni qué pistas necesitan 4x4.';

  @override
  String get trex_waypoints => 'Puntos de paso';

  @override
  String trex_offLine(String distance) {
    return 'A $distance del TREX';
  }

  @override
  String get trex_follow => 'Seguir';

  @override
  String get trex_stopFollowing => 'Dejar de seguir';

  @override
  String get trex_exportGpx => 'Exportar GPX';

  @override
  String get trex_showOnMap => 'Ver en el mapa';

  @override
  String get trex_rename => 'Renombrar';

  @override
  String get trex_colour => 'Color';

  @override
  String get trex_select => 'Seleccionar';

  @override
  String trex_selected(int count) {
    return 'Seleccionados: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¿Eliminar $count TREX?',
      one: '¿Eliminar este TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Esto no se puede deshacer.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'También se eliminan $count fotos. Esto no se puede deshacer.',
      one: 'Su foto también se elimina. Esto no se puede deshacer.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'No exportado';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Seguir desde el final';

  @override
  String get trex_turnAround => 'Dar la vuelta';

  @override
  String get trex_waitingForPosition =>
      'Esperando una posición del GPS de tu radio. Necesita ver el cielo sin obstáculos.';

  @override
  String get trex_offWarning => 'Avisar al salir del TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Un tono, una vibración y una notificación tras 30 s a más de $distance del TREX';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'De vuelta en $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'No hay mapa descargado para $distance de este TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'No hay curvas de nivel para $distance de este TREX';
  }

  @override
  String get trex_download => 'Descargar';

  @override
  String get trex_saveMyTrack => 'Guardar mi recorrido como TREX';

  @override
  String get trex_saveTrackTitle => '¿Guardar tu recorrido como TREX?';

  @override
  String get trex_saveTrackText =>
      'La línea que dejas atrás, para seguirla otra vez o compartirla. Sus cortes no se rellenan.';

  @override
  String get trex_sinceTrax => 'Desde que empezó el modo TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Las últimas $hours horas',
      one: 'La última hora',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Todo, las últimas $hours horas';
  }

  @override
  String get trex_noTrackYet => 'Aún no hay recorrido que guardar';

  @override
  String trex_trackName(String when) {
    return 'Recorrido del $when';
  }

  @override
  String get trex_alreadyKept => 'Ya está en TREX';

  @override
  String trex_savedAs(String name) {
    return 'Guardado como $name';
  }

  @override
  String get trex_open => 'Abrir';

  @override
  String get trex_fromTrax => 'De tu recorrido TRAX';

  @override
  String get trex_edit => 'Editar';

  @override
  String get trex_editTitle => 'Editar TREX';

  @override
  String get trex_undo => 'Deshacer';

  @override
  String get trex_redo => 'Rehacer';

  @override
  String get trex_editHint =>
      'Toca un punto para cambiarlo, toca la línea para añadir uno o mantén pulsado para añadir un punto de paso.';

  @override
  String get trex_pointHint => 'Toca el mapa para mover este punto.';

  @override
  String get trex_startHere => 'Empezar aquí';

  @override
  String get trex_endHere => 'Terminar aquí';

  @override
  String get trex_splitHere => 'Dividir aquí';

  @override
  String get trex_deletePoint => 'Eliminar punto';

  @override
  String get trex_keepTwoPoints => 'Una línea necesita dos puntos';

  @override
  String trex_splitTitle(String name) {
    return '¿Dividir $name aquí?';
  }

  @override
  String get trex_splitText =>
      'La parte posterior a este punto pasa a ser un TREX aparte. Tus cambios hasta ahora se guardan con él y después no se podrán deshacer.';

  @override
  String get trex_split => 'Dividir';

  @override
  String trex_splitPartName(String name) {
    return '$name, parte 2';
  }

  @override
  String get trex_splitDone => 'Dividido en dos';

  @override
  String get trex_join => 'Unir otro TREX';

  @override
  String trex_joinTitle(String name) {
    return '¿Unir $name al final?';
  }

  @override
  String get trex_joinStraight => 'Con un tramo recto entre ambos';

  @override
  String get trex_joinGap => 'Con un corte entre ambos';

  @override
  String get trex_joinButton => 'Unir';

  @override
  String get trex_waypoint => 'Punto de paso';

  @override
  String get trex_waypointName => 'Nombre';

  @override
  String get trex_waypointNote => 'Nota';

  @override
  String get trex_change => 'Cambiar';

  @override
  String get trex_move => 'Mover';

  @override
  String get trex_waypointMoveHint => 'Toca el mapa donde va el punto de paso.';

  @override
  String get trex_leaveTitle => '¿Salir sin guardar?';

  @override
  String trex_leaveText(String name) {
    return 'Se perderán tus cambios en $name.';
  }

  @override
  String get trex_keepEditing => 'Seguir editando';

  @override
  String get trex_leave => 'Salir';

  @override
  String get trex_new => 'Nuevo TREX';

  @override
  String get trex_newTitle => 'Nuevo TREX';

  @override
  String get trex_newName => 'Nuevo TREX';

  @override
  String get trex_nameTitle => 'Nombre de este TREX';

  @override
  String get trex_noRouteHere => 'Aquí no hay camino por senderos: tramo recto';

  @override
  String get trex_findingWay => 'Buscando el camino…';

  @override
  String get trex_buildFirstHint => 'Toca el mapa donde empieza.';

  @override
  String get trex_buildNextHint => 'Toca el mapa para la siguiente parada.';

  @override
  String get trex_noRoutingData =>
      'No hay datos de itinerarios descargados, así que los tramos son rectos.';

  @override
  String trex_offPaths(String distance) {
    return '$distance fuera de caminos';
  }

  @override
  String get trex_straight => 'Recto';

  @override
  String get trex_backToStart => 'Volver al inicio';

  @override
  String get trex_returnSameWay => 'Volver por el mismo camino';

  @override
  String get trex_saveFailed =>
      'No se pudo guardar el TREX. Vuelve a intentarlo.';

  @override
  String trex_redoLastAs(String type) {
    return 'Rehacer el último tramo: $type';
  }

  @override
  String get trex_leaveNewText => 'Este nuevo TREX se perderá.';

  @override
  String get trex_saveRoute => 'Guardar como TREX';

  @override
  String trex_routeName(String destination) {
    return 'Hacia $destination';
  }

  @override
  String get trex_buildModeHint => 'Los botones de abajo eligen cómo llegar.';

  @override
  String get trex_share => 'Compartir';

  @override
  String get trex_shareOn => 'Compartir en';

  @override
  String trex_shareTitle(String name, String channel) {
    return '¿Compartir $name en $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paquetes',
      one: '1 paquete',
    );
    return '$_temp0, más o menos como una foto. Cualquiera en el canal que use MeshTrax puede guardarlo. Sus notas y fotos se quedan en este teléfono.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel es un canal con hashtag: cualquiera que sepa su nombre puede leer esta ruta, con su inicio, su final y sus puntos de paso. Solo MeshTrax la muestra, así que la mayoría allí no la verá, pero cada repetidor la vuelve a enviar entera.';
  }

  @override
  String get trex_noChannel =>
      'Los TREX van por canales privados y canales con hashtag. Añade uno para compartir.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Los últimos $count puntos de paso no caben, así que no se envían.',
      one: 'El último punto de paso no cabe, así que no se envía.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Conecta una radio para compartir';

  @override
  String get trex_radioTooOld =>
      'El firmware de esta radio es demasiado antiguo para compartir un TREX. Necesita la 1.15 o posterior.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Paquete $packet de $packets';
  }

  @override
  String get trex_notSent => 'No enviado';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count puntos de paso',
      one: '1 punto de paso',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'De $name';
  }

  @override
  String get trex_saved => 'Guardado';

  @override
  String get trex_cantRead => 'No se puede leer este TREX';

  @override
  String get trex_waitTitle => 'Espera para compartir';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Espera $minutes minutos',
      one: 'Espera un minuto',
    );
    return '$_temp0: en las frecuencias de MeshCore, las fotos y los TREX enviados a través de repetidores comparten las ondas.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX de $name: $have de $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance por delante de ti en el TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance por detrás de ti en el TREX';
  }

  @override
  String get trex_withYou => 'Contigo en el TREX';

  @override
  String get trex_gpsOff =>
      'El GPS de tu radio está apagado, así que no hay progreso';

  @override
  String get trex_notConnectedFollow => 'Conecta tu radio para seguirlo';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Radio no conectada · última posición $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Última posición $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Faltan $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance recorridos';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance hasta $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Dirección $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Fuera del TREX: a $distance de $name. Dirección $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Has dejado de seguir $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Siguiendo $name en sentido contrario';
  }

  @override
  String trex_followingName(String name) {
    return 'Siguiendo $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX son los recorridos que dejas atrás. TREX son las rutas que tienes por delante.';

  @override
  String get trexGuide_title => 'Cómo funciona TREX';

  @override
  String get trexGuide_lead =>
      'TRAX son los recorridos que cada uno deja atrás. TREX son las rutas que se siguen: una línea en el mapa, sus puntos de paso y sus altitudes.';

  @override
  String get trexGuide_getTitle => 'Conseguir uno';

  @override
  String get trexGuide_get =>
      'Importa archivos GPX o un zip con ellos, guarda tu recorrido TRAX, crea uno parada a parada con Nuevo TREX, o guarda uno que un amigo compartió en un chat.';

  @override
  String get trexGuide_followTitle => 'Seguirlo';

  @override
  String get trexGuide_follow =>
      'Toca un TREX y luego Seguir. La barra sobre el mapa muestra cuánto falta y el siguiente punto de paso. Seguir desde el final lo recorre en sentido contrario.';

  @override
  String get trexGuide_offTitle => 'Fuera del TREX';

  @override
  String trexGuide_off(String distance) {
    return 'Si te alejas más de $distance durante 30 s, tu teléfono te avisa y te dice hacia dónde queda. Se basa en el GPS de tu radio: con el GPS apagado o una posición antigua, la barra lo indica y no avisa.';
  }

  @override
  String get trexGuide_straightTitle => 'Tramos discontinuos';

  @override
  String get trexGuide_straight =>
      'Un tramo discontinuo va en línea recta, fuera de caminos: por un cauce seco, dunas o campo abierto. Nada garantiza que se pueda pasar por ahí.';

  @override
  String get trexGuide_heightsTitle => 'Altitudes';

  @override
  String get trexGuide_shareOn =>
      'Compartir envía un TREX por radio en un canal privado o un canal con hashtag, en unos pocos paquetes, al ritmo de una foto. En un canal con hashtag, cualquiera que sepa su nombre puede leer la ruta.';

  @override
  String get trexGuide_heights =>
      'La subida y el perfil de altitud salen de tus curvas de nivel descargadas, no del archivo, así que todos los TREX se miden igual.';

  @override
  String get trexGuide_shareTitle => 'Compartirlo';

  @override
  String get trexGuide_photosTitle => 'Fotos';

  @override
  String get trexGuide_photos =>
      'Añade fotos a un TREX desde su ficha, colocadas donde se tomaron. Las que haces en MeshTrax también se guardan en las fotos de tu teléfono. No entran en las copias de seguridad: Exportar GPX con fotos las guarda con el TREX.';

  @override
  String get trex_sendAgain => 'Enviar de nuevo';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'El TREX de $name no llegó completo ($have de $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Compartir un TREX';

  @override
  String get trex_openTrex => 'Abrir el TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return 'A $distance en $name';
  }

  @override
  String get trex_selectAll => 'Seleccionar todo';

  @override
  String trex_importCouldntRead(String names) {
    return 'No se pudo leer $names';
  }

  @override
  String get trex_symbolPlace => 'Lugar';

  @override
  String get trex_symbolFlag => 'Bandera';

  @override
  String get trex_symbolCamp => 'Campamento';

  @override
  String get trex_symbolWater => 'Agua';

  @override
  String get trex_symbolLodge => 'Albergue o refugio';

  @override
  String get trex_symbolMine => 'Mina';

  @override
  String get trex_symbolInfo => 'Información';

  @override
  String get trex_colourPurple => 'Morado';

  @override
  String get trex_colourPink => 'Rosa';

  @override
  String get trex_colourTeal => 'Verde azulado';

  @override
  String get trex_colourBrown => 'Marrón';

  @override
  String get trex_colourOlive => 'Verde oliva';

  @override
  String get trex_colourIndigo => 'Índigo';

  @override
  String get trex_photos => 'Fotos';

  @override
  String get trex_addPhoto => 'Añadir foto';

  @override
  String get trex_photoUntitled => 'Foto';

  @override
  String get trex_openPhoto => 'Abrir foto';

  @override
  String get trex_takePhoto => 'Hacer una foto';

  @override
  String get trex_fromPhotos => 'De tus fotos';

  @override
  String get trex_placePhotoTitle => '¿Dónde se tomó?';

  @override
  String get trex_placeTaken => 'Según la foto';

  @override
  String get trex_placeHere => 'Donde estoy';

  @override
  String get trex_placeOnMap => 'Elegir en el mapa';

  @override
  String trex_alongTrex(String distance) {
    return 'A $distance en el TREX';
  }

  @override
  String get trex_photoCaption => 'Pie de foto';

  @override
  String get trex_add => 'Añadir';

  @override
  String get trex_next => 'Siguiente';

  @override
  String get trex_photoBackupHint =>
      'Las fotos no entran en las copias de seguridad: Exportar GPX con fotos las conserva.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Añadida el $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, a $distance en el TREX';
  }

  @override
  String get trex_photoAdded => 'Foto añadida';

  @override
  String get trex_photoAddedSaved =>
      'Foto añadida y guardada en las fotos de tu teléfono';

  @override
  String get trex_photoNotKept => 'No se pudo guardar la foto';

  @override
  String get trex_photoMissing => 'La foto no está en este teléfono';

  @override
  String get trex_photoMissingHint =>
      'Las fotos no entran en las copias de seguridad. Exportar GPX con fotos las conserva.';

  @override
  String get trex_photoBringBack =>
      'Importa el zip de Exportar GPX con fotos para recuperarla.';

  @override
  String get trex_coverSet => 'Usar como portada';

  @override
  String get trex_coverIs => 'Foto de portada';

  @override
  String get trex_movePhoto => 'Mover';

  @override
  String get trex_deletePhotoTitle => '¿Eliminar esta foto?';

  @override
  String get trex_deletePhotoBody => 'Se quita del TREX y de este teléfono.';

  @override
  String get trex_placePickHint => 'Toca el mapa donde se tomó la foto.';

  @override
  String get trex_placeHereButton => 'Colocar aquí';

  @override
  String get trex_exportGpxOnly => 'Solo GPX';

  @override
  String get trex_exportWithPhotos => 'GPX con fotos';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return 'A $distance en $name · añadida el $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Comprobar con observadores en $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Pregunta a los observadores si cada envío aquí se escuchó';

  @override
  String get channelRegion_observersOff =>
      'Sin comprobaciones con observadores aquí, ni envío extra tras un solo repetidor';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Ningún observador escuchó los últimos $count envíos aquí. Nuevo intento $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Miniaturas de YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Muestra una imagen para los enlaces de YouTube en los chats, descargada de YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Reproducir GIF automáticamente';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Desactivado: un GIF muestra su primera imagen hasta que lo toques';

  @override
  String get alert_warning => 'Aviso meteorológico';

  @override
  String get alert_watch => 'Vigilancia meteorológica';

  @override
  String get alert_advisory => 'Advertencia meteorológica';

  @override
  String get alert_statement => 'Comunicado meteorológico';

  @override
  String get alert_general => 'Alerta';

  @override
  String alert_updated(String time) {
    return 'Actualizado $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Cancelado $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Cancelación de $name, sin verificar';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Actualización de $name, sin verificar';
  }

  @override
  String get alert_test => 'Prueba';

  @override
  String alert_relayedFrom(String source) {
    return 'De $source · retransmitido';
  }

  @override
  String get alert_relayed => 'Alerta retransmitida';

  @override
  String get weather_report => 'Tiempo';

  @override
  String weather_forecast(String period) {
    return 'Previsión · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'despejado',
      'sunny': 'soleado',
      'fair': 'poco nuboso',
      'partly': 'parcialmente nublado',
      'cloudy': 'nublado',
      'overcast': 'cubierto',
      'fog': 'niebla',
      'frz_fog': 'niebla engelante',
      'mist': 'neblina',
      'haze': 'calima',
      'smoke': 'humo',
      'dust': 'polvo',
      'sand': 'arena',
      'ash': 'ceniza',
      'drizzle': 'llovizna',
      'rain': 'lluvia',
      'showers': 'chubasco',
      'tstorm': 'tormenta',
      'snow': 'nieve',
      'blsnow': 'ventisca',
      'sleet': 'aguanieve',
      'frz_rain': 'lluvia engelante',
      'hail': 'granizo',
      'wind': 'viento',
      'funnel': 'nube embudo',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky débil';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky fuerte';
  }

  @override
  String get weather_skyLabel => 'Cielo';

  @override
  String get weather_temperature => 'Temperatura';

  @override
  String weather_feelsLike(String value) {
    return 'Sensación térmica $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Punto de rocío $value';
  }

  @override
  String weather_high(String value) {
    return 'Máxima $value';
  }

  @override
  String weather_low(String value) {
    return 'Mínima $value';
  }

  @override
  String weather_sea(String value) {
    return 'Mar $value';
  }

  @override
  String get weather_humidity => 'Humedad';

  @override
  String get weather_wind => 'Viento';

  @override
  String weather_gusts(String speed) {
    return 'rachas de $speed';
  }

  @override
  String get weather_pressure => 'Presión';

  @override
  String get weather_visibility => 'Visibilidad';

  @override
  String get weather_cloud => 'Nubosidad';

  @override
  String get weather_rain => 'Lluvia';

  @override
  String get weather_snow => 'Nieve';

  @override
  String get weather_rainChance => 'Probabilidad de lluvia o nieve';

  @override
  String get weather_uv => 'Índice UV';

  @override
  String get weather_airQuality => 'Calidad del aire';

  @override
  String get weather_lightning => 'Rayo más cercano en los últimos 15 minutos';

  @override
  String get weather_waves => 'Olas';

  @override
  String get weather_tide => 'Marea';

  @override
  String get weather_river => 'Nivel del río / nivel de inundación';

  @override
  String get weather_space => 'Meteorología espacial';

  @override
  String get weather_sun => 'Salida y puesta del sol';

  @override
  String get weather_station => 'Estación';

  @override
  String get weather_alertInForce => 'Alerta en vigor';

  @override
  String get tray_voice => 'Nota de voz';

  @override
  String get voice_settingsTitle => 'Notas de voz';

  @override
  String voice_enableHint(String size) {
    return 'Graba, envía y escucha notas de voz por la radio. Necesita el modelo de voz ($size) en este teléfono.';
  }

  @override
  String get voice_modelTitle => 'Modelo de voz';

  @override
  String voice_modelNeeded(String size) {
    return 'Necesario para grabar y reproducir notas de voz: $size';
  }

  @override
  String get voice_downloadModel => 'Descargar el modelo de voz';

  @override
  String get voice_deleteModel => 'Eliminar el modelo de voz';

  @override
  String get voice_deleteModelTitle => '¿Eliminar el modelo de voz?';

  @override
  String voice_deleteModelBody(String size) {
    return 'No se podrán grabar ni reproducir notas de voz hasta que se vuelva a descargar ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Modelo de voz ($index de $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licencia del modelo de voz ($index de $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licencias';
  }

  @override
  String get voice_licencesTitle => 'Licencias del modelo de voz';

  @override
  String get voice_licencesIntro =>
      'Las notas de voz se codifican con Mimi de Kyutai (CC BY 4.0) y se limpian de ruido de fondo con RNNoise de Xiph (BSD-3-Clause). Estos son los avisos y las licencias que los acompañan.';

  @override
  String get voice_licencesMissing =>
      'Los textos de las licencias se descargan con el modelo de voz.';

  @override
  String get voice_noiseFilter => 'Filtro de ruido';

  @override
  String get voice_noiseFilterHint =>
      'Quita el ruido de fondo antes de enviar una nota';

  @override
  String get voice_quality => 'Calidad de sonido';

  @override
  String get voice_qualityLow => 'Baja';

  @override
  String get voice_qualityMedium => 'Media';

  @override
  String get voice_qualityHigh => 'Alta';

  @override
  String get voice_qualityDrops =>
      'Una nota más larga baja de calidad para caber';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Unos $seconds s de voz en cada paquete';
  }

  @override
  String get voice_title => 'Nota de voz';

  @override
  String get voice_cantRead => 'No se puede leer esta nota de voz';

  @override
  String get voice_newer =>
      'Esta nota de voz requiere un MeshTrax más reciente';

  @override
  String get voice_playOnPhone => 'Escúchala en tu teléfono';

  @override
  String get voice_getVoice => 'Activar notas de voz';

  @override
  String voice_getVoiceHint(String size) {
    return 'Para escucharla, este teléfono necesita el modelo de voz: $size.';
  }

  @override
  String get voice_offHint =>
      'Las notas de voz están desactivadas en este teléfono.';

  @override
  String get voice_getVoiceTitle => '¿Activar notas de voz?';

  @override
  String voice_getVoiceBody(String size) {
    return 'MeshTrax descarga el modelo de voz, $size, para poder grabar y reproducir notas de voz. Mantén MeshTrax abierto hasta que termine; también se ve en Configuración de la App, Mensajería, Notas de voz.';
  }

  @override
  String get voice_play => 'Reproducir';

  @override
  String get voice_stop => 'Detener';

  @override
  String get voice_preparing => 'Preparando…';

  @override
  String voice_partial(int have, int count) {
    return '$have de $count paquetes';
  }

  @override
  String get voice_noMemory =>
      'No hay memoria libre suficiente. Cierra otras apps y vuelve a intentarlo.';

  @override
  String get voice_playFailed => 'No se pudo reproducir';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Nota de voz de $name: $have de $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'La nota de voz de $name no llegó completa ($have de $count)';
  }

  @override
  String get voice_playWhatCame => 'Reproducir lo que llegó';

  @override
  String get voice_notConnected =>
      'Conecta una radio para enviar una nota de voz';

  @override
  String get voice_radioTooOld =>
      'El firmware de esta radio es demasiado antiguo para enviar notas de voz. Necesita la 1.15 o posterior.';

  @override
  String get voice_waitTitle => 'Espera para enviar';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Espera $minutes minutos',
      one: 'Espera un minuto',
    );
    return '$_temp0: en las frecuencias de MeshCore, las fotos, los TREX y las notas de voz enviados a través de repetidores comparten las ondas.';
  }

  @override
  String get voice_starting => 'Iniciando…';

  @override
  String get voice_recording => 'Grabando';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · quedan unos $left';
  }

  @override
  String get voice_recordHint =>
      'Las pausas se acortan. La grabación se detiene sola cuando la nota está llena.';

  @override
  String get voice_finishing => 'Terminando…';

  @override
  String get voice_full => 'La nota está llena';

  @override
  String voice_droppedTo(String quality) {
    return 'Calidad: $quality, para que quepa';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets paquetes',
      one: '1 paquete',
    );
    return '$length en $_temp0 + paquete de reparación';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Después, las fotos, los TREX y las notas de voz a través de repetidores esperan $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel es un canal abierto: cualquiera que se una puede oír esto.';
  }

  @override
  String get voice_send => 'Enviar';

  @override
  String get voice_listen => 'Escuchar';

  @override
  String get voice_again => 'Grabar de nuevo';

  @override
  String get voice_nothingHeard => 'No se oyó ninguna voz';

  @override
  String get voice_noMicrophone =>
      'MeshTrax no tiene permiso para usar el micrófono. Permítelo en los ajustes del teléfono.';

  @override
  String get voice_failed => 'La grabación se detuvo';

  @override
  String get repair_settingsTitle => 'Ayudar a otros a recibir el resto';

  @override
  String get repair_settingsHint =>
      'Cuando a alguien le falta parte de una foto, nota de voz o TREX que recibiste, tu teléfono puede enviársela. Envía primero el teléfono más cercano a esa persona.';

  @override
  String get repair_offerTitle => '¿Ayudar a otros a recibir el resto?';

  @override
  String repair_offerBody(String channel) {
    return 'Las fotos, las notas de voz y los TREX viajan por la red mesh en trozos pequeños. A veces se pierde un trozo, y quien no lo tiene toca Pedir el resto.\n\nAlguien en $channel acaba de pedirlo, y tu teléfono tiene los trozos que le faltan.\n\nActiva esto y tu teléfono podrá enviarle esos trozos. Envía primero el teléfono más cercano a esa persona, así que normalmente solo envía uno.\n\nDe vez en cuando usa un poco del tiempo de tu radio. Puedes cambiarlo cuando quieras en Configuración.';
  }

  @override
  String get repair_notNow => 'Ahora no';

  @override
  String get repair_turnOn => 'Activar';

  @override
  String keyClash_strip(int count) {
    return '$count contactos de la radio comparten el inicio de la clave';
  }

  @override
  String get keyClash_title => 'Conflicto de claves en la radio';

  @override
  String get keyClash_risk =>
      'Los mensajes directos estándar pueden llegar al contacto equivocado o aparecer en el chat equivocado';

  @override
  String keyClash_messaged(String when) {
    return 'Último envío: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Sin mensajes enviados';

  @override
  String get keyClash_removeOthers => 'Eliminar los demás de la radio';

  @override
  String keyClash_removeConfirm(String names) {
    return '¿Eliminar $names de la radio? Tus chats con ellos también se borran.';
  }

  @override
  String keyClash_with(String names) {
    return 'Conflicto de clave con $names';
  }

  @override
  String get gif_cantLoad => 'No se puede cargar el GIF\nToca para reintentar';

  @override
  String get gif_tapToLoad => 'Toca para cargar el GIF';

  @override
  String get contacts_clockCorrected =>
      'El reloj del remitente está mal: se muestra la hora de recepción';

  @override
  String get appSettings_privacy => 'Privacidad';

  @override
  String get appSettings_termsOfUse => 'Condiciones de uso';

  @override
  String get appSettings_noBlocked =>
      'No hay usuarios bloqueados. Mantén pulsado un mensaje para bloquear o denunciar a su remitente.';

  @override
  String get appSettings_blockedContact => 'Contacto bloqueado';

  @override
  String get appSettings_blockedChannelSender => 'Remitente de canal bloqueado';

  @override
  String get appSettings_unblock => 'Desbloquear';

  @override
  String get appSettings_connection => 'Conexión';

  @override
  String get appSettings_autoConnect => 'Conectar automáticamente al iniciar';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Conecta automáticamente con el último dispositivo Bluetooth al abrir la app. Desconéctate desde el menú para elegir otro dispositivo.';

  @override
  String get appSettings_autoFavorite => 'Marcar como favorito al chatear';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Marca automáticamente un contacto como favorito al empezar un chat. La radio puede sobrescribir un contacto que no sea favorito, así que se recomienda dejarlo activado.';

  @override
  String get appSettings_autoFavoriteOn => 'Favorito automático activado';

  @override
  String get appSettings_autoFavoriteOff => 'Favorito automático desactivado';

  @override
  String get appSettings_inlineGifs => 'GIF en el chat';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Muestra los enlaces de Giphy como GIF animados en el chat';

  @override
  String get appSettings_gifsAsLinks => 'Enviar GIF como enlaces';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Envía un enlace https de Giphy en lugar de un código g:. Quienes usen apps que no leen códigos g: pueden tocar el enlace para ver el GIF.';

  @override
  String get signal_wait => 'Espera';

  @override
  String notification_reacted(String emoji) {
    return 'Reaccionó con $emoji';
  }

  @override
  String get notification_sentGif => 'Envió un GIF';

  @override
  String get notification_sentDrawing => 'Envió un dibujo';

  @override
  String get background_title => 'MeshTrax en marcha';

  @override
  String get background_text => 'Manteniendo la radio conectada';

  @override
  String get background_channelName => 'MeshTrax en segundo plano';

  @override
  String get background_channelDescription =>
      'Mantiene MeshTrax funcionando en segundo plano.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Quita los contactos descubiertos de este dispositivo.';

  @override
  String get discoveredContacts_includeRepeaters => 'Incluir repetidores';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'De más de $days días',
      one: 'De más de 1 día',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Se eliminaron los contactos descubiertos de más de $days días.',
      one: 'Se eliminaron los contactos descubiertos de más de 1 día.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Todos los contactos descubiertos';

  @override
  String get discoveredContacts_deletedAll =>
      'Se eliminaron todos los contactos descubiertos.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: 'Fallaron $failed de $total: $first',
      one: 'Falló 1 de $total: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Reintentando ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'vía $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Desconocido [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'p. ej., ab12';

  @override
  String get common_unknown => 'Desconocido';

  @override
  String get backup_abortedNotConnected =>
      'Copia de seguridad cancelada: la radio no está conectada';

  @override
  String backup_abortedTimeout(String step) {
    return 'Copia de seguridad cancelada: $step no terminó a tiempo';
  }

  @override
  String get backup_stepChannelSync => 'la sincronización de canales';

  @override
  String get backup_stepContactSync => 'la sincronización de contactos';

  @override
  String get backup_stepFullContactSync =>
      'la sincronización completa de contactos';

  @override
  String get restore_identityNotAccepted =>
      'La clave de identidad de la radio no fue aceptada';

  @override
  String restore_notAccepted(String what) {
    return 'No se aceptó: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'No se aceptó «$command»';
  }

  @override
  String restore_commandNoReply(String command) {
    return '«$command» no recibió respuesta';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'No se aceptó el canal «$name»';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'No se aceptó la posición de canal $slot';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'La posición de canal $slot no se vació';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'No se aceptó el contacto «$name»';
  }

  @override
  String get restore_identityNotConfirmed =>
      'La radio no confirmó a tiempo la identidad restaurada';

  @override
  String get restore_contactsStillSyncing =>
      'La lista de contactos aún se estaba sincronizando cuando terminó la restauración';

  @override
  String channelHealth_noName(int slot) {
    return 'La posición $slot tiene clave, pero no tiene nombre.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Canal duplicado: las posiciones $slots comparten la misma clave ($name). Elimina la posición sobrante.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Los canales $names comparten el mismo hash en el aire: la entrega sigue funcionando, pero la decodificación es más lenta y quien escucha ve un tráfico idéntico.';
  }

  @override
  String get restore_whyNotInBackup => 'no está en la copia de seguridad';

  @override
  String get restore_whyUnsupported => 'el firmware de esta radio no lo admite';

  @override
  String get restore_whyOnOffOnly =>
      'esta radio solo puede activarlo o desactivarlo, y la copia de seguridad permite algunos tipos pero no otros';

  @override
  String get restore_whyNoWifi => 'esta radio no tiene WiFi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'Se desactivó la repetición del cliente: la frecuencia guardada no permite repetir';

  @override
  String get restore_wifiPasswordNote =>
      'Contraseña WiFi (las copias de seguridad nunca la guardan: escríbela en los ajustes WiFi y reinicia la radio)';

  @override
  String get restore_labelRadioSettings => 'Ajustes de radio';

  @override
  String get restore_labelTxPower => 'Potencia de transmisión';

  @override
  String get restore_labelPathHashSize => 'Tamaño del hash de ruta';

  @override
  String get restore_labelTelemetryAdvert => 'Ajustes de telemetría y anuncios';

  @override
  String get restore_labelAutoAddSettings =>
      'Ajustes para añadir contactos automáticamente';

  @override
  String get restore_labelFloodScope => 'Región de inundación predeterminada';

  @override
  String get restore_labelTuning => 'Ajustes de afinación';

  @override
  String restore_labelSetting(String key) {
    return 'Ajuste $key';
  }

  @override
  String get restore_labelClientRepeat => 'Repetición del cliente';

  @override
  String get restore_labelTelemetrySharing => 'Telemetría compartida';

  @override
  String get restore_labelAutoAdd => 'Añadir contactos automáticamente';

  @override
  String get restore_labelAutoAddHops =>
      'Límite de saltos para añadir automáticamente';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Ajustes de radio $names';
  }

  @override
  String get restore_labelCliSettings => 'Ajustes de línea de comandos';

  @override
  String get restore_labelWifi => 'WiFi';

  @override
  String get backup_notSavedTelemetry => 'telemetría compartida';

  @override
  String get backup_notSavedAdvertLocation => 'ubicación en los anuncios';

  @override
  String get backup_notSavedMultiAcks => 'confirmaciones múltiples';

  @override
  String get backup_notSavedAutoAdd => 'añadir contactos automáticamente';

  @override
  String get backup_notSavedAutoAddHops =>
      'límite de saltos para añadir automáticamente';

  @override
  String get backup_notSavedClientRepeat => 'repetición del cliente';

  @override
  String get backup_notSavedPathHash => 'tamaño del hash de ruta';

  @override
  String get backup_notSavedFloodScope => 'región de inundación predeterminada';

  @override
  String get backup_notSavedTuning => 'afinación';

  @override
  String get backup_notSavedCli => 'ajustes de línea de comandos';

  @override
  String get settings_infoFirmwareVersion => 'Versión del firmware';

  @override
  String get settings_infoProtocolVersion => 'Versión del protocolo';

  @override
  String get settings_infoTransportType => 'Tipo de conexión';

  @override
  String get settings_infoCurrentTxPower => 'Potencia de transmisión actual';

  @override
  String get settings_infoMaxTxPower => 'Potencia de transmisión máxima';

  @override
  String get settings_infoFrequency => 'Frecuencia';

  @override
  String get settings_infoSpreadingFactor => 'Factor de dispersión (SF)';

  @override
  String get settings_infoCodingRate => 'Tasa de codificación (CR)';

  @override
  String get settings_pathHashSize => 'Tamaño del hash de ruta';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Configura el tamaño del hash de ruta (1-2 bytes)';

  @override
  String get settings_forgetRoutes => 'Olvidar todas las rutas';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Vuelve a aprender cada ruta con el tamaño de hash actual. El siguiente mensaje a cada contacto se envía una vez por inundación.';

  @override
  String get settings_purgeContacts => 'Purgar contactos';

  @override
  String get settings_purgeContactsSubtitle =>
      'Eliminar del dispositivo los contactos que no son favoritos';

  @override
  String get settings_backUp => 'Hacer copia de seguridad de esta radio';

  @override
  String get settings_backUpSubtitle =>
      'Guarda en un archivo la identidad, los ajustes, los canales y los contactos de la radio, y los ajustes de la app';

  @override
  String get settings_restore => 'Restaurar esta radio';

  @override
  String get settings_restoreSubtitle =>
      'Configura la radio a partir de un archivo de copia de seguridad';

  @override
  String get settings_noLearnedRoutes => 'La radio no tiene rutas aprendidas.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'La radio guarda $routes rutas aprendidas',
      one: 'La radio guarda 1 ruta aprendida',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bytes',
      one: '1 byte',
    );
    return '$_temp0, cada una con el tamaño de hash con que se aprendió. Al olvidarlas, el siguiente mensaje a cada contacto se envía una vez por inundación y vuelve a aprender la ruta con $_temp1.';
  }

  @override
  String get settings_forget => 'Olvidar';

  @override
  String get settings_forgettingRoutes => 'Olvidando rutas…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Se olvidaron $count rutas.',
      one: 'Se olvidó 1 ruta.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Elige el número de bytes por salto. Los hashes más grandes reducen las colisiones, pero también el número máximo de saltos (1 byte ≈ 64 saltos, 2 bytes ≈ 32 saltos).';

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
      'Tamaño del hash de ruta actualizado.';

  @override
  String get settings_purgeContactsConfirm =>
      'Esto eliminará contactos de la memoria del dispositivo. No se puede deshacer salvo que tengas una copia de seguridad.';

  @override
  String get settings_purgeIncludeFavorites => 'Incluir favoritos';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Si está marcado, también se eliminarán los contactos con estrella.';

  @override
  String get settings_purge => 'Purgar';

  @override
  String get settings_backUpConfirmTitle =>
      '¿Hacer copia de seguridad de esta radio?';

  @override
  String get settings_backUpConfirm =>
      'La copia de seguridad guarda la identidad, el nombre, los ajustes de radio, los canales y los contactos de la radio, y los ajustes de esta app.\n\nEl archivo contiene la clave privada de la radio, las claves de los canales y las contraseñas guardadas de los repetidores. Cualquiera que tenga el archivo puede leer tus mensajes y enviar como esta radio, así que guárdalo en un lugar seguro.\n\nSolo se guardan los ajustes que informa el firmware de esta radio. Los ajustes que solo existen en la propia pantalla de la radio (como el zumbador) no se incluyen.';

  @override
  String get settings_backUpAction => 'Hacer copia';

  @override
  String get settings_backupReadingSettings =>
      'Leyendo los ajustes de radio...';

  @override
  String get settings_backingUp => 'Haciendo copia de seguridad';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Leyendo contacto $done de $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Falló la copia de seguridad: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Copia de seguridad guardada en: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'versión desconocida';

  @override
  String get settings_backupSavedNoKey =>
      'Copia de seguridad guardada sin la clave de identidad';

  @override
  String get settings_backupSaved => 'Copia de seguridad guardada';

  @override
  String get settings_backupNoKeyExplained =>
      'El firmware de esta radio no permite exportar su clave de identidad. Al restaurar esta copia, la radio quedará con una identidad nueva y tus contactos tendrán que recibir algo de ella antes de poder escribirle.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'El firmware de esta radio ($firmware) no informa estos ajustes, así que no se guardaron: $settings. Al restaurar esta copia, se quedan como estén en la radio.';
  }

  @override
  String get settings_backupParseFailed =>
      'No se pudieron leer los datos de la copia de seguridad. Comprueba que sea un archivo de copia de seguridad de MeshTrax válido.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restaurando $count contactos...',
      one: 'Restaurando 1 contacto...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored =>
      'Contactos restaurados correctamente.';

  @override
  String get settings_restoreConfirmTitle => '¿Restaurar esta radio?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contactos',
      one: '1 contacto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canales',
      one: '1 canal',
    );
    return 'Copia de seguridad de «$name», con $_temp0 y $_temp1.';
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
      other: '$contacts contactos',
      one: '1 contacto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canales',
      one: '1 canal',
    );
    return 'Copia de seguridad de «$name», hecha el $made, con $_temp0 y $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Esto reemplaza todo lo que hay en la radio conectada: su identidad, nombre, ajustes de radio, canales y contactos. No se puede deshacer.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Esto reemplaza todo lo que hay en la radio conectada: su identidad, nombre, ajustes de radio, canales y contactos. También puedes sobrescribir los ajustes de esta app con los de la copia. No se puede deshacer.';

  @override
  String get settings_restoreNoIdentity =>
      'Esta copia no tiene clave de identidad, así que la radio conserva su identidad actual.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'La copia viene de una radio con un firmware más nuevo ($backup) que esta ($radio). Los ajustes que esta radio no tiene se quedan como están.';
  }

  @override
  String get settings_restoreRadioOnly => 'Solo la radio';

  @override
  String get settings_restoreRadioAndApp => 'Radio + ajustes de la app';

  @override
  String get settings_restoreAction => 'Restaurar';

  @override
  String get settings_restoreStarting => 'Iniciando...';

  @override
  String get settings_restoring => 'Restaurando';

  @override
  String get settings_restoreStepIdentity => 'Restaurando la identidad...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Escribiendo ajustes ($done de $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Escribiendo canales ($done de $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Eliminando contactos que no están en la copia ($done de $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Escribiendo contactos ($done de $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Volviendo a leer la radio...';

  @override
  String settings_restoreFailed(String error) {
    return 'Falló la restauración: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contactos',
      one: '1 contacto',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canales',
      one: '1 canal',
    );
    return 'Se restauraron $_temp0 y $_temp1.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'La radio ya usa la identidad de la copia. Si la radio original sigue configurada, deja encendida solo una de las dos.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'El firmware de esta radio no permite importar una clave de identidad, así que conserva la suya.';

  @override
  String get settings_restoreIdentityMissing =>
      'La copia no tiene clave de identidad, así que la radio conserva la suya.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Se eliminaron de la radio $count contactos que no estaban en la copia.',
      one: 'Se eliminó de la radio 1 contacto que no estaba en la copia.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canales no cabían en esta radio y se omitieron.',
      one: '1 canal no cabía en esta radio y se omitió.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problemas:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Sin cambios:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Reinicia la app para aplicar todos los ajustes restaurados.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'La restauración terminó con problemas';

  @override
  String get settings_restoreComplete => 'Restauración completada';

  @override
  String get settings_restoreRestartRadio => 'Reiniciar la radio';

  @override
  String get settings_restoreDone => 'Listo';

  @override
  String get nearby_listening => 'Escuchando...';

  @override
  String get nearby_repeater => 'Repetidor';

  @override
  String get nearby_up => '↑ Subida';

  @override
  String get nearby_down => '↓ Bajada';

  @override
  String get nearby_waiting => 'Esperando respuestas...';

  @override
  String get nearby_noneHeard => 'Aún no se ha oído ningún repetidor.';

  @override
  String get nearby_asking => 'Preguntando a los repetidores que te oyen...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Han respondido $count repetidores hasta ahora...',
      one: 'Ha respondido 1 repetidor hasta ahora...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Toca Discover para preguntar qué repetidores te oyen ahora mismo.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Ningún repetidor respondió (hace $ago). Los repetidores responden como mucho 4 veces cada 2 minutos, así que vuelve a intentarlo en breve.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Respondieron $count repetidores (hace $ago)',
      one: 'Respondió 1 repetidor (hace $ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'respondió hace $ago';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'oído hace $ago';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count comparten $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'el más cercano a $distance';
  }

  @override
  String get nearby_noPosition => 'sin posición';

  @override
  String get nearby_notInContacts => 'No está en contactos';

  @override
  String nearby_ambiguous(int count) {
    return '$count contactos comparten este código: no se sabe cuál';
  }

  @override
  String get nearby_codeOnly =>
      'Solo se conoce su código: usa Discover para iniciar sesión';

  @override
  String contacts_autoAdded(String name) {
    return '$name se añadió automáticamente a los contactos.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'No se pudo guardar $name en los contactos.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Cámara no compatible.\nUsa el botón de la galería.';

  @override
  String get qr_cameraPermissionDenied =>
      'Permiso de cámara denegado.\nActiva el acceso a la cámara en los ajustes.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'La cámara no es compatible con este dispositivo.';

  @override
  String qr_cameraFailed(String details) {
    return 'No se pudo iniciar la cámara.\n$details';
  }

  @override
  String get map_failedToLoad => 'No se pudo cargar el mapa.';

  @override
  String get offlineMaps_startFailed => 'No se pudo iniciar la descarga';

  @override
  String get offlineMaps_restartFailed => 'No se pudo reanudar la descarga';

  @override
  String get offlineMaps_installFailed => 'No se pudo instalar el mapa';

  @override
  String get offlineMaps_copyDriveRemoved => 'Se quitó la unidad';

  @override
  String get terms_title => 'Normas de la comunidad';

  @override
  String get terms_body =>
      'MeshTrax te permite intercambiar mensajes a través de una red mesh LoRa descentralizada. Al continuar, aceptas nuestras Condiciones de uso:\n\n• Nada de contenido inapropiado, ofensivo, acosador o ilegal.\n• Hay tolerancia cero con ese contenido y ese comportamiento.\n• Puedes denunciar contenido y bloquear usuarios desde cualquier mensaje.\n\nEl contenido viaja de un dispositivo a otro; el desarrollador no lo aloja ni lo controla, pero actuará ante las denuncias. Puedes consultar las Condiciones completas en Configuración → Privacidad.';

  @override
  String get terms_decline => 'Rechazar';

  @override
  String get terms_agree => 'Aceptar';

  @override
  String get report_noEmailApp =>
      'No hay ninguna app de correo para enviar la denuncia.';

  @override
  String get offlineMaps_fileMissing => 'Falta el archivo descargado';

  @override
  String get offlineMaps_checkFailed => 'El archivo no superó la comprobación';

  @override
  String get offlineMaps_notOnDrive => 'El archivo no está en la unidad';

  @override
  String get offlineMaps_copyFailed => 'No se pudo copiar desde la unidad';

  @override
  String get offlineMaps_couldNotCheck =>
      'No se pudo comprobar el archivo descargado';

  @override
  String get offlineMaps_noConnection => 'Sin conexión con el servidor';

  @override
  String get offlineMaps_storageOrNetworkError =>
      'Error de almacenamiento o de red';

  @override
  String get offlineMaps_badAddress => 'Dirección de descarga no válida';

  @override
  String get offlineMaps_resumeFailed =>
      'No se pudo continuar la descarga donde se detuvo';

  @override
  String get offlineMaps_unknownError => 'Error desconocido';

  @override
  String get offlineMaps_fileInstallFailed =>
      'No se pudo instalar el archivo descargado';

  @override
  String get healthRule_radioNameTitle =>
      'La radio aún tiene su nombre predeterminado';

  @override
  String get healthRule_radioNameWhy =>
      'Tu radio sigue usando su nombre predeterminado, una serie de letras y números, así que nadie sabe quién eres.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'La radio no usa un preajuste regional';

  @override
  String get healthRule_radioFrequencyWhy =>
      'Los ajustes de la radio no coinciden con ningún preajuste regional de la app. Si tu red local usa un preajuste, puede que no la oigas o que no te oigan.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'La radio sigue en su frecuencia de fábrica';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Fuera de la UE, el Reino Unido y Suiza, elige el preajuste de tu región para oír tu red local y que te oigan. Si esto ya coincide con tu red local, toca «No volver a mostrar».';

  @override
  String get healthRule_radioPositionTitle => 'La radio no tiene posición';

  @override
  String get healthRule_radioGpsTitle => 'El GPS está desactivado';

  @override
  String get healthRule_radioGpsFix => 'Activar el GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Agregar usuarios automáticamente está desactivado';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'Las personas que oyes no se guardan en tu radio, y solo puede leer mensajes directos de contactos guardados. Alguien nuevo no puede contactarte hasta que lo agregues.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Activar agregar usuarios automáticamente.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Agregar repetidores automáticamente está activado';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Cada repetidor que oyes ocupa un lugar en la lista de contactos limitada de la radio y deja menos espacio para personas. La app sigue mostrando los que oye, así que puedes agregar uno cuando lo necesites.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Desactivar agregar repetidores automáticamente.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Agregar servidores de sala automáticamente está activado';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Cada servidor de sala que oyes ocupa un lugar en la lista de contactos limitada de la radio y deja menos espacio para personas. La app sigue mostrando los que oye, así que puedes agregar los que uses.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Desactivar agregar servidores de sala automáticamente.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Agregar sensores automáticamente está activado';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Cada sensor que oyes ocupa un lugar en la lista de contactos limitada de la radio y deja menos espacio para personas. La app sigue mostrando los que oye, así que puedes agregar los que uses.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Desactivar agregar sensores automáticamente.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Sobrescribir el contacto más antiguo está desactivado';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Cuando la lista de contactos está llena, los contactos nuevos no se guardan. Este ajuste hace sitio reemplazando el contacto más antiguo que no es favorito. Un contacto reemplazado sale de tus chats cuando se leen sus mensajes, y estos se conservan. Responderle lo vuelve a agregar.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Activar sobrescribir el contacto más antiguo.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Esta radio está repitiendo el tráfico de otros';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'La repetición de cliente está activada. Una radio conectada a un teléfono que repite añade ruido a la red y gasta su batería más rápido.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'La radio usa códigos de repetidor de 1 byte';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'Pathfinder no puede aprender de códigos de 1 byte porque demasiados repetidores comparten el mismo, así que no funcionará bien. Cambia a códigos de 2 bytes. Los repetidores con firmware anterior a 1.14 no los reenvían.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Cambiar esta radio a códigos de repetidor de 2 bytes.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'El firmware de la radio es anterior a $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'El firmware más reciente corrige errores y añade funciones que esta app puede usar. Para actualizar hace falta una computadora con Chrome o Edge.';

  @override
  String get healthRule_firmwareFlasher => 'Abrir el actualizador de firmware';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Esta radio no puede retransmitir, así que el modo TRAX no funcionará';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'El modo TRAX necesita que la radio retransmita para el grupo, y eso requiere firmware 1.13 o más reciente. En el campo no hay internet para actualizarla, así que hazlo antes del viaje.';

  @override
  String get healthRule_radioClockTitle =>
      'El reloj de la radio está muy desajustado';

  @override
  String get healthRule_radioClockWhy =>
      'La radio pone su propia hora en sus anuncios y en cuándo oyó por última vez a cada contacto. Cuando el reloj está muy desajustado, otras radios pueden mostrar una hora equivocada para ti y pueden ignorar tus anuncios.';

  @override
  String get healthRule_radioClockFix =>
      'Poner en hora el reloj de la radio con este dispositivo.';

  @override
  String get healthRule_radioClockAhead =>
      'El reloj de la radio va adelantado respecto a este dispositivo. El firmware no atrasa un reloj, así que la app no puede corregirlo.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'La tabla de contactos está casi llena';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Cuando la lista de contactos de la radio está llena, no puede agregar a nadie nuevo a menos que sobrescriba el contacto más antiguo que no es favorito.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'El almacenamiento de la radio está casi lleno';

  @override
  String get healthRule_radioStorageFullWhy =>
      'La radio guarda los contactos y los ajustes en una pequeña memoria flash. Cuando se llena, guardar puede fallar.';

  @override
  String get healthRule_radioBatteryLowTitle =>
      'La batería de la radio está baja';

  @override
  String get healthRule_radioChannelsTitle =>
      'Las posiciones de canal necesitan atención';

  @override
  String get healthRule_radioChannelsWhy =>
      'Dos posiciones comparten una clave, una posición con clave no tiene nombre, o dos canales se ven iguales en el aire. Los detalles aparecen abajo.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Otra app parece estar usando esta radio';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Los mensajes y los ajustes pueden mezclarse. Cierra la otra app. Este aviso sigue hasta que vuelvas a conectar.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Los repetidores cercanos solo repiten mensajes con una región';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Los repetidores que respondieron últimamente a tu Discover no reenvían mensajes sin región, como Public. Pon tus canales en una región que ellos lleven: Configuración → Regiones las muestra.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'La región de un canal no se lleva por aquí';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Ningún repetidor que respondió últimamente a tu Discover lleva estas regiones, así que los mensajes de estos canales no pasan de las radios que están al alcance.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Descargas permitidas con datos móviles';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Descargar solo con Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Tema del mapa';

  @override
  String get healthRule_appMapThemeFix => 'Usar el tema claro del mapa.';

  @override
  String get healthRule_appNotificationsOffTitle =>
      'Las notificaciones están desactivadas';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'No sabrás de los mensajes nuevos a menos que la app esté abierta.';

  @override
  String get healthRule_appNotificationsOffFix => 'Activar las notificaciones.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Este dispositivo está bloqueando las notificaciones';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'Las notificaciones están activadas en MeshTrax, pero este dispositivo no permite todas, así que algunas o todas no aparecerán.';

  @override
  String get healthRule_appSosDndTitle =>
      'Las alertas SOS no atraviesan No molestar';

  @override
  String get healthRule_appSosDndWhy =>
      'Si alguien de tu grupo envía un SOS de noche mientras este teléfono está en No molestar, el teléfono lo silencia o ni siquiera lo muestra, así que no te despertará. Permite que las alertas SOS se salten No molestar.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'El volumen de la alarma está apagado o bajo';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Una alerta SOS suena con el volumen de alarma de este teléfono, el que usa su despertador, no con el del timbre ni el multimedia. Si está apagado o bajo, un SOS de noche puede no despertarte.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'Las notificaciones de mensajes directos están desactivadas';

  @override
  String get healthRule_appNotifyDmWhy =>
      'No sabrás que alguien te envió un mensaje directo a menos que la app esté abierta.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Activar las notificaciones de mensajes directos.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'Las notificaciones de mensajes de canal están desactivadas';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'No sabrás de los mensajes nuevos en tus canales a menos que la app esté abierta. Si un canal tiene demasiado movimiento, silencia ese canal.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Activar las notificaciones de mensajes de canal.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'Las notificaciones de menciones están desactivadas';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'No sabrás cuándo alguien te menciona o te responde. Con ellas activadas, te enteras incluso en los canales que silenciaste.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Activar las notificaciones de menciones.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'Las notificaciones de anuncios están activadas';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Recibes una notificación cada vez que se oye una radio o un repetidor nuevo, y en una red con mucho tráfico se acumulan rápido.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Desactivar las notificaciones de anuncios.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'El canal Public te envía notificaciones';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Todos en la red pueden publicar en Public, así que puede notificarte a menudo. Siléncialo y deja activadas las notificaciones de menciones: seguirás sabiendo cuándo alguien te habla o habla de ti.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Silenciar el canal Public.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'El rastreo de mensajes está desactivado';

  @override
  String get healthRule_appMessageTracingFix =>
      'Activar el rastreo de mensajes.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'Los mensajes directos tienen muy pocos intentos';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Con menos de 4 intentos, un mensaje directo tiene un intento por una ruta antes de que la app lo envíe por inundación a toda la red. Con 4 o 5, puede tener primero un segundo intento por una ruta, si la app tiene una que probar, así que más mensajes llegan sin inundación. Si no, el intento extra va por inundación.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Poner los intentos de mensajes directos en 4.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Reintentos de mensajes de canal';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Poner los reintentos de mensajes de canal en 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Dar más intentos a los mensajes de canal no oídos';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Cuando tu radio no oye a ningún repetidor reenviar un mensaje de canal, MeshTrax lo vuelve a enviar como mucho una vez. Con «Comprobar envíos con observadores» activado, primero pregunta al servidor de observadores y nunca reenvía un mensaje que un observador oyó, así que los intentos extra solo van a mensajes que de verdad no salieron. «Corregir» pone los reintentos de canal en 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Poner los reintentos de mensajes de canal en 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Los chats nuevos no se marcan como favoritos';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Cuando la lista de contactos está llena, la radio puede sobrescribir un contacto que no es favorito. Marcar a las personas como favoritas al empezar un chat las mantiene en la radio.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Marcar automáticamente los chats nuevos como favoritos.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'Los chats se abren en el último mensaje';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Un chat con mensajes sin leer se abre en el más reciente, así que puedes perderte los anteriores. Saltar al más antiguo sin leer te lleva al primero que no has leído.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Activar saltar al más antiguo sin leer.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Todos los remitentes del canal comparten un color de nombre';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Dar a cada remitente su propio color hace más fácil ver quién dijo qué en un canal con mucho movimiento.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Activar los nombres de remitente en color.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'El formato de texto está desactivado';

  @override
  String get healthRule_appTextFormattingWhy =>
      'Los mensajes muestran los caracteres sin procesar, como **negrita**, en lugar del formato que representan.';

  @override
  String get healthRule_appTextFormattingFix => 'Activar el formato de texto.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'La conexión automática a la última radio está desactivada';

  @override
  String get healthRule_appAutoConnectFix =>
      'Activar la conexión automática a la última radio.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Los contactos se descargan completos en cada conexión';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Cada vez que la app se conecta, descarga toda tu lista de contactos, lo que puede tardar 25 segundos con unos cientos de contactos. La sincronización incremental pide solo lo que cambió, así que reconectar es mucho más rápido.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Activar la sincronización incremental de contactos.';

  @override
  String get healthRule_appPathfinderTitle => 'Pathfinder está desactivado';

  @override
  String get healthRule_appPathfinderWhy =>
      'Tu radio recuerda una ruta a cada contacto e inunda toda la red cuando esa ruta falla. Pathfinder aprende rutas de todo lo que oye la radio, prueba primero las mejores y solo inunda como último recurso. Necesita unas horas de escucha antes de ayudar, y hasta que aprende una ruta, los mensajes a ese contacto van por inundación.';

  @override
  String get healthRule_appPathfinderFix => 'Activar Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'El registro de depuración de la app está activado';

  @override
  String get healthRule_appDebugLogWhy =>
      'El registro de depuración guarda hasta 20.000 líneas, en memoria y en un archivo. Desactívalo salvo que estés buscando un problema.';

  @override
  String get healthRule_appDebugLogFix =>
      'Desactivar el registro de depuración.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Tu teléfono puede poner MeshTrax en reposo';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Este teléfono puede detener apps en segundo plano para ahorrar batería, lo que corta la conexión con tu radio. Los mensajes pueden dejar de llegar con la pantalla apagada.';
}
