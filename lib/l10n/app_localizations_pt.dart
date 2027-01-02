// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get tray_photo => 'Foto';

  @override
  String get photo_settingsTitle => 'Fotos';

  @override
  String photo_enableHint(String size) {
    return 'Envie e veja fotos pelo rádio. Requer o modelo de fotos de $size neste celular.';
  }

  @override
  String photo_sendTitle(String channel) {
    return 'Foto para $channel';
  }

  @override
  String get photo_squareIntro =>
      'Escolha uma foto e depois o quadrado a enviar.';

  @override
  String get photo_takePhoto => 'Tirar uma foto';

  @override
  String get photo_choosePhoto => 'Escolher uma foto';

  @override
  String get photo_chooseAnother => 'Escolher outra foto';

  @override
  String get photo_cropHint =>
      'Mova e ajuste o zoom até que o que importa preencha o quadrado.';

  @override
  String get photo_preview => 'Prévia';

  @override
  String get photo_changeCrop => 'Alterar recorte';

  @override
  String get photo_checkingAndCoding => 'Verificando e codificando a foto…';

  @override
  String get photo_modelMissing =>
      'O modelo de fotos não está neste dispositivo. Ative Fotos em Configurações do App, Mensagens, para baixá-lo.';

  @override
  String get photo_previewNoMemory =>
      'Não há memória suficiente aqui para mostrar o que os outros vão ver. Você ainda pode enviá-la.';

  @override
  String get photo_rebuildingPreview =>
      'Reconstruindo o que os outros vão ver… cerca de 20 segundos';

  @override
  String photo_prepareFailed(String error) {
    return 'Não foi possível preparar a foto: $error';
  }

  @override
  String get photo_flaggedNotSent =>
      'Esta foto não pode ser enviada: a verificação de segurança a sinalizou.';

  @override
  String get photo_tagTitle => 'Etiqueta (opcional)';

  @override
  String get photo_blurFaces => 'Desfocar rostos';

  @override
  String photo_facesBlurred(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rostos desfocados',
      one: '1 rosto desfocado',
    );
    return '$_temp0';
  }

  @override
  String photo_facesDarkened(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count rostos cobertos de cinza: desfocada, a foto não passou na verificação de segurança',
      one: '1 rosto coberto de cinza: desfocada, a foto não passou na verificação de segurança',
    );
    return '$_temp0';
  }

  @override
  String get photo_includePosition => 'Incluir localização';

  @override
  String get photo_noPosition => 'Seu rádio não tem localização';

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
    return '$position, com precisão de cerca de $distance';
  }

  @override
  String get photo_zeroHop => 'Zero saltos';

  @override
  String get photo_subjectOnly => 'Só o que importa';

  @override
  String get photo_autoCrop => 'Recorte automático';

  @override
  String get photo_tapWhatMatters =>
      'Toque no que importa. Toque em outras coisas para adicioná-las.';

  @override
  String get photo_outlining => 'Contornando…';

  @override
  String get photo_clearTaps => 'Limpar';

  @override
  String get photo_nothingThere =>
      'Nada para contornar aí. Toque no meio do que você quer.';

  @override
  String get photo_zeroHopNearbyOnly => 'Este canal está em \"Só perto\"';

  @override
  String get photo_repairPacket => 'Pacote de reparo';

  @override
  String photo_sendFigures(int packets, String sendTime) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pacotes',
      one: '1 pacote',
    );
    return '$_temp0 · cerca de $sendTime para enviar';
  }

  @override
  String photo_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String photo_blockedWaitRepeaters(int packets, int gap, int minutes) {
    return 'Nas frequências do MeshCore, um rádio envia uma foto por repetidores a cada $gap minutos. Você pode enviar outra por repetidores em $minutes min, ou uma com zero saltos agora.';
  }

  @override
  String get photo_send => 'Enviar';

  @override
  String get photo_sending => 'Enviando…';

  @override
  String photo_sendingPacket(int sent, int total) {
    return 'Pacote $sent de $total';
  }

  @override
  String photo_sendingRepairPacket(int sent, int total) {
    return 'Pacote $sent de $total (reparo)';
  }

  @override
  String photo_sendingPacketAgain(int sent, int total) {
    return 'Pacote $sent de $total de novo';
  }

  @override
  String photo_askingObservers(int sent, int total) {
    return 'Pacote $sent de $total: perguntando aos observadores';
  }

  @override
  String photo_waitingForHearer(int sent, int total) {
    return 'Pacote $sent de $total: aguardando um repetidor que ouça este rádio';
  }

  @override
  String photo_waitTitle(int minutes) {
    return 'Próxima foto por repetidores em $minutes min';
  }

  @override
  String photo_waitBody(int packets, int gap) {
    return 'Nas frequências do MeshCore, as fotos dividem o ar com todos: depois de uma foto de $packets pacotes por repetidores, a próxima espera $gap minutos. Uma foto com zero saltos só chega aos rádios perto de você, e pode ir agora.';
  }

  @override
  String get photo_zeroHopWaiting =>
      'As fotos por repetidores esperam após a sua última';

  @override
  String photo_getPhotosHint(String size) {
    return 'Para vê-la, este celular precisa do modelo de fotos: $size.';
  }

  @override
  String get photo_photosOffHint => 'As fotos estão desligadas neste celular.';

  @override
  String get photo_getPhotos => 'Ativar fotos';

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
  String get photo_getPhotosTitle => 'Ativar fotos?';

  @override
  String photo_getPhotosBody(String size) {
    return 'O MeshTrax baixa o modelo de fotos, $size, para poder mostrar as fotos que você recebe. Mantenha o MeshTrax aberto até terminar; o progresso também aparece em Configurações do App, Mensagens, Fotos.';
  }

  @override
  String get photo_getPhotosWifi => 'O download espera o Wi‑Fi.';

  @override
  String photo_receivingFacts(String id, int got, int total) {
    return '$id · $got de $total pacotes';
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
  String get photo_askForRest => 'Pedir o resto';

  @override
  String photo_askIn(String time) {
    return 'Pedir em $time';
  }

  @override
  String photo_askedFor(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pacotes pedidos',
      one: '1 pacote pedido',
    );
    return '$_temp0';
  }

  @override
  String get photo_asking => 'Pedindo…';

  @override
  String get photo_othersAsked => 'Alguém pediu; aguardando';

  @override
  String get photo_askFailed => 'Não foi possível pedir o resto';

  @override
  String get photo_waitingToSend => 'Aguardando envio';

  @override
  String photo_passedOnSome(int heard, int total) {
    return 'Enviada · os repetidores retransmitiram $heard de $total pacotes';
  }

  @override
  String get photo_stopSending => 'Parar o envio';

  @override
  String get photo_sendStopped => 'Envio interrompido';

  @override
  String photo_notSent(String error) {
    return 'Não enviada: $error';
  }

  @override
  String get photo_errorNotConnected => 'não conectado a um rádio';

  @override
  String get photo_errorNoAnswer => 'o rádio não respondeu';

  @override
  String get photo_errorUnheard => 'nenhum repetidor ouviu este rádio';

  @override
  String photo_errorRefused(int code) {
    return 'o rádio recusou um pacote (erro $code)';
  }

  @override
  String get photo_confirmTitle => 'Enviar foto';

  @override
  String photo_openChannelTitle(String channel) {
    return 'Fotos em $channel';
  }

  @override
  String get photo_openChannelNotEveryone =>
      'A maioria das pessoas aqui não vai vê-la: só o MeshTrax mostra fotos.';

  @override
  String photo_openChannelAirtime(String airtime, int messages) {
    return 'Esta foto ocupa $airtime no ar, o mesmo que $messages mensagens de texto.';
  }

  @override
  String get photo_openChannelRepeaters =>
      'Cada repetidor que a retransmite envia tudo de novo, numa frequência que todos ao seu redor compartilham.';

  @override
  String get photo_openChannelBetter =>
      'Melhor: zero saltos quando as pessoas estão perto, ou um canal privado com quem quer fotos. Recorte bem justo: uma imagem mais simples tem menos pacotes.';

  @override
  String get photo_dontShowAgain => 'Não mostrar novamente';

  @override
  String photo_confirmAirtime(int packets, String airtime, int messages) {
    return '$packets pacotes, $airtime no ar: o mesmo que $messages mensagens de texto.';
  }

  @override
  String photo_confirmOpenChannel(String channel) {
    return 'Qualquer pessoa em $channel que use o MeshTrax pode vê-la. Outros apps não mostram fotos.';
  }

  @override
  String get photo_confirmFlood => 'Cada repetidor que a ouve a envia de novo.';

  @override
  String get photo_confirmZeroHop =>
      'Zero saltos: só os rádios ao alcance direto a recebem.';

  @override
  String get photo_label => 'Reconstruída por IA';

  @override
  String get photo_tapToView => 'Toque para ver';

  @override
  String get photo_enhance => 'Melhorar 4×';

  @override
  String get photo_enhancing => 'Melhorando…';

  @override
  String get photo_save => 'Salvar';

  @override
  String get photo_saved => 'Salva nas suas fotos';

  @override
  String get photo_saveFailed => 'Não foi possível salvar a foto.';

  @override
  String get photo_details => 'Sobre esta foto';

  @override
  String photo_caption(int bytes) {
    return 'Reconstruída por um modelo de IA a partir de $bytes bytes. Os detalhes finos são gerados, não enviados: placas e textos não chegam. Não é um registro do que havia lá.';
  }

  @override
  String get photo_enlargedNote =>
      'Melhorada 4× neste celular: detalhes finos podem ter sido inventados.';

  @override
  String get photo_enlargeNoMemory =>
      'Não há memória livre suficiente para ampliá-la agora. Feche outros apps e tente de novo.';

  @override
  String get photo_enlargeFlagged =>
      'A imagem ampliada não passou na verificação de segurança, por isso não é mostrada.';

  @override
  String get photo_enlargeFailed => 'Não foi possível ampliar a foto.';

  @override
  String get photo_enlargeAutomatically => 'Ampliar as fotos automaticamente';

  @override
  String get photo_enlargeAutomaticallyHint =>
      'Desligado: toque em uma foto em tela cheia para ampliá-la 4×. Ligado: ela é ampliada ao abrir.';

  @override
  String get photo_liftWaits => 'Emergência: sem espera entre fotos';

  @override
  String get photo_liftWaitsHint =>
      'Por uma hora, suas fotos vão por repetidores sem a espera após a última. Depois a espera volta.';

  @override
  String photo_liftWaitsLeft(int minutes) {
    return 'Ligado: mais $minutes min, depois a espera volta';
  }

  @override
  String get photo_liftWaitsTitle => 'Suspender a espera entre fotos?';

  @override
  String get photo_liftWaitsBody =>
      'Nas frequências do MeshCore, as fotos dividem o ar com todos, e a espera entre elas o mantém livre para as mensagens. Suspenda-a só numa emergência: na próxima hora, suas fotos vão por repetidores sem esperar. Depois a espera volta.';

  @override
  String get photo_liftWaitsOn => 'Ligar';

  @override
  String get photo_rebuilding => 'Reconstruindo… cerca de 20 s';

  @override
  String get photo_hiddenFlagged =>
      'Imagem oculta: sinalizada como inapropriada';

  @override
  String get photo_hiddenReported => 'Foto oculta: você a denunciou';

  @override
  String get photo_noMemory =>
      'Não há memória suficiente para reconstruir esta foto agora. Feche outros apps ou reinicie o MeshTrax e tente de novo.';

  @override
  String get photo_rebuildFailed => 'Não foi possível reconstruir esta foto.';

  @override
  String get photo_report => 'Denunciar';

  @override
  String photo_block(String name) {
    return 'Bloquear $name';
  }

  @override
  String photo_blockedSender(String name) {
    return 'Você bloqueou $name';
  }

  @override
  String get photo_reportTitle => 'Denunciar esta foto';

  @override
  String get photo_reportBody =>
      'A foto é ocultada neste celular na hora, para sempre, e uma denúncia vai do app para o desenvolvedor do MeshTrax, agora ou quando houver internet. Nada mais do seu celular é enviado.';

  @override
  String get photo_reportInclude => 'Incluir a foto';

  @override
  String get photo_reportIncludeHint =>
      'O código dela, algumas centenas de bytes, a partir do qual ela pode ser reconstruída. Não a imagem em si.';

  @override
  String get photo_reportReason => 'Qual é o problema? (opcional)';

  @override
  String get photo_reportedSent =>
      'Foto ocultada, e a denúncia foi enviada. Obrigado.';

  @override
  String get photo_reportedQueued =>
      'Foto ocultada. A denúncia será enviada quando houver internet.';

  @override
  String photo_reportPending(String name) {
    return 'Denúncia de foto: $name';
  }

  @override
  String get photo_reportPendingHint => 'Aguardando internet para enviar';

  @override
  String get photo_reportStillWaiting =>
      'Ainda sem internet. Ela será enviada mais tarde.';

  @override
  String get photo_autoRebuild =>
      'Reconstruir automaticamente as fotos recebidas';

  @override
  String get photo_autoRebuildHint =>
      'Desligado: toque em uma foto para reconstruí-la. Ligado: cada foto é reconstruída assim que chega, enquanto o MeshTrax estiver aberto e o celular tiver memória.';

  @override
  String get photo_modelTitle => 'Modelo de fotos';

  @override
  String photo_modelProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String get photo_modelChecking => 'Verificando o download…';

  @override
  String get photo_modelRetrying => 'Tentando de novo…';

  @override
  String get photo_modelPaused => 'Pausado';

  @override
  String get photo_modelWaitingWifi =>
      'Aguardando: os downloads esperam o Wi‑Fi';

  @override
  String get photo_modelWaiting => 'Aguardando…';

  @override
  String photo_modelInstalled(String size) {
    return 'Neste dispositivo ($size)';
  }

  @override
  String photo_modelFailed(String error) {
    return 'Falha no download: $error';
  }

  @override
  String get photo_modelNoReason => 'nenhum motivo informado';

  @override
  String photo_modelNeeded(String size) {
    return 'Necessário para enviar e reconstruir fotos: $size';
  }

  @override
  String get photo_keepOpen =>
      'Mantenha o MeshTrax aberto até o download terminar. O progresso também aparece em Mapas offline.';

  @override
  String photo_licencesLink(String poweredBy) {
    return '$poweredBy · Licenças';
  }

  @override
  String get photo_cancelDownload => 'Cancelar download';

  @override
  String get photo_downloadModel => 'Baixar o modelo de fotos';

  @override
  String get photo_tryAgain => 'Tentar novamente';

  @override
  String get photo_deleteModel => 'Excluir o modelo de fotos';

  @override
  String get photo_downloadLicences => 'Baixar os textos das licenças';

  @override
  String get photo_deleteModelTitle => 'Excluir o modelo de fotos?';

  @override
  String photo_deleteModelBody(String size) {
    return 'Não será possível enviar nem reconstruir fotos até que ele seja baixado de novo ($size).';
  }

  @override
  String get photo_keep => 'Manter';

  @override
  String photo_downloadName(int index, int count) {
    return 'Modelo de fotos ($index de $count)';
  }

  @override
  String photo_downloadLicenceName(int index, int count) {
    return 'Licença do modelo de fotos ($index de $count)';
  }

  @override
  String get photo_licencesTitle => 'Licenças do modelo de fotos';

  @override
  String get photo_licencesIntro =>
      'O modelo que reconstrói as fotos é baseado no SD-Turbo da Stability AI, com o codec de imagem AEIC e o decodificador do AdcSR; a verificação de segurança usa um classificador de imagens baseado no SwiftFormer. Estes são o aviso e as licenças que os acompanham.';

  @override
  String get photo_licencesMissing =>
      'Os textos das licenças são baixados com o modelo de fotos.';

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
    return '📷 Foto $id incompleta: $got de $total pacotes';
  }

  @override
  String get photo_incompleteTitle => 'Foto incompleta';

  @override
  String photo_unreadable(String id) {
    return '📷 Foto $id ilegível';
  }

  @override
  String photo_needsNewer(String id) {
    return '📷 Foto $id: requer um MeshTrax mais recente';
  }

  @override
  String photo_unknownSender(String id) {
    return 'Nó $id';
  }

  @override
  String get photo_chatPhoto => '📷 Foto';

  @override
  String get photo_cameraDenied =>
      'O MeshTrax não pode usar a câmera. Você pode permitir isso nas configurações do celular.';

  @override
  String photo_pickFailed(String error) {
    return 'Sem foto: $error';
  }

  @override
  String get appTitle => 'MeshTrax';

  @override
  String get nav_chats => 'Conversas';

  @override
  String get chats_title => 'Conversas';

  @override
  String get newChat_title => 'Selecionar contato';

  @override
  String newChat_contactCount(int count) {
    return '$count contatos';
  }

  @override
  String get newChat_myContacts => 'Meus contatos';

  @override
  String get newChat_discovered => 'Descobertos';

  @override
  String get repeaters_title => 'Gerenciar repetidores';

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
  String get repeaters_deleteTitle => 'Excluir repetidores';

  @override
  String get repeaters_olderThan => 'Mais antigos que';

  @override
  String get repeaters_anyAge => 'Qualquer idade';

  @override
  String repeaters_age(int hours, int days) {
    return '$hours h ($days dias)';
  }

  @override
  String get repeaters_favoritesKept => 'Os favoritos são mantidos.';

  @override
  String repeaters_deleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetidores excluídos',
      one: '1 repetidor excluído',
    );
    return '$_temp0';
  }

  @override
  String get nav_contacts => 'Contactos';

  @override
  String get nav_channels => 'Canais';

  @override
  String get nav_map => 'Mapa';

  @override
  String get common_cancel => 'Cancelar';

  @override
  String get common_syncing_device_info =>
      'Lendo informações do dispositivo...';

  @override
  String get common_syncing_contacts => 'Lendo contatos...';

  @override
  String get common_syncing_channels => 'Lendo canais...';

  @override
  String get common_syncing_messages => 'Lendo mensagens...';

  @override
  String get common_ok => 'OK';

  @override
  String get common_experimental => 'EXPERIMENTAL';

  @override
  String get common_connect => 'Conectar';

  @override
  String get common_unknownDevice => 'Dispositivo Desconhecido';

  @override
  String get common_save => 'Salvar';

  @override
  String get common_delete => 'Excluir';

  @override
  String get common_deleteAll => 'Excluir Tudo';

  @override
  String get common_close => 'Fechar';

  @override
  String get common_edit => 'Editar';

  @override
  String get common_add => 'Adicionar';

  @override
  String get common_settings => 'Configurações';

  @override
  String get common_disconnect => 'Desconectar';

  @override
  String get common_connected => 'Conectado';

  @override
  String get common_disconnected => 'Desconectado';

  @override
  String get common_connectionLost => 'Conexão perdida. Reconectando...';

  @override
  String get common_reconnecting => 'Reconectando...';

  @override
  String get common_create => 'Criar';

  @override
  String get common_continue => 'Continuar';

  @override
  String get common_share => 'Compartilhar';

  @override
  String get common_copy => 'Copiar';

  @override
  String get common_retry => 'Tentar novamente';

  @override
  String get common_hide => 'Esconder';

  @override
  String get common_remove => 'Remover';

  @override
  String get common_enable => 'Ativar';

  @override
  String get common_disable => 'Desativar';

  @override
  String get common_reboot => 'Reiniciar';

  @override
  String get common_loading => 'Carregando...';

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
  String get tcpScreenTitle => 'Estabelecer conexão via TCP';

  @override
  String get tcpHostLabel => 'Endereço IP';

  @override
  String get tcpHostHint => '192.168.40.10';

  @override
  String get tcpPortLabel => 'Porta';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpStatus_notConnected => 'Insira o endereço final e conecte-se.';

  @override
  String tcpStatus_connectingTo(String endpoint) {
    return 'Conectando a $endpoint...';
  }

  @override
  String get tcpErrorHostRequired => 'É necessário fornecer um endereço IP.';

  @override
  String get tcpErrorPortInvalid =>
      'O valor do porto deve estar entre 1 e 65535.';

  @override
  String get tcpErrorUnsupported =>
      'O protocolo TCP não é suportado nesta plataforma.';

  @override
  String get tcpErrorTimedOut => 'A conexão TCP expirou.';

  @override
  String tcpConnectionFailed(String error) {
    return 'Falha na conexão TCP: $error';
  }

  @override
  String get usbScreenTitle => 'Conecte via USB';

  @override
  String get usbScreenSubtitle =>
      'Selecione um dispositivo serial detectado e conecte-o diretamente ao seu nó MeshCore.';

  @override
  String get usbScreenStatus => 'Selecione um dispositivo USB';

  @override
  String get usbScreenNote =>
      'A comunicação serial via USB está ativa em dispositivos Android e plataformas de desktop compatíveis.';

  @override
  String get usbScreenEmptyState =>
      'Nenhum dispositivo USB encontrado. Conecte um e atualize.';

  @override
  String get usbErrorPermissionDenied =>
      'A permissão para acesso via USB foi negada.';

  @override
  String get usbErrorDeviceMissing =>
      'O dispositivo USB selecionado não está mais disponível.';

  @override
  String get usbErrorInvalidPort => 'Selecione um dispositivo USB válido.';

  @override
  String get usbErrorBusy =>
      'Já existe uma solicitação de conexão USB em andamento.';

  @override
  String get usbErrorNotConnected => 'Não há nenhum dispositivo USB conectado.';

  @override
  String get usbErrorOpenFailed =>
      'Não foi possível abrir o dispositivo USB selecionado.';

  @override
  String get usbErrorConnectFailed =>
      'Não foi possível conectar ao dispositivo USB selecionado.';

  @override
  String get usbErrorUnsupported =>
      'A comunicação serial via USB não é suportada nesta plataforma.';

  @override
  String get usbErrorNativeLibraryMissing =>
      'Esta versão está sem a biblioteca serial USB, então os dispositivos USB não podem ser abertos. Reinstale o MeshTrax ou informe que esta versão está com defeito.';

  @override
  String get usbErrorBrowserUnsupported =>
      'Este navegador não é compatível com Web Serial. Use o Chrome ou o Edge via HTTPS (ou localhost).';

  @override
  String get usbErrorAlreadyActive => 'A conexão USB já está ativa.';

  @override
  String get usbErrorNoDeviceSelected =>
      'Nenhum dispositivo USB foi selecionado.';

  @override
  String get usbErrorPortClosed => 'A conexão USB não está ativa.';

  @override
  String get usbErrorConnectTimedOut =>
      'A conexão expirou. Verifique se o dispositivo possui o firmware USB Companion.';

  @override
  String get usbFallbackDeviceName => 'Dispositivo serial USB';

  @override
  String get usbStatus_notConnected => 'Selecione um dispositivo USB';

  @override
  String get usbStatus_connecting => 'Conectando ao dispositivo USB...';

  @override
  String get usbStatus_searching => 'Procurando por dispositivos USB...';

  @override
  String usbConnectionFailed(String error) {
    return 'Falha na conexão USB: $error';
  }

  @override
  String get scanner_scanning => 'Procurando por dispositivos...';

  @override
  String get scanner_connecting => 'Conectando...';

  @override
  String get scanner_disconnecting => 'Desconectando...';

  @override
  String get scanner_notConnected => 'Não está conectado';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Conectado a $deviceName';
  }

  @override
  String get scanner_showAllDevices =>
      'Mostrar todos os dispositivos Bluetooth';

  @override
  String get scanner_showMeshCoreOnly => 'Mostrar só rádios MeshCore';

  @override
  String get scanner_radioNotResponding =>
      'O rádio não está respondendo. Talvez seja preciso pareá-lo: abra as configurações de Bluetooth, adicione o rádio e digite o PIN dele, depois tente de novo.';

  @override
  String get scanner_pairingFailed =>
      'O pareamento Bluetooth foi cancelado ou falhou. Verifique se nada mais (como seu celular) está conectado ao rádio, depois tente de novo e digite o PIN dele.';

  @override
  String scanner_connectionFailed(String error) {
    return 'Falha na conexão: $error';
  }

  @override
  String get scanner_stop => 'Pare';

  @override
  String get scanner_scan => 'Digitalizar';

  @override
  String get scanner_scanFromImage => 'Escanear de uma imagem';

  @override
  String get scanner_noQrFoundInImage =>
      'Nenhum código QR válido encontrado na imagem';

  @override
  String get scanner_bluetoothOff => 'Bluetooth está desativado';

  @override
  String get scanner_bluetoothOffMessage =>
      'Por favor, ative o Bluetooth para escanear por dispositivos.';

  @override
  String get scanner_chromeRequired => 'Navegador Chrome necessário';

  @override
  String get scanner_chromeRequiredMessage =>
      'Esta aplicação web requer o Google Chrome ou um navegador baseado no Chromium para suporte de Bluetooth.';

  @override
  String get scanner_enableBluetooth => 'Ative o Bluetooth';

  @override
  String get device_quickSwitch => 'Mudar rapidamente';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get healthCheck_title => 'Verificação de estado';

  @override
  String get healthCheck_subtitle =>
      'Verificar as configurações do app e do rádio';

  @override
  String get healthCheck_running => 'Verificando as configurações…';

  @override
  String get healthCheck_waitingForSync =>
      'O rádio ainda está sincronizando. A verificação começará quando ele terminar.';

  @override
  String get healthCheck_noRadio =>
      'Nenhum rádio conectado, então as configurações do rádio não foram verificadas.';

  @override
  String get healthCheck_partial =>
      'Não foi possível ler algumas configurações do rádio, então estes resultados podem estar desatualizados. Verifique novamente em instantes.';

  @override
  String get healthCheck_allClear => 'Está tudo bem.';

  @override
  String get healthCheck_problems => 'Problemas';

  @override
  String get healthCheck_suggestions => 'Sugestões';

  @override
  String get healthCheck_tips => 'Dicas';

  @override
  String healthCheck_passed(int count) {
    return 'Verificações aprovadas: $count';
  }

  @override
  String get healthCheck_runAgain => 'Verificar novamente';

  @override
  String get healthCheck_fix => 'Corrigir';

  @override
  String get healthCheck_fixFailed =>
      'A alteração não foi aplicada. Verifique a conexão com o rádio e tente novamente.';

  @override
  String get healthCheck_openFailed =>
      'Não foi possível abrir essa página de configurações. Altere isso nas configurações do seu dispositivo.';

  @override
  String get healthCheck_hide => 'Não mostrar novamente';

  @override
  String healthCheck_showHidden(int count) {
    return 'Mostrar avisos ocultos: $count';
  }

  @override
  String healthCheck_fixAll(int count) {
    return 'Corrigir tudo ($count)';
  }

  @override
  String get healthCheck_fixAllConfirm => 'Fazer estas alterações?';

  @override
  String get healthCheck_promptTitle => 'Fazer uma verificação de estado?';

  @override
  String get healthCheck_promptBody =>
      'Veja o que pode funcionar melhor nas configurações do app e do rádio, incluindo formas de receber menos notificações.';

  @override
  String get healthCheck_promptBodyDesktop =>
      'Veja o que pode funcionar melhor nas configurações do app e do rádio.';

  @override
  String get healthCheck_promptRun => 'Verificar';

  @override
  String get healthCheck_promptLater => 'Agora não';

  @override
  String get settings_title => 'Configurações';

  @override
  String get trax_title => 'TRAX';

  @override
  String get trax_isOn => 'O modo TRAX está ligado';

  @override
  String get trax_isOff => 'O modo TRAX está desligado';

  @override
  String get trax_intro =>
      'Passa seu rádio para a frequência do grupo. A malha normal não ouve você até você sair.';

  @override
  String get trax_now => 'Agora';

  @override
  String get trax_inTrax => 'No modo TRAX';

  @override
  String get trax_repeatOn => '\"Repetição sem rede\" ligada';

  @override
  String get trax_savedNote => '\"Sair do TRAX\" restaura suas configurações.';

  @override
  String trax_until(String time) {
    return 'Até $time';
  }

  @override
  String get trax_noEnd => 'Defina o fim da viagem nas configurações do TRAX.';

  @override
  String get trax_tellsNot => 'Não avisa o grupo.';

  @override
  String get trax_noChannel =>
      'Escolha um canal da viagem nas configurações do TRAX, ou desligue \"Avisar o grupo\".';

  @override
  String get trax_trailhead =>
      'Mude no ponto de partida, quando o rádio tiver posição GPS.';

  @override
  String get trax_settings => 'Configurações do TRAX';

  @override
  String get trax_switch => 'Mudar para TRAX';

  @override
  String trax_heard(int count, String names) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ouvidos no TRAX ($count): $names',
      zero: 'Ninguém ouvido no TRAX ainda',
    );
    return '$_temp0';
  }

  @override
  String get trax_checkAgain => 'Verificar de novo';

  @override
  String get trax_noSaved =>
      'Nenhuma configuração salva neste telefone: \"Sair do TRAX\" pergunta para qual predefinição voltar.';

  @override
  String get trax_leave => 'Sair do TRAX';

  @override
  String get trax_unsupported =>
      'O firmware deste rádio não consegue retransmitir para outros. Atualize-o para usar o modo TRAX.';

  @override
  String get trax_stepTelling => 'Avisando o grupo…';

  @override
  String get trax_stepSwitching => 'Mudando…';

  @override
  String get trax_stepChecking => 'Enviando a verificação do grupo…';

  @override
  String get trax_stepLeaving => 'Saindo…';

  @override
  String get trax_errorBusy =>
      'O rádio ainda está ocupado. Tente de novo em instantes.';

  @override
  String get trax_errorRefused =>
      'O rádio não aceitou as configurações. Nada mudou.';

  @override
  String trax_errorNotAllowed(String mhz) {
    return 'Este rádio não consegue retransmitir em $mhz MHz.';
  }

  @override
  String get trax_unconfirmed =>
      'Mensagem TRAX não confirmada. Avise o grupo de outra forma.';

  @override
  String get trax_preset => 'Predefinição';

  @override
  String get trax_presetMesh => 'A da malha';

  @override
  String get trax_presetLongRange => 'Longo alcance';

  @override
  String get trax_presetLongRangeHint =>
      'Alcança um pouco mais; as mensagens levam ~3× mais tempo.';

  @override
  String get trax_tripChannel => 'Canal da viagem';

  @override
  String get trax_tripChannelHint => 'Somente canais privados';

  @override
  String get trax_none => 'Nenhum';

  @override
  String get trax_tripEnds => 'Fim da viagem';

  @override
  String get trax_notSet => 'Não definido';

  @override
  String get trax_tellGroup => 'Avisar o grupo';

  @override
  String get trax_tellGroupHint =>
      'Publica no canal da viagem; os outros acompanham com um toque.';

  @override
  String get trax_keepTrack => 'Manter meu rastro';

  @override
  String get trax_keepTrackHint =>
      'Até onde a sua linha volta no tempo, para você e para a viagem. As partes mais antigas são excluídas em todos os telefones.';

  @override
  String trax_keepTrackHours(int hours) {
    return '$hours horas';
  }

  @override
  String get trax_keepTrackWeek => '1 semana';

  @override
  String get trax_icon => 'Seu ícone';

  @override
  String get trax_iconHint => 'Como a viagem vê você no mapa.';

  @override
  String get trax_iconHike => 'Caminhada';

  @override
  String get trax_iconVehicle => 'Veículo';

  @override
  String get trax_iconBoat => 'Barco';

  @override
  String get trax_iconMotorcycle => 'Moto';

  @override
  String get trax_iconBicycle => 'Bicicleta';

  @override
  String get trax_iconAircraft => 'Aeronave';

  @override
  String get trax_iconCamp => 'Acampamento';

  @override
  String trax_followBody(String name, String time) {
    return '$name mudou para o modo TRAX até $time. Mudar também?';
  }

  @override
  String trax_followDetail(String settings) {
    return 'Passa seu rádio para $settings. A malha normal não ouve você até você sair.';
  }

  @override
  String get trax_switchToo => 'Mudar também';

  @override
  String get trax_notNow => 'Agora não';

  @override
  String trax_leaveBody(String name) {
    return '$name está saindo do modo TRAX. Sair também?';
  }

  @override
  String get trax_leaveToo => 'Sair também';

  @override
  String get trax_stillOn => 'Ainda no modo TRAX. Sair?';

  @override
  String get trax_pickPreset => 'Voltar para qual predefinição?';

  @override
  String get trax_pickPresetHint =>
      'Este telefone não tem configurações salvas para este rádio: outro telefone o mudou.';

  @override
  String trax_cardOn(String name) {
    return '$name mudou para o modo TRAX';
  }

  @override
  String trax_cardOff(String name) {
    return '$name está saindo do modo TRAX';
  }

  @override
  String get trax_cardYouOn => 'Você mudou para o modo TRAX';

  @override
  String get trax_cardYouOff => 'Você saiu do modo TRAX';

  @override
  String get trax_youreOn => 'Você está no TRAX';

  @override
  String get trax_ended => 'Encerrado';

  @override
  String get trax_notificationText =>
      'A malha normal não ouve você. Abra o MeshTrax para sair.';

  @override
  String get trax_endedTitle => 'Sua viagem terminou';

  @override
  String get trax_endedText =>
      'Ainda no modo TRAX: a malha normal não ouve você.';

  @override
  String get trip_members => 'Membros da viagem';

  @override
  String get trip_pickChannel =>
      'Escolha um canal da viagem: quem escrever nele é membro.';

  @override
  String get trip_noPosts => 'Ninguém escreveu no canal da viagem ainda.';

  @override
  String get trip_notContact => 'Não é um contato neste rádio';

  @override
  String get trip_canAsk => 'Pode perguntar ao seu rádio';

  @override
  String get trip_addMember => 'Adicionar um membro';

  @override
  String get trip_askMyRadio => 'Membros podem perguntar ao meu rádio';

  @override
  String get trip_askMyRadioHint =>
      'Onde ele está, e a bateria. Liga o GPS. Termina quando você sai do TRAX depois da viagem.';

  @override
  String trip_shareOff(String setting) {
    return '$setting está desligado: os membros não podem perguntar.';
  }

  @override
  String get trip_advertsHint =>
      'No modo TRAX. Qualquer pessoa no alcance pode lê-la.';

  @override
  String get trip_sosTitle => 'Fazer um SOS tocar mesmo no Não perturbe?';

  @override
  String trip_onTrax(int on, int total) {
    return '$on de $total no TRAX';
  }

  @override
  String trip_notHeardYet(String name) {
    return '$name: ainda não ouvido';
  }

  @override
  String trip_asking(String name) {
    return '$name: perguntando ao rádio…';
  }

  @override
  String trip_noAnswer(String name) {
    return '$name: sem resposta';
  }

  @override
  String trax_sendingEvery(String minutes) {
    return 'Sua localização vai para a viagem a cada $minutes min.';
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
      'O firmware deste rádio não consegue enviar sua localização para a viagem. Atualize-o.';

  @override
  String get trax_locationsNoChannel =>
      'Escolha um canal da viagem nas configurações do TRAX para compartilhar localizações.';

  @override
  String trax_memberNoLocation(String name) {
    return '$name: ainda sem localização';
  }

  @override
  String trax_updateToSee(String name) {
    return 'Atualize o MeshTrax para ver $name';
  }

  @override
  String get trax_updateToSeeSomeone =>
      'Atualize o MeshTrax para ver alguém desta viagem';

  @override
  String get trax_mayBeOld => 'pode estar desatualizada';

  @override
  String get trax_askTrack => 'Pedir rastro';

  @override
  String trax_trackAsked(String time) {
    return 'Rastro pedido às $time';
  }

  @override
  String get trax_group => 'Grupo TRAX';

  @override
  String get trax_tripChannelLocation =>
      'No modo TRAX, sua localização vai para este canal.';

  @override
  String get map_lastHeard => 'Última vez ouvido';

  @override
  String get map_fromYou => 'De você';

  @override
  String get map_heading => 'Rumo';

  @override
  String get map_speed => 'Velocidade';

  @override
  String get map_notMoving => 'Parado';

  @override
  String map_notMovingSince(String time, int minutes) {
    return 'desde $time ($minutes min)';
  }

  @override
  String map_stoppedFor(int minutes) {
    return 'Parado há $minutes min';
  }

  @override
  String get map_elevation => 'Altitude';

  @override
  String get map_radioBattery => 'Bateria do rádio';

  @override
  String get settings_deviceInfo => 'Informações do Dispositivo';

  @override
  String get settings_appSettings => 'Configurações do App';

  @override
  String get settings_appSettingsSubtitle =>
      'Notificações, mensagens e preferências de mapa';

  @override
  String get settings_nodeSettings => 'Configurações do Nó';

  @override
  String get settings_nodeName => 'Nome do Nó';

  @override
  String get settings_nodeNameNotSet => 'Não definido';

  @override
  String get settings_nodeNameHint => 'Insira o nome do nó';

  @override
  String get settings_nodeNameUpdated => 'Nome atualizado';

  @override
  String get blePin_title => 'PIN do Bluetooth';

  @override
  String get blePin_default => 'Padrão do rádio';

  @override
  String get blePin_defaultSubtitle =>
      'Aleatório na tela dele, ou 123456 se não tiver tela';

  @override
  String get blePin_fixed => 'PIN fixo';

  @override
  String get blePin_hint => '6 dígitos';

  @override
  String get blePin_noLeadingZero => 'Não pode começar com 0';

  @override
  String get blePin_rebootNote => 'O rádio o usa depois de reiniciar.';

  @override
  String get blePin_saved => 'PIN salvo. O rádio o usa depois de reiniciar.';

  @override
  String get blePin_failed => 'Não foi possível salvar o PIN';

  @override
  String get bleName_title => 'Nome Bluetooth';

  @override
  String get bleName_label => 'Nome';

  @override
  String get bleName_help =>
      'O nome que este rádio mostra quando você o procura por Bluetooth. Deixe vazio para usar o nome original do rádio. O rádio o usa depois de reiniciar. Um rádio com nome personalizado só aparece na busca com o botão de filtro ligado.';

  @override
  String get bleName_badChars => 'Um nome não pode ter [ ] \\ : , ? ou *';

  @override
  String get bleName_tooLong => 'Esse nome é longo demais';

  @override
  String get bleName_saved => 'Nome salvo. O rádio o usa depois de reiniciar.';

  @override
  String get bleName_failed => 'O rádio não aceitou o nome';

  @override
  String get buzzer_title => 'Bipe';

  @override
  String get buzzer_subtitle =>
      'O rádio apita quando chega uma mensagem enquanto nenhum app estiver conectado a ele';

  @override
  String get buzzer_failed => 'O rádio não mudou o bipe';

  @override
  String get settings_radioSettings => 'Configurações de Rádio';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frequência, potência, fator de espalhamento';

  @override
  String get settings_traxSettingsSubtitle =>
      'Predefinição fora da rede, canal e fim da viagem';

  @override
  String get settings_radioSettingsUpdated =>
      'Configurações de rádio atualizadas';

  @override
  String get settings_location => 'Localização';

  @override
  String get settings_locationSubtitle => 'Coordenadas GPS';

  @override
  String get settings_locationUpdated => 'Localização atualizada';

  @override
  String get settings_locationBothRequired =>
      'Insira a latitude e a longitude.';

  @override
  String get settings_locationInvalid => 'Latitude ou longitude inválidos.';

  @override
  String get settings_locationGPSEnable => 'Ativar GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Habilita a atualização automática da localização via GPS.';

  @override
  String get settings_latitude => 'Latitude';

  @override
  String get settings_longitude => 'Longitude';

  @override
  String get settings_contactSettings => 'Configurações de Contato';

  @override
  String get settings_contactSettingsSubtitle =>
      'Configurações para como os contatos são adicionados';

  @override
  String get settings_privacyMode => 'Modo de Privacidade';

  @override
  String get settings_privacyModeSubtitle =>
      'Esconder nome/localização em anúncios';

  @override
  String get settings_privacyModeToggle =>
      'Ative o modo de privacidade para ocultar seu nome e localização em anúncios.';

  @override
  String get settings_privacyModeEnabled => 'Modo de privacidade ativado';

  @override
  String get settings_privacyModeDisabled => 'Modo de privacidade desativado';

  @override
  String get settings_privacy => 'Configurações de Privacidade';

  @override
  String get settings_privacySubtitle => 'Controle o que é compartilhado.';

  @override
  String get settings_privacySettingsDescription =>
      'Escolha quais informações o seu dispositivo compartilha com os outros.';

  @override
  String get settings_denyAll => 'Negar todos';

  @override
  String get settings_allowByContact => 'Permitir por bandeiras de contato';

  @override
  String get settings_allowAll => 'Permitir todos';

  @override
  String get settings_telemetryBaseMode => 'Modo Base de Telemetria';

  @override
  String get settings_telemetryLocationMode =>
      'Modo de Localização de Telemetria';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Modo de Ambiente de Telemetria';

  @override
  String get settings_advertLocation => 'Localização do Anúncio';

  @override
  String get settings_advertLocationSubtitle =>
      'Incluir localização no anúncio';

  @override
  String get settings_telemetryModeUpdated => 'Modo de telemetria atualizado';

  @override
  String get settings_actions => 'Ações';

  @override
  String get settings_sendAdvertisement => 'Enviar Publicidade';

  @override
  String get settings_sendAdvertisementSubtitle =>
      'Presença de transmissão agora';

  @override
  String get settings_advertisementSent => 'Anúncio enviado';

  @override
  String get settings_syncTime => 'Tempo de Sincronização';

  @override
  String get settings_syncTimeSubtitle =>
      'Definir o relógio do dispositivo para o horário do telefone';

  @override
  String get settings_timeSynchronized => 'Sincronizado com o tempo';

  @override
  String get settings_refreshContacts => 'Atualizar Contatos';

  @override
  String get settings_refreshContactsSubtitle =>
      'Recarregar a lista de contatos do dispositivo';

  @override
  String get settings_rebootDevice => 'Reiniciar Dispositivo';

  @override
  String get settings_rebootDeviceSubtitle =>
      'Reiniciar o dispositivo MeshCore';

  @override
  String get settings_rebootDeviceConfirm =>
      'Tem certeza de que deseja reiniciar o dispositivo? Você será desconectado.';

  @override
  String get settings_debug => 'Depurar';

  @override
  String get settings_bleDebugLog => 'Log de Depuração BLE';

  @override
  String get settings_bleDebugLogSubtitle =>
      'Comandos, respostas e dados brutos do BLE';

  @override
  String get settings_appDebugLog => 'Log de Depuração do Aplicativo';

  @override
  String get settings_appDebugLogSubtitle =>
      'Mensagens de depuração do aplicativo';

  @override
  String get settings_exportDatabase => 'Exportar banco de dados de mensagens';

  @override
  String get settings_exportDatabaseSubtitle =>
      'Uma cópia de todos os chats e contatos, para depuração. Mantenha-a privada.';

  @override
  String settings_exportDatabaseSaved(String path) {
    return 'Banco de dados salvo em: $path';
  }

  @override
  String settings_exportDatabaseFailed(String error) {
    return 'Falha ao exportar: $error';
  }

  @override
  String get settings_about => 'Sobre';

  @override
  String get remoteBench_pill => 'Remote bench';

  @override
  String settings_aboutVersion(String version) {
    return 'MeshTrax v$version';
  }

  @override
  String get settings_aboutLegalese => 'Projeto MeshCore de Código Aberto 2024';

  @override
  String get settings_aboutDescription =>
      'Um cliente Flutter de código aberto para dispositivos de rede mesh LoRa Core da MeshCore.';

  @override
  String get settings_reportBug => 'Comunicar um erro';

  @override
  String get settings_reportBugSubtitle =>
      'Abre um relatório de erro no GitHub';

  @override
  String get settings_infoName => 'Nome';

  @override
  String get settings_infoId => 'ID';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Bateria';

  @override
  String get settings_infoPublicKey => 'Chave Pública';

  @override
  String get settings_infoContactsCount => 'Número de Contatos';

  @override
  String get settings_infoChannelCount => 'Número do Canal';

  @override
  String get settings_presets => 'Presets';

  @override
  String get settings_presetSaveAs => 'Salvar como preset';

  @override
  String get settings_presetName => 'Nome';

  @override
  String get settings_presetNameTaken => 'Já existe um preset com esse nome';

  @override
  String get settings_presetDelete => 'Excluir preset';

  @override
  String get settings_frequency => 'Frequência (MHz)';

  @override
  String get settings_frequencyHelper => '300,0 - 2500,0';

  @override
  String get settings_frequencyInvalid => 'Frequência inválida (300-2500 MHz)';

  @override
  String get settings_bandwidth => 'Largura de banda';

  @override
  String get settings_spreadingFactor => 'Fator de Dispersão';

  @override
  String get settings_codingRate => 'Taxa de Codificação';

  @override
  String get settings_txPower => 'TX Potência (dBm)';

  @override
  String get settings_txPowerInvalid => 'Potência de TX inválida';

  @override
  String get settings_clientRepeat => 'Repetição sem rede';

  @override
  String get settings_clientRepeatSubtitle =>
      'Permita que este dispositivo repita pacotes de rede para outros dispositivos.';

  @override
  String get settings_clientRepeatFreqWarning =>
      'A repetição fora da rede requer frequências de 433, 869 ou 918 MHz.';

  @override
  String settings_error(String message) {
    return 'Erro: $message';
  }

  @override
  String get appSettings_title => 'Configurações do App';

  @override
  String get appSettings_appearance => 'Aparência';

  @override
  String get appSettings_theme => 'Tema';

  @override
  String get appSettings_themeSystem => 'Padrão do sistema';

  @override
  String get appSettings_themeLight => 'Luz';

  @override
  String get appSettings_themeDark => 'Escuro';

  @override
  String get appSettings_language => 'Idioma';

  @override
  String get appSettings_languageSystem => 'Padrão do sistema';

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
  String get appSettings_languageUk => 'Ucraniano';

  @override
  String get appSettings_enableMessageTracing =>
      'Ativar rastreamento de mensagens';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Mostrar metadados detalhados de roteamento e tempo para as mensagens';

  @override
  String get appSettings_senderNameColors => 'Nomes de remetentes coloridos';

  @override
  String get appSettings_senderNameColorsSubtitle =>
      'Dá a cada remetente do canal uma cor de nome própria. Desligado usa a cor do tema para todos.';

  @override
  String get appSettings_mutedCount =>
      'Contagem de não lidas em conversas silenciadas';

  @override
  String get colorName_red => 'Vermelho';

  @override
  String get colorName_grey => 'Cinza';

  @override
  String get colorName_blue => 'Azul';

  @override
  String get colorName_teal => 'Verde-azulado';

  @override
  String get colorName_green => 'Verde';

  @override
  String get colorName_amber => 'Âmbar';

  @override
  String get colorName_orange => 'Laranja';

  @override
  String get colorName_pink => 'Rosa';

  @override
  String get colorName_purple => 'Roxo';

  @override
  String get colorName_indigo => 'Índigo';

  @override
  String get colorName_brown => 'Marrom';

  @override
  String get appSettings_showTextFormatting => 'Mostrar formatação de texto';

  @override
  String get appSettings_showTextFormattingSubtitle =>
      'Markdown nas mensagens: **negrito**, *itálico*, ||spoilers||, títulos, listas e links. Outros apps MeshCore mostram os caracteres brutos.';

  @override
  String get appSettings_notifications => 'Notificações';

  @override
  String get appSettings_enableNotifications => 'Ativar Notificações';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Receber notificações para mensagens e anúncios';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Permissão de notificação negada';

  @override
  String get appSettings_notificationsEnabled => 'Notificações ativadas';

  @override
  String get appSettings_notificationsDisabled => 'Notificações desativadas';

  @override
  String get appSettings_messageNotifications => 'Notificações de Mensagem';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Mostrar notificação ao receber novas mensagens';

  @override
  String get appSettings_channelMessageNotifications =>
      'Notificações de Mensagens do Canal';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Mostrar notificação ao receber mensagens do canal';

  @override
  String get appSettings_advertisementNotifications =>
      'Notificações de Anúncios';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Mostrar notificação quando novos nós forem descobertos';

  @override
  String get appSettings_messaging => 'Mensagens';

  @override
  String get appSettings_maxDirectMessageTries =>
      'Máximo de tentativas de mensagem direta';

  @override
  String get appSettings_maxDirectMessageTriesSubtitle =>
      'Tentativas de envio antes de uma mensagem direta ou mensagem de sala ser marcada como falha. As rotas conhecidas ficam com as primeiras tentativas; as demais vão por inundação.';

  @override
  String get appSettings_messageWaitLimit => 'Esperar um repetidor';

  @override
  String get appSettings_messageWaitLimitSubtitle =>
      'Quanto tempo uma mensagem direta espera por um repetidor que ouça seu rádio antes de falhar.';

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
      'Máximo de reenvios no canal';

  @override
  String get appSettings_maxChannelMessageRetriesSubtitle =>
      'Tenta de novo esse número de vezes até ouvir pelo menos uma repetição';

  @override
  String get appSettings_heardCheck => 'Verificar envios com observadores';

  @override
  String get appSettings_heardCheckSubtitle =>
      'Antes de reenviar uma mensagem de canal, perguntar a um servidor de observadores se foi ouvida';

  @override
  String get appSettings_heardServer => 'Servidor de observadores';

  @override
  String get appSettings_heardServerNotSet => 'Não definido';

  @override
  String get appSettings_heardServerAbout =>
      'Observadores são rádios que informam a um servidor o que ouvem. O MeshTrax envia a esse servidor uma impressão digital de cada mensagem de canal que você envia, nunca o texto. O servidor vê seu endereço de internet e quando você enviou.';

  @override
  String get appSettings_heardServerOther => 'Outro endereço';

  @override
  String get appSettings_heardServerAddress => 'Endereço do servidor';

  @override
  String get appSettings_heardServerChecking => 'Verificando o servidor…';

  @override
  String get appSettings_heardServerNoAnswer => 'Sem resposta deste endereço';

  @override
  String get appSettings_heardServerSaveAnyway => 'Salvar mesmo assim';

  @override
  String get appSettings_heardServerAnswered => 'O servidor respondeu';

  @override
  String get appSettings_heardServerMovedTitle =>
      'Servidor de observadores alterado';

  @override
  String appSettings_heardServerMoved(String server) {
    return 'O servidor de observadores do norte da Califórnia mudou para $server. O MeshTrax agora verifica seus envios lá. Nada mais muda.';
  }

  @override
  String chat_heardBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ouvida por $count observadores',
      one: 'Ouvida por 1 observador',
    );
    return '$_temp0';
  }

  @override
  String get chat_heardDirect => 'direto';

  @override
  String chat_heardVia(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'via $count repetidores',
      one: 'via 1 repetidor',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_battery => 'Bateria';

  @override
  String get appSettings_batteryChemistry => 'Química da Bateria';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Definir por dispositivo ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Conecte-se a um dispositivo para escolher';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0-4,2V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6-3,65V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0-4,2V)';

  @override
  String get appSettings_mapDisplay => 'Exibição do Mapa';

  @override
  String get appSettings_showRepeaters => 'Mostrar Repetidores';

  @override
  String get appSettings_showRepeatersSubtitle =>
      'Exibir nós de repetidor no mapa';

  @override
  String get appSettings_showChatNodes => 'Mostrar Nós de Chat';

  @override
  String get appSettings_showChatNodesSubtitle => 'Exibir nós de chat no mapa';

  @override
  String get appSettings_showOtherNodes => 'Mostrar Outros Nós';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Exibir outros tipos de nó no mapa';

  @override
  String get appSettings_timeFilter => 'Filtro de Tempo';

  @override
  String get appSettings_timeFilterShowAll => 'Mostrar todos os nós';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Mostrar nós das últimas $hours horas';
  }

  @override
  String get appSettings_mapTimeFilter => 'Filtro de Tempo do Mapa';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Mostrar nós descobertos dentro de:';

  @override
  String get appSettings_allTime => 'Todos os tempos';

  @override
  String get appSettings_lastHour => 'Última hora';

  @override
  String get appSettings_last6Hours => 'Últimos 6 horas';

  @override
  String get appSettings_last24Hours => 'Últimas 24 horas';

  @override
  String get appSettings_lastWeek => 'Da última semana';

  @override
  String get appSettings_unitsTitle => 'Unidades';

  @override
  String get appSettings_unitsMetric => 'Métrico (m/km)';

  @override
  String get appSettings_unitsImperial => 'Imperial (ft/mi)';

  @override
  String get appSettings_debugCard => 'Depurar';

  @override
  String get appSettings_appDebugLogging =>
      'Rastreamento de Depuração do Aplicativo';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Registrar mensagens de depuração do aplicativo Log para solucionar problemas';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Log de depuração do aplicativo habilitado';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'O registro de depuração do aplicativo está desativado.';

  @override
  String get appSettings_incrementalContactSync =>
      'Sincronização incremental de contatos';

  @override
  String get appSettings_incrementalContactSyncSubtitle =>
      'Ao reconectar, pede ao rádio só os contatos que mudaram desde a última vez';

  @override
  String get contacts_title => 'Contactos';

  @override
  String get contacts_noContacts => 'Ainda não existem contatos.';

  @override
  String get contacts_shareMyQrCode => 'Compartilhar meu código QR';

  @override
  String get contacts_shareQrCodeDesc =>
      'Deixe outras pessoas escanearem para adicionar você como contato';

  @override
  String get contacts_contactsWillAppear =>
      'Os contatos serão exibidos quando os dispositivos anunciarem.';

  @override
  String get contacts_unread => 'Não lido';

  @override
  String get contacts_searchContactsNoNumber => 'Pesquisar Contatos...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Pesquisar contatos...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Pesquisar $number$str Favoritos...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Pesquisar $number$str Usuários...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Pesquisar $number$str Repetidores...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Pesquisar $number$str servidores de sala...';
  }

  @override
  String get contacts_noUnreadContacts => 'Sem contatos não lidos.';

  @override
  String get contacts_noContactsFound =>
      'Não foram encontrados contatos ou grupos.';

  @override
  String get contacts_deleteContact => 'Excluir Contato';

  @override
  String contacts_deleteContactConfirm(String contactName) {
    return 'Tem certeza de que deseja excluir $contactName?';
  }

  @override
  String contacts_contactDeleted(String contactName) {
    return 'Contato $contactName excluído.';
  }

  @override
  String contacts_contactDeleteFailed(String contactName) {
    return 'Falha ao excluir $contactName.';
  }

  @override
  String get contacts_noMatchingContacts =>
      'Nenhum contato corresponde ao filtro.';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Remover $contactName dos contatos?';
  }

  @override
  String get contacts_manageRepeater => 'Gerenciar Repetidor';

  @override
  String get contacts_manageRoom => 'Gerenciar Servidor de Sala';

  @override
  String get contacts_roomLogin => 'Login no Quarto';

  @override
  String get contacts_openChat => 'Abrir Chat';

  @override
  String get contacts_editGroup => 'Editar Grupo';

  @override
  String get contacts_deleteGroup => 'Excluir Grupo';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Remover $groupName?';
  }

  @override
  String get contacts_newGroup => 'Novo Grupo';

  @override
  String get contacts_groupName => 'Nome do grupo';

  @override
  String get contacts_groupNameRequired => 'O nome do grupo é obrigatório.';

  @override
  String get contacts_groupNameReserved => 'Este nome de grupo está reservado';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'O grupo \"$name\" já existe';
  }

  @override
  String get contacts_filterContacts => 'Filtrar contatos...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Não existem contatos que correspondam ao seu filtro';

  @override
  String get contacts_noMembers => 'Nenhum membro';

  @override
  String get contacts_lastSeenNow => 'Última vez que foi visto agora';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return 'Última vez que foi visto $minutes minutos atrás';
  }

  @override
  String get contacts_lastSeenHourAgo => 'Última vez que foi visto há 1 hora.';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return 'Última vez visto $hours horas atrás';
  }

  @override
  String get contacts_lastSeenDayAgo => 'Última vez que foi visto 1 dia atrás';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return 'Última vez visto $days dias atrás';
  }

  @override
  String get contact_info => 'Informações de Contato';

  @override
  String get contact_settings => 'Configurações de Contato';

  @override
  String get contact_telemetry => 'Telemetria';

  @override
  String radioAsk_title(String name) {
    return 'Perguntar ao rádio de $name';
  }

  @override
  String get radioAsk_menuSubtitle => 'Funciona com o celular desligado';

  @override
  String get radioAsk_waiting => 'Aguardando outra consulta';

  @override
  String radioAsk_asking(int attempt, int count) {
    return 'Perguntando… $attempt/$count';
  }

  @override
  String radioAsk_checkingAgain(int attempt, int count) {
    return 'Verificando de novo… $attempt/$count';
  }

  @override
  String radioAsk_checkAgainAt(String time) {
    return 'Verifica de novo às $time';
  }

  @override
  String radioAsk_where(String name, String time) {
    return 'Rádio de $name · $time';
  }

  @override
  String radioAsk_volts(String volts) {
    return '$volts V';
  }

  @override
  String get radioAsk_noPosition => 'Sem posição de GPS';

  @override
  String get radioAsk_noFix => 'Pode estar desatualizada: sem fix de GPS';

  @override
  String get radioAsk_unchanged =>
      'Pode estar desatualizada: sem mudança em 1 min';

  @override
  String get radioAsk_notChecked => 'A segunda consulta falhou';

  @override
  String get radioAsk_noAnswer => 'Sem resposta';

  @override
  String get radioAsk_showOnMap => 'Mostrar no mapa';

  @override
  String get radioAsk_askAgain => 'Perguntar de novo';

  @override
  String get radioAsk_trackAsked =>
      'Também pedimos o rastro ao celular da pessoa; ele aparece no mapa.';

  @override
  String radioAsk_mapLabel(String name, String time) {
    return 'Rádio de $name · $time';
  }

  @override
  String get contact_nickname => 'Alcunha';

  @override
  String get contact_fullName => 'Nome completo';

  @override
  String get contact_note => 'Nota';

  @override
  String get contact_nameAndNoteHint =>
      'Fica neste dispositivo e nas cópias de segurança do rádio. Nunca é enviado.';

  @override
  String get contact_lastSeen => 'Visto pela última vez';

  @override
  String get contact_clearChat => 'Limpar Chat';

  @override
  String get contact_teleBase => 'Base de Telemetria';

  @override
  String get contact_teleBaseSubtitle =>
      'Permitir compartilhamento do nível da bateria e telemetria básica';

  @override
  String get contact_teleLoc => 'Localização de Telemetria';

  @override
  String get contact_teleLocSubtitle =>
      'Permitir compartilhamento de dados de localização';

  @override
  String get contact_teleEnv => 'Ambiente de Telemetria';

  @override
  String get contact_teleEnvSubtitle =>
      'Permitir compartilhamento de dados do sensor de ambiente';

  @override
  String get contacts_publicKey => 'Chave pública';

  @override
  String get channels_title => 'Canais';

  @override
  String get channels_noChannelsConfigured => 'Nenhuma canalização configurada';

  @override
  String get channels_addPublicChannel => 'Adicionar Canal Público';

  @override
  String get channels_searchChannels => 'Pesquisar canais...';

  @override
  String get channels_noChannelsFound => 'Nenhum canal encontrado';

  @override
  String channels_channelIndex(int index) {
    return 'Canal $index';
  }

  @override
  String get channels_hashtagChannel => 'Canal com hashtag';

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
  String get channels_shareChannel => 'Compartilhar canal';

  @override
  String get channels_shareChannelInstructions =>
      'Escaneie o código QR para adicionar o canal.';

  @override
  String get channels_secretKey => 'Chave secreta';

  @override
  String get channels_meshcoreUri => 'URI do MeshCore';

  @override
  String get channels_shareChannelWarning =>
      'Aviso: qualquer pessoa que escanear este código QR terá acesso a este canal.';

  @override
  String get channels_muteChannel => 'Silenciar canal';

  @override
  String get channels_unmuteChannel => 'Ativar canal';

  @override
  String get channels_deleteChannel => 'Excluir canal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Excluir \"$name\" e todas as suas mensagens? Não pode ser desfeito.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Falha ao excluir o canal \"$name\"';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Canal \"$name\" excluído';
  }

  @override
  String get channels_addChannel => 'Adicionar Canal';

  @override
  String get channels_channelIndexLabel => 'Índice do Canal';

  @override
  String get channels_channelName => 'Nome do Canal';

  @override
  String get channels_usePublicChannel => 'Usar Canal Público';

  @override
  String get channels_standardPublicPsk => 'PSK público padrão';

  @override
  String get channels_generateRandomPsk => 'Gerar PSK aleatório';

  @override
  String get channels_addChannelConfirmation =>
      'Deseja adicionar o seguinte canal?';

  @override
  String get channels_noAvailableChannelSlots =>
      'Não há posições de canal disponíveis.';

  @override
  String get appSettings_mentionNotifications => 'Notificações de menções';

  @override
  String get appSettings_mentionNotificationsSubtitle =>
      'Quando alguém menciona ou responde a você — mesmo em canais silenciados';

  @override
  String notification_mentionIn(String channelName) {
    return 'Menção em $channelName';
  }

  @override
  String channels_channelAdded(String name) {
    return 'Canal \"$name\" adicionado';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Editar Canal $index';
  }

  @override
  String get channels_smazCompression => 'Compressão SMAZ';

  @override
  String channels_channelUpdated(String name) {
    return 'Canal \"$name\" atualizado';
  }

  @override
  String get channels_sortBy => 'Ordenar por';

  @override
  String get channels_sortManual => 'Manual';

  @override
  String get channels_sortAZ => 'A-Z';

  @override
  String get channels_sortLatestMessages => 'Últimas mensagens';

  @override
  String get channels_sortUnread => 'Não lido';

  @override
  String get channels_createPrivateChannel => 'Criar um Canal Privado';

  @override
  String get channels_createPrivateChannelDesc =>
      'Protegido com uma chave secreta.';

  @override
  String get channels_joinPublicChannel => 'Junte-se ao Canal Público';

  @override
  String get channels_joinPublicChannelDesc =>
      'Qualquer pessoa pode entrar neste canal.';

  @override
  String get channels_scanQrCode => 'Digitalizar um Código QR';

  @override
  String get channels_scanQrCodeComingSoon => 'Em breve';

  @override
  String get channels_keepCapitals => 'Manter maiúsculas';

  @override
  String get chat_noMessages => 'Ainda não existem mensagens.';

  @override
  String get chat_sendMessage => 'Enviar mensagem';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Enviar uma mensagem para $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Enviar uma mensagem para começar';

  @override
  String get chat_originalMessageNotFound => 'Mensagem original não encontrada';

  @override
  String chat_replyingTo(String name) {
    return 'Responder a $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Responder a $name';
  }

  @override
  String get chat_location => 'Localização';

  @override
  String get common_copiedToClipboard => 'Copiado para a área de transferência';

  @override
  String get common_copyToClipboard => 'Copiar para a área de transferência';

  @override
  String get chat_typeMessage => 'Digite uma mensagem...';

  @override
  String get chat_searchMessages => 'Pesquisar mensagens';

  @override
  String get chat_searchNoMatches => 'Sem resultados';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Mensagem muito longa (máximo $maxBytes bytes).';
  }

  @override
  String get chat_messageCopied => 'Mensagem copiada';

  @override
  String get chat_copyPath => 'Copiar caminho';

  @override
  String chat_pathCopyLine(String sender, int count, String path) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saltos',
      one: '1 salto',
    );
    return '$sender → mim, $_temp0: $path';
  }

  @override
  String chat_pathCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Caminho copiado ($count saltos)',
      one: 'Caminho copiado (1 salto)',
    );
    return '$_temp0';
  }

  @override
  String get chat_selectText => 'Selecionar texto';

  @override
  String get chat_messageDeleted => 'Mensagem excluída';

  @override
  String get chat_sendGif => 'Enviar GIF';

  @override
  String get chat_reply => 'Responder';

  @override
  String get chat_newMessages => 'NOVAS MENSAGENS';

  @override
  String get chat_addReaction => 'Adicionar Reação';

  @override
  String get chat_mention => 'Mencionar';

  @override
  String get dmChannel_menuLabel => 'Mensagem direta';

  @override
  String dmChannel_pickerTitle(String name) {
    return 'Enviar DM para $name';
  }

  @override
  String get dmChannel_pickerHint =>
      'Confira a chave e a última vez em que foi visto — nomes não são únicos.';

  @override
  String get dmChannel_warningTitle => 'É mesmo essa pessoa?';

  @override
  String get dmChannel_warningBody =>
      'Os nomes no canal são escolhidos pela própria pessoa e qualquer um pode imitá-los. Para algo sensível, confirme antes a chave pública deste contato por outro meio.';

  @override
  String get dmChannel_dontShowAgain => 'Não mostrar novamente';

  @override
  String get batterySleep_title => 'Manter o MeshTrax em execução';

  @override
  String get batterySleep_bodySamsung =>
      'Os celulares Samsung colocam os apps para dormir para economizar bateria, o que desconecta o seu rádio. Abra Configurações → Aplicativos → MeshTrax → Bateria e escolha Sem restrições. Verifique também Bateria → Limites de uso em segundo plano e confira se o MeshTrax não está em Aplicativos em suspensão nem em Aplicativos em suspensão profunda.';

  @override
  String get batterySleep_bodyGeneric =>
      'Seu celular pode parar o MeshTrax em segundo plano para economizar bateria, o que desconecta o seu rádio. Abra as configurações de bateria e defina o MeshTrax como Sem restrições (ou Irrestrito). Em alguns celulares, também é preciso ativar a Inicialização automática do MeshTrax.';

  @override
  String get batterySleep_openSettings => 'Abrir configurações';

  @override
  String get batterySleep_notNow => 'Agora não';

  @override
  String get batterySleep_settingsTile =>
      'Manter o MeshTrax rodando em segundo plano';

  @override
  String get batterySleep_settingsTileSubtitle =>
      'Impede que a economia de bateria do celular coloque o MeshTrax para dormir';

  @override
  String dmChannel_noMatchTitle(String name) {
    return 'Ainda não é possível enviar DM para $name';
  }

  @override
  String get dmChannel_noMatchBody =>
      'Você ainda não tem a chave dessa pessoa, e ela vai precisar da sua para responder — as chaves só viajam em anúncios. \"Enviar meu anúncio\" transmite o seu daqui mesmo. \"Pedir no canal\" escreve um pedido na caixa de mensagem para você enviar.';

  @override
  String get dmChannel_askInChannel => 'Pedir no canal';

  @override
  String get dmChannel_sendMyAdvert => 'Enviar meu anúncio';

  @override
  String get dmChannel_askText =>
      'por favor, envie um anúncio para que eu possa te mandar uma DM';

  @override
  String get dmChannel_watching =>
      'Esperando o anúncio dessa pessoa — vamos perguntar aqui quando ele chegar.';

  @override
  String dmChannel_advertHeard(String name) {
    return '$name agora está acessível';
  }

  @override
  String get dmChannel_openDm => 'DM';

  @override
  String get appSettings_zoomLevel => 'Nível de zoom';

  @override
  String get common_reset => 'Redefinir';

  @override
  String get chat_reactionsTitle => 'Reações';

  @override
  String get chat_reactionUnknownSender => 'Desconhecido';

  @override
  String chat_reactionTargetMissing(String sender) {
    return '$sender reagiu a uma mensagem que não está nesta conversa';
  }

  @override
  String get chat_me => 'Eu';

  @override
  String get emojiCategorySmileys => 'Emojis';

  @override
  String get emojiCategoryGestures => 'Gestos';

  @override
  String get emojiCategoryHearts => 'Corações';

  @override
  String get emojiCategoryObjects => 'Objetos';

  @override
  String get gifPicker_title => 'Escolher um GIF';

  @override
  String get gifPicker_searchHint => 'Pesquisar GIFs...';

  @override
  String get gifPicker_poweredBy => 'Desenvolvido por GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Nenhum GIF encontrado';

  @override
  String get gifPicker_failedLoad => 'Não foi possível carregar os GIFs';

  @override
  String get gifPicker_failedSearch => 'Falha na pesquisa de GIFs';

  @override
  String get gifPicker_noInternet => 'Sem conexão com a internet';

  @override
  String get debugLog_appTitle => 'Log de Depuração do Aplicativo';

  @override
  String get debugLog_bleTitle => 'Log de Depuração BLE';

  @override
  String get debugLog_copyLog => 'Copiar log';

  @override
  String get debugLog_saveLog => 'Salvar log em arquivo';

  @override
  String get debugLog_saved => 'Log salvo';

  @override
  String get debugLog_saveCancelled => 'Salvamento cancelado';

  @override
  String get debugLog_filterAll => 'Tudo';

  @override
  String get debugLog_filterWarnings => 'Avisos';

  @override
  String get debugLog_filterErrors => 'Erros';

  @override
  String get debugLog_clearLog => 'Limpar log';

  @override
  String get debugLog_copied => 'Log de depuração copiado';

  @override
  String get debugLog_bleCopied => 'Log BLE copiado';

  @override
  String get debugLog_noEntries => 'Ainda não existem logs de depuração.';

  @override
  String get debugLog_enableInSettings =>
      'Ativar o log de depuração do aplicativo nas configurações';

  @override
  String get debugLog_frames => 'Estruturas';

  @override
  String get debugLog_rawLogRx => 'Log Raw-RX';

  @override
  String get debugLog_noBleActivity => 'Ainda não há atividade BLE.';

  @override
  String debugFrame_length(int count) {
    return 'Comprimento do Quadro: $count bytes';
  }

  @override
  String debugFrame_command(String value) {
    return 'Comando: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Mensagem de Texto:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Destino PubKey: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Timestamp: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Bandeiras: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Tipo de Texto: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypeCliCommand => 'Comando CLI';

  @override
  String get debugFrame_textTypePlain => 'Simples';

  @override
  String debugFrame_text(String text) {
    return '- Texto: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Espaço Hexadecimal:';

  @override
  String get chat_hopSingular => 'pule';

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
  String get chat_setCustomPath => 'Definir Caminho Personalizado';

  @override
  String get chat_fullPath => 'Caminho Completo';

  @override
  String get chat_pathDetailsNotAvailable =>
      'Os detalhes do caminho ainda não estão disponíveis. Tente enviar uma mensagem para atualizar.';

  @override
  String get chat_type => 'Digite';

  @override
  String get chat_path => 'Caminho';

  @override
  String get chat_publicKey => 'Chave Pública';

  @override
  String get chat_compressOutgoingMessages => 'Comprimir mensagens enviadas';

  @override
  String get chat_floodForced => 'Inundação (forçada)';

  @override
  String get chat_directForced => 'Direto (forçado)';

  @override
  String chat_hopsForced(int count) {
    return '$count saltos (forçado)';
  }

  @override
  String get chat_floodAuto => 'Inundação (automática)';

  @override
  String get chat_direct => 'Salvar';

  @override
  String get chat_poiShared => 'Ponto de Interesse Compartilhado';

  @override
  String chat_unread(int count) {
    return 'Não lido: $count';
  }

  @override
  String get chat_openLink => 'Abrir link?';

  @override
  String get chat_openLinkConfirmation =>
      'Deseja abrir este link no seu navegador?';

  @override
  String get chat_open => 'Abrir';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Não foi possível abrir o link: $url';
  }

  @override
  String get chat_invalidLink => 'Formato de link inválido';

  @override
  String get map_noNodesWithLocation =>
      'Não existem nós com dados de localização.';

  @override
  String get map_nodesNeedGps =>
      'Só aparecem no mapa os nós que compartilham GPS';

  @override
  String map_nodesCount(int count) {
    return 'Nós: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Pinos: $count';
  }

  @override
  String get map_chat => 'Chat';

  @override
  String get map_repeater => 'Repetidor';

  @override
  String get map_room => 'Quarto';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Gatilho (DM)';

  @override
  String get map_pinPrivate => 'Bloquear (Privado)';

  @override
  String get map_pinPublic => 'Pin (Público)';

  @override
  String get map_lastSeen => 'Última Visão';

  @override
  String get map_disconnectConfirm =>
      'Tem certeza de que deseja desconectar deste dispositivo?';

  @override
  String get map_from => 'De';

  @override
  String get map_source => 'Fonte';

  @override
  String get map_flags => 'Bandeiras';

  @override
  String get map_shareMarkerHere => 'Compartilhar marcador aqui';

  @override
  String get map_lastKnown => 'Última posição';

  @override
  String map_lastKnownAt(String time) {
    return 'Última posição · $time';
  }

  @override
  String get route_fromLastKnown =>
      'A partir da sua última posição conhecida, pode estar desatualizada';

  @override
  String route_fromLastKnownAt(String time) {
    return 'A partir da sua última posição conhecida ($time), pode estar desatualizada';
  }

  @override
  String route_fromWhereYouWere(String time) {
    return 'A partir de onde você estava às $time';
  }

  @override
  String route_startsOffPath(String distance) {
    return 'Começa a $distance do seu ponto de partida, fora de qualquer caminho mapeado';
  }

  @override
  String get route_conditionsCaveat =>
      'O MeshTrax não sabe de interdições, erosões ou quais estradas exigem 4x4. Verifique as condições atuais antes de sair.';

  @override
  String route_dataDate(String date) {
    return 'Dados do mapa de $date';
  }

  @override
  String get gps_lastKnown =>
      'Sua última posição conhecida, pode estar desatualizada';

  @override
  String gps_lastKnownAt(String time) {
    return 'Sua última posição conhecida ($time), pode estar desatualizada';
  }

  @override
  String get map_setAsMyLocation => 'Defina minha localização';

  @override
  String get map_pinLabel => 'Rótulo de marcador';

  @override
  String get map_label => 'Rótulo';

  @override
  String get map_pointOfInterest => 'Ponto de interesse';

  @override
  String get map_sendToContact => 'Enviar para o contato';

  @override
  String get map_sendToChannel => 'Enviar para o canal';

  @override
  String get map_noChannelsAvailable => 'Não existem canais disponíveis.';

  @override
  String get map_publicLocationShare => 'Compartilhar local público';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Compartilhar uma localização em $channelLabel? É público: qualquer pessoa pode ver.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Conecte-se a um dispositivo para compartilhar marcadores';

  @override
  String get map_filterNodes => 'Filtrar Nós';

  @override
  String get map_chatNodes => 'Nós de Chat';

  @override
  String get map_repeaters => 'Repetidores';

  @override
  String get map_otherNodes => 'Outros Nós';

  @override
  String get map_showOverlaps => 'Sobreposições da Chave Repeater';

  @override
  String get map_keyPrefix => 'Prefixo Chave';

  @override
  String get map_filterByKeyPrefix => 'Filtrar por prefixo-chave';

  @override
  String get map_publicKeyPrefix => 'Prefixo de chave pública';

  @override
  String get map_showDiscoveryContacts => 'Mostrar Contatos de Descoberta';

  @override
  String get map_guessedLocation => 'Localização estimada';

  @override
  String get map_whichOne => 'Qual?';

  @override
  String get map_lastSeenTime => 'Último Tempo de Visualização';

  @override
  String get map_timeFilterPins =>
      'Ocultar marcadores mais antigos que “Último Tempo de Visualização”';

  @override
  String get map_sharedPin => 'Pin compartilhado';

  @override
  String get map_joinRoom => 'Junte-se à Sala';

  @override
  String get map_manageRepeater => 'Gerenciar Repetidor';

  @override
  String get map_tapToAdd => 'Toque nos nós para adicioná-los ao caminho.';

  @override
  String get map_runTrace => 'Executar Traçado de Caminho';

  @override
  String get map_runTraceWithReturnPath => 'Retornar ao mesmo caminho.';

  @override
  String get map_removeLast => 'Remover Último';

  @override
  String get map_pathTraceCancelled => 'Rastreamento de caminho cancelado.';

  @override
  String get time_justNow => 'Agora';

  @override
  String time_minutesAgo(int minutes) {
    return '$minutes minutos atrás';
  }

  @override
  String time_hoursAgo(int hours) {
    return '${hours}h atrás';
  }

  @override
  String time_daysAgo(int days) {
    return '$days dias atrás';
  }

  @override
  String get time_hour => 'hora';

  @override
  String get time_hours => 'horas';

  @override
  String get time_day => 'dia';

  @override
  String get time_days => 'dias';

  @override
  String get time_week => 'semana';

  @override
  String get time_weeks => 'semanas';

  @override
  String get time_month => 'mês';

  @override
  String get time_months => 'meses';

  @override
  String get time_minutes => 'minutos';

  @override
  String get time_allTime => 'Todos os tempos';

  @override
  String get dialog_disconnect => 'Desconectar';

  @override
  String get dialog_disconnectConfirm =>
      'Tem certeza de que deseja desconectar deste dispositivo?';

  @override
  String get login_repeaterLogin => 'Login ao Repetidor';

  @override
  String get login_roomLogin => 'Login de Sala';

  @override
  String get login_password => 'Senha';

  @override
  String get login_enterPassword => 'Insira a senha';

  @override
  String get login_savePassword => 'Salvar senha';

  @override
  String get login_autoLogin => 'Login automático';

  @override
  String get login_autoLoggingIn => 'Entrando com a senha salva…';

  @override
  String get login_cancelAutoLogin => 'Cancelar login automático';

  @override
  String get login_savePasswordSubtitle =>
      'A senha será armazenada com segurança neste dispositivo.';

  @override
  String get login_repeaterDescription =>
      'Insira a senha do repetidor para acessar as configurações e o status.';

  @override
  String get login_roomDescription =>
      'Insira a senha da sala para acessar as configurações e o status.';

  @override
  String get login_login => 'Login';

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
    return 'Tentar $current/$max';
  }

  @override
  String repeater_loggingIn(int current, int max) {
    return 'Entrando… $current/$max';
  }

  @override
  String get repeater_loggedIn => 'Conectado';

  @override
  String get repeater_noAnswer => 'Sem resposta';

  @override
  String login_failed(String error) {
    return 'Login falhou: $error';
  }

  @override
  String get login_failedMessage =>
      'Falha no login. A senha está incorreta ou o repetidor está inacessível.';

  @override
  String get common_reload => 'Recarregar';

  @override
  String get common_clear => 'Limpar';

  @override
  String get path_hexPrefixInstructions =>
      'Insira os prefixos hexadecimais de 2 caracteres para cada salto, separados por vírgulas.';

  @override
  String get path_hexPrefixExample =>
      'A1,F2,3C (cada nó usa o primeiro byte de sua chave pública)';

  @override
  String get path_helperMaxHops =>
      'Máximo de 64 saltos. Cada prefixo tem 2 caracteres hexadecimais (1 byte)';

  @override
  String get repeater_management => 'Gerenciamento de Repetidor';

  @override
  String get room_management => 'Gerenciamento de Servidor de Sala';

  @override
  String get repeater_guest => 'Informações sobre repetidores';

  @override
  String get repeater_readOnly => 'Informações do repetidor, somente leitura';

  @override
  String get room_guest => 'Informações do Servidor';

  @override
  String get repeater_managementTools => 'Ferramentas de Gerenciamento';

  @override
  String get repeater_guestTools => 'Ferramentas para hóspedes';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Visualizar status do repetidor, estatísticas e vizinhos.';

  @override
  String get repeater_telemetry => 'Telemetria';

  @override
  String get repeater_telemetrySubtitle =>
      'Visualizar telemetria de sensores e estatísticas do sistema';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Enviar comandos ao repetidor';

  @override
  String get repeater_neighbors => 'Vizinhos';

  @override
  String get repeater_neighborsSubtitle => 'Visualizar vizinhos de salto zero.';

  @override
  String get repeater_settings => 'Configurações';

  @override
  String get repeater_settingsSubtitle => 'Configurar parâmetros do repetidor';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Sincronização do relógio após o login';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Enviar automaticamente a sincronização do \"relógio\" após um login bem-sucedido.';

  @override
  String get repeater_statusTitle => 'Status do Repetidor';

  @override
  String get repeater_refresh => 'Atualizar';

  @override
  String get repeater_statusRequestTimeout => 'Solicitação de status expirou.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Erro ao carregar o status: $error';
  }

  @override
  String get repeater_systemInformation => 'Informações do Sistema';

  @override
  String get repeater_battery => 'Bateria';

  @override
  String get repeater_clockAtLogin => 'Relógio (no login)';

  @override
  String get repeater_uptime => 'Disponibilidade';

  @override
  String get repeater_queueLength => 'Comprimento da Fila';

  @override
  String get repeater_debugFlags => 'Marcar Flags de Depuração';

  @override
  String get repeater_radioStatistics => 'Estatísticas de Rádio';

  @override
  String get repeater_lastRssi => 'Último RSSI';

  @override
  String get repeater_lastSnr => 'Último SNR';

  @override
  String get repeater_noiseFloor => 'Nível de Ruído';

  @override
  String get repeater_txAirtime => 'TX Airtime';

  @override
  String get repeater_rxAirtime => 'RX Airtime';

  @override
  String get repeater_packetStatistics => 'Estatísticas de Pacote';

  @override
  String get repeater_sent => 'Enviado';

  @override
  String get repeater_received => 'Recebido';

  @override
  String get repeater_duplicates => 'Duplicatas';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days dias ${hours}h ${minutes}m ${seconds}s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Total: $total, Inundação: $flood, Direto: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Total: $total, Inundação: $flood, Direto: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Inundação: $flood, Direto: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Total: $total';
  }

  @override
  String get repeater_settingsTitle => 'Configurações do Repetidor';

  @override
  String get repeater_basicSettings => 'Configurações Básicas';

  @override
  String get repeater_repeaterName => 'Nome do Repetidor';

  @override
  String get repeater_repeaterNameHelper => 'Exibir nome para este repetidor';

  @override
  String get repeater_ownerInfo => 'Dados do dono';

  @override
  String get repeater_ownerInfoHelper =>
      'Quem o mantém e como entrar em contato';

  @override
  String get repeater_ownerInfoUnsupported =>
      'Precisa do firmware 1.12 ou mais recente';

  @override
  String get repeater_adminPassword => 'Senha de Administrador';

  @override
  String get repeater_adminPasswordHelper => 'Acesso completo de senha';

  @override
  String get repeater_guestPassword => 'Senha de convidado';

  @override
  String get repeater_guestPasswordHelper =>
      'Acesso com senha de leitura somente';

  @override
  String get repeater_guestPasswordHelperRoom =>
      'Os membros entram e publicam com esta senha';

  @override
  String get repeater_radioSettings => 'Configurações de Rádio';

  @override
  String get repeater_frequencyMhz => 'Frequência (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'TX Power';

  @override
  String get repeater_txPowerHelper => '-9 – 30 dBm';

  @override
  String get repeater_bandwidth => 'Largura de banda';

  @override
  String get repeater_spreadingFactor => 'Fator de Dispersão';

  @override
  String get repeater_codingRate => 'Taxa de Codificação';

  @override
  String get repeater_locationSettings => 'Configurações de Localização';

  @override
  String get repeater_latitude => 'Latitude';

  @override
  String get repeater_latitudeHelper => 'Graus decimais (por exemplo, 37,7749)';

  @override
  String get repeater_longitude => 'Longitude';

  @override
  String get repeater_longitudeHelper =>
      'Graus decimais (por exemplo, -122,4194)';

  @override
  String get repeater_setOnMap => 'Set on map';

  @override
  String get repeater_setOnMapHint => 'Tap the map where the repeater is.';

  @override
  String get repeater_features => 'Recursos';

  @override
  String get repeater_packetForwarding => 'Encaminhamento de Pacotes';

  @override
  String get repeater_packetForwardingSubtitle =>
      'Habilitar o repetidor para encaminhar pacotes';

  @override
  String get repeater_guestAccess => 'Acesso de Convidado';

  @override
  String get repeater_guestAccessSubtitle =>
      'Permitir acesso de convidado somente leitura';

  @override
  String get repeater_privacyMode => 'Modo de Privacidade';

  @override
  String get repeater_privacyModeSubtitle =>
      'Esconder nome/localização em anúncios';

  @override
  String get repeater_advertisementSettings => 'Configurações de Anúncios';

  @override
  String get repeater_localAdvertInterval => 'Intervalo de Anúncio Local';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minutos';
  }

  @override
  String get repeater_floodAdvertInterval =>
      'Intervalo de Anúncio de Inundação';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours horas';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Intervalo de Anúncio Criptografado';

  @override
  String get repeater_dangerZone => 'Zona de Perigo';

  @override
  String get repeater_rebootRepeater => 'Reiniciar Repetidor';

  @override
  String get repeater_rebootRepeaterSubtitle =>
      'Reiniciar o dispositivo repetidor';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Tem certeza de que deseja reiniciar este repetidor?';

  @override
  String get repeater_radioChangeTitle => 'Alterar as configurações de rádio?';

  @override
  String get repeater_radioChangeBody =>
      'Entram em vigor quando o repetidor reiniciar. Depois disso, este rádio só o alcança com as mesmas configurações.';

  @override
  String get repeater_regenerateIdentityKey => 'Gerar Chave de Identidade';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Gerar nova chave pública/privada';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Isso gerará uma nova identidade para o repetidor. Continuar?';

  @override
  String get repeater_eraseFileSystem => 'Excluir Sistema de Arquivos';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formatar o sistema de arquivos do repetidor';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'AVISO: Isso apagará todos os dados no repetidor. Isso não pode ser desfeito!';

  @override
  String get repeater_eraseSerialOnly =>
      'Apagar está disponível apenas via console serial.';

  @override
  String repeater_commandSent(String command) {
    return 'Comando enviado: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Erro ao enviar comando: $error';
  }

  @override
  String get repeater_confirm => 'Confirmar';

  @override
  String get repeater_settingsSaved => 'Configurações salvas com sucesso';

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Erro ao salvar as configurações: $error';
  }

  @override
  String get repeater_refreshBasicSettings => 'Atualizar Configurações Básicas';

  @override
  String get repeater_refreshRadioSettings =>
      'Atualizar Configurações de Rádio';

  @override
  String get repeater_refreshTxPower => 'Atualizar TX de energia';

  @override
  String get repeater_refreshLocationSettings =>
      'Atualizar Configurações de Localização';

  @override
  String get repeater_refreshPacketForwarding =>
      'Atualizar Roteamento de Pacotes';

  @override
  String get repeater_refreshGuestAccess => 'Atualizar Acesso de Convidados';

  @override
  String get repeater_refreshPrivacyMode => 'Atualizar Modo Privacidade';

  @override
  String get repeater_refreshAdvertisementSettings =>
      'Atualizar Configurações do Anúncio';

  @override
  String repeater_refreshed(String label) {
    return '$label atualizado';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Erro ao atualizar $label';
  }

  @override
  String get repeater_cliTitle => 'Repetidor CLI';

  @override
  String get repeater_debugNextCommand => 'Depurar Próximo Comando';

  @override
  String get repeater_commandHelp => 'Ajuda';

  @override
  String get repeater_clearHistory => 'Limpar Histórico';

  @override
  String get repeater_noCommandsSent => 'Ainda não foram enviadas comandos.';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Digite um comando abaixo ou use comandos rápidos';

  @override
  String get repeater_enterCommandHint => 'Insira o comando...';

  @override
  String get repeater_previousCommand => 'Comando anterior';

  @override
  String get repeater_nextCommand => 'Próxima ação';

  @override
  String get repeater_enterCommandFirst => 'Insira um comando primeiro';

  @override
  String get repeater_cliCommandFrameTitle => 'Frame de Comando CLI';

  @override
  String repeater_cliCommandError(String error) {
    return 'Erro: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Obter Nome';

  @override
  String get repeater_cliQuickGetRadio => 'Obter Rádio';

  @override
  String get repeater_cliQuickGetTx => 'Obter TX';

  @override
  String get repeater_cliQuickNeighbors => 'Vizinhos';

  @override
  String get repeater_cliQuickVersion => 'Versão';

  @override
  String get repeater_cliQuickAdvertise => 'Anunciar';

  @override
  String get repeater_cliQuickClock => 'Relógio';

  @override
  String get repeater_cliQuickClockSync => 'Sincronização do Relógio';

  @override
  String get repeater_cliQuickDiscovery => 'Descobrir Vizinhos';

  @override
  String get repeater_cliQuickRepeatOn => 'Repetição Ligada';

  @override
  String get repeater_cliQuickRepeatOff => 'Repetição Desligada';

  @override
  String get repeater_cliHelpAdvert => 'Envia um pacote de anúncios';

  @override
  String get repeater_cliHelpReboot =>
      'Reinicia o dispositivo. (note, você pode obter \'Timeout\' que é normal)';

  @override
  String get repeater_cliHelpClock =>
      'Exibe a hora atual de cada dispositivo, de acordo com o relógio do dispositivo.';

  @override
  String get repeater_cliHelpPassword =>
      'Define uma nova senha de administrador para o dispositivo.';

  @override
  String get repeater_cliHelpVersion =>
      'Mostra a versão do dispositivo e a data de construção do firmware.';

  @override
  String get repeater_cliHelpClearStats =>
      'Reseta vários contadores de estatísticas para zero.';

  @override
  String get repeater_cliHelpSetAf => 'Define o fator de tempo de ar.';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Habilita ou desabilita o papel do repetidor para este nó.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Servidor de sala) Se \'ligado\', então o login com senha em branco será permitido, mas não poderá Postar na sala. (apenas ler).';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Define o número máximo de saltos de pacotes de inundação de entrada (se for >= máximo, o pacote não é encaminhado)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Define o Limite de Interferência (em dB). O valor padrão é 14. Defina como 0 para desativar a detecção de interferência de canal.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Define o intervalo para resetar o Controlador de Ganho Automático. Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Habilita ou desabilita a funcionalidade de \"double ACKs\".';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Define o intervalo do timer em minutos para enviar um pacote de anúncio local (sem salto). Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Define o intervalo do timer em horas para enviar um pacote de anúncio em massa. Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Define/atualiza a senha do convidado. (para repetidores, os logins de convidados podem enviar a solicitação \"Obter Estatísticas\")';

  @override
  String get repeater_cliHelpSetName => 'Define o nome do anúncio.';

  @override
  String get repeater_cliHelpSetLat =>
      'Define a latitude do mapa de anúncios. (graus decimais)';

  @override
  String get repeater_cliHelpSetLon =>
      'Define a longitude do mapa de anúncios. (graus decimais)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Define completamente novos parâmetros de rádio e salva nas preferências. Requer um comando \"reboot\" para aplicar.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Configurações (experimental) base (deve ser > 1 para efeito) para aplicar um pequeno atraso aos pacotes recebidos, com base na força do sinal/pontuação. Defina como 0 para desativar.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Define um fator multiplicado com o tempo-em-ar para um pacote de modo de inundação e com um sistema de slot aleatório, para atrasar seu encaminhamento. (para diminuir a probabilidade de colisões)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Igual a txdelay, mas para aplicar um atraso aleatório à encaminhamento de pacotes em modo direto.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Ativar/Desativar ponte.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Definir atraso antes de retransmitir pacotes.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Escolha se a ponte retransmitirá pacotes recebidos ou pacotes transmitidos.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Definir a taxa de baud para as pontes rs232.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Definir segredo de ponte para pontes espnow.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Define um fator personalizado para ajustar a voltagem de bateria relatada (apenas suportado em placas selecionadas).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Define parâmetros de rádio temporários para o número especificado de minutos, revertendo para os parâmetros de rádio originais posteriormente. (não salva nas preferências).';

  @override
  String get repeater_cliHelpSetPerm =>
      'Modifica o ACL. Remove a entrada correspondente (pelo prefixo de pubkey) se \"permissions\" for zero. Adiciona uma nova entrada se o pubkey-hex for de comprimento total e não estiver atualmente no ACL. Atualiza a entrada por correspondência de prefixo de pubkey. Os bits de permissão variam conforme o papel do firmware, mas os 2 bits inferiores são: 0 (Guest), 1 (Read only), 2 (Read write), 3 (Admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Obtém tipo de ponte nenhum, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Inicia o registro de pacotes no sistema de arquivos.';

  @override
  String get repeater_cliHelpLogStop =>
      'Para interromper o registro de pacotes no sistema de arquivos.';

  @override
  String get repeater_cliHelpLogErase =>
      'Apaga os logs do pacote do sistema de arquivos.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Mostra uma lista de outros nós de repetição ouvidos através de anúncios zero-hop. Cada linha é id-prefixo-hexadecimal:timestamp:snr-vezes-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Remove a primeira entrada correspondente (por prefixo de chave pública (hexadecimal)) da lista de vizinhos.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'NOTA: isto é uma invocação multi-comando especial. Cada comando subsequente é um nome de região (indentado com espaços para indicar a hierarquia pai, com um espaço mínimo). Terminado enviando uma linha em branco/comando.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Procura região com o prefixo de nome dado (ou \"\\\" para o âmbito global). Responde com \"-> nome-região (nome-pai) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Adiciona ou atualiza uma definição de região com o nome fornecido.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Remove uma definição de região com o nome fornecido. (deve corresponder exatamente e não ter regiões filhas)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Define a permissão de \'F\'luido para a região especificada. (\'\' para o escopo global/legado)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Remove a permissão de \"F\"luido para a região especificada. (NOTA: neste momento NÃO é aconselhável usar isso no escopo global/legado!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Responde com a região \'home\' atual. (Observação aplicada em nenhum lugar ainda, reservado para o futuro)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Define a região \'casa\'.';

  @override
  String get repeater_cliHelpRegionSave =>
      'Persiste a lista/mapa de regiões para o armazenamento.';

  @override
  String get repeater_cliHelpGps =>
      'Mostra o status do GPS. Quando o GPS estiver desligado, responde apenas com \"off\", se estiver ligado, responde com \"on\", status, fix, contagem de satélites.';

  @override
  String get repeater_cliHelpGpsOnOff => 'Alterna o estado de energia do GPS.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Sincroniza o tempo do nó com o relógio GPS.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Define a posição do nó para coordenadas GPS e salvar preferências.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Define a configuração de anúncio da localização do nó:\n- nenhum: não incluir a localização nos anúncios\n- compartilhar: compartilhar a localização GPS (do SensorManager)\n- preferências: anunciar a localização armazenada nas preferências';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Define a configuração do anúncio de localização.';

  @override
  String get repeater_cliHelpIntro =>
      'Toque em um comando para colocá-lo na caixa e depois substitua as partes entre chaves. Toque em um botão get para ler essa configuração. Estes são os comandos do firmware 1.18; firmwares mais antigos podem não ter todos.';

  @override
  String get repeater_cliSectionRadio => 'Rádio';

  @override
  String get repeater_cliSectionPower => 'Energia';

  @override
  String get repeater_cliSectionRegions => 'Regiões';

  @override
  String get repeater_cliSectionSensors => 'Sensores';

  @override
  String get repeater_cliSectionRoom => 'Servidor de sala';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Envia um anúncio que só os rádios ao alcance direto ouvem. Os repetidores não o retransmitem.';

  @override
  String get repeater_cliHelpClockSync =>
      'Acerta o relógio do dispositivo pela hora do seu celular. O relógio só pode avançar.';

  @override
  String get repeater_cliHelpTime =>
      'Acerta o relógio para um horário Unix em segundos. O relógio só pode avançar.';

  @override
  String get repeater_cliHelpBoard =>
      'Mostra o fabricante e o modelo da placa.';

  @override
  String get repeater_cliHelpGetRole =>
      'Mostra a função do firmware, como repetidor ou servidor de sala.';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Mostra a chave pública do dispositivo.';

  @override
  String get repeater_cliHelpClkReboot =>
      'Volta o relógio para maio de 2024 e reinicia. Use quando o relógio estiver adiantado e depois execute clock sync.';

  @override
  String get repeater_cliHelpPowerOff =>
      'Desliga o dispositivo até que o botão dele seja pressionado ou a alimentação seja desligada e religada. shutdown faz o mesmo.';

  @override
  String get repeater_cliHelpStartOta =>
      'Inicia uma atualização de firmware sem fio, nas placas que suportam. A resposta diz como se conectar.';

  @override
  String get repeater_cliHelpRoomPost =>
      'Publica uma mensagem na sala pelo próprio servidor de sala.';

  @override
  String get repeater_cliHelpGetFreq => 'Mostra a frequência do rádio em MHz.';

  @override
  String get repeater_cliHelpSetTxPower =>
      'Define a potência de transmissão LoRa em dBm. Vale na hora.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Define a parcela do tempo que o rádio pode passar transmitindo, em porcentagem. É o fator de tempo de ar em outra unidade.';

  @override
  String get repeater_cliHelpSetCad =>
      'Liga ou desliga a detecção de atividade no canal: o rádio escuta outros sinais LoRa antes de transmitir.';

  @override
  String get repeater_cliHelpSetRxGain =>
      'Liga ou desliga o ganho de recepção reforçado, nos rádios que o têm.';

  @override
  String get repeater_cliHelpSetExtraSf =>
      'Só rádios LR2021: também escuta até mais três fatores de espalhamento.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Define os dados do dono que o dispositivo informa com o nome e a versão quando perguntado. Use | para uma nova linha.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Como flood.max, mas para pacotes de inundação enviados sem região.';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Como flood.max, mas para anúncios. O padrão é 8.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Define com que rigor o repetidor descarta pacotes de inundação que andam em círculo. O padrão é minimal.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Define quantos bytes cada salto acrescenta ao caminho de um pacote: 0 para 1 byte, 1 para 2 bytes, 2 para 3 bytes.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Substitui a identidade do dispositivo por esta chave privada. Reinicie para aplicar. A identidade antiga se perde, a menos que você tenha salvo a chave dela.';

  @override
  String get repeater_cliHelpPower =>
      'Mostra a tensão da bateria e se há alimentação USB, solar ou outra externa conectada.';

  @override
  String get repeater_cliHelpPowerSaving =>
      'Mostra se a economia de energia está ligada.';

  @override
  String get repeater_cliHelpPowerSavingSet =>
      'Liga ou desliga a economia de energia. Placas nRF52 começam a economizar na hora; placas ESP32, depois de 2 minutos.';

  @override
  String get repeater_cliHelpGetPwrmgtSupport =>
      'Mostra se a placa tem gerenciamento de energia.';

  @override
  String get repeater_cliHelpGetPwrmgtSource =>
      'Mostra se o dispositivo funciona com alimentação externa ou com a bateria.';

  @override
  String get repeater_cliHelpGetPwrmgtBootReason =>
      'Mostra por que o dispositivo ligou pela última vez e por que desligou pela última vez.';

  @override
  String get repeater_cliHelpGetPwrmgtBootMv =>
      'Mostra a tensão da bateria na última vez que o dispositivo ligou.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      'Mostra a versão do bootloader, nas placas nRF52.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Pede aos repetidores próximos que respondam, para preencher a lista de vizinhos.';

  @override
  String get repeater_cliHelpRegions =>
      'Lista as regiões e quais podem usar inundação (F).';

  @override
  String get repeater_cliHelpRegionDef =>
      'Adiciona regiões em um só comando: cada nome fica abaixo do anterior. Escreva name|parent para pôr o próximo nome abaixo desse pai.';

  @override
  String get repeater_cliHelpRegionList =>
      'Lista as regiões que podem usar inundação (allowed) ou não (denied).';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Mostra a região padrão: aquela em que saem os pacotes de inundação do próprio dispositivo.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Define a região padrão, ou <null> para nenhuma. Um nome novo é adicionado como região. Salvo na hora.';

  @override
  String get repeater_cliHelpGpsDiag =>
      'Mostra detalhes do GPS para encontrar problemas.';

  @override
  String get repeater_cliHelpSensorList =>
      'Lista as configurações de sensores da placa. Acrescente um número para começar mais abaixo na lista.';

  @override
  String get repeater_cliHelpSensorGet => 'Mostra uma configuração de sensor.';

  @override
  String get repeater_cliHelpSensorSet => 'Altera uma configuração de sensor.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      'Define o canal Wi-Fi para pontes ESP-NOW.';

  @override
  String get repeater_commandsListTitle => 'Lista de Comandos';

  @override
  String get repeater_commandsListNote =>
      'NOTA: para os diversos comandos \"set...\", também existe um comando \"get...\".';

  @override
  String get repeater_general => 'Geral';

  @override
  String get repeater_settingsCategory => 'Configurações';

  @override
  String get repeater_bridge => 'Ponte';

  @override
  String get repeater_logging => 'Registrar';

  @override
  String get repeater_neighborsRepeaterOnly => 'Vizinhos (apenas repetidor)';

  @override
  String get repeater_regionNote =>
      'Os comandos de região foram introduzidos para gerenciar definições e permissões de região.';

  @override
  String get repeater_gpsManagement => 'Gerenciamento GPS';

  @override
  String get repeater_gpsNote =>
      'O comando GPS foi introduzido para gerenciar tópicos relacionados à localização.';

  @override
  String get telemetry_requestTimeout =>
      'Solicitação de telemetria expirou o tempo.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Erro ao carregar a telemetria: $error';
  }

  @override
  String get telemetry_noData => 'Não estão disponíveis dados de telemetria.';

  @override
  String telemetry_updated(String time) {
    return 'Atualizado $time';
  }

  @override
  String get telemetry_thisRepeater => 'Este repetidor';

  @override
  String telemetry_sensor(int channel) {
    return 'Sensor $channel';
  }

  @override
  String get telemetry_humidityLabel => 'Umidade';

  @override
  String get telemetry_pressureLabel => 'Pressão';

  @override
  String get telemetry_lightLabel => 'Luz';

  @override
  String get telemetry_batteryLabel => 'Bateria';

  @override
  String get telemetry_voltageLabel => 'Tensão';

  @override
  String get telemetry_mcuTemperatureLabel => 'Temperatura do MCU';

  @override
  String get telemetry_temperatureLabel => 'Temperatura';

  @override
  String get telemetry_currentLabel => 'Atual';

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
  String get neighbors_receivedData => 'Dados dos Vizinhos Recebidos';

  @override
  String get neighbors_requestTimedOut =>
      'Vizinhos solicitam tempo limite esgotado.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Erro ao carregar vizinhos: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Repetidores Vizinhos';

  @override
  String get neighbors_noData => 'Não estão disponíveis dados de vizinhos.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return '$pubkey Desconhecido';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Ouvido: $time atrás';
  }

  @override
  String get channelPath_title => 'Rótulo de Caminho de Pacote';

  @override
  String get channelPath_viewMap => 'Ver mapa';

  @override
  String get channelPath_otherObservedPaths => 'Outros Caminhos Observados';

  @override
  String get channelPath_repeaterHops => 'Saltos do Repetidor';

  @override
  String get channelPath_noHopDetails =>
      'Os detalhes do pacote não estão disponíveis.';

  @override
  String get channelPath_messageDetails => 'Detalhes da Mensagem';

  @override
  String get channelPath_senderLabel => 'Remetente';

  @override
  String get channelPath_timeLabel => 'Tempo';

  @override
  String get channelPath_repeatsLabel => 'Repete';

  @override
  String channelPath_pathLabel(int index) {
    return 'Caminho $index';
  }

  @override
  String get channelPath_observedLabel => 'Observado';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Rastreamento observado $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Não há dados de localização.';

  @override
  String get channelPath_unknownPath => 'Desconhecido';

  @override
  String get channelPath_floodPath => 'Inundação';

  @override
  String get channelPath_directPath => 'Salvar';

  @override
  String chat_meshTraxBytesLeft(int count) {
    return 'restam $count';
  }

  @override
  String get chat_meshTraxTooLong =>
      'Longo demais para o MeshTrax: vai como mensagem padrão';

  @override
  String get chat_standardMode => 'Padrão';

  @override
  String get chat_switchToStandard => 'Enviar mensagens padrão a este contato';

  @override
  String get chat_switchToMeshTrax =>
      'Enviar mensagens do MeshTrax a este contato';

  @override
  String get chat_sentStandard => 'Mensagem padrão';

  @override
  String channelPath_pickedUpOnItsWay(String hops) {
    return 'Captado no caminho, faltava: $hops';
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
  String get channelPath_mapTitle => 'Mapa de Caminhos';

  @override
  String get channelPath_noRepeaterLocations =>
      'Não estão disponíveis localizações de repetidores para este caminho.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Caminho $index (Primário)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Caminho';

  @override
  String get channelPath_observedPathHeader => 'Rastreamento Observado';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Não estão disponíveis detalhes de voo para este pacote.';

  @override
  String get channelPath_unknownRepeater => 'Repetidor Desconhecido';

  @override
  String get community_title => 'Comunidade';

  @override
  String get community_create => 'Criar Comunidade';

  @override
  String get community_createDesc =>
      'Crie uma nova comunidade e compartilhe via código QR.';

  @override
  String get community_join => 'Junte-se';

  @override
  String get community_joinTitle => 'Junte-se à Comunidade';

  @override
  String community_joinConfirmation(String name) {
    return 'Você gostaria de se juntar à comunidade \"$name\"?';
  }

  @override
  String get community_scanQr => 'Digitalizar a QR Code da Comunidade';

  @override
  String get community_scanInstructions =>
      'Aponte a câmera para um código QR da comunidade';

  @override
  String get community_showQr => 'Mostrar Código QR';

  @override
  String get community_publicChannel => 'Comunidade Pública';

  @override
  String get community_hashtagChannel => 'Hashtag da Comunidade';

  @override
  String get community_name => 'Nome da Comunidade';

  @override
  String get community_enterName => 'Insira o nome da comunidade';

  @override
  String community_created(String name) {
    return 'Comunidade \"$name\" criada';
  }

  @override
  String community_joined(String name) {
    return 'Juntou-se à comunidade \"$name\"';
  }

  @override
  String get community_qrTitle => 'Partilhar Comunidade';

  @override
  String community_qrInstructions(String name) {
    return 'Escanear este código QR para juntar-se a $name';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Os canais de hashtag da comunidade só podem ser acessados por membros da comunidade';

  @override
  String get community_invalidQrCode => 'Código QR da comunidade inválido';

  @override
  String get community_alreadyMember => 'Já é Membro';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Você já é membro de \"$name\".';
  }

  @override
  String get community_addPublicChannel =>
      'Adicionar Canal Público da Comunidade';

  @override
  String get community_addPublicChannelHint =>
      'Adicionar automaticamente o canal público para esta comunidade';

  @override
  String get community_noCommunities =>
      'Ainda não foram adicionadas comunidades.';

  @override
  String get community_scanOrCreate =>
      'Escaneie um código QR ou crie uma comunidade para começar.';

  @override
  String get community_manageCommunities => 'Gerenciar Comunidades';

  @override
  String get community_delete => 'Deixar Comunidade';

  @override
  String community_deleteConfirm(String name) {
    return 'Sair de \"$name\"?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Isso também excluirá $count canal/canais e suas mensagens.';
  }

  @override
  String community_deleted(String name) {
    return 'Saiu da comunidade \"$name\"';
  }

  @override
  String get community_regenerateSecret => 'Regenerar Senha Segura';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Regenerar a chave secreta para \"$name\"? Todos os membros precisarão escanear o novo código QR para continuar a comunicação.';
  }

  @override
  String get community_regenerate => 'Regenerar';

  @override
  String community_secretRegenerated(String name) {
    return 'Senha secreta regenerada para \"$name\"';
  }

  @override
  String get community_updateSecret => 'Atualizar Segredo';

  @override
  String community_secretUpdated(String name) {
    return 'Segredo atualizado para \"$name\"';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Scanar o novo código QR para atualizar o segredo para \"$name\"\n\n\n+++++';
  }

  @override
  String get community_addHashtagChannel => 'Adicionar Hashtag da Comunidade';

  @override
  String get community_addHashtagChannelDesc =>
      'Adicionar um canal de hashtag para esta comunidade';

  @override
  String get community_selectCommunity => 'Selecione Comunidade';

  @override
  String get community_regularHashtag => 'Hashtag Regular';

  @override
  String get community_regularHashtagDesc =>
      'Hashtag público (qualquer pessoa pode participar)';

  @override
  String get community_communityHashtag => 'Hashtag da Comunidade';

  @override
  String get community_communityHashtagDesc =>
      'Apenas para membros da comunidade';

  @override
  String community_forCommunity(String name) {
    return 'Para $name';
  }

  @override
  String get listFilter_tooltip => 'Filtrar e ordenar';

  @override
  String get listFilter_sortBy => 'Ordenar por';

  @override
  String get listFilter_latestMessages => 'Últimas mensagens';

  @override
  String get listFilter_heardRecently => 'Ouvido recentemente';

  @override
  String get listFilter_az => 'A-Z';

  @override
  String get listFilter_filters => 'Filtros';

  @override
  String get listFilter_source => 'Origem';

  @override
  String get listFilter_saved => 'Salvos';

  @override
  String get listFilter_discovered => 'Descobertos';

  @override
  String get listFilter_all => 'Tudo';

  @override
  String get listFilter_favorites => 'Favoritos';

  @override
  String get listFilter_addToFavorites => 'Adicionar aos favoritos';

  @override
  String get listFilter_removeFromFavorites => 'Remover da lista de favoritos';

  @override
  String get listFilter_users => 'Usuários';

  @override
  String get listFilter_repeaters => 'Repetidores';

  @override
  String get listFilter_roomServers => 'Servidores de sala';

  @override
  String get listFilter_unreadOnly => 'Apenas não lido';

  @override
  String get listFilter_newGroup => 'Novo grupo';

  @override
  String get pathTrace_you => 'Você';

  @override
  String get pathTrace_failed => 'Falha no rastreamento de caminho.';

  @override
  String get pathTrace_notAvailable => 'Traçado de caminho não disponível.';

  @override
  String get pathTrace_refreshTooltip => 'Atualizar Path Trace.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Um ou mais dos lúpulos estão sem localização!';

  @override
  String get pathTrace_clearTooltip => 'Limpar caminho';

  @override
  String get pathTrace_tapDestination =>
      'Toque no repetidor que você quer alcançar.';

  @override
  String get pathTrace_pathfinderPicked =>
      'O Pathfinder escolheu o caminho. Toque em Rastrear para testá-lo.';

  @override
  String get pathTrace_pickWay => 'Toque ou digite os repetidores em ordem.';

  @override
  String get pathTrace_pickNext =>
      'Toque ou digite o próximo repetidor, ou toque em Rastrear.';

  @override
  String pathTrace_noWayToPick(String name) {
    return 'O Pathfinder ainda não conhece um caminho até $name. Toque ou digite os repetidores em ordem.';
  }

  @override
  String get pathTrace_to => 'Destino';

  @override
  String get pathTrace_out => 'Ida';

  @override
  String get pathTrace_back => 'Volta';

  @override
  String get pathTrace_backIsGuess =>
      'O mesmo caminho na volta: ainda não se conhece um caminho de volta.';

  @override
  String pathTrace_pathfinderWay(int n) {
    return 'Caminho $n do Pathfinder';
  }

  @override
  String pathTrace_likely(int percent) {
    return '$percent% de chance';
  }

  @override
  String pathTrace_outByWay(int n, int count) {
    return 'Ida pelo caminho $n de $count';
  }

  @override
  String pathTrace_backByWay(int n, int count) {
    return 'Volta pelo caminho $n de $count';
  }

  @override
  String get pathTrace_otherWays => 'Outros caminhos';

  @override
  String get pathTrace_trace => 'Rastrear';

  @override
  String get pathTrace_chooseMyself => 'Escolher o caminho eu mesmo';

  @override
  String get pathTrace_letPathfinder => 'Deixar o Pathfinder escolher';

  @override
  String pathTrace_noWayShort(String name) {
    return 'O Pathfinder ainda não conhece um caminho até $name.';
  }

  @override
  String customPath_to(String name) {
    return 'Para $name';
  }

  @override
  String customPath_full(int n) {
    return 'Um caminho comporta no máximo $n repetidores.';
  }

  @override
  String get repeaterBox_label => 'Adicionar por código ou nome';

  @override
  String repeaterBox_codeLength(int chars) {
    return 'Cada código tem $chars caracteres.';
  }

  @override
  String get repeaterBox_noSuchName => 'Nenhum repetidor tem esse nome.';

  @override
  String repeaterBox_codeUnknown(String code) {
    return 'Nenhum contato tem $code. + adiciona mesmo assim.';
  }

  @override
  String get pathTrace_backSameWay => 'Voltar pelo mesmo caminho';

  @override
  String get pathTrace_levelStrong => 'Forte';

  @override
  String get pathTrace_levelGood => 'Bom';

  @override
  String get pathTrace_levelFair => 'Razoável';

  @override
  String get pathTrace_levelWeak => 'Fraco';

  @override
  String get pathTrace_levelVeryWeak => 'Ruim';

  @override
  String get pathTrace_waiting => 'Enviado. Aguardando o retorno.';

  @override
  String get pathTrace_notSent => 'Não enviado';

  @override
  String get pathTrace_showOnMap => 'Mostrar no mapa';

  @override
  String get repeaterPing_pinging => 'Pingando…';

  @override
  String get repeaterPing_again => 'Pingar de novo';

  @override
  String pathTrace_notSentWidth(int width) {
    return 'Um rastreamento precisa de códigos de repetidor de 1 ou 2 bytes. Este caminho está escrito em códigos de $width bytes.';
  }

  @override
  String get pathTrace_notSentRefused => 'O rádio não aceitou o rastreamento.';

  @override
  String get pathTrace_notSentOffline => 'Não conectado ao rádio.';

  @override
  String get pathTrace_tracing => 'Rastreando…';

  @override
  String pathTrace_tryOf(int n, int total) {
    return 'Tentativa $n de $total';
  }

  @override
  String get pathTrace_tryingAgain => 'Tentando de novo';

  @override
  String get pathTrace_noAnswerSoFar =>
      'Ainda sem resposta. Cada repetidor envia um rastreamento uma só vez, então basta um momento de congestionamento para perdê-lo.';

  @override
  String get pathTrace_reached => 'Chegou';

  @override
  String get pathTrace_noAnswer => 'Sem resposta';

  @override
  String pathTrace_tookFirstTry(String seconds) {
    return '$seconds s · primeira tentativa';
  }

  @override
  String pathTrace_tookTry(String seconds, int n) {
    return '$seconds s · tentativa $n';
  }

  @override
  String get pathTrace_cameLate =>
      'Voltou depois que as tentativas foram abandonadas.';

  @override
  String pathTrace_triesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n tentativas',
      one: '$n tentativa',
    );
    return '$_temp0';
  }

  @override
  String get pathTrace_thereAndBack => 'Ida e volta.';

  @override
  String pathTrace_weakestLink(String from, String to) {
    return 'A ligação mais fraca é de $from para $to.';
  }

  @override
  String get pathTrace_didNotComeBack => 'O rastreamento não voltou.';

  @override
  String get pathTrace_didNotComeBackEither =>
      'O rastreamento não voltou, nem pelo segundo melhor caminho do Pathfinder.';

  @override
  String get pathTrace_again => 'Rastrear de novo';

  @override
  String get pathTrace_changeWay => 'Mudar o caminho';

  @override
  String get contacts_pathTrace => 'Traçado de Caminho';

  @override
  String get contacts_ping => 'Pingar';

  @override
  String get contacts_showOnMap => 'Mostrar no mapa';

  @override
  String get contacts_repeaterPathTrace => 'Traçar caminho para repetidor';

  @override
  String get contacts_repeaterPing => 'Pingar repetidor';

  @override
  String get contacts_roomPathTrace => 'Traçar caminho para o servidor da sala';

  @override
  String get contacts_roomPing => 'Pingar servidor da sala';

  @override
  String get contacts_chatTraceRoute => 'Rastrear rota do caminho';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Rastrear rota para $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Área de Transferência Está Vazia.';

  @override
  String get contacts_invalidAdvertFormat => 'Dados de Contato Inválidos';

  @override
  String get contacts_contactImported => 'Contato foi importado.';

  @override
  String get contacts_contactImportFailed => 'Contato falhou ao ser importado.';

  @override
  String contacts_alreadyInContacts(String name) {
    return '$name já está nos seus contatos.';
  }

  @override
  String get contacts_zeroHopAdvert => 'Anúncio Zero Hop';

  @override
  String get contacts_floodAdvert => 'Anúncio de Inundação';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Copiar Anúncio para Área de Transferência';

  @override
  String get contacts_addContactFromClipboard =>
      'Adicionar Contato da Área de Transferência';

  @override
  String get contacts_ShareContactZeroHop => 'Compartilhar contato por anúncio';

  @override
  String get contacts_shareByAdvertFailed =>
      'O rádio não conseguiu compartilhar este contato. Primeiro ele precisa ouvir o anúncio dele.';

  @override
  String get contacts_zeroHopContactAdvertSent => 'Enviou contato por anúncio.';

  @override
  String get contacts_zeroHopContactAdvertFailed => 'Falha ao enviar contato.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Cópia do anúncio para a Área de Transferência falhou.';

  @override
  String get contacts_addContact => 'Adicionar contato';

  @override
  String get notification_activityTitle => 'Atividade MeshCore';

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mensagens',
      one: 'mensagem',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mensagens de canal',
      one: 'mensagem de canal',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'novos nós',
      one: 'novo nó',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Novo $contactType descoberto';
  }

  @override
  String get notification_receivedNewMessage => 'Nova mensagem recebida';

  @override
  String get settings_gpxExportRepeaters =>
      'Exportar repetidores / servidor de sala para GPX';

  @override
  String get settings_gpxExportRepeatersSubtitle =>
      'Exporta repetidores / roomserver com localização para arquivo GPX.';

  @override
  String get settings_gpxExportContacts => 'Exportar companheiros para GPX';

  @override
  String get settings_gpxExportContactsSubtitle =>
      'Exporta companheiros com uma localização para um arquivo GPX.';

  @override
  String get settings_gpxExportAll => 'Exportar todos os contatos para GPX';

  @override
  String get settings_gpxExportAllSubtitle =>
      'Exporta todos os contatos com uma localização para um arquivo GPX.';

  @override
  String get settings_gpxExportSuccess => 'Arquivo GPX exportado com sucesso.';

  @override
  String get settings_gpxExportNoContacts => 'Nenhum contato para exportar.';

  @override
  String get settings_gpxExportNotAvailable =>
      'Não suportado no seu dispositivo/SO';

  @override
  String get settings_gpxExportError => 'Ocorreu um erro ao exportar.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Localizações do servidor de repetidor e sala';

  @override
  String get settings_gpxExportChat => 'Localizações de companheiros';

  @override
  String get settings_gpxExportAllContacts => 'Todos os locais de contatos';

  @override
  String get settings_gpxExportShareText =>
      'Dados do mapa exportados do MeshTrax';

  @override
  String get settings_gpxExportShareSubject =>
      'MeshTrax exportação de dados de mapa GPX';

  @override
  String get snrIndicator_nearByRepeaters => 'Repetidores Próximos';

  @override
  String get channelLoad_title => 'Carga do canal neste rádio';

  @override
  String get channelLoad_measuring => 'Medindo, cerca de 2 minutos...';

  @override
  String channelLoad_figure(int busy, int errors) {
    return '$busy% ocupado · $errors% erros';
  }

  @override
  String channelLoad_minutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get nearbyHelp_tooltip => 'Sobre esta lista';

  @override
  String get nearbyHelp_intro =>
      'Os repetidores que seu rádio ouve diretamente, e quais deles conseguem ouvir você. Suas mensagens entram na rede mesh por um deles.';

  @override
  String get nearbyHelp_discoverHead => 'Discover';

  @override
  String get nearbyHelp_discover =>
      'Pede a cada repetidor ao alcance que responda. Os que respondem conseguem ouvir você agora. Um repetidor responde no máximo 4 vezes a cada 2 minutos.';

  @override
  String get nearbyHelp_listHead => 'A lista';

  @override
  String get nearbyHelp_answered =>
      'Respondeu ao último Discover: ele ouve você.';

  @override
  String get nearbyHelp_answeredBefore =>
      'Respondeu a um Discover anterior, não ao último.';

  @override
  String get nearbyHelp_heardOnly =>
      'Só ouvido: seu rádio o ouve, mas ele não respondeu.';

  @override
  String get nearbyHelp_shared =>
      'Ouvido por um código curto que vários contatos compartilham. O nome em itálico é o mais próximo deles. Toque na linha para ver todos.';

  @override
  String get nearbyHelp_location => 'A localização dele é conhecida.';

  @override
  String get nearbyHelp_regions =>
      'As regiões que ele repete, perguntadas após um Discover que você inicia.';

  @override
  String get nearbyHelp_up =>
      'Subida: quão bem ele ouviu você. SNR em dB, quanto maior, melhor.';

  @override
  String get nearbyHelp_down =>
      'Descida: quão bem você o ouve. SNR em dB, quanto maior, melhor.';

  @override
  String get nearbyHelp_tap => 'Toque em um repetidor para fazer login nele.';

  @override
  String get channelLoad_helpTitle => 'Carga do canal';

  @override
  String get channelLoad_helpBusy =>
      'Ocupado é quanto do tempo este rádio ouve o canal em uso.';

  @override
  String get channelLoad_helpTick =>
      'A barra mostra os últimos 5 minutos. A marca que a cruza mostra a última hora.';

  @override
  String get channelLoad_helpLimit =>
      'Os rádios de uma rede mesh não se revezam, então os pacotes começam a colidir muito antes de o canal estar cheio. Acima de 25% a rede fica lenta. Acima de 40% muitas mensagens se perdem.';

  @override
  String get channelLoad_helpErrors =>
      'Erros são pacotes que este rádio ouviu mas não conseguiu ler, quase sempre por colisões ou sinais fracos.';

  @override
  String get channelLoad_helpHere =>
      'Tudo isso é a visão do seu próprio rádio, onde ele está agora. O local importa: mova-o e a lista e a carga mudam. Um repetidor num morro ouve mais da rede e pode estar bem mais ocupado.';

  @override
  String get snrIndicator_lastSeen => 'Visto pela última vez';

  @override
  String get contactsSettings_title => 'Configurações de contatos';

  @override
  String get contactsSettings_autoAddTitle => 'Descoberta Automática';

  @override
  String get contactsSettings_otherTitle =>
      'Outras configurações relacionadas a contatos';

  @override
  String get contactsSettings_autoAddUsersTitle =>
      'Adicionar usuários automaticamente';

  @override
  String get contactsSettings_autoAddUsersSubtitle =>
      'Permitir que o companheiro adicione automaticamente os usuários descobertos.';

  @override
  String get contactsSettings_autoAddRepeatersTitle =>
      'Adicionar repetidores automaticamente';

  @override
  String get contactsSettings_autoAddRepeatersSubtitle =>
      'Permitir que o companheiro adicione automaticamente os repetidores descobertos.';

  @override
  String get contactsSettings_autoAddRoomServersTitle =>
      'Adicionar automaticamente servidores de sala';

  @override
  String get contactsSettings_autoAddRoomServersSubtitle =>
      'Permitir que o companheiro adicione automaticamente os servidores de salas descobertos.';

  @override
  String get contactsSettings_autoAddSensorsTitle =>
      'Adicionar sensores automaticamente';

  @override
  String get contactsSettings_autoAddSensorsSubtitle =>
      'Permitir que o companheiro adicione automaticamente sensores descobertos.';

  @override
  String get contactsSettings_overwriteOldestTitle =>
      'Sobrescrever o Mais Antigo';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Quando a lista de contatos estiver cheia, o contato mais antigo não favoritado será substituído.';

  @override
  String get discoveredContacts_Title => 'Contatos Descobertos';

  @override
  String get discoveredContacts_noMatching => 'Nenhum contato correspondente';

  @override
  String get listFilter_searchHint => 'Pesquisar...';

  @override
  String get discoveredContacts_searchHint => 'Pesquisar contatos descobertos';

  @override
  String get discoveredContacts_contactAdded => 'Contato adicionado';

  @override
  String get discoveredContacts_addContact => 'Adicionar Contato';

  @override
  String get discoveredContacts_deleteContact => 'Excluir Contato';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Excluir contatos descobertos';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Tem certeza de que deseja excluir todos os contatos descobertos?';

  @override
  String get chat_sendCooldown =>
      'Por favor, aguarde um momento antes de reenviar.';

  @override
  String get chat_notConnected =>
      'Não conectado a um rádio. Mensagem não enviada.';

  @override
  String get appSettings_jumpToOldestUnread =>
      'Vá para a mensagem mais antiga não lida';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Ao abrir uma conversa com mensagens não lidas, role para a primeira mensagem não lida, em vez da mais recente.';

  @override
  String get appSettings_languageHu => 'Húngaro';

  @override
  String get appSettings_languageJa => 'Japonês';

  @override
  String get appSettings_languageKo => 'Coreano';

  @override
  String get radioStats_screenTitle => 'Estatísticas de rádio';

  @override
  String get radioStats_notConnected =>
      'Conecte-se a um dispositivo para visualizar estatísticas de rádio.';

  @override
  String get radioStats_firmwareTooOld =>
      'As estatísticas de rádio exigem o firmware v8 ou uma versão mais recente.';

  @override
  String get radioStats_waiting => 'Aguardando dados…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Nível de ruído: $noiseDbm dBm';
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
    return 'Tempo de transmissão da TX (total): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Tempo de uso do RX (total): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Nível de ruído (dBm) em amostras recentes.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Nível de ruído: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Obtendo estatísticas de rádio…';

  @override
  String get radioStats_settingsTile => 'Estatísticas de rádio';

  @override
  String get radioStats_settingsSubtitle =>
      'Nível de ruído, RSSI, SNR e tempo de transmissão';

  @override
  String get translation_title => 'Tradução';

  @override
  String get translation_enableTitle => 'Ativar a tradução';

  @override
  String get translation_enableSubtitle =>
      'Traduzir mensagens recebidas e permitir a tradução antes do envio.';

  @override
  String get translation_composerTitle => 'Traduza antes de enviar';

  @override
  String get translation_composerSubtitle =>
      'Controla o estado padrão do ícone de tradução do compositor.';

  @override
  String get translation_targetLanguage => 'Língua-alvo';

  @override
  String get translation_useAppLanguage => 'Utilize o idioma da aplicação';

  @override
  String get translation_downloadedModelLabel => 'Modelo baixado';

  @override
  String get translation_presetModelLabel =>
      'Modelo pré-definido da Hugging Face';

  @override
  String get translation_manualUrlLabel => 'URL do modelo manual';

  @override
  String get translation_downloadModel => 'Baixar modelo';

  @override
  String get translation_downloading => 'Baixando...';

  @override
  String get translation_working => 'Trabalhando...';

  @override
  String get translation_stop => 'Pare';

  @override
  String get translation_mergingChunks =>
      'Combinando os fragmentos baixados em um único arquivo...';

  @override
  String get translation_downloadedModels => 'Modelos baixados';

  @override
  String get translation_deleteModel => 'Excluir modelo';

  @override
  String get translation_modelDownloaded => 'Modelo de tradução baixado.';

  @override
  String get translation_downloadStopped => 'Download interrompido.';

  @override
  String translation_downloadFailed(String error) {
    return 'Falha na descarga: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Insira primeiro a URL do modelo.';

  @override
  String get scanner_linuxPairingShowPin => 'Mostrar PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Ocultar PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'PIN de emparelhamento Bluetooth';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Insira o PIN para $deviceName (deixe em branco se não houver).';
  }

  @override
  String get translation_messageTranslation => 'Tradução da mensagem';

  @override
  String get translation_translateBeforeSending => 'Traduzir antes de enviar';

  @override
  String get translation_composerEnabledHint =>
      'As mensagens serão traduzidas antes de serem enviadas.';

  @override
  String get translation_composerDisabledHint =>
      'Envie mensagens no idioma original, conforme digitado.';

  @override
  String translation_translateTo(String language) {
    return 'Traduzir para $language';
  }

  @override
  String get translation_translationOptions => 'Opções de tradução';

  @override
  String get translation_systemLanguage => 'Idioma do sistema';

  @override
  String get routing_title => 'Roteamento';

  @override
  String routing_route(String route) {
    return 'Caminho salvo: $route';
  }

  @override
  String get routing_noRoute =>
      'nenhum ainda — a próxima mensagem vai por inundação e aprende um';

  @override
  String get routing_noRoutePathfinder => 'nenhum ainda';

  @override
  String get routing_auto => 'Automático';

  @override
  String get routing_autoSubtitle =>
      'Usa o caminho salvo no rádio. Recomendado.';

  @override
  String get routing_pathfinderOn =>
      'Pathfinder ligado: tenta primeiro as rotas aprendidas';

  @override
  String get routing_flood => 'Sempre por inundação';

  @override
  String get routing_floodSubtitle =>
      'Toda mensagem vai para a rede mesh inteira';

  @override
  String get routing_custom => 'Caminho personalizado';

  @override
  String get routing_customSubtitle => 'Escolha você mesmo os repetidores';

  @override
  String get routing_forget => 'Redefinir caminho';

  @override
  String get routing_forgetDone =>
      'Caminho redefinido. A próxima mensagem vai por inundação e aprende um novo.';

  @override
  String get routing_forgetDonePathfinder => 'Caminho redefinido.';

  @override
  String get routing_pathfinder => 'O que o Pathfinder sabe';

  @override
  String get routing_pathfinderSubtitle =>
      'Repetidores que ouvem você e o contato, e rotas aprendidas de ida e volta';

  @override
  String get path_direct => 'Direto — sem repetidores';

  @override
  String get path_directSubtitle =>
      'Só quando o contato consegue ouvir este rádio diretamente';

  @override
  String get chat_kindFlood => 'inundação';

  @override
  String get chat_kindDirect => 'direto';

  @override
  String chat_kindRoute(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'saltos',
      one: 'salto',
    );
    return 'rota ($count $_temp0)';
  }

  @override
  String get chat_statusQueued => 'Na fila';

  @override
  String get chat_channelNoSign => 'Enviado · nenhum sinal de quem recebeu';

  @override
  String chat_sentByItsClock(String time) {
    return 'enviado $time pelo relógio do remetente';
  }

  @override
  String chat_narrowHashNotice(String name) {
    return 'O rádio de $name envia códigos de repetidor curtos (1 byte). O Pathfinder não consegue aprender rotas até esse contato enquanto o rádio dele não usar códigos de 2 bytes.';
  }

  @override
  String chat_statusSending(String kind) {
    return 'Enviando · $kind';
  }

  @override
  String chat_statusRetrying(int attempt, int max, String kind) {
    return 'Tentando de novo · $kind · tentativa $attempt de $max';
  }

  @override
  String chat_statusDelivered(String kind, String secs) {
    return 'Recebido · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredAttempt(int attempt, String kind, String secs) {
    return 'Recebido na tentativa $attempt · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredLate(String kind, String secs) {
    return 'Recebido com atraso · $kind · $secs s';
  }

  @override
  String chat_statusDeliveredShort(String secs) {
    return 'Recebido · $secs s';
  }

  @override
  String chat_statusFailed(int attempts) {
    String _temp0 = intl.Intl.pluralLogic(
      attempts,
      locale: localeName,
      other: 'tentativas',
      one: 'tentativa',
    );
    return 'Falhou após $attempts $_temp0 · toque para reenviar';
  }

  @override
  String get chat_statusFailedShort => 'Falhou · toque para reenviar';

  @override
  String get chat_resending => 'Reenviando';

  @override
  String get pathfinderHelp_title => 'O que o Pathfinder faz';

  @override
  String get pathfinderHelp_what =>
      'Seu rádio guarda uma rota para cada contato. Quando uma mensagem por essa rota falha, o MeshTrax a manda por inundação para a rede mesh inteira. O Pathfinder escuta tudo o que o rádio ouve: anúncios de repetidores, conversas nos canais, mensagens de outras pessoas. Com isso, ele monta um mapa de quais repetidores se ouvem entre si, quais ouvem você e quais ouvem cada um dos seus contatos.';

  @override
  String get pathfinderHelp_how =>
      'Quando você envia uma mensagem, o Pathfinder tenta primeiro a melhor rota que conhece, depois a segunda melhor, e só usa a inundação como último recurso. Um ícone de caminho âmbar marca uma mensagem que saiu por uma rota do Pathfinder.';

  @override
  String get pathfinderHelp_learning =>
      'Ele precisa de tempo. Um mapa recém-criado não sabe nada, então no começo suas mensagens usam a inundação até ele aprender uma rota. Depois de algumas horas ouvindo no mesmo lugar, ele começa a oferecer rotas, e cada entrega ou falha o ensina um pouco mais. No primeiro dia, não espere muito dele, e sempre que você mudar de lugar ele volta a render menos.';

  @override
  String get pathfinderHelp_discover =>
      'Quando não tem certeza de quais repetidores conseguem ouvir você aqui, o Pathfinder envia um Discover curto (no máximo um a cada 10 minutos, e só depois de um envio falhar) e, se o seu rádio tiver GPS, guarda neste celular quais repetidores ouviram você em cada área de cerca de 500 m, nunca a sua localização exata.';

  @override
  String get pathfinderHelp_off =>
      'Se você desligar o Pathfinder, o rádio volta a rotear exatamente como antes.';

  @override
  String get pathfinderHelp_dontShowAgain => 'Não mostrar novamente';

  @override
  String get pathfinderHelp_ok => 'OK';

  @override
  String get settings_pathGraph => 'Pathfinder';

  @override
  String get settings_pathGraphSubtitle =>
      'Aprende rotas com tudo o que o rádio ouve e tenta primeiro as melhores quando você envia uma DM. Um ícone de caminho âmbar marca uma mensagem enviada por uma rota do Pathfinder.';

  @override
  String get map_routeAndTrace => 'Rota e rastreamento';

  @override
  String get map_pathfinderTrace => 'Rastrear ida e volta';

  @override
  String get map_pathfinderTraceSubtitle =>
      'Ida pela melhor rota do Pathfinder, volta pela melhor rota de volta';

  @override
  String get map_routeBackMirrored =>
      'Nenhuma rota de volta conhecida ainda — voltando pelo mesmo caminho';

  @override
  String get map_traceHelpTitle => 'Botões de rastreamento de caminho';

  @override
  String get map_traceHelpCustom =>
      'Digite ou escolha você mesmo os repetidores.';

  @override
  String get map_traceHelpRun =>
      'Envia um rastreamento pelos repetidores que você tocou, só de ida.';

  @override
  String get map_traceHelpThereAndBack => 'Ida e volta';

  @override
  String get map_traceHelpThereAndBackSubtitle =>
      'Envia o rastreamento e depois o traz de volta pelos mesmos repetidores, na ordem inversa.';

  @override
  String get map_traceHelpPathfinder =>
      'O Pathfinder escolhe a melhor rota passando pelos dois últimos repetidores que você tocou, e a melhor rota de volta até você. O resultado ensina ao Pathfinder quais ligações funcionam de verdade. Precisa de dois repetidores tocados.';

  @override
  String get map_traceHelpRemoveLast => 'Tira o último repetidor do caminho.';

  @override
  String get map_traceHelpCancel =>
      'Para de montar o rastreamento. Aparece antes de você tocar em qualquer repetidor.';

  @override
  String get chat_resendingByRoute => 'Reenviando pela rota definida';

  @override
  String get room_mute => 'Silenciar sala';

  @override
  String get room_unmute => 'Reativar som da sala';

  @override
  String get room_roleAdmin => 'admin';

  @override
  String get room_roleMember => 'membro';

  @override
  String get room_roleReadOnly => 'somente leitura';

  @override
  String room_clockOff(int minutes) {
    return 'O relógio da sala difere cerca de $minutes min — os horários das mensagens podem estar errados';
  }

  @override
  String get room_fixClock => 'Acertar relógio';

  @override
  String get room_clockSyncSent => 'Sincronização de relógio enviada à sala';

  @override
  String get room_readOnlyNotice =>
      'Somente leitura: a sala não aceitou sua senha, suas mensagens não chegarão aos outros membros.';

  @override
  String get room_postAnnouncement => 'Publicar aviso';

  @override
  String get room_postAnnouncementSubtitle =>
      'Enviar uma mensagem da própria sala a todos os membros';

  @override
  String get room_announcementSent => 'Aviso publicado';

  @override
  String get room_announcementFailed => 'Falha ao publicar o aviso';

  @override
  String get room_users => 'Usuários da sala';

  @override
  String get room_usersSubtitle => 'Ver admins e definir funções';

  @override
  String get room_usersAdminsNote =>
      'A sala só lista seus admins. Membros com a senha da sala não aparecem.';

  @override
  String get room_usersLoadFailed =>
      'Não foi possível carregar a lista de admins';

  @override
  String get room_setUserRole => 'Definir função';

  @override
  String get room_removeAccess => 'Remover acesso';

  @override
  String get room_removeOnlyUnknown =>
      'Este usuário não está nos seus contatos; só pode ser removido, não alterado.';

  @override
  String get room_roleUpdated => 'Função atualizada';

  @override
  String get room_roleUpdateFailed => 'Falha ao alterar a função';

  @override
  String get room_postsStored => 'Mensagens guardadas';

  @override
  String get room_postsDelivered => 'Mensagens entregues';

  @override
  String get room_reloadPosts => 'Recarregar mensagens recentes';

  @override
  String get room_reloadPostsExplain =>
      'Pede à sala para reenviar as mensagens recentes (guarda até 32). A senha da sala será solicitada. As mensagens que você já tem são mantidas.';

  @override
  String get room_reloadFailed => 'Não foi possível redefinir a sala no rádio';

  @override
  String get companionCli_title => 'Linha de comando';

  @override
  String get companionCli_settingsSubtitle =>
      'Digite comandos de texto para este rádio';

  @override
  String get companionCli_rebooting => 'Reiniciando o rádio…';

  @override
  String get companionCli_cancelled => 'Cancelado';

  @override
  String get companionCli_poweringOff => 'Desligando o rádio…';

  @override
  String get companionCli_noReply => 'Sem resposta do rádio. Tente de novo.';

  @override
  String get companionCli_powerOffTitle => 'Desligar o rádio?';

  @override
  String get companionCli_powerOffBody =>
      'Ele fica desligado até você apertar o botão dele ou conectá-lo à energia.';

  @override
  String get companionCli_powerOff => 'Desligar';

  @override
  String get companionCli_quickBoard => 'Placa';

  @override
  String get companionCli_quickWifiStatus => 'Status do Wi‑Fi';

  @override
  String get companionCli_quickWifiAddress => 'Endereço do Wi‑Fi';

  @override
  String get companionCli_helpBoard =>
      'Mostra o fabricante e o modelo da placa.';

  @override
  String get companionCli_helpReboot => 'Reinicia o rádio.';

  @override
  String get companionCli_helpPowerOff => 'Desliga o rádio.';

  @override
  String get companionCli_helpSetPin =>
      'Define o PIN de pareamento Bluetooth. Vale após reiniciar.';

  @override
  String get companionCli_helpSetTzOffset =>
      'Define as horas somadas ao UTC para o relógio na tela do próprio rádio (-12 a +14).';

  @override
  String get companionCli_helpSetTx =>
      'Define a potência de transmissão em dBm. Vale na hora.';

  @override
  String get companionCli_helpSetIntThresh =>
      'Define o limite de interferência em dB. 0 desliga a detecção de interferência.';

  @override
  String get companionCli_helpSetCad =>
      'Escuta outros rádios antes de transmitir (detecção de atividade no canal).';

  @override
  String get companionCli_helpSetRxGain =>
      'Ganho de recepção reforçado, em rádios SX126x.';

  @override
  String get companionCli_helpSetPathHashMode =>
      'Bytes por repetidor numa rota: 0 = 1 byte, 1 = 2 bytes, 2 = 3 bytes.';

  @override
  String get companionCli_helpWifiStatus =>
      'Mostra se o rádio está na rede Wi‑Fi.';

  @override
  String get companionCli_helpWifiIp =>
      'Mostra o endereço do rádio na rede Wi‑Fi.';

  @override
  String get companionCli_helpWifiSsid =>
      'Define o nome da rede Wi‑Fi. Vale após reiniciar.';

  @override
  String get companionCli_helpWifiPwd =>
      'Define a senha do Wi‑Fi. Vale após reiniciar.';

  @override
  String get companionCli_helpWifiEnabled =>
      'Liga (1) ou desliga (0) o Wi‑Fi. Vale após reiniciar.';

  @override
  String get companionCli_helpWifiClear =>
      'Esquece a rede Wi‑Fi. Vale após reiniciar.';

  @override
  String get companionCli_remoteNoReply =>
      'Sem resposta. O outro rádio precisa do firmware 1.18 ou mais recente e precisa permitir que você use a linha de comando dele.';

  @override
  String get companionCli_remoteSentNoAnswer =>
      'Enviado. Um rádio não responde a uma reinicialização nem a um desligamento.';

  @override
  String companionCli_blocked(String name, String command) {
    return '$name tentou usar a linha de comando do seu rádio: \"$command\". Não foi permitido.';
  }

  @override
  String companionCli_blockedBody(String command) {
    return 'Tentou usar a linha de comando do seu rádio: \"$command\". Não foi permitido.';
  }

  @override
  String get contact_remoteCli => 'Permitir linha de comando remota';

  @override
  String get contact_remoteCliSubtitle =>
      'Deixa este contato executar comandos no seu rádio';

  @override
  String contact_remoteCliWarningTitle(String name) {
    return 'Deixar $name controlar seu rádio?';
  }

  @override
  String contact_remoteCliWarning(String name) {
    return '$name poderá mudar as configurações do seu rádio, ver sua senha do Wi‑Fi, renomear o rádio e reiniciá-lo ou desligá-lo. Só permita para alguém em quem você confia totalmente.';
  }

  @override
  String get contact_remoteCliAllow => 'Permitir';

  @override
  String get connection_secondApp =>
      'Outro app está conectado a este rádio. Mensagens e configurações podem se misturar. Feche o outro app.';

  @override
  String get wifi_title => 'Wi‑Fi';

  @override
  String get wifi_settingsSubtitle => 'Rede, senha e conexão';

  @override
  String get wifi_use => 'Usar Wi‑Fi';

  @override
  String get wifi_networkName => 'Nome da rede';

  @override
  String get wifi_password => 'Senha';

  @override
  String get wifi_passwordUnchanged => 'Sem alteração';

  @override
  String get wifi_showPassword => 'Mostrar senha';

  @override
  String get wifi_nameMissing => 'Digite o nome da rede';

  @override
  String get wifi_nameTooLong =>
      'O nome da rede é longo demais (no máximo 32 bytes)';

  @override
  String get wifi_passwordTooLong =>
      'A senha é longa demais (no máximo 63 bytes)';

  @override
  String get wifi_savedRestart =>
      'Salvo. As mudanças de Wi‑Fi valem depois que o rádio reiniciar.';

  @override
  String get wifi_forget => 'Esquecer rede';

  @override
  String get wifi_forgetConfirm =>
      'Esquecer esta rede Wi‑Fi? O rádio deixa de usar Wi‑Fi depois de reiniciar.';

  @override
  String wifi_notAccepted(String reply) {
    return 'O rádio não aceitou isso: $reply';
  }

  @override
  String get wifi_noReply => 'Sem resposta do rádio. Tente de novo.';

  @override
  String get wifi_restartTitle => 'Reiniciar o rádio?';

  @override
  String get wifi_later => 'Depois';

  @override
  String get wifi_loadFailed =>
      'Não foi possível ler as configurações de Wi‑Fi do rádio.';

  @override
  String wifi_connectedTo(String address) {
    return 'Conectado · $address';
  }

  @override
  String get wifi_notConnected => 'Não conectado ao Wi‑Fi';

  @override
  String wifi_portNote(int port) {
    return 'Apps na mesma rede podem se conectar pela porta $port';
  }

  @override
  String get wifi_connectOverWifi => 'Conectar via Wi‑Fi';

  @override
  String wifi_connectOverWifiBody(String address, int port) {
    return 'O MeshTrax vai se desconectar deste rádio e abrir a tela TCP com $address, porta $port já preenchidos. Lá, toque em Conectar.';
  }

  @override
  String get wifi_noteRestart =>
      'As mudanças valem depois que o rádio reiniciar.';

  @override
  String get wifi_noteSecurity =>
      'Qualquer pessoa na sua rede Wi‑Fi pode se conectar ao rádio pela porta 5000. Não há senha para isso.';

  @override
  String get wifi_noteBattery =>
      'O Wi‑Fi mantém o rádio acordado, então a bateria acaba mais rápido.';

  @override
  String get wifi_noteWrongPassword =>
      'Se a senha estiver errada, o rádio continua tentando a cada poucos segundos. O Bluetooth continua funcionando.';

  @override
  String get room_selfDemoteWarning =>
      'Você está alterando seu próprio acesso. Se abrir mão da função de admin, só o console da sala pode devolvê-la.';

  @override
  String get scanner_offlineMaps => 'Mapas offline';

  @override
  String get appSettings_offlineMaps => 'Mapas offline';

  @override
  String get appSettings_offlineMapsNone => 'Nenhum baixado';

  @override
  String appSettings_offlineMapsRegions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regiões',
      one: '1 região',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsChartAreas(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áreas de cartas',
      one: '1 área de cartas',
    );
    return '$_temp0';
  }

  @override
  String appSettings_offlineMapsUpdates(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count atualizações disponíveis',
      one: '1 atualização disponível',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_mapDownloadsWifiOnly => 'Baixar só no Wi‑Fi';

  @override
  String get appSettings_mapDownloadsWifiOnlySubtitle =>
      'Os downloads esperam o Wi‑Fi';

  @override
  String get offlineMaps_title => 'Mapas offline';

  @override
  String get offlineMaps_tabMaps => 'Mapas';

  @override
  String get offlineMaps_tabCharts => 'Cartas';

  @override
  String get offlineMaps_chartsNotice => 'Não serve para navegação · Por quê?';

  @override
  String offlineMaps_chartsSuggested(String coast) {
    return 'Sugeridas · $coast';
  }

  @override
  String get offlineMaps_chartsByCoast => 'Áreas de cartas por costa';

  @override
  String offlineMaps_chartsCoastSummary(int count, String size) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áreas',
      one: '1 área',
    );
    return '$_temp0 · $size';
  }

  @override
  String offlineMaps_chartsDownloadedCount(int count) {
    return '$count baixadas';
  }

  @override
  String offlineMaps_chartsSelectedCount(int count) {
    return '$count selecionadas';
  }

  @override
  String get offlineMaps_selectAll => 'Selecionar tudo';

  @override
  String get offlineMaps_clearSelection => 'Limpar';

  @override
  String offlineMaps_chartsAlsoIn(String coasts) {
    return 'Também em $coasts';
  }

  @override
  String get offlineMaps_chartsNotAvailable => 'Ainda não disponível';

  @override
  String get offlineMaps_chartsHint =>
      'As cartas da NOAA são escolhidas por costa, na aba Cartas.';

  @override
  String offlineMaps_chartsName(String area) {
    return 'Cartas NOAA de $area';
  }

  @override
  String offlineMaps_chartsAreaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count áreas',
      one: '1 área',
    );
    return '$_temp0';
  }

  @override
  String get offlineMaps_tabDownloaded => 'Baixados';

  @override
  String get offlineMaps_refresh => 'Procurar mapas novos';

  @override
  String get offlineMaps_loading => 'Carregando mapas disponíveis…';

  @override
  String get offlineMaps_serverError =>
      'Não foi possível acessar o servidor de mapas';

  @override
  String get offlineMaps_unavailable => 'Ainda não há mapas disponíveis';

  @override
  String get offlineMaps_unavailableHint => 'Tente de novo mais tarde.';

  @override
  String get offlineMaps_chartsUnavailable =>
      'Ainda não há cartas da NOAA disponíveis';

  @override
  String offlineMaps_cachedFrom(String date) {
    return 'Mostrando a lista de $date';
  }

  @override
  String get offlineMaps_needsNewerApp =>
      'Atualize o MeshTrax para obter os mapas mais recentes.';

  @override
  String get offlineMaps_world => 'Mundo';

  @override
  String get offlineMaps_suggested => 'Sugeridos';

  @override
  String get offlineMaps_regions => 'Regiões';

  @override
  String offlineMaps_regionsIn(String name) {
    return 'Regiões em $name';
  }

  @override
  String offlineMaps_inside(int count) {
    return '$count dentro';
  }

  @override
  String offlineMaps_storageUsed(String size) {
    return '$size de mapas offline neste dispositivo';
  }

  @override
  String offlineMaps_storageUsedCard(String size) {
    return '$size de mapas offline no cartão SD';
  }

  @override
  String get offlineMaps_storeOn => 'Salvar mapas em';

  @override
  String get offlineMaps_storeOnCard => 'Cartão SD';

  @override
  String get offlineMaps_storeOnPhone => 'Este celular';

  @override
  String offlineMaps_spaceFree(String size) {
    return '$size livres';
  }

  @override
  String get offlineMaps_cardNotIn => 'Não está no celular';

  @override
  String offlineMaps_moveToCardProgress(String done, String total) {
    return 'Movendo os mapas para o cartão SD: $done de $total';
  }

  @override
  String offlineMaps_moveToPhoneProgress(String done, String total) {
    return 'Movendo os mapas para este celular: $done de $total';
  }

  @override
  String get offlineMaps_moveCopied =>
      'Os mapas foram copiados. Feche o MeshTrax e abra-o de novo para terminar de movê-los.';

  @override
  String get offlineMaps_moveWaiting =>
      'Os mapas foram copiados. Para terminar de movê-los, deixe os downloads de mapas terminarem ou cancele-os, depois feche o MeshTrax e abra-o de novo.';

  @override
  String get offlineMaps_moveReopen =>
      'Feche o MeshTrax e abra-o de novo para salvar os mapas neste celular.';

  @override
  String offlineMaps_moveNoRoom(String needed, String free) {
    return 'Espaço insuficiente para mover os mapas: $needed necessários, $free livres.';
  }

  @override
  String offlineMaps_downloadNoRoom(String needed, String free) {
    return 'Espaço insuficiente para baixar: $needed necessários, $free livres.';
  }

  @override
  String offlineMaps_moveFailed(String error) {
    return 'A transferência dos mapas parou: $error';
  }

  @override
  String get offlineMaps_cardOut =>
      'O cartão SD com seus mapas não está no celular. Coloque-o de volta e abra o MeshTrax de novo, ou salve os mapas neste celular.';

  @override
  String get offlineMaps_cardTakenOut =>
      'O cartão SD com seus mapas foi removido. Coloque-o de volta, depois feche o MeshTrax e abra-o de novo.';

  @override
  String get offlineMaps_cardBack =>
      'O cartão SD voltou. Feche o MeshTrax e abra-o de novo para usar os mapas dele.';

  @override
  String get offlineMaps_downloadsWaitCard =>
      'Os downloads esperam: o cartão SD com seus mapas foi removido.';

  @override
  String offlineMaps_updates(int count) {
    return 'Atualizações ($count)';
  }

  @override
  String offlineMaps_updateAll(String size) {
    return 'Atualizar tudo $size';
  }

  @override
  String get offlineMaps_downloading => 'Baixando';

  @override
  String get offlineMaps_update => 'Atualizar';

  @override
  String offlineMaps_downloadedOn(String date) {
    return 'Baixado em $date';
  }

  @override
  String get offlineMaps_updateAvailable => 'Atualização disponível';

  @override
  String get offlineMaps_otherFiles => 'Outros arquivos de mapa';

  @override
  String get offlineMaps_emptyTitle => 'Ainda não há mapas offline';

  @override
  String get offlineMaps_emptyBody =>
      'Baixe uma região para usar o mapa sem conexão.';

  @override
  String get offlineMaps_findMaps => 'Encontrar mapas';

  @override
  String offlineMaps_deleteTitle(String name) {
    return 'Excluir $name?';
  }

  @override
  String offlineMaps_deleteBody(String size) {
    return 'Isso libera $size. Você pode baixar de novo depois.';
  }

  @override
  String offlineMaps_deleteOtherBody(String size) {
    return 'Isso libera $size. Não está no catálogo de mapas, então não pode ser baixado de novo.';
  }

  @override
  String offlineMaps_deleted(String name) {
    return '$name excluído';
  }

  @override
  String offlineMaps_bytesProgress(String done, String total) {
    return '$done de $total';
  }

  @override
  String get offlineMaps_kindMap => 'Mapa';

  @override
  String get offlineMaps_kindMapDetail =>
      'Ruas, trilhas e lugares do OpenStreetMap';

  @override
  String get offlineMaps_kindContours => 'Curvas de nível';

  @override
  String get offlineMaps_kindContoursDetail =>
      'Linhas de altitude, também usadas para linha de visão';

  @override
  String get offlineMaps_kindUsgs => 'Mapa topográfico USGS';

  @override
  String get offlineMaps_kindUsgsDetail => 'Trilhas, rios, reservas';

  @override
  String get offlineMaps_kindTerrain => 'Sombreamento de relevo';

  @override
  String get offlineMaps_kindTerrainDetail =>
      'Morros e montanhas, sombreados sob o mapa';

  @override
  String get offlineMaps_kindCharts => 'Cartas da NOAA';

  @override
  String get offlineMaps_usOnly => 'Só Estados Unidos';

  @override
  String offlineMaps_download(String size) {
    return 'Baixar $size';
  }

  @override
  String get offlineMaps_downloadTotal => 'Baixar';

  @override
  String offlineMaps_largeDownload(String size) {
    return 'Download grande ($size). Use Wi‑Fi e deixe o dispositivo carregando.';
  }

  @override
  String get offlineMaps_waiting => 'Aguardando…';

  @override
  String get offlineMaps_checking => 'Verificando download…';

  @override
  String get offlineMaps_retrying => 'Tentando de novo…';

  @override
  String offlineMaps_failed(String error) {
    return 'Falha no download: $error';
  }

  @override
  String get offlineMaps_pause => 'Pausar';

  @override
  String get offlineMaps_resume => 'Retomar';

  @override
  String get offlineMaps_deleteRegion => 'Excluir região';

  @override
  String get offlineMaps_notInCatalogue => 'Não disponível para esta região';

  @override
  String get offlineMaps_notificationRunning => 'Baixando';

  @override
  String get offlineMaps_notificationPaused => 'Download pausado';

  @override
  String get offlineMaps_notificationFailed => 'Falha no download';

  @override
  String get map_notForNavigation => 'Não serve para navegação';

  @override
  String get map_chartsNoticeIntro =>
      'O MeshTrax desenha estas cartas a partir dos dados de cartas da NOAA para ajudar você a ver a água ao redor dos seus rádios e planejar. Elas não são cartas oficiais. Não navegue por elas.';

  @override
  String get map_chartsNoticeWhy => 'Por quê:';

  @override
  String get map_chartsNoticeOutOfDate =>
      'Elas ficam desatualizadas. A NOAA corrige suas cartas o tempo todo; uma carta baixada fica como está até você atualizá-la em Mapas offline.';

  @override
  String get map_chartsNoticeLeftOut =>
      'Elas omitem coisas. Muitos símbolos, setores de luz e notas das cartas não são desenhados, e alguns rótulos só aparecem com mais zoom.';

  @override
  String get map_chartsNoticePositions =>
      'As posições podem estar erradas ou desatualizadas. O GPS pode errar por 10 m (30 ft) ou mais, e um nó só está onde informou pela última vez.';

  @override
  String get map_chartsNoticeNotPlotter =>
      'O MeshTrax não é um plotter cartográfico certificado.';

  @override
  String get map_chartsNoticeUse =>
      'Para navegar, use cartas da NOAA oficiais e atualizadas (em papel, ou ENCs da NOAA num plotter cartográfico certificado) com os Avisos aos Navegantes mais recentes.';

  @override
  String get map_downloadForDetail => 'Baixe uma região para ver detalhes';

  @override
  String get map_noCharts => 'Sem cartas aqui';

  @override
  String get map_myLocation => 'Minha localização';

  @override
  String get map_zoomIn => 'Aproximar';

  @override
  String get map_zoomOut => 'Afastar';

  @override
  String get gps_on => 'GPS ligado';

  @override
  String get gps_off => 'GPS desligado';

  @override
  String get gps_noPosition =>
      'Ainda sem posição. Ao ar livre, a primeira pode levar alguns minutos.';

  @override
  String get gps_position => 'Posição';

  @override
  String get gps_altitude => 'Altitude';

  @override
  String get gps_turnOnTitle => 'Ligar o GPS?';

  @override
  String get gps_turnOnBody =>
      'O GPS do rádio está desligado. Encontrar a posição pode levar alguns minutos.';

  @override
  String get gps_turnOn => 'Ligar';

  @override
  String get gps_notNow => 'Agora não';

  @override
  String get map_zoomInForCharts => 'Aproxime para ver suas cartas';

  @override
  String map_downloadRegion(String region, String size) {
    return 'Baixar $region · $size';
  }

  @override
  String get mapLayers_title => 'Camadas do mapa';

  @override
  String get mapLayers_mapType => 'Tipo de mapa';

  @override
  String get mapLayers_standard => 'Padrão';

  @override
  String get mapLayers_usgs => 'Topográfico USGS';

  @override
  String get mapLayers_charts => 'Cartas náuticas';

  @override
  String get mapLayers_notDownloaded => 'Não baixado';

  @override
  String get mapLayers_details => 'Detalhes do mapa';

  @override
  String get mapLayers_contours => 'Curvas de nível';

  @override
  String get mapLayers_hillShading => 'Sombreamento de relevo';

  @override
  String get mapLayers_places => 'Lugares';

  @override
  String get mapLayers_parks => 'Parques';

  @override
  String get mapLayers_dark => 'Mapa escuro';

  @override
  String get mapLayers_downloadedAreas => 'Áreas baixadas';

  @override
  String get mapLayers_nodes => 'Nós';

  @override
  String get mapLayers_pins => 'Marcadores';

  @override
  String get mapLayers_guessed => 'Estimados';

  @override
  String get mapLayers_moreFilters => 'Mais filtros';

  @override
  String get mapLayers_moreFiltersDetail =>
      'Visto por último, prefixo da chave, sobreposições';

  @override
  String get map_legend => 'Legenda';

  @override
  String get scanner_map => 'Mapa';

  @override
  String get structured_openMap => 'Abrir mapa';

  @override
  String get structured_addToCalendar => 'Adicionar à agenda';

  @override
  String get structured_details => 'Detalhes';

  @override
  String get structured_sos => 'SOS';

  @override
  String get structured_event => 'Evento';

  @override
  String get structured_notice => 'Aviso';

  @override
  String get structured_repeaterStatus => 'Estado dos repetidores';

  @override
  String get repeaterStatus_stateCritical => 'crítico';

  @override
  String get repeaterStatus_stateVeryLow => 'muito baixo';

  @override
  String get repeaterStatus_stateLow => 'baixo';

  @override
  String get repeaterStatus_stateOk => 'OK';

  @override
  String get repeaterStatus_waiting => 'à espera do seu anúncio';

  @override
  String get repeaterStatus_unreachable => 'inacessível';

  @override
  String get repeaterStatus_noReading => 'sem leitura';

  @override
  String repeaterStatus_tx(String value) {
    return 'TX $value';
  }

  @override
  String get repeaterStatus_repeatOn => 'repetição ligada';

  @override
  String get repeaterStatus_repeatOff => 'repetição desligada';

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
    return 'há $time';
  }

  @override
  String repeaterStatus_nextPoll(String time) {
    return 'próxima consulta em $time';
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
    return 'último nível $state';
  }

  @override
  String repeaterStatus_for(String name) {
    return 'para $name';
  }

  @override
  String repeaterStatus_readingIgnored(String value) {
    return 'leitura $value ignorada';
  }

  @override
  String repeaterStatus_page(int page, int pages) {
    return 'Página $page de $pages';
  }

  @override
  String get repeaterStatus_dryRun => 'Apenas simulação';

  @override
  String get structured_allDay => 'Dia inteiro';

  @override
  String get structured_calendarFailed => 'Não foi possível abrir a agenda';

  @override
  String get structured_today => 'Hoje';

  @override
  String get structured_tomorrow => 'Amanhã';

  @override
  String structured_inDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Em $count dias',
      one: 'Em 1 dia',
    );
    return '$_temp0';
  }

  @override
  String get structured_past => 'Passado';

  @override
  String structured_dayOfDays(int day, int total) {
    return 'Dia $day de $total';
  }

  @override
  String structured_days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dias',
      one: '1 dia',
    );
    return '$_temp0';
  }

  @override
  String get dialog_eventEndDate => 'Data de término';

  @override
  String get dialog_eventSameDay => 'Mesmo dia';

  @override
  String get structured_map => 'Mapa';

  @override
  String get structured_navigate => 'Navegar';

  @override
  String get route_otherApp => 'Abrir noutra app';

  @override
  String get navigate_otherApp => 'Outra app';

  @override
  String get navigate_showDownload => 'Mostrar transferência';

  @override
  String get navigate_pickStart => 'Escolher partida';

  @override
  String navigate_routingMissing(String region) {
    return 'As rotas offline de $region não estão neste telemóvel.';
  }

  @override
  String navigate_routingSize(String size) {
    return 'A transferência tem $size.';
  }

  @override
  String get navigate_noRoutingHere =>
      'Ainda não há rotas offline para esta zona.';

  @override
  String get navigate_noPosition =>
      'Sem posição GPS. Escolha uma partida no mapa ou use outro app.';

  @override
  String get structured_channel => 'Canal';

  @override
  String get structured_contact => 'Contato';

  @override
  String get structured_room => 'Sala';

  @override
  String get structured_repeater => 'Repetidor';

  @override
  String get structured_sensor => 'Sensor';

  @override
  String get structured_joinChannel => 'Entrar no canal';

  @override
  String get structured_addContact => 'Adicionar contato';

  @override
  String get structured_addRoom => 'Adicionar sala';

  @override
  String get structured_addRepeater => 'Adicionar repetidor';

  @override
  String get structured_addSensor => 'Adicionar sensor';

  @override
  String get structured_open => 'Abrir chat';

  @override
  String get structured_added => 'Adicionado';

  @override
  String get tray_add => 'Adicionar';

  @override
  String get tray_myLocation => 'Minha localização';

  @override
  String get tray_pointOnMap => 'Ponto no mapa';

  @override
  String get tray_sos => 'SOS';

  @override
  String get tray_event => 'Evento';

  @override
  String get tray_notice => 'Aviso';

  @override
  String get tray_noRadioPosition =>
      'Seu rádio ainda não tem posição. Escolha uma no mapa.';

  @override
  String get location_sendPositionOnly => 'Só a posição';

  @override
  String get location_sendWithMotion => 'Posição, rumo, velocidade e altitude';

  @override
  String get location_time => 'Data e hora';

  @override
  String get location_timeNow => 'Agora';

  @override
  String get location_motionNotKnown =>
      'Rumo e velocidade ainda não são conhecidos';

  @override
  String get add_title => 'Novo canal ou contato';

  @override
  String get add_or => 'Ou';

  @override
  String get add_hashtagRow => 'Entrar em um canal com hashtag';

  @override
  String get add_hashtagRowHelp => 'Digite o nome depois do #';

  @override
  String get add_keyRow => 'Inserir um nome e uma chave';

  @override
  String get add_keyRowHelp =>
      'A chave secreta de um canal ou a chave pública de um contato';

  @override
  String get add_name => 'Nome';

  @override
  String get add_key => 'Chave';

  @override
  String get add_keyInvalid =>
      'A chave de um canal tem 32 caracteres; a de um contato, 64.';

  @override
  String get add_typePerson => 'Pessoa';

  @override
  String get add_box => 'Cole ou digite';

  @override
  String get add_boxHint =>
      'Um link meshcore://, <key:type:name>, #hashtag ou uma chave';

  @override
  String get add_paste => 'Colar';

  @override
  String get add_clipboardEmpty => 'Não há nada para colar.';

  @override
  String get add_unreadableTitle => 'Nada para adicionar ainda';

  @override
  String get add_unreadable =>
      'Para um contato: um link meshcore://, <key:type:name>, um cartão de contato ou uma chave de 64 caracteres. Para um canal: um link meshcore://, uma #hashtag ou uma chave secreta de 32 caracteres com o nome dele.';

  @override
  String get add_contactName => 'Nome (opcional)';

  @override
  String get add_scanInstructions =>
      'Escaneie o código QR de um contato ou canal';

  @override
  String get add_scanUnreadable =>
      'Esse código QR não é de um contato nem de um canal.';

  @override
  String get copy_link => 'Copiar link';

  @override
  String get copy_asText => 'Copiar como texto';

  @override
  String get share_asText => 'Como texto';

  @override
  String get dialog_insert => 'Inserir';

  @override
  String get dialog_eventTitle => 'Título';

  @override
  String get dialog_eventDate => 'Data';

  @override
  String get dialog_eventStart => 'Início';

  @override
  String get dialog_eventEnd => 'Fim';

  @override
  String get dialog_eventNoEnd => 'Sem horário de término';

  @override
  String get dialog_eventPlace => 'Local (opcional)';

  @override
  String get dialog_pickOnMap => 'Escolher no mapa';

  @override
  String get dialog_sosTitle => 'Enviar SOS';

  @override
  String get dialog_sosText => 'O que aconteceu?';

  @override
  String get sos_alsoPublic => 'Enviar também para Public';

  @override
  String get sos_alsoPublicHint =>
      'Qualquer pessoa ao alcance pode ler, inclusive sua posição. Enviado uma vez.';

  @override
  String get sos_askingRadio => 'Pedindo a posição ao rádio…';

  @override
  String sos_positionFrom(String time, String age) {
    return 'Posição do rádio das $time ($age)';
  }

  @override
  String sos_positionNotNew(String time, String age) {
    return 'Sem posição nova. Última conhecida das $time ($age).';
  }

  @override
  String get sos_positionAgeUnknown =>
      'Última posição conhecida, horário desconhecido.';

  @override
  String get sos_positionTyped =>
      'A sua própria posição: cada repetição a envia.';

  @override
  String get sos_repeats =>
      'Repete a cada 2 min com sua posição até você cancelar; a cada 5 min após um “Recebido”.';

  @override
  String get sos_publicOnce => 'No Public, vai uma vez.';

  @override
  String get sos_traxOnly => 'Modo TRAX: só rádios TRAX ouvem.';

  @override
  String sos_replacesOther(String chat) {
    return 'Isto cancela o seu SOS em $chat.';
  }

  @override
  String get sos_active => 'O seu SOS está ativo';

  @override
  String sos_lastSent(String time) {
    return 'Último envio $time';
  }

  @override
  String get sos_waitingForRadio => 'Aguardando o rádio para enviar';

  @override
  String sos_gotItBy(int count, String names) {
    return 'Recebido ($count): $names';
  }

  @override
  String get sos_noGotIt => 'Ainda sem “Recebido”';

  @override
  String get sos_cancel => 'Cancelar SOS';

  @override
  String sos_cancelBody(String chat) {
    return 'Todos em $chat recebem “SOS cancelled”.';
  }

  @override
  String get sos_keep => 'Manter SOS';

  @override
  String get sos_cancelPending => 'SOS cancelado. Sai quando o rádio conectar.';

  @override
  String sos_stopped(String time) {
    return 'O SOS parou quando o MeshTrax fechou. Último envio $time.';
  }

  @override
  String get sos_sendAgain => 'Enviar de novo';

  @override
  String get sos_gotIt => 'Recebido';

  @override
  String sos_updated(String time) {
    return 'Atualizado $time';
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
    return 'O seu SOS está ativo · último envio $time';
  }

  @override
  String get sos_activeWaiting => 'O seu SOS está ativo · aguardando o rádio';

  @override
  String get sos_stoppedSendAgain => 'O seu SOS parou · Enviar de novo';

  @override
  String get sos_cancelledWaiting => 'SOS cancelado · aguardando o rádio';

  @override
  String get sos_dndStepsSamsung =>
      'As Configurações abrem em Não perturbe. Toque em Notificações de aplicativos, depois em Adicionar aplicativos, escolha o MeshTrax e ative só Alertas SOS.';

  @override
  String get sos_dndStepsOther =>
      'As Configurações abrem em Alertas SOS: ative Ignorar Não perturbe. Se o seu celular não tiver essa chave ali, abra Não perturbe, encontre os apps que podem interromper, adicione o MeshTrax e ative Alertas SOS.';

  @override
  String get notification_sosChannel => 'Alertas SOS';

  @override
  String get notification_sosChannelDescription =>
      'Um SOS enviado a você ou a um chat em que você está';

  @override
  String notification_sosFrom(String name) {
    return 'SOS de $name';
  }

  @override
  String notification_sosCancelledBy(String name) {
    return 'SOS cancelado por $name';
  }

  @override
  String get notification_mySosChannel => 'O seu SOS';

  @override
  String get notification_mySosChannelDescription =>
      'O seu próprio SOS, enquanto estiver ativo';

  @override
  String get appSettings_sosAlerts => 'Alertas SOS';

  @override
  String get appSettings_sosAlways =>
      'Um SOS sempre alerta, mesmo num chat silenciado ou com as notificações de mensagens desligadas.';

  @override
  String get appSettings_sosThroughDnd => 'Ele toca mesmo com Não perturbe.';

  @override
  String get appSettings_sosLetThroughDnd =>
      'O Não perturbe o silencia. Toque para deixá-lo passar.';

  @override
  String get appSettings_sosBlocked =>
      'O telefone desativou os alertas SOS. Toque para ativá-los.';

  @override
  String get appSettings_sosApple =>
      'Foco e o modo silencioso ainda podem silenciá-lo neste dispositivo.';

  @override
  String get appSettings_sosOff =>
      'As notificações estão desligadas, então os alertas SOS também.';

  @override
  String get dialog_noticeTitle => 'Aviso';

  @override
  String get dialog_noticeText => 'O que todos devem saber?';

  @override
  String get dialog_labelTitle => 'Ponto no mapa';

  @override
  String get dialog_note => 'Nota (opcional)';

  @override
  String get paste_convertLocation =>
      'Parece um link de mapa. Converter em Localização?';

  @override
  String get paste_convertEvent =>
      'Parece um compartilhamento de agenda. Converter em Evento?';

  @override
  String get paste_convert => 'Converter';

  @override
  String get paste_resolveFailed => 'Não foi possível resolver o link';

  @override
  String get paste_shortLinkNoPosition =>
      'Este link curto não contém uma posição. Abra-o no seu app de mapas e copie as coordenadas.';

  @override
  String get pinned_dismiss => 'Dispensar';

  @override
  String get tray_gif => 'GIF';

  @override
  String link_joinChannelBody(String name) {
    return 'Entrar no canal $name?';
  }

  @override
  String link_addContactBody(String name) {
    return 'Adicionar $name aos seus contactos?';
  }

  @override
  String link_alreadyJoined(String name) {
    return 'Você já está em $name';
  }

  @override
  String link_channelJoined(String name) {
    return 'Entrou em $name';
  }

  @override
  String get map_pickPositionHint => 'Toque no mapa para escolher uma posição';

  @override
  String get map_legendMesh => 'Rede mesh';

  @override
  String get chartLegend_title => 'Símbolos das cartas';

  @override
  String get chartLegend_sectionBuoys => 'Boias e balizas';

  @override
  String get chartLegend_sectionLights => 'Luzes';

  @override
  String get chartLegend_sectionHazards => 'Perigos';

  @override
  String get chartLegend_sectionTides => 'Marés e correntes';

  @override
  String get chartLegend_sectionDepths => 'Profundidades e fundo';

  @override
  String get chartLegend_sectionAreas => 'Áreas, vias e linhas';

  @override
  String get chartLegend_sectionLandmarks => 'Pontos de referência';

  @override
  String get chartLegend_sectionAbbreviations => 'Abreviaturas';

  @override
  String get chartLegend_chartNo1 =>
      'Todos os símbolos das cartas: U.S. Chart No. 1';

  @override
  String get chartLegend_portBuoy => 'Boia cilíndrica verde';

  @override
  String get chartLegend_portBuoyHint =>
      'Mantenha-a à sua esquerda ao entrar vindo do mar';

  @override
  String get chartLegend_starboardBuoy => 'Boia cônica vermelha';

  @override
  String get chartLegend_starboardBuoyHint =>
      'Mantenha-a à sua direita ao entrar: vermelho fica à direita na volta do mar';

  @override
  String get chartLegend_junctionBuoy => 'Boia com faixas';

  @override
  String get chartLegend_junctionBuoyHint =>
      'Bifurcação de canal: trate-a pela cor da faixa de cima';

  @override
  String get chartLegend_safeWaterBuoy => 'Listras vermelhas e brancas';

  @override
  String get chartLegend_safeWaterBuoyHint =>
      'Águas seguras ao redor, muitas vezes na entrada de um canal';

  @override
  String get chartLegend_isolatedDangerBuoy => 'Faixas pretas e vermelhas';

  @override
  String get chartLegend_isolatedDangerBuoyHint =>
      'Um pequeno perigo com águas seguras ao redor: mantenha distância';

  @override
  String get chartLegend_specialBuoy => 'Boia amarela';

  @override
  String get chartLegend_specialBuoyHint =>
      'Uso especial, não serve para orientar o rumo: fundeadouro, cabo, pesquisa';

  @override
  String get chartLegend_cardinalBuoy => 'Preta e amarela';

  @override
  String get chartLegend_cardinalBuoyHint =>
      'Marca cardinal: passe pelo lado que dá nome a ela (rara nos EUA)';

  @override
  String get chartLegend_mooringBuoy => 'Boia de amarração';

  @override
  String get chartLegend_portBeacon => 'Baliza quadrada verde';

  @override
  String get chartLegend_portBeaconHint =>
      'Como uma boia verde: mantenha-a à esquerda ao entrar';

  @override
  String get chartLegend_starboardBeacon => 'Baliza triangular vermelha';

  @override
  String get chartLegend_starboardBeaconHint =>
      'Como uma boia vermelha: mantenha-a à direita ao entrar';

  @override
  String get chartLegend_otherBeacon => 'Baliza em losango';

  @override
  String get chartLegend_otherBeaconHint =>
      'Informação ou aviso, não indica um lado do canal';

  @override
  String get chartLegend_beaconTower => 'Torre de farol ou estrutura de baliza';

  @override
  String get chartLegend_topmark => 'Marca de tope';

  @override
  String get chartLegend_topmarkHint =>
      'A forma no alto de uma marca completa o seu significado';

  @override
  String get chartLegend_light => 'Luz';

  @override
  String get chartLegend_lightHint =>
      'O sinal magenta marca uma luz; o rótulo diz como ela pisca';

  @override
  String get chartLegend_lightExample => 'Lampejos verdes, a cada 4 segundos';

  @override
  String get chartLegend_lightExampleHint =>
      'Rótulo de uma luz: ritmo, cor e depois período';

  @override
  String get chartLegend_lightFixed => 'Fixa';

  @override
  String get chartLegend_lightFixedHint => 'Uma luz contínua';

  @override
  String get chartLegend_lightFlashing => 'Lampejos';

  @override
  String get chartLegend_lightFlashingHint =>
      'Lampejos curtos, com escuro mais longo entre eles';

  @override
  String get chartLegend_lightGroup => 'Grupo de lampejos';

  @override
  String get chartLegend_lightGroupHint =>
      'Lampejos em grupos, aqui de 2, depois escuro';

  @override
  String get chartLegend_lightComposite => 'Grupo composto';

  @override
  String get chartLegend_lightCompositeHint =>
      '2 lampejos, depois 1: marca uma bifurcação de canal';

  @override
  String get chartLegend_lightQuick => 'Rápida';

  @override
  String get chartLegend_lightQuickHint => 'Cerca de um lampejo por segundo';

  @override
  String get chartLegend_lightIsophase => 'Isofásica';

  @override
  String get chartLegend_lightIsophaseHint => 'Luz e escuro de mesma duração';

  @override
  String get chartLegend_lightOcculting => 'De ocultação';

  @override
  String get chartLegend_lightOccultingHint =>
      'Acesa por mais tempo do que apagada';

  @override
  String get chartLegend_lightMorse => 'Código Morse A';

  @override
  String get chartLegend_lightMorseHint => 'Curto, longo: águas seguras';

  @override
  String get chartLegend_lightAlternating => 'Alternada';

  @override
  String get chartLegend_lightAlternatingHint => 'Muda de cor';

  @override
  String get chartLegend_lightColours => 'Branca, vermelha, verde, amarela';

  @override
  String get chartLegend_lightPeriod => 'Período';

  @override
  String get chartLegend_lightPeriodHint => 'Segundos para um ciclo completo';

  @override
  String get chartLegend_rock => 'Pedra submersa';

  @override
  String get chartLegend_rockHint => 'Sempre coberta, mas pode estar rasa';

  @override
  String get chartLegend_rockAwash => 'Pedra à flor d\'água';

  @override
  String get chartLegend_rockAwashHint => 'Perto da superfície na maré baixa';

  @override
  String get chartLegend_rockCovers => 'Pedra que cobre e descobre';

  @override
  String get chartLegend_rockCoversHint =>
      'Aparece na maré baixa, fica coberta na maré alta';

  @override
  String get chartLegend_wreckDangerous => 'Naufrágio perigoso';

  @override
  String get chartLegend_wreckDangerousHint =>
      'Raso o bastante para um barco bater nele';

  @override
  String get chartLegend_wreck => 'Naufrágio';

  @override
  String get chartLegend_wreckHint =>
      'Fundo o bastante para barcos na superfície; não fundeie';

  @override
  String get chartLegend_wreckShowing => 'Naufrágio visível';

  @override
  String get chartLegend_wreckShowingHint => 'Parte dele aparece acima da água';

  @override
  String get chartLegend_obstruction => 'Obstrução';

  @override
  String get chartLegend_obstructionHint =>
      'Algo no fundo; com a profundidade, quando conhecida';

  @override
  String get chartLegend_foulGround => 'Fundo sujo';

  @override
  String get chartLegend_foulGroundHint =>
      'Dá para passar por cima, mas não fundeie nem pesque de arrasto';

  @override
  String get chartLegend_hazardArea => 'Limite de área de perigo';

  @override
  String get chartLegend_hazardAreaHint =>
      'Pedras, naufrágios ou obstruções dentro';

  @override
  String get chartLegend_pile => 'Estaca ou poste';

  @override
  String get chartLegend_floodStream => 'Corrente de enchente';

  @override
  String get chartLegend_floodStreamHint =>
      'Corrente de maré enquanto a maré sobe';

  @override
  String get chartLegend_ebbStream => 'Corrente de vazante';

  @override
  String get chartLegend_ebbStreamHint =>
      'Corrente de maré enquanto a maré desce';

  @override
  String get chartLegend_current => 'Corrente';

  @override
  String get chartLegend_currentHint =>
      'Corre no mesmo sentido, seja qual for a maré';

  @override
  String get chartLegend_rips => 'Escarcéus ou redemoinhos';

  @override
  String get chartLegend_ripsHint => 'Água agitada e em redemoinho';

  @override
  String get chartLegend_breakers => 'Arrebentação';

  @override
  String get chartLegend_breakersHint => 'Ondas quebrando sobre baixios';

  @override
  String get chartLegend_sounding => 'Sondagem';

  @override
  String get chartLegend_soundingHint => 'Profundidade numa maré baixa média';

  @override
  String get chartLegend_depthContour => 'Isóbata';

  @override
  String get chartLegend_depthContourHint => 'O rótulo indica a profundidade';

  @override
  String get chartLegend_drying => 'Seca na maré baixa';

  @override
  String get chartLegend_dredged => 'Canal dragado';

  @override
  String get chartLegend_dredgedHint => 'Mantido na profundidade indicada';

  @override
  String get chartLegend_swept => 'Área varrida';

  @override
  String get chartLegend_sweptHint =>
      'Verificada livre até a profundidade indicada';

  @override
  String get chartLegend_unsurveyed => 'Não sondado';

  @override
  String get chartLegend_unsurveyedHint => 'Nenhuma profundidade medida';

  @override
  String get chartLegend_weed => 'Algas ou sargaço';

  @override
  String get chartLegend_restricted => 'Área restrita';

  @override
  String get chartLegend_restrictedHint =>
      'Entrada limitada; os traços apontam para dentro';

  @override
  String get chartLegend_regulatedLimit => 'Limite de área regulamentada';

  @override
  String get chartLegend_regulatedLimitHint =>
      'Fundeadouro, área de cabos, área de tiro e outras: veja o rótulo';

  @override
  String get chartLegend_greyLimit => 'Área de despejo, de pesca ou de cultivo';

  @override
  String get chartLegend_anchorage => 'Fundeadouro';

  @override
  String get chartLegend_anchorBerth => 'Posição de fundeio';

  @override
  String get chartLegend_noAnchoring => 'Proibido fundear';

  @override
  String get chartLegend_caution => 'Área de cautela';

  @override
  String get chartLegend_cautionHint => 'Tenha cuidado redobrado aqui';

  @override
  String get chartLegend_trafficLane => 'Via de tráfego';

  @override
  String get chartLegend_trafficLaneHint =>
      'Navios grandes, sentido único: cruze em ângulo reto';

  @override
  String get chartLegend_separationZone => 'Zona de separação';

  @override
  String get chartLegend_separationZoneHint =>
      'Entre vias de tráfego: não entre';

  @override
  String get chartLegend_precautionary => 'Área de precaução';

  @override
  String get chartLegend_precautionaryHint => 'Navios convergem: tenha cuidado';

  @override
  String get chartLegend_fairway => 'Via navegável';

  @override
  String get chartLegend_fairwayHint => 'Um canal principal';

  @override
  String get chartLegend_track => 'Derrota recomendada';

  @override
  String get chartLegend_ferry => 'Rota de balsa';

  @override
  String get chartLegend_leadingLine => 'Alinhamento';

  @override
  String get chartLegend_leadingLineHint =>
      'Alinhe as duas marcas para ficar no canal';

  @override
  String get chartLegend_cable => 'Cabo submarino';

  @override
  String get chartLegend_cableHint => 'Não fundeie';

  @override
  String get chartLegend_pipeline => 'Duto submarino';

  @override
  String get chartLegend_pipelineHint => 'Não fundeie';

  @override
  String get chartLegend_overhead => 'Cabo aéreo';

  @override
  String get chartLegend_overheadHint => 'Sua altura livre é indicada como VC';

  @override
  String get chartLegend_tower => 'Torre';

  @override
  String get chartLegend_windTurbine => 'Turbina eólica';

  @override
  String get chartLegend_chimney => 'Chaminé';

  @override
  String get chartLegend_mast => 'Mastro ou antena';

  @override
  String get chartLegend_church => 'Igreja ou campanário';

  @override
  String get chartLegend_flagstaff => 'Mastro de bandeira';

  @override
  String get chartLegend_dome => 'Cúpula';

  @override
  String get chartLegend_landmark => 'Outro ponto de referência';

  @override
  String get chartLegend_abbrAnch => 'Fundeadouro';

  @override
  String get chartLegend_abbrWk => 'Naufrágio';

  @override
  String get chartLegend_abbrBr => 'Arrebentação';

  @override
  String get chartLegend_abbrWd => 'Algas';

  @override
  String get chartLegend_abbrVar => 'Declinação magnética';

  @override
  String get chartLegend_abbrVc => 'Altura livre sob ponte ou cabo';

  @override
  String get chartLegend_abbrTr => 'Torre';

  @override
  String get chartLegend_abbrCh => 'Igreja';

  @override
  String get chartLegend_abbrChy => 'Chaminé';

  @override
  String get chartLegend_abbrFs => 'Mastro de bandeira';

  @override
  String get chartLegend_abbrTk => 'Tanque';

  @override
  String get chartLegend_abbrRBn => 'Radiofarol';

  @override
  String get chartLegend_abbrCg => 'Estação da Guarda Costeira';

  @override
  String get chartLegend_abbrRacon => 'Radarfarol: aparece no radar';

  @override
  String get chartLegend_abbrFog =>
      'Sinal de nevoeiro: buzina, sino, gongo, apito ou sirene';

  @override
  String get chartLegend_abbrVAis => 'Auxílio virtual: aparece só no AIS';

  @override
  String chartLegend_depthRange(String from, String to) {
    return '$from a $to';
  }

  @override
  String chartLegend_depthOver(String depth) {
    return 'Mais fundo que $depth';
  }

  @override
  String get parkLegend_title => 'Símbolos de parques e trilhas';

  @override
  String get parkLegend_campsite => 'Área de camping';

  @override
  String get parkLegend_picnicSite => 'Área de piquenique';

  @override
  String get parkLegend_shelter => 'Abrigo';

  @override
  String get parkLegend_toilets => 'Banheiros';

  @override
  String get parkLegend_drinkingWater => 'Água potável';

  @override
  String get parkLegend_parking => 'Estacionamento';

  @override
  String get parkLegend_viewpoint => 'Mirante';

  @override
  String get parkLegend_attraction => 'Atração';

  @override
  String get parkLegend_gate => 'Portão';

  @override
  String get parkLegend_telephone => 'Telefone';

  @override
  String get parkLegend_information => 'Painel de informações';

  @override
  String get parkLegend_guidepost => 'Placa de sinalização';

  @override
  String get roadLegend_title => 'Estradas, trilhas e linhas';

  @override
  String get roadLegend_freeway => 'Via expressa';

  @override
  String get roadLegend_majorRoad => 'Rodovia ou via principal';

  @override
  String get roadLegend_road => 'Estrada';

  @override
  String get roadLegend_track => 'Estrada de terra ou caminho rural';

  @override
  String get roadLegend_trail => 'Trilha';

  @override
  String get roadLegend_walkway => 'Caminho de pedestres ou ciclovia';

  @override
  String get roadLegend_interstate => 'Rodovia interestadual';

  @override
  String get roadLegend_usRoute => 'Rodovia federal dos EUA';

  @override
  String get roadLegend_stateRoute => 'Rodovia estadual';

  @override
  String get roadLegend_autobahn => 'Autobahn (Germany)';

  @override
  String get roadLegend_bundesstrasse => 'Bundesstraße (Germany)';

  @override
  String get roadLegend_railway => 'Ferrovia';

  @override
  String get roadLegend_stream => 'Rio ou córrego';

  @override
  String get roadLegend_contour => 'Curva de nível';

  @override
  String get roadLegend_park => 'Limite de parque';

  @override
  String get roadLegend_wilderness => 'Área selvagem ou floresta nacional';

  @override
  String get roadLegend_boundary => 'Divisa de estado ou condado';

  @override
  String get dialog_noticeExpires => 'Expira';

  @override
  String get dialog_noticeNoExpiry => 'Nunca';

  @override
  String get dialog_noticeExpiryRequired =>
      'Escolha uma data (obrigatória em uma sala)';

  @override
  String get dialog_noticeExpiryTime => 'Horário';

  @override
  String get dialog_noticeEndOfDay => 'Fim do dia';

  @override
  String structured_until(String when) {
    return 'Até $when';
  }

  @override
  String get structured_expired => 'Expirado';

  @override
  String get structured_announcement => 'Comunicado';

  @override
  String structured_locationOf(String name) {
    return 'Localização de $name';
  }

  @override
  String get reaction_searchHint => 'Pesquisar emojis';

  @override
  String get reaction_noResults => 'Nenhum emoji encontrado';

  @override
  String get share_qrAndLink => 'Compartilhar código QR e link';

  @override
  String get share_roomTitle => 'Compartilhar sala';

  @override
  String get share_contactTitle => 'Compartilhar contato';

  @override
  String get share_roomInstructions =>
      'Escaneie para adicionar esta sala. Você vai precisar da senha dela para fazer login.';

  @override
  String get share_contactInstructions =>
      'Escaneie para adicionar este contato.';

  @override
  String get clearChat_body =>
      'Apague mensagens desta conversa apenas neste dispositivo. Novas mensagens continuarão chegando aqui.';

  @override
  String get clearChat_olderThanDay => 'Mais antigas que 1 dia';

  @override
  String get clearChat_olderThanWeek => 'Mais antigas que 1 semana';

  @override
  String get clearChat_olderThanMonth => 'Mais antigas que 1 mês';

  @override
  String get clearChat_everything => 'Todas as mensagens';

  @override
  String get chats_markAllRead => 'Marcar tudo como lido';

  @override
  String chats_markAllReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar $count conversas como lidas?',
      one: 'Marcar 1 conversa como lida?',
    );
    return '$_temp0';
  }

  @override
  String get chats_markRead => 'Marcar como lido';

  @override
  String get chats_nothingUnread => 'Nenhuma mensagem não lida';

  @override
  String chats_markShownReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Marcar como lidas as $count conversas mostradas?',
      one: 'Marcar como lida a conversa mostrada?',
    );
    return '$_temp0';
  }

  @override
  String get chats_filterAll => 'Todas';

  @override
  String get chats_filterUnread => 'Não lidas';

  @override
  String get chats_filterChannels => 'Canais';

  @override
  String get chats_filterPeople => 'Pessoas';

  @override
  String get chats_filterRooms => 'Salas';

  @override
  String chats_filterEmpty(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Nenhum canal',
      'people': 'Nenhuma conversa com pessoas',
      'rooms': 'Nenhuma sala',
      'other': 'Nenhuma conversa',
    });
    return '$_temp0';
  }

  @override
  String chats_filterEmptyUnread(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'channels': 'Nenhum canal não lido',
      'people': 'Nenhuma conversa não lida com pessoas',
      'rooms': 'Nenhuma sala não lida',
      'other': 'Nenhuma conversa não lida',
    });
    return '$_temp0';
  }

  @override
  String get chats_filterShowAll => 'Mostrar todas';

  @override
  String get chats_draft => 'Rascunho';

  @override
  String get chats_traxLabel => 'TRAX';

  @override
  String get chats_muted => 'Silenciada';

  @override
  String get chats_pin => 'Fixar';

  @override
  String get chats_unpin => 'Desafixar';

  @override
  String get chats_pinned => 'Fixada';

  @override
  String chats_pinLimit(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Você pode fixar até $count conversas',
      one: 'Você pode fixar 1 conversa',
    );
    return '$_temp0';
  }

  @override
  String get chatIcon_change => 'Alterar ícone';

  @override
  String get chatIcon_onlyHere => 'Só neste celular';

  @override
  String get chatIcon_emoji => 'Emoji';

  @override
  String get chatIcon_icons => 'Ícones';

  @override
  String get chatIcon_photo => 'Foto';

  @override
  String get chatIcon_moreEmoji => 'Mais emojis';

  @override
  String get chatIcon_pickEmoji => 'Escolher um emoji';

  @override
  String get chatIcon_choosePhoto => 'Escolher uma foto';

  @override
  String get chatIcon_takePhoto => 'Tirar uma foto';

  @override
  String get chatIcon_remove => 'Remover ícone';

  @override
  String get chatIcon_cropTitle => 'Mover e redimensionar';

  @override
  String get chatIcon_usePhoto => 'Usar foto';

  @override
  String get chatIconName_trax => 'MeshTrax';

  @override
  String get chatIconName_tower => 'Torre';

  @override
  String get chatIconName_radio => 'Rádio';

  @override
  String get chatIconName_test => 'Testes';

  @override
  String get chatIconName_signal => 'Sinal';

  @override
  String get chatIconName_bot => 'Bot';

  @override
  String get chatIconName_sos => 'SOS';

  @override
  String get chatIconName_alert => 'Alerta';

  @override
  String get chatIconName_medical => 'Médico';

  @override
  String get chatIconName_fire => 'Fogo';

  @override
  String get chatIconName_quake => 'Terremoto';

  @override
  String get chatIconName_power => 'Energia';

  @override
  String get chatIconName_weather => 'Clima';

  @override
  String get chatIconName_sun => 'Sol';

  @override
  String get chatIconName_snow => 'Neve';

  @override
  String get chatIconName_mountain => 'Montanha';

  @override
  String get chatIconName_forest => 'Floresta';

  @override
  String get chatIconName_water => 'Água';

  @override
  String get chatIconName_map => 'Mapa';

  @override
  String get chatIconName_flag => 'Bandeira';

  @override
  String get chatIconName_camp => 'Acampamento';

  @override
  String get chatIconName_waves => 'Ondas';

  @override
  String get chatIconName_sailing => 'Vela';

  @override
  String get chatIconName_anchor => 'Âncora';

  @override
  String get chatIconName_hike => 'Caminhada';

  @override
  String get chatIconName_vehicle => 'Veículo';

  @override
  String get chatIconName_motorcycle => 'Moto';

  @override
  String get chatIconName_bicycle => 'Bicicleta';

  @override
  String get chatIconName_boat => 'Barco';

  @override
  String get chatIconName_aircraft => 'Aeronave';

  @override
  String get chatIconName_city => 'Cidade';

  @override
  String get chatIconName_home => 'Casa';

  @override
  String get chatIconName_group => 'Grupo';

  @override
  String get chatIconName_family => 'Família';

  @override
  String get chatIconName_heart => 'Coração';

  @override
  String get chatIconName_star => 'Estrela';

  @override
  String get chatIconName_chat => 'Conversa';

  @override
  String get chatIconName_news => 'Notícias';

  @override
  String get chatIconName_event => 'Evento';

  @override
  String get chatIconName_fun => 'Diversão';

  @override
  String get chatIconName_book => 'Livro';

  @override
  String get chatIconName_code => 'Código';

  @override
  String get contact_teleBlockedTitle => 'Bloqueado pelo seu rádio';

  @override
  String contact_teleBlockedBody(String name) {
    return 'As configurações de privacidade do seu rádio não compartilham isso com ninguém, então $name não vai receber. Alterar para que os contatos que você permitir recebam?';
  }

  @override
  String get contact_teleNotNow => 'Agora não';

  @override
  String contact_teleRadioDenies(String mode) {
    return 'Seu rádio não compartilha isso com ninguém ($mode)';
  }

  @override
  String contact_teleRadioAllowsAll(String mode) {
    return 'Seu rádio compartilha isso com todos ($mode)';
  }

  @override
  String get contact_sharesPosition => 'Pode obter sua localização';

  @override
  String get pathfinder_meshTitle => 'Outra rede mesh?';

  @override
  String pathfinder_meshSwitchBody(String other, String graph) {
    return 'A maioria dos repetidores ouvidos desde a conexão está no mapa do Pathfinder “$other”, não em “$graph”. Mudar para ele?';
  }

  @override
  String get pathfinder_meshSwitch => 'Mudar';

  @override
  String get pathfinder_meshKeep => 'Manter este';

  @override
  String get pathfinder_graphNameTitle => 'Nome do novo mapa';

  @override
  String get pathfinder_graphNameHint => 'Por exemplo, Washington';

  @override
  String get pathfinder_graphCreate => 'Criar';

  @override
  String get route_pathPaved => 'Asfalto';

  @override
  String get route_pathDirt => 'Terra';

  @override
  String get route_pathHiking => 'Trilha';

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
    return 'Até $destination';
  }

  @override
  String get route_clear => 'Limpar trajeto';

  @override
  String get route_finding => 'Procurando um trajeto…';

  @override
  String get route_none => 'Nenhum trajeto encontrado';

  @override
  String route_endsShortPaved(String distance, String destination) {
    return 'Termina a $distance de $destination, onde acaba o asfalto.';
  }

  @override
  String route_endsShortDirt(String distance, String destination) {
    return 'Termina a $distance de $destination, onde acaba a estrada.';
  }

  @override
  String route_endsShortHiking(String distance, String destination) {
    return 'Termina a $distance de $destination, onde acabam as trilhas.';
  }

  @override
  String get route_directions => 'Instruções';

  @override
  String get route_here => 'Trajeto até aqui';

  @override
  String route_destinationNow(String destination) {
    return 'Destino atual: $destination';
  }

  @override
  String route_startNow(String start) {
    return 'Partida atual: $start';
  }

  @override
  String get route_startNowYou => 'Partida atual: sua posição';

  @override
  String route_from(String start) {
    return 'A partir de $start';
  }

  @override
  String get route_fromYou => 'A partir da sua posição';

  @override
  String get route_useMyPosition => 'Usar minha posição';

  @override
  String get route_noHeights => 'Sem dados de altitude para esta área.';

  @override
  String get route_noHeightsHiking =>
      'Sem dados de altitude para esta área, então o tempo não considera as subidas.';

  @override
  String get route_options => 'Opções de trajeto';

  @override
  String get route_optionsReset => 'Redefinir';

  @override
  String get route_prefer => 'Preferência';

  @override
  String get route_dirtFastest => 'Mais rápido';

  @override
  String get route_dirtBalanced => 'Equilibrado';

  @override
  String get route_dirtDirect => 'Mais direto';

  @override
  String get route_dirtFastestHelp =>
      'Estradas de terra só onde forem mais rápidas.';

  @override
  String get route_dirtBalancedHelp =>
      'Estradas de terra quando encurtam bastante o trajeto.';

  @override
  String get route_dirtDirectHelp =>
      'O trajeto mais curto, mesmo por estradas de terra lentas.';

  @override
  String get route_avoid => 'Evitar';

  @override
  String get route_avoidHighways => 'Rodovias';

  @override
  String get route_avoidTolls => 'Pedágios';

  @override
  String get route_avoidFerries => 'Balsas';

  @override
  String get route_hardestTrail => 'Dificuldade máxima';

  @override
  String get route_trailT1 => 'T1 Caminhada';

  @override
  String get route_trailT2 => 'T2 Caminhada de montanha';

  @override
  String get route_trailT3 => 'T3 Caminhada de montanha exigente';

  @override
  String get route_trailT4 => 'T4 Caminhada alpina';

  @override
  String get route_trailT5 => 'T5 Caminhada alpina exigente';

  @override
  String get route_trailT6 => 'T6 Caminhada alpina difícil';

  @override
  String get route_climbs => 'Subidas';

  @override
  String get route_climbsAvoid => 'Evitar';

  @override
  String get route_climbsSome => 'Algumas';

  @override
  String get route_climbsAny => 'Tanto faz';

  @override
  String get route_pace => 'Ritmo';

  @override
  String get route_paceSlow => 'Lento';

  @override
  String get route_paceNormal => 'Moderado';

  @override
  String get route_paceFast => 'Rápido';

  @override
  String get place_nrhp => 'Registro Nacional de Lugares Históricos';

  @override
  String get place_textCredit => 'Texto: Wikipedia, CC BY-SA 4.0';

  @override
  String get place_readOnWikipedia => 'Ler na Wikipedia';

  @override
  String place_photoCredit(String author, String licence) {
    return 'Foto: $author, $licence';
  }

  @override
  String get search_hint => 'Pesquisar lugares, endereços ou coordenadas';

  @override
  String get search_noPlaces =>
      'Baixe Pontos de interesse para pesquisar lugares. Coordenadas funcionam sem isso.';

  @override
  String get search_noResults => 'Nenhum resultado';

  @override
  String search_near(String name) {
    return 'perto de $name';
  }

  @override
  String get coordFormat_decimalDegrees => 'Graus decimais';

  @override
  String get coordFormat_degreesMinutes => 'Graus e minutos';

  @override
  String get coordFormat_dms => 'Graus, minutos e segundos';

  @override
  String get coordFormat_utm => 'UTM';

  @override
  String get coordFormat_mgrs => 'MGRS / USNG';

  @override
  String get coordFormat_maidenhead => 'Localizador Maidenhead';

  @override
  String get coordFormat_geohash => 'Geohash';

  @override
  String get poiKind_peak => 'Pico';

  @override
  String get poiKind_volcano => 'Vulcão';

  @override
  String get poiKind_saddle => 'Colo';

  @override
  String get poiKind_pass => 'Passo de montanha';

  @override
  String get poiKind_spring => 'Nascente';

  @override
  String get poiKind_hotSpring => 'Fonte termal';

  @override
  String get poiKind_waterfall => 'Cachoeira';

  @override
  String get poiKind_cave => 'Caverna';

  @override
  String get poiKind_arch => 'Arco natural';

  @override
  String get poiKind_glacier => 'Geleira';

  @override
  String get poiKind_rock => 'Pedra';

  @override
  String get poiKind_cliff => 'Penhasco';

  @override
  String get poiKind_beach => 'Praia';

  @override
  String get poiKind_trailhead => 'Início de trilha';

  @override
  String get poiKind_campground => 'Área de camping';

  @override
  String get poiKind_picnicSite => 'Área de piquenique';

  @override
  String get poiKind_hut => 'Refúgio';

  @override
  String get poiKind_shelter => 'Abrigo';

  @override
  String get poiKind_drinkingWater => 'Água potável';

  @override
  String get poiCaveat_spring => 'Pode estar seca ou ser insegura';

  @override
  String get poiCaveat_drinkingWater => 'Pode estar fechada';

  @override
  String get poiKind_toilets => 'Banheiros';

  @override
  String get poiKind_viewpoint => 'Mirante';

  @override
  String get poiKind_attraction => 'Atração';

  @override
  String get poiKind_observatory => 'Observatório';

  @override
  String get poiKind_zoo => 'Zoológico';

  @override
  String get poiKind_themePark => 'Parque temático';

  @override
  String get poiKind_placeOfWorship => 'Place of worship';

  @override
  String get poiKind_mine => 'Mina';

  @override
  String get poiKind_mineShaft => 'Poço de mina';

  @override
  String get poiKind_adit => 'Galeria de mina';

  @override
  String get poiKind_ghostTown => 'Cidade fantasma';

  @override
  String get poiKind_ruins => 'Ruínas';

  @override
  String get poiKind_monument => 'Monumento';

  @override
  String get poiKind_memorial => 'Memorial';

  @override
  String get poiKind_fort => 'Forte';

  @override
  String get poiKind_historic => 'Local histórico';

  @override
  String get poiKind_rangerStation => 'Posto de guarda-parque';

  @override
  String get poiKind_visitorCenter => 'Centro de visitantes';

  @override
  String get poiKind_hospital => 'Hospital';

  @override
  String get poiKind_police => 'Polícia';

  @override
  String get poiKind_fireStation => 'Corpo de bombeiros';

  @override
  String get poiKind_emergencyPhone => 'Telefone de emergência';

  @override
  String get poiKind_fuel => 'Posto de combustível';

  @override
  String get poiKind_restArea => 'Área de descanso';

  @override
  String get poiKind_travelCenter => 'Área de serviços';

  @override
  String get poiKind_museum => 'Museu';

  @override
  String get poiKind_city => 'Cidade';

  @override
  String get poiKind_town => 'Cidade pequena';

  @override
  String get poiKind_locality => 'Localidade';

  @override
  String get poiKind_lake => 'Lago';

  @override
  String get poiKind_river => 'Rio';

  @override
  String get poiKind_valley => 'Vale';

  @override
  String get poiKind_range => 'Serra';

  @override
  String get poiKind_trail => 'Trilha';

  @override
  String get poiKind_dirtRoad => 'Estrada de terra';

  @override
  String get poiKind_road => 'Estrada';

  @override
  String get poiKind_address => 'Endereço';

  @override
  String get poiKind_place => 'Lugar';

  @override
  String get offlineMaps_kindRouting => 'Trajetos em trilhas';

  @override
  String get offlineMaps_kindRoutingDetail =>
      'Trajetos por trilhas, estradas de terra e asfalto';

  @override
  String get offlineMaps_kindPoi => 'Pontos de interesse';

  @override
  String get offlineMaps_kindPoiDetail =>
      'Lugares para pesquisar, com textos da Wikipedia';

  @override
  String get offlineMaps_kindAddresses => 'Endereços';

  @override
  String get offlineMaps_kindAddressesDetail =>
      'Endereços com número para pesquisar';

  @override
  String get offlineMaps_useDrive => 'Usar uma unidade';

  @override
  String offlineMaps_onDrive(String name, String date) {
    return 'Mapas da unidade $name, de $date';
  }

  @override
  String get offlineMaps_backToInternet => 'Voltar para a internet';

  @override
  String get offlineMaps_keepOpen =>
      'Instalando da unidade. Mantenha o MeshTrax aberto.';

  @override
  String get offlineMaps_driveRemoved =>
      'A unidade foi removida. Os mapas da internet voltaram a ser exibidos.';

  @override
  String get offlineMaps_readingDrive => 'Lendo a unidade…';

  @override
  String get offlineMaps_noMapsOnDrive =>
      'Não há mapas do MeshTrax aí. Escolha a pasta MeshTrax-maps na unidade.';

  @override
  String offlineMaps_driveError(String error) {
    return 'Não foi possível ler a unidade: $error';
  }

  @override
  String get offlineMaps_stopDriveTitle => 'Parar de instalar da unidade?';

  @override
  String get offlineMaps_stopDriveBody =>
      'O que já foi instalado continua neste dispositivo.';

  @override
  String get offlineMaps_stopDrive => 'Parar';

  @override
  String get offlineMaps_keepInstalling => 'Continuar instalando';

  @override
  String offlineMaps_install(String size) {
    return 'Instalar $size';
  }

  @override
  String get offlineMaps_installTotal => 'Instalar';

  @override
  String get offlineMaps_routingDriveOlder =>
      'Este dispositivo tem dados de trajetos mais novos que a unidade.';

  @override
  String get offlineMaps_routingDriveIncomplete =>
      'Os dados de trajetos da unidade não cobrem todas as regiões deste dispositivo.';

  @override
  String get offlineMaps_kindWaterRouting => 'Trajetos na água';

  @override
  String get offlineMaps_kindWaterRoutingDetail => 'Trajetos pela água';

  @override
  String get offlineMaps_waterRoutingWithChart =>
      'Trajetos pela água. A carta vem junto.';

  @override
  String get offlineMaps_waterRoutingUpdatesChart =>
      'Trajetos pela água. A carta também é atualizada.';

  @override
  String get offlineMaps_waterRoutingRebuilding =>
      'Sendo refeito para as novas cartas';

  @override
  String get map_search => 'Pesquisar';

  @override
  String get map_fullScreen => 'Tela cheia';

  @override
  String get map_leaveFullScreen => 'Sair da tela cheia';

  @override
  String get map_fullScreenHintBack =>
      'Para sair da tela cheia, pressione Voltar ou toque no mesmo botão.';

  @override
  String get map_fullScreenHintTap =>
      'Para sair da tela cheia, toque no mesmo botão.';

  @override
  String get map_fullScreenHintKey =>
      'Para sair da tela cheia, pressione Esc ou clique no mesmo botão.';

  @override
  String get route_fromHere => 'Trajeto a partir daqui';

  @override
  String get route_startSet =>
      'Ponto de partida definido. Agora escolha aonde ir.';

  @override
  String get route_noStart =>
      'Sem ponto de partida. Mantenha pressionado o mapa e escolha Trajeto a partir daqui.';

  @override
  String get route_noData =>
      'Baixe Trajetos em trilhas desta região em Mapas offline.';

  @override
  String get route_pin => 'Ponto marcado';

  @override
  String get water_yourBoat => 'Seu barco';

  @override
  String get water_yourBoatIntro =>
      'Todo trajeto pela água respeita estes valores. Altere-os depois em Opções de trajeto.';

  @override
  String water_boatDraft(String draft, String keel) {
    return 'calado de $draft + $keel';
  }

  @override
  String water_boatOffLand(String distance) {
    return '$distance da terra';
  }

  @override
  String water_boatMast(String height) {
    return 'mastro de $height';
  }

  @override
  String get water_classRestricted => 'Área restrita';

  @override
  String get water_classCaution => 'Área de cautela';

  @override
  String get water_classMilitary => 'Área militar';

  @override
  String get water_classAnchorage => 'Fundeadouro';

  @override
  String get water_classDumping => 'Área de despejo';

  @override
  String get water_classTrafficLane => 'Via de tráfego';

  @override
  String get water_classSeparation => 'Zona de separação';

  @override
  String get water_classPrecautionary => 'Área de precaução';

  @override
  String get water_classInshoreTraffic => 'Zona de tráfego costeiro';

  @override
  String get water_classMarineFarm => 'Cultivo marinho';

  @override
  String get water_classBridge => 'Ponte';

  @override
  String get water_classCable => 'Cabo aéreo';

  @override
  String get water_classPipe => 'Duto aéreo';

  @override
  String get water_classConveyor => 'Esteira transportadora';

  @override
  String get water_classGate => 'Comporta';

  @override
  String get water_movedLand => 'esse ponto fica em terra ou fora das cartas';

  @override
  String get water_movedShallow => 'ali é raso demais';

  @override
  String get water_movedHazard =>
      'fica perto de um perigo raso demais para o barco';

  @override
  String get water_movedNoEntry => 'ali a entrada é proibida';

  @override
  String get water_movedMast => 'ali há algo mais baixo que o mastro';

  @override
  String water_startMoved(String distance, String why) {
    return 'Começa a $distance do ponto escolhido: $why.';
  }

  @override
  String water_endMoved(String distance, String why) {
    return 'Termina a $distance do ponto escolhido: $why.';
  }

  @override
  String water_endsShortDepth(
    String distance,
    String destination,
    String band,
    String draft,
  ) {
    return 'Termina a $distance de $destination: $band de profundidade na carta. Calados de até $draft passam.';
  }

  @override
  String water_endsShortTooShallow(
    String distance,
    String destination,
    String band,
  ) {
    return 'Termina a $distance de $destination: $band de profundidade na carta, raso demais para passar.';
  }

  @override
  String water_endsShortMast(
    String distance,
    String destination,
    String objects,
  ) {
    return 'Termina a $distance de $destination: $objects sem altura livre para o mastro.';
  }

  @override
  String water_endsShortNoWater(String distance, String destination) {
    return 'Termina a $distance de $destination: nenhuma água nas cartas liga os dois pontos.';
  }

  @override
  String water_endsShortTooLong(String distance, String destination) {
    return 'Termina a $distance de $destination: longo demais para um só trajeto. Planeje em partes.';
  }

  @override
  String water_leastDepth(String depth) {
    return 'Profundidade mínima: $depth na carta';
  }

  @override
  String water_lowestClearance(String height) {
    return 'Menor altura livre $height';
  }

  @override
  String water_lowestClearanceUnder(String height, String name) {
    return 'Menor altura livre $height, $name';
  }

  @override
  String water_shallower(String depth) {
    return 'Mais raso que $depth';
  }

  @override
  String get water_poorSurvey => 'Pouco sondado';

  @override
  String get water_needsOpening => 'precisa abrir';

  @override
  String get water_magneticModelOld =>
      'Rumos de um modelo magnético válido até 2030';

  @override
  String water_couldntKeep(String distance) {
    return 'A menos de $distance da terra';
  }

  @override
  String get water_onTheWay => 'No caminho';

  @override
  String water_stretch(String length, String from) {
    return '$length, a partir de $from do percurso';
  }

  @override
  String get water_speed => 'Velocidade';

  @override
  String get water_draft => 'Calado';

  @override
  String get water_underKeel => 'Folga sob a quilha';

  @override
  String get water_preferDepth => 'Profundidade preferida';

  @override
  String get water_none => 'Nenhuma';

  @override
  String get water_mastHeight => 'Altura do mastro';

  @override
  String get water_offLand => 'Distância da terra';

  @override
  String get water_avoidLanes => 'Vias de tráfego';

  @override
  String get water_avoidSecurity => 'Zonas de segurança';

  @override
  String get water_avoidOpening => 'Pontes móveis';

  @override
  String get water_notForNavigation => 'Não serve para navegação';

  @override
  String get water_noData =>
      'Baixe Trajetos na água desta área de cartas em Mapas offline.';

  @override
  String water_routingMissing(String area) {
    return 'Os trajetos na água de $area não estão neste celular.';
  }

  @override
  String get route_onLand => 'Trajeto por terra';

  @override
  String get route_onWater => 'Trajeto pela água';

  @override
  String get water_noTiles => 'Sem trajetos na água aqui';

  @override
  String get water_mixedBuilds =>
      'Atualize Trajetos na água em Mapas offline: as áreas são de versões diferentes.';

  @override
  String get water_noWater => 'Aqui não há água que o barco possa usar';

  @override
  String water_unchartedSpans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Sob $count vãos sem altura livre na carta',
      one: 'Sob 1 vão sem altura livre na carta',
    );
    return '$_temp0';
  }

  @override
  String get appSettings_coordinateFormat => 'Formato de coordenadas';

  @override
  String get map_copyPosition => 'Copiar posição';

  @override
  String get sheet_copyKey => 'Copiar chave';

  @override
  String get poiKind_park => 'Parque';

  @override
  String get poiKind_protectedArea => 'Área protegida';

  @override
  String get common_more => 'Ver mais';

  @override
  String get common_less => 'Ver menos';

  @override
  String get locationSharing_noPosition =>
      'Seu rádio ainda não tem localização, então ninguém pode vê-la';

  @override
  String get locationSharing_adverts => 'Localização nos anúncios';

  @override
  String get dialog_positionHint => 'Cole coordenadas ou um link de mapa';

  @override
  String get dialog_positionUnreadable =>
      'Não foi possível ler uma posição aqui';

  @override
  String get locationSharing_share => 'Compartilhar minha localização';

  @override
  String get chats_advertise => 'Anunciar';

  @override
  String get tray_drawing => 'Desenho';

  @override
  String get drawing_tabDraw => 'Desenhar';

  @override
  String get drawing_tabPaste => 'Colar';

  @override
  String get drawing_toolPen => 'Caneta';

  @override
  String get drawing_toolLine => 'Linha';

  @override
  String get drawing_toolRect => 'Retângulo';

  @override
  String get drawing_toolCircle => 'Círculo';

  @override
  String get drawing_toolEllipse => 'Elipse';

  @override
  String get drawing_toolArrow => 'Seta';

  @override
  String get drawing_undo => 'Desfazer';

  @override
  String get drawing_caption => 'Legenda';

  @override
  String get drawing_captionHint => 'Opcional, aparece abaixo da imagem';

  @override
  String drawing_bytes(int used, int max) {
    return '$used de $max bytes';
  }

  @override
  String drawing_points(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pontos',
      one: '1 ponto',
    );
    return '$_temp0';
  }

  @override
  String get drawing_keptAll =>
      'Todos os pontos que você desenhou são mantidos.';

  @override
  String drawing_simplified(String percent) {
    return 'Simplificado: as linhas se desviam no máximo $percent% do tamanho do desenho.';
  }

  @override
  String get drawing_tooDetailed =>
      'Detalhado demais para uma só mensagem, mesmo simplificado. Desfaça um traço ou use formas, que ocupam bem menos espaço.';

  @override
  String get drawing_empty => 'Desenhe com o dedo ou escolha uma forma.';

  @override
  String get drawing_pasteHint =>
      'Cole um arquivo SVG ou dados de caminho, como M10 10h80v80H10z';

  @override
  String get drawing_pasteUse => 'Usar este SVG';

  @override
  String get drawing_pasteNote =>
      'Cores e preenchimentos não são enviados: o desenho vai como linhas, na cor da caneta de quem recebe.';

  @override
  String get drawing_pasteEmpty => 'Primeiro cole um SVG ou dados de caminho.';

  @override
  String get drawing_pasteTooBig =>
      'Isso é grande ou detalhado demais para ser lido. Cole um SVG menor.';

  @override
  String get drawing_pasteUnreadable =>
      'Isso não é um SVG que o app consiga ler.';

  @override
  String get drawing_pasteNothing =>
      'Não há nada visível para desenhar nesse SVG.';

  @override
  String get drawing_copySvg => 'Copiar SVG';

  @override
  String get appSettings_drawings => 'Desenhos';

  @override
  String get appSettings_drawingsSubtitle =>
      'Imagens enviadas em SVG e como aparecem aqui';

  @override
  String get drawingSettings_show => 'Mostrar desenhos';

  @override
  String get drawingSettings_showSubtitle =>
      'Desligado mostra o código SVG no lugar dos desenhos';

  @override
  String get drawingSettings_penColor => 'Cor da caneta';

  @override
  String get drawingSettings_colorCode => 'Código de cor';

  @override
  String get drawingSettings_lineWidth => 'Espessura da linha';

  @override
  String get drawingSettings_glow => 'Brilho';

  @override
  String get drawingSettings_scanlines => 'Linhas de varredura';

  @override
  String get drawing_toolRoute => 'Trajeto';

  @override
  String get drawing_toolX => 'Marca em X';

  @override
  String get drawing_routeHint =>
      'Toque para adicionar pontos. Toque de novo no último para terminar.';

  @override
  String get drawing_mapNone => 'Sem mapa';

  @override
  String get drawing_mapUsgs => 'USGS';

  @override
  String get drawing_drawHere => 'Desenhar aqui';

  @override
  String get drawing_moveMap => 'Mover o mapa';

  @override
  String get drawing_mapHint =>
      'Arraste o mapa e ajuste o zoom até o local, depois toque em Desenhar aqui.';

  @override
  String drawing_mapAcross(String map, String distance) {
    return '$map, $distance de largura';
  }

  @override
  String get drawing_mapNotDownloaded => 'Esta área não foi baixada';

  @override
  String get listFilter_hopsAway => 'Saltos de distância';

  @override
  String get listFilter_lastHeard => 'Última vez ouvido';

  @override
  String get listFilter_heardAnyTime => 'Qualquer altura';

  @override
  String get listFilter_heardHour => 'Última hora';

  @override
  String get listFilter_heardTwoDays => 'Últimas 48 horas';

  @override
  String get listFilter_heardWeek => 'Últimos 7 dias';

  @override
  String settings_radioFirmware(String version) {
    return 'Firmware do rádio $version';
  }

  @override
  String get settings_locationTapMap =>
      'Toque no mapa para definir a posição ou digite os números.';

  @override
  String get settings_locationGpsNote =>
      'Com o GPS ligado, o rádio substitui esta posição assim que o GPS obtém um fix.';

  @override
  String get settings_gpsSleep => 'Repouso do GPS';

  @override
  String get settings_gpsSleepAlwaysOn => 'Sempre ligado';

  @override
  String settings_gpsSleepMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Acorda a cada $count minutos',
      one: 'Acorda a cada minuto',
    );
    return '$_temp0';
  }

  @override
  String settings_gpsSleepHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Acorda a cada $count horas',
      one: 'Acorda a cada hora',
    );
    return '$_temp0';
  }

  @override
  String get settings_gpsSleepNote =>
      'Economiza energia. A posição pode ter essa idade.';

  @override
  String get settings_gpsSleepFailed => 'O rádio não mudou o repouso do GPS';

  @override
  String get settings_gpsSleepTrax => 'O TRAX o mantém ligado até você sair';

  @override
  String contacts_hopsAway(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saltos',
      one: '1 salto',
      zero: 'Direto',
    );
    return '$_temp0';
  }

  @override
  String get los_lineOfSight => 'Linha de visão';

  @override
  String get los_reachFromMe => 'Alcance do rádio da minha posição';

  @override
  String get los_lineFromMe => 'Linha de visão da minha posição';

  @override
  String get los_reachFromHere => 'Alcance do rádio daqui';

  @override
  String los_reachFrom(String name) {
    return 'Alcance do rádio de $name';
  }

  @override
  String get los_reach => 'Alcance do rádio';

  @override
  String get los_clear => 'Livre';

  @override
  String get los_marginal => 'No limite';

  @override
  String get los_blocked => 'Bloqueada';

  @override
  String get los_cantTell => 'Sem dados';

  @override
  String get los_checking => 'Verificando…';

  @override
  String get los_failed => 'Não foi possível calcular a linha de visão aqui.';

  @override
  String get los_pickTarget => 'Toque em uma pessoa ou um lugar no mapa.';

  @override
  String get los_noPosition =>
      'Sua posição ainda não é conhecida. Toque no mapa para começar dali.';

  @override
  String get los_nothingInWay => 'Nada no caminho.';

  @override
  String los_groundAbove(String distance, String height) {
    return 'O terreno a $distance de você fica $height acima da linha.';
  }

  @override
  String los_groundAboveStart(String distance, String height) {
    return 'O terreno a $distance do início fica $height acima da linha.';
  }

  @override
  String los_groundWithin(String distance, String height) {
    return 'O terreno a $distance de você chega a $height da linha.';
  }

  @override
  String los_groundWithinStart(String distance, String height) {
    return 'O terreno a $distance do início chega a $height da linha.';
  }

  @override
  String get los_higherHelps =>
      'Um ponto mais alto ou uma antena mais alta ajuda.';

  @override
  String los_noContours(String length) {
    return 'Sem curvas de nível em $length desta linha.';
  }

  @override
  String los_noContoursIn(String length, String regions) {
    return 'Sem curvas de nível em $length desta linha ($regions).';
  }

  @override
  String get los_noContoursArea => 'Sem curvas de nível em parte desta área.';

  @override
  String los_noContoursAreaIn(String regions) {
    return 'Sem curvas de nível em parte desta área ($regions).';
  }

  @override
  String get los_noHeightData =>
      'Ainda não há dados de altitude para esta área.';

  @override
  String los_downloadContours(String regions, String size) {
    return 'Baixar curvas de nível de $regions ($size)';
  }

  @override
  String get los_downloadBeforeTrip =>
      'Baixe aqui as curvas de nível antes da viagem (precisa de internet).';

  @override
  String get los_spotBelowLowest =>
      'Abaixo do nível do mar: altitude desconhecida.';

  @override
  String los_nameBelowLowest(String name) {
    return '$name está abaixo do nível do mar: altitude desconhecida.';
  }

  @override
  String get los_youBelowLowest =>
      'Você está abaixo do nível do mar: altitude desconhecida. Com o GPS ligado, é usada a altitude do rádio.';

  @override
  String get los_noLinesNear =>
      'Sem curvas de nível perto desta ponta: altitude desconhecida.';

  @override
  String get los_from => 'De';

  @override
  String get los_to => 'Para';

  @override
  String get los_thisRadio => 'Este rádio';

  @override
  String get los_me => 'Eu';

  @override
  String los_meAgo(String age) {
    return 'Eu, $age';
  }

  @override
  String get los_meByHand => 'Eu, posição definida à mão';

  @override
  String get los_meNotYetGps => 'Eu, posição ainda não atualizada pelo GPS';

  @override
  String los_nameAgo(String name, String age) {
    return '$name, $age';
  }

  @override
  String get los_antenna => 'Antena';

  @override
  String get los_handHeld => 'Portátil';

  @override
  String get los_vehicle => 'Veículo';

  @override
  String get los_raised => 'Elevada';

  @override
  String get los_raisedTitle => 'Antena elevada';

  @override
  String get los_raisedLabel => 'Altura acima do solo';

  @override
  String get los_terrainOnly => 'Só o terreno, pelas suas curvas de nível.';

  @override
  String los_credits(String credits) {
    return 'Altitudes: $credits';
  }

  @override
  String get los_aboutTitle => 'Sobre a linha de visão';

  @override
  String get los_helpBody =>
      'A resposta vem só do terreno, lido das curvas de nível que você baixou. Ela não sabe nada de árvores, prédios, pessoas, linhas de energia ou outras antenas, e um topo de morro pode ser até uma curva de nível mais alto do que o desenhado.\n\n“Livre” significa que o terreno não está no caminho. Isso não garante que uma mensagem chegue. “No limite” significa que o terreno chega perto da linha. “Bloqueada” significa que o terreno está no caminho: uma mensagem ainda pode passar por cima de uma crista baixa, mas não conte com isso.\n\nTeste em campo com seus próprios rádios antes de confiar nisso.';

  @override
  String los_reachShaded(String distance) {
    return 'Sombreado: terreno livre para um rádio portátil, até $distance.';
  }

  @override
  String get los_reachUnknownPart =>
      'Parte do terreno não pode ser calculada (abaixo do nível do mar), por isso não está sombreada.';

  @override
  String get los_reachTapHint =>
      'Toque no mapa ou em um nome para ver a linha de visão até lá.';

  @override
  String get los_positionGuessed => 'Posição estimada';

  @override
  String los_positionGuessedVia(String names) {
    return 'Posição estimada (via $names)';
  }

  @override
  String los_lookFurther(String distance) {
    return 'Ver mais longe ($distance)';
  }

  @override
  String los_nobodyWithin(String distance) {
    return 'Ninguém com posição em um raio de $distance.';
  }

  @override
  String get offlineMaps_losContours => 'Curvas de nível para linha de visão';

  @override
  String get contacts_deleteComesBack =>
      'O seu rádio guarda este tipo de contacto sozinho, por isso ele volta na próxima vez que for ouvido.';

  @override
  String get tray_contact => 'Contacto';

  @override
  String get shareContact_title => 'Partilhar um contacto';

  @override
  String get shareContact_myContact => 'O meu contacto';

  @override
  String get regions_title => 'Regiões';

  @override
  String get regions_settingsSubtitle =>
      'Manter as mensagens de um canal numa área';

  @override
  String get regions_intro =>
      'Uma região mantém as mensagens de um canal nos repetidores que servem uma área. Um repetidor que não conhece a região não passa a mensagem, por isso use os nomes que os repetidores da sua área usam.';

  @override
  String get regions_yourRegions => 'As suas regiões';

  @override
  String get regions_empty =>
      'Ainda sem regiões. Adicione o nome que os repetidores da sua área usam.';

  @override
  String get regions_add => 'Adicionar região';

  @override
  String get regions_nameLabel => 'Nome da região';

  @override
  String get regions_nameHelp =>
      'As maiúsculas contam: SF e sf são duas regiões diferentes.';

  @override
  String get regions_nameBadCharacter =>
      'Espaços, pontos, vírgulas e a maioria dos sinais não são permitidos.';

  @override
  String get regions_nameTooLong => 'Demasiado longo: no máximo 30 bytes.';

  @override
  String get regions_nameExists => 'Já está na sua lista.';

  @override
  String regions_usedBy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usada por $count canais',
      one: 'Usada por 1 canal',
      zero: 'Nenhum canal a usa',
    );
    return '$_temp0';
  }

  @override
  String regions_deleteTitle(String name) {
    return 'Eliminar $name?';
  }

  @override
  String regions_deleteInUse(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canais usam esta região. Ficam sem região.',
      one: '1 canal usa esta região. Fica sem região.',
    );
    return '$_temp0';
  }

  @override
  String get regions_radioDefault => 'Região predefinida do rádio';

  @override
  String get regions_radioDefaultHelp =>
      'Guardada no rádio. Usam-na os canais sem região própria, as mensagens diretas e os anúncios, a partir de qualquer app.';

  @override
  String get regions_none => 'Nenhuma';

  @override
  String get regions_radioNoAnswer =>
      'O rádio não aceitou a alteração. Tente de novo.';

  @override
  String get regions_inQr => 'Região nos códigos QR de canal';

  @override
  String get regions_inQrSubtitle =>
      'Ligado: o código QR de um canal leva a sua região, e ler um código define a região que ele leva.';

  @override
  String get regions_unsupported =>
      'O firmware deste rádio é demasiado antigo para regiões.';

  @override
  String get channelRegion_title => 'Região';

  @override
  String channelRegion_noneWithDefault(String name) {
    return 'Nenhuma (predefinida do rádio: $name)';
  }

  @override
  String get channelRegion_everywhere => 'Em todo o lado (sem região)';

  @override
  String get channelRegion_help =>
      'As mensagens deste canal só passam por repetidores que conhecem a sua região.';

  @override
  String get channelRegion_manage => 'Gerir regiões';

  @override
  String channelRegion_qrLine(String name) {
    return 'Região: $name';
  }

  @override
  String get repeaterRegions_subtitle => 'Que regiões este repetidor passa';

  @override
  String get repeaterRegions_reading => 'A ler as regiões do repetidor…';

  @override
  String get repeaterRegions_tooOld =>
      'O firmware deste repetidor é demasiado antigo para gerir as suas regiões aqui. Precisa da 1.15 ou mais recente.';

  @override
  String get repeaterRegions_noAnswer =>
      'O repetidor não respondeu. Tente de novo.';

  @override
  String get repeaterRegions_noRegion => 'Repetir mensagens sem região';

  @override
  String get repeaterRegions_noRegionHelp =>
      'A maioria envia sem região. Desligado, este repetidor deixa de passar as mensagens deles.';

  @override
  String get repeaterRegions_noRegionOffTitle =>
      'Deixar de repetir mensagens sem região?';

  @override
  String get repeaterRegions_noRegionOffBody =>
      'Ninguém por perto que não use uma região será repetido por este repetidor.';

  @override
  String get repeaterRegions_turnOff => 'Desligar';

  @override
  String get repeaterRegions_own => 'Região própria do repetidor';

  @override
  String get repeaterRegions_ownHelp =>
      'Usam-na os seus anúncios, e também as suas respostas quando não sabe em que região chegou um pedido.';

  @override
  String get repeaterRegions_onRepeater => 'Regiões neste repetidor';

  @override
  String get repeaterRegions_empty =>
      'Ainda sem regiões. Uma mensagem com região só é repetida aqui depois de a sua região ser adicionada.';

  @override
  String get repeaterRegions_mayBeIncomplete =>
      'A lista do repetidor é longa e a resposta foi cortada, por isso podem faltar regiões aqui.';

  @override
  String get repeaterRegions_repeated => 'Repetida';

  @override
  String get repeaterRegions_notRepeated => 'Não repetida';

  @override
  String repeaterRegions_removeTitle(String name) {
    return 'Remover $name do repetidor?';
  }

  @override
  String get repeaterRegions_hasChildren =>
      'O repetidor ainda tem regiões abaixo desta. Remova-as primeiro.';

  @override
  String repeaterRegions_refused(String reply) {
    return 'O repetidor disse: $reply';
  }

  @override
  String get repeaterRegions_fromYours => 'Das suas regiões';

  @override
  String get repeaterRegions_alreadyThere => 'Já está neste repetidor.';

  @override
  String channelRegion_qrInclude(String name) {
    return 'Incluir a região $name';
  }

  @override
  String get channelRegion_nearbyOption => 'Só perto (sem repetidores)';

  @override
  String get channelRegion_nearby => 'Só perto';

  @override
  String get channelRegion_nearbyHelp =>
      'Só os rádios ao alcance o ouvem. Enviado uma vez, sem novas tentativas.';

  @override
  String get channelRegion_nearbyTrip =>
      'Os informes do TRAX neste canal não serão retransmitidos por outros rádios.';

  @override
  String nearbyRegions_withPlain(String names) {
    return 'Regiões: $names e mensagens sem região';
  }

  @override
  String nearbyRegions_only(String names) {
    return 'Regiões: só $names, não mensagens sem região';
  }

  @override
  String get nearbyRegions_noneButPlain => 'Sem regiões';

  @override
  String get nearbyRegions_nothing =>
      'Não repete nada: nem regiões nem mensagens sem região';

  @override
  String nearbyRegions_old(String line, String ago) {
    return '$line · há $ago';
  }

  @override
  String channelRegion_carriers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetidores perto',
      one: '1 repetidor perto',
    );
    return '$_temp0';
  }

  @override
  String get channelRegion_noCarrier => 'Nenhum repetidor perto a leva';

  @override
  String get regions_heardNearby => 'Ouvidas de repetidores perto';

  @override
  String regions_nearbySpelling(String name) {
    return 'Os repetidores perto escrevem-na $name';
  }

  @override
  String get regions_useSpelling => 'Usar';

  @override
  String channelPath_regionUnknown(String code) {
    return 'Uma que não conhece (código $code)';
  }

  @override
  String chat_channelNoSignRegion(String region) {
    return 'Enviado em $region · sem sinal de quem o recebeu. Os repetidores que não conhecem $region descartam-no.';
  }

  @override
  String get myLocation_title => 'Minha localização';

  @override
  String get myLocation_onlyYou => 'Só você';

  @override
  String get myLocation_people => 'Pessoas que você escolheu podem perguntar';

  @override
  String get myLocation_everyone =>
      'Todos os salvos no seu rádio podem perguntar';

  @override
  String get myLocation_adverts => 'Nos seus anúncios';

  @override
  String get myLocation_gpsNoFix => 'GPS ligado, ainda sem posição';

  @override
  String get myLocation_radioGps => 'GPS do rádio';

  @override
  String myLocation_fix(String ago, String position) {
    return 'Posição há $ago · $position';
  }

  @override
  String get myLocation_noFix => 'Ainda sem posição.';

  @override
  String get myLocation_offSaves => 'Desligado economiza bateria.';

  @override
  String myLocation_lastFix(String time) {
    return 'Última posição às $time.';
  }

  @override
  String get myLocation_inAdverts => 'Nos meus anúncios';

  @override
  String get myLocation_advertsHint => 'Qualquer pessoa que ouça seu rádio';

  @override
  String get myLocation_advertsInfo =>
      'Seus anúncios levam sua localização a qualquer pessoa que os ouça: a posição do GPS ou, com o GPS desligado, a última posição ou uma localização digitada. Eles só saem quando você envia um, ou quando o TRAX envia.';

  @override
  String get myLocation_peopleWho => 'Pessoas que podem perguntar';

  @override
  String get myLocation_nobody => 'Ninguém';

  @override
  String myLocation_allSaved(int count) {
    return 'Todos os salvos no seu rádio ($count)';
  }

  @override
  String get myLocation_pickPeople => 'Escolher pessoas em vez disso';

  @override
  String get myLocation_batterySensors => 'Bateria e sensores';

  @override
  String get myLocation_peopleHint =>
      'Elas podem perguntar ao seu rádio onde ele está, e a bateria dele.';

  @override
  String get myLocation_addSomeone => 'Adicionar alguém';

  @override
  String myLocation_search(int count) {
    return 'Pesquisar $count contatos';
  }

  @override
  String get myLocation_recent => 'Mensagens recentes';

  @override
  String get myLocation_canAsk => 'Pode perguntar';

  @override
  String get myLocation_gpsFix => 'Posição GPS';

  @override
  String get myLocation_fix3d => 'Posição 3D';

  @override
  String get myLocation_fix2d => 'Posição 2D';

  @override
  String get myLocation_fixNow => 'Com posição';

  @override
  String get myLocation_noFixNow => 'Sem posição';

  @override
  String get myLocation_satellitesLabel => 'Satélites em uso';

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
  String get myLocation_searchingLabel => 'Procurando posição';

  @override
  String myLocation_searching(String time) {
    return 'Procurando há $time';
  }

  @override
  String get myLocation_gpsPeriod => 'Intervalo do GPS';

  @override
  String myLocation_every(String time) {
    return 'A cada $time';
  }

  @override
  String get myLocation_nextFixLabel => 'Próxima posição';

  @override
  String myLocation_nextFix(String time) {
    return 'Próxima posição em $time';
  }

  @override
  String get myLocation_gpsSwitch => 'Chave do GPS';

  @override
  String get myLocation_switchedOff => 'Desligado no rádio';

  @override
  String get myLocation_locateNow => 'Localizar agora';

  @override
  String get myLocation_locateFailed => 'O GPS não despertou';

  @override
  String get iconHelp_title => 'O que os ícones significam';

  @override
  String get iconHelp_tap => 'Toque em um ícone na barra para abri-lo.';

  @override
  String get iconHelp_radio => 'Rádio';

  @override
  String get iconHelp_battery => 'Bateria do rádio';

  @override
  String get iconHelp_batteryText => 'Toque para ver os volts.';

  @override
  String get iconHelp_signal => 'Sinal';

  @override
  String get iconHelp_signalText =>
      'Quão bem seu rádio ouve o melhor repetidor perto de você. Toque para ver a lista.';

  @override
  String get iconHelp_repeaters => 'Repetidores ouvidos';

  @override
  String get iconHelp_repeatersText =>
      'Quantos · o código do melhor · há quanto tempo';

  @override
  String get iconHelp_traxOff => 'Modo TRAX desligado';

  @override
  String get iconHelp_traxOn => 'Modo TRAX ligado';

  @override
  String get iconHelp_traxOnText => 'Seu rádio está na frequência do grupo.';

  @override
  String get iconHelp_who => 'Minha localização: quem pode vê-la';

  @override
  String get iconHelp_people => 'Pessoas que você escolheu';

  @override
  String get iconHelp_peopleText =>
      'Elas podem perguntar ao seu rádio onde ele está.';

  @override
  String get iconHelp_advertsText => 'Qualquer pessoa que ouça seu rádio.';

  @override
  String get iconHelp_gps => 'Minha localização: GPS do rádio';

  @override
  String get iconHelp_filled => 'Cheio: GPS ligado';

  @override
  String get iconHelp_outline => 'Contorno: GPS desligado';

  @override
  String get iconHelp_dashed => 'Tracejado: ainda sem posição GPS';

  @override
  String get iconHelp_red => 'Vermelho: sem posição, e alguém pode vê-la';

  @override
  String get traxGuide_title => 'Como o TRAX funciona';

  @override
  String get traxGuide_lead =>
      'O TRAX compartilha onde cada um está só pelos seus rádios: sem sinal de celular, sem repetidores. Digamos que você vai na frente, os amigos vêm atrás e mais gente se junta amanhã.';

  @override
  String get traxGuide_beforeTitle => 'Antes de sair';

  @override
  String get traxGuide_before =>
      'Crie um canal privado para a viagem. Todos entram nele, adicionam uns aos outros como contatos e escrevem nele uma vez.';

  @override
  String get traxGuide_trailheadTitle => 'No ponto de partida';

  @override
  String get traxGuide_trailhead =>
      'Quando seu rádio tiver posição GPS, toque na pegada de bota e em Mudar para TRAX. Seu rádio passa para a frequência do grupo, e os outros recebem “Mudar também?”.';

  @override
  String get traxGuide_trailTitle => 'Na trilha';

  @override
  String get traxGuide_trail =>
      'Cada celular envia a localização do seu rádio para o canal da viagem a cada um ou dois minutos, e o seu rastro de vez em quando. O botão das três pessoas no mapa lista todos: a que distância, em que direção, quando foram ouvidos.';

  @override
  String get traxGuide_behindTitle => 'Amigos atrás de você';

  @override
  String get traxGuide_behind =>
      'Cada rádio retransmite as mensagens dos outros, então as deles chegam à frente por meio de você. Eles veem você como o seu ícone no mapa; um toque mostra o seu rastro para seguir.';

  @override
  String get traxGuide_quietTitle => 'Alguém em silêncio?';

  @override
  String get traxGuide_quiet =>
      'O cartão da pessoa mostra quando ela foi ouvida pela última vez. Pergunte ao rádio dela: ele responde sozinho, mesmo com o celular dela desligado.';

  @override
  String get traxGuide_joinTitle => 'Entrando no dia seguinte';

  @override
  String get traxGuide_join =>
      'Adicione o canal da viagem. Nas configurações do TRAX, escolha-o e o fim da viagem, e Longo alcance se o grupo usar. Depois mude. O rastro de todos dos últimos 2 dias chega aos poucos.';

  @override
  String get traxGuide_sosTitle => 'SOS';

  @override
  String get traxGuide_sos =>
      'No chat da viagem, toque em + e depois em SOS. O grupo recebe sua localização a cada 2 minutos até você cancelar.';

  @override
  String get traxGuide_endTitle => 'Quando a viagem termina';

  @override
  String get traxGuide_end =>
      'O MeshTrax pede que você saia. Até você sair, a malha normal não ouve você.';

  @override
  String get traxGuide_iconsTitle => 'Os ícones';

  @override
  String get traxGuide_member => 'Um membro, com o ícone que escolheu';

  @override
  String get traxGuide_memberText => 'O seu fica nas configurações do TRAX.';

  @override
  String get traxGuide_old => 'Cinza: a posição GPS pode estar desatualizada';

  @override
  String get traxGuide_you => 'Você';

  @override
  String get traxGuide_yourTrack => 'Seu rastro';

  @override
  String get traxGuide_theirTrack =>
      'O rastro da pessoa, enquanto o cartão dela está aberto';

  @override
  String get traxGuide_tripChannel => 'O canal da viagem';

  @override
  String get traxGuide_tripChannelText =>
      'Primeiro em Conversas enquanto o TRAX está ligado.';

  @override
  String get traxGuide_dontShowAgain => 'Não mostrar novamente';

  @override
  String get trex_title => 'TREX';

  @override
  String get trex_import => 'Importar';

  @override
  String get trex_importing => 'Importando…';

  @override
  String get trex_empty => 'Nenhum TREX ainda';

  @override
  String get trex_emptyHint =>
      'Importe arquivos GPX, ou um zip com eles, para vê-los no mapa e segui-los.';

  @override
  String get trex_search => 'Pesquisar TREX';

  @override
  String get trex_sort => 'Ordenar';

  @override
  String get trex_sortNearMe => 'Perto de mim';

  @override
  String get trex_sortName => 'Nome';

  @override
  String get trex_sortNewest => 'Mais recentes';

  @override
  String get trex_sortLength => 'Comprimento';

  @override
  String trex_importAdded(int count) {
    return 'TREX importados: $count';
  }

  @override
  String trex_importDuplicates(int count) {
    return 'Já estavam no TREX: $count';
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
      other: '$count fotos não puderam ser lidas',
      one: '1 foto não pôde ser lida',
    );
    return '$_temp0';
  }

  @override
  String trex_importEmpty(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não tinham linha',
      one: '1 arquivo não tinha linha',
    );
    return '$_temp0';
  }

  @override
  String trex_importUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count arquivos não puderam ser lidos',
      one: '1 arquivo não pôde ser lido',
    );
    return '$_temp0';
  }

  @override
  String get trex_importNothing => 'Nada para importar';

  @override
  String trex_away(String distance) {
    return 'A $distance daqui';
  }

  @override
  String trex_climbFact(String height) {
    return '$height de subida';
  }

  @override
  String get trex_descent => 'Descida';

  @override
  String trex_atLeast(String value) {
    return 'pelo menos $value';
  }

  @override
  String get trex_noContours =>
      'Sem altitudes: não há curvas de nível baixadas aqui.';

  @override
  String get trex_downloadContours => 'Baixar curvas de nível';

  @override
  String get trex_workingOutHeights => 'Calculando altitudes…';

  @override
  String get trex_caveat =>
      'O MeshTrax não sabe de interdições, erosões ou quais caminhos exigem 4x4.';

  @override
  String get trex_waypoints => 'Pontos de passagem';

  @override
  String trex_offLine(String distance) {
    return 'A $distance do TREX';
  }

  @override
  String get trex_follow => 'Seguir';

  @override
  String get trex_stopFollowing => 'Parar de seguir';

  @override
  String get trex_exportGpx => 'Exportar GPX';

  @override
  String get trex_showOnMap => 'Mostrar no mapa';

  @override
  String get trex_rename => 'Renomear';

  @override
  String get trex_colour => 'Cor';

  @override
  String get trex_select => 'Selecionar';

  @override
  String trex_selected(int count) {
    return 'Selecionados: $count';
  }

  @override
  String trex_deleteTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Excluir $count TREX?',
      one: 'Excluir este TREX?',
    );
    return '$_temp0';
  }

  @override
  String get trex_deleteBody => 'Isso não pode ser desfeito.';

  @override
  String trex_deleteBodyPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fotos também são excluídas. Isso não pode ser desfeito.',
      one: 'A foto dele também é excluída. Isso não pode ser desfeito.',
    );
    return '$_temp0';
  }

  @override
  String get trex_exportFailed => 'Não exportado';

  @override
  String get mapLayers_trex => 'TREX';

  @override
  String get trex_followReversed => 'Seguir a partir do fim';

  @override
  String get trex_turnAround => 'Dar meia-volta';

  @override
  String get trex_waitingForPosition =>
      'Aguardando uma posição do GPS do seu rádio. Ele precisa ver o céu sem obstáculos.';

  @override
  String get trex_offWarning => 'Avisar ao sair do TREX';

  @override
  String trex_offWarningHint(String distance) {
    return 'Um som, uma vibração e uma notificação após 30 s a mais de $distance do TREX';
  }

  @override
  String trex_backOnTrexAlert(String name) {
    return 'De volta a $name';
  }

  @override
  String trex_noMap(String distance) {
    return 'Sem mapa baixado em $distance deste TREX';
  }

  @override
  String trex_noContoursFor(String distance) {
    return 'Sem curvas de nível em $distance deste TREX';
  }

  @override
  String get trex_download => 'Baixar';

  @override
  String get trex_saveMyTrack => 'Salvar meu rastro como TREX';

  @override
  String get trex_saveTrackTitle => 'Salvar seu rastro como TREX?';

  @override
  String get trex_saveTrackText =>
      'A linha atrás de você, para seguir de novo ou compartilhar. As interrupções não são preenchidas.';

  @override
  String get trex_sinceTrax => 'Desde o início do modo TRAX';

  @override
  String trex_lastHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'As últimas $hours horas',
      one: 'A última hora',
    );
    return '$_temp0';
  }

  @override
  String trex_allKept(int hours) {
    return 'Tudo, as últimas $hours horas';
  }

  @override
  String get trex_noTrackYet => 'Ainda não há rastro para salvar';

  @override
  String trex_trackName(String when) {
    return 'Rastro de $when';
  }

  @override
  String get trex_alreadyKept => 'Já está no TREX';

  @override
  String trex_savedAs(String name) {
    return 'Salvo como $name';
  }

  @override
  String get trex_open => 'Abrir';

  @override
  String get trex_fromTrax => 'Do seu rastro TRAX';

  @override
  String get trex_edit => 'Editar';

  @override
  String get trex_editTitle => 'Editar TREX';

  @override
  String get trex_undo => 'Desfazer';

  @override
  String get trex_redo => 'Refazer';

  @override
  String get trex_editHint =>
      'Toque em um ponto para mudá-lo, toque na linha para adicionar um, ou mantenha pressionado para adicionar um ponto de passagem.';

  @override
  String get trex_pointHint => 'Toque no mapa para mover este ponto.';

  @override
  String get trex_startHere => 'Começar aqui';

  @override
  String get trex_endHere => 'Terminar aqui';

  @override
  String get trex_splitHere => 'Dividir aqui';

  @override
  String get trex_deletePoint => 'Excluir ponto';

  @override
  String get trex_keepTwoPoints => 'Uma linha precisa de dois pontos';

  @override
  String trex_splitTitle(String name) {
    return 'Dividir $name aqui?';
  }

  @override
  String get trex_splitText =>
      'A parte depois deste ponto vira um TREX separado. Suas alterações até agora são salvas junto, e depois não poderão ser desfeitas.';

  @override
  String get trex_split => 'Dividir';

  @override
  String trex_splitPartName(String name) {
    return '$name, parte 2';
  }

  @override
  String get trex_splitDone => 'Dividido em dois';

  @override
  String get trex_join => 'Juntar outro TREX';

  @override
  String trex_joinTitle(String name) {
    return 'Juntar $name ao final?';
  }

  @override
  String get trex_joinStraight => 'Com um trecho reto entre eles';

  @override
  String get trex_joinGap => 'Com uma lacuna entre eles';

  @override
  String get trex_joinButton => 'Juntar';

  @override
  String get trex_waypoint => 'Ponto de passagem';

  @override
  String get trex_waypointName => 'Nome';

  @override
  String get trex_waypointNote => 'Nota';

  @override
  String get trex_change => 'Alterar';

  @override
  String get trex_move => 'Mover';

  @override
  String get trex_waypointMoveHint =>
      'Toque no mapa onde fica o ponto de passagem.';

  @override
  String get trex_leaveTitle => 'Sair sem salvar?';

  @override
  String trex_leaveText(String name) {
    return 'Suas alterações em $name serão perdidas.';
  }

  @override
  String get trex_keepEditing => 'Continuar editando';

  @override
  String get trex_leave => 'Sair';

  @override
  String get trex_new => 'Novo TREX';

  @override
  String get trex_newTitle => 'Novo TREX';

  @override
  String get trex_newName => 'Novo TREX';

  @override
  String get trex_nameTitle => 'Dê um nome a este TREX';

  @override
  String get trex_noRouteHere => 'Sem caminho por trilhas aqui: trecho reto';

  @override
  String get trex_findingWay => 'Procurando o caminho…';

  @override
  String get trex_buildFirstHint => 'Toque no mapa onde ele começa.';

  @override
  String get trex_buildNextHint => 'Toque no mapa para a próxima parada.';

  @override
  String get trex_noRoutingData =>
      'Nenhum dado de trajetos foi baixado, então os trechos são retos.';

  @override
  String trex_offPaths(String distance) {
    return '$distance fora de caminhos';
  }

  @override
  String get trex_straight => 'Reto';

  @override
  String get trex_backToStart => 'Voltar ao início';

  @override
  String get trex_returnSameWay => 'Voltar pelo mesmo caminho';

  @override
  String get trex_saveFailed =>
      'Não foi possível salvar o TREX. Tente de novo.';

  @override
  String trex_redoLastAs(String type) {
    return 'Refazer o último trecho: $type';
  }

  @override
  String get trex_leaveNewText => 'Este novo TREX será perdido.';

  @override
  String get trex_saveRoute => 'Salvar como TREX';

  @override
  String trex_routeName(String destination) {
    return 'Até $destination';
  }

  @override
  String get trex_buildModeHint => 'Os botões abaixo escolhem como chegar lá.';

  @override
  String get trex_share => 'Compartilhar';

  @override
  String get trex_shareOn => 'Compartilhar em';

  @override
  String trex_shareTitle(String name, String channel) {
    return 'Compartilhar $name em $channel?';
  }

  @override
  String trex_shareText(int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pacotes',
      one: '1 pacote',
    );
    return '$_temp0, mais ou menos como uma foto. Qualquer pessoa no canal que use o MeshTrax pode salvá-lo. As notas e fotos dele ficam neste celular.';
  }

  @override
  String trex_shareHashtagChannel(String channel) {
    return '$channel é um canal com hashtag: qualquer pessoa que saiba o nome dele pode ler esta rota, com início, fim e pontos de passagem. Só o MeshTrax a mostra, então a maioria das pessoas ali não vai vê-la, mas cada repetidor envia tudo de novo.';
  }

  @override
  String get trex_noChannel =>
      'Os TREX vão por canais privados e canais com hashtag. Adicione um para compartilhar.';

  @override
  String trex_shareWaypointsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Os últimos $count pontos de passagem não cabem, então não são enviados.',
      one: 'O último ponto de passagem não cabe, então não é enviado.',
    );
    return '$_temp0';
  }

  @override
  String get trex_notConnected => 'Conecte um rádio para compartilhar';

  @override
  String get trex_radioTooOld =>
      'O firmware deste rádio é antigo demais para compartilhar um TREX. Ele precisa da 1.15 ou mais recente.';

  @override
  String trex_sendingPacket(int packet, int packets) {
    return 'Pacote $packet de $packets';
  }

  @override
  String get trex_notSent => 'Não enviado';

  @override
  String trex_waypointCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pontos de passagem',
      one: '1 ponto de passagem',
    );
    return '$_temp0';
  }

  @override
  String trex_fromSender(String name) {
    return 'De $name';
  }

  @override
  String get trex_saved => 'Salvo';

  @override
  String get trex_cantRead => 'Não é possível ler este TREX';

  @override
  String get trex_waitTitle => 'Aguarde para compartilhar';

  @override
  String trex_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Espere $minutes minutos',
      one: 'Espere um minuto',
    );
    return '$_temp0: nas frequências do MeshCore, as fotos e os TREX enviados por repetidores dividem o ar.';
  }

  @override
  String trex_incoming(String name, int have, int count) {
    return 'TREX de $name: $have de $count';
  }

  @override
  String trex_aheadOfYou(String distance) {
    return '$distance à sua frente no TREX';
  }

  @override
  String trex_behindYou(String distance) {
    return '$distance atrás de você no TREX';
  }

  @override
  String get trex_withYou => 'Com você no TREX';

  @override
  String get trex_gpsOff =>
      'O GPS do seu rádio está desligado, então não há progresso';

  @override
  String get trex_notConnectedFollow => 'Conecte seu rádio para seguir';

  @override
  String trex_notConnectedLastKnown(String time) {
    return 'Rádio não conectado · última posição $time';
  }

  @override
  String trex_lastKnown(String time) {
    return 'Última posição $time';
  }

  @override
  String trex_toGo(String distance) {
    return 'Faltam $distance';
  }

  @override
  String trex_doneSoFar(String distance) {
    return '$distance percorridos';
  }

  @override
  String trex_nextAt(String distance, String name) {
    return '$distance até $name';
  }

  @override
  String trex_itsTo(String direction) {
    return 'Direção $direction';
  }

  @override
  String trex_offTrexAlertWay(String distance, String name, String direction) {
    return 'Fora do TREX: a $distance de $name. Direção $direction.';
  }

  @override
  String trex_stoppedFollowing(String name) {
    return 'Você parou de seguir $name';
  }

  @override
  String trex_followingOtherWay(String name) {
    return 'Seguindo $name no sentido contrário';
  }

  @override
  String trex_followingName(String name) {
    return 'Seguindo $name';
  }

  @override
  String get trex_whatIs =>
      'TRAX são os rastros atrás de você. TREX são as rotas à sua frente.';

  @override
  String get trexGuide_title => 'Como o TREX funciona';

  @override
  String get trexGuide_lead =>
      'TRAX são os rastros que as pessoas deixam para trás. TREX são as rotas que elas seguem: uma linha no mapa, seus pontos de passagem e suas altitudes.';

  @override
  String get trexGuide_getTitle => 'Obter um';

  @override
  String get trexGuide_get =>
      'Importe arquivos GPX ou um zip com eles, salve seu rastro TRAX, crie um parada por parada com Novo TREX, ou salve um que um amigo compartilhou em uma conversa.';

  @override
  String get trexGuide_followTitle => 'Segui-lo';

  @override
  String get trexGuide_follow =>
      'Toque em um TREX e depois em Seguir. A barra sobre o mapa mostra quanto falta e o próximo ponto de passagem. Seguir a partir do fim faz o caminho no sentido contrário.';

  @override
  String get trexGuide_offTitle => 'Fora do TREX';

  @override
  String trexGuide_off(String distance) {
    return 'A mais de $distance dele por 30 s, seu celular avisa você e diz para que lado ele fica. Ele usa o GPS do seu rádio: com o GPS desligado ou uma posição antiga, a barra informa isso e não avisa.';
  }

  @override
  String get trexGuide_straightTitle => 'Trechos tracejados';

  @override
  String get trexGuide_straight =>
      'Um trecho tracejado vai em linha reta, fora dos caminhos: por um leito seco, dunas ou campo aberto. Nada garante que dá para passar por ali.';

  @override
  String get trexGuide_heightsTitle => 'Altitudes';

  @override
  String get trexGuide_shareOn =>
      'Compartilhar envia um TREX pelo rádio em um canal privado ou com hashtag, em poucos pacotes, no ritmo de uma foto. Em um canal com hashtag, qualquer pessoa que saiba o nome dele pode ler a rota.';

  @override
  String get trexGuide_heights =>
      'A subida e o perfil de altitude vêm das suas curvas de nível baixadas, não do arquivo, então todo TREX é medido do mesmo jeito.';

  @override
  String get trexGuide_shareTitle => 'Compartilhá-lo';

  @override
  String get trexGuide_photosTitle => 'Fotos';

  @override
  String get trexGuide_photos =>
      'Adicione fotos a um TREX pela ficha dele, colocadas onde foram tiradas. As que você tira no MeshTrax também ficam nas fotos do celular. Elas ficam fora dos backups: Exportar GPX com fotos as guarda com o TREX.';

  @override
  String get trex_sendAgain => 'Enviar de novo';

  @override
  String trex_incomingLost(String name, int have, int count) {
    return 'O TREX de $name não chegou inteiro ($have de $count)';
  }

  @override
  String get tray_trex => 'TREX';

  @override
  String get trex_pickToShare => 'Compartilhar um TREX';

  @override
  String get trex_openTrex => 'Abrir o TREX';

  @override
  String trex_waypointAlong(String distance, String name) {
    return '$distance ao longo de $name';
  }

  @override
  String get trex_selectAll => 'Selecionar tudo';

  @override
  String trex_importCouldntRead(String names) {
    return 'Não foi possível ler $names';
  }

  @override
  String get trex_symbolPlace => 'Lugar';

  @override
  String get trex_symbolFlag => 'Bandeira';

  @override
  String get trex_symbolCamp => 'Acampamento';

  @override
  String get trex_symbolWater => 'Água';

  @override
  String get trex_symbolLodge => 'Pousada ou abrigo';

  @override
  String get trex_symbolMine => 'Mina';

  @override
  String get trex_symbolInfo => 'Informação';

  @override
  String get trex_colourPurple => 'Roxo';

  @override
  String get trex_colourPink => 'Rosa';

  @override
  String get trex_colourTeal => 'Verde-azulado';

  @override
  String get trex_colourBrown => 'Marrom';

  @override
  String get trex_colourOlive => 'Verde-oliva';

  @override
  String get trex_colourIndigo => 'Índigo';

  @override
  String get trex_photos => 'Fotos';

  @override
  String get trex_addPhoto => 'Adicionar foto';

  @override
  String get trex_photoUntitled => 'Foto';

  @override
  String get trex_openPhoto => 'Abrir foto';

  @override
  String get trex_takePhoto => 'Tirar uma foto';

  @override
  String get trex_fromPhotos => 'Das suas fotos';

  @override
  String get trex_placePhotoTitle => 'Onde ela foi tirada?';

  @override
  String get trex_placeTaken => 'Pela foto';

  @override
  String get trex_placeHere => 'Onde estou';

  @override
  String get trex_placeOnMap => 'Escolher no mapa';

  @override
  String trex_alongTrex(String distance) {
    return '$distance ao longo do TREX';
  }

  @override
  String get trex_photoCaption => 'Legenda';

  @override
  String get trex_add => 'Adicionar';

  @override
  String get trex_next => 'Avançar';

  @override
  String get trex_photoBackupHint =>
      'As fotos ficam fora dos backups: Exportar GPX com fotos as guarda.';

  @override
  String trex_photoAddedOn(String date) {
    return 'Adicionada em $date';
  }

  @override
  String trex_photoLabel(String name, String distance) {
    return '$name, $distance ao longo do TREX';
  }

  @override
  String get trex_photoAdded => 'Foto adicionada';

  @override
  String get trex_photoAddedSaved =>
      'Foto adicionada e salva nas fotos do celular';

  @override
  String get trex_photoNotKept => 'Não foi possível guardar a foto';

  @override
  String get trex_photoMissing => 'Foto não está neste celular';

  @override
  String get trex_photoMissingHint =>
      'As fotos ficam fora dos backups. Exportar GPX com fotos as guarda.';

  @override
  String get trex_photoBringBack =>
      'Importe o zip de Exportar GPX com fotos para recuperá-la.';

  @override
  String get trex_coverSet => 'Usar como capa';

  @override
  String get trex_coverIs => 'Foto de capa';

  @override
  String get trex_movePhoto => 'Mover';

  @override
  String get trex_deletePhotoTitle => 'Excluir esta foto?';

  @override
  String get trex_deletePhotoBody => 'Ela sai do TREX e deste celular.';

  @override
  String get trex_placePickHint => 'Toque no mapa onde a foto foi tirada.';

  @override
  String get trex_placeHereButton => 'Colocar aqui';

  @override
  String get trex_exportGpxOnly => 'Só GPX';

  @override
  String get trex_exportWithPhotos => 'GPX com fotos';

  @override
  String trex_photoAt(String distance, String name, String time) {
    return '$distance ao longo de $name · adicionada em $time';
  }

  @override
  String channelRegion_observers(String region) {
    return 'Verificar com observadores em $region';
  }

  @override
  String get channelRegion_observersOn =>
      'Pergunta aos observadores se cada envio aqui foi ouvido';

  @override
  String get channelRegion_observersOff =>
      'Sem verificação com observadores aqui, nem envio extra após um só repetidor';

  @override
  String channelRegion_observersQuiet(int count, String when) {
    return 'Nenhum observador ouviu os últimos $count envios aqui. Nova tentativa $when';
  }

  @override
  String get appSettings_youTubeThumbnails => 'Miniaturas do YouTube';

  @override
  String get appSettings_youTubeThumbnailsSubtitle =>
      'Mostra uma imagem para links do YouTube nos chats, obtida do YouTube';

  @override
  String get appSettings_autoPlayGifs => 'Reproduzir GIFs automaticamente';

  @override
  String get appSettings_autoPlayGifsSubtitle =>
      'Desligado: um GIF mostra a primeira imagem até você tocar nele';

  @override
  String get alert_warning => 'Alerta meteorológico';

  @override
  String get alert_watch => 'Vigilância meteorológica';

  @override
  String get alert_advisory => 'Aviso meteorológico';

  @override
  String get alert_statement => 'Comunicado meteorológico';

  @override
  String get alert_general => 'Alerta';

  @override
  String alert_updated(String time) {
    return 'Atualizado $time';
  }

  @override
  String alert_cancelledAt(String time) {
    return 'Cancelado $time';
  }

  @override
  String alert_cancelNotVerified(String name) {
    return 'Cancelamento de $name, não verificado';
  }

  @override
  String alert_updateNotVerified(String name) {
    return 'Atualização de $name, não verificada';
  }

  @override
  String get alert_test => 'Teste';

  @override
  String alert_relayedFrom(String source) {
    return 'De $source · retransmitido';
  }

  @override
  String get alert_relayed => 'Alerta retransmitido';

  @override
  String get weather_report => 'Clima';

  @override
  String weather_forecast(String period) {
    return 'Previsão · $period';
  }

  @override
  String weather_sky(String sky) {
    String _temp0 = intl.Intl.selectLogic(sky, {
      'clear': 'céu limpo',
      'sunny': 'ensolarado',
      'fair': 'poucas nuvens',
      'partly': 'parcialmente nublado',
      'cloudy': 'nublado',
      'overcast': 'encoberto',
      'fog': 'nevoeiro',
      'frz_fog': 'nevoeiro congelante',
      'mist': 'névoa úmida',
      'haze': 'névoa seca',
      'smoke': 'fumaça',
      'dust': 'poeira',
      'sand': 'areia',
      'ash': 'cinzas',
      'drizzle': 'garoa',
      'rain': 'chuva',
      'showers': 'pancadas de chuva',
      'tstorm': 'trovoada',
      'snow': 'neve',
      'blsnow': 'neve soprada pelo vento',
      'sleet': 'chuva com neve',
      'frz_rain': 'chuva congelante',
      'hail': 'granizo',
      'wind': 'vento',
      'funnel': 'nuvem funil',
      'other': '$sky',
    });
    return '$_temp0';
  }

  @override
  String weather_light(String sky) {
    return '$sky leve';
  }

  @override
  String weather_heavy(String sky) {
    return '$sky forte';
  }

  @override
  String get weather_skyLabel => 'Céu';

  @override
  String get weather_temperature => 'Temperatura';

  @override
  String weather_feelsLike(String value) {
    return 'Sensação de $value';
  }

  @override
  String weather_dewPoint(String value) {
    return 'Ponto de orvalho $value';
  }

  @override
  String weather_high(String value) {
    return 'Máx. $value';
  }

  @override
  String weather_low(String value) {
    return 'Mín. $value';
  }

  @override
  String weather_sea(String value) {
    return 'Mar $value';
  }

  @override
  String get weather_humidity => 'Umidade';

  @override
  String get weather_wind => 'Vento';

  @override
  String weather_gusts(String speed) {
    return 'rajadas de $speed';
  }

  @override
  String get weather_pressure => 'Pressão';

  @override
  String get weather_visibility => 'Visibilidade';

  @override
  String get weather_cloud => 'Nebulosidade';

  @override
  String get weather_rain => 'Chuva';

  @override
  String get weather_snow => 'Neve';

  @override
  String get weather_rainChance => 'Chance de chuva ou neve';

  @override
  String get weather_uv => 'Índice UV';

  @override
  String get weather_airQuality => 'Qualidade do ar';

  @override
  String get weather_lightning => 'Raio mais próximo nos últimos 15 minutos';

  @override
  String get weather_waves => 'Ondas';

  @override
  String get weather_tide => 'Maré';

  @override
  String get weather_river => 'Nível do rio / cota de inundação';

  @override
  String get weather_space => 'Clima espacial';

  @override
  String get weather_sun => 'Nascer e pôr do sol';

  @override
  String get weather_station => 'Estação';

  @override
  String get weather_alertInForce => 'Alerta em vigor';

  @override
  String get tray_voice => 'Mensagem de voz';

  @override
  String get voice_settingsTitle => 'Mensagens de voz';

  @override
  String voice_enableHint(String size) {
    return 'Grave, envie e ouça mensagens de voz pelo rádio. Requer o modelo de voz de $size neste celular.';
  }

  @override
  String get voice_modelTitle => 'Modelo de voz';

  @override
  String voice_modelNeeded(String size) {
    return 'Necessário para gravar e reproduzir mensagens de voz: $size';
  }

  @override
  String get voice_downloadModel => 'Baixar o modelo de voz';

  @override
  String get voice_deleteModel => 'Excluir o modelo de voz';

  @override
  String get voice_deleteModelTitle => 'Excluir o modelo de voz?';

  @override
  String voice_deleteModelBody(String size) {
    return 'Não será possível gravar nem reproduzir mensagens de voz até que ele seja baixado de novo ($size).';
  }

  @override
  String voice_downloadName(int index, int count) {
    return 'Modelo de voz ($index de $count)';
  }

  @override
  String voice_downloadLicenceName(int index, int count) {
    return 'Licença do modelo de voz ($index de $count)';
  }

  @override
  String voice_licencesLink(String credit) {
    return '$credit · Licenças';
  }

  @override
  String get voice_licencesTitle => 'Licenças do modelo de voz';

  @override
  String get voice_licencesIntro =>
      'As mensagens de voz são codificadas com o Mimi da Kyutai (CC BY 4.0) e limpas de ruído de fundo com o RNNoise da Xiph (BSD-3-Clause). Estes são os avisos e as licenças que os acompanham.';

  @override
  String get voice_licencesMissing =>
      'Os textos das licenças são baixados com o modelo de voz.';

  @override
  String get voice_noiseFilter => 'Filtro de ruído';

  @override
  String get voice_noiseFilterHint =>
      'Remove o ruído de fundo antes de enviar uma mensagem';

  @override
  String get voice_quality => 'Qualidade do som';

  @override
  String get voice_qualityLow => 'Baixa';

  @override
  String get voice_qualityMedium => 'Média';

  @override
  String get voice_qualityHigh => 'Alta';

  @override
  String get voice_qualityDrops =>
      'Uma mensagem mais longa cai para uma qualidade menor para caber';

  @override
  String voice_qualityPerPacket(String seconds) {
    return 'Cerca de $seconds s de fala em cada pacote';
  }

  @override
  String get voice_title => 'Mensagem de voz';

  @override
  String get voice_cantRead => 'Não é possível ler esta mensagem de voz';

  @override
  String get voice_newer =>
      'Esta mensagem de voz requer um MeshTrax mais recente';

  @override
  String get voice_playOnPhone => 'Ouça no seu celular';

  @override
  String get voice_getVoice => 'Ativar mensagens de voz';

  @override
  String voice_getVoiceHint(String size) {
    return 'Para ouvi-la, este celular precisa do modelo de voz: $size.';
  }

  @override
  String get voice_offHint =>
      'As mensagens de voz estão desligadas neste celular.';

  @override
  String get voice_getVoiceTitle => 'Ativar mensagens de voz?';

  @override
  String voice_getVoiceBody(String size) {
    return 'O MeshTrax baixa o modelo de voz, $size, para poder gravar e reproduzir mensagens de voz. Mantenha o MeshTrax aberto até terminar; o progresso também aparece em Configurações do App, Mensagens, Mensagens de voz.';
  }

  @override
  String get voice_play => 'Reproduzir';

  @override
  String get voice_stop => 'Parar';

  @override
  String get voice_preparing => 'Preparando…';

  @override
  String voice_partial(int have, int count) {
    return '$have de $count pacotes';
  }

  @override
  String get voice_noMemory =>
      'Não há memória livre suficiente. Feche outros apps e tente de novo.';

  @override
  String get voice_playFailed => 'Não foi possível reproduzi-la';

  @override
  String voice_incoming(String name, int have, int count) {
    return 'Mensagem de voz de $name: $have de $count';
  }

  @override
  String voice_incomingLost(String name, int have, int count) {
    return 'A mensagem de voz de $name não chegou inteira ($have de $count)';
  }

  @override
  String get voice_playWhatCame => 'Reproduzir o que chegou';

  @override
  String get voice_notConnected =>
      'Conecte um rádio para enviar uma mensagem de voz';

  @override
  String get voice_radioTooOld =>
      'O firmware deste rádio é antigo demais para enviar mensagens de voz. Ele precisa da 1.15 ou mais recente.';

  @override
  String get voice_waitTitle => 'Aguarde para enviar';

  @override
  String voice_waitText(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Espere $minutes minutos',
      one: 'Espere um minuto',
    );
    return '$_temp0: nas frequências do MeshCore, as fotos, os TREX e as mensagens de voz enviados por repetidores dividem o ar.';
  }

  @override
  String get voice_starting => 'Iniciando…';

  @override
  String get voice_recording => 'Gravando';

  @override
  String voice_recorded(String speech, String left) {
    return '$speech · restam cerca de $left';
  }

  @override
  String get voice_recordHint =>
      'As pausas são encurtadas. A gravação para sozinha quando a mensagem fica cheia.';

  @override
  String get voice_finishing => 'Finalizando…';

  @override
  String get voice_full => 'A mensagem está cheia';

  @override
  String voice_droppedTo(String quality) {
    return 'Qualidade: $quality, para caber';
  }

  @override
  String voice_ready(String length, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: '$packets pacotes',
      one: '1 pacote',
    );
    return '$length em $_temp0 + pacote de reparo';
  }

  @override
  String voice_waitAfter(int minutes) {
    return 'Depois, fotos, TREX e mensagens de voz por repetidores esperam $minutes min';
  }

  @override
  String voice_openChannel(String channel) {
    return '$channel é aberto: qualquer pessoa que entrar nele pode ouvir isto.';
  }

  @override
  String get voice_send => 'Enviar';

  @override
  String get voice_listen => 'Ouvir';

  @override
  String get voice_again => 'Gravar de novo';

  @override
  String get voice_nothingHeard => 'Nenhuma fala foi ouvida';

  @override
  String get voice_noMicrophone =>
      'O MeshTrax não tem permissão para usar o microfone. Permita nas configurações do celular.';

  @override
  String get voice_failed => 'A gravação parou';

  @override
  String get repair_settingsTitle => 'Ajudar outros a receber o resto';

  @override
  String get repair_settingsHint =>
      'Quando falta a alguém parte de uma foto, mensagem de voz ou TREX que você recebeu, seu celular pode enviá-la. O celular mais próximo dessa pessoa envia primeiro.';

  @override
  String get repair_offerTitle => 'Ajudar outros a receber o resto?';

  @override
  String repair_offerBody(String channel) {
    return 'Fotos, mensagens de voz e TREX viajam pela rede mesh em pequenos pedaços. Às vezes um pedaço se perde, e quem está sem ele toca em Pedir o resto.\n\nAlguém em $channel acabou de pedir, e seu celular tem os pedaços que faltam.\n\nLigue isto e seu celular poderá enviar esses pedaços para essa pessoa. O celular mais próximo dela envia primeiro, então normalmente só um envia.\n\nDe vez em quando isso usa um pouco do tempo do seu rádio. Você pode mudar isso a qualquer momento em Configurações.';
  }

  @override
  String get repair_notNow => 'Agora não';

  @override
  String get repair_turnOn => 'Ligar';

  @override
  String keyClash_strip(int count) {
    return '$count contatos no rádio compartilham o início da chave';
  }

  @override
  String get keyClash_title => 'Conflito de chaves no rádio';

  @override
  String get keyClash_risk =>
      'DMs padrão podem ir para o contato errado ou aparecer na conversa errada';

  @override
  String keyClash_messaged(String when) {
    return 'Último envio: $when';
  }

  @override
  String get keyClash_neverMessaged => 'Nenhuma mensagem enviada';

  @override
  String get keyClash_removeOthers => 'Remover os outros do rádio';

  @override
  String keyClash_removeConfirm(String names) {
    return 'Remover $names do rádio? Suas conversas com eles também são excluídas.';
  }

  @override
  String keyClash_with(String names) {
    return 'Conflito de chave com $names';
  }

  @override
  String get gif_cantLoad =>
      'Não foi possível carregar o GIF\nToque para tentar de novo';

  @override
  String get gif_tapToLoad => 'Toque para carregar o GIF';

  @override
  String get contacts_clockCorrected =>
      'O relógio do remetente está errado — mostrando a hora de recebimento';

  @override
  String get appSettings_privacy => 'Privacidade';

  @override
  String get appSettings_termsOfUse => 'Termos de uso';

  @override
  String get appSettings_noBlocked =>
      'Nenhum usuário bloqueado. Toque e segure uma mensagem para bloquear ou denunciar o remetente.';

  @override
  String get appSettings_blockedContact => 'Contato bloqueado';

  @override
  String get appSettings_blockedChannelSender => 'Remetente de canal bloqueado';

  @override
  String get appSettings_unblock => 'Desbloquear';

  @override
  String get appSettings_connection => 'Conexão';

  @override
  String get appSettings_autoConnect => 'Conectar automaticamente ao iniciar';

  @override
  String get appSettings_autoConnectSubtitle =>
      'Conecta automaticamente ao último dispositivo Bluetooth quando o app abre. Desconecte pelo menu para escolher outro dispositivo.';

  @override
  String get appSettings_autoFavorite => 'Marcar como favorito ao conversar';

  @override
  String get appSettings_autoFavoriteSubtitle =>
      'Marca automaticamente um contato como favorito ao iniciar uma conversa. O rádio pode substituir um contato que não é favorito, por isso é recomendado manter isso ativado.';

  @override
  String get appSettings_autoFavoriteOn => 'Favorito automático ativado';

  @override
  String get appSettings_autoFavoriteOff => 'Favorito automático desativado';

  @override
  String get appSettings_inlineGifs => 'GIFs no chat';

  @override
  String get appSettings_inlineGifsSubtitle =>
      'Mostra links do Giphy como GIFs animados no chat';

  @override
  String get appSettings_gifsAsLinks => 'Enviar GIFs como links';

  @override
  String get appSettings_gifsAsLinksSubtitle =>
      'Envia um link https do Giphy em vez de um código g:. Quem usa apps que não leem códigos g: pode tocar no link para ver o GIF.';

  @override
  String get signal_wait => 'Aguarde';

  @override
  String notification_reacted(String emoji) {
    return 'Reagiu com $emoji';
  }

  @override
  String get notification_sentGif => 'Enviou um GIF';

  @override
  String get notification_sentDrawing => 'Enviou um desenho';

  @override
  String get background_title => 'MeshTrax em execução';

  @override
  String get background_text => 'Mantendo o rádio conectado';

  @override
  String get background_channelName => 'MeshTrax em segundo plano';

  @override
  String get background_channelDescription =>
      'Mantém o MeshTrax funcionando em segundo plano.';

  @override
  String get discoveredContacts_deleteSubtitle =>
      'Remove os contatos descobertos deste dispositivo.';

  @override
  String get discoveredContacts_includeRepeaters => 'Incluir repetidores';

  @override
  String discoveredContacts_olderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Com mais de $days dias',
      one: 'Com mais de 1 dia',
    );
    return '$_temp0';
  }

  @override
  String discoveredContacts_deletedOlderThan(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Contatos descobertos com mais de $days dias excluídos.',
      one: 'Contatos descobertos com mais de 1 dia excluídos.',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_all => 'Todos os contatos descobertos';

  @override
  String get discoveredContacts_deletedAll =>
      'Todos os contatos descobertos foram excluídos.';

  @override
  String repeater_settingsFailedCount(int failed, int total, String first) {
    String _temp0 = intl.Intl.pluralLogic(
      failed,
      locale: localeName,
      other: '$failed de $total falharam: $first',
      one: '1 de $total falhou: $first',
    );
    return '$_temp0';
  }

  @override
  String chat_retryingCount(int attempt, int max) {
    return 'Tentando de novo ($attempt/$max)';
  }

  @override
  String chat_via(String path) {
    return 'via $path';
  }

  @override
  String chat_unknownAuthor(String id) {
    return 'Desconhecido [$id]';
  }

  @override
  String get map_publicKeyPrefixHint => 'ex.: ab12';

  @override
  String get common_unknown => 'Desconhecido';

  @override
  String get backup_abortedNotConnected =>
      'Cópia de segurança interrompida: o rádio não está conectado';

  @override
  String backup_abortedTimeout(String step) {
    return 'Cópia de segurança interrompida: $step não terminou a tempo';
  }

  @override
  String get backup_stepChannelSync => 'a sincronização de canais';

  @override
  String get backup_stepContactSync => 'a sincronização de contatos';

  @override
  String get backup_stepFullContactSync =>
      'a sincronização completa de contatos';

  @override
  String get restore_identityNotAccepted =>
      'A chave de identidade do rádio não foi aceita';

  @override
  String restore_notAccepted(String what) {
    return 'Não aceito: $what';
  }

  @override
  String restore_commandNotAccepted(String command) {
    return 'O comando \"$command\" não foi aceito';
  }

  @override
  String restore_commandNoReply(String command) {
    return 'O comando \"$command\" não recebeu resposta';
  }

  @override
  String restore_channelNotAccepted(String name) {
    return 'O canal \"$name\" não foi aceito';
  }

  @override
  String restore_channelSlotNotAccepted(int slot) {
    return 'A posição de canal $slot não foi aceita';
  }

  @override
  String restore_channelSlotNotCleared(int slot) {
    return 'A posição de canal $slot não foi limpa';
  }

  @override
  String restore_contactNotAccepted(String name) {
    return 'O contato \"$name\" não foi aceito';
  }

  @override
  String get restore_identityNotConfirmed =>
      'O rádio não confirmou a tempo a identidade restaurada';

  @override
  String get restore_contactsStillSyncing =>
      'A lista de contatos ainda estava sincronizando quando a restauração terminou';

  @override
  String channelHealth_noName(int slot) {
    return 'A posição $slot tem chave, mas não tem nome.';
  }

  @override
  String channelHealth_duplicate(String slots, String name) {
    return 'Canal duplicado: as posições $slots compartilham a mesma chave ($name). Exclua a posição a mais.';
  }

  @override
  String channelHealth_sharedHash(String names) {
    return 'Os canais $names compartilham o mesmo hash no ar — a entrega ainda funciona, mas a decodificação fica mais lenta e o tráfego parece idêntico para quem escuta.';
  }

  @override
  String get restore_whyNotInBackup => 'não está na cópia de segurança';

  @override
  String get restore_whyUnsupported =>
      'não suportado pelo firmware deste rádio';

  @override
  String get restore_whyOnOffOnly =>
      'este rádio só pode ligá-lo ou desligá-lo, e a cópia de segurança permite alguns tipos, mas não outros';

  @override
  String get restore_whyNoWifi => 'este rádio não tem Wi‑Fi';

  @override
  String restore_settingNote(String what, String why) {
    return '$what ($why)';
  }

  @override
  String get restore_repeatTurnedOff =>
      'A repetição do cliente foi desligada: a frequência salva não permite repetir';

  @override
  String get restore_wifiPasswordNote =>
      'Senha do Wi‑Fi (as cópias de segurança nunca a guardam: digite-a nas configurações de Wi‑Fi e reinicie o rádio)';

  @override
  String get restore_labelRadioSettings => 'Configurações de rádio';

  @override
  String get restore_labelTxPower => 'Potência de transmissão';

  @override
  String get restore_labelPathHashSize => 'Tamanho do hash de caminho';

  @override
  String get restore_labelTelemetryAdvert =>
      'Configurações de telemetria e anúncios';

  @override
  String get restore_labelAutoAddSettings =>
      'Configurações de adição automática de contatos';

  @override
  String get restore_labelFloodScope => 'Região de inundação padrão';

  @override
  String get restore_labelTuning => 'Configurações de ajuste';

  @override
  String restore_labelSetting(String key) {
    return 'Configuração $key';
  }

  @override
  String get restore_labelClientRepeat => 'Repetição do cliente';

  @override
  String get restore_labelTelemetrySharing => 'Compartilhamento de telemetria';

  @override
  String get restore_labelAutoAdd => 'Adição automática de contatos';

  @override
  String get restore_labelAutoAddHops =>
      'Limite de saltos da adição automática';

  @override
  String restore_labelRadioSettingsNamed(String names) {
    return 'Configurações de rádio $names';
  }

  @override
  String get restore_labelCliSettings => 'Configurações de linha de comando';

  @override
  String get restore_labelWifi => 'Wi‑Fi';

  @override
  String get backup_notSavedTelemetry => 'compartilhamento de telemetria';

  @override
  String get backup_notSavedAdvertLocation => 'localização nos anúncios';

  @override
  String get backup_notSavedMultiAcks => 'confirmações múltiplas';

  @override
  String get backup_notSavedAutoAdd => 'adição automática de contatos';

  @override
  String get backup_notSavedAutoAddHops =>
      'limite de saltos da adição automática';

  @override
  String get backup_notSavedClientRepeat => 'repetição do cliente';

  @override
  String get backup_notSavedPathHash => 'tamanho do hash de caminho';

  @override
  String get backup_notSavedFloodScope => 'região de inundação padrão';

  @override
  String get backup_notSavedTuning => 'ajuste';

  @override
  String get backup_notSavedCli => 'configurações de linha de comando';

  @override
  String get settings_infoFirmwareVersion => 'Versão do firmware';

  @override
  String get settings_infoProtocolVersion => 'Versão do protocolo';

  @override
  String get settings_infoTransportType => 'Tipo de conexão';

  @override
  String get settings_infoCurrentTxPower => 'Potência de transmissão atual';

  @override
  String get settings_infoMaxTxPower => 'Potência de transmissão máxima';

  @override
  String get settings_infoFrequency => 'Frequência';

  @override
  String get settings_infoSpreadingFactor => 'Fator de espalhamento (SF)';

  @override
  String get settings_infoCodingRate => 'Taxa de codificação (CR)';

  @override
  String get settings_pathHashSize => 'Tamanho do hash de caminho';

  @override
  String get settings_pathHashSizeSubtitle =>
      'Configure o tamanho do hash de caminho (1-2 bytes)';

  @override
  String get settings_forgetRoutes => 'Esquecer todas as rotas';

  @override
  String get settings_forgetRoutesSubtitle =>
      'Reaprende cada rota com o tamanho de hash atual. A próxima mensagem para cada contato é enviada uma vez por inundação.';

  @override
  String get settings_purgeContacts => 'Limpar contatos';

  @override
  String get settings_purgeContactsSubtitle =>
      'Remover do dispositivo os contatos que não são favoritos';

  @override
  String get settings_backUp => 'Fazer cópia de segurança deste rádio';

  @override
  String get settings_backUpSubtitle =>
      'Salvar em um arquivo a identidade, as configurações, os canais e os contatos do rádio e as configurações do app';

  @override
  String get settings_restore => 'Restaurar este rádio';

  @override
  String get settings_restoreSubtitle =>
      'Configurar o rádio a partir de um arquivo de cópia de segurança';

  @override
  String get settings_noLearnedRoutes => 'O rádio não tem rotas aprendidas.';

  @override
  String settings_forgetRoutesConfirm(int routes, int bytes) {
    String _temp0 = intl.Intl.pluralLogic(
      routes,
      locale: localeName,
      other: 'O rádio guarda $routes rotas aprendidas',
      one: 'O rádio guarda 1 rota aprendida',
    );
    String _temp1 = intl.Intl.pluralLogic(
      bytes,
      locale: localeName,
      other: '$bytes bytes',
      one: '1 byte',
    );
    return '$_temp0, cada uma com o tamanho de hash com que foi aprendida. Esquecê-las faz a próxima mensagem para cada contato ser enviada uma vez por inundação e reaprender a rota com $_temp1.';
  }

  @override
  String get settings_forget => 'Esquecer';

  @override
  String get settings_forgettingRoutes => 'Esquecendo rotas…';

  @override
  String settings_forgotRoutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotas esquecidas.',
      one: '1 rota esquecida.',
    );
    return '$_temp0';
  }

  @override
  String get settings_pathHashSizeHelp =>
      'Escolha o número de bytes por salto. Hashes maiores reduzem colisões, mas diminuem o número máximo de saltos (1 byte ≈ 64 saltos, 2 bytes ≈ 32 saltos).';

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
      'Tamanho do hash de caminho atualizado.';

  @override
  String get settings_purgeContactsConfirm =>
      'Isso removerá contatos da memória do dispositivo. Não é possível desfazer, a menos que você tenha uma cópia de segurança.';

  @override
  String get settings_purgeIncludeFavorites => 'Incluir favoritos';

  @override
  String get settings_purgeIncludeFavoritesSubtitle =>
      'Se marcado, até os contatos com estrela serão removidos.';

  @override
  String get settings_purge => 'Limpar';

  @override
  String get settings_backUpConfirmTitle =>
      'Fazer cópia de segurança deste rádio?';

  @override
  String get settings_backUpConfirm =>
      'A cópia de segurança salva a identidade, o nome, as configurações de rádio, os canais e os contatos do rádio, além das configurações deste app.\n\nO arquivo contém a chave privada do rádio, as chaves dos canais e as senhas salvas dos repetidores. Qualquer pessoa com o arquivo pode ler suas mensagens e enviar como este rádio, então guarde-o em um lugar seguro.\n\nSó são salvas as configurações que o firmware deste rádio informa. As que existem apenas na própria tela do rádio (como o bipe) não são incluídas.';

  @override
  String get settings_backUpAction => 'Fazer cópia';

  @override
  String get settings_backupReadingSettings =>
      'Lendo as configurações do rádio...';

  @override
  String get settings_backingUp => 'Fazendo cópia de segurança';

  @override
  String settings_backupReadingContact(int done, int total) {
    return 'Lendo contato $done de $total...';
  }

  @override
  String settings_backupFailed(String error) {
    return 'Falha na cópia de segurança: $error';
  }

  @override
  String settings_backupSavedTo(String path) {
    return 'Cópia de segurança salva em: $path';
  }

  @override
  String get settings_backupUnknownFirmware => 'versão desconhecida';

  @override
  String get settings_backupSavedNoKey =>
      'Cópia de segurança salva sem a chave de identidade';

  @override
  String get settings_backupSaved => 'Cópia de segurança salva';

  @override
  String get settings_backupNoKeyExplained =>
      'O firmware deste rádio não permite exportar a chave de identidade. Restaurar esta cópia configura um rádio com uma nova identidade, e seus contatos precisarão ouvi-lo antes de poder enviar mensagens a ele.';

  @override
  String settings_backupNotSaved(String firmware, String settings) {
    return 'O firmware deste rádio ($firmware) não informa estas configurações, então elas não foram salvas: $settings. Restaurar esta cópia as deixa como estão no rádio.';
  }

  @override
  String get settings_backupParseFailed =>
      'Não foi possível ler os dados da cópia de segurança. Verifique se é um arquivo de cópia de segurança válido do MeshTrax.';

  @override
  String settings_restoringContacts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Restaurando $count contatos...',
      one: 'Restaurando 1 contato...',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRestored => 'Contatos restaurados com sucesso.';

  @override
  String get settings_restoreConfirmTitle => 'Restaurar este rádio?';

  @override
  String settings_restoreBackupOf(String name, int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contatos',
      one: '1 contato',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canais',
      one: '1 canal',
    );
    return 'Cópia de segurança de \"$name\", com $_temp0 e $_temp1.';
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
      other: '$contacts contatos',
      one: '1 contato',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canais',
      one: '1 canal',
    );
    return 'Cópia de segurança de \"$name\", feita em $made, com $_temp0 e $_temp1.';
  }

  @override
  String get settings_restoreReplaces =>
      'Isso substitui tudo no rádio conectado: identidade, nome, configurações de rádio, canais e contatos. Não é possível desfazer.';

  @override
  String get settings_restoreReplacesOrApp =>
      'Isso substitui tudo no rádio conectado: identidade, nome, configurações de rádio, canais e contatos. Você também pode substituir as configurações deste app pelas da cópia. Não é possível desfazer.';

  @override
  String get settings_restoreNoIdentity =>
      'Esta cópia não tem chave de identidade, então o rádio mantém a identidade atual.';

  @override
  String settings_restoreNewerFirmware(String backup, String radio) {
    return 'A cópia veio de um rádio com firmware mais novo ($backup) que este ($radio). As configurações que este rádio não tem ficam como estão.';
  }

  @override
  String get settings_restoreRadioOnly => 'Só o rádio';

  @override
  String get settings_restoreRadioAndApp => 'Rádio + configurações do app';

  @override
  String get settings_restoreAction => 'Restaurar';

  @override
  String get settings_restoreStarting => 'Iniciando...';

  @override
  String get settings_restoring => 'Restaurando';

  @override
  String get settings_restoreStepIdentity => 'Restaurando a identidade...';

  @override
  String settings_restoreStepSettings(int done, int total) {
    return 'Gravando configurações ($done de $total)...';
  }

  @override
  String settings_restoreStepChannels(int done, int total) {
    return 'Gravando canais ($done de $total)...';
  }

  @override
  String settings_restoreStepRemoveContacts(int done, int total) {
    return 'Removendo contatos que não estão na cópia ($done de $total)...';
  }

  @override
  String settings_restoreStepContacts(int done, int total) {
    return 'Gravando contatos ($done de $total)...';
  }

  @override
  String get settings_restoreStepResync => 'Lendo o rádio novamente...';

  @override
  String settings_restoreFailed(String error) {
    return 'Falha na restauração: $error';
  }

  @override
  String settings_restoreSummaryCounts(int contacts, int channels) {
    String _temp0 = intl.Intl.pluralLogic(
      contacts,
      locale: localeName,
      other: '$contacts contatos',
      one: '1 contato',
    );
    String _temp1 = intl.Intl.pluralLogic(
      channels,
      locale: localeName,
      other: '$channels canais',
      one: '1 canal',
    );
    return '$_temp0 e $_temp1 restaurados.';
  }

  @override
  String get settings_restoreIdentityRestored =>
      'O rádio agora usa a identidade da cópia. Se o rádio original ainda estiver configurado, mantenha só um deles ligado.';

  @override
  String get settings_restoreIdentityUnsupported =>
      'O firmware deste rádio não permite importar uma chave de identidade, então ele mantém a própria.';

  @override
  String get settings_restoreIdentityMissing =>
      'A cópia não tem chave de identidade, então o rádio mantém a própria.';

  @override
  String settings_restoreContactsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count contatos que não estavam na cópia foram removidos do rádio.',
      one: '1 contato que não estava na cópia foi removido do rádio.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreChannelsDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count canais não couberam neste rádio e foram ignorados.',
      one: '1 canal não coube neste rádio e foi ignorado.',
    );
    return '$_temp0';
  }

  @override
  String settings_restoreProblems(String list) {
    return 'Problemas:\n$list';
  }

  @override
  String settings_restoreLeftUnchanged(String list) {
    return 'Sem alteração:\n$list';
  }

  @override
  String get settings_restoreRestartApp =>
      'Reinicie o app para aplicar todas as configurações restauradas.';

  @override
  String get settings_restoreFinishedWithProblems =>
      'Restauração concluída com problemas';

  @override
  String get settings_restoreComplete => 'Restauração concluída';

  @override
  String get settings_restoreRestartRadio => 'Reiniciar o rádio';

  @override
  String get settings_restoreDone => 'Concluído';

  @override
  String get nearby_listening => 'Ouvindo...';

  @override
  String get nearby_repeater => 'Repetidor';

  @override
  String get nearby_up => '↑ Subida';

  @override
  String get nearby_down => '↓ Descida';

  @override
  String get nearby_waiting => 'Aguardando respostas...';

  @override
  String get nearby_noneHeard => 'Nenhum repetidor ouvido ainda.';

  @override
  String get nearby_asking => 'Perguntando aos repetidores que ouvem você...';

  @override
  String nearby_answeredSoFar(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetidores responderam até agora...',
      one: '1 repetidor respondeu até agora...',
    );
    return '$_temp0';
  }

  @override
  String get nearby_tapDiscover =>
      'Toque em Discover para perguntar quais repetidores ouvem você agora.';

  @override
  String nearby_noAnswer(String ago) {
    return 'Nenhum repetidor respondeu (há $ago). Os repetidores respondem no máximo 4 vezes a cada 2 minutos, então tente de novo daqui a pouco.';
  }

  @override
  String nearby_answeredAgo(int count, String ago) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repetidores responderam (há $ago)',
      one: '1 repetidor respondeu (há $ago)',
    );
    return '$_temp0';
  }

  @override
  String nearby_rowAnswered(String ago) {
    return 'respondeu há $ago';
  }

  @override
  String nearby_rowHeard(String ago) {
    return 'ouvido há $ago';
  }

  @override
  String nearby_shareCode(int count, String code) {
    return '$count compartilham $code';
  }

  @override
  String nearby_nearest(String distance) {
    return 'o mais próximo a $distance';
  }

  @override
  String get nearby_noPosition => 'sem posição';

  @override
  String get nearby_notInContacts => 'Não está nos contatos';

  @override
  String nearby_ambiguous(int count) {
    return '$count contatos compartilham este código — não dá para saber qual';
  }

  @override
  String get nearby_codeOnly =>
      'Só o código é conhecido — use Discover para entrar';

  @override
  String contacts_autoAdded(String name) {
    return '$name foi adicionado automaticamente aos contatos.';
  }

  @override
  String contacts_couldNotSave(String name) {
    return 'Não foi possível salvar $name nos contatos.';
  }

  @override
  String get qr_cameraNotSupported =>
      'Câmera não suportada.\nUse o botão da galeria.';

  @override
  String get qr_cameraPermissionDenied =>
      'Permissão da câmera negada.\nAtive o acesso à câmera nas configurações.';

  @override
  String get qr_cameraUnsupportedDevice =>
      'Câmera não suportada neste dispositivo.';

  @override
  String qr_cameraFailed(String details) {
    return 'Não foi possível iniciar a câmera.\n$details';
  }

  @override
  String get map_failedToLoad => 'Não foi possível carregar o mapa.';

  @override
  String get offlineMaps_startFailed => 'Não foi possível iniciar o download';

  @override
  String get offlineMaps_restartFailed => 'Não foi possível retomar o download';

  @override
  String get offlineMaps_installFailed => 'Não foi possível instalar o mapa';

  @override
  String get offlineMaps_copyDriveRemoved => 'A unidade foi removida';

  @override
  String get terms_title => 'Diretrizes da comunidade';

  @override
  String get terms_body =>
      'O MeshTrax permite trocar mensagens por uma rede mesh LoRa descentralizada. Ao continuar, você concorda com nossos Termos de Uso:\n\n• Nada de conteúdo censurável, ofensivo, de assédio ou ilegal.\n• Há tolerância zero com esse tipo de conteúdo e comportamento.\n• Você pode denunciar conteúdo e bloquear usuários a partir de qualquer mensagem.\n\nO conteúdo passa de um dispositivo para outro; o desenvolvedor não o hospeda nem o controla, mas age sobre as denúncias. Os Termos completos estão em Configurações → Privacidade.';

  @override
  String get terms_decline => 'Recusar';

  @override
  String get terms_agree => 'Concordo';

  @override
  String get report_noEmailApp =>
      'Nenhum app de e-mail disponível para enviar a denúncia.';

  @override
  String get offlineMaps_fileMissing => 'O arquivo baixado não foi encontrado';

  @override
  String get offlineMaps_checkFailed => 'O arquivo não passou na verificação';

  @override
  String get offlineMaps_notOnDrive => 'O arquivo não está na unidade';

  @override
  String get offlineMaps_copyFailed => 'Não foi possível copiar da unidade';

  @override
  String get offlineMaps_couldNotCheck =>
      'Não foi possível verificar o arquivo baixado';

  @override
  String get offlineMaps_noConnection => 'Sem conexão com o servidor';

  @override
  String get offlineMaps_storageOrNetworkError =>
      'Erro de armazenamento ou de rede';

  @override
  String get offlineMaps_badAddress => 'Endereço de download inválido';

  @override
  String get offlineMaps_resumeFailed =>
      'Não foi possível continuar o download de onde ele parou';

  @override
  String get offlineMaps_unknownError => 'Erro desconhecido';

  @override
  String get offlineMaps_fileInstallFailed =>
      'Não foi possível instalar o arquivo baixado';

  @override
  String get healthRule_radioNameTitle => 'O rádio ainda tem o nome padrão';

  @override
  String get healthRule_radioNameWhy =>
      'Seu rádio ainda usa o nome padrão, uma sequência de letras e números, então ninguém sabe quem você é.';

  @override
  String get healthRule_radioFrequencyTitle =>
      'O rádio não está em uma predefinição regional';

  @override
  String get healthRule_radioFrequencyWhy =>
      'As configurações do rádio não correspondem a nenhuma predefinição regional do app. Se a sua rede local usa uma predefinição, talvez você não a ouça ou não seja ouvido.';

  @override
  String get healthRule_radioFactorySettingsTitle =>
      'O rádio ainda está na frequência de fábrica';

  @override
  String get healthRule_radioFactorySettingsWhy =>
      'Fora da UE, do Reino Unido e da Suíça, escolha a predefinição da sua região para ouvir a sua rede local e ser ouvido por ela. Se isto já corresponde à sua rede local, toque em “Não mostrar novamente”.';

  @override
  String get healthRule_radioPositionTitle => 'O rádio não tem posição';

  @override
  String get healthRule_radioGpsTitle => 'O GPS está desligado';

  @override
  String get healthRule_radioGpsFix => 'Ligar o GPS.';

  @override
  String get healthRule_radioAutoAddUsersTitle =>
      'Adicionar usuários automaticamente está desligado';

  @override
  String get healthRule_radioAutoAddUsersWhy =>
      'As pessoas que você ouve não são salvas no rádio, e ele só consegue ler mensagens diretas de contatos salvos. Alguém novo não consegue falar com você até você adicioná-lo.';

  @override
  String get healthRule_radioAutoAddUsersFix =>
      'Ligar a adição automática de usuários.';

  @override
  String get healthRule_radioAutoAddRepeatersTitle =>
      'Adicionar repetidores automaticamente está ligado';

  @override
  String get healthRule_radioAutoAddRepeatersWhy =>
      'Cada repetidor que você ouve ocupa um lugar na lista de contatos limitada do rádio, deixando menos espaço para pessoas. O app continua listando os que ouve, então você pode adicionar um quando precisar.';

  @override
  String get healthRule_radioAutoAddRepeatersFix =>
      'Desligar a adição automática de repetidores.';

  @override
  String get healthRule_radioAutoAddRoomsTitle =>
      'Adicionar servidores de sala automaticamente está ligado';

  @override
  String get healthRule_radioAutoAddRoomsWhy =>
      'Cada servidor de sala que você ouve ocupa um lugar na lista de contatos limitada do rádio, deixando menos espaço para pessoas. O app continua listando os que ouve, então você pode adicionar os que usa.';

  @override
  String get healthRule_radioAutoAddRoomsFix =>
      'Desligar a adição automática de servidores de sala.';

  @override
  String get healthRule_radioAutoAddSensorsTitle =>
      'Adicionar sensores automaticamente está ligado';

  @override
  String get healthRule_radioAutoAddSensorsWhy =>
      'Cada sensor que você ouve ocupa um lugar na lista de contatos limitada do rádio, deixando menos espaço para pessoas. O app continua listando os que ouve, então você pode adicionar os que usa.';

  @override
  String get healthRule_radioAutoAddSensorsFix =>
      'Desligar a adição automática de sensores.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestTitle =>
      'Sobrescrever o contato mais antigo está desligado';

  @override
  String get healthRule_radioAutoAddOverwriteOldestWhy =>
      'Quando a lista de contatos está cheia, novos contatos não são salvos. Esta configuração abre espaço substituindo o contato mais antigo que não é favorito. Um contato substituído sai das suas conversas depois que as mensagens dele são lidas, e elas são mantidas. Responder o adiciona de volta.';

  @override
  String get healthRule_radioAutoAddOverwriteOldestFix =>
      'Ligar sobrescrever o contato mais antigo.';

  @override
  String get healthRule_radioClientRepeatTitle =>
      'Este rádio está repetindo o tráfego de outras pessoas';

  @override
  String get healthRule_radioClientRepeatWhy =>
      'A repetição de cliente está ligada. Um rádio ligado a um celular que repete adiciona ruído à rede e gasta a bateria mais rápido.';

  @override
  String get healthRule_radioPathHashWidthTitle =>
      'O rádio usa códigos de repetidor de 1 byte';

  @override
  String get healthRule_radioPathHashWidthWhy =>
      'O Pathfinder não consegue aprender com códigos de 1 byte porque muitos repetidores compartilham o mesmo, então ele não vai funcionar direito. Mude para códigos de 2 bytes. Repetidores com firmware anterior ao 1.14 não os encaminham.';

  @override
  String get healthRule_radioPathHashWidthFix =>
      'Mudar este rádio para códigos de repetidor de 2 bytes.';

  @override
  String healthRule_radioFirmwareTitle(String version) {
    return 'O firmware do rádio é anterior ao $version';
  }

  @override
  String get healthRule_radioFirmwareWhy =>
      'Um firmware mais novo corrige erros e traz recursos que este app pode usar. Para atualizar, é preciso um computador com Chrome ou Edge.';

  @override
  String get healthRule_firmwareFlasher => 'Abrir o atualizador de firmware';

  @override
  String get healthRule_radioTraxFirmwareTitle =>
      'Este rádio não consegue retransmitir, então o modo TRAX não vai funcionar';

  @override
  String get healthRule_radioTraxFirmwareWhy =>
      'O modo TRAX precisa que o rádio retransmita para o grupo, o que exige firmware 1.13 ou mais novo. Em campo não há internet para atualizar, então atualize antes da viagem.';

  @override
  String get healthRule_radioClockTitle =>
      'O relógio do rádio está muito errado';

  @override
  String get healthRule_radioClockWhy =>
      'O rádio coloca a própria hora nos seus anúncios e na última vez que ouviu cada contato. Quando o relógio está muito errado, outros rádios podem mostrar a hora errada para você e podem ignorar seus anúncios.';

  @override
  String get healthRule_radioClockFix =>
      'Acertar o relógio do rádio por este dispositivo.';

  @override
  String get healthRule_radioClockAhead =>
      'O relógio do rádio está adiantado em relação a este dispositivo. O firmware não atrasa um relógio, então o app não consegue corrigir isso.';

  @override
  String get healthRule_radioContactsFullTitle =>
      'A tabela de contatos está quase cheia';

  @override
  String get healthRule_radioContactsFullWhy =>
      'Quando a lista de contatos do rádio está cheia, ele não consegue adicionar ninguém novo, a menos que sobrescreva o contato mais antigo que não é favorito.';

  @override
  String get healthRule_radioStorageFullTitle =>
      'O armazenamento do rádio está quase cheio';

  @override
  String get healthRule_radioStorageFullWhy =>
      'O rádio guarda contatos e configurações em uma pequena memória flash. Quando ela enche, salvar pode falhar.';

  @override
  String get healthRule_radioBatteryLowTitle => 'A bateria do rádio está fraca';

  @override
  String get healthRule_radioChannelsTitle =>
      'As posições de canal precisam de atenção';

  @override
  String get healthRule_radioChannelsWhy =>
      'Duas posições compartilham uma chave, uma posição com chave não tem nome, ou dois canais parecem iguais no ar. Os detalhes estão abaixo.';

  @override
  String get healthRule_radioSecondAppTitle =>
      'Outro app parece estar usando este rádio';

  @override
  String get healthRule_radioSecondAppWhy =>
      'Mensagens e configurações podem se misturar. Feche o outro app. Este aviso fica até você reconectar.';

  @override
  String get healthRule_regionsNoPlainNearbyTitle =>
      'Repetidores próximos só repetem mensagens com uma região';

  @override
  String get healthRule_regionsNoPlainNearbyWhy =>
      'Os repetidores que responderam recentemente ao seu Discover não repassam mensagens sem região, como Public. Coloque seus canais em uma região que eles levem: Configurações → Regiões mostra quais.';

  @override
  String get healthRule_regionsChannelNotCarriedTitle =>
      'A região de um canal não é levada por perto';

  @override
  String get healthRule_regionsChannelNotCarriedWhy =>
      'Nenhum repetidor que respondeu recentemente ao seu Discover leva estas regiões, então as mensagens destes canais não vão além dos rádios ao alcance.';

  @override
  String get healthRule_appMapWifiOnlyTitle =>
      'Downloads permitidos nos dados móveis';

  @override
  String get healthRule_appMapWifiOnlyFix => 'Baixar só no Wi-Fi.';

  @override
  String get healthRule_appMapThemeTitle => 'Tema do mapa';

  @override
  String get healthRule_appMapThemeFix => 'Usar o tema claro do mapa.';

  @override
  String get healthRule_appNotificationsOffTitle =>
      'As notificações estão desligadas';

  @override
  String get healthRule_appNotificationsOffWhy =>
      'Você não vai saber de novas mensagens a menos que o app esteja aberto.';

  @override
  String get healthRule_appNotificationsOffFix => 'Ligar as notificações.';

  @override
  String get healthRule_appNotificationsBlockedTitle =>
      'Este dispositivo está bloqueando notificações';

  @override
  String get healthRule_appNotificationsBlockedWhy =>
      'As notificações estão ligadas no MeshTrax, mas este dispositivo não permite todas, então algumas ou todas não vão aparecer.';

  @override
  String get healthRule_appSosDndTitle =>
      'Os alertas de SOS não passam pelo Não perturbe';

  @override
  String get healthRule_appSosDndWhy =>
      'Se alguém do seu grupo enviar um SOS à noite enquanto este celular estiver no Não perturbe, o celular o deixa em silêncio, ou nem o mostra, então ele não vai acordar você. Permita que os alertas de SOS ignorem o Não perturbe.';

  @override
  String get healthRule_appSosAlarmVolumeTitle =>
      'O volume do alarme está desligado ou baixo';

  @override
  String get healthRule_appSosAlarmVolumeWhy =>
      'Um alerta de SOS toca no volume de alarme deste celular, o mesmo do despertador, e não no volume do toque ou da mídia. Se ele estiver desligado ou baixo, um SOS à noite pode não acordar você.';

  @override
  String get healthRule_appNotifyDmTitle =>
      'As notificações de mensagens diretas estão desligadas';

  @override
  String get healthRule_appNotifyDmWhy =>
      'Você não vai saber que alguém lhe enviou uma mensagem direta a menos que o app esteja aberto.';

  @override
  String get healthRule_appNotifyDmFix =>
      'Ligar as notificações de mensagens diretas.';

  @override
  String get healthRule_appNotifyChannelTitle =>
      'As notificações de mensagens de canal estão desligadas';

  @override
  String get healthRule_appNotifyChannelWhy =>
      'Você não vai saber de novas mensagens nos seus canais a menos que o app esteja aberto. Se um canal estiver movimentado demais, silencie esse canal.';

  @override
  String get healthRule_appNotifyChannelFix =>
      'Ligar as notificações de mensagens de canal.';

  @override
  String get healthRule_appNotifyMentionTitle =>
      'As notificações de menções estão desligadas';

  @override
  String get healthRule_appNotifyMentionWhy =>
      'Você não vai saber quando alguém mencionar ou responder você. Com elas ligadas, você fica sabendo até nos canais que silenciou.';

  @override
  String get healthRule_appNotifyMentionFix =>
      'Ligar as notificações de menções.';

  @override
  String get healthRule_appNotifyAdvertTitle =>
      'As notificações de anúncios estão ligadas';

  @override
  String get healthRule_appNotifyAdvertWhy =>
      'Você recebe uma notificação cada vez que um novo rádio ou repetidor é ouvido, e isso se acumula rápido numa rede movimentada.';

  @override
  String get healthRule_appNotifyAdvertFix =>
      'Desligar as notificações de anúncios.';

  @override
  String get healthRule_appNotifyPublicChannelTitle =>
      'O canal Public envia notificações para você';

  @override
  String get healthRule_appNotifyPublicChannelWhy =>
      'Todos na rede podem postar no Public, então ele pode notificar você com frequência. Silencie-o e deixe as notificações de menções ligadas: você ainda vai saber quando alguém falar com você ou sobre você.';

  @override
  String get healthRule_appNotifyPublicChannelFix =>
      'Silenciar o canal Public.';

  @override
  String get healthRule_appMessageTracingTitle =>
      'O rastreamento de mensagens está desligado';

  @override
  String get healthRule_appMessageTracingFix =>
      'Ligar o rastreamento de mensagens.';

  @override
  String get healthRule_appDmRetriesTitle =>
      'As mensagens diretas têm poucas tentativas';

  @override
  String get healthRule_appDmRetriesWhy =>
      'Com menos de 4 tentativas, uma mensagem direta tem uma tentativa por uma rota antes de o app enviá-la por inundação para toda a rede. Com 4 ou 5, ela pode ter antes uma segunda tentativa por uma rota, se o app tiver uma para tentar, então mais mensagens chegam sem inundação. Se não tiver, a tentativa extra vai por inundação.';

  @override
  String get healthRule_appDmRetriesFix =>
      'Definir as tentativas de mensagens diretas como 4.';

  @override
  String get healthRule_appChannelRetriesTitle =>
      'Novas tentativas de mensagens de canal';

  @override
  String get healthRule_appChannelRetriesFix =>
      'Definir as novas tentativas de mensagens de canal como 1.';

  @override
  String get healthRule_appChannelRetriesObserversTitle =>
      'Dar mais tentativas às mensagens de canal não ouvidas';

  @override
  String get healthRule_appChannelRetriesObserversWhy =>
      'Quando o seu rádio não ouve nenhum repetidor repassar uma mensagem de canal, o MeshTrax a envia de novo no máximo uma vez. Com “Verificar envios com observadores” ligado, ele pergunta primeiro ao servidor de observadores e nunca reenvia uma mensagem que um observador ouviu, então as tentativas extras só vão para mensagens que realmente não saíram. “Corrigir” define as novas tentativas de canal como 2.';

  @override
  String get healthRule_appChannelRetriesObserversFix =>
      'Definir as novas tentativas de mensagens de canal como 2.';

  @override
  String get healthRule_appAutoFavoriteTitle =>
      'Novas conversas não são marcadas como favoritas';

  @override
  String get healthRule_appAutoFavoriteWhy =>
      'Quando a lista de contatos está cheia, o rádio pode sobrescrever um contato que não é favorito. Marcar as pessoas como favoritas ao começar uma conversa as mantém no rádio.';

  @override
  String get healthRule_appAutoFavoriteFix =>
      'Marcar novas conversas como favoritas automaticamente.';

  @override
  String get healthRule_appJumpToOldestUnreadTitle =>
      'As conversas abrem na mensagem mais recente';

  @override
  String get healthRule_appJumpToOldestUnreadWhy =>
      'Uma conversa com mensagens não lidas abre na mais recente, então você pode perder as anteriores. Ir para a mais antiga não lida começa pela primeira que você não leu.';

  @override
  String get healthRule_appJumpToOldestUnreadFix =>
      'Ligar ir para a mais antiga não lida.';

  @override
  String get healthRule_appSenderNameColorsTitle =>
      'Todos os remetentes do canal têm a mesma cor de nome';

  @override
  String get healthRule_appSenderNameColorsWhy =>
      'Dar a cada remetente a sua própria cor facilita ver quem disse o quê num canal movimentado.';

  @override
  String get healthRule_appSenderNameColorsFix =>
      'Ligar os nomes de remetentes coloridos.';

  @override
  String get healthRule_appTextFormattingTitle =>
      'A formatação de texto está desligada';

  @override
  String get healthRule_appTextFormattingWhy =>
      'As mensagens mostram os caracteres brutos, como **negrito**, em vez da formatação que eles representam.';

  @override
  String get healthRule_appTextFormattingFix => 'Ligar a formatação de texto.';

  @override
  String get healthRule_appAutoConnectTitle =>
      'A conexão automática ao último rádio está desligada';

  @override
  String get healthRule_appAutoConnectFix =>
      'Ligar a conexão automática ao último rádio.';

  @override
  String get healthRule_appIncrementalSyncTitle =>
      'Os contatos são baixados por inteiro a cada conexão';

  @override
  String get healthRule_appIncrementalSyncWhy =>
      'Cada vez que o app conecta, ele baixa toda a sua lista de contatos, o que pode levar 25 segundos com algumas centenas de contatos. A sincronização incremental pede só o que mudou, então reconectar é bem mais rápido.';

  @override
  String get healthRule_appIncrementalSyncFix =>
      'Ligar a sincronização incremental de contatos.';

  @override
  String get healthRule_appPathfinderTitle => 'O Pathfinder está desligado';

  @override
  String get healthRule_appPathfinderWhy =>
      'Seu rádio lembra uma rota para cada contato e inunda toda a rede quando essa rota falha. O Pathfinder aprende rotas com tudo o que o rádio ouve, tenta primeiro as melhores e só inunda como último recurso. Ele precisa de algumas horas ouvindo antes de ajudar, e até aprender uma rota, as mensagens para esse contato vão por inundação.';

  @override
  String get healthRule_appPathfinderFix => 'Ligar o Pathfinder.';

  @override
  String get healthRule_appDebugLogTitle =>
      'O log de depuração do app está ligado';

  @override
  String get healthRule_appDebugLogWhy =>
      'O log de depuração guarda até 20.000 linhas, na memória e em um arquivo. Desligue-o, a menos que esteja investigando um problema.';

  @override
  String get healthRule_appDebugLogFix => 'Desligar o log de depuração.';

  @override
  String get healthRule_appBatterySleepTitle =>
      'Seu celular pode colocar o MeshTrax para dormir';

  @override
  String get healthRule_appBatterySleepWhy =>
      'Este celular pode parar apps em segundo plano para economizar bateria, o que corta a conexão com o rádio. As mensagens podem parar de chegar com a tela desligada.';
}
